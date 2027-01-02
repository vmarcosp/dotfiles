#!/usr/bin/env bash
# Run in a transient user service. ExecStopPost also runs after a killed watcher.
set -euo pipefail
umask 077
state="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/cs2-weights"
engine() { timeout 5 docker --context default "$@"; }

restore() (
  [[ -s $state ]] || return 0
  local id target current match pending
  pending=$(mktemp "$state.XXXXXX")
  trap 'rm -f -- "$pending"' EXIT
  while read -r id target; do
    [[ $id =~ ^[0-9a-f]{64}$ && $target =~ ^(256|512)$ ]] || continue
    # A replacement container or a manual adjustment belongs to the user.
    if ! current=$(engine inspect -f '{{.HostConfig.CpuShares}}' "$id"); then
      # Only discard the record if Docker confirms the container is gone.
      if ! match=$(engine ps -aq --no-trunc --filter "id=$id") || [[ -n $match ]]; then
        printf '%s %s\n' "$id" "$target" >> "$pending"
      fi
      continue
    fi
    [[ $current == "$target" ]] || continue
    # Docker ignores a zero update. 1024 restores the default cgroup weight 100.
    if ! engine update --cpu-shares 1024 "$id" >/dev/null; then
      printf '%s %s\n' "$id" "$target" >> "$pending"
    fi
  done < "$state"
  if [[ -s $pending ]]; then
    mv -f -- "$pending" "$state"
    return 1
  fi
  unlink "$state"
)

lower() {
  local name=$1 target=$2 record id running shares weight
  record=$(engine inspect -f '{{.Id}} {{.State.Running}} {{.HostConfig.CpuShares}}' "$name") || return 0
  read -r id running shares <<< "$record"
  [[ $running == true && ( $shares == 0 || $shares == 1024 ) ]] || return 0
  weight="/sys/fs/cgroup/system.slice/docker-$id.scope/cpu.weight"
  [[ -r $weight && $(< "$weight") == 100 ]] || return 0
  printf '%s %s\n' "$id" "$target" >> "$state"
  engine update --cpu-shares "$target" "$id" >/dev/null
  echo "$name: cpu.weight 100 -> $(< "$weight")"
}

restore
[[ $1 != restore ]] || exit 0
mkdir -p "$(dirname "$state")"
lower hermes-rebecca 256
lower frigate 512
waitpid -e "$1"
