#!/bin/bash
# Compiles a Dart program to a signed armv7 library for dartaotruntime on the iPad.
# usage: DART_SRC=... FLUTTER=path/to/flutter [PACKAGES=package_config.json] ./compile.sh in.dart out.dylib
set -euo pipefail
SDK="$(cd "$(dirname "$0")/../../apps/.sdk/iPhoneOS14.5.sdk" && pwd)"
D="$FLUTTER/bin/cache/dart-sdk"; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
"$D/bin/dartaotruntime" "$D/bin/snapshots/gen_kernel_aot.dart.snapshot" --aot --target-os ios \
  --platform "$D/lib/_internal/vm_platform_product.dill" -Ddart.vm.product=true \
  ${PACKAGES:+--packages="$PACKAGES"} -o "$T/a.dill" "$1"
"$DART_SRC/xcodebuild/ProductIosARM/clang_arm64/gen_snapshot_product" \
  --snapshot_kind=app-aot-assembly --assembly="$T/a.S" "$T/a.dill"
CC=(clang -target armv7-apple-ios9.0 -isysroot "$SDK" -mno-thumb -Wno-incompatible-sysroot)
"${CC[@]}" -c "$T/a.S" -o "$T/a.o"
"${CC[@]}" -dynamiclib -install_name "@rpath/$(basename "$2")" "$T/a.o" -o "$2"
ldid -S "$2"
