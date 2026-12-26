#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-$ROOT/../.sdk/iPhoneOS14.5.sdk}"
if [ ! -d "$SDK" ]; then
  echo "ERROR: SDK not found at $SDK" >&2
  exit 1
fi

BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/ChristmasBingo.app"
VERSION="2.0.7"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN"

# Extract icons from assets/cb_assets.tar.gz directly into the .app bundle
if [ -f "$ROOT/assets/cb_assets.tar.gz" ]; then
  tar -xzf "$ROOT/assets/cb_assets.tar.gz" -C "$APP"
else
  echo "ERROR: assets/cb_assets.tar.gz missing" >&2
  exit 1
fi

# Compile native armv7 Objective-C binary for iOS 9.3.5
clang -arch armv7 \
  -mno-thumb \
  -miphoneos-version-min=9.3 \
  -fobjc-runtime=ios-9.3 \
  -fobjc-arc \
  -fno-modules \
  -Os \
  -isysroot "$SDK" \
  -I"$ROOT/ios/src" \
  -framework Foundation \
  -framework UIKit \
  -framework CoreGraphics \
  -framework QuartzCore \
  -framework CoreImage \
  -framework MultipeerConnectivity \
  -Wl,-ld_classic \
  -o "$APP/ChristmasBingo" \
  "$ROOT/ios/src/"*.m

if nm -gU "$APP/ChristmasBingo" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses iOS 13+ runtime symbol" >&2
  nm -gU "$APP/ChristmasBingo" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

# Enforce Unix LF-only entitlements
python3 - "$ROOT/ios/entitlements.plist" "$APP/entitlements.plist" << 'PYLF'
import sys
data = open(sys.argv[1], "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(sys.argv[2], "wb").write(data)
PYLF

/opt/homebrew/bin/ldid -S"$APP/entitlements.plist" "$APP/ChristmasBingo"

cp "$ROOT/ios/Info.plist" "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"
chmod 644 "$APP"/*.png "$APP/Info.plist" "$APP/entitlements.plist" "$APP/PkgInfo"
# Keep Info.plist and entitlements LF-only for iOS 9
python3 - "$APP/Info.plist" "$APP/entitlements.plist" << 'PYLF2'
import sys
for path in sys.argv[1:]:
    data = open(path, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
    open(path, "wb").write(data)
PYLF2
chmod 755 "$APP/ChristmasBingo"

cp "$ROOT/control" "$PKG/DEBIAN/control"

cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
chmod 644 /Applications/ChristmasBingo.app/*.png /Applications/ChristmasBingo.app/Info.plist /Applications/ChristmasBingo.app/entitlements.plist /Applications/ChristmasBingo.app/PkgInfo 2>/dev/null || true
chmod 755 /Applications/ChristmasBingo.app/ChristmasBingo 2>/dev/null || true
(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &
exit 0
POST
chmod 0755 "$PKG/DEBIAN/postinst"

DEB_WORK="$BUILD/deb_work"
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

DEB_NAME="com.whiting.christmasbingo_${VERSION}_iphoneos-arm.deb"
DEB_OUT="$ROOT/$DEB_NAME"
if [ "$DEB_NAME" = "com.whiting.christmasbingo_2.0.0_iphoneos-arm.deb" ] || [ "$DEB_NAME" = "com.whiting.christmasbingo_2.0.1_iphoneos-arm.deb" ] || [ "$DEB_NAME" = "com.whiting.christmasbingo_2.0.2_iphoneos-arm.deb" ]; then
  echo "ERROR: refusing to overwrite an earlier Bingo package" >&2
  exit 1
fi
for older in 2.0.0 2.0.1 2.0.2; do
  if [ ! -f "$ROOT/com.whiting.christmasbingo_${older}_iphoneos-arm.deb" ]; then
    echo "ERROR: missing earlier package com.whiting.christmasbingo_${older}_iphoneos-arm.deb" >&2
    exit 1
  fi
done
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

file "$APP/ChristmasBingo"
ls -lh "$DEB_OUT"
echo "BUILT OK: $DEB_OUT"
