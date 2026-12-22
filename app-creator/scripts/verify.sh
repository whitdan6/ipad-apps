#!/bin/bash
# Tier 0 zero-token verifier for iOS 9.3.5 native Obj-C apps and Games.app ES5 HTML5 games.
# Usage:
#   verify.sh /path/to/NativeAppDir
#   verify.sh /path/to/game.html
set -euo pipefail

MAX_LINES="${MAX_LINES:-30}"

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <native-app-dir | game.html>" >&2
  exit 2
fi

TARGET="$1"

verify_html5() {
  local html_file="$1"
  local node_bin=""
  if command -v node >/dev/null 2>&1; then
    node_bin="$(command -v node)"
  elif [ -x "$HOME/.local/node/bin/node" ]; then
    node_bin="$HOME/.local/node/bin/node"
  fi

  python3 - "$html_file" "$node_bin" "$MAX_LINES" << 'PY'
import os, re, subprocess, sys, tempfile

path, node_bin, max_lines = sys.argv[1], sys.argv[2], int(sys.argv[3])
raw = open(path, "rb").read()
errors = []
warnings = []

if b"\r" in raw:
    errors.append(f"{path}: contains CRLF/CR line endings (must be Unix LF)")

text = raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n").decode("utf-8", errors="replace")

# Check CSS Grid in <style> blocks (unsupported in iOS 9 WebKit)
for m in re.finditer(r"<style[^>]*>(.*?)</style>", text, flags=re.IGNORECASE | re.DOTALL):
    start_line = text[:m.start(1)].count("\n") + 1
    css = m.group(1)
    for gm in re.finditer(r"display\s*:\s*(inline-)?grid\b", css, flags=re.IGNORECASE):
        ln = start_line + css[:gm.start()].count("\n")
        errors.append(f"{path}:{ln}: CSS Grid is unsupported on iOS 9 WebKit")

# Check top-left back button if inside Games/public and not index.html
norm = os.path.abspath(path)
if "/Games/public/" in norm and os.path.basename(norm) != "index.html":
    if 'href="index.html"' not in text and "href='index.html'" not in text:
        warnings.append(f"{path}: missing GAMES link back to index.html")

def strip_js_strings_and_comments(js: str) -> str:
    """Replace comments and string contents with spaces, preserving newlines."""
    out = []
    i, n = 0, len(js)
    while i < n:
        ch = js[i]
        nxt = js[i + 1] if i + 1 < n else ""
        if ch == "/" and nxt == "/":
            while i < n and js[i] != "\n":
                out.append(" ")
                i += 1
        elif ch == "/" and nxt == "*":
            out.append("  ")
            i += 2
            while i < n:
                if js[i] == "*" and i + 1 < n and js[i + 1] == "/":
                    out.append("  ")
                    i += 2
                    break
                out.append("\n" if js[i] == "\n" else " ")
                i += 1
        elif ch in ("'", '"'):
            quote = ch
            out.append(" ")
            i += 1
            while i < n:
                c = js[i]
                if c == "\\" and i + 1 < n:
                    out.append("  ")
                    i += 2
                    continue
                if c == quote:
                    out.append(" ")
                    i += 1
                    break
                out.append("\n" if c == "\n" else " ")
                i += 1
        else:
            out.append(ch)
            i += 1
    return "".join(out)

es6_rules = [
    (r"(?<!\.)\blet\b", "'let' is not supported in iOS 9 ES5 (use 'var')"),
    (r"(?<!\.)\bconst\b", "'const' is not supported in iOS 9 ES5 (use 'var')"),
    (r"=>", "arrow function '=>' is not supported in iOS 9 ES5"),
    (r"`", "template literal backtick is not supported in iOS 9 ES5"),
    (r"(?<!\.)\bclass\b", "'class' is not supported in iOS 9 ES5"),
    (r"(?<!\.)\basync\b", "'async' is not supported in iOS 9 ES5"),
    (r"(?<!\.)\bawait\b", "'await' is not supported in iOS 9 ES5"),
    (r"(?<!\.)\bfetch\s*\(", "'fetch()' is not supported in iOS 9 (use XMLHttpRequest)"),
    (r"(?<!\.)\bimport\b", "'import' is not supported in iOS 9 ES5"),
    (r"(?<!\.)\bexport\b", "'export' is not supported in iOS 9 ES5"),
    (r"\bfor\s*\([^)]*\bof\b", "'for..of' is not supported in iOS 9 ES5"),
    (r"\.\.\.", "spread/rest '...' is not supported in iOS 9 ES5"),
    (r"\?\?", "nullish coalescing '??' is not supported in iOS 9 ES5"),
    (r"\?\.", "optional chaining '?.' is not supported in iOS 9 ES5"),
]

scripts = list(re.finditer(r"<script(?![^>]*\bsrc=)[^>]*>(.*?)</script>", text, flags=re.IGNORECASE | re.DOTALL))
for idx, m in enumerate(scripts, 1):
    js = m.group(1)
    start_line = text[:m.start(1)].count("\n") + 1
    cleaned = strip_js_strings_and_comments(js)
    for pat, msg in es6_rules:
        for hit in re.finditer(pat, cleaned):
            ln = start_line + cleaned[:hit.start()].count("\n")
            errors.append(f"{path}:{ln}: {msg}")
    if node_bin:
        with tempfile.NamedTemporaryFile("w", suffix=".js", delete=False, encoding="utf-8") as tf:
            tf.write(js)
            tmp_js = tf.name
        try:
            res = subprocess.run([node_bin, "--check", tmp_js], capture_output=True, text=True)
            if res.returncode != 0:
                msg_lines = [l for l in (res.stderr or res.stdout).splitlines() if l.strip()]
                errors.append(f"{path} (script #{idx} starting line {start_line}): JS syntax error:")
                errors.extend("  " + l for l in msg_lines[:6])
        finally:
            os.unlink(tmp_js)

# Check sync with Games.app bundle if applicable
if "/Games/public/" in norm:
    synced = norm.replace("/Games/public/", "/Games/ios/build/Games.app/")
    if os.path.isdir(os.path.dirname(synced)):
        if not os.path.exists(synced) or open(synced, "rb").read() != raw:
            warnings.append(f"INFO: {os.path.basename(norm)} is not yet synced to Games/ios/build/Games.app/")

if errors:
    print(f"FAIL: {len(errors)} issue(s) in {path}")
    for line in errors[:max_lines]:
        print(line)
    if len(errors) > max_lines:
        print(f"... ({len(errors) - max_lines} more lines trimmed)")
    sys.exit(1)

print(f"OK: ES5 HTML5 check passed ({path})")
for w in warnings:
    print(w)
PY
}

verify_native() {
  local app_dir="$1"
  app_dir="$(cd "$app_dir" && pwd)"
  if [ ! -f "$app_dir/build.conf" ]; then
    echo "FAIL: Missing build.conf in $app_dir" >&2
    exit 1
  fi

  # shellcheck disable=SC1091
  source "$app_dir/build.conf"

  # 1. Check LF line endings on critical plists & control (CRLF crashes iOS 9 at launch)
  local lf_fail=0
  for f in "$app_dir/entitlements.plist" "$app_dir/Resources/Info.plist" "$app_dir/control"; do
    if [ -f "$f" ] && python3 -c 'import sys; sys.exit(0 if b"\r" in open(sys.argv[1], "rb").read() else 1)' "$f"; then
      echo "FAIL: $f contains CRLF line endings (must be Unix LF)" >&2
      lf_fail=1
    fi
  done
  if [ "$lf_fail" -ne 0 ]; then
    exit 1
  fi

  # 2. Locate SDK
  local sdk="${SDK:-}"
  if [ -z "$sdk" ]; then
    local repo_root
    repo_root="$(cd "$(dirname "$0")/../.." && pwd)"
    for cand in \
      "$app_dir/../.sdk/iPhoneOS14.5.sdk" \
      "$app_dir/../../.sdk/iPhoneOS14.5.sdk" \
      "$repo_root/.sdk/iPhoneOS14.5.sdk" \
      "$repo_root/apps/.sdk/iPhoneOS14.5.sdk" \
      "$HOME/theos/sdks/iPhoneOS14.5.sdk" \
      "/opt/theos/sdks/iPhoneOS14.5.sdk"; do
      if [ -d "$cand" ]; then
        sdk="$cand"
        break
      fi
    done
  fi
  if [ -z "$sdk" ] || [ ! -d "$sdk" ]; then
    echo "FAIL: iPhoneOS14.5.sdk not found" >&2
    exit 1
  fi

  local src_path="$app_dir/${SRC_DIR:-src}"
  shopt -s nullglob
  local src_files=("$src_path/"*.m)
  if [ "${#src_files[@]}" -eq 0 ]; then
    echo "FAIL: No .m files found in $src_path" >&2
    exit 1
  fi

  local fw_flags=()
  for fw in $FRAMEWORKS; do
    fw_flags+=(-framework "$fw")
  done

  local tmp_dir
  tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/ipadverify.XXXXXX")"
  trap 'rm -rf "$tmp_dir"' RETURN
  local tmp_bin="$tmp_dir/${APP_NAME:-App}"
  local log_file="$tmp_dir/clang.log"

  # 3. Compile + link for armv7 iOS 9.3
  if ! clang -arch armv7 \
    -mno-thumb \
    -miphoneos-version-min=9.3 \
    -fobjc-runtime=ios-9.3 \
    -fobjc-arc \
    -fno-modules \
    -Os \
    -Wall -Wno-unused-parameter -Wno-deprecated-declarations \
    -isysroot "$sdk" \
    -I"$src_path" \
    "${fw_flags[@]}" \
    -o "$tmp_bin" \
    "${src_files[@]}" >"$log_file" 2>&1; then
    echo "FAIL: clang compile/link failed for ${APP_NAME}"
    python3 - "$log_file" "$MAX_LINES" << 'PY'
import sys
lines = open(sys.argv[1], "r", errors="replace").read().splitlines()
limit = int(sys.argv[2])
# Prioritize error and linker lines; skip noisy caret/note spam when long
important = [l for l in lines if any(k in l for k in ("error:", "fatal error:", "Undefined symbols", "ld:", "duplicate symbol"))]
chosen = important if important and len(lines) > limit else lines
for l in chosen[:limit]:
    print(l)
if len(chosen) > limit:
    print(f"... ({len(chosen) - limit} more lines trimmed)")
PY
    exit 1
  fi

  # 4. Check for leaked iOS 13+ runtime symbols
  if nm -gU "$tmp_bin" | grep -E 'objc_alloc|objc_opt_' >/dev/null; then
    echo "FAIL: binary uses iOS 13+ runtime symbols unsupported on iOS 9.3.5:"
    nm -gU "$tmp_bin" | grep -E 'objc_alloc|objc_opt_'
    exit 1
  fi

  # 5. Check architecture is armv7 (macOS `file` prints `arm_v7`)
  if ! file "$tmp_bin" | grep -Eq 'arm_?v7'; then
    echo "FAIL: binary is not armv7: $(file "$tmp_bin")"
    exit 1
  fi

  local warn_count
  warn_count="$(grep -c 'warning:' "$log_file" 2>/dev/null || true)"
  echo "OK: ${APP_NAME} compiled & verified (armv7, no leaked symbols, LF plists, ${warn_count} warning(s))"
  if [ "$warn_count" -gt 0 ]; then
    grep 'warning:' "$log_file" | head -n 5
  fi
}

if [ -d "$TARGET" ]; then
  verify_native "$TARGET"
elif [ -f "$TARGET" ]; then
  case "$TARGET" in
    *.html|*.htm) verify_html5 "$TARGET" ;;
    *)
      echo "FAIL: Unsupported file type: $TARGET (pass a native app folder or .html file)" >&2
      exit 2
      ;;
  esac
else
  echo "FAIL: Path not found: $TARGET" >&2
  exit 2
fi
