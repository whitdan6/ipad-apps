# Kids Studio / Coloring (`com.whiting.kidcoloring`) **1.2.18**

Native Objective-C **UIKit** for iOS 9.3.5 (armv7). **No UIWebView.**

## Sheet count: **52 unique**

- 26 dinos A–Z (`public/pages/dino-*.png`)
- 26 unicorns/fairies A–Z (`public/pages/fairy-*.png`)

```zsh
python3 tools/gen_az_pages.py   # regenerate line-art pages
./build_deb.sh                  # → com.whiting.kidcoloring_1.2.18_iphoneos-arm.deb
```

## Features

- Trace: CAPITAL + lowercase, numbered green start dots, stroke order
- After each letter → auto-open that letter’s unique coloring sheet
- Sheets re-lock after 1 hour without re-tracing that letter
- Recorded voice clips: letter name + sound + creature name (`voice/*.caf`, installed to `/var/mobile/Library/KidColoring/voice`; sources in `tools/voice_manifest.json`)
- Mazes: progressively harder/larger; walls hard-block
- Color: flood-fill + brush
- Shared daily timer and parent bar, with a free number box for the shared day and a free number box for this app’s own cap

**Entitlements must be Unix LF only.** See [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md).
