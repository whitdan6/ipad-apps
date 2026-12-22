#!/bin/bash
# zsh/bash-safe deployer for iOS 9.3.5 iPads using legacy RSA SSH and scp -O.
# Reads devices and groups from app-creator/config/fleet.json (gitignored; copy
# from fleet.example.json) or $IPAD_FLEET_JSON.
# Supports one or more groups/devices (space- or comma-separated), deduplicated.
#
# Usage:
#   deploy.sh [--dry-run] [--whitelist] <file.deb> <group|device> [...]
#   deploy.sh [--dry-run] --game <file.html> <group|device> [...]
#   deploy.sh [--dry-run] --profile-only <group|device> [...]
#
# Options:
#   --whitelist       Also push kid-ipad.mobileconfig to targets that ALREADY have
#                     the lockdown profile installed (never locks an unlocked iPad).
#   --force-profile   With --whitelist or --profile-only, install even if not yet present.
#   --profile <path>  Override .mobileconfig path.
#   --fleet <path>    Override fleet.json path.
#   --dry-run         Print commands without connecting.
set -euo pipefail

CREATOR_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO_ROOT="$(cd "$CREATOR_ROOT/.." && pwd)"
FLEET_JSON="${IPAD_FLEET_JSON:-$CREATOR_ROOT/config/fleet.json}"
APPS_DIR="${IPAD_APPS_DIR:-$REPO_ROOT/apps}"
GAMES_APP_DIR="$APPS_DIR/Games/ios/build/Games.app"
LOCKDOWN_DIR="${IPAD_LOCKDOWN_DIR:-$REPO_ROOT/lockdown}"
PROFILE_PATH="${IPAD_LOCKDOWN_PROFILE:-$LOCKDOWN_DIR/kid-ipad.mobileconfig}"
PROFILETOOL_BIN="$LOCKDOWN_DIR/profiletool/build/profiletool"
PROFILE_ID="local.ipad.lockdown.test"

DRY_RUN=0
MODE="deb"
PUSH_PROFILE=0
FORCE_PROFILE=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --game) MODE="game"; shift ;;
    --whitelist) PUSH_PROFILE=1; shift ;;
    --profile-only) MODE="profile"; PUSH_PROFILE=1; shift ;;
    --force-profile) FORCE_PROFILE=1; shift ;;
    --profile) PROFILE_PATH="$2"; shift 2 ;;
    --fleet) FLEET_JSON="$2"; shift 2 ;;
    -h|--help)
      sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) break ;;
  esac
done

if [ ! -f "$FLEET_JSON" ]; then
  echo "ERROR: Fleet config not found: $FLEET_JSON" >&2
  echo "Copy $CREATOR_ROOT/config/fleet.example.json to $CREATOR_ROOT/config/fleet.json and add your local IPs." >&2
  exit 1
fi

ARTIFACT=""
if [ "$MODE" != "profile" ]; then
  if [ "$#" -lt 2 ]; then
    echo "Usage: $0 [--dry-run] [--whitelist] [--game] <artifact> <group|device> [...]" >&2
    exit 2
  fi
  ARTIFACT="$1"; shift
  if [ ! -f "$ARTIFACT" ]; then
    echo "ERROR: File not found: $ARTIFACT" >&2
    exit 1
  fi
else
  if [ "$#" -lt 1 ]; then
    echo "Usage: $0 [--dry-run] --profile-only <group|device> [...]" >&2
    exit 2
  fi
fi

if [ "$PUSH_PROFILE" -eq 1 ]; then
  if [ ! -f "$PROFILE_PATH" ]; then
    echo "ERROR: Lockdown profile not found: $PROFILE_PATH" >&2
    exit 1
  fi
  if [ ! -x "$PROFILETOOL_BIN" ] && [ "$DRY_RUN" -eq 0 ]; then
    echo "ERROR: profiletool binary not found at $PROFILETOOL_BIN" >&2
    echo "Build it first: cd \"$LOCKDOWN_DIR/profiletool\" && ./build.sh" >&2
    exit 1
  fi
fi

TARGETS_RAW="$(python3 - "$FLEET_JSON" "$@" << 'PY'
import json, os, sys
cfg = json.load(open(sys.argv[1], "r", encoding="utf-8"))
raw_args = sys.argv[2:]
user = cfg["ssh_user"]
key = os.path.expanduser(cfg["ssh_key"])
devices = cfg["devices"]
groups = cfg["groups"]

tokens = []
for a in raw_args:
    for part in a.split(","):
        p = part.strip()
        if p:
            tokens.append(p)

seen = set()
ordered = []
for t in tokens:
    if t in groups:
        names = groups[t]
    elif t in devices:
        names = [t]
    else:
        valid = ", ".join(sorted(list(groups.keys()) + list(devices.keys())))
        sys.exit(f"ERROR: Unknown target '{t}'. Valid: {valid}")
    for n in names:
        if n not in seen:
            seen.add(n)
            ordered.append(n)

if not ordered:
    sys.exit("ERROR: No target devices specified.")

print(f"META|{user}|{key}")
for name in ordered:
    d = devices[name]
    print(f"DEV|{name}|{d['ip']}|{d['label']}")
PY
)"

SSH_USER="$(echo "$TARGETS_RAW" | awk -F'|' '$1=="META"{print $2}')"
SSH_KEY="$(echo "$TARGETS_RAW" | awk -F'|' '$1=="META"{print $3}')"
SSH_COMMON=(-i "$SSH_KEY" -o ConnectTimeout=5 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa)

copy_file() {
  local src="$1" dst="$2"
  scp -O "${SSH_COMMON[@]}" "$src" "$dst" 2>/dev/null || scp "${SSH_COMMON[@]}" "$src" "$dst"
}

if [ "$MODE" = "game" ]; then
  BASE="$(basename "$ARTIFACT")"
  if [ -d "$GAMES_APP_DIR" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] cp \"$ARTIFACT\" \"$GAMES_APP_DIR/$BASE\""
    else
      cp "$ARTIFACT" "$GAMES_APP_DIR/$BASE"
      echo "Synced $BASE -> $GAMES_APP_DIR/"
    fi
  fi
fi

while IFS='|' read -r kind name ip label; do
  [ "$kind" = "DEV" ] || continue
  echo "=== $label ($name / $ip) ==="

  if [ "$MODE" = "deb" ]; then
    BASE="$(basename "$ARTIFACT")"
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] scp -O ${SSH_COMMON[*]} \"$ARTIFACT\" ${SSH_USER}@${ip}:/tmp/${BASE}"
      echo "[dry-run] ssh ${SSH_COMMON[*]} ${SSH_USER}@${ip} \"dpkg -i '/tmp/${BASE}' && rm -f '/tmp/${BASE}'\""
    else
      copy_file "$ARTIFACT" "${SSH_USER}@${ip}:/tmp/${BASE}" && \
      ssh "${SSH_COMMON[@]}" "${SSH_USER}@${ip}" "dpkg -i '/tmp/${BASE}' && rm -f '/tmp/${BASE}'" || {
        echo "SKIP $name ($ip)"
        continue
      }
    fi
  elif [ "$MODE" = "game" ]; then
    BASE="$(basename "$ARTIFACT")"
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] scp -O ${SSH_COMMON[*]} \"$ARTIFACT\" \"${SSH_USER}@${ip}:/Applications/Games.app/${BASE}\""
    else
      copy_file "$ARTIFACT" "${SSH_USER}@${ip}:/Applications/Games.app/${BASE}" && \
      echo "OK: updated /Applications/Games.app/$BASE on $name (reopen Games.app if cached)" || {
        echo "SKIP $name ($ip)"
        continue
      }
    fi
  fi

  if [ "$PUSH_PROFILE" -eq 1 ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      if [ "$FORCE_PROFILE" -eq 1 ]; then
        echo "[dry-run] push profiletool + $(basename "$PROFILE_PATH") and install (forced) on $name"
      else
        echo "[dry-run] push profiletool + $(basename "$PROFILE_PATH") and install ONLY if $PROFILE_ID is already present on $name"
      fi
    else
      copy_file "$PROFILETOOL_BIN" "${SSH_USER}@${ip}:/tmp/profiletool" && \
      copy_file "$PROFILE_PATH" "${SSH_USER}@${ip}:/tmp/kid-ipad.mobileconfig" && \
      ssh "${SSH_COMMON[@]}" "${SSH_USER}@${ip}" "
        chmod 755 /tmp/profiletool
        if [ '$FORCE_PROFILE' -eq 1 ] || /tmp/profiletool list 2>/dev/null | grep -q '^${PROFILE_ID}\$'; then
          /tmp/profiletool install /tmp/kid-ipad.mobileconfig
        else
          echo 'SKIP profile on ${name}: ${PROFILE_ID} is not currently installed (use --force-profile to lock it)'
        fi
        rm -f /tmp/profiletool /tmp/kid-ipad.mobileconfig
      " || echo "WARN: profile update failed on $name ($ip)"
    fi
  fi
done <<< "$TARGETS_RAW"
