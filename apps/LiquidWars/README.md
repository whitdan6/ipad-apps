# Liquid Wars (`com.whiting.liquidwars`)

Native **UIKit + OpenGL ES 1.1** iPad app for jailbroken **iOS 9.3.5** (`armv7`). Separate from the HTML Games pack.

Port of [DerGoogler/liquid-wars](https://github.com/DerGoogler/liquid-wars) (Android 1.1.3, MIT).

**Platform bible:** [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md).

## Bundle

- **ID:** `com.whiting.liquidwars`
- **Version:** `1.1.6`
- **Deb:** `com.whiting.liquidwars_1.1.6_iphoneos-arm.deb` (gitignored; rebuild locally)

## Features

- Solo vs local AI (6 teams)
- LAN Host / Join via MultipeerConnectivity (same Wi‑Fi or Personal Hotspot) with a 4-digit Game ID
- Host assigns free teams to joiners; remaining teams stay AI; lockstep position sync
- Team / map / match-length / army size pickers
- Multi-touch army control (up to 5 fingers)
- Bundled map assets from upstream; no ads
- Parental-control bar: remaining time, Parent PIN (`1234` default), shared daily limit, an optional app cap, and +15 Min Today. Kids can finish the current match before locking.

## Build

```bash
SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh
```

Requires Xcode’s iPhoneOS SDK libc++ headers (the 14.5 SDK has none). Use `-mno-thumb`, LF-only entitlements, and the USTAR `.deb` packager.

## Deploy

Install the built `.deb` on a kid iPad over SSH. Keep device addresses in the local fleet file, not in git. Skip the dedicated Bambu/P1S kiosk iPad.

## License

Upstream engine/assets: MIT © 2024 Jimmy Böhm (Der_Googler). See `LICENSE`.
