# macOS-only zsh. Sourced from config/shared/zsh/.zshrc.

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

export PATH="$PATH:/usr/local/bin"

# Load nvm only on explicit request. mise owns Node at startup.
export NVM_DIR="$HOME/.nvm"
_nvm_script="$NVM_DIR/nvm.sh"
if [[ ! -s "$_nvm_script" && -n "$HOMEBREW_PREFIX" ]]; then
  _nvm_script="$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
fi
if [[ -s "$_nvm_script" ]]; then
  nvm() {
    unfunction nvm
    source "$_nvm_script" --no-use
    nvm "$@"
  }
fi

export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
export PATH="$PATH:$HOME/.opencode/bin"

if [[ -n "$HOMEBREW_PREFIX" ]]; then
  for part in path completion; do
    sdk="$HOMEBREW_PREFIX/share/google-cloud-sdk/$part.zsh.inc"
    [[ ! -f "$sdk" ]] || source "$sdk"
  done
  unset sdk part
fi
