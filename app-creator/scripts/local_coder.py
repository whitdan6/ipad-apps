#!/usr/bin/env python3
"""
Local Ollama coding loop (Tier 2) for iOS 9.3.5 iPad apps & ES5 games.
Edits one file at a time, runs verify.sh, retries with trimmed errors up to N times,
and returns compact OK or ESCALATE output so Grok Build stays low-token.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path

CREATOR_ROOT = Path(__file__).resolve().parent.parent
VERIFY_SH = CREATOR_ROOT / "scripts" / "verify.sh"
DEFAULT_HOST = os.environ.get("OLLAMA_HOST", "http://localhost:11434").rstrip("/")
DEFAULT_MODEL = os.environ.get("IPAD_LOCAL_MODEL", "ipad9-coder")
MAX_PLAN_CHARS = 3500
MAX_HEADER_CHARS = 1600
MAX_TOTAL_HEADERS_CHARS = 6000
MAX_FILE_CHARS = 12000

FALLBACK_SYSTEM = (
    "You code for a 32-bit iOS 9.3.5 iPad mini 1st Gen (armv7, 512 MB RAM). "
    "Native apps: Objective-C + ARC + UIKit only (no Swift, no iOS 10+ APIs). "
    "HTML5 games: strict ES5 JS only (var, function(){}, no let/const/=>/backticks/fetch/CSS Grid). "
    "Return ONLY the complete updated file inside one fenced code block with no commentary."
)


def extract_code_block(text: str) -> str:
    matches = re.findall(r"```[a-zA-Z0-9_+-]*\n(.*?)```", text, flags=re.DOTALL)
    if matches:
        return max(matches, key=len)
    return text.strip()


def call_ollama(host: str, model: str, messages: list, num_ctx: int, temperature: float, timeout: int) -> str:
    url = f"{host}/api/chat"
    payload = {
        "model": model,
        "messages": messages,
        "stream": False,
        "options": {
            "num_ctx": num_ctx,
            "temperature": temperature,
        },
    }
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"}, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            body = json.loads(resp.read().decode("utf-8"))
            return body.get("message", {}).get("content", "")
    except urllib.error.HTTPError as e:
        detail = e.read().decode("utf-8", errors="replace")[:300]
        if e.code == 404:
            sys.exit(
                f"ERROR: Ollama model '{model}' not found (HTTP 404).\n"
                f"Run: \"{CREATOR_ROOT / 'scripts' / 'setup_ollama_model.sh'}\"\n"
                f"Or retry with: --model qwen2.5-coder:14b\nDetail: {detail}"
            )
        sys.exit(f"ERROR: Ollama HTTP {e.code}: {detail}")
    except urllib.error.URLError as e:
        sys.exit(
            f"ERROR: Could not reach Ollama at {host} ({e.reason}).\n"
            f"Make sure Ollama is running (e.g. `ollama serve` in Terminal)."
        )


def run_verify(target: Path) -> tuple[bool, str]:
    res = subprocess.run([str(VERIFY_SH), str(target)], capture_output=True, text=True)
    out = (res.stdout + "\n" + res.stderr).strip()
    return res.returncode == 0, out


def build_prompt(app_dir: Path | None, target_file: Path, task: str, extra_context: list[str]) -> str:
    parts = [f"TASK: {task}\n", f"TARGET FILE: {target_file.name}\n"]

    if app_dir:
        plan_path = app_dir / "PLAN.md"
        if plan_path.exists():
            plan_txt = plan_path.read_text(encoding="utf-8", errors="replace")[:MAX_PLAN_CHARS]
            parts.append(f"--- PLAN.md ---\n{plan_txt}\n")

        # Include .h contracts for native Objective-C
        src_dir = target_file.parent
        total_h = 0
        for h in sorted(src_dir.glob("*.h")):
            if h.resolve() == target_file.resolve():
                continue
            htxt = h.read_text(encoding="utf-8", errors="replace")[:MAX_HEADER_CHARS]
            if total_h + len(htxt) > MAX_TOTAL_HEADERS_CHARS:
                break
            parts.append(f"--- {h.name} ---\n{htxt}\n")
            total_h += len(htxt)

    for ctx_item in extra_context:
        cp = Path(ctx_item)
        if not cp.is_absolute() and app_dir:
            cp = app_dir / cp
        if cp.exists() and cp.is_file():
            ctxt = cp.read_text(encoding="utf-8", errors="replace")[:MAX_HEADER_CHARS]
            parts.append(f"--- {cp.name} ---\n{ctxt}\n")

    if target_file.exists():
        cur = target_file.read_text(encoding="utf-8", errors="replace")[:MAX_FILE_CHARS]
        parts.append(f"--- CURRENT {target_file.name} ---\n{cur}\n")
    else:
        parts.append(f"--- CURRENT {target_file.name} ---\n(new empty file)\n")

    parts.append(
        "\nOUTPUT RULES:\n"
        "- Return ONLY the complete, final contents of " + target_file.name + " inside ONE fenced code block.\n"
        "- Do not include explanations, diffs, or partial snippets.\n"
        "- Follow iOS 9.3.5 compatibility strictly (no iOS 10+ APIs; strict ES5 if HTML/JS).\n"
    )
    return "\n".join(parts)


def main() -> None:
    parser = argparse.ArgumentParser(description="Run local Ollama coding + verify.sh retry loop on one file.")
    parser.add_argument("--app", help="Native app directory (containing build.conf and PLAN.md)")
    parser.add_argument("--file", required=True, help="Target file to write/edit (relative to --app or absolute)")
    parser.add_argument("--task", required=True, help="Short, specific coding instruction for this file")
    parser.add_argument("--context", action="append", default=[], help="Extra reference file (repeatable)")
    parser.add_argument("--model", default=DEFAULT_MODEL, help=f"Ollama model (default: {DEFAULT_MODEL})")
    parser.add_argument("--host", default=DEFAULT_HOST, help=f"Ollama URL (default: {DEFAULT_HOST})")
    parser.add_argument("--retries", type=int, default=3, help="Max attempts including initial (default: 3)")
    parser.add_argument("--num-ctx", type=int, default=8192, help="Context window (default: 8192)")
    parser.add_argument("--timeout", type=int, default=300, help="HTTP timeout in seconds (default: 300)")
    parser.add_argument("--skip-verify", action="store_true", help="Skip verify.sh after writing")
    parser.add_argument("--dry-run", action="store_true", help="Print prompt size and exit without calling Ollama")
    args = parser.parse_args()

    app_dir = Path(args.app).expanduser().resolve() if args.app else None
    target_file = Path(args.file)
    if not target_file.is_absolute():
        target_file = (app_dir / target_file) if app_dir else target_file.resolve()
    target_file = target_file.resolve()

    verify_target = app_dir if app_dir else target_file
    if not app_dir and target_file.suffix.lower() not in (".html", ".htm"):
        sys.exit("ERROR: For native files, pass --app <app-dir> so verify.sh can compile the app.")

    user_prompt = build_prompt(app_dir, target_file, args.task, args.context)
    est_tokens = len(user_prompt) // 4
    if args.dry_run:
        print(f"DRY RUN: model={args.model} target={target_file} verify={verify_target}")
        print(f"  Prompt chars: {len(user_prompt)} (~{est_tokens} tokens, num_ctx={args.num_ctx})")
        if est_tokens > int(args.num_ctx * 0.65):
            print("  WARN: Prompt is >65% of num_ctx; consider splitting into a smaller file or shorter PLAN.md.")
        return

    base_messages = []
    # Only pass system message if NOT using custom Modelfile 'ipad9-coder' (so we don't override its SYSTEM prompt)
    if args.model != "ipad9-coder":
        base_messages.append({"role": "system", "content": FALLBACK_SYSTEM})
    base_messages.append({"role": "user", "content": user_prompt})

    backup_path = target_file.with_suffix(target_file.suffix + ".pre-ollama.bak")
    existed = target_file.exists()
    if existed:
        shutil.copy2(target_file, backup_path)

    messages = list(base_messages)
    last_error = ""
    attempts = max(1, args.retries)

    for attempt in range(1, attempts + 1):
        reply = call_ollama(args.host, args.model, messages, args.num_ctx, 0.2, args.timeout)
        code = extract_code_block(reply)
        if not code.strip():
            last_error = "Model returned an empty response."
            continue

        code = code.replace("\r\n", "\n").replace("\r", "\n")
        if not code.endswith("\n"):
            code += "\n"
        target_file.parent.mkdir(parents=True, exist_ok=True)
        with open(target_file, "w", encoding="utf-8", newline="\n") as f:
            f.write(code)

        if args.skip_verify:
            if backup_path.exists():
                backup_path.unlink()
            print(f"OK: wrote {target_file.name} on attempt {attempt} (verify skipped)")
            return

        ok, output = run_verify(verify_target)
        if ok:
            if backup_path.exists():
                backup_path.unlink()
            first_line = output.splitlines()[0] if output else "verified"
            print(f"OK: {target_file.name} passed on attempt {attempt}/{attempts} — {first_line}")
            return

        last_error = output
        # Keep conversation compact (only latest attempt + error) so we stay inside num_ctx
        fix_prompt = (
            f"Verification failed on attempt {attempt}. Fix ONLY these errors and return the complete "
            f"updated {target_file.name} in ONE fenced code block:\n\n{last_error}"
        )
        messages = list(base_messages) + [
            {"role": "assistant", "content": f"```\n{code[:MAX_FILE_CHARS]}\n```"},
            {"role": "user", "content": fix_prompt},
        ]

    print(f"ESCALATE: {target_file.name} failed after {attempts} attempt(s) with {args.model}.")
    if existed and backup_path.exists():
        print(f"  Original backed up at: {backup_path}")
    print(last_error)
    sys.exit(1)


if __name__ == "__main__":
    main()
