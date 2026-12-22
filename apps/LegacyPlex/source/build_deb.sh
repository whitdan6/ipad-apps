#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${SDK:-/path/to/iPhoneOS14.5.sdk}"
BUILD="$ROOT/.build_deb"
PKG="$BUILD/pkg"
APP="$PKG/Applications/LegacyPlex.app"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN" "$ROOT/packages"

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
  -framework CoreGraphics \
  -framework Security \
  -framework AVFoundation \
  -framework AVKit \
  -o "$APP/LegacyPlex" \
  "$ROOT/"*.m

if nm -gU "$APP/LegacyPlex" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses iOS 13+ runtime symbols" >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S "$APP/LegacyPlex"
cp "$ROOT/Resources/"* "$APP/"
printf 'APPL????' > "$APP/PkgInfo"

sed 's/^Version:.*/Version: 0.0.1-41/' "$ROOT/control" > "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
uicache -p /Applications/LegacyPlex.app 2>/dev/null || uicache 2>/dev/null || true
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

DEB_OUT="$ROOT/packages/com.dwhiting.legacyplex_0.0.1-41_iphoneos-arm.deb"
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

rm -rf "$BUILD"
ls -lh "$DEB_OUT"
