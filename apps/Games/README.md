# Games (`com.browens.games`)

HTML5 game pack for jailbroken **iOS 9.3.5** iPads, wrapped in a native `UIWebView` shell with a parental-control bar (time left, Parent settings, +15 Min Today). Current wrapper version `1.1.6`. Parent settings have a shared daily limit and an optional Games cap. The shelf includes the original action games, puzzle games, Dragon Hop, Flamingo Run, Penguin Maze, and Eagle Dive.

**AI / build handoff:** see [`AI_README.md`](AI_README.md) (ES5 rules, sync, fleet deploy, full game list).  
**Platform bible:** [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md).

## Layout

- `public/` — game HTML/JS/CSS (must stay ES5-compatible)
- `ios/` — Objective-C wrapper + `build.sh` / entitlements
- `server.js` — optional local preview server

Do not introduce modern JS (`const`/`let`, arrow functions, `fetch`, `async/await`) in `public/` — iOS 9 WebKit will break.
