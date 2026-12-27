"""Seed a private Codex config or detach a link created by the old installer."""
import os
from pathlib import Path
import sys
import tempfile


def prepare(mode):
    root = Path(__file__).resolve().parents[1]
    shared = root / "config/shared/codex"
    dest = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex") / "config.toml"
    legacy = shared / "config.toml"
    old = root / "shared/codex/config.toml"
    if root in dest.parent.resolve().parents or dest.parent.resolve() == root:
        sys.exit("Keep CODEX_HOME outside the dotfiles repository.")
    linked = dest.is_symlink()
    if linked:
        target = dest.resolve()
        if target not in (legacy, old):
            sys.exit(f"Preserved unrelated Codex link: {dest}")
        source = target if target.exists() else legacy
    elif dest.is_file():
        if (legacy.exists() and dest.samefile(legacy)) or dest.samefile(shared / "defaults.toml"):
            sys.exit(f"Refusing a shared Codex hard link: {dest}")
        return
    elif dest.exists():
        sys.exit(f"Expected a file: {dest}")
    else:
        source = shared / "defaults.toml"

    print(f"Create private Codex config: {dest}")
    if mode in ("--check", "--dry-run"):
        return int(mode == "--check")
    if mode not in ("--links", "--install", "--mcp"):
        sys.exit("Unknown Codex setup mode")
    os.umask(0o077)
    dest.parent.mkdir(parents=True, exist_ok=True)
    data = source.read_bytes()
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        pending = Path(tmp) / "config.toml"
        pending.write_bytes(data)
        if linked:
            if not dest.is_symlink() or dest.resolve() != target or source.read_bytes() != data:
                sys.exit("Codex config changed during setup. Retry.")
            backup = Path(tempfile.mkdtemp(prefix="config.toml.bak.dotfiles.", dir=dest.parent))
            (backup / dest.name).write_bytes(data)
            pending.replace(dest)
        else:
            os.link(pending, dest)  # Fail if Codex created a file in the meantime.


if __name__ == "__main__":
    sys.exit(prepare(sys.argv[1]))
