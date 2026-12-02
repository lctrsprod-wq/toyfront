#!/usr/bin/env bash
# T-012 spike: host + client on this machine, the host runs N dummy NPCs on the navmesh.
# Runs each sync mode in turn and prints the SPIKE lines. Usage:
#   GODOT_BIN=/path/to/Godot tools/npc_spike.sh [npcs=32] [seconds=25] [windowed=0]
set -uo pipefail
cd "$(dirname "$0")/.."
if [ -z "${GODOT_BIN:-}" ]; then echo "GODOT_BIN is not set." >&2; exit 2; fi
NPCS="${1:-32}"
SECONDS_RUN="${2:-25}"
WINDOWED="${3:-0}"
PORT=24700
LOG_DIR="reports/npc_spike"
mkdir -p "$LOG_DIR"
FAILED=0
for MODE in per_unit batched; do
  if [ "$WINDOWED" = "1" ]; then
    HOST_VIEW=(--resolution 960x540 --position 0,40); CLIENT_VIEW=(--resolution 960x540 --position 960,40)
  else
    HOST_VIEW=(--headless); CLIENT_VIEW=(--headless)
  fi
  SPIKE=(--spike-npcs="$NPCS" --spike-sync="$MODE" --port="$PORT")
  "$GODOT_BIN" --path . "${HOST_VIEW[@]}" -- --host --quit-after-seconds=$((SECONDS_RUN + 4)) "${SPIKE[@]}" >"$LOG_DIR/host_$MODE.log" 2>&1 &
  SERVER=$!
  sleep 2
  "$GODOT_BIN" --path . "${CLIENT_VIEW[@]}" -- --connect=127.0.0.1 --quit-after-seconds="$SECONDS_RUN" "${SPIKE[@]}" >"$LOG_DIR/client_$MODE.log" 2>&1
  wait "$SERVER"
  HOST_LINE=$(grep '^SPIKE' "$LOG_DIR/host_$MODE.log" | tail -1)
  CLIENT_LINE=$(grep '^SPIKE' "$LOG_DIR/client_$MODE.log" | tail -1)
  echo "[$MODE] host:   $HOST_LINE"
  echo "[$MODE] client: $CLIENT_LINE"
  grep -h -E 'SCRIPT ERROR|ERROR:' "$LOG_DIR"/*_"$MODE".log | head -10 || true
  if ! echo "$HOST_LINE" | grep -q "npcs=$NPCS " || ! echo "$CLIENT_LINE" | grep -q "npcs=$NPCS "; then FAILED=1; fi
  PORT=$((PORT + 1))
done
if [ "$FAILED" = "1" ]; then echo "NPC SPIKE: FAIL (logs in $LOG_DIR)"; exit 1; fi
echo "NPC SPIKE: DONE"
