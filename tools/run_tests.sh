#!/usr/bin/env bash
# Imports assets (headless) and runs the GUT test suite. Exit code != 0 on failure.
# Usage: tools/run_tests.sh [extra GUT args, e.g. -gselect=test_save_manager]
set -euo pipefail
cd "$(dirname "$0")/.."
godot --headless --path . --import >/dev/null 2>&1 || true
godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json "$@"
