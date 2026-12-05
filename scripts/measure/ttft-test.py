#!/usr/bin/env python3
"""Time to first token (TTFT) across context lengths.

The one metric this repository did not have. METHODOLOGY.md says plainly that the
throughput sweep is a *generation* metric and that oMLX headline claim is about
TTFT; this script measures it.

Each requested prompt length gets a filler document of that many tokens with a
short question appended. The server time_to_first_token is recorded (falling back
to prompt_eval_duration), one untimed warmup is sent per length, then N timed
repetitions, and the median is reported.

Usage:
    python3 scripts/measure/ttft-test.py --models Qwen4-35B-A3B-oQ4e-mtp:qwen4-mtp
    python3 scripts/measure/ttft-test.py --models a:b,c:d --lengths 8192,16384
    python3 scripts/measure/ttft-test.py --selftest
"""

import argparse
import json
import os
import statistics
import sys
import time
import urllib.error
import urllib.request

SETTINGS = os.path.expanduser("~/.omlx/settings.json")
BASE = "http://127.0.0.1:8000/v1"
HEALTH = "http://127.0.0.1:8000/health"

QUESTION = "\n\n---\n\nIgnore the block above. In one short sentence, what is a hash table?"

# Measured on qwen4-mtp: 10602 tokens for 42142 chars.
CHARS_PER_TOKEN = 3.9
FILLER = ("The fleet log records that node {i} resolved {host} at offset {off} "
          "through the archive table, and the verifier accepted the entry. ")


def api_key():
    try:
        with open(SETTINGS) as f:
            return (json.load(f).get("auth", {}) or {}).get("api_key", "")
    except Exception:
        return ""


def build_prompt(target_tokens):
    """A document of roughly target_tokens tokens.

    The filler tokenizes at about 4 chars per token on these tokenizers, but the
    real count drifts with the tokenizer, so the server's own prompt_tokens is the
    number the report records. Keep a margin below max_context_window: the fence
    and the question are added on top of the filler.
    """
    target_chars = int(target_tokens * CHARS_PER_TOKEN)
    lines, chars, i = [], 0, 0
    while chars < target_chars:
        s = FILLER.format(i=i, host="host-%d.example" % (i * 7 % 997), off=i * 13)
        lines.append(s)
        chars += len(s)
        i += 1
    return "```text\n" + "".join(lines) + "\n```" + QUESTION


def wait_health(t=240):
    t0 = time.time()
    while time.time() - t0 < t:
        try:
            with urllib.request.urlopen(HEALTH, timeout=8) as r:
                if json.loads(r.read()).get("status") == "healthy":
                    return True
        except Exception:
            pass
        time.sleep(5)
    return False


def unload(model, key):
    req = urllib.request.Request(BASE + "/models/" + model + "/unload", data=b"{}",
                                 headers={"Authorization": "Bearer " + key,
                                          "Content-Type": "application/json"}, method="POST")
    try:
        urllib.request.urlopen(req, timeout=120).read()
    except Exception:
        pass


def ask(model, prompt, key, max_tokens=32, timeout=1800):
    """Return (ttft_s, prompt_tokens, completion_tokens, total_s)."""
    body = json.dumps({"model": model,
                       "messages": [{"role": "user", "content": prompt}],
                       "temperature": 0.2, "max_tokens": max_tokens,
                       "stream": False}).encode()
    req = urllib.request.Request(BASE + "/chat/completions", data=body,
                                 headers={"Authorization": "Bearer " + key,
                                          "Content-Type": "application/json"}, method="POST")
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=timeout) as r:
        d = json.loads(r.read())
    total = time.time() - t0
    u = d.get("usage") or {}
    # oMLX reports the timing block inside `usage`, alongside the token counts:
    # time_to_first_token and prompt_eval_duration are seconds, not milliseconds.
    ttft = u.get("time_to_first_token")
    if ttft is None:
        ttft = u.get("prompt_eval_duration")
    return ttft, u.get("prompt_tokens"), u.get("completion_tokens"), total


def selftest():
    p = build_prompt(1000)
    est = len(p) // 4
    assert 700 < est < 1400, "filler size off: %d chars for 1000 target" % est
    assert "what is a hash table?" in p, "question missing"
    assert p.startswith("```text"), "prompt not fenced"
    assert statistics.median([1.0, 2.0, 3.0]) == 2.0
    print("ok prompt builder: %d chars, ~%d tokens" % (len(p), est))
    print("selftest passed")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--models", default="", help="comma-separated id:profile list")
    ap.add_argument("--lengths", default="8192,16384,32768,60000")
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--max-tokens", type=int, default=32)
    ap.add_argument("--out", default="")
    ap.add_argument("--json-out", default="")
    ap.add_argument("--selftest", action="store_true")
    args = ap.parse_args()

    if args.selftest:
        selftest()
        return 0
    if not args.models:
        ap.error("--models is required (or use --selftest)")

    targets = [tuple(x.split(":", 1)) if ":" in x else (x, "")
               for x in args.models.split(",") if x]
    lengths = sorted(int(x) for x in args.lengths.split(",") if x)
    key = api_key()
    if not wait_health():
        raise SystemExit("server not healthy")

    results = []
    for model, profile in targets:
        mid = (model + ":" + profile) if profile else model
        print("=" * 70, flush=True)
        print("MODEL:", mid, flush=True)
        unload(model, key)
        time.sleep(3)
        row = {"model": model, "profile": profile, "lengths": []}
        for n in lengths:
            prompt = build_prompt(n)
            try:
                ask(mid, prompt, key, max_tokens=8)
            except Exception as e:
                print("  %d: WARMUP ERROR %s" % (n, str(e)[:120]), flush=True)
                row["lengths"].append({"target_tokens": n, "error": str(e)[:160]})
                continue
            reps, pts, err = [], [], None
            for _ in range(args.reps):
                try:
                    ttft, pt, ct, total = ask(mid, prompt, key, max_tokens=args.max_tokens)
                    if ttft is None:
                        err = "server reported no TTFT"
                        continue
                    reps.append(ttft)
                    pts.append(pt)
                except urllib.error.HTTPError as e:
                    try:
                        body = json.loads(e.read().decode("utf-8", "ignore"))
                        err = str(body.get("detail") or body)[:200]
                    except Exception:
                        err = "HTTP %d" % e.code
                    break
                except Exception as e:
                    err = str(e)[:160]
                    break
            if reps:
                med = statistics.median(reps)
                entry = {"target_tokens": n, "prompt_tokens": pts[0],
                         "ttft_s": round(med, 2),
                         "runs": [round(x, 2) for x in reps],
                         "prefill_tok_s": round(pts[0] / med, 1) if med else None}
                print("  %6d: TTFT %6.2fs  (prompt %d tok)  prefill %s tok/s  runs=%s"
                      % (n, med, pts[0], entry["prefill_tok_s"], entry["runs"]), flush=True)
            else:
                entry = {"target_tokens": n, "error": err}
                print("  %6d: FAILED - %s" % (n, err), flush=True)
            row["lengths"].append(entry)
        results.append(row)

    data = {"date": time.strftime("%Y-%m-%d"), "metric": "time_to_first_token",
            "note": "one untimed warmup per length; median of --reps timed runs",
            "results": results}

    lines = ["# Time to first token across context lengths", "",
             "- **Date:** " + data["date"],
             "- **Metric:** server time_to_first_token, after one untimed warmup per length",
             "- **Repetitions:** %d per length, median reported" % args.reps, "",
             "| Model | Target tokens | Prompt tokens | TTFT (s) | Prefill (tok/s) | Runs |",
             "| :--- | ---: | ---: | ---: | ---: | :--- |"]
    for r in results:
        name = "`" + r["model"] + "`" + ((" (`" + r["profile"] + "`)") if r["profile"] else "")
        for e in r["lengths"]:
            if "ttft_s" in e:
                lines.append("| %s | %d | %d | **%s** | %s | %s |"
                             % (name, e["target_tokens"], e["prompt_tokens"],
                                e["ttft_s"], e["prefill_tok_s"], e["runs"]))
            else:
                lines.append("| %s | %d | - | FAILED: %s | - | - |"
                             % (name, e["target_tokens"], e["error"]))
            name = ""
    report = "\n".join(lines) + "\n"
    print("\n" + report)
    if args.out:
        open(args.out, "w").write(report)
        print("wrote " + args.out)
    if args.json_out:
        json.dump(data, open(args.json_out, "w"), indent=2, ensure_ascii=False)
        print("wrote " + args.json_out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
