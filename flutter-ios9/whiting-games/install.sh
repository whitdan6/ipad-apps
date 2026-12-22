#!/bin/bash
# Installs Whiting Games on a jailbroken 32-bit iPad with iOS 9.
# usage: ./install.sh IPAD_ADDRESS [ssh options, such as -i ~/.ssh/my_key]
#        ./install.sh --remove IPAD_ADDRESS [ssh options]
set -euo pipefail
cd "$(dirname "$0")"
N=WhitingGamesFlutter; REMOVE=; [ "${1:-}" = --remove ] && { REMOVE=1; shift; }
[ $# -ge 1 ] || { sed -n '3,4s/^# //p' "$0"; exit 1; }
HOST="root@$1"; shift
T="$(mktemp -d)"
# One shared connection, so a password is only asked for once. iOS 9 only has the older key types.
SSH=(ssh -o ControlMaster=auto -o ControlPath="$T/c" -o ControlPersist=60 -o LogLevel=ERROR -o ConnectTimeout=45 -o ServerAliveInterval=10
  -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa "$@" "$HOST")
trap '"${SSH[@]}" -O exit 2>/dev/null || true; rm -rf "$T"' EXIT
fail() { echo "Error: $*" >&2; exit 1; }

echo "Connecting to the iPad (wake it first if this hangs)..."
INFO="$("${SSH[@]}" 'cd /; uname -m; grep -A1 ProductVersion /System/Library/CoreServices/SystemVersion.plist | grep string; df -k / | grep /dev; du -sk /Applications/'$N'.app 2>/dev/null')" || [ -n "${INFO:-}" ] || fail "could not connect"
REFRESH="su mobile -c /usr/bin/uicache"

if [ -n "$REMOVE" ]; then
  "${SSH[@]}" "cd /; killall $N 2>/dev/null; rm -rf /Applications/$N.app; $REFRESH"
  echo "Removed."; exit
fi

[ -d $N.app ] || fail "$N.app must be next to this script"
IOS="$(sed -n 's/.*<string>\(.*\)<.*/\1/p' <<<"$INFO")"
case "$IOS" in 9.*) ;; *) fail "needs iOS 9, but this is iOS ${IOS:-unknown}";; esac
grep -q '^iP' <<<"$INFO" || fail "this does not look like an iPad"
FREE="$(awk '/^\/dev/ {print $4}' <<<"$INFO")"; OLD="$(awk '/Applications/ {print $1}' <<<"$INFO")"; NEED="$(du -sk $N.app | awk '{print $1}')"
[ $((FREE + ${OLD:-0})) -gt $((NEED + 3000)) ] || fail "needs $((NEED / 1024 + 3)) MB free on the system partition, has $((FREE / 1024))"

echo "Copying to $(sed -n 1p <<<"$INFO"), iOS $IOS..."
COPYFILE_DISABLE=1 tar --no-xattrs --uid 0 --gid 0 -cf "$T/app.tar" $N.app
# Upload to the data partition, and only replace an installed copy when the upload is complete.
"${SSH[@]}" "cat > /var/root/$N.tar && tar tf /var/root/$N.tar > /dev/null" < "$T/app.tar" || fail "the copy did not finish"
"${SSH[@]}" "cd /; killall $N 2>/dev/null; rm -rf /Applications/$N.app
  tar xf /var/root/$N.tar -C /Applications; R=\$?; rm -f /var/root/$N.tar; [ \$R = 0 ] || exit 1
  chmod -R a+rX /Applications/$N.app; $REFRESH" || fail "the install did not finish; run this again"
echo "Installed. Look for Whiting Games on the home screen."
