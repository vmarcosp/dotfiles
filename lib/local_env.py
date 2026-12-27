"""Provision a single private env file without executing legacy shell code."""
import os
from pathlib import Path
import re
import sys
import tempfile

home = Path.home()
target = home / ".config/dotfiles/secrets.env"
legacy = home / "env-vars.sh"
template = Path(__file__).resolve().parents[1] / "config/shared/zsh/secrets.example.env"
previous = "# Optional. Existing environment variables take precedence.\n# CONTEXT7_API_KEY=\n"
key = r"[A-Z_][A-Z0-9_]*"
# Accept only literal assignments. Reject expansions, substitutions and shell logic.
assignment = re.compile(
    rf"(?:export[ \t]+)?({key})="
    r"""(?:'([^']*)'|"([^"$`\\]*)"|([a-zA-Z0-9_./:@%+,=-]*))(?:[ \t]+#.*)?"""
)


def read(path):
    if path.is_symlink() or (path.exists() and not path.is_file()):
        sys.exit(f"Expected a regular private file: {path}")
    if not path.exists():
        return None
    info = path.stat()
    if info.st_uid != os.getuid() or info.st_nlink != 1:
        sys.exit(f"Check ownership and hard links: {path}")
    try:
        return path.read_text(encoding="utf-8")
    except UnicodeError:
        sys.exit(f"Expected UTF-8: {path}")


def parse(path, text, values):
    for number, line in enumerate(text.splitlines(), 1):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if path == legacy:
            match = assignment.fullmatch(line.strip())
            if not match:
                sys.exit(f"{path}:{number}: review shell syntax manually. No files changed.")
            name = match[1]
            value = next(v for v in match.groups()[1:] if v is not None)
        else:
            name, sep, value = line.partition("=")
            if not sep or not re.fullmatch(key, name):
                sys.exit(f"{path}:{number}: expected NAME=value. No files changed.")
        if name in values and values[name] != value:
            sys.exit(f"{path}:{number}: conflicting value for {name}. No files changed.")
        values[name] = value


def setup(mode):
    os.umask(0o077)
    if target.parent.is_symlink():
        sys.exit(f"Refusing linked secrets directory: {target.parent}")
    current, old = read(target), read(legacy)
    values = {}
    parse(target, current or "", values)
    existing = set(values)
    parse(legacy, old or "", values)
    if mode == "--check-secrets":
        if current is None or target.stat().st_mode & 0o777 != 0o600 or old is not None:
            sys.exit("Run ./install.sh --secrets to finish local setup.")
        print(f"Local only: {target} (600). Syntax OK.")
        return

    text = template.read_text() if current in (None, previous) else current
    for name, value in values.items():
        if name not in existing:
            if text and not text.endswith("\n"):
                text += "\n"
            text += f"{name}={value}\n"
    target.parent.mkdir(parents=True, exist_ok=True)
    if text != current:
        with tempfile.NamedTemporaryFile(dir=target.parent, mode="w", encoding="utf-8", delete=False) as f:
            f.write(text)
        pending = Path(f.name)
        try:
            if read(target) != current:
                sys.exit("Local credentials changed during setup. Retry.")
            pending.replace(target)
        finally:
            if pending.exists():
                pending.unlink()
    target.chmod(0o600)
    if old is not None:
        if read(legacy) != old:
            sys.exit("Legacy file changed during setup. Preserved both files.")
        backup = Path(tempfile.mkdtemp(prefix="env-vars.sh.bak.dotfiles.", dir=home)) / legacy.name
        legacy.chmod(0o600)
        legacy.rename(backup)
        print(f"Archived old env file: {backup}")
    print(f"Local only: {target} (600). Never commit credentials.")


if __name__ == "__main__":
    setup(sys.argv[1])
