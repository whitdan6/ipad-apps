# Lessons learned (for AI agents building new iPad apps)

Read [`AI_README_FIRST.md`](AI_README_FIRST.md) first. This page is a short “don’t repeat our pain” list.

## Hard rules that burned us

1. **Always `-mno-thumb`** when linking with modern Xcode `ld-prime` for iOS 9.3.5. Missing it → `EXC_BAD_ACCESS` at `_main`.
2. **Entitlements must be Unix LF.** CRLF embeds into the `ldid` blob → `OSUnserializeXML: syntax error` and instant kill (KidColoring 1.0.3).
3. **Never package `.deb` with macOS `bsdtar` or BSD `ar`.** Use Python `tarfile.USTAR_FORMAT` + hand-written `!<arch>` (see any `build_deb.sh`).
4. **Prefer native UIKit** when you need speech, solid networking, MultipeerConnectivity, or anything beyond ES5. `UIWebView` is fine for simple HTML5 games only (Games app).
5. **512 MB RAM** — keep caches tiny; push MQTT/camera/AI work to a bridge (P1S pattern: Windows host).
6. **zsh + SSH:** do not put flags in an unquoted string; use arrays. Prefer `scp -O` for iOS 9 OpenSSH.
7. **Let’s Encrypt on iOS 9:** bundle `isrgrootx1.der` and pin via `SecTrustSetAnchorCertificates` (KidChess `LichessClient.m`).
8. **Run `uicache` as `mobile`, not `root`.** Running `uicache` as `root` in `DEBIAN/postinst` can make SpringBoard show hidden system apps (`InCallService`, `iOS Diagnostics`). Use `(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &` so SSH never hangs either.

## App patterns that worked

| Pattern | Example |
|---------|---------|
| Native clang + `build_deb.sh` + `ldid` | KidChess, KidColoring, VoltOBD, P1S |
| HTML5 in UIWebView (ES5) | Games |
| Hybrid JS + JavaScriptCore host | WhitingGames |
| Sidecar bridge on always-on PC | P1S-Controller `windows-bridge/` |
| Config via example file only | `config.example.json` (never commit secrets) |

## Fleet deploy convention

Kid apps → all reachable fleet iPads **except** the Bambu/P1S kiosk.  
Kiosk/controller apps → the dedicated P1S iPad.  
Always include `(su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true) &` in `DEBIAN/postinst`.

## When adding a new app

1. Create `apps/<AppName>/` with source + `README.md` + `build_deb.sh` (or `ios/`).
2. Link the new app in the root `README.md` table.
3. Append any new iOS 9 gotcha to `AI_README_FIRST.md`.
4. Keep `.deb` / `build/` / SDK out of git.
