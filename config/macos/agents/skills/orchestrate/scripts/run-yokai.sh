#!/usr/bin/env bash
# Start `yokai --headless` for an unattended run. Inside Rex (REX_SESSION and REX_BLOCK set), the run
# opens in a pane to the right of the orchestrator's pane, for live monitoring; elsewhere it runs
# detached with nohup. Either way state lives in files next to the log, so the watchdog and the
# orchestrator read it from any shell, across /compact.
#
#   run-yokai.sh start <worktree> <log-file>   start a run (refuses if one is alive)
#   run-yokai.sh status <log-file>             prints: RUNNING <pid> | UNVERIFIED | EXITED <code> | STOPPED | NONE
#   run-yokai.sh stop <log-file>               stop the run; status becomes STOPPED
#
# Files beside the log: <log>.pid (the wrapper's pid), <log>.exit (exit code, or "stopped"),
# <log>.identity (wrapper start time and command), <log>.block (the Rex pane's block id, Rex mode only).
# Env: YOKAI_ARGS (default "--headless --max-iters 2"). Never pass --allow-gated.
#      YOKAI_CMD (default "yokai"), for smoke tests only.
#      RUN_YOKAI_PANE=0 forces the nohup path even inside Rex.
set -u
cmd=${1:?start|status|stop}
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"

# A stale pid can belong to an unrelated process. Match the wrapper recorded at launch.
identity() {
  LC_ALL=C ps -ww -p "$1" -o lstart= -o command= 2>/dev/null
}

verified() {
  local log=$1 pid=$2 current
  [ -s "$log.identity" ] || return 1
  current=$(identity "$pid") || return 1
  [[ $current == *"run-yokai.sh _run "* && $current == "$(cat "$log.identity")" ]]
}

status() {
  local log=$1 pid=''
  if [ -f "$log.pid" ]; then pid=$(cat "$log.pid"); fi
  if [[ $pid =~ ^[1-9][0-9]*$ ]] && kill -0 "$pid" 2>/dev/null; then
    if verified "$log" "$pid"; then echo "RUNNING $pid"; return; fi
    if [ ! -f "$log.exit" ]; then echo UNVERIFIED; return; fi
  fi
  if [ -f "$log.exit" ]; then
    local code; code=$(cat "$log.exit")
    if [ "$code" = stopped ]; then echo STOPPED; else echo "EXITED $code"; fi
  elif [ -f "$log.pid" ]; then
    echo "EXITED unknown"   # died without writing its code (killed from outside, or its pane closed)
  else
    echo NONE
  fi
}

case "$cmd" in
  _run)
    # Internal: the wrapper. Records its own pid and yokai's exit code; a TERM from `stop` records
    # "stopped" instead. In a pane, output goes to the pane and to the log; otherwise to the log only.
    W=$2; LOG=$3; ARGS=$4; YCMD=$5; MODE=$6
    identity "$$" > "$LOG.identity" || { echo "cannot record wrapper identity" >&2; exit 1; }
    trap 'echo stopped > "$LOG.exit"; kill $child 2>/dev/null; exit 143' TERM INT
    cd "$W" || { echo 1 > "$LOG.exit"; exit 1; }
    if [ "$MODE" = pane ]; then
      # shellcheck disable=SC2086
      "$YCMD" $ARGS < /dev/null > >(tee -a "$LOG") 2>&1 &
    else
      # shellcheck disable=SC2086
      "$YCMD" $ARGS < /dev/null >> "$LOG" 2>&1 &
    fi
    child=$!
    echo $$ > "$LOG.pid"
    wait $child; code=$?
    trap - TERM INT
    [ -f "$LOG.exit" ] || echo $code > "$LOG.exit"
    echo "--- run-yokai exit $code $(date '+%F %T') ---" | tee -a "$LOG"
    exit $code
    ;;
  start)
    W=${2:?worktree}; LOG=${3:?log file}
    case "$LOG" in /*) ;; *) LOG="$PWD/$LOG";; esac
    YOKAI_ARGS=${YOKAI_ARGS:-"--headless --max-iters 2"}
    YOKAI_CMD=${YOKAI_CMD:-yokai}
    case "$YOKAI_ARGS" in *--allow-gated*) echo "refusing --allow-gated" >&2; exit 2;; esac
    state=$(status "$LOG")
    case "$state" in RUNNING*|UNVERIFIED) echo "cannot start: $state" >&2; exit 1;; esac
    W=$(cd "$W" && pwd) || exit 1
    command -v "$YOKAI_CMD" >/dev/null || { echo "missing Yokai command: $YOKAI_CMD" >&2; exit 1; }
    touch "$LOG" || exit 1
    rm -f "$LOG.exit" "$LOG.pid" "$LOG.block"
    echo "--- run-yokai start $(date '+%F %T') $YOKAI_CMD $YOKAI_ARGS ---" >> "$LOG"
    if [ "${RUN_YOKAI_PANE:-1}" != 0 ] && [ -n "${REX_SESSION:-}" ] && [ -n "${REX_BLOCK:-}" ] \
       && command -v rex > /dev/null; then
      out=$(rex split -s "$REX_SESSION" -b "$REX_BLOCK" --split=right --ratio 40 --focus=false \
        --keep-open -c "$W" --json -- bash "$SELF" _run "$W" "$LOG" "$YOKAI_ARGS" "$YOKAI_CMD" pane) \
        || { echo "rex split failed: $out" >&2; exit 1; }
      printf '%s' "$out" | tr -d ' \n' | sed -n 's/.*"block_ids":\["\([^"]*\)".*/\1/p' > "$LOG.block"
      for _ in 1 2 3 4 5 6 7 8 9 10; do [ -f "$LOG.pid" ] && break; sleep 1; done
      [ -f "$LOG.pid" ] || { echo "pane opened but the wrapper did not start" >&2; exit 1; }
      echo "RUNNING $(cat "$LOG.pid") pane $(cat "$LOG.block")"
    else
      nohup bash "$SELF" _run "$W" "$LOG" "$YOKAI_ARGS" "$YOKAI_CMD" detached > /dev/null 2>&1 &
      for _ in 1 2 3 4 5; do [ -f "$LOG.pid" ] && break; sleep 1; done
      [ -f "$LOG.pid" ] || { echo "detached wrapper did not start" >&2; exit 1; }
      echo "RUNNING $(cat "$LOG.pid")"
    fi
    ;;
  status)
    status "${2:?log file}"
    ;;
  stop)
    LOG=${2:?log file}
    state=$(status "$LOG")
    case "$state" in
      UNVERIFIED) echo "UNVERIFIED: refusing to signal process" >&2; exit 1 ;;
      RUNNING*)
        pid=${state#RUNNING }
        verified "$LOG" "$pid" || { echo "wrapper identity changed" >&2; exit 1; }
        if [ ! -f "$LOG.exit" ]; then kill -TERM "$pid" || exit 1; fi
        for _ in 1 2 3 4 5 6 7 8 9 10; do
          [ "$(status "$LOG")" = "$state" ] || break
          sleep 1
        done
        ;;
    esac
    status "$LOG"
    ;;
  *) echo "usage: run-yokai.sh start|status|stop" >&2; exit 2;;
esac
