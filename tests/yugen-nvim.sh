#!/usr/bin/env bash
# Run against the installed Neovim profile. Simulate macOS on either host.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_STATE_HOME="$tmp/state" TEST_APPEARANCE=Light PATH="$tmp:$PATH"
printf '#!/bin/sh\n[ "$*" = "read -g AppleInterfaceStyle" ] && echo "$TEST_APPEARANCE"\n' >"$tmp/defaults"
chmod +x "$tmp/defaults"
nvim --headless -i NONE \
  --cmd 'lua require("config.platform").is_omarchy = function() return false end' \
  --cmd 'lua local has = vim.fn.has; vim.fn.has = function(k, ...) if k == "mac" then return 1 end return has(k, ...) end' \
  +'luafile tests/yugen-macos.lua' +qa!
