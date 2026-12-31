# Source only from a disposable copy of the installer. Keep bootstrap tests offline.
prepare_scena_fixture() {
  local fixture="$1" skill="$1/.agents/skills/scena-self-host"
  git init -q "$fixture"
  git -C "$fixture" config uploadpack.allowFilter true
  mkdir -p "$skill" "$fixture/skills"
  ln -s ../.agents/skills/scena-self-host "$fixture/skills/scena-self-host"
  echo first > "$skill/SKILL.md"
  git -C "$fixture" add .
  git -C "$fixture" -c user.name=test -c user.email=test@example.org commit -qm first
  export GIT_CONFIG_GLOBAL="$fixture.gitconfig"
  git config --global url."file://$fixture".insteadOf https://github.com/hypo-labs/scena.git
  HOME="$fixture.seed" python3 lib/scena_skill.py --pin "$(git -C "$fixture" rev-parse HEAD)" >/dev/null
}
