#!/usr/bin/env python3
"""Push built iPad .deb apps from this Mac without an AI session.

Device names and addresses are read at runtime from the local fleet file
(and, if needed, the local Mac README). They are never stored in this tool.
"""
from __future__ import annotations

import argparse
import inspect
import io
import json
import os
import plistlib
import re
import subprocess
import sys
import tarfile
import threading
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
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
    for root in _candidate_ipads_roots():
        fleet = root / "app-creator" / "config" / "fleet.json"
        readme = root / "AI_README_FIRST.md"
        if fleet.is_file() or readme.is_file():
            return root
    return HERE.parent


IPADS_ROOT = discover_ipads_root()
FLEET_JSON = IPADS_ROOT / "app-creator" / "config" / "fleet.json"
LOCAL_README = IPADS_ROOT / "AI_README_FIRST.md"
WHITELIST_PY = IPADS_ROOT / "app-creator" / "scripts" / "whitelist.py"
LOCKDOWN_DIR = IPADS_ROOT / "Apps developed" / "ipad-games" / "lockdown"
PROFILE_PATH = LOCKDOWN_DIR / "kid-ipad.mobileconfig"
PROFILETOOL_BIN = LOCKDOWN_DIR / "profiletool" / "build" / "profiletool"
PROFILE_ID = "local.ipad.lockdown.test"
APPS_ROOT = IPADS_ROOT / "Apps developed"
DEFAULT_SSH_KEY = Path.home() / ".ssh" / "id_rsa"
DEFAULT_SSH_USER = "root"

LogFn = Callable[[str], None]
ProgressFn = Callable[[dict], None]

# First-run guesses only. Real step times replace these as the push proceeds.
DEFAULT_STEP_SECONDS = {
    "whitelist": 3.0,
    "install": 20.0,
    "uicache": 10.0,
    "profile": 12.0,
}
# Safe on this Mac and the home Wi-Fi: several iPads at once, not the whole fleet.
PUSH_CONCURRENCY = 4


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


def address_ending(address: str) -> str:
    """Last part of an iPad address, such as .191. Never returns the full address."""
    text = (address or "").strip()
    if "." not in text:
        return ""
    last = text.rsplit(".", 1)[-1].strip()
    if not last or not last.isdigit():
        return ""
    return "." + last


def device_list_text(label: str, address: str, status: str) -> str:
    ending = address_ending(address)
    if ending:
        return f"{label}  {ending}  —  {status}"
    return f"{label}  —  {status}"


def device_list_suffix(address: str, status: str) -> str:
    ending = address_ending(address)
    if ending:
        return f"  {ending}  —  {status}"
    return f"  —  {status}"


def log_print(message: str) -> None:
    print(message, flush=True)


def split_log_message(message: str) -> list[str]:
    """One display row per physical line. Blank lines are dropped."""
    rows: list[str] = []
    for raw in str(message or "").splitlines():
        line = raw.rstrip()
        if line:
            rows.append(line)
    return rows


@dataclass
class PushStep:
    kind: str
    device_label: str
    app_name: str
    title: str
    device_name: str = ""


def format_duration(seconds: float) -> str:
    total = max(0, int(round(float(seconds))))
    if total < 60:
        return f"{total} sec"
    minutes, sec = divmod(total, 60)
    if minutes < 60:
        if sec == 0:
            return f"{minutes} min"
        return f"{minutes} min {sec} sec"
    hours, minutes = divmod(minutes, 60)
    if minutes == 0:
        return f"{hours} hr"
    return f"{hours} hr {minutes} min"


def plan_push_steps(devices: list[Device], debs: list[DebInfo], whitelist: bool) -> list[PushStep]:
    """Steps this run will actually do. Each iPad keeps its own step order."""
    steps: list[PushStep] = []
    if whitelist and any(deb.bundle_id for deb in debs):
        steps.append(
            PushStep(
                kind="whitelist",
                device_label="This Mac",
                app_name="lockdown whitelist",
                title="Updating Tim's lockdown whitelist",
                device_name="",
            )
        )
    for device in devices:
        for deb in debs:
            app_name = deb.name or deb.path.name
            steps.append(
                PushStep(
                    kind="install",
                    device_label=device.label,
                    app_name=app_name,
                    title=f"Installing {app_name} on {device.label}",
                    device_name=device.name,
                )
            )
        if debs:
            steps.append(
                PushStep(
                    kind="uicache",
                    device_label=device.label,
                    app_name="home screen",
                    title=f"Refreshing the home screen on {device.label}",
                    device_name=device.name,
                )
            )
        if whitelist:
            steps.append(
                PushStep(
                    kind="profile",
                    device_label=device.label,
                    app_name="lockdown profile",
                    title=f"Updating the lockdown profile on {device.label}",
                    device_name=device.name,
                )
            )
    return steps


def parallel_makespan(device_seconds: list[float], concurrency: int) -> float:
    """Time until the last iPad finishes when at most `concurrency` run together."""
    workers = max(1, int(concurrency))
    lanes = [0.0] * workers
    for seconds in sorted((max(0.0, float(item)) for item in device_seconds), reverse=True):
        index = lanes.index(min(lanes))
        lanes[index] += seconds
    return max(lanes) if lanes else 0.0


def reachable_selected(fleet: Fleet, devices: list[Device], log: LogFn) -> list[Device]:
    """Keep selected iPads that answer SSH. Checks run with the same concurrency cap."""
    if not devices:
        return []
    found: dict[str, bool] = {}

    def probe(device: Device) -> tuple[str, bool]:
        return device.name, check_reachable(fleet, device)

    workers = max(1, min(PUSH_CONCURRENCY, len(devices)))
    with ThreadPoolExecutor(max_workers=workers) as pool:
        futures = [pool.submit(probe, device) for device in devices]
        for future in as_completed(futures):
            name, up = future.result()
            found[name] = up
    kept: list[Device] = []
    for device in devices:
        if found.get(device.name):
            kept.append(device)
        else:
            log(f"SKIP {device.label}: offline")
    return kept


class PushEstimate:
    """Progress and remaining time for one push, refined by real step times."""

    def __init__(
        self,
        steps: list[PushStep],
        now: Optional[float] = None,
        concurrency: int = PUSH_CONCURRENCY,
    ) -> None:
        self.steps = list(steps)
        self.total = len(self.steps)
        self.done = 0
        self.running = True
        self.finished = False
        self.ok = True
        self.error = ""
        self.concurrency = max(1, int(concurrency))
        stamp = time.monotonic() if now is None else float(now)
        self.started_at = stamp
        self.finished_at: Optional[float] = None
        self.active: dict[int, float] = {}
        self.completed: set[int] = set()
        self.samples: dict[str, list[float]] = {kind: [] for kind in DEFAULT_STEP_SECONDS}

    def expected_seconds(self, kind: str) -> float:
        samples = list(self.samples.get(kind) or [])
        if not samples:
            return float(DEFAULT_STEP_SECONDS.get(kind, 15.0))
        ordered = sorted(samples)
        mid = len(ordered) // 2
        if len(ordered) % 2:
            return float(ordered[mid])
        return float(ordered[mid - 1] + ordered[mid]) / 2.0

    def start_step(self, index: int, now: Optional[float] = None) -> None:
        stamp = time.monotonic() if now is None else float(now)
        self.active[int(index)] = stamp

    def finish_step(self, index: int, now: Optional[float] = None) -> None:
        stamp = time.monotonic() if now is None else float(now)
        index = int(index)
        started = self.active.pop(index, None)
        if started is not None and index not in self.completed and 0 <= index < self.total:
            duration = max(0.0, stamp - started)
            kind = self.steps[index].kind
            self.samples.setdefault(kind, []).append(duration)
        if 0 <= index < self.total:
            self.completed.add(index)
        self.done = len(self.completed)

    def finish(self, ok: bool = True, error: str = "", now: Optional[float] = None) -> None:
        stamp = time.monotonic() if now is None else float(now)
        for index in list(self.active):
            self.finish_step(index, now=stamp)
        self.done = self.total
        self.completed = set(range(self.total))
        self.running = False
        self.finished = True
        self.finished_at = stamp
        self.ok = bool(ok) and not error
        self.error = error or ""
        self.active.clear()

    def elapsed_seconds(self, now: Optional[float] = None) -> float:
        stamp = time.monotonic() if now is None else float(now)
        end = self.finished_at if self.finished_at is not None else stamp
        return max(0.0, end - self.started_at)

    def _step_leftover(self, index: int, now: float) -> tuple[float, bool]:
        if index in self.completed:
            return 0.0, False
        expected = self.expected_seconds(self.steps[index].kind)
        if index in self.active:
            elapsed = max(0.0, now - self.active[index])
            leftover = expected - elapsed
            if leftover <= 0:
                return 0.0, True
            return leftover, False
        return expected, False

    def remaining_seconds(self, now: Optional[float] = None) -> tuple[float, bool]:
        stamp = time.monotonic() if now is None else float(now)
        if not self.running:
            return 0.0, False
        overdue = False
        serial = 0.0
        by_device: dict[str, float] = {}
        for index, step in enumerate(self.steps):
            leftover, late = self._step_leftover(index, stamp)
            overdue = overdue or late
            if not step.device_name:
                serial += leftover
            else:
                by_device[step.device_name] = by_device.get(step.device_name, 0.0) + leftover
        parallel = parallel_makespan(list(by_device.values()), self.concurrency)
        return max(0.0, serial + parallel), overdue

    def fraction(self, now: Optional[float] = None) -> float:
        if self.total <= 0:
            return 1.0 if self.finished else 0.0
        if self.finished:
            return 1.0
        stamp = time.monotonic() if now is None else float(now)
        value = float(self.done)
        for index in self.active:
            if index in self.completed or not (0 <= index < self.total):
                continue
            expected = self.expected_seconds(self.steps[index].kind)
            elapsed = max(0.0, stamp - self.active[index])
            if expected > 0:
                value += min(0.95, elapsed / expected)
        return max(0.0, min(0.99, value / float(self.total)))

    def snapshot(self, now: Optional[float] = None) -> dict:
        stamp = time.monotonic() if now is None else float(now)
        active_steps = [
            self.steps[index]
            for index in sorted(self.active)
            if 0 <= index < self.total
        ]
        remaining, overdue = self.remaining_seconds(stamp)
        if self.finished:
            took = format_duration(self.elapsed_seconds(stamp))
            if self.error:
                status = f"Push stopped: {self.error}"
                eta = f"Push stopped after {took}."
            elif self.ok:
                status = "Push finished."
                eta = f"Push finished in {took}."
            else:
                status = "Push finished with problems."
                eta = f"Push finished with problems in {took}."
            ipad = "—"
            app = "—"
        elif self.running:
            ipads: list[str] = []
            apps: list[str] = []
            for step in active_steps:
                if step.device_label not in ipads:
                    ipads.append(step.device_label)
                apps.append(f"{step.device_label}: {step.app_name}")
            if active_steps:
                status = (
                    f"Working on {len(ipads)} iPad(s) at once "
                    f"(limit {self.concurrency})"
                )
                ipad = ", ".join(ipads)
                app = "; ".join(apps)
            else:
                status = "Starting push…"
                ipad = "—"
                app = "—"
            if overdue:
                if remaining >= 1:
                    eta = f"Still working… about {format_duration(remaining)} left after the slow step."
                else:
                    eta = "Still working…"
            else:
                eta = f"About {format_duration(max(remaining, 1.0))} left."
        else:
            status = "No push running."
            ipad = "—"
            app = "—"
            eta = ""
            overdue = False
        return {
            "status": status,
            "ipad": ipad,
            "app": app,
            "done": self.done,
            "total": self.total,
            "steps_line": f"{self.done} of {self.total} steps done",
            "eta": eta,
            "fraction": self.fraction(stamp),
            "overdue": bool(overdue) if self.running else False,
            "finished": self.finished,
        }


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


def update_device_address(
    name: str,
    ip: str,
    dry_run: bool = False,
    fleet_path: Optional[Path] = None,
) -> Device:
    """Save a new address for one iPad. Name, groups, and SSH key stay as they are."""
    raw, path = _fleet_raw_for_write(fleet_path)
    devices = raw.get("devices") or {}
    token = (name or "").strip()
    if token not in devices:
        raise ValueError(f"Unknown iPad '{token}'.")
    ip = (ip or "").strip()
    if not valid_ipv4(ip):
        raise ValueError("Enter the iPad Wi-Fi address as four numbers.")
    for existing_name, info in devices.items():
        if existing_name == token:
            continue
        if str(info.get("ip") or "").strip() == ip:
            raise ValueError(f"That address is already saved as {info.get('label') or existing_name}.")
    info = devices[token]
    if not isinstance(info, dict):
        raise ValueError(f"Unknown iPad '{token}'.")
    label = str(info.get("label") or token)
    device = Device(name=token, label=label, ip=ip)
    if dry_run:
        return device
    info["ip"] = ip
    devices[token] = info
    raw["devices"] = devices
    write_fleet_raw(raw, path)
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
        "chmod 600 /var/root/.ssh/authorized_keys && printf 'SETUP-%s\\n' DONE"
    )
    expect_script = r"""
set timeout 25
set password $env(IPAD_ROOT_PASSWORD)
set remote $env(IPAD_REMOTE_CMD)
set ssh_args [split $env(IPAD_SSH_ARGS) "\n"]
spawn {*}$ssh_args $env(IPAD_SSH_TARGET) $remote
expect {
  -re "(?i)are you sure you want to continue connecting" { send "yes\r"; exp_continue }
  -re "(?i)password:" { send "$password\r"; exp_continue }
  "SETUP-DONE" { }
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
    if result.returncode != 0 or "SETUP-DONE" not in output:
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
    elif text:
        for line in text.splitlines():
            log(f"{device.label}: {line}")
    else:
        log(f"OK: profile check finished on {device.label}")


def install_profile_on_device(fleet: Fleet, device: Device, dry_run: bool, log: LogFn) -> bool:
    if not PROFILE_PATH.is_file():
        log(f"FAIL {device.label}: lockdown profile missing at {PROFILE_PATH}")
        return False
    if not PROFILETOOL_BIN.is_file():
        log(f"FAIL {device.label}: profiletool missing at {PROFILETOOL_BIN}")
        return False
    if dry_run:
        log(f"[dry-run] install {PROFILE_PATH.name} on {device.label} using profiletool")
        return True
    try:
        copy_to_device(fleet, PROFILETOOL_BIN, device.ip, "/tmp/profiletool")
        copy_to_device(fleet, PROFILE_PATH, device.ip, "/tmp/kid-ipad.mobileconfig")
        remote = (
            "PLIST=/var/containers/Shared/SystemGroup/systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles/CloudConfigurationDetails.plist; "
            "if [ -f \"$PLIST\" ] && grep -A1 '<key>IsSupervised</key>' \"$PLIST\" | grep -q '<false/>'; then "
            "cp \"$PLIST\" \"$PLIST.bak\"; "
            "killall -9 profiled >/dev/null 2>&1 || true; "
            "sed -e '/<key>IsSupervised<\\/key>/{N;s/<false\\/>/<true\\/>/;}' \"$PLIST\" > \"$PLIST.tmp\" && mv \"$PLIST.tmp\" \"$PLIST\"; "
            "sleep 1; "
            "echo 'SUPERVISED: flipped IsSupervised to true'; "
            "fi; "
            "chmod 755 /tmp/profiletool && "
            "/tmp/profiletool remove " + PROFILE_ID + " >/dev/null 2>&1 || true; "
            "/tmp/profiletool install /tmp/kid-ipad.mobileconfig; "
            "rc=$?; rm -f /tmp/profiletool /tmp/kid-ipad.mobileconfig; "
            "killall -9 SpringBoard </dev/null >/dev/null 2>&1 || true; exit $rc"
        )
        result = ssh_run(fleet, device.ip, remote, timeout=60)
    except Exception as exc:
        log(f"SKIP {device.label}: {exc}")
        return False
    text = ((result.stdout or "") + (result.stderr or "")).strip()
    if result.returncode != 0:
        log(f"FAIL {device.label} {PROFILE_PATH.name}: {text or 'profiletool failed'}")
        return False
    log(f"OK: installed {PROFILE_PATH.name} on {device.label}")
    if text:
        for line in text.splitlines():
            log(f"{device.label}: {line}")
    return True


def is_lockdown_profile(item: DebInfo) -> bool:
    return item.path.suffix.lower() == ".mobileconfig"


def lockdown_profile_item() -> Optional[DebInfo]:
    if not PROFILE_PATH.is_file():
        return None
    return DebInfo(
        path=PROFILE_PATH.resolve(),
        package=PROFILE_ID,
        name="Kid iPad Lockdown (Tim's profile)",
        version="",
        bundle_id="",
        mtime=PROFILE_PATH.stat().st_mtime,
    )


def uicache_as_mobile(fleet: Fleet, device: Device, dry_run: bool, log: LogFn) -> None:
    remote = (
        "rm -rf /var/mobile/Library/Caches/com.apple.IconsCache; "
        "su mobile -c /usr/bin/uicache </dev/null >/dev/null 2>&1 || true; "
        "killall -9 SpringBoard </dev/null >/dev/null 2>&1 || true"
    )
    if dry_run:
        log(f"[dry-run] ssh {device.label}: {remote}")
        return
    result = ssh_run(fleet, device.ip, remote, timeout=90)
    if result.returncode != 0:
        log(f"WARN: uicache + respring failed on {device.label}")
    else:
        log(f"OK: cleared icon cache, ran uicache as mobile, and resprung {device.label}")


def install_deb_on_device(
    fleet: Fleet, device: Device, deb: DebInfo, dry_run: bool, log: LogFn
) -> bool:
    if is_lockdown_profile(deb):
        return install_profile_on_device(fleet, device, dry_run, log)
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
        for line in text.splitlines():
            log(f"{device.label}: {line}")
    return True


def push(
    fleet: Fleet,
    devices: list[Device],
    debs: list[DebInfo],
    whitelist: bool,
    dry_run: bool,
    log: LogFn,
    progress: Optional[ProgressFn] = None,
) -> int:
    if not fleet.ssh_key.is_file():
        raise SystemExit(f"ERROR: SSH key not found: {fleet.ssh_key}")
    if not debs and not whitelist:
        raise SystemExit("ERROR: Pick at least one .deb, or use --whitelist.")

    planned = plan_push_steps(devices, debs, whitelist)
    log_lock = threading.Lock()

    def safe_log(message: str) -> None:
        with log_lock:
            log(message)

    def run_step(index: int, action):
        step = planned[index] if 0 <= index < len(planned) else None
        started = time.monotonic()
        if progress is not None and step is not None:
            progress({"event": "start", "index": index, "total": len(planned), "step": step})
        try:
            return action()
        finally:
            if progress is not None and step is not None:
                progress(
                    {
                        "event": "done",
                        "index": index,
                        "total": len(planned),
                        "step": step,
                        "seconds": time.monotonic() - started,
                    }
                )

    step_indexes: dict[str, list[int]] = {}
    whitelist_index: Optional[int] = None
    for index, step in enumerate(planned):
        if step.kind == "whitelist":
            whitelist_index = index
        elif step.device_name:
            step_indexes.setdefault(step.device_name, []).append(index)

    if whitelist:
        bundle_ids = [d.bundle_id for d in debs if d.bundle_id]
        if dry_run:
            for bid in bundle_ids:
                safe_log(f"[dry-run] whitelist add {bid}")
        elif bundle_ids and whitelist_index is not None:
            run_step(whitelist_index, lambda: add_whitelist_ids(bundle_ids, safe_log))

    failures = 0
    workers = max(1, min(PUSH_CONCURRENCY, len(devices) or 1))
    if dry_run:
        safe_log(f"[dry-run] Deploying to {len(devices)} iPad(s), up to {PUSH_CONCURRENCY} at a time.")
    else:
        safe_log(
            f"Deploying to {len(devices)} reachable iPad(s), up to {PUSH_CONCURRENCY} at a time."
        )

    def push_one(device: Device) -> bool:
        safe_log(f"=== {device.label} ({device.name}) ===")
        device_ok = True
        indexes = list(step_indexes.get(device.name) or [])
        cursor = 0

        def next_index() -> int:
            nonlocal cursor
            index = indexes[cursor]
            cursor += 1
            return index

        for deb in debs:
            installed = run_step(
                next_index(),
                lambda device=device, deb=deb: install_deb_on_device(
                    fleet, device, deb, dry_run, safe_log
                ),
            )
            if not installed:
                device_ok = False
        if debs:
            run_step(
                next_index(),
                lambda device=device: uicache_as_mobile(fleet, device, dry_run, safe_log),
            )
        if whitelist:
            run_step(
                next_index(),
                lambda device=device: maybe_push_profile(fleet, device, dry_run, safe_log),
            )
        return device_ok

    if devices:
        with ThreadPoolExecutor(max_workers=workers) as pool:
            futures = {pool.submit(push_one, device): device for device in devices}
            for future in as_completed(futures):
                device = futures[future]
                try:
                    if not future.result():
                        failures += 1
                except Exception as exc:
                    safe_log(f"SKIP {device.label}: {exc}")
                    failures += 1
    if failures:
        safe_log(f"Finished with {failures} iPad(s) skipped or failed.")
        return 1
    safe_log("Finished.")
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
    sample_devices = [
        Device("alpha", "Alpha iPad", ".".join(["10", "0", "0", "8"])),
        Device("beta", "Beta iPad", ".".join(["10", "0", "0", "9"])),
    ]
    sample_debs = [
        DebInfo(Path("/tmp/one.deb"), "one", "One", "1.0", "one.app", 0.0),
        DebInfo(Path("/tmp/two.deb"), "two", "Two", "1.0", "two.app", 0.0),
    ]
    plain_steps = plan_push_steps(sample_devices, sample_debs, False)
    if len(plain_steps) != 6 or [step.kind for step in plain_steps].count("install") != 4:
        print("FAIL: push step plan did not count installs plus home-screen refresh")
        return 1
    white_steps = plan_push_steps(sample_devices, sample_debs, True)
    if len(white_steps) != 9 or white_steps[0].kind != "whitelist":
        print("FAIL: whitelist push step plan missed the extra post-install steps")
        return 1
    only_profile = plan_push_steps(sample_devices, [], True)
    if len(only_profile) != 2 or any(step.kind != "profile" for step in only_profile):
        print("FAIL: whitelist-only plan should be one profile step per iPad")
        return 1
    estimate = PushEstimate(plain_steps, now=1000.0)
    estimate.start_step(0, now=1000.0)
    start_snap = estimate.snapshot(now=1004.0)
    if start_snap["ipad"] != "Alpha iPad" or start_snap["app"] != "Alpha iPad: One" or start_snap["done"] != 0:
        print("FAIL: progress snapshot did not name the current iPad and app")
        return 1
    if start_snap["overdue"] or "left" not in start_snap["eta"]:
        print("FAIL: starting estimate should show time remaining")
        return 1
    overdue_snap = estimate.snapshot(now=1040.0)
    remaining, overdue = estimate.remaining_seconds(now=1040.0)
    if not overdue or remaining < 0 or "Still working" not in overdue_snap["eta"]:
        print("FAIL: a slow step should say it is still working, not a negative time")
        return 1
    estimate.finish_step(0, now=1025.0)
    if abs(estimate.expected_seconds("install") - 25.0) > 0.01:
        print("FAIL: estimate did not update from the real install time")
        return 1
    later = PushEstimate(plain_steps, now=2000.0)
    later.start_step(0, now=2000.0)
    later.finish_step(0, now=2010.0)
    later.start_step(1, now=2010.0)
    later.finish_step(1, now=2030.0)
    if abs(later.expected_seconds("install") - 15.0) > 0.01:
        print("FAIL: later installs should use the median of real step times")
        return 1
    parallel = PushEstimate(plain_steps, now=3000.0, concurrency=4)
    parallel.start_step(0, now=3000.0)
    parallel.start_step(3, now=3000.0)
    both = parallel.snapshot(now=3004.0)
    if "Alpha iPad" not in both["ipad"] or "Beta iPad" not in both["ipad"]:
        print("FAIL: progress snapshot did not list every iPad in flight")
        return 1
    if "One" not in both["app"] or "limit 4" not in both["status"]:
        print("FAIL: progress snapshot did not list the apps in flight and the concurrency cap")
        return 1
    serial_guess = 2 * (2 * DEFAULT_STEP_SECONDS["install"] + DEFAULT_STEP_SECONDS["uicache"])
    parallel_left, _late = parallel.remaining_seconds(now=3000.0)
    if parallel_left >= serial_guess - 1 or parallel_left < DEFAULT_STEP_SECONDS["install"]:
        print("FAIL: remaining time should follow parallel iPad work, not a serial sum")
        return 1
    six_devices = [
        Device(f"pad{i}", f"Pad {i}", ".".join(["10", "0", "0", str(20 + i)]))
        for i in range(6)
    ]
    six_steps = plan_push_steps(six_devices, sample_debs[:1], False)
    six = PushEstimate(six_steps, now=4000.0, concurrency=4)
    six_left, _six_late = six.remaining_seconds(now=4000.0)
    one_chain = DEFAULT_STEP_SECONDS["install"] + DEFAULT_STEP_SECONDS["uicache"]
    serial_six = 6 * one_chain
    if six_left >= serial_six - 1 or six_left <= one_chain:
        print("FAIL: six iPads with a cap of 4 should take more than one iPad and less than a serial sum")
        return 1
    if PUSH_CONCURRENCY != 4:
        print("FAIL: concurrency cap should stay at 4")
        return 1
    estimate.finish(ok=True, now=1100.0)
    done_snap = estimate.snapshot(now=1100.0)
    if not done_snap["finished"] or done_snap["done"] != done_snap["total"] or "finished in" not in done_snap["eta"]:
        print("FAIL: finished push should report that it is done and how long it took")
        return 1
    split = split_log_message("Preparing to unpack\nUnpacking app\n\nSetting up app")
    if split != ["Preparing to unpack", "Unpacking app", "Setting up app"]:
        print("FAIL: log splitter did not keep each line separate")
        return 1
    sample_address = ".".join(["10", "0", "0", "191"])
    if address_ending(sample_address) != ".191":
        print("FAIL: device list should show only the last part of the address")
        return 1
    row = device_list_text("Sample iPad 1", sample_address, "reachable")
    if sample_address in row or ".191" not in row or "reachable" not in row:
        print("FAIL: device row should keep the name, address ending, and status")
        return 1
    before = json.loads(tmp_fleet.read_text(encoding="utf-8"))
    before_groups = json.loads(json.dumps(before.get("groups") or {}))
    before_key = before.get("ssh_key")
    before_label = before["devices"]["sample"]["label"]
    updated = update_device_address("sample", ".".join(["10", "0", "0", "44"]), fleet_path=tmp_fleet)
    after = json.loads(tmp_fleet.read_text(encoding="utf-8"))
    if updated.label != before_label or after["devices"]["sample"].get("label") != before_label:
        print("FAIL: changing an address changed the iPad name")
        return 1
    if after["devices"]["sample"].get("ip") != ".".join(["10", "0", "0", "44"]):
        print("FAIL: new address was not saved in the test fleet file")
        return 1
    if after.get("groups") != before_groups or after.get("ssh_key") != before_key:
        print("FAIL: changing an address changed groups or the SSH key")
        return 1
    if address_ending(after["devices"]["sample"]["ip"]) != ".44":
        print("FAIL: saved address ending did not update")
        return 1
    dry_address = update_device_address(
        "sample",
        ".".join(["10", "0", "0", "45"]),
        dry_run=True,
        fleet_path=tmp_fleet,
    )
    after_dry_address = json.loads(tmp_fleet.read_text(encoding="utf-8"))
    if not dry_address.ip.endswith(".45") or after_dry_address["devices"]["sample"].get("ip") != ".".join(["10", "0", "0", "44"]):
        print("FAIL: dry-run address change wrote the test fleet file")
        return 1
    print("OK: address change kept the name, groups, and SSH key in a temporary fleet file")
    print("OK: push progress estimate and log line split used local checks only")
    setup_src = inspect.getsource(install_pubkey_with_password)
    if "spawn ssh {*}$ssh_args" in setup_src or "spawn {*}$ssh_args" not in setup_src:
        print("FAIL: SSH setup must spawn the fleet ssh command once")
        return 1
    if "SETUP-DONE" not in setup_src or "echo KEY_OK" in setup_src:
        print("FAIL: SSH setup success token must not appear in the spawned command")
        return 1
    print("OK: SSH setup spawn uses the fleet ssh command once")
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
    def __init__(self, probe_on_start: bool = False) -> None:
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
        self.deb_checks: dict[str, tk.Checkbutton] = {}
        self.deb_labels: dict[str, str] = {}
        self.device_labels: dict[str, str] = {}
        self._label_font = None
        self.reach_state: dict[str, str] = {}
        self.log_lines: list[str] = []
        self._log_row_height = 22
        self.busy = False
        self.probe_on_start = probe_on_start
        self._push_estimate: Optional[PushEstimate] = None
        self._progress_tick_id = None
        self._progress_fraction = 0.0
        self._progress_full: dict[str, str] = {}

        self.root = tk.Tk()
        self.root.title("iPad App Pusher")
        self.root.geometry("1040x920")
        self.root.minsize(900, 740)
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(1, weight=1)
        self.root.rowconfigure(6, weight=0, minsize=168)

        header = tk.Frame(self.root)
        header.grid(row=0, column=0, sticky="ew", padx=10, pady=(10, 4))
        self._heading(header, "iPad App Pusher").pack(anchor="w")
        self._heading(header, "Pick iPads or a group, pick built .deb files, then Push. Up to 4 reachable iPads install at a time.").pack(anchor="w")

        body = tk.Frame(self.root)
        body.grid(row=1, column=0, sticky="nsew", padx=10, pady=(0, 8))
        body.columnconfigure(0, weight=1)
        body.columnconfigure(1, weight=1)
        body.rowconfigure(1, weight=1)

        left_bar = tk.Frame(body)
        left_bar.grid(row=0, column=0, sticky="ew", padx=(0, 8))
        self._heading(left_bar, "iPads").pack(side="left")
        tk.Button(left_bar, text="Add iPad…", command=self.open_add_ipad).pack(side="right")
        tk.Button(left_bar, text="Change address…", command=self.change_address).pack(side="right", padx=6)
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
            wraplength=0,
        ).pack(side="right")

        self.device_frame = self._scroll_frame(body, 1, 0, padx=(0, 8), on_width=self._fit_device_labels)
        self.deb_frame = self._scroll_frame(body, 1, 1, on_width=self._fit_deb_labels)

        group_bar = tk.Frame(self.root)
        group_bar.grid(row=2, column=0, sticky="ew", padx=10, pady=(0, 4))
        self._heading(group_bar, "Groups").pack(side="left")
        tk.Button(group_bar, text="New group…", command=self.create_group).pack(side="left", padx=6)
        tk.Button(group_bar, text="Edit group…", command=self.edit_group).pack(side="left")
        tk.Button(group_bar, text="Add selected to group…", command=self.add_selected_to_group).pack(side="left", padx=6)
        self.group_frame = tk.Frame(self.root)
        self.group_frame.grid(row=3, column=0, sticky="ew", padx=10, pady=(0, 6))

        actions = tk.Frame(self.root)
        actions.grid(row=4, column=0, sticky="ew", padx=10, pady=(0, 8))
        tk.Button(actions, text="Select reachable", command=self.select_reachable).pack(side="left")
        tk.Button(actions, text="Clear iPads", command=self.clear_devices).pack(side="left", padx=6)
        tk.Button(actions, text="Set up SSH", command=self.setup_selected_ssh).pack(side="left", padx=6)
        tk.Button(actions, text="Add other .deb…", command=self.add_deb).pack(side="left", padx=6)
        self.whitelist_var = tk.BooleanVar(value=False)
        tk.Checkbutton(
            actions,
            text="Also update Tim's lockdown whitelist",
            variable=self.whitelist_var,
            wraplength=0,
        ).pack(side="left", padx=10)
        tk.Button(actions, text="Push", command=self.start_push).pack(side="right")

        # Progress and log each have their own grid row, below the button row.
        self.progress_frame = tk.Frame(self.root)
        self.progress_frame.grid(row=5, column=0, sticky="ew", padx=10, pady=(0, 8))
        self._heading(self.progress_frame, "Push progress").pack(anchor="w")
        self.progress_status = self._heading(self.progress_frame, "No push running.")
        self.progress_status.pack(anchor="w")
        self.progress_ipad = self._heading(self.progress_frame, "iPads in flight: —")
        self.progress_ipad.pack(anchor="w")
        self.progress_app = self._heading(self.progress_frame, "Apps in flight: —")
        self.progress_app.pack(anchor="w")
        self.progress_steps = self._heading(self.progress_frame, "Steps: —")
        self.progress_steps.pack(anchor="w")
        self.progress_bar = self.tk.Canvas(
            self.progress_frame,
            height=16,
            highlightthickness=1,
            borderwidth=0,
            background="#d9d9d9",
        )
        self.progress_bar.pack(fill="x", pady=(2, 2))
        self.progress_bar.bind("<Configure>", lambda _e: self._draw_progress_bar())
        self.progress_eta = self._heading(self.progress_frame, "Time left: —")
        self.progress_eta.pack(anchor="w")

        self.log_frame = tk.Frame(self.root)
        self.log_frame.grid(row=6, column=0, sticky="nsew", padx=10, pady=(0, 10))
        self.log_frame.columnconfigure(0, weight=1)
        self.log_frame.rowconfigure(1, weight=1)
        self._heading(self.log_frame, "Log").grid(row=0, column=0, sticky="w")
        log_wrap = tk.Frame(self.log_frame)
        log_wrap.grid(row=1, column=0, sticky="nsew")
        log_wrap.columnconfigure(0, weight=1)
        log_wrap.rowconfigure(0, weight=1)
        # Draw log lines on the canvas itself. Tk 8.5 does not clip a
        # Checkbutton placed inside a canvas, so a partly scrolled row paints
        # on top of itself. Canvas text is clipped to the log area.
        log_bg, log_fg = self._log_colors()
        self.log_canvas = tk.Canvas(
            log_wrap,
            height=140,
            highlightthickness=1,
            borderwidth=0,
            background=log_bg,
        )
        self._log_fg = log_fg
        log_scroll = tk.Scrollbar(log_wrap, orient="vertical", command=self.log_canvas.yview)
        self.log_canvas.configure(yscrollcommand=log_scroll.set)
        self.log_canvas.grid(row=0, column=0, sticky="nsew")
        log_scroll.grid(row=0, column=1, sticky="ns")
        self._log_canvas_state = {"width": None, "region": None}

        def _sync_log_width(event) -> None:
            width = int(event.width)
            if width < 40 or self._log_canvas_state["width"] == width:
                return
            self._log_canvas_state["width"] = width
            self._redraw_log(scroll_to_end=False)
            self._fit_progress_labels(width)

        def _log_wheel(event) -> None:
            delta = -1 if event.delta > 0 else 1
            self.log_canvas.yview_scroll(delta, "units")

        self.log_canvas.bind("<Configure>", _sync_log_width)
        self.log_canvas.bind("<Enter>", lambda _e: self.log_canvas.bind_all("<MouseWheel>", _log_wheel))
        self.log_canvas.bind("<Leave>", lambda _e: self.log_canvas.unbind_all("<MouseWheel>"))

        self.reload_devices()
        self.reload_groups()
        self.reload_debs()
        self.write_log(f"Loaded {len(self.fleet.devices)} iPad(s) from local fleet file.")
        self.write_log(f"Loaded {len(self.fleet.groups)} group(s) from local fleet file.")
        self.write_log("SSH key: " + str(self.fleet.ssh_key))
        self.write_log("Click Refresh reachability when you want to check which iPads are on.")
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
        # wraplength 0 keeps each heading on one row so it cannot paint over the next.
        return self.tk.Checkbutton(parent, text=text, state="disabled", wraplength=0, anchor="w", justify="left")

    def _scroll_frame(self, parent, row: int, column: int, padx=(0, 0), on_width=None):
        wrap = self.tk.Frame(parent)
        wrap.grid(row=row, column=column, sticky="nsew", padx=padx)
        wrap.columnconfigure(0, weight=1)
        wrap.rowconfigure(0, weight=1)
        # A modest requested height keeps the list canvas from asking for every
        # row at once, which would push the button row and log onto each other.
        canvas = self.tk.Canvas(wrap, height=260, highlightthickness=0, borderwidth=0)
        inner = self.tk.Frame(canvas)
        window_id = canvas.create_window((0, 0), window=inner, anchor="nw")
        scroll = self.tk.Scrollbar(wrap, orient="vertical", command=canvas.yview)
        canvas.configure(yscrollcommand=scroll.set)
        state = {"width": None, "region": None}

        def _sync_scroll(_event=None) -> None:
            region = canvas.bbox("all") or (0, 0, 0, 0)
            if state["region"] == region:
                return
            state["region"] = region
            canvas.configure(scrollregion=region)

        def _sync_width(event) -> None:
            # Ignore the first tiny Configure events. Forcing width 1 squeezed
            # long Checkbutton labels and could wrap them onto the next row.
            width = int(event.width)
            if width < 40 or state["width"] == width:
                return
            state["width"] = width
            canvas.itemconfigure(window_id, width=width)
            if on_width is not None:
                on_width(width)

        def _wheel(event) -> None:
            delta = -1 if event.delta > 0 else 1
            canvas.yview_scroll(delta, "units")

        inner.bind("<Configure>", _sync_scroll)
        canvas.bind("<Configure>", _sync_width)
        canvas.bind("<Enter>", lambda _e: canvas.bind_all("<MouseWheel>", _wheel))
        canvas.bind("<Leave>", lambda _e: canvas.unbind_all("<MouseWheel>"))
        canvas.grid(row=0, column=0, sticky="nsew")
        scroll.grid(row=0, column=1, sticky="ns")
        return inner

    def _ui_font(self):
        if self._label_font is None:
            import tkinter.font as tkfont

            self._label_font = tkfont.nametofont("TkDefaultFont")
        return self._label_font

    def _fit_text(self, text: str, max_px: int) -> str:
        font = self._ui_font()
        if max_px <= 12 or font.measure(text) <= max_px:
            return text
        ellipsis = "…"
        if font.measure(ellipsis) >= max_px:
            return ellipsis
        lo = 0
        hi = len(text)
        while lo < hi:
            mid = (lo + hi + 1) // 2
            if font.measure(text[:mid] + ellipsis) <= max_px:
                lo = mid
            else:
                hi = mid - 1
        return (text[:lo] + ellipsis) if lo < len(text) else text

    def _deb_label(self, deb: DebInfo) -> str:
        ver = f" {deb.version}" if deb.version else ""
        return f"{deb.name}{ver}  —  {deb.path.name}"

    def _fit_deb_labels(self, width: int = 0) -> None:
        avail = int(width or self.deb_frame.winfo_width() or 0) - 36
        if avail < 40:
            return
        for key, check in self.deb_checks.items():
            full = self.deb_labels.get(key) or ""
            fitted = self._fit_text(full, avail)
            if check.cget("text") != fitted:
                check.configure(text=fitted)

    def _fit_device_row(self, device: Device, status: str, max_px: int) -> str:
        full = device_list_text(device.label, device.ip, status)
        font = self._ui_font()
        if max_px < 40 or font.measure(full) <= max_px:
            return full
        suffix = device_list_suffix(device.ip, status)
        suffix_px = font.measure(suffix)
        if suffix_px >= max_px:
            return self._fit_text(full, max_px)
        name = self._fit_text(device.label, max_px - suffix_px)
        return name + suffix

    def _fit_device_labels(self, width: int = 0) -> None:
        avail = int(width or self.device_frame.winfo_width() or 0) - 36
        if avail < 40:
            return
        by_name = {device.name: device for device in self.fleet.devices}
        for name, check in self.device_checks.items():
            device = by_name.get(name)
            status = self.reach_state.get(name, "not checked")
            if device is None:
                fitted = self._fit_text(self.device_labels.get(name) or "", avail)
            else:
                fitted = self._fit_device_row(device, status, avail)
            if check.cget("text") != fitted:
                check.configure(text=fitted)

    def _log_colors(self) -> tuple[str, str]:
        dark = False
        try:
            result = subprocess.run(
                ["defaults", "read", "-g", "AppleInterfaceStyle"],
                stdin=subprocess.DEVNULL,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
            )
            dark = "dark" in (result.stdout or "").strip().lower()
        except Exception:
            dark = False
        if dark:
            return "#1e1e1e", "#f2f2f2"
        return "#ffffff", "#000000"

    def _log_draw_width(self) -> int:
        for candidate in (
            self.log_canvas.winfo_width(),
            self.log_frame.winfo_width(),
            self.root.winfo_width() - 40,
        ):
            width = int(candidate or 0)
            if width >= 40:
                return width
        return 800

    def _redraw_log(self, scroll_to_end: bool = True) -> None:
        canvas = self.log_canvas
        top = canvas.yview()[0] if canvas.yview() else 0.0
        canvas.delete("logline")
        width = self._log_draw_width()
        avail = width - 16
        row_h = self._log_row_height
        font = self._ui_font()
        for index, line in enumerate(self.log_lines):
            shown = self._fit_text(line, avail) if avail >= 40 else line
            y = index * row_h + row_h // 2
            canvas.create_text(
                6,
                y,
                text=shown,
                anchor="w",
                fill=self._log_fg,
                font=font,
                tags="logline",
            )
        height = max(len(self.log_lines) * row_h, int(canvas.winfo_height() or 0), row_h)
        region = (0, 0, width, height)
        self._log_canvas_state["region"] = region
        canvas.configure(scrollregion=region)
        if scroll_to_end:
            canvas.yview_moveto(1.0)
        else:
            canvas.yview_moveto(top)

    def _fit_progress_labels(self, width: int = 0) -> None:
        avail = int(width or self.progress_frame.winfo_width() or 0) - 12
        if avail < 40:
            return
        for key, widget in (
            ("status", self.progress_status),
            ("ipad", self.progress_ipad),
            ("app", self.progress_app),
            ("steps", self.progress_steps),
            ("eta", self.progress_eta),
        ):
            full = self._progress_full.get(key) or widget.cget("text")
            fitted = self._fit_text(full, avail)
            if widget.cget("text") != fitted:
                widget.configure(text=fitted)

    def _set_progress_line(self, key: str, widget, text: str) -> None:
        self._progress_full[key] = text
        avail = int(self.progress_frame.winfo_width() or 0) - 12
        shown = self._fit_text(text, avail) if avail >= 40 else text
        if widget.cget("text") != shown:
            widget.configure(text=shown)

    def write_log(self, message: str) -> None:
        added = False
        for line in split_log_message(message):
            self.log_lines.append(line)
            added = True
        if not added:
            return
        self.log_lines = self.log_lines[-200:]
        self._redraw_log(scroll_to_end=True)

    def _device_text(self, device: Device) -> str:
        status = self.reach_state.get(device.name, "not checked")
        return device_list_text(device.label, device.ip, status)

    def _refresh_device_row(self, device: Device) -> None:
        full = self._device_text(device)
        self.device_labels[device.name] = full
        check = self.device_checks.get(device.name)
        if check is None:
            return
        avail = int(self.device_frame.winfo_width() or 0) - 36
        status = self.reach_state.get(device.name, "not checked")
        shown = self._fit_device_row(device, status, avail) if avail >= 40 else full
        if check.cget("text") != shown:
            check.configure(text=shown)

    def reload_devices(self) -> None:
        selected = {
            name
            for name, var in self.device_vars.items()
            if var.get()
        }
        for child in self.device_frame.winfo_children():
            child.destroy()
        self.device_vars.clear()
        self.device_checks.clear()
        self.device_labels.clear()
        if not self.fleet.devices:
            self._heading(self.device_frame, "No iPads found in the local fleet file.").pack(anchor="w")
            return
        for device in self.fleet.devices:
            var = self.tk.BooleanVar(value=device.name in selected)
            self.device_vars[device.name] = var
            self.reach_state.setdefault(device.name, "not checked")
            full = self._device_text(device)
            self.device_labels[device.name] = full
            # wraplength 0 keeps the name, address ending, and status on one row.
            check = self.tk.Checkbutton(
                self.device_frame,
                text=full,
                variable=var,
                anchor="w",
                justify="left",
                wraplength=0,
            )
            check.pack(fill="x", anchor="w", pady=1)
            self.device_checks[device.name] = check
        self._fit_device_labels()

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
        known = list_debs(True)
        known_paths = {d.path.as_posix() for d in known}
        extras = [info for path, info in self.deb_infos.items() if path not in known_paths]
        for child in self.deb_frame.winfo_children():
            child.destroy()
        self.deb_vars.clear()
        self.deb_infos.clear()
        self.deb_checks.clear()
        self.deb_labels.clear()
        if self.show_older.get():
            debs = list(known)
        else:
            newest: dict[str, DebInfo] = {}
            for info in known:
                key = info.bundle_id or info.package or info.path.name
                if key not in newest:
                    newest[key] = info
            debs = sorted(newest.values(), key=lambda d: d.name.lower())
        debs.extend(extras)
        lockdown = lockdown_profile_item()
        if lockdown is not None and lockdown.path.as_posix() not in {d.path.as_posix() for d in debs}:
            debs.append(lockdown)
        if not debs:
            self._heading(self.deb_frame, "No .deb files found under Apps developed.").pack(anchor="w")
            return
        for deb in debs:
            key = deb.path.as_posix()
            var = self.tk.BooleanVar(value=key in selected)
            self.deb_vars[key] = var
            self.deb_infos[key] = deb
            label = self._deb_label(deb)
            self.deb_labels[key] = label
            # Classic Checkbutton draws in Dark Mode on Tk 8.5.9. wraplength 0
            # keeps the filename on one line so rows cannot paint over each other.
            check = self.tk.Checkbutton(
                self.deb_frame,
                text=label,
                variable=var,
                anchor="w",
                justify="left",
                wraplength=0,
            )
            check.pack(fill="x", anchor="w", pady=1)
            self.deb_checks[key] = check
        self._fit_deb_labels()

    def refresh_reachability(self) -> None:
        if self.busy:
            return
        self.busy = True
        for device in self.fleet.devices:
            self.reach_state[device.name] = "checking…"
            self._refresh_device_row(device)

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
            device = by_name.get(name)
            if device is not None:
                self._refresh_device_row(device)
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

    def change_address(self) -> None:
        if self.busy:
            self.messagebox.showinfo("Busy", "Wait for the current job to finish.")
            return
        selected = self.selected_devices()
        if len(selected) != 1:
            self.messagebox.showwarning("Change address", "Check one iPad, then click Change address.")
            return
        device = selected[0]
        value = self.mac_dialog(f"New Wi-Fi address for {device.label}", device.ip)
        if value is None:
            return
        try:
            updated = update_device_address(device.name, value)
        except Exception as exc:
            self.messagebox.showerror("Change address", str(exc))
            return
        self.fleet = load_fleet()
        self.reach_state[updated.name] = "not checked"
        self.reload_devices()
        ending = address_ending(updated.ip)
        shown = f"{updated.label}  {ending}" if ending else updated.label
        self.write_log(f"Saved a new address for {shown}. Name, groups, and SSH key were kept.")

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
            suffix = address_ending(device.ip)
            cb_text = f"{device.label}  {suffix}" if suffix else device.label
            self.tk.Checkbutton(box, text=cb_text, variable=var, anchor="w").pack(fill="x", anchor="w")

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
                self.root.after(0, self._ssh_setup_done)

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

    def _draw_progress_bar(self) -> None:
        canvas = getattr(self, "progress_bar", None)
        if canvas is None:
            return
        canvas.delete("all")
        width = max(int(canvas.winfo_width() or 0), 2)
        height = max(int(canvas.winfo_height() or 0), 2)
        canvas.create_rectangle(0, 0, width, height, fill="#d9d9d9", outline="")
        fill_w = int(width * max(0.0, min(1.0, self._progress_fraction)))
        if fill_w > 0:
            canvas.create_rectangle(0, 0, fill_w, height, fill="#2e7d32", outline="")

    def _render_idle_progress(self) -> None:
        self._progress_fraction = 0.0
        self._set_progress_line("status", self.progress_status, "No push running.")
        self._set_progress_line("ipad", self.progress_ipad, "iPads in flight: —")
        self._set_progress_line("app", self.progress_app, "Apps in flight: —")
        self._set_progress_line("steps", self.progress_steps, "Steps: —")
        self._set_progress_line("eta", self.progress_eta, "Time left: —")
        self._draw_progress_bar()

    def _render_push_progress(self) -> None:
        estimate = self._push_estimate
        if estimate is None:
            self._render_idle_progress()
            return
        snap = estimate.snapshot()
        self._progress_fraction = float(snap.get("fraction") or 0.0)
        self._set_progress_line("status", self.progress_status, str(snap.get("status") or ""))
        self._set_progress_line("ipad", self.progress_ipad, f"iPads in flight: {snap.get('ipad') or '—'}")
        self._set_progress_line("app", self.progress_app, f"Apps in flight: {snap.get('app') or '—'}")
        self._set_progress_line("steps", self.progress_steps, f"Steps: {snap.get('steps_line') or '—'}")
        eta = str(snap.get("eta") or "—")
        if snap.get("finished"):
            self._set_progress_line("eta", self.progress_eta, eta)
        else:
            self._set_progress_line("eta", self.progress_eta, "Time left: " + eta)
        self._draw_progress_bar()

    def _start_progress_tick(self) -> None:
        self._stop_progress_tick()
        self._progress_tick()

    def _stop_progress_tick(self) -> None:
        tick_id = self._progress_tick_id
        self._progress_tick_id = None
        if tick_id is not None:
            try:
                self.root.after_cancel(tick_id)
            except Exception:
                pass

    def _progress_tick(self) -> None:
        estimate = self._push_estimate
        if estimate is None or not estimate.running:
            self._progress_tick_id = None
            return
        self._render_push_progress()
        self._progress_tick_id = self.root.after(500, self._progress_tick)

    def _apply_push_event(self, event: dict) -> None:
        estimate = self._push_estimate
        if estimate is None:
            return
        kind = event.get("event")
        index = int(event.get("index") or 0)
        if kind == "start":
            estimate.start_step(index)
        elif kind == "done":
            estimate.finish_step(index)
        self._render_push_progress()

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
        if not self.messagebox.askyesno(
            "Push",
            f"Install on reachable iPads only, up to {PUSH_CONCURRENCY} at a time:\n{names}\n\nApps:\n{apps}",
        ):
            return
        self.busy = True
        self._push_estimate = None
        self._set_progress_line("status", self.progress_status, "Checking which selected iPads are reachable…")
        self._set_progress_line("ipad", self.progress_ipad, "iPads in flight: —")
        self._set_progress_line("app", self.progress_app, "Apps in flight: —")
        self._set_progress_line("steps", self.progress_steps, "Steps: —")
        self._set_progress_line("eta", self.progress_eta, "Time left: —")
        self.write_log("Checking which selected iPads are reachable…")

        def work() -> None:
            outcome = {"code": 1, "error": ""}

            def ui_log(message: str) -> None:
                self.root.after(0, lambda m=message: self.write_log(m))

            def ui_progress(event: dict) -> None:
                copied = dict(event)
                self.root.after(0, lambda e=copied: self._apply_push_event(e))

            try:
                reachable = reachable_selected(self.fleet, devices, ui_log)
                if not reachable:
                    outcome["error"] = "No selected iPad is reachable."
                    ui_log("ERROR: No selected iPad is reachable.")
                    return
                ready = threading.Event()

                def begin() -> None:
                    self._push_estimate = PushEstimate(
                        plan_push_steps(reachable, debs, whitelist),
                        concurrency=PUSH_CONCURRENCY,
                    )
                    self._render_push_progress()
                    self._start_progress_tick()
                    ready.set()

                self.root.after(0, begin)
                if not ready.wait(timeout=10):
                    outcome["error"] = "The progress display did not start."
                    ui_log("ERROR: The progress display did not start.")
                    return
                outcome["code"] = push(
                    self.fleet,
                    reachable,
                    debs,
                    whitelist,
                    dry_run=False,
                    log=ui_log,
                    progress=ui_progress,
                )
            except Exception as exc:
                outcome["error"] = str(exc)
                ui_log(f"ERROR: {exc}")
            finally:
                self.root.after(0, lambda result=outcome: self._push_done(result))

        threading.Thread(target=work, daemon=True).start()

    def _ssh_setup_done(self) -> None:
        self._push_done()
        self.refresh_reachability()

    def _push_done(self, outcome: Optional[dict] = None) -> None:
        self.busy = False
        estimate = self._push_estimate
        if estimate is not None and estimate.running:
            error = ""
            ok = True
            if outcome:
                error = str(outcome.get("error") or "")
                ok = (not error) and int(outcome.get("code") or 0) == 0
            estimate.finish(ok=ok, error=error)
            self._stop_progress_tick()
            self._render_push_progress()
        self.write_log("Ready.")

    def run(self) -> None:
        self.root.mainloop()


def launch_gui(probe_on_start: bool = False) -> int:
    os.environ.setdefault("TK_SILENCE_DEPRECATION", "1")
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
  python3 "{script}" group --name workshop --device dan --dry-run
  python3 "{script}" setup-ssh --device dan --dry-run
  python3 "{script}" push --device family --deb "/path/to/app.deb"

Use more --device and --deb flags as needed. Groups from the local fleet file
also work, for example: --device family
Add --whitelist to update Tim's lockdown profile on iPads that already have it.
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

    push_p = sub.add_parser("push", help="Install selected debs on selected reachable iPads, up to 4 at a time")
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
        return launch_gui(probe_on_start=False)
    parser = build_parser()
    args = parser.parse_args(argv)

    if args.cmd in (None, "gui"):
        return launch_gui(probe_on_start=False)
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
        if not args.dry_run:
            devices = reachable_selected(fleet, devices, log_print)
            if not devices:
                print("ERROR: No selected iPad is reachable.")
                return 1
        return push(fleet, devices, debs, args.whitelist, args.dry_run, log_print)
    parser.print_help()
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        sys.exit(130)
