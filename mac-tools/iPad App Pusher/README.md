# iPad App Pusher

Mac tool for installing built iPad `.deb` files over SSH.

Device names and addresses come from a local fleet file, `app-creator/config/fleet.json`. Copy [`../../app-creator/config/fleet.example.json`](../../app-creator/config/fleet.example.json) and fill in your own devices. This folder does not store iPad addresses or SSH keys.

## Open the window

From the repository root:

```zsh
python3 "mac-tools/iPad App Pusher/ipad_pusher.py"
```

Or use [`iPad App Pusher.command`](../iPad%20App%20Pusher.command).

The window lists iPads from the local fleet file. Each row shows the iPad name, the last number of its saved address, and whether it is reachable or offline. The window installs the selected `.deb` files on the selected reachable iPads, **up to 4 at a time**, with the Mac SSH key (`~/.ssh/id_rsa`). Each iPad still does its own steps in order: that iPad's installs, then `uicache` as `mobile`, then the lockdown profile if that option is on. Offline selected iPads are skipped.

During a push, the window shows which iPads and apps are in flight, a progress bar, and an estimated time remaining.

Optional: **Also update the lockdown whitelist** adds the selected apps to `kid-ipad.mobileconfig` and refreshes the profile only on iPads that already have `local.ipad.lockdown.test`.

## Add a new iPad

1. Click **Add iPad…**.
2. Set the name and Wi-Fi address in the Mac dialogs.
3. Save the iPad. The name and address are stored only in the local fleet file.

If the iPad is on, SSH setup can copy `~/.ssh/id_rsa.pub` to the iPad. The tool asks for the iPad root password once when that key is not already accepted.

## Change an iPad address

1. Check one iPad in the list.
2. Click **Change address…**.
3. Type the new Wi-Fi address, then OK.

The new address is saved in the local fleet file. This does not contact the iPad.

## Make a group

Groups are stored only in the local fleet file.

1. Click **New group…**, type a group name, then OK.
2. Check the iPads that belong in the group, then save the group.
3. Click the group button to select those iPads, pick the `.deb` files, then click **Push**.

## Command line

```zsh
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" list
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" apps
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" check
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" push --device tablet --deb "/path/to/app.deb" --dry-run
```

Add more `--device` and `--deb` flags as needed. Use `--dry-run` to print the plan without connecting.
