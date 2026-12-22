# {{DISPLAY_NAME}} — Plan

Keep this file short (under ~120 lines) so local coding fits inside `num_ctx 8192`.

## Goal
- One-sentence description: {{DESCRIPTION}}
- Target: iPad mini 1st Gen (`iPad2,5`, iOS 9.3.5, `armv7`, 512 MB RAM)
- Orientation: Portrait (768x1024, <=940pt usable under nav bar) / Landscape (1024x768)
- Frameworks needed in `build.conf`: `Foundation UIKit CFNetwork CoreGraphics`

## Files & Responsibilities
- `src/RootViewController.h/.m` — Main screen.
- (Add small, focused `.h/.m` pairs here. Lock `.h` headers before coding `.m` files.)

## Per-File Build Tasks
1. `src/RootViewController.m`: Describe exact UI layout, controls, and state.

## Constraints / Edge Cases
- No iOS 10+ APIs; use Objective-C + ARC + UIKit only.
- Keep memory low; avoid huge in-memory images or background polling loops.
