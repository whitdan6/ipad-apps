# Dart 3.13.2 on iOS 9.3.5 (armv7)

Verified on the iPad mini 1 on 2026-12-12: 32 checks in `test/probe.dart` (64-bit integers, doubles, SIMD, garbage
collection, isolates, timers, files, sockets, FFI calls and callbacks) and all 90 unit tests of the Whiting Games rules.
A hello program takes 0.04 s from start to exit; the 90 tests take 0.24 s.

The changes are on `TimWhiting/sdk`: `ios9-armv7` (3.15.0-252.0.dev) and `ios9-armv7-3.13.2`. The engine build uses the
first. The steps below build Dart alone, and were last run with the second.

## Certificates

iOS 9's own root list is outdated, so Dart uses a built-in list (made by `make-roots.py`) and BoringSSL checks the chain
and host name, as on Linux. Real sites were accepted and bad
certificates refused on 2026-12-12; don't repeat that on the iPad. Run `make-roots.py` again
from time to time: the list only changes when the app is rebuilt.

## Steps

1. Check out one of the branches above.
2. `gclient sync` its dependencies.
3. Put `iPhoneOS14.5.sdk` and `iPhoneOS9.3.sdk` from theos/sdks in `apps/.sdk`, then run `prepare-sdk.py` on the 9.3 one.
4. `build-runtime.sh`: about a minute on an M-series Mac.
5. `compile.sh in.dart out.dylib`.
6. Sign `xcodebuild/ProductIosARM/exe.stripped/dartaotruntime_product` with `ldid -S<entitlements>`, copy both files over,
   and run `./dartaotruntime_product out.dylib`.

## What the changes do

- Adds an armv7 iOS toolchain: ARM not Thumb, Xcode's linker (LLD has no armv7).
- Compiles with the 14.5 SDK but **links against the 9.3 SDK**, so anything iOS 9 lacks fails on the Mac.
- `build/ios9_compat` supplies `clock_gettime` and `clock_gettime_nsec_np`, the only missing functions.
- Leaves out `os_signpost` tracing.
- Turns hardware divide off by default for 32-bit iOS.

Two Dart bugs fixed:

- The FFI callback trampoline kept a value in R9 across calls, but R9 is not preserved in the iOS ABI.
- `HostCPUFeatures::Cleanup` freed a string constant, so programs crashed on exit.

`test/bt.c` is a library to load with `DYLD_INSERT_LIBRARIES`; it prints a backtrace on a crash.
