# Word Pictures (`com.whiting.wordpictures`) 1.0.0

Offline kids iPad app for prefixes, suffixes, and Greek and Latin root words. Native Objective-C UIKit for iOS 9.3.5 armv7. Inspired by picture-and-story word-part teaching. The lessons, pictures, and stories are original. They are not copied from any commercial course.

## What it teaches

- **21 prefixes:** un-, re-, pre-, dis-, mis-, over-, under-, non-, in-, anti-, sub-, super-, inter-, trans-, bi-, tri-, semi-, multi-, auto-, tele-, micro-
- **16 suffixes:** -ful, -less, -ly, -er, -est, -ness, -able, -tion, -ous, -y, -ist, -ment, -ship, -hood, -ward, -ize
- **28 roots:** port, rupt, dict, scrib, vis, aud, spect, struct, ject, tract, ped, bio, geo, hydr, photo, phon, graph, chron, therm, cycl, form, meter, scope, voc, mit, duct, astro, luna

Each lesson has a memorable picture, a short story, three example words, and practice. Mixed practice covers all three kinds.

## Voice

Spoken lines are recorded clips, not the iPad speech synthesizer. They were generated locally with Kokoro `af_heart`, the same warm American English voice used for Kids Studio word clips. The app plays one CAF clip at a time with `AVAudioPlayer`.

Practice questions play the word part or the example word only, so the spoken line does not give away the answer.

## Layout

- `/Applications/WordPictures.app` — binary, Info.plist, icons
- `/var/mobile/Library/WordPictures/` — `lessons.json`, `art/`, and `voice/` on the data partition

The shared parental timer uses the same day store and PIN as the other kids apps. When time is up, the time-is-up prompt stays until a parent enters the PIN.

## Build

```zsh
python3 tools/gen_content.py
python3 tools/gen_art.py
# Voice regeneration needs the local Kokoro environment.
# The generator stages espeak under /tmp because the long iCloud path breaks phoneme lookup.
# .venv-kokoro/bin/python tools/gen_voice.py
./build_deb.sh
```

Output: `com.whiting.wordpictures_1.0.0_iphoneos-arm.deb`

Entitlements must stay Unix LF only.
