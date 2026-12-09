#!/usr/bin/env bash
# Build a debug APK for testing on a phone. Usage: tools/build_android.sh
# Output: build/ghore-fera-debug.apk
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-$HOME/tools/godot/godot}"

mkdir -p build
"$GODOT" --headless --import >/dev/null 2>&1 || true
"$GODOT" --headless --export-debug "Android" build/ghore-fera-debug.apk
ls -lh build/ghore-fera-debug.apk
