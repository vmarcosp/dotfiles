# shellcheck shell=bash
install_failure() {
  failures=$((failures + 1))
  warn "$@"
}

install_oh_my_zsh() {
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log "Installing oh-my-zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
      "" --unattended
  fi
  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  if [ ! -d "$custom/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions \
      "$custom/plugins/zsh-autosuggestions"
  else
    git -C "$custom/plugins/zsh-autosuggestions" pull --ff-only || true
  fi
}

# Koi is one release: the koi CLI, the yokai driver, and the junji and yokai
# skills, all at one version. https://github.com/getkoi/koi/releases
# The 1.0 line is a prerelease, so GitHub's "latest" URL cannot find it. This
# pin only seeds a fresh install; `koi update` then follows newer prereleases.
KOI_VERSION="${KOI_VERSION:-1.0.0-alpha.2}"

# Agents whose skill folder resolves into config/shared/agents/skills through the links
# OpenCode reads the same skills through ~/.agents.
KOI_SKILL_AGENTS=(claude codex)

install_koi() {
  local fresh="" agent
  local -a setup_args=(--yes)

  # The release installers put koi and yokai in ~/.cargo/bin and would append
  # to ~/.zshrc, which is a symlink into this repo. Skip that: config/shared/zsh/.zshrc
  # already puts ~/.cargo/bin on PATH.
  export KOI_NO_MODIFY_PATH=1 YOKAI_NO_MODIFY_PATH=1
  export PATH="$HOME/.cargo/bin:$PATH"

  if ! command -v koi >/dev/null; then
    fresh=1
    log "Installing koi v$KOI_VERSION"
    curl --proto '=https' --tlsv1.2 -LsSf \
      "https://github.com/getkoi/koi/releases/download/v${KOI_VERSION}/koi-installer.sh" |
      sh
    hash -r
  fi

  # Moves koi and yokai to the newest release together, then re-copies any
  # skill whose version differs.
  log "Updating koi"
  koi update || install_failure "koi update failed; run it by hand"

  # Skills are tracked in this repo, so a pull already brings them. Setup runs
  # for a fresh install, or when yokai is missing.
  if [ -n "$fresh" ] || ! command -v yokai >/dev/null; then
    for agent in "${KOI_SKILL_AGENTS[@]}"; do
      setup_args+=(--agent "$agent")
    done
    log "Running koi setup"
    koi setup "${setup_args[@]}" || install_failure "koi setup failed; run it by hand"
  fi
}

# Read the simple [tools] manifest once. Run from HOME so the caller's project
# cannot select the Node prefix or trigger installation of unrelated tools.
install_development_tools() {
  local tool
  local -a tools=() manifests=("$DOTFILES/config/shared/mise/dotfiles.toml")
  if [ "$HOST" = omarchy ]; then manifests+=("$DOTFILES/config/omarchy/mise/omarchy.toml"); fi
  while read -r tool; do
    tools+=("$tool")
  done < <(awk '/^"?[a-z0-9_:-]+"? *=/ {gsub(/"/, "", $1); print $1}' "${manifests[@]}")
  if ! command -v mise >/dev/null; then
    warn "mise is required. Restore the Omarchy mise-bin package or install mise via Homebrew."
    return 1
  fi
  (cd "$HOME" && mise install node)
  (cd "$HOME" && mise exec node -- mise install "${tools[@]}")
  install_todoist_cli_npm
}

install_todoist_cli_npm() {
  # Pin to mise Node. Other tools can put their own node first on PATH,
  # and npm then installs globals into that prefix — td never shows up in a
  # normal shell.
  local node_bin npm_bin prefix
  if command -v mise >/dev/null; then
    node_bin="$(cd "$HOME" && mise which node 2>/dev/null || true)"
  fi
  if [ -z "${node_bin:-}" ] || [ ! -x "$node_bin" ]; then
    install_failure "mise Node not found; skip Todoist CLI (mise install node)"
    return 0
  fi
  prefix="$(cd "$(dirname "$node_bin")/.." && pwd)"
  npm_bin="$(dirname "$node_bin")/npm"
  if [ ! -x "$npm_bin" ]; then
    install_failure "mise npm not found at $npm_bin; skip Todoist CLI"
    return 0
  fi
  export PATH="$prefix/bin:$PATH"
  if [ -x "$prefix/bin/td" ] && [ -z "${TODOIST_CLI_FORCE:-}" ]; then
    log "Todoist CLI already at $prefix/bin/td"
    return 0
  fi
  log "Installing Todoist CLI (@doist/todoist-cli) into $prefix"
  "$npm_bin" install -g --prefix "$prefix" --allow-scripts=@doist/todoist-cli \
    @doist/todoist-cli
}

install_user_apps() {
  export PATH="$HOME/.local/bin:$PATH"
  if ! command -v scena >/dev/null; then
    curl -fsSL https://raw.githubusercontent.com/hypo-labs/scena/main/install.sh | bash ||
      install_failure "Could not install Scena"
  fi
  if ! command -v terminal-browser >/dev/null; then
    curl -fsSL https://terminal-browser.sh/install | TERMINAL_BROWSER_SKIP_SETUP=1 bash ||
      install_failure "Could not install terminal-browser"
  fi
  if [ "$HOST" = omarchy ]; then install_omarchy_apps; fi
}
