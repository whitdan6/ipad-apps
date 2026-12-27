#!/usr/bin/env python3
"""Regenerate the Kids Studio voice clips in voice/ from tools/voice_manifest.json.

Needs Python 3.12 with kokoro==0.9.4, torch==2.6.0, transformers<5, soundfile,
numpy, the macOS afconvert tool, and a checkout of
https://github.com/purplecomputerorg/openlettersounds for the letter sounds.

    python tools/gen_voice.py /path/to/openlettersounds
"""
import json, os, subprocess, sys, tempfile
import numpy as np, soundfile as sf, torch
from kokoro import KPipeline

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SR, FR = 24000, 600


def env(a, hop=120):
    n = len(a) // hop
    return np.sqrt((a[:n * hop].reshape(n, hop) ** 2).mean(1))


def active_rms(a):
    e = env(a)
    e = e[e > e.max() * 0.15]
    return np.sqrt((e ** 2).mean())


def pad(a):
    return np.concatenate([np.zeros(int(0.02 * SR)), a, np.zeros(int(0.04 * SR))]).astype(np.float32)


def encode(a, key, bitrate, tmp):
    wav = os.path.join(tmp, key + ".wav")
    sf.write(wav, a, SR)
    subprocess.run(["afconvert", "-f", "caff", "-d", "aac", "-b", str(bitrate), "-q", "127",
                    "--no-filler", wav, os.path.join(ROOT, "voice", key + ".caf")], check=True)


def main(ols):
    man = json.load(open(os.path.join(ROOT, "tools", "voice_manifest.json")))
    os.makedirs(os.path.join(ROOT, "voice"), exist_ok=True)
    torch.manual_seed(0)
    pipe = KPipeline(lang_code="a", repo_id="hexgrad/Kokoro-82M")
    model = pipe.model
    pack = pipe.load_voice(man["words_source"]["voice"])
    # Kokoro sounds best with some context, so each clip follows a lead-in sentence.
    lead = pipe.g2p("Let's learn our letters and sounds together.")[0].strip()

    @torch.no_grad()
    def phrase(ps, speed=0.92):
        full = lead + " " + ps
        ids = torch.LongTensor([[0, *[model.vocab[c] for c in full], 0]])
        ref = pack[len(full) - 1]
        L = torch.full((1,), ids.shape[1], dtype=torch.long)
        mask = torch.gt(torch.arange(L.max()).unsqueeze(0) + 1, L.unsqueeze(1))
        d_en = model.bert_encoder(model.bert(ids, attention_mask=(~mask).int())).transpose(-1, -2)
        s = ref[:, 128:]
        d = model.predictor.text_encoder(d_en, s, L, mask)
        x, _ = model.predictor.lstm(d)
        dur = torch.sigmoid(model.predictor.duration_proj(x)).sum(-1) / speed
        pd = torch.round(dur).clamp(min=1).long().squeeze()
        idx = torch.repeat_interleave(torch.arange(ids.shape[1]), pd)
        aln = torch.zeros((ids.shape[1], idx.shape[0]))
        aln[idx, torch.arange(idx.shape[0])] = 1
        aln = aln.unsqueeze(0)
        F0, N = model.predictor.F0Ntrain(d.transpose(-1, -2) @ aln, s)
        a = model.decoder(model.text_encoder(ids, L, mask) @ aln, F0, N, ref[:, :128]).squeeze().numpy()

        st = np.concatenate([[0], np.cumsum(pd.numpy())])
        e = env(a)
        h0 = ((st[len(lead) - 1] - 2) * FR) // 120
        h1 = ((st[len(lead) + 2] - 1) * FR) // 120
        seg = e[h0:h1]
        quiet = np.where(seg <= max(0.002, seg.min() * 3))[0]
        q = quiet[-1] if len(quiet) else int(np.argmin(seg))
        a = a[(h0 + q) * 120:]

        e = env(a)
        on = np.where(e > max(0.0015, e.max() * 0.02))[0]
        a = a[max(0, on[0] * 120 - int(0.03 * SR)):min(len(a), (on[-1] + 1) * 120 + int(0.06 * SR))].copy()
        a *= min(0.10 / max(active_rms(a), 1e-6), 0.89 / max(np.abs(a).max(), 1e-6))
        n1, n2 = min(len(a) // 3, int(0.008 * SR)), min(len(a) // 2, int(0.03 * SR))
        a[:n1] *= np.linspace(0, 1, n1)
        a[-n2:] *= np.linspace(1, 0, n2)
        return pad(a)

    with tempfile.TemporaryDirectory() as tmp:
        for key, item in man["words"].items():
            encode(phrase(item["phonemes"]), key, man["words_source"]["bitrate"], tmp)
            print(key, flush=True)

        clips = {k: sf.read(os.path.join(ols, v["file"]))[0] for k, v in man["sounds"].items()}
        gain = 0.10 / np.median([active_rms(a) for a in clips.values()])
        for key, a in clips.items():
            b = a * gain
            b *= min(1.0, 0.89 / np.abs(b).max())
            encode(pad(b), key, man["sounds_source"]["bitrate"], tmp)
            print(key, flush=True)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
