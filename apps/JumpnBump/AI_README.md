# Jump n Bump — AI Developer & Deployment Guide

Native **UIKit** Jump n Bump for **iOS 9.3.5 armv7** (`com.whiting.jumpnbump`). Separate from the HTML Games pack.

See [`../../docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md) for shared platform build rules.

## Architecture
- Bundles classic **`jumpbump.dat`** from [jamsinclair/jumpnbump.js](https://github.com/jamsinclair/jumpnbump.js) (GPL lineage / Brainchild Design).
- Loads original **level.pcx**, **mask.pcx**, **menu.pcx**, **rabbit.gob** (72 frames / 4 colors), **numbers.gob**, **objects.gob**, **levelmap.txt**.
- Palette/mask/timing follow [fabiangreffrath/jumpnbump](https://github.com/fabiangreffrath/jumpnbump): `read_pcx` stores VGA 6-bit (`byte >> 2`), display expands `<< 2`; `put_pob` skips sprite pixels where mask ≠ 0; sim at 60 Hz.
- Renderer is a 400×256 paletted framebuffer, nearest-neighbour 2× (800×512), not per-frame `UIImage` scaling.
- Movement/collision is the original 16.16 `steer_players` snap (walls, ceilings, floors, springs, water). Classic DAT has **one** official map; menu **Map** picks that plus a kid-safe subset of jumpnbump.js community `.dat` levels in `assets/levels/`.
- **Solo vs AI** (1 human + 3 AI) or **Multipeer LAN** host/join (up to 4 humans; empty slots = AI).
- Service type: `jumpnbump-lan` (same Wi‑Fi / Personal Hotspot).
- Host is authoritative; joiners send `I|slot|L,R,U`; host broadcasts `T|…` state.

## Why not Games-pack HTML?
`jumpnbump.js` targets ES2018 + Preact/Vite — not UIWebView ES5. This app is a native shell that uses the **same DAT assets** for classic look.

## Build
```zsh
cd apps/JumpnBump
# assets/jumpbump.dat must exist (copied from upstream public/jumpbump.dat)
SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh
```
→ `com.whiting.jumpnbump_1.0.6_iphoneos-arm.deb`

Home-screen icons are `assets/Icon.png` (76×76) and `assets/Icon@2x.png` (152×152). `build_deb.sh` copies them into the app. `DEBIAN/postinst` runs `uicache` as `mobile`, never as root.

## Deploy
Install the built `.deb` on a kid iPad over SSH. Keep device addresses in the local fleet file, not in git. Skip the dedicated Bambu/P1S kiosk iPad. Do not start a Jump n Bump `dpkg` while another package is installing. After install, confirm `uicache` ran as `mobile`.

## Notes
- Landscape-only. Touch: ◀ ▶ pads + ▲ jump.
- First to **10** stomps wins (classic DAT scoring UI; kid-friendly target).
- Player slots: Dot, Jiffy, Fizz, Mijji.
- **1.0.2:** classic VGA palette + mask, paletted blit, 60 Hz timing.
- **1.0.3:** original 16.16 wall/floor/ceiling snaps so rabbits cannot stay inside tiles; both-direction hold keeps facing; AI uses original `cpu_move`. Classic DAT / fabiangreffrath/jumpnbump still have **one** official map. Menu **Map** also lists a kid-safe jumpnbump.js community subset (`assets/levels/*.dat`). Host sends the map in `START|humans|MAP|mapId|…`. iOS 9 has no `wc`/`awk` — verify maps with `ls` / `test -f`.
- **1.0.4:** home-screen icon is Jiffy (player slot 1, `rabbit.gob` idle frame) on classic sky/grass.
- **1.0.5:** parental-control bar with remaining time, Parent PIN (`1234` default), daily limit, and +15 Min Today. Kids can finish the current match before the lock screen.
- **1.0.6:** shared daily timer with a free number box for the shared day and a free number box for this app’s own cap.
