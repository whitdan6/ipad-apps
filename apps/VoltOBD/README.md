# VoltOBD (iOS 9.3.5 — Chevy Volt OBD2 gauges)

Native Objective-C / UIKit live gauges for a Chevy Volt on jailbroken iPad mini (armv7). **Not** the P1S app. **v1 is local read-only OBD** — remote start is a future OnStar/SW-CAN topic, not an ELM feature.

Shared build bible: `../AI_README_FIRST.md`.  
Project note (PIDs, remote-start constraints, install IP): store `docs/volt-obd-ipad.md`.

## Adapter

**Wi‑Fi ELM327** (TCP, typically `192.168.0.10:35000`). Classic BT skipped (MFi). Plain Wi‑Fi ELM = HS-CAN polls only — **not** Voltage-app remote start (needs SW-CAN / MFi) and **not** MyChevrolet/OnStar cloud.

## What’s in 1.0.1

| Built | Later / needs hardware |
|--------|-------------------------|
| Mode 01 + Mode 22 polls (`7E4`/`7E7`) | Physical Wi‑Fi ELM327 |
| Displayed SOC `22 8334`, raw `43AF`, pack V/A/temp, EV range | Capacity/SOH/kWh, cell temps, OBC |
| Demo UI without adapter | OnStar remote-start bridge (optional) |
| Installed on primary iPad `.217` | Road-test PID responses on the vehicle year |

## Build & deploy

```zsh
cd "apps/VoltOBD/ipad-app"
SDK="../../.sdk/iPhoneOS14.5.sdk" ./build_deb.sh
DEB="$PWD/VoltOBD_1.0.1_iphoneos-arm.deb"
scp -O -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$DEB" root@<IPAD_IP>:/tmp/voltob.deb
ssh -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa root@<IPAD_IP> "dpkg -i /tmp/voltob.deb && rm -f /tmp/voltob.deb"
```

## Connect

1. ELM in Volt OBD2, ignition ON → join adapter Wi‑Fi → **Connect**.
2. Or **Demo UI** with no hardware.
