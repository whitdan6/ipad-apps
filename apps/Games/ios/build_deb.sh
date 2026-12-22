#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="1.1.5"
if [ -z "${SDK:-}" ]; then
  for cand in \
    "$ROOT/../../.sdk/iPhoneOS14.5.sdk" \
    "$HOME/Documents/ipads/Apps developed/.sdk/iPhoneOS14.5.sdk" \
    "$HOME/theos/sdks/iPhoneOS14.5.sdk" \
    "/opt/theos/sdks/iPhoneOS14.5.sdk"; do
    if [ -d "$cand" ]; then
      SDK="$cand"
      break
    fi
  done
fi
if [ -z "${SDK:-}" ] || [ ! -d "$SDK" ]; then
  echo "ERROR: iPhoneOS14.5.sdk not found. Pass SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh" >&2
  exit 1
fi
echo "Using SDK: $SDK"

BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/Games.app"
PUBLIC="$ROOT/../public"

rm -rf "$PKG"
mkdir -p "$APP" "$PKG/DEBIAN"

# Prefer existing icons from prior build; else generate.
if [ -f "$ROOT/build/Games.app/Icon.png" ]; then
  cp "$ROOT/build/Games.app/Icon.png" "$APP/Icon.png"
  cp "$ROOT/build/Games.app/Icon@2x.png" "$APP/Icon@2x.png"
else
  python3 - "$APP" << 'PY'
import struct, sys, zlib
out = sys.argv[1]

def png(path, size):
    raw = []
    cx, cy, r = size * 0.50, size * 0.52, size * 0.18
    ring = size * 0.035
    glow = size * 0.34
    r2, g2 = r * r, glow * glow
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            dx, dy = x - cx, y - cy
            d2 = dx * dx + dy * dy
            disk = abs(dy) < size * 0.045 and abs(dx) < size * 0.30 and d2 > r2
            if d2 <= r2:
                rgb = b"\x00\x00\x00"
            elif d2 <= (r + ring) * (r + ring):
                rgb = b"\xff\xf6\xc2"
            elif disk:
                rgb = b"\xff\x8a\x2e" if (x // max(1, size // 24)) % 2 else b"\xff\x5a\x28"
            elif d2 <= g2:
                rgb = b"\x1b\x10\x33"
            else:
                rgb = b"\x07\x04\x14"
            row += rgb
        raw.append(bytes(row))
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    blob = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(b"".join(raw), 9)) + chunk(b"IEND", b"")
    open(path, "wb").write(blob)

png(out + "/Icon.png", 76)
png(out + "/Icon@2x.png", 152)
PY
fi

# Ensure entitlements are LF-only before ldid
python3 - "$ROOT/entitlements.plist" << 'PYLF'
import sys
p = sys.argv[1]
data = open(p, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(p, "wb").write(data)
PYLF

clang -arch armv7 \
  -mno-thumb \
  -miphoneos-version-min=9.3 \
  -fobjc-runtime=ios-9.3 \
  -fobjc-arc \
  -fno-modules \
  -Os \
  -isysroot "$SDK" \
  -I"$ROOT/src" \
  -framework Foundation \
  -framework UIKit \
  -framework CFNetwork \
  -framework CoreGraphics \
  -framework QuartzCore \
  -Wl,-ld_classic \
  -o "$APP/Games" \
  "$ROOT/src/"*.m

if nm -gU "$APP/Games" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/Games" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$ROOT/entitlements.plist" "$APP/Games"
cp "$ROOT/Info.plist" "$APP/Info.plist"
cp "$ROOT/entitlements.plist" "$APP/entitlements.plist"
cp "$PUBLIC/"*.html "$APP/"
printf 'APPL????' > "$APP/PkgInfo"

# Also refresh conventional sync path used by AI_README
mkdir -p "$ROOT/build/Games.app"
cp -R "$APP/"* "$ROOT/build/Games.app/"

cp "$ROOT/control" "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
(uicache -p /Applications/Games.app >/dev/null 2>&1 || uicache >/dev/null 2>&1) &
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

DEB_OUT="$ROOT/../com.browens.games_${VERSION}_iphoneos-arm.deb"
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

file "$APP/Games"
ls -lh "$DEB_OUT"
echo "built $DEB_OUT"
