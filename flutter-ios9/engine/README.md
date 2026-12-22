# Flutter engine on iOS 9.3.5 (armv7)

| Branch (same name in `TimWhiting/flutter` and `TimWhiting/sdk`) | Base |
|---|---|
| `ios9-armv7` | Flutter master `51e4fc207fe`, Dart 3.15.0-252.0.dev (2026-12-12) |
| `ios9-armv7-3.47.2` (Dart: `ios9-armv7-3.13.2`) | Flutter 3.47.2, Dart 3.13.2 |

Verified on the iPad mini 1 on 2026-12-12 with `ios9-armv7`: `test/counter.dart` animates at 60 fps, `test/abi.dart`
passes, `test/flylo.dart` has no gap over 30 ms. Release (AOT) builds only.

## Build

1. Check out `ios9-armv7` of `TimWhiting/flutter` and run `gclient sync` (about 12 GB, needs Python 3.10 or newer).
   `DEPS` fetches the matching Dart branch, so there are no patches to apply.
2. `configure.sh`, then `ninja -C out/ios_release_arm flutter/shell/platform/darwin/ios:flutter_framework
   flutter/lib/snapshot:create_arm_gen_snapshot flutter/lib/snapshot:strong_platform`.
3. `build-app.sh` makes `build/Flutter9.app`: engine, Swift 5.1.5 libraries, Dart code and assets. Copy it to
   `/Applications` on the iPad, run `uicache` as `mobile`, and allow `dev.flutter9.test` if a profile lists allowed apps.
   The iPad must be unlocked to open an app.

## Update to a newer Flutter

1. Rebase the Dart commits onto the `dart_revision` in the new `DEPS`, and push them.
2. Rebase the Flutter commit, and set the Dart entry in `DEPS` to the new Dart commit.
3. Build. Missing symbols at the final link are functions iOS 9 lacks: add them to `ios9_sdk_compat.cc` or `ios9_compat.c`.
4. Run `list-new-api-uses.py` and check every method in it against `ios9_uikit_compat.mm`. The linker can't see these;
   a missed one crashes at startup (`supportsMultipleScenes` did).
5. Run the three tests above. If Dart's certificate code changed, read the change. Don't connect the iPad to
   bad-certificate test sites.

SDKs and Swift toolchains: see [`../swift`](../swift/README.md) and [`../dart`](../dart/README.md).

## How it works

| Part | Change |
|---|---|
| Newer UIKit names | `ios9_sdk_compat.h` declares what the 14.5 SDK lacks; `ios9_sdk_compat.cc` defines missing constants |
| Newer UIKit methods | `ios9_uikit_compat.mm` adds them at startup when the system lacks them, including a stand-in window scene. Flutter's own call sites stay as they are |
| Newer UIKit classes | Weak references (`-U`), nil on iOS 9 |
| Drawing | `ios_context_gl_impeller`, `ios_surface_gl_impeller`: 4x antialiased framebuffer, resolved into a `CAEAGLLayer` |
| Dart calls into C | See below |

## Gotchas

- `verify_sdk_hash=false`: the fork's Dart commit id differs from the stock compiler's, so programs would be refused
  with a bare `ApiError`.
- **Glyph atlas:** the GPU driver reprocesses the whole texture for each glyph added when its size is a power of two
  (80 ms at 1024x256). The atlas is 1020 wide, and text scales are rounded so animations reuse glyphs.
- **32-bit iOS passes arguments by older rules than other ARM systems.** 8-byte values have no extra alignment and can be
  split between R3 and the stack. Dart assumed otherwise, so most drawing calls got garbage. `test/abi.dart` checks this.
- Flutter's build hides warnings about calls that are too new for iOS 9. Use `list-new-api-uses.py`.
- `@available` is reimplemented in `build/ios9_compat`, because the prebuilt version is Thumb code.
- Check after each build: `nm -m libFlutter.dylib | grep -c Thumb` must print 0.

## Not supported or not tested

- Camera and video textures. Platform views and rotation are untested.
- Debug builds and hot reload.
- Antialiasing inside offscreen layers (opacity groups, blurs).
