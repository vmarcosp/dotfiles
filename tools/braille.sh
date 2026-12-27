#!/usr/bin/env bash
# Preview artwork in a disposable Neovim session, without loading user plugins.
set -eu
export BRAILLE_GALLERY="$(cd "$(dirname "$0")/braille" && pwd)"
exec nvim --clean -n -i NONE -c 'lua dofile(vim.env.BRAILLE_GALLERY .. "/gallery.lua")'
