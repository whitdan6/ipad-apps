"""
Bambu Lab P1S Cloud MQTT Bridge, Camera Proxy, Spaghetti Watcher & Error Monitor.
Works without LAN-Only Mode and without Developer Mode.
"""

import io
import json
import logging
import os
import socket
import ssl
import struct
import threading
import time
from datetime import datetime

import paho.mqtt.client as mqtt
import requests
from flask import Flask, Response, jsonify, request, send_from_directory

try:
    from PIL import Image, ImageFilter, ImageStat
    HAS_PIL = True
except ImportError:
    HAS_PIL = False

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
CONFIG_PATH = os.path.join(BASE_DIR, "config.json")
ALERTS_LOG_PATH = os.path.join(BASE_DIR, "alerts.log")
STATIC_DIR = os.path.join(BASE_DIR, "static")

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[
        logging.StreamHandler(),
        logging.FileHandler(os.path.join(BASE_DIR, "bridge.log"), encoding="utf-8"),
    ],
)
log = logging.getLogger("p1s-bridge")

if not os.path.exists(CONFIG_PATH):
    raise SystemExit("Missing config.json. Run `python setup_auth.py` first.")

with open(CONFIG_PATH, "r", encoding="utf-8") as f:
    CONFIG = json.load(f)

REGION = CONFIG.get("region", "global")
BROKER = "cn.mqtt.bambulab.com" if REGION == "china" else "us.mqtt.bambulab.com"
USER_ID = CONFIG["user_id"]
MQTT_USERNAME = USER_ID if str(USER_ID).startswith("u_") else f"u_{USER_ID}"
MQTT_TOKEN = CONFIG["mqtt_token"]
PRINTER_SN = CONFIG["printer_sn"]
PRINTER_NAME = CONFIG.get("printer_name", "Bambu P1S")
PRINTER_IP = CONFIG.get("printer_ip", "").strip()
ACCESS_CODE = CONFIG.get("access_code", "").strip()
HOST = CONFIG.get("host", "127.0.0.1")
PORT = int(CONFIG.get("port", 5055))
NTFY_URL = CONFIG.get("ntfy_url", "").strip()
WEBHOOK_URL = CONFIG.get("webhook_url", "").strip()

app = Flask(__name__, static_folder=STATIC_DIR)

state_lock = threading.Lock()
state = {
    "mqtt_connected": False,
    "last_message_ts": 0.0,
    "printer_name": PRINTER_NAME,
    "print": {},
    "alerts": [],
    "last_user_command": None,
    "spaghetti": {
        "status": "OFF",
        "score": 0.0,
        "detail": "Waiting for print",
        "auto_pause": bool(CONFIG.get("auto_pause_spaghetti", False)),
    },
}

camera_lock = threading.Lock()
latest_jpeg = None
latest_jpeg_ts = 0.0

seen_hms_keys = set()
last_print_error = 0
last_gcode_state = None


def recv_exact(sock, n):
    buf = bytearray()
    while len(buf) < n:
        chunk = sock.recv(n - len(buf))
        if not chunk:
            raise ConnectionError("Camera socket closed")
        buf.extend(chunk)
    return bytes(buf)


def camera_worker():
    global latest_jpeg, latest_jpeg_ts
    if not PRINTER_IP or not ACCESS_CODE:
        log.info("Camera disabled (set printer_ip and access_code in config.json to enable).")
        return

    auth_pkt = (
        struct.pack("<IIII", 0x40, 0x3000, 0, 0)
        + b"bblp".ljust(32, b"\x00")
        + ACCESS_CODE.encode("utf-8")[:32].ljust(32, b"\x00")
    )
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE

    while True:
        try:
            with socket.create_connection((PRINTER_IP, 6000), timeout=10) as raw_sock:
                with ctx.wrap_socket(raw_sock, server_hostname=PRINTER_IP) as ssock:
                    ssock.settimeout(15)
                    ssock.sendall(auth_pkt)
                    log.info("Connected to P1S camera stream at %s:6000", PRINTER_IP)
                    while True:
                        hdr = recv_exact(ssock, 16)
                        payload_size = struct.unpack("<I", hdr[0:4])[0]
                        if payload_size == 0 or payload_size > 5_000_000:
                            continue
                        jpg = recv_exact(ssock, payload_size)
                        if jpg.startswith(b"\xff\xd8"):
                            with camera_lock:
                                latest_jpeg = jpg
                                latest_jpeg_ts = time.time()
        except Exception as exc:
            log.warning("Camera stream reconnecting in 5s: %s", exc)
            time.sleep(5)


def spaghetti_worker():
    """
    Lightweight local anti-spaghetti watcher using edge-chaos spikes over a rolling baseline
    on the build-plate region when gcode_state == 'RUNNING'.
    """
    baseline_edge = None
    consecutive_high = 0
    last_alert_ts = 0.0

    while True:
        time.sleep(5)
        with state_lock:
            gcode_state = state["print"].get("gcode_state", "UNKNOWN")
            auto_pause = state["spaghetti"]["auto_pause"]

        if gcode_state != "RUNNING":
            baseline_edge = None
            consecutive_high = 0
            with state_lock:
                state["spaghetti"]["status"] = "OFF"
                state["spaghetti"]["score"] = 0.0
                state["spaghetti"]["detail"] = "Idle (printer not running)"
            continue

        if not PRINTER_IP or not ACCESS_CODE:
            with state_lock:
                state["spaghetti"]["status"] = "NO_CAMERA"
                state["spaghetti"]["detail"] = "Add printer_ip & access_code to config.json"
            continue

        if not HAS_PIL:
            with state_lock:
                state["spaghetti"]["status"] = "NEEDS_PILLOW"
                state["spaghetti"]["detail"] = "Run: pip install pillow"
            continue

        with camera_lock:
            jpg = latest_jpeg
            age = time.time() - latest_jpeg_ts if latest_jpeg_ts else 999

        if not jpg or age > 20:
            with state_lock:
                state["spaghetti"]["status"] = "NO_CAMERA"
                state["spaghetti"]["detail"] = "Waiting for camera frame..."
            continue

        try:
            img = Image.open(io.BytesIO(jpg)).convert("L")
            w, h = img.size
            # Focus on the center/lower print volume where spaghetti accumulates
            roi = img.crop((int(w * 0.15), int(h * 0.25), int(w * 0.85), int(h * 0.90))).resize((160, 120))
            edges = roi.filter(ImageFilter.FIND_EDGES)
            edge_mean = ImageStat.Stat(edges).mean[0]

            if baseline_edge is None:
                baseline_edge = edge_mean
            else:
                baseline_edge = baseline_edge * 0.92 + edge_mean * 0.08

            ratio = (edge_mean - baseline_edge) / max(baseline_edge, 1.0)
            score = round(max(0.0, min(1.0, ratio * 2.5)), 2)

            if score >= 0.65:
                consecutive_high += 1
            else:
                consecutive_high = max(0, consecutive_high - 1)

            if consecutive_high >= 3:
                status = "WARNING"
                detail = f"Possible spaghetti/stringing spike (score {score})"
                if time.time() - last_alert_ts > 120:
                    last_alert_ts = time.time()
                    with state_lock:
                        record_alert("warning", f"{PRINTER_NAME} Spaghetti Watch", detail)
                    if auto_pause:
                        publish_command({"print": {"command": "pause", "sequence_id": str(int(time.time()) % 100000)}})
                        status = "PAUSED"
                        detail = f"Auto-paused print (score {score})"
            else:
                status = "MONITORING"
                detail = f"OK (score {score})"

            with state_lock:
                state["spaghetti"]["status"] = status
                state["spaghetti"]["score"] = score
                state["spaghetti"]["detail"] = detail
        except Exception as exc:
            log.warning("Spaghetti check error: %s", exc)


def format_hms_code(attr_val, code_val):
    try:
        a = int(attr_val)
        c = int(code_val)
        return f"{(a >> 16) & 0xFFFF:04X}-{a & 0xFFFF:04X}-{(c >> 16) & 0xFFFF:04X}-{c & 0xFFFF:04X}"
    except Exception:
        return f"{attr_val}:{code_val}"


def dispatch_external_alert(title, message):
    if NTFY_URL:
        try:
            requests.post(
                NTFY_URL,
                data=message.encode("utf-8"),
                headers={"Title": title, "Priority": "high"},
                timeout=5,
            )
        except Exception as exc:
            log.warning("ntfy alert failed: %s", exc)

    if WEBHOOK_URL:
        try:
            requests.post(
                WEBHOOK_URL,
                json={"content": f"**{title}**\n{message}", "text": f"*{title}*\n{message}"},
                timeout=5,
            )
        except Exception as exc:
            log.warning("Webhook alert failed: %s", exc)


def record_alert(severity, title, message):
    ts_str = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    entry = {
        "id": int(time.time() * 1000),
        "time": ts_str,
        "severity": severity,
        "title": title,
        "message": message,
    }
    state["alerts"].append(entry)
    state["alerts"] = state["alerts"][-25:]
    log.warning("[%s] %s: %s", severity.upper(), title, message)
    try:
        with open(ALERTS_LOG_PATH, "a", encoding="utf-8") as f:
            f.write(f"{ts_str} [{severity.upper()}] {title} - {message}\n")
    except Exception:
        pass
    threading.Thread(target=dispatch_external_alert, args=(title, message), daemon=True).start()


def evaluate_print_errors(p):
    global last_print_error, last_gcode_state

    err = p.get("print_error", 0) or 0
    if err != 0 and err != last_print_error:
        record_alert("error", f"{PRINTER_NAME} Print Error", f"Printer reported print_error code: {err}")
    last_print_error = err

    hms_list = p.get("hms", [])
    if isinstance(hms_list, list):
        current_keys = set()
        for item in hms_list:
            attr_val = item.get("attr", 0)
            code_val = item.get("code", 0)
            key = (attr_val, code_val)
            current_keys.add(key)
            if key not in seen_hms_keys:
                hms_hex = format_hms_code(attr_val, code_val)
                record_alert("warning", f"{PRINTER_NAME} HMS Alert", f"HMS code {hms_hex} (action={item.get('action', 0)})")
        seen_hms_keys.clear()
        seen_hms_keys.update(current_keys)

    gcode_state = p.get("gcode_state")
    if gcode_state and gcode_state != last_gcode_state:
        if gcode_state == "FAILED":
            record_alert("error", f"{PRINTER_NAME} Print Failed", f"Job '{p.get('subtask_name', 'unknown')}' entered FAILED state.")
        elif gcode_state == "PAUSE" and last_gcode_state == "RUNNING":
            recent_user = state.get("last_user_command")
            user_paused = (
                recent_user
                and recent_user.get("cmd") == "pause"
                and (time.time() - recent_user.get("ts", 0)) < 15
            )
            if not user_paused:
                record_alert("warning", f"{PRINTER_NAME} Print Paused", "Print paused unexpectedly (check filament runout, tangle, or HMS).")
        elif gcode_state == "FINISH" and last_gcode_state == "RUNNING":
            log.info("Print finished: %s", p.get("subtask_name", ""))
        last_gcode_state = gcode_state


def on_connect(client, userdata, flags, reason_code, properties=None):
    connected = (reason_code == 0)
    with state_lock:
        state["mqtt_connected"] = connected
    if connected:
        log.info("Connected to Bambu Cloud MQTT (%s) for %s", BROKER, PRINTER_SN)
        client.subscribe(f"device/{PRINTER_SN}/report")
        client.publish(
            f"device/{PRINTER_SN}/request",
            json.dumps({"pushing": {"command": "pushall", "sequence_id": "1"}}),
        )
    else:
        log.error("MQTT connection failed with code: %s", reason_code)


def on_disconnect(client, userdata, flags, reason_code, properties=None):
    with state_lock:
        state["mqtt_connected"] = False
    log.warning("Disconnected from Bambu Cloud MQTT (rc=%s). Reconnecting...", reason_code)


def on_message(client, userdata, msg):
    try:
        payload = json.loads(msg.payload.decode("utf-8"))
    except Exception:
        return
    if "print" in payload and isinstance(payload["print"], dict):
        with state_lock:
            state["last_message_ts"] = time.time()
            state["print"].update(payload["print"])
            evaluate_print_errors(state["print"])


mqtt_client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
mqtt_client.username_pw_set(MQTT_USERNAME, MQTT_TOKEN)
mqtt_client.tls_set(cert_reqs=ssl.CERT_REQUIRED)
mqtt_client.reconnect_delay_set(min_delay=2, max_delay=30)
mqtt_client.on_connect = on_connect
mqtt_client.on_disconnect = on_disconnect
mqtt_client.on_message = on_message
mqtt_client.connect_async(BROKER, 8883, keepalive=60)
mqtt_client.loop_start()

threading.Thread(target=camera_worker, daemon=True).start()
threading.Thread(target=spaghetti_worker, daemon=True).start()


def publish_command(payload_dict):
    topic = f"device/{PRINTER_SN}/request"
    mqtt_client.publish(topic, json.dumps(payload_dict))


def get_chamber_light_state(p):
    for item in p.get("lights_report", []):
        if item.get("node") == "chamber_light":
            return item.get("mode", "off")
    return "unknown"


def extract_ams_trays(p):
    ams_root = p.get("ams", {})
    units = ams_root.get("ams", []) if isinstance(ams_root, dict) else []
    trays = []
    for unit in units:
        uid = unit.get("id", "0")
        for t in unit.get("tray", []):
            if t.get("tray_type"):
                trays.append({
                    "slot": f"AMS {int(uid)+1}-{int(t.get('id', 0))+1}",
                    "type": t.get("tray_type", ""),
                    "color": "#" + str(t.get("tray_color", "888888FF"))[:6],
                    "remain": t.get("remain", -1),
                })
    vt = p.get("vt_tray", {})
    if isinstance(vt, dict) and vt.get("tray_type"):
        trays.append({
            "slot": "Ext",
            "type": vt.get("tray_type", ""),
            "color": "#" + str(vt.get("tray_color", "888888FF"))[:6],
            "remain": vt.get("remain", -1),
        })
    return trays


@app.get("/")
def index():
    return send_from_directory(STATIC_DIR, "index.html")


@app.get("/api/camera.jpg")
def api_camera():
    with camera_lock:
        frame = latest_jpeg
    if not frame:
        return Response(b"Camera frame not available", status=503, mimetype="text/plain")
    return Response(frame, mimetype="image/jpeg", headers={"Cache-Control": "no-store"})


@app.get("/api/status")
def api_status():
    with camera_lock:
        cam_ok = latest_jpeg is not None and (time.time() - latest_jpeg_ts) < 30
    with state_lock:
        p = state["print"]
        age = round(time.time() - state["last_message_ts"], 1) if state["last_message_ts"] else None
        return jsonify({
            "printer_name": state["printer_name"],
            "mqtt_connected": state["mqtt_connected"],
            "camera_available": cam_ok,
            "last_update_sec": age,
            "gcode_state": p.get("gcode_state", "UNKNOWN"),
            "subtask_name": p.get("subtask_name", ""),
            "mc_percent": p.get("mc_percent", 0),
            "mc_remaining_time": p.get("mc_remaining_time", 0),
            "layer_num": p.get("layer_num", 0),
            "total_layer_num": p.get("total_layer_num", 0),
            "nozzle_temper": round(float(p.get("nozzle_temper", 0) or 0), 1),
            "nozzle_target_temper": p.get("nozzle_target_temper", 0),
            "bed_temper": round(float(p.get("bed_temper", 0) or 0), 1),
            "bed_target_temper": p.get("bed_target_temper", 0),
            "chamber_temper": round(float(p.get("chamber_temper", 0) or 0), 1),
            "spd_lvl": p.get("spd_lvl", 2),
            "spd_mag": p.get("spd_mag", 100),
            "chamber_light": get_chamber_light_state(p),
            "print_error": p.get("print_error", 0),
            "hms_count": len(p.get("hms", []) or []),
            "spaghetti": dict(state["spaghetti"]),
            "ams_trays": extract_ams_trays(p),
            "alerts": list(reversed(state["alerts"])),
        })


@app.post("/api/command")
def api_command():
    data = request.get_json(silent=True) or {}
    cmd = data.get("command")
    seq = str(int(time.time() * 1000) % 100000)

    if cmd in {"pause", "resume", "stop"}:
        with state_lock:
            state["last_user_command"] = {"cmd": cmd, "ts": time.time()}
        publish_command({"print": {"command": cmd, "sequence_id": seq}})
        return jsonify({"ok": True, "command": cmd})

    if cmd == "light":
        mode = "on" if data.get("mode") == "on" else "off"
        publish_command({
            "system": {
                "sequence_id": seq,
                "command": "ledctrl",
                "led_node": "chamber_light",
                "led_mode": mode,
                "led_on_time": 500,
                "led_off_time": 500,
                "loop_times": 0,
                "interval_time": 0,
            }
        })
        return jsonify({"ok": True, "command": "light", "mode": mode})

    if cmd == "speed":
        lvl = str(data.get("level", "2"))
        if lvl not in {"1", "2", "3", "4"}:
            return jsonify({"error": "speed level must be 1..4"}), 400
        publish_command({
            "print": {
                "sequence_id": seq,
                "command": "print_speed",
                "param": lvl,
            }
        })
        return jsonify({"ok": True, "command": "speed", "level": lvl})

    if cmd == "temp":
        target = data.get("target")
        temp = int(data.get("value", 0))
        if target == "nozzle" and 0 <= temp <= 300:
            publish_command({"print": {"sequence_id": seq, "command": "gcode_line", "param": f"M104 S{temp}\n"}})
            return jsonify({"ok": True, "target": "nozzle", "value": temp})
        if target == "bed" and 0 <= temp <= 110:
            publish_command({"print": {"sequence_id": seq, "command": "gcode_line", "param": f"M140 S{temp}\n"}})
            return jsonify({"ok": True, "target": "bed", "value": temp})
        return jsonify({"error": "invalid temperature target/value"}), 400

    if cmd == "spaghetti_toggle":
        with state_lock:
            cur = state["spaghetti"]["auto_pause"]
            state["spaghetti"]["auto_pause"] = not cur
            nxt = state["spaghetti"]["auto_pause"]
        return jsonify({"ok": True, "auto_pause": nxt})

    if cmd == "refresh":
        publish_command({"pushing": {"command": "pushall", "sequence_id": seq}})
        return jsonify({"ok": True, "command": "refresh"})

    return jsonify({"error": "unsupported command"}), 400


@app.post("/api/alerts/clear")
def api_alerts_clear():
    with state_lock:
        state["alerts"].clear()
    return jsonify({"ok": True})


if __name__ == "__main__":
    log.info("Starting P1S iPad Bridge on http://%s:%d", HOST, PORT)
    app.run(host=HOST, port=PORT, threaded=True)
