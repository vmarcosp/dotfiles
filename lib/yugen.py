"""Install one pinned Yugen revision for Neovim and the desktop."""
import fcntl
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HOME = Path.home()
CONFIG = Path(os.getenv("XDG_CONFIG_HOME") or HOME / ".config")
DATA = HOME / ".local/share/dotfiles"
REV = (Path(__file__).resolve().parents[1] / "config/shared/nvim/yugen-revision").read_text().strip()
SOURCE = DATA / f"yugen-{REV}"
PORTS = SOURCE / "ports"
URL = "https://github.com/bettervim/yugen.nvim.git"


def checkout():
    if not SOURCE.exists():
        DATA.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=DATA) as tmp:
            repo = Path(tmp) / "yugen"
            subprocess.run(["git", "init", "-q", repo], check=True)
            subprocess.run(["git", "fetch", "--depth=1", URL, REV], cwd=repo, check=True)
            subprocess.run(["git", "checkout", "-q", "--detach", REV], cwd=repo, check=True)
            repo.rename(SOURCE)
    if subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=SOURCE, text=True).strip() != REV:
        sys.exit(f"Unexpected Yugen revision in {SOURCE}")


def link(src, dst, previous):
    if not src.exists():
        sys.exit(f"Missing Yugen port: {src}")
    if dst.is_symlink() and dst.readlink() == src:
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    old = DATA / f"yugen-{previous}" / src.relative_to(SOURCE)
    if previous and dst.is_symlink() and dst.readlink() == old:
        dst.unlink()
    elif dst.exists() or dst.is_symlink():
        backup = Path(tempfile.mkdtemp(prefix="yugen-backup-", dir=dst.parent.parent)) / dst.name
        print(f"Backing up {dst} to {backup}")
        dst.rename(backup)
    dst.symlink_to(src)


def seed_rune(root):
    workspace = (root / "workspace.json").resolve()
    with (root / "workspace.json.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        settings = json.loads(workspace.read_text()) if workspace.exists() else {}
        settings.update(
            chrome_theme="custom:yugen-light",
            light_chrome_theme="custom:yugen-light",
            dark_chrome_theme="custom:yugen-dark",
            match_system_appearance=True,
            terminal_theme="follow_chrome",
            terminal_theme_declared=True,
        )
        with tempfile.TemporaryDirectory(dir=workspace.parent) as tmp:
            new = Path(tmp) / "workspace.json"
            new.write_text(json.dumps(settings, indent=2, ensure_ascii=False) + "\n")
            new.chmod(workspace.stat().st_mode if workspace.exists() else 0o600)
            new.replace(workspace)


def install(host):
    checkout()
    marker = CONFIG / "dotfiles" / f"yugen-{host}"
    previous = marker.read_text().strip() if marker.exists() else None
    omarchy = host == "omarchy"
    rune = CONFIG / "rex-rune"
    ghostty = CONFIG / "ghostty"
    # Omarchy itself reads ~/.config regardless of XDG_CONFIG_HOME.
    themes = HOME / ".config/omarchy/themes"
    for mode in ("light", "dark"):
        slug = f"yugen-{mode}"
        if omarchy:
            link(PORTS / "omarchy" / slug, themes / slug, previous)
            link(PORTS / "rex-rune" / f"{slug}.toml", rune / "themes" / f"{slug}.toml", previous)
        else:
            name = f"Yugen {mode.title()}"
            link(PORTS / "ghostty" / name, ghostty / "themes" / name, previous)

    if previous is None:
        if omarchy:
            seed_rune(rune)
        native = HOME / "Library/Application Support/com.mitchellh.ghostty"
        roots = [ghostty] if omarchy else [ghostty, native]
        if not any((root / name).exists() for root in roots for name in ("config", "config.ghostty")):
            ghostty.mkdir(parents=True, exist_ok=True)
            with (ghostty / "config").open("x") as config:
                if omarchy:
                    config.write('config-file = ?"~/.local/state/omarchy/current/theme/ghostty.conf"\n')
                else:
                    config.write("theme = light:Yugen Light,dark:Yugen Dark\n")

    if omarchy and previous != REV:
        state = HOME / ".local/state/omarchy/current/theme.name"
        current = state.read_text().strip() if state.exists() else ""
        if not previous and current != "yugen-dark":
            current = "yugen-light"
        if current in ("yugen-dark", "yugen-light"):
            subprocess.run(["omarchy", "theme", "set", current], check=True)

    if previous != REV:
        marker.parent.mkdir(parents=True, exist_ok=True)
        marker.write_text(REV + "\n")


if __name__ == "__main__":
    install(sys.argv[1])
