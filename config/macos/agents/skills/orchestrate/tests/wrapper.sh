#!/usr/bin/env bash
# Exercise wrapper identity and completion locally without Yokai or Rex.
set -euo pipefail
run="$(cd "$(dirname "$0")/../scripts" && pwd)/run-yokai.sh"
tmp=$(mktemp -d)
trap 'touch "$tmp/release"; wait || true; rm -r "$tmp"' EXIT
export RUN_YOKAI_PANE=0 YOKAI_CMD=true
log="$tmp/run"

# Hold the final log write after the wrapper records its exit code.
cat > "$tmp/tee" <<'MOCK'
#!/usr/bin/env bash
for ((i=0; i<100; i++)); do
  [ ! -f "$PWD/release" ] || exit 0
  sleep 0.1
done
exit 1
MOCK
chmod +x "$tmp/tee"
PATH="$tmp:$PATH" bash "$run" _run "$tmp" "$log" --headless true detached &
wrapper=$!
for ((i=0; i<50; i++)); do [ ! -f "$log.exit" ] || break; sleep 0.1; done
[ -f "$log.exit" ]
[ "$(bash "$run" status "$log")" = "RUNNING $wrapper" ]
if bash "$run" start "$tmp" "$log"; then exit 1; fi
(sleep 1; touch "$tmp/release") &
[ "$(bash "$run" stop "$log")" = "EXITED 0" ]
wait "$wrapper"

# A reused PID must never receive a signal, with or without an exit record.
sleep 15 &
other=$!
echo "$other" > "$log.pid"
[ "$(bash "$run" stop "$log")" = "EXITED 0" ]
mv "$log.exit" "$log.saved"
[ "$(bash "$run" status "$log")" = UNVERIFIED ]
if bash "$run" stop "$log"; then exit 1; fi
kill -0 "$other"
kill "$other"
