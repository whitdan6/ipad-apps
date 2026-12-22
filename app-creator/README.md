# app-creator

Mac scaffolding for new iOS 9.3.5 apps.

- `scripts/new_app.py` creates a native Objective-C app or an HTML5 game for the Games shelf.
- `scripts/verify.sh` checks the iOS 9 build rules.
- `scripts/deploy.sh` installs one built `.deb` over SSH.
- `config/fleet.example.json` is a placeholder device list. Copy it to `fleet.json` locally. Do not commit real addresses.

The Mac installer in [`mac-tools/iPad App Pusher`](../mac-tools/iPad%20App%20Pusher/) is the usual way to push packages to more than one iPad.
