# Scriptures (`com.whiting.scriptures`) **1.0.3**

Native Objective-C UIKit scripture reader for jailbroken iPad mini (iOS 9.3.5, `armv7`).

The app reads a local content pack from `/var/mobile/Library/Scriptures/content`. That pack is built on the Mac from official Church files. Those downloads and the generated pack stay off this repository.

## What it includes

- Old Testament, New Testament, Book of Mormon, Doctrine and Covenants, and Pearl of Great Price
- Hymns, Children’s Songbook, and Hymns for Home and Church
- Bible Dictionary, Topical Guide, Guide to the Scriptures, and Joseph Smith Translation helps
- Scripture Golf practice
- Shared daily timer and parent bar

## Build

Gospel Library cannot run on these iPads. Prepare the content pack first, then build the package.

```zsh
python3 tools/prepare_content.py
SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh
```

`prepare_content.py` downloads the official files into `downloads/` and writes `content/`. `build_deb.sh` installs the app in `/Applications/Scriptures.app` and the content pack under `/var/mobile/Library/Scriptures/content`, because the system partition on these iPads is nearly full.

`tools/index_music.swift` is the Mac helper that indexes the hymn PDFs. Build it locally with `swiftc` if you regenerate the music index.

See [`docs/AI_README_FIRST.md`](../../docs/AI_README_FIRST.md) for the iOS 9 build rules. Entitlements must be Unix LF only.
