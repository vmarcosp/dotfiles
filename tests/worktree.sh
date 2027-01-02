#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
worktree="$PWD/config/shared/bin/worktree"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home with spaces"
export XDG_CONFIG_HOME="$tmp/config" GIT_CONFIG_GLOBAL="$tmp/gitconfig"
unset REX_BLOCK
mkdir -p "$HOME"
git config --global user.name "Worktree test"
git config --global user.email "worktree@example.invalid"
git init --bare --initial-branch=main "$tmp/remote.git" >/dev/null
git clone "$tmp/remote.git" "$tmp/seed" 2>/dev/null
git -C "$tmp/seed" commit --allow-empty -m base >/dev/null
git -C "$tmp/seed" push origin main >/dev/null 2>&1
git clone "$tmp/remote.git" "$tmp/canonical checkout" 2>/dev/null
cd "$tmp/canonical checkout"
base=$(git rev-parse HEAD)
printf 'local only\n' > .env.test
git -C "$tmp/seed" commit --allow-empty -m advance >/dev/null
git -C "$tmp/seed" push origin main >/dev/null 2>&1
advanced=$(git -C "$tmp/seed" rev-parse HEAD)

"$worktree" feat/default
first="$HOME/.worktrees/canonical checkout-wt-feat-default"
[ "$(git -C "$first" rev-parse HEAD)" = "$advanced" ]
[ "$(git rev-parse HEAD)" = "$base" ]
cmp .env.test "$first/.env.test"

# Creation from a linked worktree still uses the canonical name and explicit revision.
(cd "$first" && "$worktree" --base "$base" feat/explicit)
second="$HOME/.worktrees/canonical checkout-wt-feat-explicit"
[ "$(git -C "$second" rev-parse HEAD)" = "$base" ]
cmp .env.test "$second/.env.test"
if "$worktree" --base "$base" feat/default; then exit 1; fi
if "$worktree" --base missing feat/bad; then exit 1; fi
[ ! -e "$HOME/.worktrees/canonical checkout-wt-feat-bad" ]

# An explicitly requested remote branch is refreshed before creating the worktree.
git -C "$tmp/seed" switch -c dependency >/dev/null 2>&1
git -C "$tmp/seed" commit --allow-empty -m dependency >/dev/null
git -C "$tmp/seed" push origin dependency >/dev/null 2>&1
"$worktree" --base origin/dependency feat/dependent
third="$HOME/.worktrees/canonical checkout-wt-feat-dependent"
[ "$(git -C "$third" rev-parse HEAD)" = "$(git -C "$tmp/seed" rev-parse HEAD)" ]

# Both worktrees must be clean so only the explicit branch guards can prevent removal.
unlink "$first/.env.test"
unlink "$second/.env.test"
[ -z "$(git -C "$first" status --porcelain)" ]
[ -z "$(git -C "$second" status --porcelain)" ]

# A slash and a hyphen can produce the same path. Refuse to remove a different branch.
if "$worktree" remove feat-default </dev/null; then exit 1; fi
[ -d "$first" ]
git -C "$second" switch --detach >/dev/null 2>&1
if "$worktree" remove feat/explicit </dev/null; then exit 1; fi
[ -d "$second" ]
git -C "$second" switch feat/explicit >/dev/null 2>&1

# Removal from a sibling worktree addresses the same canonical path.
(cd "$first" && "$worktree" remove feat/explicit)
[ ! -e "$second" ]
[ -d "$first" ]
[ "$(git branch --show-current)" = main ]
echo "Worktree OK"
