#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="$(cd "$ROOT/../../grokface/.sdk/theos/iPhoneOS9.3.sdk" && pwd)"
APP="$ROOT/build/Games.app"

rm -rf "$ROOT/build"
mkdir -p "$APP"

python3 - "$APP" << 'PY'
import struct, sys, zlib
out = sys.argv[1]

def png(path, size):
    raw = []
    cx, cy, r = size * 0.50, size * 0.52, size * 0.18
    ring = size * 0.035
    glow = size * 0.34
    r2, g2 = r * r, glow * glow
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            dx, dy = x - cx, y - cy
            d2 = dx * dx + dy * dy
            disk = abs(dy) < size * 0.045 and abs(dx) < size * 0.30 and d2 > r2
            if d2 <= r2:
                rgb = b"\x00\x00\x00"
            elif d2 <= (r + ring) * (r + ring):
                rgb = b"\xff\xf6\xc2"
            elif disk:
                rgb = b"\xff\x8a\x2e" if (x // max(1, size // 24)) % 2 else b"\xff\x5a\x28"
            elif d2 <= g2:
                rgb = b"\x1b\x10\x33"
            else:
                rgb = b"\x07\x04\x14"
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
  -miphoneos-version-min=9.3 \
  -fobjc-runtime=ios-9.3 \
  -fobjc-arc \
  -fno-modules \
  -Os \
  -isysroot "$SDK" \
  -I"$ROOT/src" \
  -framework Foundation \
  -framework UIKit \
  -framework CFNetwork \
  -framework CoreGraphics \
  -Wl,-ld_classic \
  -o "$APP/Games" \
  "$ROOT/src/"*.m

if nm -gU "$APP/Games" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
  echo "binary uses a runtime symbol iOS 9 does not have" >&2
  nm -gU "$APP/Games" | grep -E 'objc_alloc|objc_opt_' >&2
  exit 1
fi

cp "$ROOT/Info.plist" "$APP/Info.plist"
cp "$ROOT/entitlements.plist" "$APP/entitlements.plist"
cp "$ROOT/../public/"*.html "$APP/"
printf 'APPL????' > "$APP/PkgInfo"
file "$APP/Games"
echo "built $APP"
