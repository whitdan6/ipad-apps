#!/bin/bash
# Usage: snapshots.sh [folder for pictures]. The parts are independent.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
clang -fobjc-arc -Wall -Wno-deprecated-declarations -Os -I. tests/snapshot.m SHModels.m SHCourse.c -framework AppKit -framework SceneKit -framework JavaScriptCore -framework Metal -lz -o build/snapshot
pids=()
for part in hill race summit cup; do
  build/snapshot "$part" "$@" &
  pids+=($!)
done
for pid in "${pids[@]}"; do wait "$pid"; done
