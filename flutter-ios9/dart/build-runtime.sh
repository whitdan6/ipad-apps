#!/bin/bash
# Builds the iPad runtime and the Mac-hosted AOT compiler from a patched Dart checkout.
# usage: DART_SRC=path/to/dart/sdk DEPOT_TOOLS=path/to/depot_tools ./build-runtime.sh
set -euo pipefail
SDKS="$(cd "$(dirname "$0")/../../apps/.sdk" && pwd)"
RT="$(ls "$(xcode-select -p)"/Toolchains/XcodeDefault.xctoolchain/usr/lib/clang/*/lib/darwin/libclang_rt.ios.a | tail -1)"
export PATH="$DEPOT_TOOLS:$PATH" DEPOT_TOOLS_UPDATE=0
cd "$DART_SRC"
python3 tools/gn.py --mode=product --arch=arm --os=ios --no-rbe \
  --gn-args="ios_device_sdk_path=\"$SDKS/iPhoneOS14.5.sdk\"" \
  --gn-args="ios_link_sdk_path=\"$SDKS/iPhoneOS9.3.sdk\"" \
  --gn-args='ios_sdk_min="9.0"' \
  --gn-args='ios_enable_relative_sdk_path=false' \
  --gn-args="ios_arm_compiler_rt=\"$RT\""
buildtools/ninja/ninja -C xcodebuild/ProductIosARM dartaotruntime_product host_gen_snapshot
