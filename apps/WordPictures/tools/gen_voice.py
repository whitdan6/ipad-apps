#!/usr/bin/env python3
"""Generate Kokoro af_heart clips into content/voice as mono AAC CAF.

    .venv-kokoro/bin/python tools/gen_voice.py
"""
import json
import os
import subprocess
import sys
import tempfile

import numpy as np
import soundfile as sf

# espeak fails on the long iCloud real path, and the loader's baked-in CI path is missing.
# Stage the library and data under a short /tmp path before Kokoro imports phonemizer.
import shutil
_VENV = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), ".venv-kokoro")
_SRC = os.path.join(_VENV, "lib", "python3.12", "site-packages", "espeakng_loader")
_DATA_SRC = os.path.join(_SRC, "espeak-ng-data")
_LIB_SRC = os.path.join(_SRC, "libespeak-ng.dylib")
if not os.path.isdir(_DATA_SRC) or not os.path.isfile(_LIB_SRC):
    sys.exit("Kokoro espeak data or library is missing from .venv-kokoro")
_STAGE = "/tmp/wordpictures-espeak"
_DATA = os.path.join(_STAGE, "espeak-ng-data")
_LIB = os.path.join(_STAGE, "libespeak-ng.dylib")
os.makedirs(_STAGE, exist_ok=True)
if not os.path.isfile(os.path.join(_DATA, "phontab")):
    if os.path.isdir(_DATA):
        shutil.rmtree(_DATA)
    shutil.copytree(_DATA_SRC, _DATA)
shutil.copy2(_LIB_SRC, _LIB)
os.environ["ESPEAK_DATA_PATH"] = _DATA
os.environ["PHONEMIZER_ESPEAK_DATA"] = _DATA
os.environ["PHONEMIZER_ESPEAK_LIBRARY"] = _LIB

from kokoro import KPipeline

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SR = 24000


def env(a, hop=120):
    n = len(a) // hop
    if n == 0:
        return np.zeros(1, dtype=np.float32)
    return np.sqrt((a[: n * hop].reshape(n, hop) ** 2).mean(1))


def active_rms(a):
    e = env(a)
    e = e[e > e.max() * 0.15] if e.max() > 0 else e
    if len(e) == 0:
        return 1e-6
    return float(np.sqrt((e ** 2).mean()))


def trim_and_level(a):
    e = env(a)
    on = np.where(e > max(0.0015, e.max() * 0.02))[0]
    if len(on):
        a = a[max(0, on[0] * 120 - int(0.03 * SR)) : min(len(a), (on[-1] + 1) * 120 + int(0.08 * SR))].copy()
    a *= min(0.10 / max(active_rms(a), 1e-6), 0.89 / max(float(np.abs(a).max()), 1e-6))
    n1, n2 = min(len(a) // 3, int(0.008 * SR)), min(len(a) // 2, int(0.03 * SR))
    if n1 > 1:
        a[:n1] *= np.linspace(0, 1, n1)
    if n2 > 1:
        a[-n2:] *= np.linspace(1, 0, n2)
    pad = np.concatenate([np.zeros(int(0.04 * SR)), a, np.zeros(int(0.06 * SR))])
    return pad.astype(np.float32)


def encode(a, key, bitrate, tmp, out_dir):
    wav = os.path.join(tmp, key + ".wav")
    sf.write(wav, a, SR)
    dest = os.path.join(out_dir, key + ".caf")
    subprocess.run(
        ["afconvert", "-f", "caff", "-d", "aac", "-b", str(bitrate), "-q", "127", "--no-filler", wav, dest],
        check=True,
    )


def main():
    man = json.load(open(os.path.join(ROOT, "tools", "voice_manifest.json")))
    out_dir = os.path.join(ROOT, "content", "voice")
    os.makedirs(out_dir, exist_ok=True)
    pipe = KPipeline(lang_code=man.get("lang", "a"), repo_id="hexgrad/Kokoro-82M")
    voice = man.get("voice", "af_heart")
    bitrate = int(man.get("bitrate", 32000))
    clips = man["clips"]
    with tempfile.TemporaryDirectory() as tmp:
        for i, (key, text) in enumerate(clips.items(), 1):
            dest = os.path.join(out_dir, key + ".caf")
            if os.path.isfile(dest) and os.path.getsize(dest) > 200:
                print("%d/%d skip %s" % (i, len(clips), key), flush=True)
                continue
            chunks = []
            for _, _, audio in pipe(text, voice=voice, speed=0.92):
                chunks.append(np.asarray(audio, dtype=np.float32))
            if not chunks:
                raise SystemExit("no audio for " + key)
            audio = trim_and_level(np.concatenate(chunks))
            encode(audio, key, bitrate, tmp, out_dir)
            print("%d/%d %s" % (i, len(clips), key), flush=True)
    print("wrote", len(clips), "clips")


if __name__ == "__main__":
    main()
