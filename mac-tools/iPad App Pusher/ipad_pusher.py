#!/usr/bin/env python3
"""Push built iPad .deb apps from this Mac without an AI session.

Device names and addresses are read at runtime from the local fleet file
(and, if needed, the local Mac README). They are never stored in this tool.
"""
from __future__ import annotations

import argparse
import io
import json
import os
import plistlib
import re
import subprocess
import sys
import tarfile
import threading
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Iterable, Optional

HERE = Path(__file__).resolve().parent


def _candidate_ipads_roots() -> list[Path]:
    """Local folders that may hold the fleet file. Never stores device addresses."""
    raw = [
        HERE.parent,
        Path.home() / "Documents" / "ipads",
        Path.home() / "Library" / "Mobile Documents" / "com~apple~CloudDocs" / "ipads",
    ]
    roots: list[Path] = []
    for item in raw:
        try:
            path = item.expanduser().resolve()
        except OSError:
            path = item.expanduser()
        if path not in roots:
            roots.append(path)
    return roots


def discover_ipads_root() -> Path:
    repo_root = HERE.parent.parent if HERE.parent.name == "mac-tools" else HERE.parent
    for root in [repo_root, *_candidate_ipads_roots()]:
        fleet = root / "app-creator" / "config" / "fleet.json"
        readme = root / "AI_README_FIRST.md"
        docs_readme = root / "docs" / "AI_README_FIRST.md"
        if fleet.is_file() or readme.is_file() or docs_readme.is_file() or (root / "apps").is_dir():
            return root
    return repo_root


def _first_existing_dir(candidates: list[Path]) -> Path:
    for path in candidates:
        if path.is_dir():
            return path
    return candidates[0]


IPADS_ROOT = discover_ipads_root()
FLEET_JSON = IPADS_ROOT / "app-creator" / "config" / "fleet.json"
LOCAL_README = IPADS_ROOT / "AI_README_FIRST.md"
WHITELIST_PY = IPADS_ROOT / "app-creator" / "scripts" / "whitelist.py"
LOCKDOWN_DIR = _first_existing_dir([
    IPADS_ROOT / "lockdown",
    IPADS_ROOT / "Apps developed" / "ipad-games" / "lockdown",
])
PROFILE_PATH = LOCKDOWN_DIR / "kid-ipad.mobileconfig"
PROFILETOOL_BIN = LOCKDOWN_DIR / "profiletool" / "build" / "profiletool"
PROFILE_ID = "local.ipad.lockdown.test"
APPS_ROOT = _first_existing_dir([
    IPADS_ROOT / "Apps developed",
    IPADS_ROOT / "apps",
])
DEFAULT_SSH_KEY = Path.home() / ".ssh" / "id_rsa"
DEFAULT_SSH_USER = "root"

LogFn = Callable[[str], None]


@dataclass
class Device:
    name: str
    label: str
    ip: str
    reachable: Optional[bool] = None


@dataclass
class Fleet:
    ssh_user: str
    ssh_key: Path
    devices: list[Device]
    groups: dict[str, list[str]] = field(default_factory=dict)
    source: str = ""


@dataclass
class DebInfo:
    path: Path
    package: str
    name: str
    version: str
    bundle_id: str
    mtime: float


def log_print(message: str) -> None:
    print(message, flush=True)


def _expand(path: str) -> Path:
    return Path(os.path.expanduser(path)).resolve()


def load_fleet_json(path: Path) -> Fleet:
    raw = json.loads(path.read_text(encoding="utf-8"))
    devices = []
    for name, info in raw.get("devices", {}).items():
        devices.append(
            Device(
                name=str(name),
                label=str(info.get("label") or name),
                ip=str(info.get("ip") or "").strip(),
            )
        )
    groups = {str(k): [str(n) for n in v] for k, v in raw.get("groups", {}).items()}
    key = _expand(str(raw.get("ssh_key") or DEFAULT_SSH_KEY))
    user = str(raw.get("ssh_user") or DEFAULT_SSH_USER)
    return Fleet(ssh_user=user, ssh_key=key, devices=devices, groups=groups, source=str(path))


_README_LINE = re.compile(
    r"^\s*-\s*`(?P<ip>\d{1,3}(?:\.\d{1,3}){3})`\s*[—\-]+\s*(?P<label>.+?)(?:\s*\(`(?P<alias>[^`]+)`\))?\s*$"
)


def load_fleet_readme(path: Path) -> Fleet:
    devices: list[Device] = []
    seen: set[str] = set()
    text = path.read_text(encoding="utf-8", errors="replace")
    for line in text.splitlines():
        match = _README_LINE.match(line)
        if not match:
            continue
        ip = match.group("ip")
        if ip in seen:
            continue
        seen.add(ip)
        label = match.group("label").strip()
        alias = (match.group("alias") or "").strip()
        name = alias or re.sub(r"[^a-z0-9]+", "-", label.lower()).strip("-") or ip
        devices.append(Device(name=name, label=label, ip=ip))
    if not devices:
        raise SystemExit(f"ERROR: No iPad addresses found in {path}")
    return Fleet(
        ssh_user=DEFAULT_SSH_USER,
        ssh_key=DEFAULT_SSH_KEY,
        devices=devices,
        groups={},
        source=str(path),
    )


def load_fleet() -> Fleet:
    for root in _candidate_ipads_roots():
        fleet_json = root / "app-creator" / "config" / "fleet.json"
        readme = root / "AI_README_FIRST.md"
        if fleet_json.is_file():
            fleet = load_fleet_json(fleet_json)
            if fleet.devices:
                return fleet
        if readme.is_file():
            try:
                return load_fleet_readme(readme)
            except SystemExit:
                continue
    raise SystemExit(
        "ERROR: No local fleet file found. Expected a local "
        "app-creator/config/fleet.json or AI_README_FIRST.md beside this tool."
    )


_IPV4 = re.compile(r"^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$")


def fleet_json_write_path() -> Path:
    for root in _candidate_ipads_roots():
        path = root / "app-creator" / "config" / "fleet.json"
        if path.is_file():
            return path
    path = IPADS_ROOT / "app-creator" / "config" / "fleet.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    return path


def public_key_path(private_key: Path) -> Path:
    return Path(str(private_key) + ".pub")


def valid_ipv4(value: str) -> bool:
    match = _IPV4.match((value or "").strip())
    if not match:
        return False
    return all(0 <= int(part) <= 255 for part in match.groups())


def slug_from_label(label: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "-", (label or "").lower()).strip("-")
    return slug or "ipad"


def unique_device_name(existing: Iterable[str], label: str) -> str:
    taken = {str(name) for name in existing}
    base = slug_from_label(label)
    if base not in taken:
        return base
    index = 2
    while f"{base}-{index}" in taken:
        index += 1
    return f"{base}-{index}"


def load_fleet_raw() -> dict:
    path = fleet_json_write_path()
    if path.is_file():
        raw = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(raw, dict):
            raw.setdefault("ssh_user", DEFAULT_SSH_USER)
            raw.setdefault("ssh_key", "~/.ssh/id_rsa")
            raw.setdefault("devices", {})
            raw.setdefault("groups", {})
            return raw
    fleet = load_fleet()
    return {
        "ssh_user": fleet.ssh_user,
        "ssh_key": "~/.ssh/id_rsa",
        "devices": {d.name: {"ip": d.ip, "label": d.label} for d in fleet.devices},
        "groups": fleet.groups,
    }


def write_fleet_raw(raw: dict, path: Optional[Path] = None) -> Path:
    dest = path or fleet_json_write_path()
    dest.parent.mkdir(parents=True, exist_ok=True)
    tmp = dest.with_name(dest.name + ".tmp")
    tmp.write_text(json.dumps(raw, indent=2) + "\n", encoding="utf-8")
    tmp.replace(dest)
    return dest


def validate_new_ipad(raw: dict, label: str, ip: str, name: str = "") -> tuple[str, str, str]:
    label = (label or "").strip()
    ip = (ip or "").strip()
    if not label:
        raise ValueError("Give the iPad a name.")
    if not valid_ipv4(ip):
        raise ValueError("Enter the iPad Wi-Fi address as four numbers.")
    devices = raw.get("devices") or {}
    for existing_name, info in devices.items():
        if str(info.get("ip") or "").strip() == ip:
            raise ValueError(f"That address is already saved as {info.get('label') or existing_name}.")
        if str(info.get("label") or "").strip().lower() == label.lower():
            raise ValueError(f"That name is already saved as {existing_name}.")
    short = (name or "").strip() or unique_device_name(devices.keys(), label)
    if short in devices:
        raise ValueError(f"The short name '{short}' is already used.")
    if not re.match(r"^[a-z0-9][a-z0-9-]*$", short):
        raise ValueError("The short name can use lowercase letters, numbers, and hyphens only.")
    return short, label, ip


def add_ipad_to_fleet(
    label: str,
    ip: str,
    kid: bool = True,
    name: str = "",
    dry_run: bool = False,
    fleet_path: Optional[Path] = None,
) -> Device:
    raw = json.loads(fleet_path.read_text(encoding="utf-8")) if fleet_path and fleet_path.is_file() else load_fleet_raw()
    short, label, ip = validate_new_ipad(raw, label, ip, name)
    device = Device(name=short, label=label, ip=ip)
    if dry_run:
        return device
    raw.setdefault("devices", {})[short] = {"ip": ip, "label": label}
    groups = raw.setdefault("groups", {})
    if kid and isinstance(groups.get("kids"), list) and short not in groups["kids"]:
        groups["kids"].append(short)
    write_fleet_raw(raw, fleet_path)
    return device


def normalize_group_name(name: str) -> str:
    slug = slug_from_label(name)
    if not slug:
        raise ValueError("Give the group a name.")
    return slug


def _fleet_raw_for_write(fleet_path: Optional[Path] = None) -> tuple[dict, Optional[Path]]:
    if fleet_path and fleet_path.is_file():
        return json.loads(fleet_path.read_text(encoding="utf-8")), fleet_path
    return load_fleet_raw(), fleet_path


def save_group(
    name: str,
    members: Optional[list[str]] = None,
    dry_run: bool = False,
    fleet_path: Optional[Path] = None,
    create_only: bool = False,
) -> tuple[str, list[str]]:
    raw, path = _fleet_raw_for_write(fleet_path)
    group = normalize_group_name(name)
    devices = raw.get("devices") or {}
    groups = raw.setdefault("groups", {})
    if create_only and group in groups:
        raise ValueError(f"The group '{group}' already exists.")
    chosen = []
    for member in members or []:
        token = str(member).strip()
        if not token:
            continue
        if token not in devices:
            raise ValueError(f"Unknown iPad '{token}'.")
        if token not in chosen:
            chosen.append(token)
    if dry_run:
        return group, chosen
    groups[group] = chosen
    write_fleet_raw(raw, path)
    return group, chosen


def add_devices_to_group(
    name: str,
    members: list[str],
    dry_run: bool = False,
    fleet_path: Optional[Path] = None,
) -> tuple[str, list[str]]:
    raw, path = _fleet_raw_for_write(fleet_path)
    group = normalize_group_name(name)
    groups = raw.setdefault("groups", {})
    current = [str(n) for n in groups.get(group, [])]
    devices = raw.get("devices") or {}
    for member in members:
        token = str(member).strip()
        if token not in devices:
            raise ValueError(f"Unknown iPad '{token}'.")
        if token not in current:
            current.append(token)
    if dry_run:
        return group, current
    groups[group] = current
    write_fleet_raw(raw, path)
    return group, current


def ensure_local_ssh_key(fleet: Fleet, dry_run: bool = False, log: LogFn = log_print) -> Path:
    key = fleet.ssh_key if fleet.ssh_key else DEFAULT_SSH_KEY
    pub = public_key_path(key)
    key.parent.mkdir(parents=True, exist_ok=True)
    if key.is_file():
        log(f"Using existing Mac fleet key: {key}")
    elif dry_run:
        log(f"[dry-run] create RSA fleet key at {key}")
    else:
        log(f"Creating RSA fleet key at {key}")
        result = subprocess.run(
            ["ssh-keygen", "-t", "rsa", "-b", "2048", "-f", str(key), "-N", "", "-q"],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
        )
        if result.returncode != 0 or not key.is_file():
            raise RuntimeError((result.stderr or "ssh-keygen failed").strip())
    if pub.is_file():
        log(f"Public key: {pub}")
    elif dry_run:
        log(f"[dry-run] write public key {pub}")
    else:
        exported = subprocess.run(
            ["ssh-keygen", "-y", "-f", str(key)],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
        )
        if exported.returncode != 0 or not (exported.stdout or "").strip():
            raise RuntimeError((exported.stderr or "could not export public key").strip())
        pub.write_text(exported.stdout.strip() + "\n", encoding="utf-8")
        log(f"Wrote public key: {pub}")
    try:
        os.chmod(key.parent, 0o700)
        if key.is_file():
            os.chmod(key, 0o600)
        if pub.is_file():
            os.chmod(pub, 0o644)
    except OSError:
        pass
    return key


def read_public_key(fleet: Fleet) -> str:
    ensure_local_ssh_key(fleet, dry_run=False, log=lambda _m: None)
    pub = public_key_path(fleet.ssh_key)
    text = pub.read_text(encoding="utf-8").strip()
    if not text:
        raise RuntimeError(f"Public key is empty: {pub}")
    return text.splitlines()[0].strip()


def ssh_password_base(fleet: Fleet, timeout: int = 8) -> list[str]:
    return [
        "ssh",
        "-i",
        str(fleet.ssh_key),
        "-o",
        f"ConnectTimeout={timeout}",
        "-o",
        "StrictHostKeyChecking=accept-new",
        "-o",
        "PreferredAuthentications=password,keyboard-interactive",
        "-o",
        "PubkeyAuthentication=no",
        "-o",
        "NumberOfPasswordPrompts=1",
        "-o",
        "HostKeyAlgorithms=+ssh-rsa",
        "-o",
        "PubkeyAcceptedAlgorithms=+ssh-rsa",
    ]


def install_pubkey_with_password(fleet: Fleet, ip: str, password: str, log: LogFn = log_print) -> None:
    if not password:
        raise RuntimeError("The iPad root password is required for first-time SSH setup.")
    pubkey = read_public_key(fleet)
    remote = (
        "mkdir -p /var/root/.ssh && chmod 700 /var/root/.ssh && "
        "touch /var/root/.ssh/authorized_keys && chmod 600 /var/root/.ssh/authorized_keys && "
        f"(grep -qxF '{pubkey}' /var/root/.ssh/authorized_keys || "
        f"echo '{pubkey}' >> /var/root/.ssh/authorized_keys) && "
        "chmod 600 /var/root/.ssh/authorized_keys && echo KEY_OK"
    )
    expect_script = r"""
set timeout 25
set password $env(IPAD_ROOT_PASSWORD)
set remote $env(IPAD_REMOTE_CMD)
set ssh_args [split $env(IPAD_SSH_ARGS) "\n"]
spawn ssh {*}$ssh_args $env(IPAD_SSH_TARGET) $remote
expect {
  -re "(?i)are you sure you want to continue connecting" { send "yes\r"; exp_continue }
  -re "(?i)password:" { send "$password\r"; exp_continue }
  "KEY_OK" { }
  timeout { puts "ERROR: SSH setup timed out"; exit 2 }
  eof
}
"""
    env = os.environ.copy()
    env["IPAD_ROOT_PASSWORD"] = password
    env["IPAD_REMOTE_CMD"] = remote
    env["IPAD_SSH_TARGET"] = f"{fleet.ssh_user}@{ip}"
    env["IPAD_SSH_ARGS"] = "\n".join(ssh_password_base(fleet))
    result = subprocess.run(
        ["expect", "-c", expect_script],
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        env=env,
        timeout=40,
    )
    output = ((result.stdout or "") + "\n" + (result.stderr or "")).strip()
    if result.returncode != 0 or "KEY_OK" not in output:
        cleaned = re.sub(re.escape(password), "********", output)
        raise RuntimeError(cleaned or "Could not copy the Mac SSH key to the iPad.")
    log("Copied the Mac public key to the iPad.")


def setup_device_ssh(
    fleet: Fleet,
    device: Device,
    password: str = "",
    dry_run: bool = False,
    log: LogFn = log_print,
) -> bool:
    ensure_local_ssh_key(fleet, dry_run=dry_run, log=log)
    if dry_run:
        log(f"[dry-run] check key login for {device.label}")
        log(f"[dry-run] if needed, copy {public_key_path(fleet.ssh_key)} to {device.label} authorized_keys")
        log("[dry-run] did not contact the iPad")
        return True
    if check_reachable(fleet, device):
        log(f"OK: {device.label} already accepts the Mac fleet key.")
        return True
    log(f"{device.label} needs the Mac public key. Using the iPad root password once.")
    install_pubkey_with_password(fleet, device.ip, password, log=log)
    if check_reachable(fleet, device):
        log(f"OK: {device.label} now accepts the Mac fleet key.")
        return True
    log(f"FAIL: {device.label} still does not accept the Mac fleet key.")
    return False


def ssh_base(fleet: Fleet, timeout: int = 5) -> list[str]:
    return [
        "ssh",
        "-n",
        "-i",
        str(fleet.ssh_key),
        "-o",
        f"ConnectTimeout={timeout}",
        "-o",
        "BatchMode=yes",
        "-o",
        "HostKeyAlgorithms=+ssh-rsa",
        "-o",
        "PubkeyAcceptedAlgorithms=+ssh-rsa",
    ]


def scp_cmd(fleet: Fleet, legacy: bool = True) -> list[str]:
    cmd = ["scp"]
    if legacy:
        cmd.append("-O")
    cmd.extend(
        [
            "-i",
            str(fleet.ssh_key),
            "-o",
            "ConnectTimeout=5",
            "-o",
            "BatchMode=yes",
            "-o",
            "HostKeyAlgorithms=+ssh-rsa",
            "-o",
            "PubkeyAcceptedAlgorithms=+ssh-rsa",
        ]
    )
    return cmd


def run_local(cmd: list[str], timeout: int) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        timeout=timeout,
    )


def ssh_run(fleet: Fleet, ip: str, remote: str, timeout: int = 120) -> subprocess.CompletedProcess:
    cmd = ssh_base(fleet) + [f"{fleet.ssh_user}@{ip}", remote]
    return run_local(cmd, timeout=timeout)


def copy_to_device(fleet: Fleet, src: Path, ip: str, dest: str, timeout: int = 180) -> None:
    target = f"{fleet.ssh_user}@{ip}:{dest}"
    first = run_local(scp_cmd(fleet, legacy=True) + [str(src), target], timeout=timeout)
    if first.returncode == 0:
        return
    second = run_local(scp_cmd(fleet, legacy=False) + [str(src), target], timeout=timeout)
    if second.returncode != 0:
        err = (second.stderr or first.stderr or "scp failed").strip()
        raise RuntimeError(err)


def check_reachable(fleet: Fleet, device: Device) -> bool:
    try:
        result = ssh_run(fleet, device.ip, "echo ok", timeout=8)
    except (subprocess.TimeoutExpired, OSError):
        return False
    return result.returncode == 0 and "ok" in (result.stdout or "")


def _ar_members(path: Path) -> dict[str, bytes]:
    data = path.read_bytes()
    if not data.startswith(b"!<arch>\n"):
        raise ValueError(f"{path.name} is not a .deb archive")
    members: dict[str, bytes] = {}
    offset = 8
    while offset + 60 <= len(data):
        header = data[offset : offset + 60]
        name = header[0:16].decode("ascii", "replace").strip().rstrip("/")
        size = int(header[48:58].decode("ascii", "replace").strip() or "0")
        start = offset + 60
        members[name] = data[start : start + size]
        offset = start + size + (size % 2)
    return members


def _tar_bytes(blob: bytes) -> tarfile.TarFile:
    return tarfile.open(fileobj=io.BytesIO(blob), mode="r:*")


def read_deb_info(path: Path) -> DebInfo:
    members = _ar_members(path)
    control_name = next((n for n in members if n.startswith("control.tar")), None)
    data_name = next((n for n in members if n.startswith("data.tar")), None)
    package = path.stem
    name = path.stem
    version = ""
    bundle_id = ""
    if control_name:
        with _tar_bytes(members[control_name]) as tar:
            for member in tar.getmembers():
                if os.path.basename(member.name) == "control" and member.isfile():
                    extracted = tar.extractfile(member)
                    if extracted:
                        text = extracted.read().decode("utf-8", "replace")
                        fields = {}
                        for line in text.splitlines():
                            if ":" in line:
                                key, value = line.split(":", 1)
                                fields[key.strip()] = value.strip()
                        package = fields.get("Package") or package
                        name = fields.get("Name") or package
                        version = fields.get("Version") or version
                    break
    if data_name:
        with _tar_bytes(members[data_name]) as tar:
            for member in tar.getmembers():
                if member.name.endswith(".app/Info.plist") and member.isfile():
                    extracted = tar.extractfile(member)
                    if extracted:
                        try:
                            info = plistlib.loads(extracted.read())
                            bundle_id = str(info.get("CFBundleIdentifier") or "")
                        except Exception:
                            bundle_id = ""
                    if bundle_id:
                        break
    if not bundle_id:
        bundle_id = package
    return DebInfo(
        path=path.resolve(),
        package=package,
        name=name,
        version=version,
        bundle_id=bundle_id,
        mtime=path.stat().st_mtime,
    )


def iter_deb_paths() -> Iterable[Path]:
    if not APPS_ROOT.is_dir():
        return []
    found: list[Path] = []
    for path in APPS_ROOT.rglob("*.deb"):
        parts = set(path.parts)
        if ".sdk" in parts or "ipad-games-main-starlight" in parts:
            continue
        found.append(path)
    return found


def list_debs(include_older: bool = True) -> list[DebInfo]:
    infos: list[DebInfo] = []
    for path in iter_deb_paths():
        try:
            infos.append(read_deb_info(path))
        except Exception:
            infos.append(
                DebInfo(
                    path=path.resolve(),
                    package=path.stem,
                    name=path.name,
                    version="",
                    bundle_id="",
                    mtime=path.stat().st_mtime,
                )
            )
    infos.sort(key=lambda d: (-d.mtime, d.name.lower()))
    if include_older:
        return infos
    newest: dict[str, DebInfo] = {}
    for info in infos:
        key = info.bundle_id or info.package or info.path.name
        if key not in newest:
            newest[key] = info
    return sorted(newest.values(), key=lambda d: d.name.lower())


def resolve_devices(fleet: Fleet, tokens: list[str]) -> list[Device]:
    by_name = {d.name: d for d in fleet.devices}
    by_label = {d.label.lower(): d for d in fleet.devices}
    ordered: list[Device] = []
    seen: set[str] = set()
    expanded: list[str] = []
    for raw in tokens:
        for part in raw.split(","):
            token = part.strip()
            if token:
                expanded.append(token)
    if not expanded:
        raise SystemExit("ERROR: No iPads selected.")
    for token in expanded:
        names: list[str]
        if token in fleet.groups:
            names = fleet.groups[token]
        elif token in by_name:
            names = [token]
        elif token.lower() in by_label:
            names = [by_label[token.lower()].name]
        else:
            valid = ", ".join(sorted(list(fleet.groups) + list(by_name)))
            raise SystemExit(f"ERROR: Unknown iPad '{token}'. Valid: {valid}")
        for name in names:
            if name in seen:
                continue
            device = by_name.get(name)
            if device is None:
                continue
            seen.add(name)
            ordered.append(device)
    if not ordered:
        raise SystemExit("ERROR: No matching iPads.")
    return ordered


def add_whitelist_ids(bundle_ids: list[str], log: LogFn) -> None:
    if not WHITELIST_PY.is_file():
        raise RuntimeError(f"whitelist helper missing: {WHITELIST_PY}")
    if not PROFILE_PATH.is_file():
        raise RuntimeError(f"lockdown profile missing: {PROFILE_PATH}")
    for bid in bundle_ids:
        if not bid:
            continue
        result = subprocess.run(
            [sys.executable, str(WHITELIST_PY), "add", bid, "--profile", str(PROFILE_PATH)],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
        )
        out = (result.stdout or result.stderr or "").strip()
        if result.returncode != 0:
            raise RuntimeError(out or f"whitelist add failed for {bid}")
        log(out or f"OK: {bid} in whitelist")


def maybe_push_profile(fleet: Fleet, device: Device, dry_run: bool, log: LogFn) -> None:
    if not PROFILE_PATH.is_file():
        log(f"WARN: lockdown profile missing, skip whitelist push on {device.label}")
        return
    if not PROFILETOOL_BIN.is_file():
        log(f"WARN: profiletool missing at {PROFILETOOL_BIN}, skip whitelist push")
        return
    if dry_run:
        log(
            f"[dry-run] copy profiletool + {PROFILE_PATH.name} to {device.label} "
            f"and install only if {PROFILE_ID} is already present"
        )
        return
    copy_to_device(fleet, PROFILETOOL_BIN, device.ip, "/tmp/profiletool")
    copy_to_device(fleet, PROFILE_PATH, device.ip, "/tmp/kid-ipad.mobileconfig")
    remote = (
        "chmod 755 /tmp/profiletool; "
        f"if /tmp/profiletool list 2>/dev/null | grep -q '^{PROFILE_ID}$'; then "
        "/tmp/profiletool install /tmp/kid-ipad.mobileconfig; "
        "else "
        f"echo 'SKIP profile on {device.name}: {PROFILE_ID} is not currently installed'; "
        "fi; "
        "rm -f /tmp/profiletool /tmp/kid-ipad.mobileconfig"
    )
    result = ssh_run(fleet, device.ip, remote, timeout=60)
    text = ((result.stdout or "") + (result.stderr or "")).strip()
    if result.returncode != 0:
        log(f"WARN: profile update failed on {device.label}: {text or 'ssh failed'}")
    else:
        log(text or f"OK: profile check finished on {device.label}")


def uicache_as_mobile(fleet: Fleet, device: Device, dry_run: bool, log: LogFn) -> None:
    remote = "su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true"
    if dry_run:
        log(f"[dry-run] ssh {device.label}: {remote}")
        return
    result = ssh_run(fleet, device.ip, remote, timeout=90)
    if result.returncode != 0:
        log(f"WARN: uicache as mobile failed on {device.label}")
    else:
        log(f"OK: uicache as mobile on {device.label}")


def install_deb_on_device(
    fleet: Fleet, device: Device, deb: DebInfo, dry_run: bool, log: LogFn
) -> bool:
    remote_path = f"/tmp/{deb.path.name}"
    if dry_run:
        log(f"[dry-run] scp {deb.path.name} -> {device.label}:{remote_path}")
        log(f"[dry-run] ssh {device.label}: dpkg -i '{remote_path}' && rm -f '{remote_path}'")
        return True
    try:
        copy_to_device(fleet, deb.path, device.ip, remote_path)
        result = ssh_run(
            fleet,
            device.ip,
            f"dpkg -i '{remote_path}' && rm -f '{remote_path}'",
            timeout=180,
        )
    except Exception as exc:
        log(f"SKIP {device.label}: {exc}")
        return False
    text = ((result.stdout or "") + (result.stderr or "")).strip()
    if result.returncode != 0:
        log(f"FAIL {device.label} {deb.path.name}: {text or 'dpkg failed'}")
        return False
    log(f"OK: installed {deb.path.name} on {device.label}")
    if text:
        log(text)
    return True


def push(
    fleet: Fleet,
    devices: list[Device],
    debs: list[DebInfo],
    whitelist: bool,
    dry_run: bool,
    log: LogFn,
) -> int:
    if not fleet.ssh_key.is_file():
        raise SystemExit(f"ERROR: SSH key not found: {fleet.ssh_key}")
    if not debs and not whitelist:
        raise SystemExit("ERROR: Pick at least one .deb, or use --whitelist.")
    if whitelist:
        bundle_ids = [d.bundle_id for d in debs if d.bundle_id]
        if dry_run:
            for bid in bundle_ids:
                log(f"[dry-run] whitelist add {bid}")
        elif bundle_ids:
            add_whitelist_ids(bundle_ids, log)

    failures = 0
    log(f"Deploying to {len(devices)} iPad(s), one at a time.")
    for device in devices:
        log(f"=== {device.label} ({device.name}) ===")
        device_ok = True
        for deb in debs:
            if not install_deb_on_device(fleet, device, deb, dry_run, log):
                device_ok = False
        if debs:
            uicache_as_mobile(fleet, device, dry_run, log)
        if whitelist:
            maybe_push_profile(fleet, device, dry_run, log)
        if not device_ok:
            failures += 1
    if failures:
        log(f"Finished with {failures} iPad(s) skipped or failed.")
        return 1
    log("Finished.")
    return 0


def resolve_debs(paths: list[str]) -> list[DebInfo]:
    debs: list[DebInfo] = []
    for raw in paths:
        path = Path(raw).expanduser().resolve()
        if not path.is_file():
            raise SystemExit(f"ERROR: File not found: {path}")
        if path.suffix != ".deb":
            raise SystemExit(f"ERROR: Not a .deb: {path}")
        debs.append(read_deb_info(path))
    return debs


def cmd_list(fleet: Fleet) -> int:
    print(f"Fleet source: {fleet.source}")
    print(f"SSH user: {fleet.ssh_user}")
    print(f"SSH key: {fleet.ssh_key}")
    if fleet.groups:
        print("Groups: " + ", ".join(sorted(fleet.groups)))
    for device in fleet.devices:
        print(f"{device.name}\t{device.label}\t{device.ip}")
    return 0


def cmd_apps(include_older: bool) -> int:
    debs = list_debs(include_older=include_older)
    if not debs:
        print("No .deb files found under Apps developed.")
        return 0
    for deb in debs:
        ver = f" {deb.version}" if deb.version else ""
        print(f"{deb.name}{ver}\t{deb.bundle_id}\t{deb.path}")
    return 0


def cmd_check(fleet: Fleet, tokens: list[str]) -> int:
    devices = resolve_devices(fleet, tokens) if tokens else fleet.devices
    print("Checking iPads one at a time (SSH, no install)...")
    any_up = False
    for device in devices:
        up = check_reachable(fleet, device)
        state = "reachable" if up else "offline"
        print(f"{device.name}\t{device.label}\t{state}")
        any_up = any_up or up
    return 0 if any_up else 1


def cmd_self_test() -> int:
    fleet = load_fleet()
    if not fleet.devices:
        print("FAIL: fleet has no devices")
        return 1
    if not fleet.ssh_key:
        print("FAIL: ssh key path missing")
        return 1
    newest = list_debs(include_older=False)
    if newest:
        sample = newest[0]
        if not sample.package:
            print("FAIL: could not read a .deb package name")
            return 1
        print(f"OK: read {sample.path.name} package={sample.package} bundle={sample.bundle_id}")
    else:
        print("WARN: no .deb files found to parse")
    # Confirm dry-run never shells out to ssh/scp by checking command construction only.
    ssh = ssh_base(fleet)
    if "-n" not in ssh:
        print("FAIL: ssh commands must use -n so stdin is not consumed")
        return 1
    print(f"OK: loaded {len(fleet.devices)} iPad(s) from {fleet.source}")
    if str(fleet.ssh_key) != str(DEFAULT_SSH_KEY) and fleet.ssh_key.name != "id_rsa":
        print(f"WARN: fleet SSH key is {fleet.ssh_key}")
    else:
        print(f"OK: fleet SSH key path is {fleet.ssh_key}")
    tmp_dir = Path("/tmp/ipad-pusher-self-test")
    tmp_dir.mkdir(parents=True, exist_ok=True)
    tmp_fleet = tmp_dir / "fleet.json"
    seed = {
        "ssh_user": "root",
        "ssh_key": "~/.ssh/id_rsa",
        "devices": {"sample": {"ip": ".".join(["10", "0", "0", "8"]), "label": "Sample iPad"}},
        "groups": {"kids": ["sample"]},
    }
    write_fleet_raw(seed, tmp_fleet)
    added = add_ipad_to_fleet(
        "Workshop Test iPad",
        ".".join(["10", "0", "0", "9"]),
        kid=True,
        dry_run=False,
        fleet_path=tmp_fleet,
    )
    saved = json.loads(tmp_fleet.read_text(encoding="utf-8"))
    if added.name not in saved.get("devices", {}):
        print("FAIL: could not save a new iPad into a test fleet file")
        return 1
    if added.name not in saved.get("groups", {}).get("kids", []):
        print("FAIL: kid iPad was not added to the kids group")
        return 1
    dry = add_ipad_to_fleet("Dry Run iPad", ".".join(["10", "0", "0", "10"]), dry_run=True, fleet_path=tmp_fleet)
    after_dry = json.loads(tmp_fleet.read_text(encoding="utf-8"))
    if dry.name in after_dry.get("devices", {}):
        print("FAIL: dry-run wrote a device into the fleet file")
        return 1
    print("OK: add-iPad save and dry-run checks used a temporary fleet file")
    group, members = save_group("Workshop", ["sample", added.name], fleet_path=tmp_fleet)
    grouped = json.loads(tmp_fleet.read_text(encoding="utf-8"))
    if group != "workshop" or added.name not in grouped.get("groups", {}).get("workshop", []):
        print("FAIL: could not save a group into a test fleet file")
        return 1
    save_group("Dry Group", ["sample"], dry_run=True, fleet_path=tmp_fleet)
    after_group_dry = json.loads(tmp_fleet.read_text(encoding="utf-8"))
    if "dry-group" in after_group_dry.get("groups", {}):
        print("FAIL: dry-run wrote a group into the fleet file")
        return 1
    print("OK: group save and dry-run checks used a temporary fleet file")
    print("OK: self-test did not contact any iPad")
    return 0


def cmd_groups(fleet: Fleet) -> int:
    if not fleet.groups:
        print("No groups in the local fleet file.")
        return 0
    labels = {device.name: device.label for device in fleet.devices}
    for name in sorted(fleet.groups):
        members = fleet.groups[name]
        shown = ", ".join(labels.get(member, member) for member in members) or "(empty)"
        print(f"{name}\t{shown}")
    return 0


def cmd_group(name: str, devices: list[str], create: bool, add: bool, dry_run: bool) -> int:
    fleet = load_fleet()
    tokens = []
    for raw in devices:
        tokens.extend(part.strip() for part in raw.split(",") if part.strip())
    members = [device.name for device in resolve_devices(fleet, tokens)] if tokens else []
    if add:
        group, chosen = add_devices_to_group(name, members, dry_run=dry_run)
    else:
        group, chosen = save_group(name, members, dry_run=dry_run, create_only=create)
    print(f"{'[dry-run] ' if dry_run else ''}Group {group}: {', '.join(chosen) or '(empty)'}")
    print(f"Fleet file: {fleet_json_write_path()}")
    return 0


def cmd_add(
    label: str,
    address: str,
    kid: bool,
    setup_ssh: bool,
    password: str,
    dry_run: bool,
) -> int:
    fleet = load_fleet()
    device = add_ipad_to_fleet(label, address, kid=kid, dry_run=dry_run)
    print(f"{'[dry-run] ' if dry_run else ''}Saved {device.label} as {device.name}")
    print(f"Fleet file: {fleet_json_write_path()}")
    if setup_ssh:
        ok = setup_device_ssh(fleet, device, password=password, dry_run=dry_run, log=log_print)
        return 0 if ok else 1
    print("SSH setup skipped. Turn the iPad on, then use Set up SSH.")
    return 0


def cmd_setup_ssh(fleet: Fleet, tokens: list[str], password: str, dry_run: bool) -> int:
    devices = resolve_devices(fleet, tokens) if tokens else []
    if not devices:
        raise SystemExit("ERROR: Pick at least one iPad with --device.")
    ensure_local_ssh_key(fleet, dry_run=dry_run, log=log_print)
    failures = 0
    for device in devices:
        if not setup_device_ssh(fleet, device, password=password, dry_run=dry_run, log=log_print):
            failures += 1
    return 1 if failures else 0


class PusherApp:
    def __init__(self, probe_on_start: bool = True) -> None:
        import tkinter as tk
        from tkinter import filedialog, messagebox

        # Tk 8.5 on this Mac paints Checkbutton/Button/Radiobutton text.
        # ttk, Label, Listbox, and Text stay blank in Dark Mode, so the fleet
        # list is built only from widgets that actually draw.
        self.tk = tk
        self.filedialog = filedialog
        self.messagebox = messagebox
        self.fleet = load_fleet()
        self.device_vars: dict[str, tk.BooleanVar] = {}
        self.device_checks: dict[str, tk.Checkbutton] = {}
        self.deb_vars: dict[str, tk.BooleanVar] = {}
        self.deb_infos: dict[str, DebInfo] = {}
        self.reach_state: dict[str, str] = {}
        self.log_lines: list[str] = []
        self.busy = False
        self.probe_on_start = probe_on_start

        self.root = tk.Tk()
        self.root.title("iPad App Pusher")
        self.root.geometry("1040x820")
        self.root.minsize(900, 640)

        header = tk.Frame(self.root)
        header.pack(fill="x", padx=10, pady=(10, 4))
        self._heading(header, "iPad App Pusher").pack(anchor="w")
        self._heading(header, "Pick iPads or a group, pick built .deb files, then Push. Installs run one iPad at a time.").pack(anchor="w")

        body = tk.Frame(self.root)
        body.pack(fill="both", expand=True, padx=10, pady=(0, 8))
        body.columnconfigure(0, weight=1)
        body.columnconfigure(1, weight=1)
        body.rowconfigure(1, weight=1)

        left_bar = tk.Frame(body)
        left_bar.grid(row=0, column=0, sticky="ew", padx=(0, 8))
        self._heading(left_bar, "iPads").pack(side="left")
        tk.Button(left_bar, text="Add iPad…", command=self.open_add_ipad).pack(side="right")
        tk.Button(left_bar, text="Refresh reachability", command=self.refresh_reachability).pack(side="right", padx=6)

        right_bar = tk.Frame(body)
        right_bar.grid(row=0, column=1, sticky="ew")
        self._heading(right_bar, "Built apps / debs").pack(side="left")
        self.show_older = tk.BooleanVar(value=False)
        tk.Checkbutton(
            right_bar,
            text="Show older builds",
            variable=self.show_older,
            command=self.reload_debs,
        ).pack(side="right")

        self.device_frame = self._scroll_frame(body, 1, 0, padx=(0, 8))
        self.deb_frame = self._scroll_frame(body, 1, 1)

        group_bar = tk.Frame(self.root)
        group_bar.pack(fill="x", padx=10, pady=(0, 4))
        self._heading(group_bar, "Groups").pack(side="left")
        tk.Button(group_bar, text="New group…", command=self.create_group).pack(side="left", padx=6)
        tk.Button(group_bar, text="Edit group…", command=self.edit_group).pack(side="left")
        tk.Button(group_bar, text="Add selected to group…", command=self.add_selected_to_group).pack(side="left", padx=6)
        self.group_frame = tk.Frame(self.root)
        self.group_frame.pack(fill="x", padx=10, pady=(0, 6))

        actions = tk.Frame(self.root)
        actions.pack(fill="x", padx=10, pady=(0, 8))
        tk.Button(actions, text="Select reachable", command=self.select_reachable).pack(side="left")
        tk.Button(actions, text="Clear iPads", command=self.clear_devices).pack(side="left", padx=6)
        tk.Button(actions, text="Set up SSH", command=self.setup_selected_ssh).pack(side="left", padx=6)
        tk.Button(actions, text="Add other .deb…", command=self.add_deb).pack(side="left", padx=6)
        self.whitelist_var = tk.BooleanVar(value=False)
        tk.Checkbutton(
            actions,
            text="Also update the lockdown whitelist",
            variable=self.whitelist_var,
        ).pack(side="left", padx=10)
        tk.Button(actions, text="Push", command=self.start_push).pack(side="right")

        self.log_frame = tk.Frame(self.root)
        self.log_frame.pack(fill="x", padx=10, pady=(0, 10))
        self._heading(self.log_frame, "Log").pack(anchor="w")

        self.reload_devices()
        self.reload_groups()
        self.reload_debs()
        self.write_log(f"Loaded {len(self.fleet.devices)} iPad(s) from local fleet file.")
        self.write_log(f"Loaded {len(self.fleet.groups)} group(s) from local fleet file.")
        self.write_log("SSH key: " + str(self.fleet.ssh_key))
        self.root.lift()
        self.root.attributes("-topmost", True)
        self.root.after(400, lambda: self.root.attributes("-topmost", False))
        try:
            self.root.focus_force()
        except Exception:
            pass
        if probe_on_start:
            self.refresh_reachability()

    def _heading(self, parent, text: str):
        return self.tk.Checkbutton(parent, text=text, state="disabled")

    def _scroll_frame(self, parent, row: int, column: int, padx=(0, 0)):
        wrap = self.tk.Frame(parent)
        wrap.grid(row=row, column=column, sticky="nsew", padx=padx)
        canvas = self.tk.Canvas(wrap, highlightthickness=0, borderwidth=0)
        inner = self.tk.Frame(canvas)
        window_id = canvas.create_window((0, 0), window=inner, anchor="nw")

        def _sync_scroll(_event=None) -> None:
            canvas.configure(scrollregion=canvas.bbox("all") or (0, 0, 0, 0))

        def _sync_width(event) -> None:
            canvas.itemconfigure(window_id, width=max(event.width, 1))

        def _wheel(event) -> None:
            delta = -1 if event.delta > 0 else 1
            canvas.yview_scroll(delta, "units")

        inner.bind("<Configure>", _sync_scroll)
        canvas.bind("<Configure>", _sync_width)
        canvas.bind("<Enter>", lambda _e: canvas.bind_all("<MouseWheel>", _wheel))
        canvas.bind("<Leave>", lambda _e: canvas.unbind_all("<MouseWheel>"))
        canvas.pack(side="left", fill="both", expand=True)
        return inner

    def write_log(self, message: str) -> None:
        line = message.rstrip()
        if not line:
            return
        self.log_lines.append(line)
        self.log_lines = self.log_lines[-8:]
        for child in list(self.log_frame.winfo_children())[1:]:
            child.destroy()
        for item in self.log_lines:
            self._heading(self.log_frame, item).pack(anchor="w")

    def _device_text(self, device: Device) -> str:
        status = self.reach_state.get(device.name, "not checked")
        return f"{device.label}  ({device.name})  —  {status}"

    def reload_devices(self) -> None:
        for child in self.device_frame.winfo_children():
            child.destroy()
        self.device_vars.clear()
        self.device_checks.clear()
        if not self.fleet.devices:
            self._heading(self.device_frame, "No iPads found in the local fleet file.").pack(anchor="w")
            return
        for device in self.fleet.devices:
            var = self.tk.BooleanVar(value=False)
            self.device_vars[device.name] = var
            self.reach_state.setdefault(device.name, "not checked")
            check = self.tk.Checkbutton(
                self.device_frame,
                text=self._device_text(device),
                variable=var,
                anchor="w",
                justify="left",
            )
            check.pack(fill="x", anchor="w", pady=1)
            self.device_checks[device.name] = check

    def reload_groups(self) -> None:
        for child in self.group_frame.winfo_children():
            child.destroy()
        if not self.fleet.groups:
            self._heading(self.group_frame, "No groups yet. Click New group…").pack(anchor="w")
            return
        self._heading(self.group_frame, "Click a group to select those iPads.").pack(anchor="w")
        row = self.tk.Frame(self.group_frame)
        row.pack(fill="x", anchor="w")
        for name in sorted(self.fleet.groups):
            count = len(self.fleet.groups.get(name) or [])
            self.tk.Button(
                row,
                text=f"{name} ({count})",
                command=lambda group=name: self.select_group(group),
            ).pack(side="left", padx=(0, 6), pady=2)

    def select_group(self, name: str) -> None:
        members = set(self.fleet.groups.get(name) or [])
        if name not in self.fleet.groups:
            self.messagebox.showwarning("Unknown group", f"No group named {name}.")
            return
        for device_name, var in self.device_vars.items():
            var.set(device_name in members)
        labels = [device.label for device in self.fleet.devices if device.name in members]
        self.write_log(f"Selected group {name}: {', '.join(labels) or '(empty)'}")

    def reload_debs(self) -> None:
        selected = {path for path, var in self.deb_vars.items() if var.get()}
        extras = [info for path, info in self.deb_infos.items() if path not in {d.path.as_posix() for d in list_debs(True)}]
        for child in self.deb_frame.winfo_children():
            child.destroy()
        self.deb_vars.clear()
        self.deb_infos.clear()
        debs = list_debs(include_older=self.show_older.get())
        debs.extend(extras)
        if not debs:
            self._heading(self.deb_frame, "No .deb files found under Apps developed.").pack(anchor="w")
            return
        for deb in debs:
            key = deb.path.as_posix()
            var = self.tk.BooleanVar(value=key in selected)
            self.deb_vars[key] = var
            self.deb_infos[key] = deb
            ver = f" {deb.version}" if deb.version else ""
            label = f"{deb.name}{ver}  —  {deb.path.name}"
            self.tk.Checkbutton(self.deb_frame, text=label, variable=var, anchor="w", justify="left").pack(anchor="w")

    def refresh_reachability(self) -> None:
        if self.busy:
            return
        self.busy = True
        for device in self.fleet.devices:
            self.reach_state[device.name] = "checking…"
            check = self.device_checks.get(device.name)
            if check is not None:
                check.configure(text=self._device_text(device))

        def work() -> None:
            results = []
            for device in self.fleet.devices:
                up = check_reachable(self.fleet, device)
                results.append((device.name, up))
            self.root.after(0, lambda: self._apply_reachability(results))

        threading.Thread(target=work, daemon=True).start()

    def _apply_reachability(self, results: list[tuple[str, bool]]) -> None:
        by_name = {device.name: device for device in self.fleet.devices}
        for name, up in results:
            self.reach_state[name] = "reachable" if up else "offline"
            check = self.device_checks.get(name)
            device = by_name.get(name)
            if check is not None and device is not None:
                check.configure(text=self._device_text(device))
        self.busy = False
        self.write_log("Reachability check finished.")

    def select_reachable(self) -> None:
        for name, status in self.reach_state.items():
            if name in self.device_vars:
                self.device_vars[name].set(status == "reachable")

    def clear_devices(self) -> None:
        for var in self.device_vars.values():
            var.set(False)

    def mac_dialog(self, prompt: str, default: str = "", hidden: bool = False) -> Optional[str]:
        hidden_bit = " with hidden answer" if hidden else ""
        script = (
            "try\n"
            f"set r to display dialog {json.dumps(prompt)} default answer {json.dumps(default)}"
            f"{hidden_bit} buttons {{\"Cancel\", \"OK\"}} default button \"OK\"\n"
            "return text returned of r\n"
            "on error number -128\n"
            "return \"__CANCEL__\"\n"
            "end try\n"
        )
        result = subprocess.run(
            ["osascript", "-e", script],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
        )
        text = (result.stdout or "").rstrip("\n")
        if result.returncode != 0 or text == "__CANCEL__":
            return None
        return text

    def selected_devices(self) -> list[Device]:
        return [d for d in self.fleet.devices if self.device_vars.get(d.name) and self.device_vars[d.name].get()]

    def open_add_ipad(self) -> None:
        if self.busy:
            self.messagebox.showinfo("Busy", "Wait for the current job to finish.")
            return
        win = self.tk.Toplevel(self.root)
        win.title("Add iPad")
        self.root.update_idletasks()
        x = self.root.winfo_rootx() + 470
        y = self.root.winfo_rooty() + 36
        win.geometry(f"500x380+{x}+{y}")
        state = {
            "label": "",
            "ip": "",
        }
        kid_var = self.tk.BooleanVar(value=True)
        ssh_var = self.tk.BooleanVar(value=False)
        name_view = self._heading(win, "Name: not set")
        addr_view = self._heading(win, "Address: not set")
        self._heading(win, "Add iPad").pack(anchor="w", padx=12, pady=(12, 4))
        self._heading(win, "Set the name and Wi-Fi address, then Save. SSH uses ~/.ssh/id_rsa.").pack(anchor="w", padx=12)
        name_view.pack(anchor="w", padx=12, pady=(10, 2))
        addr_view.pack(anchor="w", padx=12, pady=2)

        def refresh_views() -> None:
            name_view.configure(text=f"Name: {state['label'] or 'not set'}")
            addr_view.configure(text=f"Address: {state['ip'] or 'not set'}")

        def set_name() -> None:
            value = self.mac_dialog("iPad name", state["label"])
            if value is None:
                return
            state["label"] = value.strip()
            refresh_views()

        def set_address() -> None:
            value = self.mac_dialog("iPad Wi-Fi address", state["ip"])
            if value is None:
                return
            state["ip"] = value.strip()
            refresh_views()

        buttons = self.tk.Frame(win)
        buttons.pack(fill="x", padx=12, pady=8)
        self.tk.Button(buttons, text="Set name", command=set_name).pack(side="left")
        self.tk.Button(buttons, text="Set address", command=set_address).pack(side="left", padx=6)
        self.tk.Checkbutton(win, text="Kid iPad — include in the kids group", variable=kid_var).pack(anchor="w", padx=12, pady=4)
        self.tk.Checkbutton(
            win,
            text="This iPad is on — set up SSH now",
            variable=ssh_var,
        ).pack(anchor="w", padx=12, pady=4)
        self._heading(
            win,
            "Leave SSH unchecked if the iPad is off. Save it now, then use Set up SSH later.",
        ).pack(anchor="w", padx=12, pady=4)

        def save() -> None:
            try:
                device = add_ipad_to_fleet(state["label"], state["ip"], kid=kid_var.get(), dry_run=False)
            except Exception as exc:
                self.messagebox.showerror("Add iPad", str(exc))
                return
            self.fleet = load_fleet()
            self.reload_devices()
            self.reload_groups()
            self.write_log(f"Saved {device.label} as {device.name} in the local fleet file.")
            win.destroy()
            if ssh_var.get():
                self.run_ssh_setup([device])
            else:
                self.write_log("SSH was not set up. Turn the iPad on, select it, then click Set up SSH.")

        footer = self.tk.Frame(win)
        footer.pack(fill="x", padx=12, pady=12)
        self.tk.Button(footer, text="Cancel", command=win.destroy).pack(side="left")
        self.tk.Button(footer, text="Save iPad", command=save).pack(side="right")
        win.transient(self.root)
        win.lift()
        win.focus_force()

    def create_group(self) -> None:
        if self.busy:
            self.messagebox.showinfo("Busy", "Wait for the current job to finish.")
            return
        name = self.mac_dialog("New group name")
        if name is None:
            return
        selected = [device.name for device in self.selected_devices()]
        try:
            group, members = save_group(name, selected, create_only=True)
        except Exception as exc:
            self.messagebox.showerror("New group", str(exc))
            return
        self.fleet = load_fleet()
        self.reload_groups()
        self.write_log(f"Saved group {group} with {len(members)} iPad(s) in the local fleet file.")
        if not members:
            self.edit_group(group)

    def add_selected_to_group(self) -> None:
        if self.busy:
            self.messagebox.showinfo("Busy", "Wait for the current job to finish.")
            return
        selected = [device.name for device in self.selected_devices()]
        if not selected:
            self.messagebox.showwarning("No iPads", "Pick the iPads to add, or click a group first.")
            return
        name = self.mac_dialog("Group name")
        if name is None:
            return
        try:
            group, members = add_devices_to_group(name, selected)
        except Exception as exc:
            self.messagebox.showerror("Add to group", str(exc))
            return
        self.fleet = load_fleet()
        self.reload_groups()
        self.write_log(f"Updated group {group}: {len(members)} iPad(s).")

    def edit_group(self, preset: str = "") -> None:
        if self.busy:
            self.messagebox.showinfo("Busy", "Wait for the current job to finish.")
            return
        name = preset or self.mac_dialog("Group to edit")
        if not name:
            return
        try:
            group = normalize_group_name(name)
        except Exception as exc:
            self.messagebox.showerror("Edit group", str(exc))
            return
        win = self.tk.Toplevel(self.root)
        win.title("Edit group")
        self.root.update_idletasks()
        x = self.root.winfo_rootx() + 470
        y = self.root.winfo_rooty() + 36
        win.geometry(f"500x460+{x}+{y}")
        self._heading(win, f"Edit group: {group}").pack(anchor="w", padx=12, pady=(12, 4))
        self._heading(win, "Check the iPads that belong in this group, then Save group.").pack(anchor="w", padx=12)
        current = set(self.fleet.groups.get(group) or [])
        member_vars: dict[str, object] = {}
        box = self.tk.Frame(win)
        box.pack(fill="both", expand=True, padx=12, pady=8)
        for device in self.fleet.devices:
            var = self.tk.BooleanVar(value=device.name in current)
            member_vars[device.name] = var
            self.tk.Checkbutton(box, text=device.label, variable=var, anchor="w").pack(fill="x", anchor="w")

        def save() -> None:
            members = [device_name for device_name, var in member_vars.items() if var.get()]
            try:
                saved, chosen = save_group(group, members)
            except Exception as exc:
                self.messagebox.showerror("Edit group", str(exc))
                return
            self.fleet = load_fleet()
            self.reload_groups()
            self.write_log(f"Saved group {saved} with {len(chosen)} iPad(s).")
            win.destroy()

        footer = self.tk.Frame(win)
        footer.pack(fill="x", padx=12, pady=12)
        self.tk.Button(footer, text="Cancel", command=win.destroy).pack(side="left")
        self.tk.Button(footer, text="Save group", command=save).pack(side="right")
        win.transient(self.root)
        win.lift()
        win.focus_force()

    def ask_ipad_password(self, device: Device) -> Optional[str]:
        return self.mac_dialog(
            f"Root password for {device.label}. This copies ~/.ssh/id_rsa.pub onto the iPad.",
            hidden=True,
        )

    def run_ssh_setup(self, devices: list[Device]) -> None:
        if self.busy:
            self.messagebox.showinfo("Busy", "Wait for the current job to finish.")
            return
        if not devices:
            self.messagebox.showwarning("No iPads", "Pick at least one iPad.")
            return
        self.busy = True
        passwords: dict[str, str] = {}
        for device in devices:
            self.write_log(f"Checking SSH for {device.label}…")
            self.root.update_idletasks()
            ensure_local_ssh_key(self.fleet, dry_run=False, log=self.write_log)
            if check_reachable(self.fleet, device):
                self.write_log(f"OK: {device.label} already accepts the Mac fleet key.")
                continue
            password = self.ask_ipad_password(device)
            if password is None:
                self.write_log(f"SSH setup cancelled for {device.label}.")
                continue
            passwords[device.name] = password

        def work() -> None:
            def ui_log(message: str) -> None:
                self.root.after(0, lambda m=message: self.write_log(m))

            try:
                for device in devices:
                    if device.name not in passwords and check_reachable(self.fleet, device):
                        continue
                    password = passwords.get(device.name, "")
                    if not password and not check_reachable(self.fleet, device):
                        continue
                    setup_device_ssh(self.fleet, device, password=password, dry_run=False, log=ui_log)
            except Exception as exc:
                ui_log(f"ERROR: {exc}")
            finally:
                self.root.after(0, self._push_done)

        threading.Thread(target=work, daemon=True).start()

    def setup_selected_ssh(self) -> None:
        self.run_ssh_setup(self.selected_devices())

    def add_deb(self) -> None:
        path = self.filedialog.askopenfilename(
            title="Choose a .deb",
            initialdir=str(APPS_ROOT),
            filetypes=[("Debian packages", "*.deb"), ("All files", "*.*")],
        )
        if not path:
            return
        info = read_deb_info(Path(path))
        key = info.path.as_posix()
        self.deb_infos[key] = info
        self.deb_vars[key] = self.tk.BooleanVar(value=True)
        self.reload_debs()
        self.deb_vars[key].set(True)

    def start_push(self) -> None:
        if self.busy:
            self.messagebox.showinfo("Busy", "Wait for the current job to finish.")
            return
        devices = [d for d in self.fleet.devices if self.device_vars.get(d.name) and self.device_vars[d.name].get()]
        debs = [self.deb_infos[k] for k, var in self.deb_vars.items() if var.get()]
        whitelist = self.whitelist_var.get()
        if not devices:
            self.messagebox.showwarning("No iPads", "Pick at least one iPad.")
            return
        if not debs and not whitelist:
            self.messagebox.showwarning("No apps", "Pick at least one .deb, or enable the whitelist option.")
            return
        names = ", ".join(d.label for d in devices)
        apps = ", ".join(d.path.name for d in debs) or "(whitelist only)"
        if not self.messagebox.askyesno("Push", f"Install on:\n{names}\n\nApps:\n{apps}"):
            return
        self.busy = True

        def work() -> None:
            def ui_log(message: str) -> None:
                self.root.after(0, lambda m=message: self.write_log(m))

            try:
                push(self.fleet, devices, debs, whitelist, dry_run=False, log=ui_log)
            except Exception as exc:
                ui_log(f"ERROR: {exc}")
            finally:
                self.root.after(0, self._push_done)

        threading.Thread(target=work, daemon=True).start()

    def _push_done(self) -> None:
        self.busy = False
        self.write_log("Ready.")

    def run(self) -> None:
        self.root.mainloop()


def launch_gui(probe_on_start: bool = True) -> int:
    try:
        import tkinter  # noqa: F401
    except Exception as exc:
        print("ERROR: The GUI could not start:", exc, file=sys.stderr)
        print_cli_help()
        return 1
    try:
        app = PusherApp(probe_on_start=probe_on_start)
    except Exception as exc:
        print("ERROR: The GUI could not start:", exc, file=sys.stderr)
        print_cli_help()
        return 1
    app.run()
    return 0


def print_cli_help() -> None:
    script = HERE / "ipad_pusher.py"
    print(
        f"""
If the window cannot start, run these in Terminal:

  python3 "{script}" list
  python3 "{script}" apps
  python3 "{script}" check
  python3 "{script}" add --name "New iPad" --address <wifi-address> --dry-run
  python3 "{script}" groups
  python3 "{script}" group --name workshop --device tablet --dry-run
  python3 "{script}" setup-ssh --device tablet --dry-run
  python3 "{script}" push --device tablet --deb "/path/to/app.deb"

Use more --device and --deb flags as needed. Groups from the local fleet file
also work.
Add --whitelist to update the lockdown profile on iPads that already have it.
Add --dry-run to print the plan without connecting.
""".strip()
    )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Push iPad .deb apps from this Mac.")
    sub = parser.add_subparsers(dest="cmd")

    sub.add_parser("gui", help="Open the Mac window")
    gui = sub.add_parser("gui-no-probe", help=argparse.SUPPRESS)

    sub.add_parser("list", help="List iPads from the local fleet file")
    apps = sub.add_parser("apps", help="List built .deb files")
    apps.add_argument("--latest-only", action="store_true")

    check = sub.add_parser("check", help="Show which iPads are reachable")
    check.add_argument("--device", action="append", default=[], help="Device name or group")

    push_p = sub.add_parser("push", help="Install selected debs on selected iPads, one at a time")
    push_p.add_argument("--device", action="append", default=[], required=True)
    push_p.add_argument("--deb", action="append", default=[])
    push_p.add_argument("--whitelist", action="store_true")
    push_p.add_argument("--dry-run", action="store_true")

    add_p = sub.add_parser("add", help="Save a new iPad in the local fleet file")
    add_p.add_argument("--name", required=True, help="Display name")
    add_p.add_argument("--address", required=True, help="Wi-Fi address")
    add_p.add_argument("--kid", action="store_true", help="Also add it to the kids group")
    add_p.add_argument("--setup-ssh", action="store_true", help="Copy the Mac fleet key if the iPad is on")
    add_p.add_argument("--password", default="", help=argparse.SUPPRESS)
    add_p.add_argument("--dry-run", action="store_true")

    ssh_p = sub.add_parser("setup-ssh", help="Copy the Mac fleet key to selected iPads")
    ssh_p.add_argument("--device", action="append", default=[], required=True)
    ssh_p.add_argument("--password", default="", help=argparse.SUPPRESS)
    ssh_p.add_argument("--dry-run", action="store_true")

    sub.add_parser("groups", help="List groups from the local fleet file")
    group_p = sub.add_parser("group", help="Create a group or set its iPads")
    group_p.add_argument("--name", required=True)
    group_p.add_argument("--device", action="append", default=[])
    group_p.add_argument("--create", action="store_true")
    group_p.add_argument("--add", action="store_true", help="Add devices to an existing group")
    group_p.add_argument("--dry-run", action="store_true")

    sub.add_parser("self-test", help="Local checks only; does not contact iPads")
    sub.add_parser("help-cli", help="Print Terminal fallback commands")
    return parser


def main(argv: Optional[list[str]] = None) -> int:
    argv = list(sys.argv[1:] if argv is None else argv)
    if not argv:
        return launch_gui(probe_on_start=True)
    parser = build_parser()
    args = parser.parse_args(argv)

    if args.cmd in (None, "gui"):
        return launch_gui(probe_on_start=True)
    if args.cmd == "gui-no-probe":
        return launch_gui(probe_on_start=False)
    if args.cmd == "help-cli":
        print_cli_help()
        return 0
    if args.cmd == "self-test":
        return cmd_self_test()
    if args.cmd == "apps":
        return cmd_apps(include_older=not args.latest_only)
    if args.cmd == "add":
        return cmd_add(args.name, args.address, args.kid, args.setup_ssh, args.password, args.dry_run)
    if args.cmd == "group":
        return cmd_group(args.name, args.device, args.create, args.add, args.dry_run)

    fleet = load_fleet()
    if args.cmd == "list":
        return cmd_list(fleet)
    if args.cmd == "groups":
        return cmd_groups(fleet)
    if args.cmd == "check":
        return cmd_check(fleet, args.device)
    if args.cmd == "setup-ssh":
        return cmd_setup_ssh(fleet, args.device, args.password, args.dry_run)
    if args.cmd == "push":
        devices = resolve_devices(fleet, args.device)
        debs = resolve_debs(args.deb)
        return push(fleet, devices, debs, args.whitelist, args.dry_run, log_print)
    parser.print_help()
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        sys.exit(130)
