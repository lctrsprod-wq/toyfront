#!/usr/bin/env bash
# Opens two game windows: one hosts, the other joins it.
#   GODOT_BIN=/Applications/Godot.app/Contents/MacOS/Godot tools/play_local.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GODOT_BIN:?GODOT_BIN is not set}"
PORT="${1:-24680}"
"$GODOT_BIN" --path . --resolution 960x540 --position 0,40 -- --host --port="$PORT" &
sleep 2
"$GODOT_BIN" --path . --resolution 960x540 --position 960,40 -- --connect=127.0.0.1 --port="$PORT" &
wait
