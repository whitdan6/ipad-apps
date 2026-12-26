#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=build.conf
source "$ROOT/build.conf"

if [ -z "${SDK:-}" ]; then
  for cand in \
    "$ROOT/../.sdk/iPhoneOS14.5.sdk" \
    "$HOME/Documents/ipads/Apps developed/.sdk/iPhoneOS14.5.sdk" \
    "$HOME/theos/sdks/iPhoneOS14.5.sdk" \
    "/opt/theos/sdks/iPhoneOS14.5.sdk"; do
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

LDID="${LDID:-/opt/homebrew/bin/ldid}"
if [ ! -x "$LDID" ]; then
  echo "ERROR: ldid not found at $LDID" >&2
  exit 1
fi

SRC_PATH="$ROOT/${SRC_DIR:-src}"
BUILD="$ROOT/build"
PKG="$BUILD/pkg"
APP="$PKG/Applications/${APP_NAME}.app"

rm -rf "$BUILD"
mkdir -p "$APP" "$PKG/DEBIAN"

# Copy extra resources (icons, certs, sounds, etc.) if present
if [ -d "$ROOT/Resources" ]; then
  for item in "$ROOT/Resources/"*; do
    [ -e "$item" ] || continue
    base="$(basename "$item")"
    [ "$base" = "Info.plist" ] && continue
    cp -R "$item" "$APP/$base"
  done
fi

# Generate simple placeholder icons (76x76 & 152x152) if not supplied in Resources/
if [ ! -f "$APP/Icon.png" ] || [ ! -f "$APP/Icon@2x.png" ]; then
  python3 - "$APP" << 'PY'
import struct, sys, zlib
out = sys.argv[1]

def png(path, size):
    raw = []
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            nx, ny = x / float(size), y / float(size)
            border = nx < 0.10 or nx > 0.90 or ny < 0.10 or ny > 0.90
            dx, dy = nx - 0.5, ny - 0.5
            circle = (dx * dx + dy * dy) ** 0.5 < 0.24
            if circle:
                rgb = b"\x38\xbd\xf8"
            elif border:
                rgb = b"\x1e\x29\x3b"
            else:
                rgb = b"\x0f\x17\x2a"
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
fi

# Build framework flags from build.conf
FW_FLAGS=()
for fw in $FRAMEWORKS; do
  FW_FLAGS+=(-framework "$fw")
done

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

ST_SRC="$ROOT/engine"
OBJ="$BUILD/obj"
mkdir -p "$OBJ"

COMMON_FLAGS=(
  -arch armv7
  -mno-thumb
  -miphoneos-version-min=9.3
  -fobjc-runtime=ios-9.3
  -fno-modules
  -Os
  -isysroot "$SDK"
  -I"$ROOT/sdl_shim"
  -I"$ROOT/vendor"
  -I"$ST_SRC"
  -I"$SRC_PATH"
  -DNOOPENGL
  -DDATA_PREFIX='"./data/"'
  -DVERSION='"0.1.3"'
)

echo "Compiling SuperTux engine..."
for src in "$ST_SRC/"*.cpp; do
  base="$(basename "$src" .cpp)"
  [ "$base" = "leveleditor" ] && continue
  extra=""
  if [ "$base" = "supertux" ]; then
    extra="-Dmain=supertux_main"
  fi
  clang++ "${COMMON_FLAGS[@]}" \
    -std=gnu++98 -stdlib=libc++ -isystem "$CXXINC" \
    -Wno-c++11-extensions -Wno-writable-strings -Wno-deprecated-declarations -Wno-\#warnings \
    $extra \
    -c "$src" -o "$OBJ/st_${base}.o"
done

clang++ "${COMMON_FLAGS[@]}" -std=gnu++98 -stdlib=libc++ -isystem "$CXXINC" \
  -c "$ROOT/sdl_shim/leveleditor_stub.cpp" -o "$OBJ/leveleditor_stub.o"
clang++ "${COMMON_FLAGS[@]}" -std=gnu++98 -stdlib=libc++ -isystem "$CXXINC" \
  -c "$ROOT/sdl_shim/SDL.cpp" -o "$OBJ/SDL.o"
clang -x c "${COMMON_FLAGS[@]}" -std=gnu99 \
  -c "$ROOT/vendor/jar_xm_impl.c" -o "$OBJ/jar_xm_impl.o"

echo "Compiling iOS shell..."
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$ROOT/sdl_shim/SDL_image.m" -o "$OBJ/SDL_image.o"
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$ROOT/sdl_shim/SDL_mixer.m" -o "$OBJ/SDL_mixer.o"
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$SRC_PATH/main.m" -o "$OBJ/main.o"
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$SRC_PATH/AppDelegate.m" -o "$OBJ/AppDelegate.o"
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$SRC_PATH/TimeLimitManager.m" -o "$OBJ/TimeLimitManager.o"
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$SRC_PATH/SharedDayStore.m" -o "$OBJ/SharedDayStore.o"
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$SRC_PATH/ParentTimeLimitPanel.m" -o "$OBJ/ParentTimeLimitPanel.o"
clang "${COMMON_FLAGS[@]}" -fobjc-arc -Wno-deprecated-declarations \
  -c "$SRC_PATH/STParentTimeSettingsViewController.m" -o "$OBJ/STParentTimeSettingsViewController.o"
clang++ "${COMMON_FLAGS[@]}" -fobjc-arc -std=gnu++98 -stdlib=libc++ -isystem "$CXXINC" \
  -Wno-deprecated-declarations \
  -c "$SRC_PATH/RootViewController.mm" -o "$OBJ/RootViewController.o"

echo "Linking..."
clang++ "${COMMON_FLAGS[@]}" \
  -fobjc-arc -stdlib=libc++ -isystem "$CXXINC" \
  "${FW_FLAGS[@]}" \
  -lz \
  -o "$APP/$APP_NAME" \
  "$OBJ"/*.o

if nm -gU "$APP/$APP_NAME" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses a runtime symbol iOS 9 does not have:" >&2
  nm -gU "$APP/$APP_NAME" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

# Normalize entitlements.plist to Unix LF before ldid signing (CRLF crashes iOS 9 at launch)
python3 - "$ROOT/entitlements.plist" "$BUILD/entitlements.lf.plist" << 'PY'
import sys
data = open(sys.argv[1], "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(sys.argv[2], "wb").write(data)
PY
"$LDID" -S"$BUILD/entitlements.lf.plist" "$APP/$APP_NAME"
cp "$BUILD/entitlements.lf.plist" "$APP/entitlements.plist"

# Copy Info.plist with Unix LF and synced version
python3 - "$ROOT/Resources/Info.plist" "$APP/Info.plist" "$VERSION" << 'PY'
import re, sys
src, dst, ver = sys.argv[1], sys.argv[2], sys.argv[3]
data = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode("utf-8")
data = re.sub(r"(<key>CFBundleShortVersionString</key>\s*<string>)[^<]+", r"\g<1>" + ver, data)
parts = [int(x) for x in ver.split(".") if x.isdigit()]
build = (parts[0] if len(parts) > 0 else 1) * 100 + (parts[1] if len(parts) > 1 else 0) * 10 + (parts[2] if len(parts) > 2 else 0)
data = re.sub(r"(<key>CFBundleVersion</key>\s*<string>)[^<]+", r"\g<1>" + str(build), data)
open(dst, "w", encoding="utf-8", newline="\n").write(data)
PY

printf 'APPL????' > "$APP/PkgInfo"
chmod 755 "$APP/$APP_NAME"
chmod 644 "$APP/Info.plist" "$APP/entitlements.plist" "$APP/PkgInfo" "$APP/Icon.png" "$APP/Icon@2x.png"

# Copy control with Unix LF and synced version
python3 - "$ROOT/control" "$PKG/DEBIAN/control" "$VERSION" << 'PY'
import sys
src, dst, ver = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(src, "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode("utf-8").splitlines()
out = [("Version: " + ver if ln.startswith("Version:") else ln) for ln in lines]
open(dst, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
PY

cat << POST > "$PKG/DEBIAN/postinst"
#!/bin/sh
chmod 755 "/Applications/${APP_NAME}.app/${APP_NAME}" 2>/dev/null || true
if command -v ldid >/dev/null 2>&1; then
  ldid -S"/Applications/${APP_NAME}.app/entitlements.plist" "/Applications/${APP_NAME}.app/${APP_NAME}" 2>/dev/null || true
fi
# Run uicache as mobile (not root) so iOS 9 doesn't expose hidden system apps like InCallService/Diagnostics.
# Background with all fds redirected so dpkg/SSH never hangs.
(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &
exit 0
POST
chmod 0755 "$PKG/DEBIAN/postinst"

# Build iOS 9 dpkg-compatible .deb with Python USTAR tarfile + ar (no macOS bsdtar/ar)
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

DEB_NAME="${BUNDLE_ID}_${VERSION}_iphoneos-arm.deb"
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

echo "OK: Built $DEB_OUT"
ls -lh "$DEB_OUT"
