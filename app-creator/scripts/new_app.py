#!/usr/bin/env python3
"""Scaffold a new iOS 9.3.5 native Objective-C app or Games.app ES5 HTML5 game."""
from __future__ import annotations

import argparse
import os
import re
import shutil
import sys
from pathlib import Path

CREATOR_ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = CREATOR_ROOT.parent
APPS_DIR = Path(os.environ.get("IPAD_APPS_DIR", str(REPO_ROOT / "apps"))).expanduser().resolve()
GAMES_PUBLIC = Path(os.environ.get("IPAD_GAMES_PUBLIC", str(APPS_DIR / "Games" / "public"))).expanduser().resolve()
ISRG_CANDIDATES = [
    APPS_DIR / "KidChess" / "Resources" / "isrgrootx1.der",
    REPO_ROOT / "apps" / "KidChess" / "Resources" / "isrgrootx1.der",
]


def to_pascal(name: str) -> str:
    parts = re.findall(r"[A-Za-z0-9]+", name)
    if not parts:
        raise ValueError("Name must contain letters or digits.")
    return "".join(p[0].upper() + p[1:] for p in parts)


def to_slug(name: str) -> str:
    parts = re.findall(r"[A-Za-z0-9]+", name.lower())
    if not parts:
        raise ValueError("Name must contain letters or digits.")
    return "".join(parts)


def render_file(src: Path, dst: Path, subs: dict) -> None:
    text = src.read_text(encoding="utf-8")
    for key, val in subs.items():
        text = text.replace(f"{{{{{key}}}}}", val)
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    dst.parent.mkdir(parents=True, exist_ok=True)
    with open(dst, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def create_native(args: argparse.Namespace) -> None:
    display_name = args.name.strip()
    app_name = args.app_name or to_pascal(display_name)
    slug = to_slug(app_name)
    bundle_id = args.bundle or f"com.whiting.{slug}"
    desc = args.desc or f"{display_name} for iOS 9.3.5 iPad."
    version = args.version or "1.0.0"

    dest = Path(args.out).expanduser().resolve() if args.out else (APPS_DIR / app_name)
    if dest.exists():
        sys.exit(f"ERROR: Target folder already exists: {dest}")

    tpl_root = CREATOR_ROOT / "templates" / "native-objc"
    subs = {
        "APP_NAME": app_name,
        "DISPLAY_NAME": display_name,
        "BUNDLE_ID": bundle_id,
        "DESCRIPTION": desc,
        "VERSION": version,
    }

    for src in sorted(tpl_root.rglob("*")):
        if src.is_dir():
            continue
        rel = src.relative_to(tpl_root)
        render_file(src, dest / rel, subs)

    build_sh = dest / "build_deb.sh"
    build_sh.chmod(build_sh.stat().st_mode | 0o111)

    if args.https:
        cert = next((c for c in ISRG_CANDIDATES if c.exists()), None)
        if cert:
            shutil.copy2(cert, dest / "Resources" / "isrgrootx1.der")
            conf = dest / "build.conf"
            txt = conf.read_text(encoding="utf-8")
            if "Security" not in txt:
                txt = txt.replace('FRAMEWORKS="', 'FRAMEWORKS="Security ', 1)
                conf.write_text(txt, encoding="utf-8", newline="\n")
        else:
            print("WARN: --https requested, but isrgrootx1.der was not found.", file=sys.stderr)

    print(f"OK: Created native app at {dest}")
    print(f"  AppName:  {app_name}")
    print(f"  BundleID: {bundle_id}")
    print(f"  Plan:     {dest / 'PLAN.md'}")
    print(f"  Verify:   \"{CREATOR_ROOT / 'scripts' / 'verify.sh'}\" \"{dest}\"")
    print(f"  Package:  cd \"{dest}\" && ./build_deb.sh")


def create_game(args: argparse.Namespace) -> None:
    display_name = args.name.strip()
    slug = args.slug or to_slug(display_name)
    if not slug.endswith(".html"):
        filename = f"{slug}.html"
    else:
        filename = slug
        slug = slug[:-5]

    dest = Path(args.out).expanduser().resolve() if args.out else (GAMES_PUBLIC / filename)
    if dest.exists():
        sys.exit(f"ERROR: Target file already exists: {dest}")

    tpl = CREATOR_ROOT / "templates" / "html5-game" / "game.html"
    subs = {
        "DISPLAY_NAME": display_name,
        "SLUG": slug,
    }
    render_file(tpl, dest, subs)

    print(f"OK: Created ES5 game at {dest}")
    print(f"  Verify: \"{CREATOR_ROOT / 'scripts' / 'verify.sh'}\" \"{dest}\"")
    print(f"  Note:   Add a tile linking to '{filename}' in {GAMES_PUBLIC / 'index.html'}")
    print(f"  Test:   \"{CREATOR_ROOT / 'scripts' / 'deploy.sh'}\" --game \"{dest}\" dev")


def main() -> None:
    parser = argparse.ArgumentParser(description="Scaffold a new iOS 9.3.5 iPad app or ES5 game.")
    sub = parser.add_subparsers(dest="kind", required=True)

    p_nat = sub.add_parser("native", help="Create a native Objective-C/UIKit app")
    p_nat.add_argument("name", help="Display name (e.g. 'Star Math')")
    p_nat.add_argument("--app-name", help="Binary/folder name (default: PascalCase)")
    p_nat.add_argument("--bundle", help="Bundle ID (default: com.whiting.<slug>)")
    p_nat.add_argument("--desc", help="Short one-line description")
    p_nat.add_argument("--version", default="1.0.0", help="Initial version (default: 1.0.0)")
    p_nat.add_argument("--https", action="store_true", help="Bundle ISRG Root X1 cert and link Security")
    p_nat.add_argument("--out", help="Override output directory")
    p_nat.set_defaults(func=create_native)

    p_game = sub.add_parser("game", help="Create an ES5 HTML5 game for Games.app")
    p_game.add_argument("name", help="Display title (e.g. 'Space Catch')")
    p_game.add_argument("--slug", help="Filename slug (default: lowercase alnum)")
    p_game.add_argument("--out", help="Override output .html path")
    p_game.set_defaults(func=create_game)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
