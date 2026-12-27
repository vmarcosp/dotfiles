"""Keep Codex state outside the checkout, including during an upgrade."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
DEFAULTS = ROOT / "config/shared/codex/defaults.toml"
CONFIG = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex") / "config.toml"


def previous_config(target):
    if target.is_file():
        return target.read_bytes()
    # A fast-forward can remove the tracked file before this installer runs.
    name = str(target.relative_to(ROOT))

    def git(*args):
        return subprocess.check_output(["git", *args], cwd=ROOT, stderr=subprocess.DEVNULL)

    try:
        deleted = git("log", "-1", "--format=%H", "--diff-filter=D", "--", name).strip()
        if deleted:
            return git("show", f"{deleted.decode()}^:{name}")
    except (OSError, subprocess.CalledProcessError):
        pass
    sys.exit(f"Cannot recover {name}. Restore the missing Git history or a private backup. Link preserved.")


def prepare(mode):
    dest = CONFIG
    parent = dest.parent.resolve()
    if ROOT == parent or ROOT in parent.parents:
        sys.exit("Keep CODEX_HOME outside the dotfiles repository.")
    target = dest.resolve() if dest.is_symlink() else None
    if target:
        if target not in (DEFAULTS.with_name("config.toml"), ROOT / "shared/codex/config.toml"):
            sys.exit(f"Preserved unrelated Codex link: {dest}")
        data = previous_config(target)
    elif dest.is_file():
        if dest.stat().st_nlink > 1:
            sys.exit(f"Refusing a shared Codex hard link: {dest}")
        return
    elif dest.exists():
        sys.exit(f"Expected a file: {dest}")
    else:
        data = DEFAULTS.read_bytes()

    print(f"Create private Codex config: {dest}")
    if mode in ("--check", "--dry-run"):
        return int(mode == "--check")
    if mode not in ("--links", "--install", "--mcp"):
        sys.exit("Unknown Codex setup mode")
    os.umask(0o077)
    parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=parent) as tmp:
        pending = Path(tmp) / dest.name
        pending.write_bytes(data)
        if target:
            if not dest.is_symlink() or dest.resolve() != target or previous_config(target) != data:
                sys.exit("Codex config changed during setup. Retry.")
            backup = Path(tempfile.mkdtemp(prefix="config.toml.bak.dotfiles.", dir=parent))
            (backup / dest.name).write_bytes(data)
            pending.replace(dest)
        else:
            os.link(pending, dest)  # Fail if Codex created a file in the meantime.


if __name__ == "__main__":
    sys.exit(prepare(sys.argv[1]))
