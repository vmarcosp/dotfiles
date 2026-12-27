# shellcheck shell=bash
ensure_local_mcp() {
  local python=python3
  if ! python3 -c 'import tomllib' 2>/dev/null; then
    if command -v brew >/dev/null; then python="$(brew --prefix)/bin/python3"; fi
  fi
  "$python" -B "$DOTFILES/lib/mcp.py" "${1:---mcp}"
}
