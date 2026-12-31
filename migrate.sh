#!/usr/bin/env bash
# One-time layout migration. Delete after both machines have moved.
set -euo pipefail
cd "$(dirname "$0")"
exec python3 - "$@" <<'PY'
import argparse
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile

parser = argparse.ArgumentParser(
    prog="./migrate.sh",
    description="Migrate an existing checkout without installing packages.",
    epilog="Keep this terminal open. Run ./migrate.sh --dry-run, then ./migrate.sh. "
           "Rollback restores links and keeps private copies. Use ./cleanup.sh --dry-run to review retired items.",
)
mode = parser.add_mutually_exclusive_group()
mode.add_argument("--dry-run", action="store_true", help="preview changes without writing files")
mode.add_argument("--rollback", type=Path, metavar="BACKUP", help="restore links from the printed backup directory")
args = parser.parse_args()
root = Path.cwd()
shared = root / "config/shared/agents"
view = Path.home() / ".local/share/dotfiles/agents"
os.umask(0o077)


def target(path):
    if path.is_symlink():
        return os.readlink(path)
    if path.exists():
        raise SystemExit(f"Preserved existing file or directory: {path}")
    return None


def swap(path, before, after):
    if target(path) != before:
        raise SystemExit(f"Link changed, refusing to overwrite: {path}")
    if after is None:
        path.unlink()
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        link = Path(tmp) / "link"
        link.symlink_to(after)
        link.replace(path)


def bridge(legacy, source):
    # Ignored files can leave a partial directory after git pull.
    if legacy.is_symlink() or legacy.resolve() == source.resolve():
        return
    if not legacy.exists():
        swap(legacy, None, str(source))
    elif legacy.is_dir() and source.is_dir():
        for child in source.iterdir():
            bridge(legacy / child.name, child)


def restore(rows):
    pending = []
    for dest, old, new in reversed(rows):
        path = Path(dest)
        current = target(path)
        if current == old:
            continue
        if current != new:
            raise SystemExit(f"Link changed since migration: {dest}")
        pending.append((path, old, new))
    for path, old, new in pending:
        # Bridging the old in-repo skill would recreate a duplicate source.
        if old and path != view / "skills/scena-self-host":
            source = Path(new)
            if source in (view, view / "skills", view / "AGENTS.md"):
                source = shared / source.relative_to(view)
            bridge(Path(os.path.normpath(path.parent / old)), source)
        swap(path, new, old)


if args.rollback:
    saved = json.loads((args.rollback / "links.json").read_text())
    if saved["root"] != str(root) or saved["home"] != str(Path.home()):
        raise SystemExit("Backup belongs to another checkout or user")
    restore(saved["links"])
    print("Restored links")
    raise SystemExit

# Use the installer's source of truth, including local skills and Steam aliases.
pairs = subprocess.check_output(["bash", "-euc", r'''
DOTFILES="$PWD"
. lib/platform.sh
. lib/links.sh
. lib/skills.sh
MODE=--migration
HOST=$(host_name)
case "$HOST" in
    omarchy|macos) ;;
    *) exit 1 ;;
esac
printf '%s\0' "$(machine_name)"
log() { :; }
backup_then_link() { printf '%s\0%s\0' "$1" "$2"; }
link_shared
link_local_skills
link_cs2_cfgs
if [ "$HOST" = omarchy ]; then link_omarchy; fi
''']).decode().split("\0")
machine = pairs.pop(0)
rows = []
seen = set()
for src, dest in zip(pairs[::2], pairs[1::2]):
    path = Path(dest)
    path = path.parent.resolve() / path.name
    if path in seen:
        continue
    seen.add(path)
    generated = Path(src) in (view, view / "skills", view / "AGENTS.md")
    external = path == view / "skills/scena-self-host"
    if not generated and not external and not Path(src).exists():
        raise SystemExit(f"Missing source: {src}")
    old = target(path)
    if old == src:
        continue
    legacy = src.replace(str(root / "config") + "/", str(root) + "/", 1)
    legacy = legacy.replace(str(root / "games/cs2") + "/", str(root / "cs") + "/", 1)
    allowed = [legacy]
    if external:
        allowed.extend(str(base / "skills/scena-self-host") for base in (shared, root / "shared/agents"))
    if Path(src) in (view, view / "skills", view / "AGENTS.md"):
        suffix = Path(src).relative_to(view)
        allowed.extend(str(base / suffix) for base in (shared, root / "shared/agents"))
    if old and os.path.normpath(str(path.parent / old)) not in allowed:
        raise SystemExit(f"Preserved unrelated link: {path} -> {old}")
    rows.append([str(path), old, src])

# A pull leaves ignored, machine-specific files in the previous tree.
copies = []
agents = root / "shared/agents"
if agents.is_dir() and agents.resolve() != root / "config/shared/agents":
    for src in agents.rglob("*"):
        if src == agents / "AGENTS.local.md":
            continue
        if src.is_dir() and not src.is_symlink():
            continue
        if src in (agents / "skills/richview", agents / "skills/terminal-browser") and src.is_symlink():
            continue
        dst = root / "config" / src.relative_to(root)
        if src.is_symlink() and src.resolve() == dst.resolve():
            continue
        if dst in seen:
            # link_local_skills owns this destination on the current machine.
            continue
        if dst.is_symlink() or dst.exists():
            if src.is_symlink() and dst.is_symlink() and os.readlink(src) == os.readlink(dst):
                continue
            if not src.is_symlink() and not dst.is_symlink() and dst.is_file() and src.read_bytes() == dst.read_bytes():
                continue
            raise SystemExit(f"Conflicting local files: {src} and {dst}")
        if dst.resolve().parent != dst.parent:
            raise SystemExit(f"Unexpected symlink in destination: {dst}")
        copies.append((src, dst))

# Git drops tracked drafts on pull. Recover missing drafts from the last
# revision containing them, preserving any newer local copies.
drafts = {}
if rows and Path(".git").exists():
    def git(*cmd):
        return subprocess.check_output(["git", *cmd])

    deleted = git("log", "-1", "--diff-filter=D", "--format=%H", "--", ".koi").decode().strip()
    if deleted:
        previous = deleted + "^"
        for name in git("ls-tree", "-rz", "--name-only", previous, "--", ".koi").split(b"\0"):
            if not name:
                continue
            path = Path(os.fsdecode(name))
            if path.exists() or path.is_symlink():
                continue
            if path.parent.resolve() != root / path.parent:
                raise SystemExit(f"Unexpected symlink in destination: {path}")
            drafts[path] = git("show", f"{previous}:{path}")
            print(f"Restore {path}")

for src, dst in copies:
    print(f"Copy {src} -> {dst}")
for dest, old, new in rows:
    print(f"{dest} -> {new}")
print(f"{len(rows)} links, {len(copies)} local files")
if args.dry_run or not (rows or copies):
    # Some machines already have the current layout but still link Codex to Git.
    subprocess.run(["python3", "lib/codex_config.py", "--dry-run" if args.dry_run else "--links"], check=True)
    raise SystemExit

state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
base = state / "dotfiles/migrations"
base.mkdir(parents=True, exist_ok=True)
backup = Path(tempfile.mkdtemp(dir=base))
print(f"Backup: {backup}", flush=True)
with tarfile.open(backup / "local.tar.gz", "w:gz") as archive:
    for path, data in drafts.items():
        info = tarfile.TarInfo(str(path))
        info.size = len(data)
        archive.addfile(info, io.BytesIO(data))
    for name in [".koi", ".playwright-mcp", "config/shared/agents", "shared/agents"]:
        if Path(name).exists():
            archive.add(name)
(backup / "links.json").write_text(json.dumps(dict(root=str(root), home=str(Path.home()), links=rows), indent=2))
done = []
try:
    for path, data in drafts.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("xb") as file:
            file.write(data)
    for src, dst in copies:
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst, follow_symlinks=False)
    subprocess.run(["python3", "lib/codex_config.py", "--links"], check=True)
    subprocess.run(["python3", "lib/scena_skill.py", "--links"], check=True, stdout=subprocess.DEVNULL)
    subprocess.run(["python3", "lib/agents.py", machine, "--links"], check=True)
    for dest, old, new in rows:
        swap(Path(dest), old, new)
        done.append((dest, old, new))
    subprocess.run(["./install.sh", "--check"], check=True)
except BaseException:
    restore(done)
    raise
print(f"Rollback: ./migrate.sh --rollback '{backup}'")
PY
