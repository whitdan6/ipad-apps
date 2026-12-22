# Tux Racer (`com.whiting.tuxracer`)

iOS 9.3.5 (`armv7`, iPad mini 1st Gen / `iPad2,5`) port of [laurie-bradshaw/tuxracer-touch](https://github.com/laurie-bradshaw/tuxracer-touch) (Extreme Tux Racer, OpenGL ES 1.1, GPLv2), with built-in parental time limits.

See [`../../docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md) for shared platform build rules.

## Features
- Native OpenGL ES 1.1 (`CAEAGLLayer` + `GL_DEPTH24_STENCIL8_OES`), landscape (`1024×768`), 30 fps `CADisplayLink`.
- Replaces SDL2 / SDL2_image / SDL2_mixer / FreeType2 / `libubuntu_application_api` with thin iOS shims (`src/ios_shims/` & `src/overrides/`):
  - `lodepng` exact RGBA decoding (fixes upstream 64 MB `elev.png` allocation on 512 MB RAM and non-power-of-2 texture upload skew).
  - CoreText + CoreGraphics `GL_ALPHA` glyph atlas for bundled `.ttf` fonts.
  - `AVAudioPlayer` SFX (`.wav`) and hardware-decoded AAC music (`.m4a`, converted from upstream `.ogg` at build time via `stb_vorbis` + `afconvert`).
- **Controls:** Toggle between **Touch** (drag-friendly `◀`/`▶` steer pad + `FAST` / `BRAKE` / `JUMP`) and **Tilt** (`CMMotionManager` accelerometer + `JUMP`) from the top bar, plus a `Pause` button while racing.
- **Parental controls:** Same `TimeLimitManager` + `TuxParentTimeSettingsViewController` used across the repo — default 60 min/day limit, finishes the current run before locking, PIN-gated settings (default PIN `1234`, 30/45/60/90/Unlimited, `+15 Min Today`, `Reset Today`, `Change PIN`). Pauses rendering and audio while locked or when Parent Settings is open.

## Building
1. Clone upstream once (kept outside this repo to avoid committing 36 MB of assets):
   ```bash
   git clone --depth 1 https://github.com/laurie-bradshaw/tuxracer-touch.git "../../../../source code/tuxracer-touch"
   ```
   *(Or pass `UPSTREAM_DIR=/path/to/tuxracer-touch` to `./build_deb.sh`.)*
2. Run:
   ```bash
   ./build_deb.sh
   ```
   Outputs `com.whiting.tuxracer_1.0.0_iphoneos-arm.deb` (gitignored).

## License
- Upstream Extreme Tux Racer / `tuxracer-touch` engine & assets: **GNU GPLv2** (`LICENSE.GPLv2`).
