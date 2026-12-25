# benchmarks

The dated report the throughput sweep writes — the raw output behind the numbers
in [`../docs/reference/RESULTS.md`](../docs/reference/RESULTS.md) and
[`../README.md`](../README.md).

| File | Produced by | What it shows |
| :--- | :--- | :--- |
| [`2026-11-11-m1max.md`](2026-11-11-m1max.md) | `scripts/measure/benchmark.py` | Decode throughput (tok/s) in EN and TR, two reps per language, with load time |
| [`2026-11-22-m1max.md`](2026-11-22-m1max.md) | `scripts/measure/benchmark.py` | The three-model campaign (Kimi-Linear, GLM, Inkling) at two temperatures with Inkling MTP on/off, plus its code, grammar, long-context, repository-analysis and hallucination results |
| [`2026-12-05-m1max.md`](2026-12-05-m1max.md) | `scripts/measure/benchmark.py` and direct three-run timing | Qwen4-35B-A3B-oQ4e-mtp with MTP on and off: why its short sweep is noise, the three-run code-generation medians (+22% with MTP), memory, Trust Remote Code, and the full capability set |
| [`2026-12-09-m1max.md`](2026-12-09-m1max.md) | `scripts/measure/benchmark.py` and direct three-run timing | Qwen4 re-measured on revision `b2ba2a3`: 91.9 vs 66.9 tok/s on 400-token code (+37.4%), greedy output identity 4/4, and a second short sweep that again inverted the MTP order |
| [`2026-12-16-m1max.md`](2026-12-16-m1max.md) | `scripts/measure/profile-compare.py` and `mtp-identity-test.py` | Qwen4 re-checked on oMLX 0.8.6rc2 in two profile orders: 90.4 vs 66.7 tok/s on 400-token code (+35.5%), no measurable change against 0.8.5, greedy identity still 4/4 |
| [`2026-12-17-m1max.md`](2026-12-17-m1max.md) | `scripts/measure/profile-compare.py` and the capability suite | Qwen4 oQ3h against oQ4e (85.5 vs 89.1 tok/s clean pass; MTP +28.3% on oQ3h, identity 4/4) and Inkling oQ4h (MTP slower: 40.1 vs 42.4 tok/s, identity 4/4 at a 1024-token cap), with coding, grammar, context, repo, TTFT and hallucination for both |
| [`2026-12-19-m1max.md`](2026-12-19-m1max.md) | `scripts/measure/benchmark.py`, `ttft-test.py` and the capability suite | Muse-Glimmer-1.5-30B-MLX-4bit on oMLX 0.8.7 in two reasoning profiles (`glimmer` low/192, `glimmer-high` xhigh/1024): coding 56/56 both, grammar 3/3, context 3/3, repo 8/12 vs 0/12 at the cap, hallucination 3% vs 2%, ~18–19 tok/s; the 220-token sweep is all reasoning and no answer |
| [`2026-12-25-m1max.md`](2026-12-25-m1max.md) | `scripts/measure/benchmark.py`, `profile-compare.py`, `mtp-identity-test.py`, `ttft-test.py` and the capability suite | NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp on oMLX 0.8.9 (`nemo-low`, MTP off control): 57 GB needs `custom` 61 GB guard; coding 56/56, code matrix 4/4, grammar 3/3, context 3/3, repo 8/12, hallucination 0%, ~30 tok/s sweep / 34.2 code, thinking budget 256, MTP identity 2/4 |

> **Note — which report is current.** Each file is dated history, kept as it was
> written. `manifest.json` hashes the pinned campaigns byte-for-byte:
> `2026-11-22-m1max.md` under `report` and `2026-11-11-m1max.md` under
> `archive_report` — the two keys earlier releases pinned — and the newest
> campaign, `2026-12-16-m1max.md`, under `latest_report`, so adding a campaign
> never renumbers the older keys and no report can drift unnoticed.

## Regenerating

```bash
python3 scripts/measure/benchmark.py
```

It writes a dated report to `~/Desktop` by default — or to `--out <file>` — so a
sweep can land directly here. Either way the file needs a running oMLX server with
each model available, so it is **not** part of [`../test/test.sh`](../test/test.sh).

## Why this is separate from `../reference/`

- **`../reference/results.json`** is the machine-readable form — the shape
  [`../scripts/analysis/analyze-results.py`](../scripts/analysis/analyze-results.py)
  reads to build the tables and charts.
- **Here** is the human-readable report as the sweep printed it, kept verbatim
  so a reader can see the run before any processing.

One file per run, named with its date. A re-run does not overwrite an earlier
one: the comparison across dates is part of the record.
