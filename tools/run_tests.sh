#!/usr/bin/env bash
# Runs GdUnit4 tests. Usage:
#   GODOT_BIN=/path/to/Godot tools/run_tests.sh [res://tests/...]
#   HEADLESS=1 tools/run_tests.sh            # no window (CI); UI input tests are unreliable here
# macOS example: GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -z "${GODOT_BIN:-}" ]; then
  echo "GODOT_BIN is not set. Point it to the Godot 4.7.2 executable." >&2
  exit 2
fi

TARGET="${1:-res://tests}"
EXTRA=()
if [ "${HEADLESS:-0}" = "1" ]; then
  EXTRA=(--headless --ignoreHeadlessMode)
fi

# Make sure the import cache (.godot/) and class_name registry exist on a fresh clone.
"$GODOT_BIN" --headless --path . --import >/dev/null 2>&1 || true

bash addons/gdUnit4/runtest.sh --godot_binary "$GODOT_BIN" -a "$TARGET" -c ${EXTRA[@]+"${EXTRA[@]}"}
