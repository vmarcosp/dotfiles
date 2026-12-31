"""Resolve only Scena's self-host skill from the shared skills lock."""
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

NAME = "scena-self-host"
SOURCE = "hypo-labs/scena"
URL = f"https://github.com/{SOURCE}.git"
SKILL = Path(".agents/skills") / NAME
LOCK = Path(__file__).resolve().parents[1] / "config/shared/agents/.skill-lock.json"
CACHE = Path.home() / ".local/share/dotfiles/scena-skills"


def git(repo, *args):
    return subprocess.check_output(["git", "-C", repo, *args], text=True).strip()


def verify(repo, commit, expected):
    if not (repo / ".git").is_dir() or not (repo / SKILL / "SKILL.md").is_file():
        sys.exit(f"Missing {NAME} at {repo}")
    tree = git(repo, "rev-parse", f"{commit}:{SKILL}")
    if expected is not None and tree != expected:
        sys.exit(f"Unexpected {NAME} tree for {commit}")
    entries = git(repo, "ls-tree", "-r", tree).splitlines()
    if any(not line.startswith(("100644 ", "100755 ")) for line in entries):
        sys.exit(f"Unsupported link or submodule in {NAME}")
    git(repo, "diff", "--quiet", commit, "--", SKILL)
    if git(repo, "ls-files", "--others", "--", SKILL):
        sys.exit(f"Unexpected files in {repo / SKILL}")
    return tree


def resolve(commit, expected, mode):
    if not re.fullmatch("[0-9a-f]{40}", commit):
        sys.exit("Expected a full Scena commit SHA")
    repo = CACHE / commit
    if mode in ("--dry-run", "--migration"):
        return repo / SKILL, None
    if repo.exists() or mode == "--check":
        os.environ["GIT_NO_LAZY_FETCH"] = "1"
        tree = verify(repo, commit, expected)
    else:
        CACHE.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=CACHE) as tmp:
            stage = Path(tmp) / "repo"
            git(tmp, "init", "-q", stage)
            git(stage, "remote", "add", "origin", URL)
            git(stage, "fetch", "-q", "--depth=1", "--filter=blob:none", "--no-tags", "origin", commit)
            git(stage, "sparse-checkout", "set", "--no-cone", f"/{SKILL}/")
            git(stage, "checkout", "-q", "--detach", commit)
            tree = verify(stage, commit, expected)
            stage.rename(repo)
    return repo / SKILL, tree


def main(args):
    # A Git hook can export paths to the caller's index and working tree.
    for key in subprocess.check_output(["git", "rev-parse", "--local-env-vars"], text=True).splitlines():
        os.environ.pop(key, None)
    lock = json.loads(LOCK.read_text())
    entry = lock["skills"].get(NAME, {})
    if len(args) == 2 and args[0] == "--pin":
        commit = args[1]
        path, tree = resolve(commit, None, "--pin")
        if entry.get("commit") != commit:
            now = datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")
            lock["skills"][NAME] = {
                "commit": commit, "installedAt": entry.get("installedAt", now),
                "skillFolderHash": tree, "skillPath": str(SKILL / "SKILL.md"),
                "source": SOURCE, "sourceType": "github", "sourceUrl": URL, "updatedAt": now,
            }
            LOCK.write_text(json.dumps(lock, indent=2, sort_keys=True) + "\n")
        print(path)
        return
    if len(args) != 1 or args[0] not in {"--check", "--dry-run", "--install", "--links", "--skills", "--migration"}:
        sys.exit("Usage: python3 lib/scena_skill.py --pin FULL_COMMIT_SHA")
    if (entry.get("source"), entry.get("sourceUrl"), entry.get("skillPath")) != (
        SOURCE, URL, str(SKILL / "SKILL.md")
    ) or not re.fullmatch("[0-9a-f]{40}", entry.get("skillFolderHash", "")):
        sys.exit(f"Invalid {NAME} entry in {LOCK}")
    path, _ = resolve(entry["commit"], entry["skillFolderHash"], args[0])
    print(path)


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except subprocess.CalledProcessError:
        sys.exit(f"Cannot fetch or verify {NAME}. Check the pinned revision and {CACHE}.")
