#!/bin/zsh
# Double-click this file in Finder to open iPad App Pusher.
cd "$(dirname "$0")" || exit 1
SCRIPT="$PWD/iPad App Pusher/ipad_pusher.py"
if [ ! -f "$SCRIPT" ]; then
  echo "ERROR: missing $SCRIPT"
  echo "Press Return to close."
  read -r
  exit 1
fi
export TK_SILENCE_DEPRECATION=1
/usr/bin/python3 "$SCRIPT" gui
status=$?
if [ "$status" -ne 0 ]; then
  echo
  echo "The window could not start. Use these Terminal commands instead:"
  /usr/bin/python3 "$SCRIPT" help-cli
  echo
  echo "Press Return to close."
  read -r
fi
exit "$status"
