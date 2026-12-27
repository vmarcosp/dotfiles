#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. lib/platform.sh
. lib/inventory.sh
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/test home" NVM_DIR="$tmp/old nvm"
mkdir -p "$HOME/mise/bin" "$NVM_DIR"/versions/node/{v18,v22}/lib/node_modules
touch "$HOME/mise/bin/node"
chmod +x "$HOME/mise/bin/node"
mise() {
  [ "$PWD" = "$HOME" ] || exit 1
  case "$*" in
    'which node') echo "$HOME/mise/bin/node" ;;
    'ls --current'|'ls --installed') echo "$*" ;;
    *) exit 1 ;;
  esac
}
npm() {
  case "$*" in
    'prefix -g') echo "${PREFIX:-/usr/local}" ;;
    'ls -g --depth=0'*) printf '%s\n' "$*" ;;
    *) exit 1 ;;
  esac
}
HOST=macos
inventory_runtimes > "$tmp/mac"
grep -qx 'ls --current' "$tmp/mac"
grep -qx 'ls --installed' "$tmp/mac"
grep -Fqx "ls -g --depth=0 --prefix $HOME/mise" "$tmp/mac"
for v in v18 v22; do
  grep -Fqx "ls -g --depth=0 --prefix $NVM_DIR/versions/node/$v" "$tmp/mac"
done
HOST=omarchy
PREFIX="$HOME/mise" inventory_runtimes > "$tmp/pc"
[ "$(grep -c '^ls -g' "$tmp/pc")" = 1 ]
echo "Runtime inventory OK"
