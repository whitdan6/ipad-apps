# Swift on iOS 9.3.5 (armv7)

Verified on the iPad mini 1 on 2026-12-12. Flutter's Swift files compile with small
changes (on the fork, see [`../engine`](../engine/README.md)) and run on the device; `VSyncClient` delivered 60.0 fps.

## Recipe

| Part | Use | Why |
|---|---|---|
| Compiler | swift.org 5.6.3 | Last checked release with an armv7 iOS standard library (5.7.3 has none) |
| Runtime | `libswift*.dylib` from swift.org 5.1.5 | Built for iOS 7+, includes Foundation and UIKit. The 5.6.3 `libswiftCore` crashes on iOS 9 |
| SDK | iPhoneOS14.5.sdk | Its armv7 Swift interfaces accept a 9.0 target |
| C compiler, linker | Xcode 27 | With everything compiled as ARM, not Thumb |

1. `swiftc -target armv7-apple-ios9.0 -O -parse-as-library -runtime-compatibility-version none -wmo -emit-ir`
2. In the `.ll` file set the triple to `armv7-apple-ios9.0` and change `+thumb-mode` to `-thumb-mode`.
3. `clang -arch armv7 -mno-thumb -miphoneos-version-min=9.0 -c -x ir`
4. Link with `-L <5.1.5>/lib/swift/iphoneos -Wl,-rpath,@executable_path/fw` and ship the thin armv7 dylibs, signed with `ldid`.

## Gotchas

- **The Xcode 27 linker drops the Thumb bit on function pointers in data**, not just the entry point. Vtables then
  jump to Thumb code in ARM mode and crash. No Thumb code may be linked in, including prebuilt `.a` files such as
  `libswiftCompatibility50.a` (hence `-runtime-compatibility-version none`). `-ld_classic` is now ignored.
- Replacing a signed binary in place gives `Killed: 9`. Delete it first, then copy.
- For Flutter's bridging header, pass `-Xcc -Wno-non-modular-include-in-framework-module` and
  `-Xcc -Wno-error=non-modular-include-in-framework-module` when compiling outside its own build.
- `test/crash.c` prints registers and a backtrace on a crash; iOS wrote no crash log for command-line programs.

Toolchains: `https://download.swift.org/swift-<v>-release/xcode/swift-<v>-RELEASE/swift-<v>-RELEASE-osx.pkg`;
unpack with `pkgutil --expand-full` (no install needed).
