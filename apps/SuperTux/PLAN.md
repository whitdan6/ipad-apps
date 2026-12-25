# SuperTux 0.1.3 (iOS 9.3.5 iPad mini 1st Gen)

- **Bundle ID:** `com.whiting.supertux` (whitelisted in `kid-ipad.mobileconfig`)
- **Target:** `iPad2,5` (iOS 9.3.5, 32-bit `armv7`, 512 MB RAM, 1024×768 landscape-only)
- **Source:** Authentic classic SuperTux `v0.1.3` C++98 engine ([SuperTux/supertux](https://github.com/SuperTux/supertux), tag `v0.1.3`), compiled with `-DNOOPENGL -std=gnu++98` and a lightweight SDL 1.2 + `SDL_image` + `SDL_mixer` shim (`sdl_shim/`).
- **Display:** 640×480 32-bit straight-alpha BGRA software surface (`SDL_Surface`), double-buffered, presented to a fullscreen `CALayer` at exact 4:3 (`1024×768`, no letterboxing).
- **Images:** `IMG_Load` decodes PNG/JPG via `ImageIO`/`CoreGraphics` and un-premultiplies alpha into 32-bit BGRA. `icon.xpm` is safely skipped (iOS uses `Icon.png`/`Icon@2x.png`).
- **Audio:** Single `AudioQueue` (22050 Hz stereo 16-bit PCM) mixing 16 WAV SFX channels (`Mix_LoadWAV`/`Mix_PlayChannel`/`Mix_SetPanning`) plus FastTracker II `.mod` (`.xm`) music via single-header `vendor/jar_xm.h`. `credits.ogg` returns a silent handle to save 1.5 MB and avoid Ogg Vorbis decode.
- **Controls:** Same chrome and placement as Tux Racer: 36pt top bar (time badge, Pause, Parent), ◀ ▶ steer pad, JUMP over DOWN | RUN. UP sits above the steer pad for the world map and menus. Menus stay tappable.
- **Backtracking:** Ordinary levels scroll both ways, so Tux can walk back as well as forward. Auto-scroll levels stay one-way. Enemies and power-ups left behind stay in place until the camera returns.
- **Saves:** `HOME` set to `NSDocumentDirectory` before starting `supertux_main` so `~/.supertux/save` persists. `chdir` to bundle `resourcePath` so `./data` resolves.
- **Level Editor:** Stubbed (`leveleditor_stub.cpp`) so `leveleditor.cpp` is omitted.
- **Parental controls:** Daily time limit (default 60 min), PIN `1234`, Parent button, lock immediately when time is up. Settings: 30/45/60/90/Unlimited, +15 Min Today, Reset Today, Change PIN.
