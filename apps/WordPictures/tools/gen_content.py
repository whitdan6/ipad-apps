#!/usr/bin/env python3
"""Write content/lessons.json and tools/voice_manifest.json from tools/lessons.py."""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from lessons import LESSONS, UI_LINES, lesson_speech, part_speech, word_key, word_only_speech, word_speech


def main():
    content = os.path.join(ROOT, "content")
    os.makedirs(content, exist_ok=True)
    lessons_out = []
    words = {}
    clips = {}
    for lesson in LESSONS:
        item = dict(lesson)
        item["art"] = "art-%s.png" % lesson["id"]
        item["voice"] = "lesson-%s" % lesson["id"]
        item["say"] = "say-%s" % lesson["id"]
        examples = []
        for ex in lesson["examples"]:
            key = word_key(ex["word"])
            examples.append({
                "word": ex["word"],
                "gloss": ex["gloss"],
                "voice": "word-" + key,
                "hear": "hear-" + key,
            })
            words[key] = ex
        item["examples"] = examples
        lessons_out.append(item)
        clips["lesson-" + lesson["id"]] = lesson_speech(lesson)
        clips["say-" + lesson["id"]] = part_speech(lesson)
    for key, ex in words.items():
        clips["word-" + key] = word_speech(ex)
        clips["hear-" + key] = word_only_speech(ex)
    for key, text in UI_LINES.items():
        clips["ui-" + key] = text

    payload = {
        "title": "Word Pictures",
        "lessons": lessons_out,
    }
    with open(os.path.join(content, "lessons.json"), "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2, ensure_ascii=False)
        f.write("\n")

    manifest = {
        "voice": "af_heart",
        "lang": "a",
        "sample_rate": 24000,
        "bitrate": 32000,
        "clips": clips,
    }
    with open(os.path.join(ROOT, "tools", "voice_manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print("lessons", len(lessons_out), "clips", len(clips))


if __name__ == "__main__":
    main()
