# KidColoring → native UIKit handoff

**For:** Mac worker `bc-f65457a3`  
**From:** HTML/UIWebView worker (stop HTML-only releases)  
**When:** 2026-12-08 America/Chicago  
**Tree:** `apps/KidColoring/`

## Mandate

1. **Dino art** must match coloring-book reference (not crude canvas polygons).
2. **Native UIKit** — HTML / UIWebView is no longer preferred.
3. Keep **themes**: dinos **and** unicorns/fairies (coloring + unlock sheets).
4. Keep kid UX: big icon buttons, color page chooser first, less text.
5. Follow `../AI_README_FIRST.md` (armv7 `-mno-thumb`, LF entitlements, ustar `.deb`, fleet SSH).

## Art reference (authoritative)

| File | Path |
|------|------|
| Collage reference | `art/dino-art-reference.png` |
| Store copy | Project `docs/kid-coloring/dino-art-reference.png` |

Style: **bold continuous black outlines**, closed fill regions, cartoon but species-recognizable. Collage includes T-Rex (roaring), Stego (plates + thagomizer), Pteranodon, raptor, hatchling-in-egg, ceratopsian, sabertooth, ichthyosaur, footprint, skull, plant, fish fossil.

**Native approach:** extract/redraw each creature as its own page (PDF/PNG vector or `UIBezierPath` / CGPath assets). Flood-fill needs watertight regions. Do **not** re-ship the ES5 canvas polygon sheets as the art solution.

## Reuse from this tree

| Asset | Path | Notes |
|-------|------|--------|
| Crayon icons 76/152 | `public/Icon.png`, `public/Icon@2x.png` | Keep for SpringBoard |
| LF entitlements | `ios/entitlements.plist` | Required; CRLF crashes iOS 9 |
| Info.plist template | `ios/Info.plist` | `com.whiting.kidcoloring`, display **Coloring** |
| Build/packaging | `build_deb.sh` | Pattern only — replace HTML bundle with native binary + art |
| Progression model | `public/index.html` (logic only) | Themes, unlock counters, stars, mazes/letters — reimplement in ObjC |
| Last HTML fleet build | `com.whiting.kidcoloring_1.0.9_iphoneos-arm.deb` | Interim only; do not iterate HTML |

### Shell code to replace

- `ios/src/AppDelegate.m` — currently UIWebView loading `index.html`. Replace with native root VC (home → theme → activity → coloring canvas).
- Prefer **Core Graphics** / bitmap flood-fill or vector path fill over UIWebView.

## Product behavior to preserve

- Bundle id `com.whiting.kidcoloring`
- Themes: `dino` \| `fairy` (persist)
- Unlock loop: trace / maze / basic Done → unlock next theme sheet; finishing sheet re-arms unlock + maze bump
- Color entry: **page chooser first**
- Persist: stars, unlocks, finished flags (was `localStorage.kidstudio_v2` → use plist/JSON under `/var/mobile/Library/KidColoring/`)
- Fleet: all kid devices; **skip the P1S kiosk**

## Known pitfalls (do not regress)

- Entitlements **LF only** (`OSUnserializeXML` crash on CRLF)
- Bundle resources **mode 0644** (0600 → white screen / unreadable by `mobile`)
- `uicache` can hang on iOS 9 — background in postinst
- `scp -O` + `HostKeyAlgorithms=+ssh-rsa` for fleet SSH
- `-mno-thumb` for LC_MAIN on iOS 9.3.5

## Open bug — mazes (native owns fix)

**Kids feedback (2026-12-08):** Mazes allow tracing **through walls**. HTML 1.0.9 path engine only scored coverage along a guide polyline; it did **not** hard-block finger movement when leaving the path / crossing wall geometry.  

**Native requirement:** Maze play must reject or stop strokes that cross walls (collision against wall polygons or off-corridor samples), not only soft-fail at Done. Same progressive “no giant swipe wins” rule as letter tracing.

## Fleet status at handoff

1.0.9 HTML build installed on family iPads (fleet devices as available). CLI `./KidColoring` without SpringBoard often exits quickly — use SpringBoard / proper launch for QA. Native rebuild should bump version (suggest **2.0.0**).

## Stop

No further HTML-only feature releases from this worker. Point product/docs updates at native ownership.
