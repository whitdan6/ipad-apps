# iPad App Pusher

Mac tool for installing built iPad `.deb` files over SSH.

Device names and addresses come from a local fleet file, `app-creator/config/fleet.json`. Copy [`../../app-creator/config/fleet.example.json`](../../app-creator/config/fleet.example.json) and fill in your own devices. This folder does not store iPad addresses or SSH keys.

## Open the window

From the repository root:

```zsh
python3 "mac-tools/iPad App Pusher/ipad_pusher.py"
```

Or use [`iPad App Pusher.command`](../iPad%20App%20Pusher.command).

The window lists iPads from the local fleet file, checks which ones are reachable, and installs the selected `.deb` files **one iPad at a time** with the Mac SSH key (`~/.ssh/id_rsa`). After each iPad, it runs `uicache` as `mobile`.

Optional: **Also update the lockdown whitelist** adds the selected apps to `kid-ipad.mobileconfig` and refreshes the profile only on iPads that already have `local.ipad.lockdown.test`.

## Add a new iPad

1. Click **Add iPad…**.
2. Set the name and Wi-Fi address in the Mac dialogs.
3. Save the iPad. The name and address are stored only in the local fleet file.

If the iPad is on, SSH setup can copy `~/.ssh/id_rsa.pub` to the iPad. The tool asks for the iPad root password once when that key is not already accepted.

## Command line

```zsh
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" list
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" apps
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" check
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" push --device tablet --deb "/path/to/app.deb" --dry-run
```

Add more `--device` and `--deb` flags as needed. Use `--dry-run` to print the plan without connecting.
