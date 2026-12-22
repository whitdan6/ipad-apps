#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-$ROOT/../.sdk/iPhoneOS14.5.sdk}"
# Resolve relative SDK paths against this script's directory, not the caller's CWD quirks.
case "$SDK" in
  /*) ;;
  *) SDK="$ROOT/$SDK" ;;
esac
if [ ! -d "$SDK" ]; then
  echo "ERROR: SDK not found at $SDK" >&2
  exit 1
fi
BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/P1SController.app"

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
            # Dark slate background with green/orange P1S frame & nozzle accent
            in_frame = (0.18 <= nx <= 0.82 and 0.16 <= ny <= 0.84) and not (0.25 <= nx <= 0.75 and 0.25 <= ny <= 0.74)
            in_bed = (0.28 <= nx <= 0.72 and 0.68 <= ny <= 0.74)
            in_nozzle = (0.45 <= nx <= 0.55 and 0.30 <= ny <= 0.48) or (0.48 <= nx <= 0.52 and 0.48 <= ny <= 0.55)
            if in_nozzle:
                rgb = b"\x22\xc5\x5e"
            elif in_bed:
                rgb = b"\xf5\x9e\x0b"
            elif in_frame:
                rgb = b"\x3b\x82\xf6"
            else:
                rgb = b"\x12\x14\x17"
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
  -Wl,-ld_classic \
  -o "$APP/P1SController" \
  "$ROOT/"*.m

if nm -gU "$APP/P1SController" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/P1SController" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$ROOT/entitlements.plist" "$APP/P1SController"
cp "$ROOT/Resources/Info.plist" "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"

# Add CFBundleIconFiles to Info.plist if missing
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles array" "$APP/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles:0 string Icon.png" "$APP/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles:1 string Icon@2x.png" "$APP/Info.plist" 2>/dev/null || true

cp "$ROOT/control" "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
uicache -p /Applications/P1SController.app 2>/dev/null || uicache 2>/dev/null || true
exit 0
POST
chmod 0755 "$PKG/DEBIAN/postinst"

# Build standard .deb using tar + ar (no dpkg-deb required on macOS)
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

DEB_OUT="$BUILD/P1SController_1.0.1_iphoneos-arm.deb"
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
cp -f "$DEB_OUT" "$ROOT/P1SController_1.0.1_iphoneos-arm.deb"
# Keep stable deploy path used by README one-paste
cp -f "$DEB_OUT" "$ROOT/P1SController_1.0.0_iphoneos-arm.deb"
file "$APP/P1SController"
ls -lh "$DEB_OUT" "$ROOT/P1SController_1.0.1_iphoneos-arm.deb"
