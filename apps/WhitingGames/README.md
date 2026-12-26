# Whiting Games (iOS 9.3.5 iPad App)

> **Platform / AI handoff:** see [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md).

Port of all 4 games from `games-ts-main` (**Flylo**, **Flixx**, **Fireworks**, **Glum**) plus **Azul** built for iOS 9.3.5 (`armv7`, 512 MB RAM, ES5 WebKit) with:

- **Pass & Play (Offline):** Play all 4 games on one iPad with zero internet. Includes a privacy handoff screen between turns for hidden-hand games (**Fireworks** and **Glum**).
- **Multi-iPad Local Wi-Fi Hosting:** The iPad app runs an embedded HTTP server on port `8085` (powered by `JavaScriptCore` + `engine.js`). One iPad taps **Host Wi-Fi**. The host screen shows the join address and a QR code. Other iPads join via **Join Wi-Fi**. Phones and computers scan the QR or open `http://<host-ip>:8085` in a browser and play there. A room QR includes `?code=` so the browser can fill the room code.

## Key Fixes Included
- **Fireworks final countdown:** Fixed the bug in `fireworks/logic.ts` where drawing the last card immediately ended the game before other players got their final turn; also added persistent color/number hint badges on your own hidden cards.
- **Flylo & Glum rounds:** `nextRoundFlylo` now increments `round`, and both games shuffle with fresh randomness each round instead of reusing a fixed seed.
- **Glum all-joker sets:** All-joker plays are now accepted without requiring a manual `declaredValue` field.

## Build `.deb` on Mac & Deploy to iPad
```bash
cd "apps/WhitingGames/ios"
SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh
```
Then copy `build/WhitingGames_1.0.9_iphoneos-arm.deb` to an iPad and install with `dpkg -i`. Current build **1.0.9** adds Azul, keeps the parental-control bar, shared daily timer, and shared parent PIN, fits game screens in iPad portrait and landscape, draws the host QR on the host screen, and lets phones and computers join a host by scanning the QR or opening the shown address.
```bash
scp -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
  build/WhitingGames_1.0.9_iphoneos-arm.deb root@<IPAD_IP>:/tmp/
ssh -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
  root@<IPAD_IP> "dpkg -i /tmp/WhitingGames_1.0.9_iphoneos-arm.deb && rm /tmp/WhitingGames_1.0.9_iphoneos-arm.deb"
```

## Optional: Test/Host from Mac Browser
```bash
cd "apps/WhitingGames"
node server.js
```
