# Whiting Games (iOS 9.3.5 iPad App)

> **Platform / AI handoff:** see [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md).

Port of all 4 games from `games-ts-main` (**Flylo**, **Flixx**, **Fireworks**, **Glum**) built for iOS 9.3.5 (`armv7`, 512 MB RAM, ES5 WebKit) with:

- **Pass & Play (Offline):** Play all 4 games on one iPad with zero internet. Includes a privacy handoff screen between turns for hidden-hand games (**Fireworks** and **Glum**).
- **Multi-iPad Local Wi-Fi Hosting:** The iPad app runs an embedded HTTP server on port `8085` (powered by `JavaScriptCore` + `engine.js`). One iPad taps **Host on Wi-Fi**, and other iPads join via the app's **Join Wi-Fi Host** tab or Safari at `http://<host-ip>:8085`.

## Key Fixes Included
- **Fireworks final countdown:** Fixed the bug in `fireworks/logic.ts` where drawing the last card immediately ended the game before other players got their final turn; also added persistent color/number hint badges on your own hidden cards.
- **Flylo & Glum rounds:** `nextRoundFlylo` now increments `round`, and both games shuffle with fresh randomness each round instead of reusing a fixed seed.
- **Glum all-joker sets:** All-joker plays are now accepted without requiring a manual `declaredValue` field.

## Build `.deb` on Mac & Deploy to iPad
```bash
cd "apps/WhitingGames/ios"
SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh
```
Then copy `build/WhitingGames_1.0.1_iphoneos-arm.deb` to an iPad and install with `dpkg -i`. Version **1.0.1** adds the parental-control bar (time left, Parent settings, +15 Min Today):
```bash
scp -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
  build/WhitingGames_1.0.1_iphoneos-arm.deb root@<IPAD_IP>:/tmp/
ssh -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
  root@<IPAD_IP> "dpkg -i /tmp/WhitingGames_1.0.1_iphoneos-arm.deb && rm /tmp/WhitingGames_1.0.1_iphoneos-arm.deb"
```

## Optional: Test/Host from Mac Browser
```bash
cd "apps/WhitingGames"
node server.js
```
