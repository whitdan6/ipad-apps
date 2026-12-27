#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-$ROOT/../.sdk/iPhoneOS14.5.sdk}"
if [ ! -d "$SDK" ]; then
  echo "ERROR: SDK not found at $SDK" >&2
  exit 1
fi
if [ ! -f "$ROOT/content/catalog.json" ]; then
  echo "ERROR: content pack missing. Run tools/prepare_content.py first." >&2
  exit 1
fi

BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/Scriptures.app"
VERSION="1.0.3"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN"

python3 - "$APP" << 'PY'
import struct, sys, zlib
out = sys.argv[1]

def png(path, size):
    raw = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            nx, ny = x / float(size), y / float(size)
            border = nx < 0.08 or nx > 0.92 or ny < 0.08 or ny > 0.92
            # simple open-book mark
            book = 0.22 < nx < 0.78 and 0.28 < ny < 0.74
            gutter = abs(nx - 0.50) < 0.025 and 0.30 < ny < 0.72
            if gutter:
                rgb = b"\xd6\xb0\x56"
            elif book:
                rgb = b"\xf7\xf1\xde"
            elif border:
                rgb = b"\x1e\x3a\x6e"
            else:
                rgb = b"\x2b\x5a\xa6"
            row += rgb
        raw.append(bytes(row))
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    blob = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(b"".join(raw), 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(blob)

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
  -Wall -Wno-unused-parameter -Wno-deprecated-declarations \
  -isysroot "$SDK" \
  -I"$ROOT/ios/src" \
  -framework Foundation \
  -framework UIKit \
  -framework CoreGraphics \
  -framework QuartzCore \
  -o "$APP/Scriptures" \
  "$ROOT/ios/src/"*.m

if nm -gU "$APP/Scriptures" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/Scriptures" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

python3 - "$ROOT/ios/entitlements.plist" "$APP/entitlements.plist" << 'PY'
import sys
data = open(sys.argv[1], "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(sys.argv[2], "wb").write(data)
PY
/opt/homebrew/bin/ldid -S"$APP/entitlements.plist" "$APP/Scriptures"

python3 - "$ROOT/ios/Info.plist" "$APP/Info.plist" << 'PY'
import sys
data = open(sys.argv[1], "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(sys.argv[2], "wb").write(data)
PY

# Scripture and music files are large. Keep them on the data partition;
# the iPad system partition is too small for the full pack.
mkdir -p "$PKG/var/mobile/Library/Scriptures"
cp -R "$ROOT/content" "$PKG/var/mobile/Library/Scriptures/content"
printf 'APPL????' > "$APP/PkgInfo"
chmod 755 "$APP/Scriptures"
chmod 644 "$APP/Info.plist" "$APP/entitlements.plist" "$APP/PkgInfo" "$APP/Icon.png" "$APP/Icon@2x.png"

python3 - "$ROOT/control" "$PKG/DEBIAN/control" "$VERSION" << 'PY'
import sys
src, dst, ver = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode("utf-8").splitlines()
out = [("Version: " + ver if ln.startswith("Version:") else ln) for ln in lines]
open(dst, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
PY

cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
chmod 755 /Applications/Scriptures.app/Scriptures 2>/dev/null || true
chown -R mobile:mobile /var/mobile/Library/Scriptures 2>/dev/null || true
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

data_tgz = os.path.join(work, "data.tar.gz")
with tarfile.open(data_tgz, "w:gz", format=tarfile.USTAR_FORMAT) as tf:
    for top in ("Applications", "var"):
        src_dir = os.path.join(pkg, top)
        if not os.path.isdir(src_dir):
            continue
        for root, dirs, files in os.walk(src_dir):
            dirs.sort()
            files.sort()
            rel_dir = os.path.relpath(root, pkg)
            arc_dir = "./" + rel_dir
            ti = tf.gettarinfo(root, arcname=arc_dir)
            ti.uid = 0; ti.gid = 0; ti.uname = "root"; ti.gname = "wheel"
            ti.pax_headers.clear()
            tf.addfile(ti)
            for fn in files:
                fp = os.path.join(root, fn)
                ti = tf.gettarinfo(fp, arcname=os.path.join(arc_dir, fn))
                ti.uid = 501 if top == "var" else 0
                ti.gid = 501 if top == "var" else 0
                ti.uname = "mobile" if top == "var" else "root"
                ti.gname = "mobile" if top == "var" else "wheel"
                ti.pax_headers.clear()
                with open(fp, "rb") as f:
                    tf.addfile(ti, f)
PYTAR

DEB_OUT="$ROOT/com.whiting.scriptures_${VERSION}_iphoneos-arm.deb"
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

echo "OK: Built $DEB_OUT"
ls -lh "$DEB_OUT"
