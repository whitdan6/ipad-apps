#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-$ROOT/../.sdk/iPhoneOS14.5.sdk}"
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
APP="$PKG/Applications/KidColoring.app"
VERSION="1.2.18"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN" "$APP/pages"

# Prefer crayon icons from public/; fall back to generated teal stub.
if [ -f "$ROOT/public/Icon.png" ] && [ -f "$ROOT/public/Icon@2x.png" ]; then
  cp "$ROOT/public/Icon.png" "$APP/Icon.png"
  cp "$ROOT/public/Icon@2x.png" "$APP/Icon@2x.png"
else
  python3 - "$APP" << 'PY'
import struct, sys, zlib
out = sys.argv[1]

def png(path, size):
    raw = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            nx, ny = x / float(size), y / float(size)
            cx, cy = nx - 0.5, ny - 0.55
            stick = abs(cx) < 0.06 and 0.25 <= ny <= 0.78
            tip = (cx * cx + (ny - 0.22) * (ny - 0.22)) < 0.018
            if tip:
                rgb = bytes((255, 120, 80))
            elif stick:
                rgb = bytes((240, 220, 90))
            else:
                rgb = bytes((45, 160, 150))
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

# Native UIKit sources (no UIWebView / no index.html)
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
  -framework CFNetwork \
  -framework CoreGraphics \
  -framework QuartzCore \
  -framework AVFoundation \
  -Wl,-ld_classic \
  -o "$APP/KidColoring" \
  "$ROOT/ios/src/"*.m

if nm -gU "$APP/KidColoring" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/KidColoring" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

# Entitlements MUST be Unix LF only — CRLF makes iOS 9 OSUnserializeXML fail at launch.
python3 - "$ROOT/ios/entitlements.plist" "$APP/entitlements.plist" << 'PYLF'
import sys
src, dst = sys.argv[1], sys.argv[2]
data = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(dst, "wb").write(data)
if b"\r" in data:
    raise SystemExit("entitlements still contain CR")
PYLF

/opt/homebrew/bin/ldid -S"$APP/entitlements.plist" "$APP/KidColoring"

python3 - "$APP/KidColoring" << 'PYCHK'
import subprocess, sys
out = subprocess.check_output(["/opt/homebrew/bin/ldid", "-e", sys.argv[1]])
if b"\r" in out:
    raise SystemExit("ERROR: embedded entitlements contain CR (CRLF) — iOS 9 will crash on launch")
print("entitlements OK (LF-only, %d bytes)" % len(out))
PYCHK

# Bump Info.plist version in-place for the package
python3 - "$ROOT/ios/Info.plist" "$APP/Info.plist" "$VERSION" << 'PYPLIST'
import sys, re
src, dst, ver = sys.argv[1], sys.argv[2], sys.argv[3]
data = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode("utf-8")
data = re.sub(r"(<key>CFBundleShortVersionString</key>\s*<string>)[^<]+", r"\g<1>" + ver, data)
# CFBundleVersion integer-ish bump: use major*100+minor*10+patch style from ver
parts = [int(x) for x in ver.split(".")]
build = parts[0]*100 + (parts[1] if len(parts)>1 else 0)*10 + (parts[2] if len(parts)>2 else 0)
data = re.sub(r"(<key>CFBundleVersion</key>\s*<string>)[^<]+", r"\g<1>" + str(build), data)
open(dst, "w", encoding="utf-8", newline="\n").write(data)
PYPLIST

# Unique A–Z line-art PNG pages (26 dino + 26 fairy + 26 equip) for [NSBundle pathForResource]
PAGE_COUNT=0
shopt -s nullglob
for png in "$ROOT"/public/pages/dino-*.png "$ROOT"/public/pages/fairy-*.png "$ROOT"/public/pages/equip-*.png; do
  [ -f "$png" ] || continue
  case "$(basename "$png")" in
    *_*|*raw*) continue ;;
  esac
  cp "$png" "$APP/"
  PAGE_COUNT=$((PAGE_COUNT+1))
done
shopt -u nullglob
if [ "$PAGE_COUNT" -lt 78 ]; then
  echo "ERROR: expected 78 unique A–Z sheets (dino+fairy+equip), found $PAGE_COUNT" >&2
  exit 1
fi
if [ -f "$ROOT/dino-art-reference.png" ]; then
  cp "$ROOT/dino-art-reference.png" "$APP/dino-art-reference.png"
fi

printf 'APPL????' > "$APP/PkgInfo"
chmod 644 "$APP"/Icon.png "$APP"/Icon@2x.png "$APP"/Info.plist "$APP"/entitlements.plist "$APP"/PkgInfo
chmod 644 "$APP"/dino-*.png "$APP"/fairy-*.png "$APP"/equip-*.png 2>/dev/null || true
chmod 755 "$APP/KidColoring"
rmdir "$APP/pages" 2>/dev/null || true

# Voice clips live on the data partition; the system partition is nearly full.
VOICE="$PKG/var/mobile/Library/KidColoring/voice"
mkdir -p "$VOICE"
VOICE_COUNT=0
for clip in "$ROOT"/voice/*.caf; do
  [ -f "$clip" ] || continue
  cp "$clip" "$VOICE/"
  VOICE_COUNT=$((VOICE_COUNT+1))
done
if [ "$VOICE_COUNT" -ne 130 ]; then
  echo "ERROR: expected 130 voice clips (26 letters + 26 sounds + 78 creatures), found $VOICE_COUNT" >&2
  exit 1
fi
chmod 755 "$PKG/var/mobile/Library/KidColoring" "$VOICE"
chmod 644 "$VOICE"/*.caf

# control
python3 - "$ROOT/control" "$PKG/DEBIAN/control" "$VERSION" << 'PY'
import sys
src, dst, ver = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode().splitlines()
out = []
for line in lines:
    if line.startswith("Version:"):
        out.append("Version: " + ver)
    elif line.startswith("Description:"):
        out.append("Description: Kids Studio " + ver + " — recorded voice audio, letter cycle after coloring, shared daily timer, parent bar.")
    else:
        out.append(line)
open(dst, "w", newline="\n").write("\n".join(out) + "\n")
PY

cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
mkdir -p /Applications/KidColoring.app /var/mobile/Library/KidColoring
chmod 644 /Applications/KidColoring.app/Icon.png /Applications/KidColoring.app/Icon@2x.png /Applications/KidColoring.app/Info.plist /Applications/KidColoring.app/entitlements.plist /Applications/KidColoring.app/PkgInfo /Applications/KidColoring.app/dino-*.png /Applications/KidColoring.app/fairy-*.png /Applications/KidColoring.app/equip-*.png 2>/dev/null || true
chmod 755 /Applications/KidColoring.app/KidColoring 2>/dev/null || true
rm -f /Applications/KidColoring.app/index.html /Applications/KidColoring.app/page-*.png 2>/dev/null || true
chown -R mobile:mobile /var/mobile/Library/KidColoring 2>/dev/null || true
chmod 755 /var/mobile/Library/KidColoring/voice 2>/dev/null || true
chmod 644 /var/mobile/Library/KidColoring/voice/*.caf 2>/dev/null || true
rm -rf /var/mobile/Library/Caches/Snapshots/com.whiting.kidcoloring \
       /var/mobile/Library/Caches/com.whiting.kidcoloring 2>/dev/null || true
if [ -x /usr/bin/ldid ] || [ -x /usr/local/bin/ldid ] || command -v ldid >/dev/null 2>&1; then
  ldid -S/Applications/KidColoring.app/entitlements.plist /Applications/KidColoring.app/KidColoring 2>/dev/null || true
fi
(uicache -p /Applications/KidColoring.app 2>/dev/null || uicache 2>/dev/null || true) &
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
def add_tree(tf, src_dir, arc_root, user, uid, group):
    for root, dirs, files in os.walk(src_dir):
        dirs.sort()
        files.sort()
        rel_dir = os.path.relpath(root, src_dir)
        arc_dir = arc_root if rel_dir == "." else os.path.join(arc_root, rel_dir)
        ti = tf.gettarinfo(root, arcname=arc_dir)
        ti.uid = uid; ti.gid = uid; ti.uname = user; ti.gname = group
        ti.pax_headers.clear()
        tf.addfile(ti)
        for fn in files:
            fp = os.path.join(root, fn)
            ti = tf.gettarinfo(fp, arcname=os.path.join(arc_dir, fn))
            ti.uid = uid; ti.gid = uid; ti.uname = user; ti.gname = group
            ti.pax_headers.clear()
            with open(fp, "rb") as f:
                tf.addfile(ti, f)

with tarfile.open(os.path.join(work, "data.tar.gz"), "w:gz", format=tarfile.USTAR_FORMAT) as tf:
    add_tree(tf, os.path.join(pkg, "Applications"), "./Applications", "root", 0, "wheel")
    # Leave /var, /var/mobile and /var/mobile/Library out so their ownership is untouched.
    add_tree(tf, os.path.join(pkg, "var/mobile/Library/KidColoring"),
             "./var/mobile/Library/KidColoring", "mobile", 501, "mobile")
PYTAR

DEB_NAME="com.whiting.kidcoloring_${VERSION}_iphoneos-arm.deb"
DEB_OUT="$BUILD/$DEB_NAME"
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

cp -f "$DEB_OUT" "$ROOT/$DEB_NAME"
# Sync source Info.plist / control versions
python3 - "$ROOT/ios/Info.plist" "$VERSION" << 'PY'
import sys, re
p, ver = sys.argv[1], sys.argv[2]
data = open(p, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode()
data = re.sub(r"(<key>CFBundleShortVersionString</key>\s*<string>)[^<]+", r"\g<1>" + ver, data)
parts = [int(x) for x in ver.split(".")]
build = parts[0]*100 + (parts[1] if len(parts)>1 else 0)*10 + (parts[2] if len(parts)>2 else 0)
data = re.sub(r"(<key>CFBundleVersion</key>\s*<string>)[^<]+", r"\g<1>" + str(build), data)
open(p, "w", newline="\n").write(data)
PY
python3 - "$ROOT/control" "$VERSION" << 'PY'
import sys
p, ver = sys.argv[1], sys.argv[2]
lines = open(p, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode().splitlines()
out=[]
for line in lines:
    if line.startswith("Version:"): out.append("Version: "+ver)
    elif line.startswith("Description:"): out.append("Description: Kids Studio " + ver + " — recorded voice audio, letter cycle after coloring, shared daily timer, parent bar.")
    else: out.append(line)
open(p, "w", newline="\n").write("\n".join(out)+"\n")
PY

file "$APP/KidColoring"
otool -l "$APP/KidColoring" | grep -A5 LC_MAIN || true
ls -lh "$DEB_OUT" "$ROOT/$DEB_NAME"
echo "pages=$PAGE_COUNT"
echo "voice=$VOICE_COUNT"
echo "built $ROOT/$DEB_NAME"
