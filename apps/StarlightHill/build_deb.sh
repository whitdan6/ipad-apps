#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-$ROOT/../.sdk/iPhoneOS14.5.sdk}"
if [ ! -d "$SDK" ]; then
  SDK="$ROOT/../P1S-Controller/.sdk/iPhoneOS14.5.sdk"
fi
if [ ! -d "$SDK" ]; then
  echo "ERROR: iPhoneOS14.5.sdk not found. Set SDK=/path/to/iPhoneOS14.5.sdk" >&2
  exit 1
fi

BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/StarlightHill.app"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN"

# Generate crisp Starlight Hill alpine icon (76x76 and 152x152)
python3 - "$APP" << 'PY'
import math, struct, sys, zlib
out = sys.argv[1]

def make_icon(path, size):
    raw = []
    for y in range(size):
        row = bytearray([0])
        ny = y / float(size)
        for x in range(size):
            nx = x / float(size)
            r = int(18 + 26 * ny)
            g = int(34 + 44 * ny)
            b = int(78 + 70 * ny)
            peak = 0.34 + abs(nx - 0.5) * 0.85
            if ny > peak:
                if ny < peak + 0.14:
                    r, g, b = 242, 248, 255
                else:
                    r, g, b = 196, 222, 248
            track_x = 0.5 + 0.18 * math.sin((ny - 0.45) * 5.2)
            if ny > 0.46 and abs(nx - track_x) < 0.045:
                r, g, b = 255, 198, 68
            dx, dy = nx - 0.5, ny - 0.21
            dist = math.hypot(dx, dy)
            ang = math.atan2(dy, dx)
            star_r = 0.055 + 0.038 * math.cos(5.0 * ang)
            if dist < star_r:
                r, g, b = 255, 224, 92
            row += bytes((r, g, b))
        raw.append(bytes(row))
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    blob = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(b"".join(raw), 9)) + chunk(b"IEND", b"")
    open(path, "wb").write(blob)

make_icon(out + "/Icon-76.png", 76)
make_icon(out + "/Icon-76@2x.png", 152)
PY

clang -arch armv7 \
  -mno-thumb \
  -miphoneos-version-min=9.3 \
  -fobjc-runtime=ios-9.3 -fno-objc-convert-messages-to-runtime-calls \
  -fobjc-arc \
  -fno-modules \
  -Os \
  -Werror=unguarded-availability -Wall -Wextra -Wno-unused-parameter \
  -isysroot "$SDK" \
  -I"$ROOT" \
  -framework Foundation \
  -framework UIKit \
  -framework JavaScriptCore -lz \
  -framework SceneKit \
  -framework AVFoundation \
  -framework AudioToolbox \
  -framework CFNetwork \
  -framework CoreGraphics \
  -framework Security \
  -framework QuartzCore \
  -o "$APP/StarlightHill" \
  "$ROOT/"*.c "$ROOT/"*.m

if nm -gu "$APP/StarlightHill" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses an iOS 13+ ObjC runtime symbol iOS 9 does not have" >&2
  nm -gu "$APP/StarlightHill" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

if grep -q $'\r' "$ROOT/entitlements.plist"; then
  echo "ERROR: entitlements.plist contains CRLF line endings!" >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$ROOT/entitlements.plist" "$APP/StarlightHill"
# The system partition (/) on the iPad mini 1 is only ~2 GB and nearly full, so the
# ~95 MB Art bundle lives on the data partition (/var, ~13 GB free) and the app
# bundle carries a symlink: /Applications/StarlightHill.app/Art -> /var/StarlightHill/Art
if [ ! -f "$ROOT/Resources/Art/Mountain.bin" ]; then
  echo "ERROR: Resources/Art/Mountain.bin is missing (not stored in git because it is ~92 MB)." >&2
  echo "Regenerate it with: npm ci --prefix tools && node tools/bake.cjs" >&2
  exit 1
fi
mkdir -p "$PKG/var/StarlightHill"
cp -R "$ROOT/Resources/Art" "$PKG/var/StarlightHill/Art"
ln -s /var/StarlightHill/Art "$APP/Art"
cp "$ROOT/Resources/Info.plist" "$APP/Info.plist"
cp "$ROOT/certs/"*.der "$APP/"
printf 'APPL????' > "$APP/PkgInfo"

/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles array" "$APP/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles:0 string Icon-76.png" "$APP/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFiles:1 string Icon-76@2x.png" "$APP/Info.plist" 2>/dev/null || true

cp "$ROOT/control" "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
# dpkg's tar can leave an empty directory where the Art symlink belongs when the
# previous install had Art as a real directory. Make sure the symlink exists.
APP=/Applications/StarlightHill.app
if [ -d /var/StarlightHill/Art ] && [ ! -L "$APP/Art" ]; then
  rmdir "$APP/Art" 2>/dev/null || rm -rf "$APP/Art"
  ln -s /var/StarlightHill/Art "$APP/Art"
fi
(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &
exit 0
POST
chmod 0755 "$PKG/DEBIAN/postinst"
cat << 'PRERM' > "$PKG/DEBIAN/prerm"
#!/bin/sh
# On removal (not upgrade) delete the art stored on the data partition.
if [ "$1" = "remove" ] || [ "$1" = "purge" ]; then
  rm -rf /var/StarlightHill
fi
exit 0
PRERM
chmod 0755 "$PKG/DEBIAN/prerm"

DEB_WORK="$BUILD/deb_work"
mkdir -p "$DEB_WORK"
printf '2.0\n' > "$DEB_WORK/debian-binary"
python3 - "$PKG" "$DEB_WORK" << 'PYTAR'
import os, sys, tarfile
pkg, work = sys.argv[1], sys.argv[2]

def make_tgz(src_dir, out_tgz, arc_root, extra=()):
    with tarfile.open(out_tgz, "w:gz", format=tarfile.USTAR_FORMAT) as tf:
        def add_tree(src_dir, arc_root):
          for root, dirs, files in os.walk(src_dir):
            dirs.sort()
            files.sort()
            rel_dir = os.path.relpath(root, src_dir)
            arc_dir = arc_root if rel_dir == "." else os.path.join(arc_root, rel_dir)
            ti = tf.gettarinfo(root, arcname=arc_dir)
            ti.uid = 0; ti.gid = 0; ti.uname = "root"; ti.gname = "wheel"
            ti.pax_headers.clear()
            tf.addfile(ti)
            links = [d for d in dirs if os.path.islink(os.path.join(root, d))]
            dirs[:] = [d for d in dirs if d not in links]
            for fn in sorted(files + links):
                fp = os.path.join(root, fn)
                ti = tf.gettarinfo(fp, arcname=os.path.join(arc_dir, fn))
                ti.uid = 0; ti.gid = 0; ti.uname = "root"; ti.gname = "wheel"
                ti.pax_headers.clear()
                if ti.issym() or ti.islnk():
                    tf.addfile(ti)
                    continue
                with open(fp, "rb") as f:
                    tf.addfile(ti, f)
        add_tree(src_dir, arc_root)
        for d, a in extra:
            add_tree(d, a)

make_tgz(os.path.join(pkg, "DEBIAN"), os.path.join(work, "control.tar.gz"), ".")
make_tgz(os.path.join(pkg, "Applications"), os.path.join(work, "data.tar.gz"), "./Applications",
         extra=[(os.path.join(pkg, "var"), "./var")])
PYTAR

DEB_OUT="$ROOT/com.whiting.starlighthill_1.1.1_iphoneos-arm.deb"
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

file "$APP/StarlightHill"
ls -lh "$DEB_OUT"
echo "BUILD_OK"
