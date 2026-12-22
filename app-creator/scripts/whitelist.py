#!/usr/bin/env python3
"""Manage whitelistedAppBundleIDs in lockdown/kid-ipad.mobileconfig (iOS 9.3.5)."""
from __future__ import annotations

import argparse
import os
import plistlib
import sys
from pathlib import Path

CREATOR_ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = CREATOR_ROOT.parent
DEFAULT_PROFILE = Path(
    os.environ.get("IPAD_LOCKDOWN_PROFILE", str(REPO_ROOT / "lockdown" / "kid-ipad.mobileconfig"))
).expanduser().resolve()


def load_profile(path: Path) -> tuple[dict, list[str]]:
    if not path.exists():
        sys.exit(f"ERROR: Profile not found: {path}")
    with open(path, "rb") as f:
        data = plistlib.load(f)
    for item in data.get("PayloadContent", []):
        if item.get("PayloadType") == "com.apple.applicationaccess":
            wl = item.setdefault("whitelistedAppBundleIDs", [])
            return data, wl
    sys.exit(f"ERROR: No com.apple.applicationaccess payload found in {path}")


def save_profile(path: Path, data: dict) -> None:
    raw = plistlib.dumps(data, fmt=plistlib.FMT_XML, sort_keys=False)
    raw = raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n")
    with open(path, "wb") as f:
        f.write(raw)


def main() -> None:
    parser = argparse.ArgumentParser(description="Add, remove, or list whitelisted bundle IDs in kid-ipad.mobileconfig.")
    parser.add_argument("action", choices=["add", "remove", "list"], help="Operation to perform")
    parser.add_argument("bundle_id", nargs="?", help="Bundle ID (e.g. com.whiting.myapp)")
    parser.add_argument("--profile", default=str(DEFAULT_PROFILE), help=f"Path to .mobileconfig (default: {DEFAULT_PROFILE})")
    args = parser.parse_args()

    profile_path = Path(args.profile).expanduser().resolve()
    data, wl = load_profile(profile_path)

    if args.action == "list":
        print(f"Profile: {profile_path}")
        for bid in wl:
            print(f"  - {bid}")
        return

    if not args.bundle_id:
        sys.exit(f"ERROR: '{args.action}' requires a bundle_id (e.g. com.whiting.myapp).")

    bid = args.bundle_id.strip()
    if args.action == "add":
        if bid in wl:
            print(f"OK: {bid} is already in {profile_path.name}")
            return
        wl.append(bid)
        save_profile(profile_path, data)
        print(f"OK: Added {bid} to {profile_path}")
    elif args.action == "remove":
        if bid not in wl:
            print(f"OK: {bid} was not in {profile_path.name}")
            return
        wl.remove(bid)
        save_profile(profile_path, data)
        print(f"OK: Removed {bid} from {profile_path}")


if __name__ == "__main__":
    main()
