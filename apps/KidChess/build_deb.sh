#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-$ROOT/../P1S-Controller/.sdk/iPhoneOS14.5.sdk}"
if [ ! -d "$SDK" ]; then
  SDK="$ROOT/../.sdk/iPhoneOS14.5.sdk"
fi
BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/KidChess.app"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN"

# Generate crisp chess knight app icon (76x76 & 152x152)
python3 - "$APP" << 'PY'
import struct, sys, zlib
out = sys.argv[1]

def png(path, size):
    raw = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            nx, ny = x / float(size), y / float(size)
            # Chessboard 2x2 subtle background
            sq = ((int(nx * 2) + int(ny * 2)) % 2 == 0)
            bg = (36, 72, 128) if sq else (28, 56, 102)
            # Simple stylized crown/knight emblem in center
            cx, cy = nx - 0.5, ny - 0.5
            in_base = (0.28 <= nx <= 0.72 and 0.68 <= ny <= 0.78)
            in_body = (0.34 <= nx <= 0.66 and 0.34 <= ny <= 0.68) and not (nx < 0.44 and 0.44 <= ny <= 0.56)
            in_head = (0.30 <= nx <= 0.62 and 0.22 <= ny <= 0.40)
            if in_base or in_body or in_head:
                rgb = bytes((245, 210, 95))
            else:
                rgb = bytes(bg)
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

clang -arch armv7 \
  -mno-thumb \
  -miphoneos-version-min=9.3 \
  -fobjc-runtime=ios-9.3 \
  -fobjc-arc \
  -fno-modules \
  -Os \
  -isysroot "$SDK" \
  -I"$ROOT" \
  -framework Foundation \
  -framework UIKit \
  -framework CFNetwork \
  -framework CoreGraphics \
  -framework Security \
  -framework CoreImage \
  -framework QuartzCore \
  -framework MultipeerConnectivity \
  -Wl,-ld_classic \
  -o "$APP/KidChess" \
  "$ROOT/"*.m

if nm -gU "$APP/KidChess" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/KidChess" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$ROOT/entitlements.plist" "$APP/KidChess"
cp "$ROOT/Resources/Info.plist" "$APP/Info.plist"
cp "$ROOT/Resources/isrgrootx1.der" "$APP/isrgrootx1.der"
printf 'APPL????' > "$APP/PkgInfo"

/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles array" "$APP/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles:0 string Icon.png" "$APP/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles:1 string Icon@2x.png" "$APP/Info.plist" 2>/dev/null || true

cp "$ROOT/control" "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
uicache -p /Applications/KidChess.app 2>/dev/null || uicache 2>/dev/null || true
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

DEB_OUT="$ROOT/KidChess_1.2.1_iphoneos-arm.deb"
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
file "$APP/KidChess"
ls -lh "$DEB_OUT"
