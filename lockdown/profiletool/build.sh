#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-$ROOT/../../apps/.sdk/iPhoneOS14.5.sdk}"
mkdir -p "$ROOT/build"
clang -arch armv7 -mno-thumb -miphoneos-version-min=9.3 -fobjc-runtime=ios-9.3 \
  -fobjc-arc -fno-modules -Os -isysroot "$SDK" -framework Foundation \
  -Wl,-ld_classic -o "$ROOT/build/profiletool" "$ROOT/main.m"
/opt/homebrew/bin/ldid -S"$ROOT/entitlements.plist" "$ROOT/build/profiletool"
