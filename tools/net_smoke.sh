#!/usr/bin/env bash
# Network smoke test: headless host + headless client. Passes when both saw 2 players at once (peak=2) and the client's lever toggle reached everyone (lever=on).
#   GODOT_BIN=/path/to/Godot tools/net_smoke.sh
set -uo pipefail
cd "$(dirname "$0")/.."
if [ -z "${GODOT_BIN:-}" ]; then echo "GODOT_BIN is not set." >&2; exit 2; fi
PORT="${1:-24690}"
LOG_DIR="reports/net_smoke"
mkdir -p "$LOG_DIR"
"$GODOT_BIN" --headless --path . -- --host --port="$PORT" --quit-after-seconds=10 >"$LOG_DIR/host.log" 2>&1 &
SERVER=$!
sleep 2
"$GODOT_BIN" --headless --path . -- --connect=127.0.0.1 --port="$PORT" --quit-after-seconds=6 --smoke-use-lever >"$LOG_DIR/client.log" 2>&1
wait "$SERVER"
HOST_LINE=$(grep '^SMOKE' "$LOG_DIR/host.log" | tail -1)
CLIENT_LINE=$(grep '^SMOKE' "$LOG_DIR/client.log" | tail -1)
echo "host:   $HOST_LINE"
echo "client: $CLIENT_LINE"
grep -h -E 'SCRIPT ERROR|ERROR:' "$LOG_DIR"/*.log || true
if echo "$HOST_LINE" | grep -q 'role=host .*peak=2.*lever=on' && echo "$CLIENT_LINE" | grep -q 'role=client .*peak=2.*lever=on'; then
  echo "NET SMOKE: PASS"; exit 0
fi
echo "NET SMOKE: FAIL (logs in $LOG_DIR)"; exit 1
