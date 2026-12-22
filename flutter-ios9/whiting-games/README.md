# Whiting Games on iOS 9.3.5

`build.sh` builds `build/WhitingGamesFlutter.app` from an unmodified checkout of the games project and the engine in
[`../engine`](../engine/README.md). The Flutter checkout must match the engine's base version.

Copy the app to `/Applications` on the iPad, and run `uicache` as `mobile` the first time. The profile must allow
`com.example.flutterGames`. The log is `/tmp/whitinggames.log`; build with `PERF=1` to add frame times to it.

Play needs a network connection: offline rounds and computer players are not done.

`install.sh` installs the app over SSH. A ready-built copy is in this repo's GitHub releases.
