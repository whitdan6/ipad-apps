#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="1.0.5"
if [ -z "${SDK:-}" ]; then
  for cand in \
    "$ROOT/../.sdk/iPhoneOS14.5.sdk" \
    "$ROOT/../../.sdk/iPhoneOS14.5.sdk" \
    "$HOME/Documents/ipads/Apps developed/.sdk/iPhoneOS14.5.sdk" \
    "$HOME/theos/sdks/iPhoneOS14.5.sdk"
  do
    if [ -d "$cand" ]; then
      SDK="$cand"
      break
    fi
  done
fi
case "${SDK:-}" in
  /*) ;;
  "") ;;
  *) SDK="$ROOT/$SDK" ;;
esac
if [ ! -d "${SDK:-}" ]; then
  echo "ERROR: SDK not found. Pass SDK=/path/to/iPhoneOS14.5.sdk" >&2
  exit 1
fi
echo "Using SDK: $SDK"

BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/JumpnBump.app"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN"

# LF-only entitlements
python3 - "$ROOT/ios/entitlements.plist" "$APP/entitlements.plist" << 'PYLF'
import sys
src, dst = sys.argv[1], sys.argv[2]
data = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(dst, "wb").write(data)
if b"\r" in data:
    raise SystemExit("entitlements still contain CR")
PYLF

# Home-screen icons: Jiffy cropped from rabbit.gob (76 + 152, iOS 9 iPad)
if [ ! -f "$ROOT/assets/Icon.png" ] || [ ! -f "$ROOT/assets/Icon@2x.png" ]; then
  echo "ERROR: missing Jiffy icons in $ROOT/assets (Icon.png 76x76, Icon@2x.png 152x152)" >&2
  exit 1
fi
cp "$ROOT/assets/Icon.png" "$APP/Icon.png"
cp "$ROOT/assets/Icon@2x.png" "$APP/Icon@2x.png"

COMMON_FLAGS=(
  -arch armv7
  -mno-thumb
  -miphoneos-version-min=9.3
  -fobjc-runtime=ios-9.3
  -fobjc-arc
  -fno-modules
  -Os
  -isysroot "$SDK"
  -I"$ROOT/ios/src"
)

echo "Compiling…"
clang "${COMMON_FLAGS[@]}" \
  -framework Foundation \
  -framework UIKit \
  -framework QuartzCore \
  -framework CoreGraphics \
  -framework MultipeerConnectivity \
  -Wl,-ld_classic \
  -o "$APP/JumpnBump" \
  "$ROOT/ios/src/"*.m

if nm -gU "$APP/JumpnBump" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/JumpnBump" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$APP/entitlements.plist" "$APP/JumpnBump"

python3 - "$APP/JumpnBump" << 'PYCHK'
import subprocess, sys
out = subprocess.check_output(["/opt/homebrew/bin/ldid", "-e", sys.argv[1]])
if b"\r" in out:
    raise SystemExit("ERROR: embedded entitlements contain CR")
print("entitlements OK (LF-only, %d bytes)" % len(out))
PYCHK

cp "$ROOT/ios/Info.plist" "$APP/Info.plist"
if [ ! -f "$ROOT/assets/jumpbump.dat" ]; then
  echo "ERROR: missing $ROOT/assets/jumpbump.dat (from jamsinclair/jumpnbump.js)" >&2
  exit 1
fi
cp "$ROOT/assets/jumpbump.dat" "$APP/jumpbump.dat"
mkdir -p "$APP/levels"
if [ -d "$ROOT/assets/levels" ]; then
  cp "$ROOT/assets/levels/"*.dat "$APP/levels/"
fi
printf 'APPL????' > "$APP/PkgInfo"

sed "s/^Version:.*/Version: $VERSION/" "$ROOT/control" > "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
# uicache as mobile, never root — root uicache exposes hidden iOS 9 system apps.
(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &
exit 0
POST
chmod 0755 "$PKG/DEBIAN/postinst"

DEB_WORK="$BUILD/deb_work"
rm -rf "$DEB_WORK"
mkdir -p "$DEB_WORK"
printf '2.0\n' > "$DEB_WORK/debian-binary"

python3 - "$PKG" "$DEB_WORK" << 'PYTAR'
import os, sys, tarfile
pkg, work = sys.argv[1], sys.argv[2]

def make_tgz(src_dir, out_tgz, arc_root):
    with tarfile.open(out_tgz, "w:gz", format=tarfile.USTAR_FORMAT) as tf:
        for root, dirs, files in os.walk(src_dir):
            dirs.sort()
            files.sort()
            rel_dir = os.path.relpath(root, src_dir)
            arc_dir = arc_root if rel_dir == "." else os.path.join(arc_root, rel_dir)
            ti = tf.gettarinfo(root, arcname=arc_dir)
            ti.uid = 0; ti.gid = 0; ti.uname = "root"; ti.gname = "wheel"
            ti.pax_headers.clear()
            tf.addfile(ti)
            for fn in files:
                fp = os.path.join(root, fn)
                ti = tf.gettarinfo(fp, arcname=os.path.join(arc_dir, fn))
                ti.uid = 0; ti.gid = 0; ti.uname = "root"; ti.gname = "wheel"
                ti.pax_headers.clear()
                with open(fp, "rb") as f:
                    tf.addfile(ti, f)

make_tgz(os.path.join(pkg, "DEBIAN"), os.path.join(work, "control.tar.gz"), ".")
make_tgz(os.path.join(pkg, "Applications"), os.path.join(work, "data.tar.gz"), "./Applications")
PYTAR

DEB_OUT="$ROOT/com.whiting.jumpnbump_${VERSION}_iphoneos-arm.deb"
rm -f "$DEB_OUT"
python3 - "$DEB_WORK" "$DEB_OUT" << 'PYDEB'
import os, sys, time
work, out = sys.argv[1], sys.argv[2]
now = int(time.time())
with open(out, "wb") as f:
    f.write(b"!<arch>\n")
    for name in ("debian-binary", "control.tar.gz", "data.tar.gz"):
        data = open(os.path.join(work, name), "rb").read()
        hdr = f"{name:<16}{now:<12}0     0     100644  {len(data):<10}`\n".encode("ascii")
        f.write(hdr + data + (b"\n" if len(data) % 2 else b""))
PYDEB

file "$APP/JumpnBump"
ls -lh "$DEB_OUT"
echo "built $DEB_OUT"
