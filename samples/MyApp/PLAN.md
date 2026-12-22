# My App — Plan

## Goal
- One-sentence description: Shows a smiley face on iOS 9.3.5 iPad.
- Target: iPad mini 1st Gen (`iPad2,5`, iOS 9.3.5, `armv7`, 512 MB RAM)
- Orientation: Portrait (768x1024, <=940pt usable under nav bar) / Landscape (1024x768)
- Frameworks needed in `build.conf`: `Foundation UIKit CFNetwork CoreGraphics`

## Files & Responsibilities
- `src/RootViewController.h/.m` — Main screen containing a centered CoreGraphics `SmileyView` (yellow face, outline, cheeks, eyes with highlights, curved smile) that adapts to portrait and landscape layouts.
- `Resources/Icon.png`, `Resources/Icon@2x.png` — Matching 76x76 and 152x152 smiley home-screen icons.

## Constraints / Edge Cases
- No iOS 10+ APIs; use Objective-C + ARC + UIKit/CoreGraphics only.
- Keep memory low; vector-drawn with `UIViewContentModeRedraw`.
