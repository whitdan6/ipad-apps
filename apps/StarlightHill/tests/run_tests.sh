#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/test_starlight"
mkdir -p "$ROOT/build"
clang -fobjc-arc -Os -Wall -Wextra -Wno-unused-parameter \
  -I"$ROOT" \
  -framework Foundation -framework Security -framework QuartzCore -framework CFNetwork \
  -o "$OUT" \
  "$ROOT/SHCourse.c" \
  "$ROOT/SHPhysics.c" \
  "$ROOT/SHWebSocket.m" \
  "$ROOT/SHMultiplayer.m" \
  "$ROOT/tests/test_starlight.m"
"$OUT"
node "$ROOT/tests/archive.cjs"
VP_DIR="${STARLIGHT_REF:-}"
if [ -n "$VP_DIR" ] && [ -d "$VP_DIR" ]; then
  "$OUT" --dump-ground > "$ROOT/build/ground_samples.json"
  "$OUT" --dump-packets > "$ROOT/build/packet_samples.json"
  (cd "$VP_DIR" && STARLIGHT_REF="$VP_DIR" npx --no-install tsx "$ROOT/tests/verify_parity.ts" "$ROOT/build/ground_samples.json" "$ROOT/build/packet_samples.json")
  node "$ROOT/tests/reference.cjs"
else
  node "$ROOT/tests/simulation.cjs"
fi
"$ROOT/tests/snapshots.sh"
node "$ROOT/tests/ios9_jsc.cjs"
node "$ROOT/tests/cup.cjs"
node "$ROOT/tests/room.cjs"
