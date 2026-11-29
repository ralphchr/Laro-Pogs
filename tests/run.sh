#!/usr/bin/env bash
# Import the project, run every test, and fail on any script error (parse or runtime).
# Usage: GODOT=/path/to/godot bash tests/run.sh
set -uo pipefail
GODOT="${GODOT:-godot}"

"$GODOT" --headless --path . --import > import.log 2>&1 || { cat import.log; exit 1; }
"$GODOT" --headless --path . --script res://tests/run_tests.gd 2>&1 | tee test.log
status=${PIPESTATUS[0]}

# Godot only prints runtime errors; it does not stop the test, so catch them here.
if grep -E "SCRIPT ERROR|Parse Error|Failed to load script|Compile Error" import.log test.log; then
  echo "Script errors found above."
  exit 1
fi
exit "$status"
