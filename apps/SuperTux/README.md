# SuperTux (`com.whiting.supertux`)

iOS 9.3.5 (`armv7`, iPad mini 1st Gen / `iPad2,5`) port of classic [SuperTux 0.1.3](https://github.com/SuperTux/supertux/tree/v0.1.3), with built-in parental time limits.

See [`../../docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md) for shared platform build rules.

## Features
- Native UIKit app running the C++98 SuperTux 0.1.3 engine in software rendering (`-DNOOPENGL`), landscape (`1024×768`).
- The 640×480 game surface is presented on a `CALayer` at 4:3.
- SDL 1.2, SDL_image, and SDL_mixer are replaced by an iOS shim (`sdl_shim/`): ImageIO decodes images, and AudioQueue mixes sound effects and FastTracker music through `vendor/jar_xm.h`.
- **Controls:** Same placement as Tux Racer. The 36pt top bar has the time badge, Pause, and Parent. The left side has the ◀ ▶ steer pad, with UP above it for the world map and menus. The right side has JUMP over DOWN and RUN. Menus can also be tapped.
- **Parental controls:** Shared daily timer (default 60 min/day) plus an optional SuperTux cap, and one parent PIN shared by the kids apps (default PIN `1234`, `+15 Min Today`, `Reset Today`, `Change PIN`). When the day’s time is up, SuperTux shows a Time is up notice.
- Current source version: `1.0.8`.

## Building
```bash
./build_deb.sh
```
Outputs `com.whiting.supertux_1.0.8_iphoneos-arm.deb` (gitignored). The build uses `iPhoneOS14.5.sdk` and `ldid`. Pass `SDK=/path/to/iPhoneOS14.5.sdk` if the SDK is elsewhere.

## License
- SuperTux engine and game data: **GNU GPLv2**. See [`Resources/COPYING`](Resources/COPYING).
- `vendor/jar_xm.h`: WTFPL, as stated in the file header.

## 1.0.3
- Fixed a launch crash: the active-state setter assigned through `self.appActive`, which called itself until the stack overflowed.

## 1.0.8
- Shared daily timer with a free number box for the shared day and a free number box for this app’s own cap. SuperTux 1.0.4 back-scroll is unchanged.
