# Tux Racer (iOS 9.3.5)

- **Bundle ID:** `com.whiting.tuxracer`
- **Target:** iPad mini 1st Gen (`iPad2,5`, iOS 9.3.5, `armv7`, 512 MB RAM), Landscape (`1024x768`).
- **Upstream:** `https://github.com/laurie-bradshaw/tuxracer-touch` (GPLv2, C++ + OpenGL ES 1.1).
- **Build:** `iPhoneOS14.5.sdk` + Xcode `c++/v1` headers, `-arch armv7 -mno-thumb -miphoneos-version-min=9.3 -fobjc-runtime=ios-9.3 -Wl,-ld_classic -DUSE_GLES1`.

## Architecture
- `src/ios_shims/`: Thin headers shadowing `GLES/gl.h`, `SDL2/*`, `ubuntu/.../accelerometer.h`, `ft_font.h`, `winsys.h`, `states.h`, `audio.h`.
- `src/overrides/`:
  - `opengles.cpp`: upstream immediate-mode shim with `malloc`/`realloc`/`free` and `GL_FLOAT` `glRectf` fixes.
  - `textures.cpp`: `lodepng` exact RGBA loader (fixes 64 MB `elev.png` allocation and non-p2 upload skew).
  - `game_config.cpp`: iOS bundle `data/` + `Documents/TuxRacer` config path.
  - `winsys.cpp`, `states.cpp`: `CADisplayLink`-driven loop with clamped `time_step`.
  - `audio_ios.mm`: `AVAudioPlayer` SFX (`.wav`) + music (`.m4a` transcoded from `.ogg` at build time), system pause hook.
  - `ft_font_ios.mm`: CoreText + CoreGraphics `GL_ALPHA` glyph atlas with GL state save/restore.
  - `tux_bridge.cpp`: C bridge to UIKit.
- `src/`:
  - `EAGLView`: `CAEAGLLayer` + `kEAGLRenderingAPIOpenGLES1` + `GL_DEPTH24_STENCIL8_OES` depth/stencil + `CADisplayLink` (30 fps).
  - `TimeLimitManager`, `TuxParentTimeSettingsViewController`: same 60 min/day parental controls (PIN `1234`, finishes current race before locking).
  - `RootViewController`: 36pt top bar (`time badge`, `Touch/Tilt` toggle, `Pause`, `Parent`), `EAGLView`, translucent racing touch pads, `CMMotionManager` tilt input, and lock overlay.
