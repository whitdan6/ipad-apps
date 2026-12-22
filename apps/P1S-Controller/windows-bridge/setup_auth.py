"""
One-time interactive setup for the Bambu Lab P1S iPad Bridge.
Supports:
  1. Direct Bambu Cloud login (email + password + email 2FA code)
  2. Automatic fallback to email-code login if password endpoint returns 400/403
  3. Reading an existing token from Bambu Studio on Windows 11
"""

import json
import os
from getpass import getpass

import jwt
import requests
from bambulab import BambuAuthenticator, BambuAuthError, BambuClient

CONFIG_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "config.json")


def normalize_region(raw: str) -> str:
    val = (raw or "").strip().lower()
    if val in {"china", "cn"}:
        return "china"
    return "global"


def api_base_for(region: str) -> str:
    return "https://api.bambulab.cn" if region == "china" else "https://api.bambulab.com"


def direct_email_code_login(region: str, email: str) -> str:
    base = api_base_for(region)
    headers = {
        "Content-Type": "application/json",
        "User-Agent": "bambu_network_agent/01.09.05.01",
    }
    print("\nRequesting 6-digit email verification code from Bambu Cloud...")
    r1 = requests.post(
        f"{base}/v1/user-service/user/sendemail/code",
        json={"email": email, "type": "codeLogin"},
        headers=headers,
        timeout=15,
    )
    if r1.status_code != 200:
        raise RuntimeError(f"sendemail/code failed ({r1.status_code}): {r1.text}")

    code = input("Enter the 6-digit code sent to your email: ").strip()
    r2 = requests.post(
        f"{base}/v1/user-service/user/login",
        json={"account": email, "code": code},
        headers=headers,
        timeout=15,
    )
    if r2.status_code != 200:
        raise RuntimeError(f"Code login failed ({r2.status_code}): {r2.text}")

    data = r2.json()
    token = data.get("accessToken") or data.get("token")
    if not token:
        raise RuntimeError(f"No accessToken in response: {data}")
    return token


def try_bambu_studio_token() -> str:
    appdata = os.environ.get("APPDATA", "")
    if not appdata:
        return ""
    conf_path = os.path.join(appdata, "BambuStudio", "BambuStudio.conf")
    if not os.path.exists(conf_path):
        return ""
    try:
        with open(conf_path, "r", encoding="utf-8") as f:
            conf = json.load(f)
        token = conf.get("access_token") or conf.get("user_access_token") or ""
        if token:
            print(f"\nFound existing token in {conf_path}")
        return token
    except Exception:
        return ""


def decode_user_id(token: str, region: str) -> str:
    try:
        payload = jwt.decode(token, options={"verify_signature": False})
        uid = payload.get("user_id") or payload.get("uid") or ""
        if uid:
            return str(uid)
    except Exception:
        pass

    base = api_base_for(region)
    r = requests.get(
        f"{base}/v1/design-user-service/my/preference",
        headers={"Authorization": f"Bearer {token}"},
        timeout=15,
    )
    if r.status_code == 200:
        uid = r.json().get("uid")
        if uid:
            return str(uid)
    raise ValueError("Could not determine Bambu user_id from token or profile.")


def main():
    print("=== Bambu Lab P1S Bridge Setup ===")
    region = normalize_region(input("Bambu region [global/china] (default: global): "))

    token = try_bambu_studio_token()
    if token:
        use_bs = input("Use existing Bambu Studio token? [Y/n]: ").strip().lower()
        if use_bs in {"n", "no"}:
            token = ""

    if not token:
        email = input("Bambu Lab account email: ").strip()
        password = getpass("Bambu Lab account password (leave blank to use email code only): ")

        if password:
            auth = BambuAuthenticator(region=region)
            try:
                token = auth.login(username=email, password=password)
            except BambuAuthError as exc:
                print(f"\nPassword login returned: {exc}")
                print("Falling back to email verification code login...")
                token = direct_email_code_login(region, email)
        else:
            token = direct_email_code_login(region, email)

    user_id = decode_user_id(token, region)
    client = BambuClient(token=token)
    devices_resp = client.get_devices()
    devices = devices_resp.get("devices", []) if isinstance(devices_resp, dict) else devices_resp

    if not devices:
        print("\nNo printers found on this Bambu account.")
        return

    print("\nFound printers:")
    for idx, dev in enumerate(devices):
        name = dev.get("name", "Unnamed")
        sn = dev.get("dev_id", "")
        model = dev.get("dev_model_name", dev.get("dev_product_name", "Unknown"))
        print(f"  [{idx}] {name} ({model}) - SN: {sn}")

    if len(devices) == 1:
        chosen = devices[0]
    else:
        sel = int(input("\nSelect printer number: ").strip())
        chosen = devices[sel]

    printer_sn = chosen["dev_id"]
    printer_name = chosen.get("name", "Bambu P1S")

    ntfy_url = input("\nOptional ntfy.sh topic URL for error push alerts (or Enter to skip): ").strip()
    webhook_url = input("Optional Discord/Slack webhook URL for error alerts (or Enter to skip): ").strip()
    bind_host = input("Bind IP for LAN iPad access (your W11 PC's 192.168.x.x IP, default 127.0.0.1): ").strip() or "127.0.0.1"

    config = {
        "region": region,
        "user_id": user_id,
        "mqtt_token": token,
        "printer_sn": printer_sn,
        "printer_name": printer_name,
        "host": bind_host,
        "port": 5055,
        "ntfy_url": ntfy_url,
        "webhook_url": webhook_url,
    }

    with open(CONFIG_PATH, "w", encoding="utf-8") as f:
        json.dump(config, f, indent=2)

    print(f"\nSaved configuration to {CONFIG_PATH}")
    print(f"Selected printer: {printer_name} ({printer_sn})")
    print("Next step: run start_bridge.bat (or python bridge.py).")


if __name__ == "__main__":
    main()
