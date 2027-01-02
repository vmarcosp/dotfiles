#!/usr/bin/env python3
"""Verify each first-party skill installs as a self-contained copy."""
import argparse
import os
from pathlib import Path
import stat
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PUBLIC = "https://github.com/vmarcosp/dotfiles/tree/main"
CATALOG = {"deliberate", "demo", "forge", "notification", "orchestrate", "pr-explainer"}
SHARED = "config/shared/agents/skills"
MACOS = "config/macos/agents/skills"
OMARCHY = "config/omarchy/agents/skills"
PACKAGES = [
    (name, f"{SHARED}/{name}") for name in (
        "deliberate", "demo", "forge", "pr-explainer", "explain",
        "qa", "research", "review", "taste-lume", "skill-manager",
    )
] + [
    ("notification", "skills/notification"),
    ("orchestrate", f"{MACOS}/orchestrate"),
    ("brain", f"{MACOS}/brain"),
    ("feature-flow", f"{MACOS}/feature-flow"),
    ("handoff", f"{MACOS}/handoff"),
    ("handoff", f"{OMARCHY}/handoff"),
]


def manifest(directory):
    result = {}
    for path in directory.rglob("*"):
        if path.is_symlink():
            raise AssertionError(f"Unexpected symlink in package: {path}")
        if path.is_file():
            mode = path.stat().st_mode & stat.S_IXUSR
            result[path.relative_to(directory)] = (path.read_bytes(), bool(mode))
    return result


def check_package(name, folder, temporary, remote, catalog_root):
    source = ROOT / folder
    project = temporary / "project"
    home = temporary / "home"
    project.mkdir(parents=True)
    home.mkdir()
    env = {
        "PATH": os.environ["PATH"],
        "HOME": str(home),
        "XDG_CONFIG_HOME": str(home / ".config"),
        "XDG_CACHE_HOME": str(home / ".cache"),
        "GIT_CONFIG_GLOBAL": os.devnull,
        "GIT_CONFIG_NOSYSTEM": "1",
        "NPM_CONFIG_CACHE": str(temporary.parent / "npm-cache"),
    }
    subprocess.run(["git", "init", "-q"], cwd=project, env=env, check=True)
    if catalog_root:
        url = "vmarcosp/dotfiles" if remote else str(ROOT)
    else:
        url = f"{PUBLIC}/{folder}" if remote else str(source)
    command = [
        "npx", "--yes", "skills", "add", url, "--skill", name, "--agent", "codex",
        "--copy", "--project", "--yes", "--no-telemetry", "--no-config",
    ]
    result = subprocess.run(command, cwd=project, env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if result.returncode != 0:
        raise AssertionError(f"{folder}: installation failed\n{result.stdout}")
    installed = project / ".agents" / "skills" / name
    expected = manifest(source)
    actual = manifest(installed)
    if not (installed / "SKILL.md").is_file() or actual != expected:
        missing = expected.keys() - actual.keys()
        extra = actual.keys() - expected.keys()
        changed = [path for path in expected.keys() & actual.keys()
                   if expected[path] != actual[path]]
        raise AssertionError(
            f"{folder}: missing={missing}, extra={extra}, changed={changed}"
        )
    executables = sum(executable for _, executable in actual.values())
    print(f"PASS {folder}: {len(actual)} files, {executables} executables", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--remote", action="store_true", help="Install the public main versions")
    parser.add_argument("--catalog-root", action="store_true",
                        help="Test the six short catalog commands from the repository root")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="dotfiles-skills-test-") as temp:
        root = Path(temp)
        for index, (name, folder) in enumerate(PACKAGES):
            if args.catalog_root and name not in CATALOG:
                continue
            check_package(name, folder, root / str(index), args.remote, args.catalog_root)


if __name__ == "__main__":
    main()
