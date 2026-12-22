# P1SController iPad App (iOS 9.3.5)

Native Objective-C / UIKit app that talks to the Windows 11 `bridge.py` server (`http://<BRIDGE_HOST>:5055` by default).

Parent handoff: `../README.md`. Shared build bible: `../../AI_README_FIRST.md`.

## Auto-Dim (kiosk idle)

- **Default ON** (`NSUserDefaults` key `p1s_auto_dim`); toggle on the controls card.
- Keeps the iPad unlocked (`idleTimerDisabled = YES`).
- Goes black only when **both**:
  1. Printer is not printing — `gcode_state` from bridge `/api/status` (Bambu Cloud MQTT) is idle-like (`IDLE` / `FINISH` / `UNKNOWN`, etc.), not `RUNNING` / `PAUSE` / `PREPARE` / `FAILED`, and there are no pending bridge alerts.
  2. No touch for **~5 minutes** (any `UITouchPhaseBegan` via `P1STouchWindow`).
- Wakes on touch or when printing/alerts become active again.
- Leaving an active print resets the 5-minute touch clock so FINISH does not black out immediately.

## Build & Deploy

```zsh
cd "apps/P1S-Controller/ipad-app"
SDK="../.sdk/iPhoneOS14.5.sdk" ./build_deb.sh
```

One-paste install (P1S kiosk iPad + optional second device):

```zsh
DEB="apps/P1S-Controller/ipad-app/P1SController_1.0.0_iphoneos-arm.deb"
for ip in $P1S_FLEET_IPS; do  # local IPs, not committed
  scp -O -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$DEB" root@$ip:/tmp/p1s.deb && \
  ssh -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa root@$ip "dpkg -i /tmp/p1s.deb && rm -f /tmp/p1s.deb"
done
```

Do **not** use the old Theos `make package install` path; `build_deb.sh` is the source of truth.
