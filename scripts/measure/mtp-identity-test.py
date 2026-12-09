#!/usr/bin/env python3
"""Prove (or refute) the MTP checkpoint's "outputs stay the same" claim.

The Qwen4 MTP update says "Only the MTP head changed, so outputs stay the same
and MTP decoding is faster." That is a testable claim: with greedy decoding
(temperature 0) the same prompt must produce the same tokens whether the draft
head is on or off. If it does not, the update changed behaviour, not just speed.

Each prompt is sent twice - once through the MTP-on profile, once with MTP off -
and the returned text is hashed. Identical hashes mean the claim holds.

Usage:
    python3 scripts/measure/mtp-identity-test.py \
        --models Qwen4-35B-A3B-oQ4e-mtp \
        --profiles qwen4-mtp,qwen4-nomtp \
        --json-out reference/2026-12-09/mtp-identity.json
"""

import argparse
import hashlib
import json
import os
import sys
import time
import urllib.error
import urllib.request

SETTINGS = os.path.expanduser("~/.omlx/settings.json")
BASE = "http://127.0.0.1:8000/v1"

PROMPTS = {
    "hash-table": "Write a short technical explanation of about 120 words on how a hash table works, then give one small example.",
    "two-sum": "Write a Python function two_sum(nums, target) that returns the indices of the two numbers adding to target. Output only code.",
    "json": 'Return JSON only: {"person": {"name": "Ada", "age": 36}, "verdict": "ok"}',
    "tr-hash": "Bir hash tablosunun nasil calistigini yaklasik 120 kelimeyle teknik olarak acikla.",
}


def api_key():
    with open(SETTINGS) as f:
        return json.load(f)["auth"]["api_key"]


def wait_health(t=240):
    t0 = time.time()
    while time.time() - t0 < t:
        try:
            with urllib.request.urlopen("http://127.0.0.1:8000/health", timeout=8) as r:
                if json.loads(r.read()).get("status") == "healthy":
                    return True
        except Exception:
            pass
        time.sleep(5)
    return False


def call(model, prompt, max_tokens, key):
    body = {"model": model,
            "messages": [{"role": "user", "content": prompt}],
            "temperature": 0.0, "top_p": 1.0, "top_k": 0,
            "max_tokens": max_tokens, "stream": False}
    req = urllib.request.Request(BASE + "/chat/completions",
                                 data=json.dumps(body).encode(),
                                 headers={"Authorization": "Bearer " + key,
                                          "Content-Type": "application/json"},
                                 method="POST")
    with urllib.request.urlopen(req, timeout=900) as r:
        d = json.loads(r.read())
    return (d["choices"][0]["message"].get("content") or ""), (d.get("usage") or {}).get("completion_tokens", 0)


def unload(model, key):
    req = urllib.request.Request(BASE + f"/models/{model}/unload", data=b"{}",
                                 headers={"Authorization": "Bearer " + key,
                                          "Content-Type": "application/json"},
                                 method="POST")
    try:
        urllib.request.urlopen(req, timeout=60).read()
    except Exception:
        pass


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--models", default="Qwen4-35B-A3B-oQ4e-mtp",
                    help="model id (one model, two profiles)")
    ap.add_argument("--profiles", default="qwen4-mtp,qwen4-nomtp",
                    help="comma-separated profile pair: MTP-on first, MTP-off second")
    ap.add_argument("--max-tokens", type=int, default=256)
    ap.add_argument("--json-out", default="")
    args = ap.parse_args()

    if not wait_health():
        raise SystemExit("server not healthy")
    key = api_key()

    profiles = [p.strip() for p in args.profiles.split(",") if p.strip()]
    if len(profiles) != 2:
        raise SystemExit("--profiles needs exactly two values: mtp-on,mtp-off")

    rows = []
    for pid, prompt in PROMPTS.items():
        texts = {}
        for prof in profiles:
            mid = f"{args.models}:{prof}"
            unload(args.models, key)
            time.sleep(2)
            try:
                call(mid, "hi", 8, key)              # warmup, discarded
                txt, ct = call(mid, prompt, args.max_tokens, key)
            except urllib.error.HTTPError as e:
                txt, ct = "ERROR: " + e.read()[:120].decode("utf-8", "ignore"), 0
            texts[prof] = {"text": txt, "tokens": ct,
                           "sha256": hashlib.sha256(txt.encode()).hexdigest()}
            print(f"  {pid:12s} {prof:14s} {ct:4d} tok  {texts[prof]['sha256'][:16]}", flush=True)
        a, b = texts[profiles[0]], texts[profiles[1]]
        identical = a["sha256"] == b["sha256"]
        rows.append({
            "id": pid,
            "mtp_on_profile": profiles[0],
            "mtp_off_profile": profiles[1],
            "mtp_on_sha256": a["sha256"], "mtp_off_sha256": b["sha256"],
            "mtp_on_tokens": a["tokens"], "mtp_off_tokens": b["tokens"],
            "identical": identical,
        })
        print(f"  -> {pid}: {'IDENTICAL' if identical else 'DIFFERENT'}", flush=True)

    all_identical = all(r["identical"] for r in rows)
    out = {"date": time.strftime("%Y-%m-%d"), "model": args.models,
           "profiles": profiles, "temperature": 0.0,
           "prompts": rows, "all_identical": all_identical}
    print(f"\nALL IDENTICAL: {all_identical}")
    if args.json_out:
        with open(args.json_out, "w") as f:
            json.dump(out, f, indent=1)
        print("wrote", args.json_out)
    return 0 if all_identical else 1


if __name__ == "__main__":
    sys.exit(main())
