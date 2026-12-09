#!/usr/bin/env bash
# Run lint and unit tests headless. Usage: tools/test.sh
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-$HOME/tools/godot/godot}"
GDLINT="${GDLINT:-$HOME/tools/gdtoolkit-venv/bin/gdlint}"

"$GDLINT" game ui tests tools
# First run imports resources so scripts and fonts resolve.
"$GODOT" --headless --import >/dev/null 2>&1 || true
"$GODOT" --headless -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
