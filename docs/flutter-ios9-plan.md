# Plan: current Flutter on the iPad mini 1 (iOS 9.3.5)

Drafted 2026-12-12. **Whiting Games runs on the iPad, on Flutter master as of 2026-12-12.** Offline play and computer players remain.

## Goal

Run the Whiting Games Flutter app on `iPad2,5` (armv7, A5, 512 MB, OpenGL ES 2, no Metal),
using current Flutter and Dart, with one copy of the game rules and Flutter's Swift kept as Swift.

Release (AOT) builds only at first. Out of scope: App Store, hot reload, platform views, camera,
Google sign-in, and devices other than the iPad mini 1.

Base: first Flutter 3.47.2, now Flutter master. Branches: [`flutter-ios9/engine`](../flutter-ios9/engine/README.md).

## What is known

| Area | Finding | Source |
|---|---|---|
| Flutter armv7 iOS | Removed April 2022 (`d4bfb01336c`, first stable after 3.0) | git history |
| OpenGL on iOS | Removed July 2022 (`352bf98b3f0`, 875 lines) | git history |
| Skia on iOS | Removed February 2025 (`90d7ced2e79`) | git history |
| Minimum iOS | `ios_deployment_target = "15.0"` | `build/config/darwin/darwin_sdk.gni` |
| Dart arm32 iOS | Calling convention, frame pointer, softfp and `Abi.iosArm` still present | `constants_arm.h`, `abi.dart` |
| Dart on A5 | iOS code assumes hardware integer divide; A5 has none. Use `--no-use-integer-division` for both the compiler and runtime | `cpu_arm.cc` |
| Impeller GLES | Present, has ES 2 paths (version checks for ES 3), off for iOS | `impeller/tools/args.gni` |
| No-op surface | `ios_context_noop` / `ios_surface_noop` let the engine start without drawing | `shell/platform/darwin/ios` |
| Objective-C for iOS 9 | Xcode 27 clang with the 14.5 SDK works (our four apps) | this repo |

## Swift

Flutter 3.47 has about 1,100 lines of Swift in its iOS code, in 9 files used by the iOS build, with most of it added in 2026.
It is plain Swift: classes, enums, closures, `@objc`. No async, actors or macros.

Current state of compilers for 32-bit iOS:

| Compiler | Accepts armv7 target | Has armv7 standard library |
|---|---|---|
| Xcode 27 (Swift 6.4.2) | Yes | No |
| swift.org 5.7.3 | not checked | No (arm64 only) |
| **swift.org 5.6.3** | **Yes** | **Yes** (`libswiftCore` is armv7, armv7s, arm64, arm64e) |

**Solved.** Compile Flutter's Swift with the 5.6.3 compiler, ship the 5.1.5 runtime libraries, and build everything as ARM
rather than Thumb. All nine Swift files used by the iOS build compile with a small patch, stay in Swift, and run on the iPad.
Recipe and test: [`flutter-ios9/swift`](../flutter-ios9/swift/README.md).

Wired into `build/toolchain/darwin/swiftc.py` and running inside the real engine.

## Stages

Each stage ends in something that runs on the iPad. Stop and rethink if a gate fails.

### 0. Swift check: PASSED 2026-12-12
- Flutter's `VSyncClient` ran at 60.0 fps on the iPad, with stand-ins for the engine classes.
- Lesson for every later stage: the Xcode 27 linker breaks Thumb code, so Dart, Skia-derived code, ICU and all other
  static libraries must be built as ARM, or a different linker found.

### 1. Dart on the iPad: PASSED 2026-12-12
- Dart 3.13.2 runs on the iPad, and all 90 Whiting Games rule tests pass there. Scripts and details:
  [`flutter-ios9/dart`](../flutter-ios9/dart/README.md).
- Reuse for the engine: link against the 9.3 SDK to catch functions iOS 9 lacks.
- Not tested: debug builds and hot reload (these need a JIT).

### 2. Engine builds and starts, no drawing: PASSED 2026-12-12
- 60.0 frame callbacks per second. Scripts and details: [`flutter-ios9/engine`](../flutter-ios9/engine/README.md).
- `gclient` checkout of the engine at the pinned revision, on a fork branch.
- Add an iOS `arm` CPU to `flutter/tools/gn` and the toolchain files; target iOS 9.0; `-mno-thumb` everywhere (see stage 0).
- Route `.swift` files to the 5.6.3 compiler in `build/toolchain/darwin/swiftc.py`.
- Guard newer features: scenes, pointer and edit-menu interactions, notifications, safe areas.
- Use the no-op surface. Run a Dart `main()` that logs frames.
- **Gate:** the engine starts in a normal iOS app and Dart logs 60 frame callbacks per second.

### 3. Drawing: PASSED 2026-12-12
- The counter app draws, takes touches, animates at 60 fps (45-48 while tapping) and uses about 35 MB.
- Found on the way: Dart passed arguments to C by the wrong rules for 32-bit iOS. Fixed in the Dart fork.
- Small separate app first: an ES 2 `CAEAGLLayer` context and a triangle through Impeller.
- Turn on `impeller_enable_opengles` for iOS. Add `ios_context_gl_impeller` and `ios_surface_gl_impeller`, using the
  removed `ios_render_target_gl.mm` for the layer code and Android's GL Impeller files for the Impeller side.
- Make `FlutterView`, `FlutterOverlayView` and texture code choose GL instead of Metal.
- Check what the GPU lacks (framebuffer fetch, multisampling, texture formats, shader precision).
- **Gate:** the Flutter counter app draws, responds to touch, and stays under about 150 MB.

### 4. Packaging: DONE 2026-12-12 (`flutter-ios9/whiting-games/build.sh`, copied to the iPad over SSH; no `.deb`)
- Build the Flutter app's AOT code directly and reuse this repo's `.deb` packaging rather than `flutter build ios`.
- Bundle the engine, Swift libraries, assets and ICU data. The system partition has about 100 MB free, so keep large files on the data partition.

### 5. Whiting Games: online play works, offline play not started
- Add an iOS entry point without Google sign-in.
- Replace `soundpool` and other plugins that need newer iOS.
- Finish `OnDeviceRoundService` (marked incomplete) for offline play, and add computer players in Dart. The existing `bots.js` is the reference.
- Tune memory and frame rate; test all four games.

Total guess: 4-7 weeks if the gates pass. Stages 0 and 1 show early whether that is realistic.

## Keeping it maintainable

- Keep all changes behind one GN argument (for example `flutter_ios_legacy`) and in new files where possible.
- Update only to stable Flutter releases, when the app needs it.
- Stage 1 is useful even if the rest stops: the same Dart rules could drive the existing iOS 9 app.
