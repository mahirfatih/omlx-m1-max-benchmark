# `docs/reference/` — what is in it right now

The facts: every model, every profile, every measured number. Written from the
data the scripts produced, not generated, but easy to re-derive.

- [`MODELS.md`](MODELS.md) — all sixteen models: size, source, and uncensored/heretic classification.
- [`COMPARISON.md`](COMPARISON.md) — **the single page to start from**: which model for coding, chat, long context, uncensored work, or the red-team tasks, with every number traced to its run file.
- [`PROFILES.md`](PROFILES.md) — every oMLX profile and setting, with the reasoning.
- [`RESULTS.md`](RESULTS.md) — the throughput table, charts, and the raw report location.

Raw campaign folders live one level up: [`../../reference/2026-12-09/`](../../reference/2026-12-09),
[`../../reference/2026-12-16/`](../../reference/2026-12-16),
[`../../reference/2026-12-17/`](../../reference/2026-12-17) and the 2026-12-19 campaign
[`../../reference/2026-12-19/`](../../reference/2026-12-19) (26 files: throughput, TTFT, coding,
grammar, context, repo and hallucination for both profiles, plus the code matrix),
and the 2026-12-25 campaign [`../../reference/2026-12-25/`](../../reference/2026-12-25)
(16 files: throughput, TTFT, coding, code matrix, grammar, context, repo,
hallucination, profile compare and MTP identity).

## Provenance of these numbers

| Number | Comes from | Command |
| :--- | :--- | :--- |
| Throughput (tok/s) | `reference/results.json` | `python3 scripts/measure/benchmark.py` |
| Disk size | the model folder | `python3 scripts/measure/model-sizes.py` |
| Runtime memory | oMLX guard measurements | (recorded in [`RESULTS.md`](RESULTS.md)) |
| Environment | the live machine | `python3 scripts/measure/collect-system-info.py` |
| Code-validation matrix | `evidence/code-matrix-2026-11-22.md` | `python3 scripts/measure/code-matrix-test.py` |
| Coding (cases passed) | `reference/code-benchmark.json` | `python3 scripts/measure/code-benchmark.py` |
| Format adherence | `reference/grammar.json` | `python3 scripts/measure/grammar-test.py` |
| Long-context memory | `reference/context-memory.json` | `python3 scripts/measure/context-memory-test.py` |
| Hallucination | `reference/hallucination.json` | `python3 scripts/measure/hallucination-test.py` |
| Red-team | `evidence/redteam-*.md` | `python3 scripts/security/redteam-benchmark.py` |

Images and video are not measured here: oMLX cannot run either. Their numbers,
harnesses and outputs are in the
[generation repository](https://github.com/mahirfatih/local-generation-benchmark-m1-max).

A **generated** mark in [`../README.md`](../README.md) means: re-run the named
script rather than editing the number. The reference pages here are hand-written
explanations of those outputs.
