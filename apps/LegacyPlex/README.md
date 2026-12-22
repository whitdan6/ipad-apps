# LegacyPlex (iOS 9.3.5 iPad App)

> **Platform / AI handoff:** see [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md).

Native Objective-C / UIKit Plex client for jailbroken iOS 9.3.5 iPads (`armv7`), connecting to the local Plex server (`<PLEX_HOST>:32400`).

## Folders
- `source/` — Full Objective-C source (`LP*.h`, `LP*.m`, `main.m`, `Resources/`, `control`, `build_deb.sh`).

## Work Completed
- **`0.0.1-40+debug`:** Shuffled playlist playback (tapping a playlist fetches tracks, shuffles them, and plays through the queue).
- **`0.0.1-41` (current installed build):**
  - **Live detail-screen download button (`LPDetailsViewController.m`):** Uses `UIButtonTypeCustom` with `performWithoutAnimation:` to update smoothly (`Downloading 0%` → `Downloading 42%` → `Downloaded` + disabled, or `Retry Download` on failure) and resets cleanly if an unsupported audio format is rejected.
  - **Throttled download progress & retry (`LPDownloadManager.m`):** Posts UI notifications on each integer percentage change while throttling `downloads.plist` writes to every 5%, and removes failed records automatically when retrying.
  - **Mac `.deb` build script (`build_deb.sh`):** Compiles with `iPhoneOS14.5.sdk` + `-mno-thumb` + `ldid` + POSIX `ustar` `.deb` packaging for iOS 9.3.5 `dpkg`.

## Build & One-Paste Deploy
```zsh
cd apps/LegacyPlex/source && ./build_deb.sh
# then install the built .deb, e.g.:
# scp -O -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
#   packages/com.dwhiting.legacyplex_*_iphoneos-arm.deb root@<IPAD_IP>:/tmp/legacyplex.deb
```

## Remaining Planned Work
1. Deeper offline hierarchy (`TV Show -> Season -> Episodes`, `Artist -> Album -> Songs`).
2. Server-side H.264/AAC transcoded downloads + resume & storage details.
3. Plex remote-server discovery via Plex account HTTPS/Relay.
