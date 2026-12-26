# Jump n Bump (`com.whiting.jumpnbump`)

Native UIKit Jump n Bump for iOS 9.3.5 `armv7` (iPad mini 1st gen). Uses the classic `jumpbump.dat` sprites and level, plus a kid-safe community map subset.

See [`../../docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md) for shared platform build rules, and [`AI_README.md`](AI_README.md) for app notes.

## Features
- Solo vs AI, or Multipeer LAN host/join (up to 4 players; empty slots become AI)
- Landscape play with on-screen move and jump pads
- Classic map plus extra maps from the **Map** menu
- Home-screen icon: Jiffy from `rabbit.gob`
- Parental-control bar: remaining time, Parent PIN shared by the kids apps (`1234` default), shared daily limit, an optional app cap, and +15 Min Today. Kids can finish the current match before locking.

## Building
```bash
SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh
```
Outputs `com.whiting.jumpnbump_1.0.9_iphoneos-arm.deb` (gitignored). The build copies `assets/Icon.png` (76×76) and `assets/Icon@2x.png` (152×152).

## License
Jump n Bump assets and gameplay follow the original Brainchild Design / GPL lineage used by [jamsinclair/jumpnbump.js](https://github.com/jamsinclair/jumpnbump.js) and [fabiangreffrath/jumpnbump](https://github.com/fabiangreffrath/jumpnbump).
