# iPad App Pusher

Mac tool for installing built iPad `.deb` files over SSH.

Device names and addresses come from a local fleet file, `app-creator/config/fleet.json`. Copy [`../../app-creator/config/fleet.example.json`](../../app-creator/config/fleet.example.json) and fill in your own devices. This folder does not store iPad addresses or SSH keys.

## Open the window

From the repository root:

```zsh
python3 "mac-tools/iPad App Pusher/ipad_pusher.py"
```

Or use [`iPad App Pusher.command`](../iPad%20App%20Pusher.command).

The window lists iPads from the local fleet file. Each row shows the iPad name, the last number of its saved address, and whether it is reachable or offline, on one line.
The window does not check every iPad when it opens. Click **Refresh reachability** when you want that check. Push still checks the selected iPads first, and installs the selected `.deb` files on the selected **reachable** iPads, **up to 4 at a time**, with the Mac SSH key (`~/.ssh/id_rsa`). Each iPad still does its own steps in order: that iPad's installs, then `uicache` as `mobile`. Different iPads may proceed together. Offline selected iPads are skipped.

During a push, **Push progress** shows which iPads and apps are in flight, the concurrency limit of 4, how many steps are done, a progress bar, and an estimated time remaining. The estimate uses the parallel work, not a serial sum of every step, and updates as real step times come in.

The window uses the Mac system Tk. The launcher hides the macOS Tk deprecation warning.

## Add a new iPad

1. Click **Add iPad…**. The current iPad list stays on the main window.
2. Click **Set name**, type the name in the Mac dialog, then OK.
3. Click **Set address**, type the iPad Wi-Fi address, then OK.
4. Leave **Kid iPad** checked if this iPad should be in the kids group.
5. If the iPad is on, check **This iPad is on — set up SSH now**. Leave it unchecked if the iPad is off.
6. Click **Save iPad**. The name is stored in the local fleet file. The address is not written into this tool folder.

SSH setup uses the existing Mac key `~/.ssh/id_rsa` and public key `~/.ssh/id_rsa.pub`. If the key is missing, the tool creates an RSA key in `~/.ssh`. If the iPad does not already accept that key, the tool asks for the iPad root password once and copies the public key to `/var/root/.ssh/authorized_keys` on the iPad.

If you saved the iPad while it was off: turn it on, select it in the list, then click **Set up SSH**.

## Change an iPad address

1. Check one iPad in the list.
2. Click **Change address…**.
3. Type the new Wi-Fi address, then OK.

The new address is saved in the local fleet file. The iPad name, groups, and SSH key stay the same. This does not contact the iPad. Click **Refresh reachability** when you want the window to check the new address.

## Make a group

Groups are stored only in the local fleet file.

1. Click **New group…**, type a group name, then OK.
2. If iPads are already checked, they are put in the new group. If none are checked, the group editor opens.
3. In **Edit group…**, check the iPads that belong in the group, then click **Save group**.
4. To add more later, check those iPads, click **Add selected to group…**, type the group name, then OK.
5. To push to a group, click the group button. Those iPads become selected. Pick the `.deb` files, then click **Push**.

## Command line

```zsh
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" list
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" apps
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" check
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" add --name "New iPad" --address <wifi-address> --kid --dry-run
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" groups
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" group --name workshop --device tablet --create --dry-run
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" setup-ssh --device tablet --dry-run
python3 "mac-tools/iPad App Pusher/ipad_pusher.py" push --device tablet --deb "/path/to/app.deb" --dry-run
```

Add more `--device` and `--deb` flags as needed. Use `--dry-run` to print the plan without connecting.
