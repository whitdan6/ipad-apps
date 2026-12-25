# KidChess (`com.whiting.kidchess`)

Standalone, kid-friendly chess app for jailbroken **iPad mini (iOS 9.3.5, `armv7`)** powered by Lichess's open-source HTTP/NDJSON APIs—with **zero chat, zero DMs, and no external links**. Version **1.2.0**.

## Features
- **Play:**
  - **Offline Bots** (*Sunny*, *Sparky*, *Coach*) using a built-in Alpha-Beta engine.
  - **Pass & Play (1 iPad)** and **Local Wi-Fi / Hotspot (`MultipeerConnectivity`)** with 4-digit Game IDs (`#XXXX`), auto-save after every move, and automatic re-host/sync on reconnect.
  - **Phones & computers:** Host Wi-Fi Game shows a join address and QR code. On the same Wi-Fi or hotspot, scan or open `http://kidchess.local:8089` (or the iPad IP) and play in the browser. iPads still join with Join Wi-Fi Game.
  - **Lichess Stockfish AI (1–8)**, **Community Bots** (`maia1`, `maia5`, custom), **Friend Challenges**, and **Online Rapid/Classical Play** (automatically resumes active Rapid/Classical/Correspondence games on sign-in).
- **Puzzles:** Lichess Daily Puzzle + themed/leveled puzzles (*Mate in 1*, *Fork*, *Pin*, *Skewer*) with Hint, Retry, and Streak tracking.
- **Learn (Chess Academy):** Interactive lessons across **Tactics**, **Openings**, **Endgames**, **Basics**, and **Coordinate Trainer**.
- **Captured Pieces Sidebar:** Displays captured pieces and material advantage (`+3`, etc.) alongside the board.
- **Separate Piece Icons & Board Colors:** Mix and match **Piece Icons** (*Classic Staunton*, *Wizard's Chess (Harry Potter)*, *Space Explorer*, *Block Kingdom* with `K/Q/R/B/N/P` badges) and **Board Colors** (*Classic Oak*, *Hogwarts Stone*, *Tournament Emerald*, *Ocean Blue*, *Midnight Slate*, *Coral Sunset*).
- **1-Hour Daily Time Limit & Parent Settings:** Default PIN `1234`. Includes a scannable QR code for `lichess.org/account/oauth/token/create` pre-filled with the 5 required scopes (`challenge:read`, `challenge:write`, `puzzle:read`, `puzzle:write`, `board:play`), internet/friend toggles, and bonus time controls.

## Build & Deploy
Requires `iPhoneOS14.5.sdk` and `ldid` (see [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md)).

```zsh
cd "apps/KidChess"
./build_deb.sh
```

Deploy `KidChess_1.2.0_iphoneos-arm.deb` to all awake iPads:
```zsh
DEB="apps/KidChess/KidChess_1.2.0_iphoneos-arm.deb"
# FLEET_IPS = local space-separated kid-fleet IPs (not committed)
for ip in $FLEET_IPS; do
  echo "=== $ip ==="
  (scp -O -i ~/.ssh/id_rsa -o ConnectTimeout=5 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$DEB" root@$ip:/tmp/kidchess.deb 2>/dev/null || scp -i ~/.ssh/id_rsa -o ConnectTimeout=5 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$DEB" root@$ip:/tmp/kidchess.deb) && \
  ssh -i ~/.ssh/id_rsa -o ConnectTimeout=5 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa root@$ip "dpkg -i /tmp/kidchess.deb && rm -f /tmp/kidchess.deb" || echo "SKIP $ip"
done
```
