#!/bin/bash
# Configures out/ios_release_arm.
# usage: ENGINE_SRC=.../engine/src SWIFT_563=.../5.6.3 SWIFT_515_LIBS=.../swift/iphoneos ./configure.sh [release|profile]
# SWIFT_563 is the directory that holds the toolchain's usr/. A vpython3 that runs python3 must be on PATH.
set -euo pipefail
S="$(cd "$(dirname "$0")/../../apps/.sdk" && pwd)"; cd "$ENGINE_SRC"
RT="$(ls "$(xcode-select -p)"/Toolchains/XcodeDefault.xctoolchain/usr/lib/clang/*/lib/darwin/libclang_rt.ios.a | tail -1)"
# The fork's Dart has its own commit id, which would make it reject programs from the stock Dart compiler.
python3 flutter/tools/gn --ios --ios-cpu arm --runtime-mode "${1:-release}" --no-lto --no-rbe --no-prebuilt-dart-sdk \
  --gn-args="ios_device_sdk_path=\"$S/iPhoneOS14.5.sdk\"" --gn-args="ios_link_sdk_path=\"$S/iPhoneOS9.3.sdk\"" \
  --gn-args='ios_deployment_target="9.0"' --gn-args="ios_arm_compiler_rt=\"$RT\"" \
  --gn-args="swift_toolchain_path=\"$SWIFT_563\"" --gn-args="ios_swift_lib_paths=[\"$SWIFT_515_LIBS\"]" \
 --gn-args="verify_sdk_hash=false"
