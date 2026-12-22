# AI & Developer Guide: Building iOS 9.3.5 iPad Apps on This Mac

> **Repo note:** This guide lives at `docs/AI_README_FIRST.md`. App sources are under `apps/<Name>/`.
> The SDK is **not** committed (large); place `iPhoneOS14.5.sdk` locally and point `SDK=` at it.


Read this file first before compiling, packaging, or deploying any app for primary iPads.

## 1. Target Hardware & Limitations (iPad mini 1st Gen — `iPad2,5`, iOS 9.3.5)

- **Architecture:** 32-bit `armv7` only (no `arm64`).
- **RAM:** **512 MB total.** Keep in-app memory minimal. Avoid heavy frameworks, large in-memory image caches, or background threads. Offload heavy work (MQTT, API polling, computer vision, file parsing) to a server/bridge (e.g., the always-on Windows 11 PC at `<LAN_HOST>`).
- **Screen Size:** **768 × 1024 points** (portrait) / **1024 × 768 points** (landscape). With a 20pt status bar + 44pt navigation bar, usable portrait height is **960pt**. Keep kiosk/controller UIs compact enough to fit in `<= 940pt` with zero scrolling.
- **Browser / WebView:** iOS 9 WebKit only supports **ES5 JavaScript** (no `const`/`let`, arrow functions, `fetch()`, `async/await`, or CSS Grid). Prefer native Objective-C/UIKit (`NSURLSession`, `NSJSONSerialization`) or ES5 `XMLHttpRequest`.

## 2. Compiling on This Mac (Without Full Xcode)

- **SDK:** Use `iPhoneOS14.5.sdk` (keep a local copy next to the monorepo or from `theos/sdks` — **not committed to git**) — do **not** use `iPhoneOS9.3.sdk` with modern macOS `ld-prime` because old TBD v1/v2 stubs trigger `built for 'iOS-simulator'` linker errors.
- **Required `clang` flags:**
  ```bash
  clang -arch armv7 \
    -mno-thumb \
    -miphoneos-version-min=9.3 \
    -fobjc-runtime=ios-9.3 \
    -fobjc-arc \
    -fno-modules \
    -Os \
    -isysroot "$SDK" \
    -framework Foundation -framework UIKit -framework CFNetwork -framework CoreGraphics \
    -o AppBinary *.m
  ```
- **CRITICAL (`-mno-thumb`):** Modern Xcode's `ld-prime` drops the `+1` Thumb bit on `LC_MAIN` (`entryoff`), causing `EXC_BAD_ACCESS (SIGSEGV)` at `_main` on iOS 9.3.5. Always pass `-mno-thumb`.
- **Symbol Check:** Verify no iOS 13+ runtime symbols leaked in:
  ```bash
  nm -gU AppBinary | grep -E 'objc_alloc|objc_opt_' && exit 1
  ```
- **Code Signing (`ldid`):**
  ```bash
  /opt/homebrew/bin/ldid -Sentitlements.plist AppBinary
  ```
  `entitlements.plist` **must** include:
  - `platform-application` = `true`
  - `com.apple.private.security.no-sandbox` = `true`
  - `com.apple.private.security.no-container` = `true`
  - **Unix LF only** — CRLF (`\r\n`) in the plist embeds into the `ldid` blob and iOS 9 kills the app at launch with `OSUnserializeXML: syntax error near line 1` (KidColoring 1.0.3 crash, fixed in 1.0.4).

## 3. Packaging `.deb` Files for iOS 9.3.5 `dpkg`

- **Do NOT use macOS `bsdtar` directly** — even with `COPYFILE_DISABLE=1`, it writes `LIBARCHIVE.xattr.com.apple.provenance` PAX headers that cause iOS 9 `dpkg` to fail with `corrupted filesystem tarfile`.
- **Do NOT use macOS BSD `ar -rc`** — it runs `ranlib` and injects `__.SYMDEF SORTED`, corrupting the `.deb`.
- Instead, build `control.tar.gz` and `data.tar.gz` using Python's `tarfile` with `format=tarfile.USTAR_FORMAT` (`root:wheel` ownership, `pax_headers.clear()`), and write the outer `!<arch>\n` `.deb` archive in Python (see `apps/P1S-Controller/ipad-app/build_deb.sh`).

## 4. SSH Deployment & iOS 9 Shell Quirks

- **SSH Options:** iOS 9 OpenSSH requires legacy RSA flags:
  ```bash
  ssh -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa root@<IP>
  ```
- **Fleet:** jailbroken iOS 9.3.5 iPads over SSH as `root`. Keep a local list of device IPs (not in git). Kid apps deploy to the kid fleet; skip the dedicated Bambu/P1S kiosk iPad.
- **Shell Gotchas:**
  - `head` and `basename` are **not installed** on iOS 9.3.5; use `cat`, `sed -n 1p`, or shell parameter expansion (`${p##*/}`).
  - `dpkg -i` `postinst` scripts that run `(uicache ... ) &` without redirecting stdout/stderr can keep SSH sessions open after `Setting up ...` finishes. Redirect `>/dev/null 2>&1` or handle timeouts in fleet deploy loops.
  - Crash logs are in `/var/mobile/Library/Logs/CrashReporter/`.
  - Run `uicache` as **`mobile`** (not `root`) in `DEBIAN/postinst` so icons appear without triggering the iOS 9 SpringBoard bug that exposes hidden system apps (`InCallService`, `iOS Diagnostics`): `(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &`. If that bug ever happens, fix it without rebooting via `su mobile -c /usr/bin/uicache; killall -9 SpringBoard`.
  - **`zsh` SSH/SCP gotcha on macOS:** Do **not** store flags in an unquoted `$SSH_OPTS` string (`zsh` does not word-split variables by default, causing `-i` to treat the entire string as an identity filename). Pass flags directly or use a `zsh` array `SSH_OPTS=(...)`. Use `scp -O` (legacy SCP protocol) for iOS 9 OpenSSH.
  - **Modern HTTPS / Let's Encrypt (`ISRG Root X1`) on iOS 9.3.5:** iOS 9 does not trust modern Let's Encrypt roots by default. Bundle `isrgrootx1.der` in the `.app` and evaluate it in `NSURLSessionDelegate` (`URLSession:didReceiveChallenge:completionHandler:`) via `SecTrustSetAnchorCertificates` (see `apps/KidChess/LichessClient.m`).
  - **Modern Auth0 / OAuth in iOS 9 `UIWebView`:** Modern Universal Login pages render a blank/black screen in iOS 9 `UIWebView` due to unsupported ES6+ JS, and `offline_access` is rejected unless enabled on the Auth0 API. Prefer a native token/API flow (`KidChess`) or a page fetched with a bundled trust root.
  - **App Timers on iOS 9.3.5:** Apple Restrictions profiles (`com.apple.applicationaccess`) have **no built-in app timers** (Screen Time was added in iOS 12). Cook `TimeLimitManager` + Parent PIN (`1234` default) into each kid app with `isGameInProgress` so kids can finish an active game/round before the lock screen appears.

## 5. GitHub & Cydia Distribution

- **Before pushing to a public GitHub repo:** Never commit `config.json`, `.bambu_token`, `*.log`, or personal SSH keys/IPs—use `.gitignore` and provide `config.example.json`.
- **Installing via Cydia:** Host a static GitHub Pages Cydia/APT repo containing `Packages`, `Packages.bz2`, `Release`, and `debs/*.deb` (generated with `dpkg-scanpackages -m debs /dev/null > Packages`), or attach `.deb` files to GitHub Releases for manual `dpkg -i` / Filza install.

## 6. Update Delivery & AI Maintenance Rules

- **One-Paste Updates Only:** Always give a single copy-paste PowerShell or Terminal block for updates rather than manual file-by-file instructions.
- **Preserve Windows 11 Config:** On Windows 11 (`C:\Users\<USER>\bambu_bridge\p1s-ipad-controller\p1s-ipad-controller`), extract update zips to `$env:TEMP` and copy only code files (`bridge.py`, `requirements.txt`, `static/`) so `config.json` and `.venv` are never overwritten.
- **Keep This Guide Current:** Whenever a new iOS 9.3.5 build, boot, SSH, or `.deb` issue is solved in future sessions, append the fix here (and save it to AI memory) so the same issue is never debugged twice.

## 7. Apps Index (`apps/`)

### P1S-Controller (`com.whiting.p1scontroller`)
- **Path:** `apps/P1S-Controller/` (`ipad-app/` + `windows-bridge/`)
- **Build & Package:** `cd ipad-app && SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh` → `P1SController_1.0.0_iphoneos-arm.deb`
- **Features:** Native UIKit Bambu Lab P1S controller (no LAN-Only Mode or Developer Mode required) talking to the always-on Windows 11 bridge (`<LAN_HOST>:5055`). Includes live P1S camera (`port 6000` → `/api/camera.jpg`), Pillow anti-spaghetti watcher + Auto-Pause toggle, Auto-Dim kiosk mode (black overlay when not printing **and** no touch for ~5 min; wakes on touch or print/alert; state via bridge MQTT `gcode_state`), compact `768×1024` portrait layout, and HMS/print-error alerts. Current iPad build: `1.0.1`.

### LegacyPlex (`com.dwhiting.legacyplex`)
- **Path:** `apps/LegacyPlex/source/` (canonical source in this repo under `apps/LegacyPlex/source/`)
- **Current Build:** `0.0.1-41` (`com.dwhiting.legacyplex_0.0.1-41_iphoneos-arm.deb`) built via `./build_deb.sh` (`iPhoneOS14.5.sdk`, `-mno-thumb`, `ustar` `.deb`).
- **Completed Work:** Shuffled playlist playback (`0.0.1-40+debug`) and live detail-screen download button progress (`Downloading 0%` → `Downloading 42%` → `Downloaded` + disabled, `Retry Download` on failure, 5% throttled manifest writes).
- **Remaining Roadmap:** Deeper offline hierarchy (`Show -> Season -> Episodes`, `Artist -> Album -> Songs`), server-transcoded H.264/AAC downloads, and Plex account HTTPS/Relay server discovery.

### Games (`com.browens.games`) & WhitingGames
- **Games:** `apps/Games/` — HTML5 games wrapped in `UIWebView` (`Games.app`), with a parental-control bar (time left, Parent PIN `1234` default, +15 Min Today). Kids can finish an in-progress game before locking on return to `index.html`. Current wrapper build `1.1.5`. (`ios/build.sh` / `ios/build_deb.sh` use `iPhoneOS14.5.sdk`, `-mno-thumb`, and `ldid`.)
- **WhitingGames:** `apps/WhitingGames/` — iOS 9.3.5 port of Flylo, Flixx, Fireworks, and Glum with Pass & Play, embedded `JavaScriptCore` Wi-Fi host on port `8085`, and parental-control bar. Current build `1.0.1` (`ios/build_deb.sh`).

### KidChess (`com.whiting.kidchess`)
- **Path:** `apps/KidChess/`
- **Build & Package:** `./build_deb.sh` → outputs `KidChess_1.0.0_iphoneos-arm.deb` (links `Foundation`, `UIKit`, `CFNetwork`, `CoreGraphics`, `Security`, `CoreImage`, `QuartzCore`, `MultipeerConnectivity`).
- **Features:** Standalone kid-safe Lichess client with zero chat/DMs/external links, offline Alpha-Beta bots, Pass & Play, Local Wi-Fi/Hotspot (`MultipeerConnectivity`) with 4-digit Game IDs and auto-resume (`SYNC|...`), Lichess AI & Friends/Internet Rapid+Classical play, Puzzles, 4-category Chess Academy (`Basics`, `Tactics`, `Openings`, `Endgames`, `Coords`), Captured Pieces sidebar, separate Piece Icons (`Classic`, `Wizard's Chess`, `Space`, `Block Kingdom` with `K/Q/R/B/N/P` badges) & Board Colors, 1-hour daily limit (finishes in-progress games), and Parent Settings with QR token generator (default PIN `1234`).
- **One-Paste Deploy (zsh-safe):**
  ```zsh
  DEB="$(git rev-parse --show-toplevel)/apps/KidChess/KidChess_1.0.0_iphoneos-arm.deb"
  # FLEET_IPS is your local space-separated list of kid-fleet IPs (not committed)
  for ip in $FLEET_IPS; do
    echo "=== $ip ==="
    (scp -O -i ~/.ssh/id_rsa -o ConnectTimeout=5 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$DEB" root@$ip:/tmp/kidchess.deb 2>/dev/null || scp -i ~/.ssh/id_rsa -o ConnectTimeout=5 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$DEB" root@$ip:/tmp/kidchess.deb) && \
    ssh -i ~/.ssh/id_rsa -o ConnectTimeout=5 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa root@$ip "dpkg -i /tmp/kidchess.deb && rm -f /tmp/kidchess.deb" || echo "SKIP $ip"
  done
  ```

### VoltOBD (`com.whiting.voltob`)
- **Path:** `apps/VoltOBD/` (`ipad-app/`)
- **Build & Package:** `cd ipad-app && SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh` → `VoltOBD_1.0.1_iphoneos-arm.deb` (also copies `1.0.0` alias)
- **Install:** primary personal iPad (not the Bambu/P1S kiosk)
- **Features:** Wi-Fi ELM327 TCP gauges + **GM Mode 22** on `7E4`/`7E7` (displayed SOC `8334`, raw `43AF`, pack V `432D` / A `40D4`, HV temp `434F`, EV range `41A6`) plus Mode 01 basics. Demo UI without adapter. **Read-only** — remote start is OnStar/SW-CAN (Voltage/OVMS), not ELM; see Project `docs/volt-obd-ipad.md`.

### KidColoring / Kids Studio (`com.whiting.kidcoloring`)
- **Path:** `apps/KidColoring/`
- **Build & Package:** `./build_deb.sh` → `com.whiting.kidcoloring_1.2.10_iphoneos-arm.deb` (**native UIKit**, links `AVFoundation` for speech; LF-only entitlements; background `uicache`).
- **Deploy:** All kid fleet devices. **Skip** the Bambu/P1S kiosk.
- **Sheet count:** **78 unique** (`dino-a`…`dino-z` + `fairy-a`…`fairy-z` + `equip-a`…`equip-z`). Regenerate with `python3 tools/gen_az_pages.py`.
- **Features:** Aa stroke-order tracing (numbered start dots, capital + lowercase), AVSpeech (letter + phoneme + creature), tapping a locked coloring sheet opens its letter trace and auto-opens the sheet upon completion, **1h re-lock**, flood-fill/brush, **larger progressive grid mazes** that hard-block walls, and `TimeLimitManager` + Parent PIN (`1234` default) that lets kids finish an active trace/maze/coloring page before locking. Home icon: crayon on teal.
- **Gotcha fixed in 1.0.4:** CRLF entitlements → instant launch kill (`OSUnserializeXML` syntax error).
- **1.1.0+:** No HTML shell; mazes must hard-block walls.

### SuperTux (`com.whiting.supertux`)
- **Path:** `apps/SuperTux/`
- **Build & Package:** `./build_deb.sh` → `com.whiting.supertux_1.0.3_iphoneos-arm.deb`
- **Features:** Native iOS 9.3.5 port of classic SuperTux 0.1.3, with touch controls laid out like Tux Racer and `TimeLimitManager` + Parent PIN (`1234` default). The app locks immediately when the daily limit is used up.

### Jump n Bump (`com.whiting.jumpnbump`)
- **Path:** `apps/JumpnBump/`
- **Build & Package:** `SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh` → `com.whiting.jumpnbump_1.0.5_iphoneos-arm.deb`
- **Features:** Native UIKit Jump n Bump with classic `jumpbump.dat` sprites/level, solo vs AI, Multipeer LAN host/join, a kid-safe community map subset, and a parental-control bar (time left, Parent PIN, +15 Min Today). Home-screen icon is Jiffy from `rabbit.gob` (`assets/Icon.png` 76×76, `assets/Icon@2x.png` 152×152). `postinst` runs `uicache` as `mobile`.
- **Deploy:** Kid fleet. Skip the Bambu/P1S kiosk. Keep device addresses out of git.

### Tux Racer (`com.whiting.tuxracer`)
- **Path:** `apps/TuxRacer/`
- **Build & Package:** `./build_deb.sh` → `com.whiting.tuxracer_1.0.0_iphoneos-arm.deb`
- **Upstream:** [laurie-bradshaw/tuxracer-touch](https://github.com/laurie-bradshaw/tuxracer-touch) (GPLv2). Clone it outside the repo before building, as described in `apps/TuxRacer/README.md`. The build compiles its OpenGL ES 1.1 engine with the iOS shims in `apps/TuxRacer/src/`.
- **Features:** Landscape downhill racing with Touch or Tilt controls, and `TimeLimitManager` + Parent PIN (`1234` default). If the daily limit expires during a race, the current run can finish before the lock screen appears.
- **Memory gotcha:** Upstream `CImage::LoadPng` allocated a square power-of-two buffer for course heightmaps (`elev.png`, `terrain.png`, `trees.png`), which could reach 64 MB each on the 512 MB iPad. The iOS loader decodes exact RGBA pixels with `lodepng` and squares only textures that need it.

## 8. Kid iPad lockdown / declutter (`lockdown/`)

This is the “declutter the home screen” work (not a SpringBoard cleaner UI). It installs an Apple **Restrictions** configuration profile that **whitelists** only Clock, Camera, Photo Booth, Photos, and the developed apps, and blocks Safari, account changes, and Erase All Content.

- **Profile:** `lockdown/kid-ipad.mobileconfig` (`PayloadIdentifier` `local.ipad.lockdown.test`)
  - Allows: `com.apple.mobiletimer`, `com.apple.camera`, `com.apple.Photo-Booth`, `com.apple.mobileslideshow`, `com.whiting.kidchess`, `com.whiting.kidcoloring`, `com.dwhiting.legacyplex`, `com.whiting.p1scontroller`, `com.whiting.voltob`, `com.browens.games`, `com.dwhiting.whitinggames`, `com.example.flutterGames`, `com.whiting.arcadegames`, `com.whiting.supertux`, `com.whiting.tuxracer`, `com.whiting.jumpnbump`
  - Blocks: Safari, account modification, erase content & settings
- **CLI installer:** `lockdown/profiletool/` — jailbreak helper that talks to private `ManagedConfiguration` (`MCProfileConnection`) to `list` / `install <file>` / `remove <identifier>`
- **Build:** `cd lockdown/profiletool && SDK=/path/to/iPhoneOS14.5.sdk ./build.sh` → `build/profiletool` (`ldid` + `com.apple.managedconfiguration.profiled-access`)
- **Use (on device over SSH):** copy `profiletool` + `.mobileconfig`, then `./profiletool install kid-ipad.mobileconfig`. Unlock the iPad when launching apps; `PayloadRemovalDisallowed` is **false** so it can be removed with `./profiletool remove local.ipad.lockdown.test`.
- **Risks:** whitelist hides every other app (Settings, Cydia/Sileo, Filza, SSH clients, etc.) until the profile is removed — keep SSH root access and a removal plan before installing on a kid device. Editing the whitelist requires reinstalling the profile. Test profile IDs use `local.ipad.lockdown.test*` (not MDM-signed).

## 9. Flutter on iOS 9.3.5 / armv7 (`flutter-ios9/`)

Prototype path to run **current Flutter** (master / 3.47.2 lineage) on the iPad mini 1. Plan + status: [`docs/flutter-ios9-plan.md`](flutter-ios9-plan.md).

| Piece | Path | Role |
|---|---|---|
| Dart runtime | `flutter-ios9/dart/` | Dart AOT on armv7 iOS 9 (`--no-use-integer-division`; link vs 9.3 SDK; built-in CA roots) |
| Swift bridge | `flutter-ios9/swift/` | Compile Flutter Swift with **swift.org 5.6.3**, ship **5.1.5** armv7 runtimes; **no Thumb** (Xcode 27 `ld-prime` Thumb bit bug) |
| Engine | `flutter-ios9/engine/` | Forks `TimWhiting/flutter` + `TimWhiting/sdk` branches `ios9-armv7` (and `ios9-armv7-3.47.2`); Impeller GLES / `CAEAGLLayer`; UIKit compat shims |
| App | `flutter-ios9/whiting-games/` | Builds `WhitingGamesFlutter.app` (`com.example.flutterGames`); SSH `install.sh` (not `.deb` yet) |

- **Game:** Whiting Games (Flylo / friends) as a Flutter app — **online play works**; offline rounds + computer players **not done**.
- **Status:** prototype / engineering proof that runs on device (counter @ 60 fps, ~35 MB; Flylo frame gaps OK). **Not shippable** for kid fleet until offline/bots, packaging (`.deb` or clear install), memory/perf pass, and lockdown whitelist stay aligned.
- **Toolchain constraints:** armv7-only; AOT release only (no hot reload/JIT); OpenGL ES 2 Impeller (no Metal); system partition ~100 MB free — keep large payloads off `/`; thrash glyph atlas sizing; 32-bit iOS ABI quirks for Dart↔C (`test/abi.dart`).
- **Do not** treat stock Flutter/`flutter build ios` as sufficient — use the forked engine + scripts under `flutter-ios9/`.
