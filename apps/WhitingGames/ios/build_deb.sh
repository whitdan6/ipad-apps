#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${SDK:-}" ]; then
  for cand in \
    "$ROOT/../../.sdk/iPhoneOS14.5.sdk" \
    "$HOME/theos/sdks/iPhoneOS14.5.sdk" \
    "/opt/theos/sdks/iPhoneOS14.5.sdk" \
    "$HOME"/.gemini/tasks/*/workspace/.sdk/iPhoneOS14.5.sdk \
    "$HOME"/Projects/*/.sdk/iPhoneOS14.5.sdk \
    "$HOME"/Documents/ipads/.sdk/iPhoneOS14.5.sdk; do
    if [ -d "$cand" ]; then
      SDK="$cand"
      break
    fi
  done
fi
if [ -z "${SDK:-}" ] || [ ! -d "$SDK" ]; then
  FOUND="$(find "$HOME" -maxdepth 6 -name "iPhoneOS14.5.sdk" -type d 2>/dev/null | sed -n 1p || true)"
  if [ -n "$FOUND" ]; then
    SDK="$FOUND"
  fi
fi
if [ -z "${SDK:-}" ] || [ ! -d "$SDK" ]; then
  echo "ERROR: iPhoneOS14.5.sdk not found. Pass SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh" >&2
  exit 1
fi
echo "Using SDK: $SDK"

BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/WhitingGames.app"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN"

# Generate clean iPad app icon (76x76 & 152x152)
python3 - "$APP" << 'PY'
import struct, sys, zlib
out = sys.argv[1]

def png(path, size):
    raw = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            nx, ny = x / float(size), y / float(size)
            in_card = (0.18 <= nx <= 0.82 and 0.14 <= ny <= 0.86)
            in_inner = (0.24 <= nx <= 0.76 and 0.20 <= ny <= 0.80)
            in_dot = ((nx - 0.5)**2 + (ny - 0.5)**2) <= 0.018
            if in_dot:
                rgb = b"\xf5\x9e\x0b"
            elif in_inner:
                rgb = b"\x1d\x4e\xd8"
            elif in_card:
                rgb = b"\x93\xc5\xfd"
            else:
                rgb = b"\x0d\x13\x1c"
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
  -I"$ROOT/src" \
  -framework Foundation \
  -framework UIKit \
  -framework JavaScriptCore \
  -framework AudioToolbox \
  -framework CoreGraphics \
  -framework QuartzCore \
  -framework CoreImage \
  -Wl,-ld_classic \
  -o "$APP/WhitingGames" \
  "$ROOT/src/"*.m

if nm -gU "$APP/WhitingGames" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$ROOT/entitlements.plist" "$APP/WhitingGames"
cp "$ROOT/Info.plist" "$APP/Info.plist"
cp "$ROOT/../web/index.html" "$APP/"
cp "$ROOT/../web/styles.css" "$APP/"
cp "$ROOT/../web/engine.js" "$APP/"
cp "$ROOT/../web/bots.js" "$APP/"
cp "$ROOT/../web/views.js" "$APP/"
cp "$ROOT/../web/app.js" "$APP/"
printf 'APPL????' > "$APP/PkgInfo"

cp "$ROOT/control" "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
uicache -p /Applications/WhitingGames.app 2>/dev/null || uicache 2>/dev/null || true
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

DEB_OUT="$BUILD/WhitingGames_1.0.4_iphoneos-arm.deb"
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

file "$APP/WhitingGames"
ls -lh "$DEB_OUT"
