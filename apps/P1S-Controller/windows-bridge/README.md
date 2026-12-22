# Bambu Lab P1S iPad Controller (Windows 11 Bridge)

Lightweight iPad controller for your Bambu Lab P1S that **does not require LAN-Only Mode or Developer Mode**. Your always-on Windows 11 PC handles Bambu Cloud MQTT, print error watching, and alerts, while your iPad runs a zero-dependency ES5 web interface (compatible with iOS 9 Safari through modern iPadOS).

## Setup on Windows 11

1. Install **Python 3.10+** (check **Add Python to PATH**).
2. Copy this `p1s-ipad-controller` folder to your Windows 11 PC (e.g., `C:\p1s-ipad-controller`).
3. Double-click `start_bridge.bat` to create `.venv`, install `requirements.txt`, and run `setup_auth.py` (which handles Bambu Cloud email 2FA and selects your P1S).
4. Optional: Run `install_autostart.ps1` as Administrator in PowerShell to auto-start on login and open Windows Firewall port `5055`.

## Open on Your iPad

1. Find your Windows 11 PC's local IP (`ipconfig` in Command Prompt).
2. In Safari on your iPad, open `http://<YOUR_PC_IP>:5055`.
3. Tap **Share** -> **Add to Home Screen** to use it like a standalone app.
