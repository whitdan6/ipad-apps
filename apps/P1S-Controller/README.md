# P1S Controller (iOS 9.3.5 iPad App + Windows 11 Cloud Bridge)

> **Platform / AI handoff:** see [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md).

Control and monitor a Bambu Lab P1S from a jailbroken iOS 9.3.5 iPad **without** switching the printer to LAN-Only Mode or Developer Mode.

## Features
- **Bambu Cloud MQTT Control (`windows-bridge/bridge.py`):** Pause, Resume, Stop, chamber light toggle, speed profiles (Silent / Standard / Sport / Ludicrous), PLA/PETG preheat & cooldown, and AMS filament display.
- **Live Camera Stream:** Connects to the P1S camera on local port `6000` (using `printer_ip` and `access_code` from **Settings → WLAN**) and serves `/api/camera.jpg`.
- **Anti-Spaghetti Watcher:** Local `Pillow` frame-chaos monitor while `RUNNING`, with an **Auto-Pause: ON/OFF** toggle in the iPad app (`OFF` by default; sends `pause` + alert after 3 consecutive spikes when enabled).
- **Error & HMS Alerts:** Watches `print_error`, `hms` fault codes, `FAILED`, and unexpected `PAUSE` transitions; logs to `alerts.log`, displays an iPad banner, and optionally pushes to `ntfy.sh` or Discord/Slack webhooks.
- **Compact Portrait iPad App (`ipad-app/`):** Native Objective-C / UIKit app (`768×1024` zero-scroll portrait layout, bridge URL configurable (default in source is a generic LAN example)) with **Auto-Dim** kiosk mode (keeps the iPad unlocked). Dims to a black overlay when **both** are true: (1) printer is not printing (`gcode_state` not `RUNNING`/`PAUSE`/`PREPARE`/`FAILED`, and no pending alerts), and (2) no touch for **~5 minutes**. Wakes on any touch or when printing/alerts resume. Print state comes from the Windows bridge `/api/status` (`gcode_state` via Bambu Cloud MQTT).

## Folders
- `ipad-app/` — Objective-C source, `Info.plist`, `entitlements.plist`, `build_deb.sh`, and `P1SController_1.0.0_iphoneos-arm.deb`
- `windows-bridge/` — `bridge.py`, `setup_auth.py` (with email 2FA fallback & Bambu Studio token import), `static/index.html`, `requirements.txt`, `config.example.json`, `start_bridge.bat`, and `install_autostart.ps1`

## Install & Update

### Windows 11 Bridge
1. First time: run `start_bridge.bat` to create `.venv`, install `requirements.txt`, and run `setup_auth.py` (generates `config.json`). Add `"printer_ip"` and `"access_code"` to `config.json` to enable the camera and anti-spaghetti watcher.
2. Updating without overwriting `config.json` (PowerShell):
   ```powershell
   cd C:\Users\<USER>\bambu_bridge\p1s-ipad-controller\p1s-ipad-controller
   Expand-Archive "$env:USERPROFILE\Downloads\p1s-ipad-controller.zip" "$env:TEMP\p1s_upd" -Force
   Copy-Item "$env:TEMP\p1s_upd\p1s-ipad-controller\bridge.py", "$env:TEMP\p1s_upd\p1s-ipad-controller\requirements.txt" . -Force
   .venv\Scripts\pip.exe install -r requirements.txt
   .\start_bridge.bat
   ```

### iPad App (One-Paste Deploy)
```zsh
DEB="apps/P1S-Controller/ipad-app/P1SController_1.0.0_iphoneos-arm.deb"
for ip in $P1S_FLEET_IPS; do  # local IPs, not committed
  scp -O -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$DEB" root@$ip:/tmp/p1s.deb && \
  ssh -i ~/.ssh/id_rsa -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa root@$ip "dpkg -i /tmp/p1s.deb && rm -f /tmp/p1s.deb"
done
```

## Publishing to GitHub & Cydia
- `.gitignore` excludes `config.json`, `.venv/`, and `*.log` before pushing publicly.
- To host as a Cydia/APT repo on GitHub Pages, place `.deb` files in `debs/`, generate `Packages` + `Packages.bz2` with `dpkg-scanpackages -m debs /dev/null`, and include a standard `Release` file.
