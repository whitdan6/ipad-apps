# Arcade Games (`com.whiting.arcadegames`)

Standalone iOS 9.3.5 iPad app (32-bit `armv7`, 512 MB RAM) wrapping 11 classic arcade HTML5 Canvas games from `juliensimon/browser-games` (1971–1981, excluding Gun Fight), transpiled to strict ES5 with iPad multi-touch controls.

## Games Included (11)
- Computer Space (1971) — 4:3, rotate + thrust + fire
- Pong (1972) — 8:5, up/down paddles
- Breakout (1976) — 876:600, left/right + serve
- Space Invaders (1978) — 7:8, left/right + auto-fire
- Galaxian (1979) — 7:8, left/right + auto-fire
- Asteroids (1979) — 4:3, rotate + thrust + fire + hyperspace
- Lunar Lander (1979) — 4:3, rotate + thrust + abort + mode select
- Pac-Man (1980) — 7:9, 4-way D-pad + canvas swipe
- Centipede (1980) — 15:16, 4-way D-pad + auto-fire
- Missile Command (1980) — 256:231, direct touch aim/fire + 3 silo buttons
- Defender (1981) — 73:60, 4-way D-pad + bomb + hyperspace + fire

## Architecture
- `src/AppDelegate.h/.m` — full-screen black window, disables idle timer.
- `src/RootViewController.h/.m` — full-screen `UIWebView` loading `www/index.html`, all 4 iPad orientations, no scroll bounce, `delaysContentTouches = NO`, status bar hidden, `file://` navigation only.
- `Resources/www/index.html` — retro launcher menu with lightweight JPEG thumbnails (~57 KB total), no CSS Grid.
- `Resources/www/arcade-compat.js` — strict ES5 iOS 9.3.5 polyfills (`Object.values`, etc.), safe `localStorage`, Web Audio touch unlock + mute, `webkitImageSmoothingEnabled` mirror, `shadowBlur` toggle (off by default for 60 FPS on iPad mini 1), runtime error banner.
- `Resources/www/arcade-touch.js` — responsive JS aspect-ratio canvas fitter, top bar (`ARCADE`, `START`, optional `GLOW`, `SFX`), per-game multi-touch control dock with thumb-slide D-pad and auto-fire repeat.
- `Resources/www/games/<slug>/` — wrapper `index.html` + Babel-transpiled strict ES5 `game.js`.

## Memory & iOS 9.3.5 Notes
- Total bundle web assets < 850 KB; one game loaded at a time.
- No external network requests or external links.
- No CSS Grid, `gap`, or `aspect-ratio`; strict ES5 verified with `acorn`.
