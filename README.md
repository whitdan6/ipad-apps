# iPad apps for iOS 9.3.5

This is my passion project. I enjoy recycling e-waste that was treated as trash and turning those devices back into working machines. I originally got 40 ipad mini a1432s from my local school that was ready to throw them away. I got them at a better deal than any esp32 device I could have hoped to.

This project was done with my brother [@TimWhiting](https://github.com/TimWhiting) and [@Browens5](https://github.com/Browens5).

These jailbreak apps and Mac tools run on the **iPad mini (1st generation)** (`iPad2,5`) with **iOS 9.3.5**. They are sideloaded apps for 32-bit `armv7`, 512 MB of RAM, and iOS 9 WebKit. They are not App Store builds.

## What I built

I brought that retired iPad platform back into use as a small app and device-management stack:

- Native Objective-C / UIKit apps, plus a few C++ and HTML5 ports, compiled on a Mac without a full modern Xcode project.
- `.deb` packaging that iOS 9 `dpkg` will accept.
- A Mac installer that pushes those packages over SSH.
- Learning apps, games, a 3D printer kiosk, a Plex client, and a Chevy Volt OBD gauge app.
- Optional daily time limits and a Restrictions whitelist for shared devices.

Shared build notes live in [`docs/AI_README_FIRST.md`](docs/AI_README_FIRST.md) and [`docs/LESSONS.md`](docs/LESSONS.md).

## Apps

| App | What it does |
|-----|----------------|
| [Starlight Hill](apps/StarlightHill/) | Native SceneKit sledding game created by [@Browens5](https://github.com/Browens5), with local play and online rooms |
| [Kids Studio](apps/KidColoring/) | Native coloring, letter tracing, speech, and mazes |
| [KidChess](apps/KidChess/) | Chess app with offline bots, local Wi-Fi play, puzzles, lessons, and a Lichess client with no chat |
| [Games](apps/Games/) | HTML5 game shelf in a `UIWebView`, including Dragon Hop, Flamingo Run, Penguin Maze, and Eagle Dive |
| [Arcade Games](apps/ArcadeGames/) | Classic 1971–1981 arcade games with touch controls |
| [Whiting Games](apps/WhitingGames/) | Flylo, Flixx, Fireworks, and Glum, with pass-and-play and a local Wi-Fi host |
| [Jump n Bump](apps/JumpnBump/) | Native Jump n Bump with solo play and local multiplayer |
| [Liquid Wars](apps/LiquidWars/) | Native OpenGL ES Liquid Wars with solo play and local multiplayer |
| [SuperTux](apps/SuperTux/) | Native SuperTux 0.1.3 port with touch controls |
| [Tux Racer](apps/TuxRacer/) | Native Extreme Tux Racer port with touch or tilt steering |
| [LegacyPlex](apps/LegacyPlex/) | Native Plex client with offline downloads |
| [P1S Controller](apps/P1S-Controller/) | Bambu Lab P1S kiosk: printer status, camera, and a Windows bridge |
| [VoltOBD](apps/VoltOBD/) | Read-only Chevy Volt gauges from a Wi-Fi ELM327 adapter |

Several games and learning apps include a parent PIN and a daily time limit. A player can finish the current round before the lock screen appears.

## Mac tools

| Tool | What it does |
|------|----------------|
| [iPad App Pusher](mac-tools/iPad%20App%20Pusher/) | Mac window and command-line tool that installs built `.deb` files over SSH, up to 4 iPads at a time |
| [app-creator](app-creator/) | Scaffolds a new native app or HTML5 game, checks the iOS 9 build rules, and can deploy a package |
| [lockdown](lockdown/) | Restrictions profile and `profiletool` helper by [@TimWhiting](https://github.com/TimWhiting) that whitelist chosen apps and hide the rest of the home screen |
| [flutter-ios9](flutter-ios9/) | Prototype work to run a Flutter build of Whiting Games on this iPad |
| [MyApp sample](samples/MyApp/) | Small native sample app used while scaffolding new projects |

Device names and addresses stay in a local `fleet.json` on the Mac. This repository ships only [`app-creator/config/fleet.example.json`](app-creator/config/fleet.example.json).

## Platform constraints

- Target: `armv7`, iOS 9.3.5, iPad mini 1.
- Compiler flags include `-mno-thumb`. Modern Xcode linkers otherwise produce a binary that crashes at launch on iOS 9.
- Entitlements plists must use Unix line endings.
- Packages are built as USTAR `.deb` archives. macOS `bsdtar` and BSD `ar` produce archives iOS 9 rejects.
- iOS 9 `UIWebView` runs ES5 JavaScript only. Newer networking, speech, and OpenGL work is native.
- Let’s Encrypt roots missing from iOS 9 are bundled when an app needs HTTPS.

## Build

1. Keep a local copy of `iPhoneOS14.5.sdk`. It is not in this repository.
2. Install `ldid`.
3. Build one app, for example:

```bash
cd apps/KidChess
SDK=/path/to/iPhoneOS14.5.sdk ./build_deb.sh
```

Some apps keep the build script in `ios/` or `ipad-app/`. Each app README has the exact command.

Built `.deb` files are gitignored. Rebuild them from source.

The P1S Windows bridge reads printer credentials from a local `config.json`. Copy [`apps/P1S-Controller/windows-bridge/config.example.json`](apps/P1S-Controller/windows-bridge/config.example.json) and fill in your own values. Do not commit that file.

## Credits

This project was done with [@TimWhiting](https://github.com/TimWhiting) and [@Browens5](https://github.com/Browens5).

Starlight Hill was created by [@Browens5](https://github.com/Browens5). The iPad app in this repository is a port of that game.

[@TimWhiting](https://github.com/TimWhiting) added the lockdown Restrictions profile and `profiletool`.

Several apps are iOS 9 ports of existing open-source games. Upstream licenses stay in those app folders, including SuperTux, Tux Racer, Jump n Bump, Liquid Wars, and the HTML5 games listed in [`apps/Games/NOTICE`](apps/Games/NOTICE).

## License

Original code in this repository is MIT licensed. See [LICENSE](LICENSE). Third-party game engines and assets keep their own licenses.
