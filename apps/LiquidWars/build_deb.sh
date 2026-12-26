#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="1.1.6"
SDK="${SDK:-$ROOT/../.sdk/iPhoneOS14.5.sdk}"
case "$SDK" in
  /*) ;;
  *) SDK="$ROOT/$SDK" ;;
esac
if [ ! -d "$SDK" ]; then
  echo "ERROR: SDK not found at $SDK" >&2
  exit 1
fi
echo "Using SDK: $SDK"

BUILD="$ROOT/build"
OBJ="$BUILD/obj"
PKG="$BUILD/pkg"
APP="$PKG/Applications/LiquidWars.app"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN" "$OBJ" "$APP/assets/maps"

# LF-only entitlements
python3 - "$ROOT/ios/entitlements.plist" "$APP/entitlements.plist" << 'PYLF'
import sys
src, dst = sys.argv[1], sys.argv[2]
data = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(dst, "wb").write(data)
if b"\r" in data:
    raise SystemExit("entitlements still contain CR")
PYLF

# Icons (teal blob + green liquid dots)
python3 - "$APP" << 'PY'
import struct, sys, zlib, math
out = sys.argv[1]

def png(path, size):
    raw = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            nx = (x + 0.5) / size
            ny = (y + 0.5) / size
            # background
            r, g, b = 18, 40, 48
            # green liquid blob
            d1 = math.hypot(nx - 0.38, ny - 0.55)
            d2 = math.hypot(nx - 0.62, ny - 0.42)
            d3 = math.hypot(nx - 0.55, ny - 0.68)
            if d1 < 0.22 or d2 < 0.18 or d3 < 0.16:
                r, g, b = 40, 210, 120
            elif d1 < 0.28 or d2 < 0.24 or d3 < 0.22:
                r, g, b = 20, 120, 90
            # red rival speck
            if math.hypot(nx - 0.72, ny - 0.70) < 0.08:
                r, g, b = 220, 60, 50
            row += bytes((r, g, b))
        raw.append(bytes(row))
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    blob = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(b"".join(raw), 9)) + chunk(b"IEND", b"")
    open(path, "wb").write(blob)

png(out + "/Icon.png", 76)
png(out + "/Icon@2x.png", 152)
PY

# iPhoneOS14.5.sdk lacks libc++ headers; borrow them from the installed Xcode iPhoneOS SDK.
CXXINC=""
for cand in \
  "/Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS.sdk/usr/include/c++/v1" \
  "/Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/usr/include/c++/v1"; do
  if [ -f "$cand/string" ]; then
    CXXINC="$cand"
    break
  fi
done
if [ -z "$CXXINC" ]; then
  echo "ERROR: libc++ headers not found (need Xcode iPhoneOS.sdk c++/v1)" >&2
  exit 1
fi
echo "Using libc++ headers: $CXXINC"

COMMON_FLAGS=(
  -arch armv7
  -mno-thumb
  -miphoneos-version-min=9.3
  -fobjc-runtime=ios-9.3
  -fno-modules
  -Os
  -isysroot "$SDK"
  -isystem "$CXXINC"
  -I"$ROOT/ios/src"
  -I"$ROOT/cpp/platform"
  -I"$ROOT/cpp/application"
  -I"$ROOT/cpp/aclib"
)

# Compile C++ engine
CPP_SRCS=(
  "$ROOT/cpp/platform/assets.cpp"
  "$ROOT/cpp/platform/aclib.cpp"
  "$ROOT/cpp/platform/liquid_api.cpp"
  "$ROOT/cpp/aclib/lodepng.cpp"
)
for f in "$ROOT/cpp/application/"*.cpp; do
  CPP_SRCS+=("$f")
done

echo "Compiling C++ (${#CPP_SRCS[@]} files)..."
i=0
for src in "${CPP_SRCS[@]}"; do
  i=$((i+1))
  base="$(basename "$src" .cpp)"
  clang++ "${COMMON_FLAGS[@]}" \
    -std=c++11 \
    -stdlib=libc++ \
    -Wno-#warnings \
    -DLODEPNG_NO_COMPILE_ENCODER \
    -DLODEPNG_NO_COMPILE_CPP \
    -c "$src" -o "$OBJ/cxx_${i}_${base}.o"
done

# Compile ObjC (prefix avoids colliding with cpp/application/main.o)
echo "Compiling ObjC..."
for src in "$ROOT/ios/src/"*.m; do
  base="$(basename "$src" .m)"
  clang "${COMMON_FLAGS[@]}" \
    -fobjc-arc \
    -Wno-#warnings \
    -c "$src" -o "$OBJ/objc_${base}.o"
done

echo "Linking..."
clang++ "${COMMON_FLAGS[@]}" \
  -fobjc-arc \
  -stdlib=libc++ \
  -framework Foundation \
  -framework UIKit \
  -framework QuartzCore \
  -framework OpenGLES \
  -framework CoreGraphics \
  -framework MultipeerConnectivity \
  -Wl,-ld_classic \
  -o "$APP/LiquidWars" \
  "$OBJ"/*.o

if nm -gU "$APP/LiquidWars" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/LiquidWars" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$APP/entitlements.plist" "$APP/LiquidWars"

python3 - "$APP/LiquidWars" << 'PYCHK'
import subprocess, sys
out = subprocess.check_output(["/opt/homebrew/bin/ldid", "-e", sys.argv[1]])
if b"\r" in out:
    raise SystemExit("ERROR: embedded entitlements contain CR")
print("entitlements OK (LF-only, %d bytes)" % len(out))
PYCHK

cp "$ROOT/ios/Info.plist" "$APP/Info.plist"
cp -R "$ROOT/assets/maps/." "$APP/assets/maps/"
printf 'APPL????' > "$APP/PkgInfo"

# DEBIAN
sed "s/^Version:.*/Version: $VERSION/" "$ROOT/control" > "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
(uicache -p /Applications/LiquidWars.app >/dev/null 2>&1 || uicache >/dev/null 2>&1) &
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

DEB_OUT="$ROOT/com.whiting.liquidwars_${VERSION}_iphoneos-arm.deb"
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

file "$APP/LiquidWars"
ls -lh "$DEB_OUT"
echo "built $DEB_OUT"
