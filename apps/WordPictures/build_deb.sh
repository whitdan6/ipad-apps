#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="1.0.0"
if [ -z "${SDK:-}" ]; then
  for cand in \
    "$ROOT/../.sdk/iPhoneOS14.5.sdk" \
    "$ROOT/../../.sdk/iPhoneOS14.5.sdk"; do
    if [ -d "$cand" ]; then
      SDK="$cand"
      break
    fi
  done
fi
case "${SDK:-}" in
  "")
    echo "ERROR: iPhoneOS14.5.sdk not found. Pass SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh" >&2
    exit 1
    ;;
  /*) ;;
  *) SDK="$ROOT/$SDK" ;;
esac
if [ ! -d "$SDK" ]; then
  echo "ERROR: SDK not found at $SDK" >&2
  exit 1
fi

BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/WordPictures.app"
CONTENT="$ROOT/content"
LIB="$PKG/var/mobile/Library/WordPictures"

if [ ! -f "$CONTENT/lessons.json" ]; then
  echo "ERROR: missing $CONTENT/lessons.json — run python3 tools/gen_content.py" >&2
  exit 1
fi
VOICE_COUNT=$(find "$CONTENT/voice" -name '*.caf' | wc -l | tr -d ' ')
ART_COUNT=$(find "$CONTENT/art" -name 'art-*.png' | wc -l | tr -d ' ')
if [ "$VOICE_COUNT" -ne 512 ] || [ "$ART_COUNT" -ne 65 ]; then
  echo "ERROR: expected 65 art files and 512 voice clips, found art=$ART_COUNT voice=$VOICE_COUNT" >&2
  exit 1
fi

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN" "$LIB/voice" "$LIB/art"

python3 - "$ROOT/ios/entitlements.plist" "$APP/entitlements.plist" << 'PYLF'
import sys
src, dst = sys.argv[1], sys.argv[2]
data = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(dst, "wb").write(data)
if b"\r" in data:
    raise SystemExit("entitlements still contain CR")
PYLF

cp "$ROOT/assets/Icon.png" "$APP/Icon.png"
cp "$ROOT/assets/Icon@2x.png" "$APP/Icon@2x.png"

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
  -framework AVFoundation \
  -Wl,-ld_classic \
  -o "$APP/WordPictures" \
  "$ROOT/ios/src/"*.m

if nm -gU "$APP/WordPictures" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/WordPictures" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$APP/entitlements.plist" "$APP/WordPictures"

python3 - "$APP/WordPictures" << 'PYCHK'
import subprocess, sys
out = subprocess.check_output(["/opt/homebrew/bin/ldid", "-e", sys.argv[1]])
if b"\r" in out:
    raise SystemExit("ERROR: embedded entitlements contain CR")
print("entitlements OK (LF-only, %d bytes)" % len(out))
PYCHK

python3 - "$ROOT/ios/Info.plist" "$APP/Info.plist" "$VERSION" << 'PYPLIST'
import sys, re
src, dst, ver = sys.argv[1], sys.argv[2], sys.argv[3]
data = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode("utf-8")
data = re.sub(r"(<key>CFBundleShortVersionString</key>\s*<string>)[^<]+", r"\g<1>" + ver, data)
parts = [int(x) for x in ver.split(".")]
build = parts[0]*100 + (parts[1] if len(parts)>1 else 0)*10 + (parts[2] if len(parts)>2 else 0)
data = re.sub(r"(<key>CFBundleVersion</key>\s*<string>)[^<]+", r"\g<1>" + str(build), data)
open(dst, "w", encoding="utf-8", newline="\n").write(data)
PYPLIST

printf 'APPL????' > "$APP/PkgInfo"
chmod 755 "$APP/WordPictures"
chmod 644 "$APP/Info.plist" "$APP/entitlements.plist" "$APP/PkgInfo" "$APP/Icon.png" "$APP/Icon@2x.png"

cp "$CONTENT/lessons.json" "$LIB/lessons.json"
cp "$CONTENT"/art/art-*.png "$LIB/art/"
cp "$CONTENT"/voice/*.caf "$LIB/voice/"
find "$LIB" -type d -exec chmod 755 {} +
find "$LIB" -type f -exec chmod 644 {} +

python3 - "$ROOT/control" "$PKG/DEBIAN/control" "$VERSION" << 'PY'
import sys
src, dst, ver = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode().splitlines()
out = [("Version: " + ver if ln.startswith("Version:") else ln) for ln in lines]
open(dst, "w", newline="\n").write("\n".join(out) + "\n")
PY

cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
chmod 755 /Applications/WordPictures.app/WordPictures 2>/dev/null || true
chown -R mobile:mobile /var/mobile/Library/WordPictures 2>/dev/null || true
chmod 755 /var/mobile/Library/WordPictures /var/mobile/Library/WordPictures/voice /var/mobile/Library/WordPictures/art 2>/dev/null || true
if command -v ldid >/dev/null 2>&1; then
  ldid -S/Applications/WordPictures.app/entitlements.plist /Applications/WordPictures.app/WordPictures 2>/dev/null || true
fi
(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &
exit 0
POST
chmod 0755 "$PKG/DEBIAN/postinst"

cat << 'PRERM' > "$PKG/DEBIAN/prerm"
#!/bin/sh
if [ "$1" = "remove" ] || [ "$1" = "purge" ]; then
  rm -rf /var/mobile/Library/WordPictures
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

make_tgz(os.path.join(pkg, "DEBIAN"), os.path.join(work, "control.tar.gz"), ".")
with tarfile.open(os.path.join(work, "data.tar.gz"), "w:gz", format=tarfile.USTAR_FORMAT) as tf:
    add_tree(tf, os.path.join(pkg, "Applications"), "./Applications", "root", 0, "wheel")
    add_tree(tf, os.path.join(pkg, "var/mobile/Library/WordPictures"),
             "./var/mobile/Library/WordPictures", "mobile", 501, "mobile")
PYTAR

DEB_NAME="com.whiting.wordpictures_${VERSION}_iphoneos-arm.deb"
DEB_OUT="$ROOT/$DEB_NAME"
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

cp -f "$ROOT/ios/entitlements.plist" "$ROOT/entitlements.plist"
file "$APP/WordPictures"
ls -lh "$DEB_OUT"
echo "art=$ART_COUNT voice=$VOICE_COUNT"
echo "built $DEB_OUT"
