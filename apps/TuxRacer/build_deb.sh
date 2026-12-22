#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="$(awk -F': ' '/^Version:/{print $2}' "$ROOT/control" | tr -d '\r\n')"
APP_NAME="TuxRacer"
BUNDLE_ID="com.whiting.tuxracer"

SDK="${SDK:-$ROOT/../../../.sdk/iPhoneOS14.5.sdk}"
UPSTREAM_DIR="${UPSTREAM_DIR:-$ROOT/../../../../source code/tuxracer-touch}"
TOOLS_DIR="${TOOLS_DIR:-$ROOT/../../../../source code/tuxracer-touch-tools}"

case "$SDK" in /*) ;; *) SDK="$ROOT/$SDK" ;; esac
case "$UPSTREAM_DIR" in /*) ;; *) UPSTREAM_DIR="$ROOT/$UPSTREAM_DIR" ;; esac
case "$TOOLS_DIR" in /*) ;; *) TOOLS_DIR="$ROOT/$TOOLS_DIR" ;; esac

if [ ! -d "$SDK" ]; then
  echo "ERROR: SDK not found at $SDK" >&2
  exit 1
fi
if [ ! -d "$UPSTREAM_DIR/src" ] || [ ! -d "$UPSTREAM_DIR/data" ]; then
  echo "ERROR: Upstream tuxracer-touch not found at $UPSTREAM_DIR" >&2
  echo "Clone: git clone --depth 1 https://github.com/laurie-bradshaw/tuxracer-touch.git \"$UPSTREAM_DIR\"" >&2
  exit 1
fi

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

echo "Using SDK: $SDK"
echo "Using libc++ headers: $CXXINC"
echo "Using upstream: $UPSTREAM_DIR"

# Convert .ogg music to .m4a (AAC) once if missing
if [ ! -f "$TOOLS_DIR/music_m4a/start1-jt.m4a" ]; then
  echo "Converting .ogg music tracks to .m4a..."
  mkdir -p "$TOOLS_DIR/music_m4a"
  if [ ! -x "$TOOLS_DIR/ogg2wav" ]; then
    if [ ! -f "$TOOLS_DIR/stb_vorbis.c" ]; then
      curl -fsSL "https://raw.githubusercontent.com/nothings/stb/master/stb_vorbis.c" -o "$TOOLS_DIR/stb_vorbis.c"
    fi
    cat << 'CEOF' > "$TOOLS_DIR/ogg2wav.c"
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include "stb_vorbis.c"
static void w32(FILE *f, uint32_t v) { fwrite(&v, 4, 1, f); }
static void w16(FILE *f, uint16_t v) { fwrite(&v, 2, 1, f); }
int main(int argc, char **argv) {
    if (argc != 3) return 2;
    int ch = 0, sr = 0; short *pcm = NULL;
    int n = stb_vorbis_decode_filename(argv[1], &ch, &sr, &pcm);
    if (n < 0 || !pcm) return 1;
    uint32_t sz = (uint32_t)n * ch * 2;
    FILE *f = fopen(argv[2], "wb");
    if (!f) { free(pcm); return 1; }
    fwrite("RIFF",1,4,f); w32(f,36+sz); fwrite("WAVEfmt ",1,8,f);
    w32(f,16); w16(f,1); w16(f,ch); w32(f,sr); w32(f,sr*ch*2); w16(f,ch*2); w16(f,16);
    fwrite("data",1,4,f); w32(f,sz); fwrite(pcm,1,sz,f);
    fclose(f); free(pcm); return 0;
}
CEOF
    cc -O2 -Wno-everything "$TOOLS_DIR/ogg2wav.c" -lm -o "$TOOLS_DIR/ogg2wav"
  fi
  for ogg in "$UPSTREAM_DIR/data/music/"*.ogg; do
    base="$(basename "$ogg" .ogg)"
    tmpwav="/tmp/tux_${base}.wav"
    "$TOOLS_DIR/ogg2wav" "$ogg" "$tmpwav"
    afconvert -f m4af -d aac -b 96000 "$tmpwav" "$TOOLS_DIR/music_m4a/${base}.m4a"
    rm -f "$tmpwav"
  done
fi

BUILD="$ROOT/build"
OBJ="$BUILD/obj"
STAGED="$BUILD/staged_src"
PKG="$BUILD/pkg"
APP="$PKG/Applications/${APP_NAME}.app"

rm -rf "$PKG" "$BUILD/deb_work" "$STAGED" "$OBJ"
mkdir -p "$APP" "$PKG/DEBIAN" "$OBJ" "$STAGED"

# Stage upstream sources, omitting headers overridden by ios_shims
SKIP_HDR_RE='^(audio|winsys|states|ft_font|vectors)\.h$'
for f in "$UPSTREAM_DIR/src/"*; do
  bn="$(basename "$f")"
  if [[ "$bn" =~ $SKIP_HDR_RE ]]; then
    continue
  fi
  cp "$f" "$STAGED/$bn"
done

# LF-only entitlements
python3 - "$ROOT/entitlements.plist" "$APP/entitlements.plist" << 'PYLF'
import sys
data = open(sys.argv[1], "rb").read().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
open(dst := sys.argv[2], "wb").write(data)
if b"\r" in data:
    raise SystemExit("entitlements still contain CR")
PYLF

COMMON_FLAGS=(
  -arch armv7
  -mno-thumb
  -miphoneos-version-min=9.3
  -fobjc-runtime=ios-9.3
  -fno-modules
  -Os
  -DUSE_GLES1
  -isysroot "$SDK"
  -isystem "$CXXINC"
  -I"$ROOT/src"
  -I"$ROOT/src/ios_shims"
  -I"$ROOT/src/vendor"
  -I"$STAGED"
  -I"$UPSTREAM_DIR/src"
)

CXXFLAGS=(
  -std=c++11
  -stdlib=libc++
  -include "$ROOT/src/ios_shims/etr_compat.h"
  -Wno-unused-parameter
  -Wno-unused-variable
  -Wno-unused-function
  -Wno-sign-compare
  -Wno-deprecated-declarations
  -Wno-c++11-narrowing
  -Wno-register
  -Wno-switch
  -Wno-reorder
  -Wno-overloaded-virtual
  -Wno-ignored-qualifiers
  -Wno-parentheses
  -Wno-comment
  -Wno-#warnings
)

NCPU="$(sysctl -n hw.ncpu 2>/dev/null || echo 4)"
PIDS=()
FAIL=0

wait_slot() {
  while [ "${#PIDS[@]}" -ge "$NCPU" ]; do
    local next=()
    for pid in "${PIDS[@]}"; do
      if kill -0 "$pid" 2>/dev/null; then
        next+=("$pid")
      else
        if ! wait "$pid"; then FAIL=1; fi
      fi
    done
    PIDS=("${next[@]+"${next[@]}"}")
    if [ "${#PIDS[@]}" -ge "$NCPU" ]; then sleep 0.05; fi
  done
}

compile_one() {
  local compiler="$1"; shift
  local out="$1"; shift
  local src="$1"; shift
  if [ -f "$out" ] && [ "$out" -nt "$src" ]; then
    return 0
  fi
  local log="${out}.log"
  (
    if ! "$compiler" "$@" -c "$src" -o "$out" >"$log" 2>&1; then
      echo "=== FAIL: $(basename "$src") ===" >&2
      cat "$log" >&2
      rm -f "$log"
      exit 1
    fi
    rm -f "$log"
  ) &
  PIDS+=($!)
  wait_slot
}

# Upstream C++ (skip replaced files)
SKIP_RE='^(main|winsys|states|audio|ft_font|opengles|textures|game_config|eglport)\.cpp$'
echo "Compiling upstream C++..."
for src in "$STAGED/"*.cpp; do
  bn="$(basename "$src")"
  if [[ "$bn" =~ $SKIP_RE ]]; then
    continue
  fi
  compile_one clang++ "$OBJ/up_${bn}.o" "$src" "${COMMON_FLAGS[@]}" "${CXXFLAGS[@]}"
done

# Vendor lodepng
compile_one clang++ "$OBJ/vendor_lodepng.o" "$ROOT/src/vendor/lodepng.cpp" \
  "${COMMON_FLAGS[@]}" -std=c++11 -stdlib=libc++ -Wno-everything \
  -DLODEPNG_NO_COMPILE_ENCODER -DLODEPNG_NO_COMPILE_CPP

# Overrides C++
echo "Compiling overrides..."
for src in "$ROOT/src/overrides/"*.cpp; do
  bn="$(basename "$src")"
  compile_one clang++ "$OBJ/ov_${bn}.o" "$src" "${COMMON_FLAGS[@]}" "${CXXFLAGS[@]}"
done

# Overrides ObjC++
for src in "$ROOT/src/overrides/"*.mm; do
  bn="$(basename "$src")"
  compile_one clang++ "$OBJ/ovmm_${bn}.o" "$src" "${COMMON_FLAGS[@]}" "${CXXFLAGS[@]}" -fobjc-arc
done

# App ObjC
echo "Compiling ObjC..."
for src in "$ROOT/src/"*.m; do
  bn="$(basename "$src")"
  compile_one clang "$OBJ/objc_${bn}.o" "$src" "${COMMON_FLAGS[@]}" -fobjc-arc -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations
done

for pid in "${PIDS[@]+"${PIDS[@]}"}"; do
  if ! wait "$pid"; then FAIL=1; fi
done
if [ "$FAIL" -ne 0 ]; then
  echo "ERROR: Compilation failed." >&2
  exit 1
fi

echo "Linking..."
clang++ "${COMMON_FLAGS[@]}" \
  -fobjc-arc \
  -stdlib=libc++ \
  -framework Foundation \
  -framework UIKit \
  -framework QuartzCore \
  -framework OpenGLES \
  -framework CoreGraphics \
  -framework CoreText \
  -framework CoreMotion \
  -framework AVFoundation \
  -Wl,-ld_classic \
  -o "$APP/$APP_NAME" \
  "$OBJ"/*.o

if nm -gU "$APP/$APP_NAME" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "ERROR: binary uses iOS 13+ runtime symbol" >&2
  nm -gU "$APP/$APP_NAME" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

/opt/homebrew/bin/ldid -S"$APP/entitlements.plist" "$APP/$APP_NAME"

python3 - "$APP/$APP_NAME" << 'PYCHK'
import subprocess, sys
out = subprocess.check_output(["/opt/homebrew/bin/ldid", "-e", sys.argv[1]])
if b"\r" in out:
    raise SystemExit("ERROR: embedded entitlements contain CR")
print("entitlements OK (LF-only, %d bytes)" % len(out))
PYCHK

# Icons from upstream click/tuxracer.png
if [ -f "$UPSTREAM_DIR/click/tuxracer.png" ]; then
  sips -z 76 76 "$UPSTREAM_DIR/click/tuxracer.png" --out "$APP/Icon.png" >/dev/null
  sips -z 152 152 "$UPSTREAM_DIR/click/tuxracer.png" --out "$APP/Icon@2x.png" >/dev/null
fi

cp "$ROOT/Resources/Info.plist" "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"

# Bundle game data (with .m4a music instead of .ogg)
echo "Copying game assets..."
rsync -a --exclude='*.ogg' --exclude='.DS_Store' "$UPSTREAM_DIR/data/" "$APP/data/"
cp "$TOOLS_DIR/music_m4a/"*.m4a "$APP/data/music/"

# DEBIAN control + postinst (uicache as mobile!)
cp "$ROOT/control" "$PKG/DEBIAN/control"
cat << 'POST' > "$PKG/DEBIAN/postinst"
#!/bin/sh
(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &
exit 0
POST
chmod 0755 "$PKG/DEBIAN/postinst"

DEB_WORK="$BUILD/deb_work"
mkdir -p "$DEB_WORK"
printf '2.0\n' > "$DEB_WORK/debian-binary"

echo "Packaging USTAR .deb..."
python3 - "$PKG" "$DEB_WORK" << 'PYTAR'
import os, sys, tarfile
pkg, work = sys.argv[1], sys.argv[2]

def make_tgz(src_dir, out_tgz, arc_root):
    with tarfile.open(out_tgz, "w:gz", format=tarfile.USTAR_FORMAT, compresslevel=6) as tf:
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

DEB_OUT="$ROOT/${BUNDLE_ID}_${VERSION}_iphoneos-arm.deb"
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

file "$APP/$APP_NAME"
ls -lh "$DEB_OUT"
echo "OK: built $DEB_OUT"
