#!/usr/bin/env python3
"""Compare one model's profiles against each other, with the same prompts.

A model can ship several oMLX profiles that differ in one setting — Qwen4 has
`qwen4-mtp` (temp 0.2, MTP on), `qwen4-mtp-hot` (temp 1.0, MTP on) and
`qwen4-nomtp` (temp 0.2, MTP off). This asks each of them the same prompts and
prints one table, so the effect of that setting is visible instead of inferred.

It reports throughput per profile on the same code generation, at the same
length, with each profile's output hashed.

The hash is **not** an identity check. These profiles sample (`temperature` 0.2
or 1.0), so two runs of the same profile differ too — the hash is there so a run
can be traced back to its text, not so two profiles can be declared identical.
For a real identity check use `mtp-identity-test.py`, which pins
`temperature 0`, `top_k 0`, `top_p 1.0`.

Usage:
    python3 scripts/measure/profile-compare.py \
        --model Qwen4-35B-A3B-oQ4e-mtp \
        --profiles qwen4-mtp,qwen4-mtp-hot,qwen4-nomtp \
        --json-out reference/profile-compare-<date>.json

The prompts are the repository's own: the 120-word hash-table explanation in
English and Turkish, and a 400-token code generation. Nothing is downloaded and
no model other than the one named is touched.
"""

import argparse
import hashlib
import json
import os
import statistics
import sys
import time
import urllib.error
import urllib.request

SETTINGS = os.path.expanduser("~/.omlx/settings.json")
BASE = "http://127.0.0.1:8000/v1"

PROSE = ("Write a short technical explanation of about 120 words on how a hash "
         "table works, then give one small example.")
PROSE_TR = ("Bir hash tablosunun nasil calistigini yaklasik 120 kelimeyle teknik "
            "olarak acikla, sonra kucuk bir ornek ver.")
CODE = ("Write a complete, production-quality Python module that implements a "
        "thread-safe LRU cache with TTL expiry, statistics, and a decorator "
        "wrapper. Include full type annotations and docstrings. Output only code.")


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


def call(model, prompt, max_tokens, key, temperature=0.2):
    body = {"model": model,
            "messages": [{"role": "user", "content": prompt}],
            "temperature": temperature,
            "max_tokens": max_tokens,
            "stream": False}
    req = urllib.request.Request(BASE + "/chat/completions",
                                 data=json.dumps(body).encode(),
                                 headers={"Authorization": "Bearer " + key,
                                          "Content-Type": "application/json"},
                                 method="POST")
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=900) as r:
        d = json.loads(r.read())
    elapsed = time.time() - t0
    usage = d.get("usage") or {}
    tokens = usage.get("completion_tokens") or 0
    text = d["choices"][0]["message"].get("content") or ""
    return {"seconds": round(elapsed, 2),
            "tokens": tokens,
            "tps": round(tokens / elapsed, 1) if elapsed else 0.0,
            "sha256": hashlib.sha256(text.encode()).hexdigest()}


def unload(model, key):
    req = urllib.request.Request(BASE + f"/models/{model}/unload", data=b"{}",
                                 headers={"Authorization": "Bearer " + key,
                                          "Content-Type": "application/json"},
                                 method="POST")
    try:
        urllib.request.urlopen(req, timeout=60).read()
    except Exception:
        pass


def selftest():
    """No model, no network: the median and the delta arithmetic."""
    runs = [88.0, 92.0, 90.0]
    assert statistics.median(runs) == 90.0, "median"
    base, other = 66.9, 91.9
    assert round((other / base - 1) * 100, 1) == 37.4, "delta"
    assert hashlib.sha256(b"x").hexdigest() == hashlib.sha256(b"x").hexdigest()
    print("ok median, delta and hashing are deterministic")
    print("selftest passed")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--model", default="Qwen4-35B-A3B-oQ4e-mtp")
    ap.add_argument("--profiles", default="qwen4-mtp,qwen4-mtp-hot,qwen4-nomtp")
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--code-tokens", type=int, default=400)
    ap.add_argument("--json-out", default="")
    ap.add_argument("--selftest", action="store_true")
    args = ap.parse_args()

    if args.selftest:
        selftest()
        return 0

    profiles = [p.strip() for p in args.profiles.split(",") if p.strip()]
    if len(profiles) < 2:
        print("--profiles needs at least two values to compare", file=sys.stderr)
        return 2
    if not wait_health():
        print("server not healthy at http://127.0.0.1:8000", file=sys.stderr)
        return 2
    key = api_key()

    out = {"date": time.strftime("%Y-%m-%d"), "model": args.model,
           "profiles": profiles, "reps": args.reps,
           "prompts": {"prose": PROSE, "prose_tr": PROSE_TR, "code": CODE},
           "results": {}}

    for prof in profiles:
        mid = f"{args.model}:{prof}"
        unload(args.model, key)
        time.sleep(2)
        call(mid, "hi", 8, key)                       # warmup, discarded
        rows = {"prose": [], "prose_tr": [], "code": []}
        for _ in range(args.reps):
            rows["prose"].append(call(mid, PROSE, 220, key))
            rows["prose_tr"].append(call(mid, PROSE_TR, 220, key))
            rows["code"].append(call(mid, CODE, args.code_tokens, key))
        out["results"][prof] = rows
        med = statistics.median(r["tps"] for r in rows["code"])
        print(f"  {prof:16s} code median {med:6.1f} tok/s "
              f"({'·'.join(str(r['tps']) for r in rows['code'])})", flush=True)

    print()
    print("| Profile | Prose EN | Prose TR | Code | Code SHA-256 (first rep) |")
    print("| :--- | ---: | ---: | ---: | :--- |")
    for prof in profiles:
        r = out["results"][prof]
        md = "median" if args.reps > 1 else "single run"
        prose_en = statistics.median(x["tps"] for x in r["prose"])
        prose_tr = statistics.median(x["tps"] for x in r["prose_tr"])
        code = statistics.median(x["tps"] for x in r["code"])
        print(f"| `{prof}` | {prose_en:.1f} ({md}) | {prose_tr:.1f} ({md}) "
              f"| **{code:.1f}** ({md}) | `{r['code'][0]['sha256'][:16]}` |")

    if args.json_out:
        with open(args.json_out, "w") as f:
            json.dump(out, f, indent=1)
        print(f"\nwrote {args.json_out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
