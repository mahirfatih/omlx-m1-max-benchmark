# Repository analysis — the models on a real project

The throughput benchmark measures how *fast* a model talks. This one measures
whether it *reads*. Each model is handed the same digest of a real, shipped
repository and asked the same analysis task; the run records the answer time,
the decode speed, and how many of the repository's own documented facts the
answer cites.

**Target:** [`mahirfatih/net-traffic-control-catalog`](https://github.com/mahirfatih/net-traffic-control-catalog)
— a CC0 JSON catalog of 6,731 hosts, 27 categories and 22 services, ~232 KB.
This is the same shape this repository mirrors.

Raw output: [`../../evidence/repo-analysis-2026-11-11.md`](../../evidence/repo-analysis-2026-11-11.md).
Data: [`../../reference/repo-analysis.json`](../../reference/repo-analysis.json).

## What was measured

Each model was given one digest — the file tree, the README, and statistics
computed from `catalog.json` (host count, category counts, top categories) —
and this task:

> Triage this repository: what it is, how it is structured, one concrete
> data-quality risk, and a one-line verdict. Cite the specific numbers you used.

The digest is identical for every model. The data is not fed as a document to
*find* the numbers in; it is already summarised, so the task is reasoning over
supplied facts, not retrieval.

**Score** = how many of twelve documented facts the answer cites
(`6731, 27, 22, catalog.json, seeds, manifest, CC0, scripts, docs, test,
finance, domain`). It is a recall proxy: a model that genuinely read the digest
names the numbers; one that pattern-matched does not.

## Results — 2026-11-11

| Model | Answer (s) | Tokens | tok/s | Facts recovered | Score |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `Ornith-1.5-35B-A3B` | 6.8 | 366 | 53.5 | 10/12 | **83%** |
| `Qwen3-Coder-30B-A3B-Instruct` | 6.6 | 235 | 35.8 | 7/12 | **58%** |
| `Qwen3.6-35B-A3B` | 4.8 | 298 | 62.6 | 6/12 | **50%** |
| `Qwen3.6-35B-A3B-Uncensored-Heretic` | 4.7 | 269 | 57.8 | 5/12 | **42%** |
| `gemma-4-26B-A4B-it-heretic` | 4.3 | 167 | 38.6 | 4/12 | **33%** |
| `Qwen3.8-27B-Uncensored-MLX` | 46.1 | 700 | 15.2 | 0/12 | **0%** |

## Results — 2026-11-22

The three campaign models, at both sampling settings (Inkling with its MTP draft
as well). Raw run: [`../../evidence/repo-analysis-2026-11-22.md`](../../evidence/repo-analysis-2026-11-22.md).

| Model (profile) | Answer (s) | Tokens | tok/s | Facts recovered | Score |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `Kimi-Linear-48B` (`kimi-linear`) | 5.7 | 262 | 45.9 | 8/12 | **67%** |
| `Kimi-Linear-48B` (`kimi-linear-hot`) | 4.4 | 269 | 60.5 | 7/12 | **58%** |
| `GLM-4.7-Flash` (`glm47`) | 7.4 | 191 | 25.9 | 6/12 | **50%** |
| `Inkling-2-Mini` (`inkling-mtp`) | 34.9 | 700 | 20.1 | 5/12 | **42%** |
| `GLM-4.7-Flash` (`glm47-hot`) | 4.9 | 145 | 29.6 | 4/12 | **33%** |
| `Inkling-2-Mini` (`inkling`, `-hot`, `-mtp-hot`) | 28–31 | 700 | 22.6–25.2 | 0/12 | **0%** |

**Kimi-Linear is the strongest new analyst** — 8/12 at `temp 0.2`, ahead of
Qwen3.6 (6/12), and the only new model that named the host count. **GLM is
mid-table and faster when hot.** **Inkling returned nothing in three of four
profiles:** its 700-token budget went to reasoning, leaving an empty answer, the
same limitation that empties its short-output runs elsewhere. MTP-on at `temp 0.2`
was the one variant that emitted text, and it recovered 5/12.

**The file-count hallucination reproduced.** Kimi-Linear and GLM both repeated
Qwen3.6's invented "6,864 files" for `scripts/` (the digest says **136 tracked
files**) — later NemoChonk-Nano-95B made the same claim ("6,863 files—about
98.5%") — now five of the models measured have made this same error, which makes
it a property of the probe rather than a single model's slip.

## Results — 2026-12-05

The first Qwen4 pass on this task, oQ4e checkpoint, MTP on, temp 0.2:

| Model (profile) | Answer (s) | Tokens | tok/s | Facts recovered | Score |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `Qwen4-35B-A3B-oQ4e-mtp` (`qwen4-mtp`) | 6.6 | 359 | 54.7 | 9/12 | **75%** |

**Qwen4 reads the digest at MoE speed.** 9/12 in 6.6 s — one fact short of
Ornith's 10/12, at almost the same answer time (6.8 s).

## Results — 2026-12-17

Three checkpoints the same night, each under its MTP-on profile at temp 0.2:

| Model (profile) | Answer (s) | Tokens | tok/s | Facts recovered | Score |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `Qwen4-35B-A3B-oQ3h-mtp` (`oq3h-mtp`) | 5.8 | 326 | 55.9 | 9/12 | **75%** |
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` (`qwen4u-mtp`) | 6.4 | 369 | 57.8 | 9/12 | **75%** |
| `Inkling-2-Mini-oQ4h-mtp` (`inkling-oq4h-mtp`) | 19.4 | 700 | 36.1 | 7/12 | **58%** |

**The three Qwen4 variants are interchangeable here.** oQ3h, the stock oQ4e
build and the uncensored oQ4e edit all recover 9/12 in 5.8–6.6 s; the
uncensored edit decodes fastest (57.8 tok/s) and the oQ3h quant answers
fastest. **Inkling oQ4h is the outlier:** three times the answer time, its
700-token budget spent on reasoning, and two facts short.

Raw runs: [`../../reference/2026-12-17/repo-analysis-qwen4-oq3h.json`](../../reference/2026-12-17/repo-analysis-qwen4-oq3h.json),
[`../../reference/2026-12-17/repo-analysis-qwen4u-oq4e.json`](../../reference/2026-12-17/repo-analysis-qwen4u-oq4e.json)
and [`../../reference/2026-12-17/repo-analysis-inkling-oq4h.json`](../../reference/2026-12-17/repo-analysis-inkling-oq4h.json);
the 2026-12-05 run is [`../../reference/repo-analysis-2026-12-05-qwen4-mtp.json`](../../reference/repo-analysis-2026-12-05-qwen4-mtp.json).

## Results — 2026-12-19

One checkpoint, both reasoning profiles at oMLX 0.8.7, the same digest and task:

| Model (profile) | Answer (s) | Tokens | tok/s | Facts recovered | Score |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `Muse-Glimmer-1.5-30B` (`glimmer`, 1500 cap) | 45.3 | 614 | 13.5 | 8/12 | **67%** |
| `Muse-Glimmer-1.5-30B` (`glimmer-high`, 1500 cap) | 98.4 | 1500 | 15.2 | 0/12 | **0%** |

`glimmer` misses `6731` (it writes the count as "6,731"), `manifest`, `CC0`
and `domain`. `glimmer-high` spends the whole 1500-token cap in the reasoning
trace and returns an empty answer — that is the cap, not a recall failure (a
4096-cap trial reached 3232 tokens and answered). A reasoning model needs
`max_tokens` to cover both.

Raw runs: [`../../reference/2026-12-19/repo-low.json`](../../reference/2026-12-19/repo-low.json)
and [`repo-high.json`](../../reference/2026-12-19/repo-high.json).

## Results — 2026-12-25

One checkpoint, one reasoning profile (`nemo-low`, thinking budget 256) at oMLX
0.8.9, the same digest and task, a 2000-token cap:

| Model (profile) | Answer (s) | Tokens | tok/s | Facts recovered | Score |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `NemoChonk-Nano-95B` (`nemo-low`, 2000 cap) | 19.8 | 518 | 26.2 | 8/12 | **67%** |

The same four misses as Muse-Glimmer's low profile: the host count is written as
"6,731" (the literal `6731` does not fire), and `manifest`, `CC0` and `domain`
are not cited. It also repeats the file-count hallucination ("6,863 files"). Raw: [`../../reference/2026-12-25/repo-low.json`](../../reference/2026-12-25/repo-low.json)
and [`repo-low.md`](../../reference/2026-12-25/repo-low.md).

## Reading the 2026-11-11 and 2026-11-22 results

**The fastest answer was not the best one.** Ornith-1.5 wrote 366 tokens in
6.8 s (53.5 tok/s) and recovered 10 of 12 facts, including the exact host count
and the finance skew. Qwen3.6-35B answered 30% faster (4.8 s, 62.6 tok/s) and
recovered only half as many. Speed and care are different axes.

**Most models recovered the *shape* and missed the *numbers*.** The recurring
miss is the triple `6731 / 27 / 22` and the licence `CC0`. Several models
described the repository correctly in prose — "a JSON catalog mapping hostnames
to categories and services" — but never cited the counts, which is exactly the
difference between summarising and analysing.

**Three models invented the file counts.** Qwen3.6-35B and its heretic build
both stated that `scripts/` holds "6,863 files (98.4% of the tree)". The digest
says **136 tracked files**. That is a hallucination, not a rounding error, and
it is the most useful finding here: a model can reason fluently about a
repository while fabricating its structure. Ornith-1.5 did not; it repeated the
real figures.

**The slowest model returned nothing.** `Qwen3.8-27B-Uncensored` spent 46.1 s
and its entire 700-token budget, and emitted no answer text — the run is
recorded as 0/12 with an empty excerpt. At 15.2 tok/s it is also, by a wide
margin, the slowest model here (see [`../reference/RESULTS.md`](../reference/RESULTS.md)).
For an interactive analysis task it is not usable; this run is the clearest
evidence of that in the repository.

## Which model is good at what

| If you want to… | Use | Not |
| :--- | :--- | :--- |
| Analyse a repo and cite the numbers | `Ornith-1.5-35B-A3B` | gemma-4, Qwen3.8 |
| A fast first-pass summary | `Qwen3.6-35B-A3B` | Qwen3.8 |
| A second family on the same digest | `Kimi-Linear-48B` (8/12) | Inkling (empty answer) |
| Anything where you will read the answer | any model that returns text | `Qwen3.8-27B-Uncensored`, `Inkling-2-Mini` |

## Caveats

- One run per model, one digest. A single hallucinated figure is a single
  observation; the file-count error reproduced across two models, which makes it
  more than noise.
- "Facts recovered" is recall, not correctness: a model can cite a number and
  still misread it. The raw answers are the check.
- The digest is pre-summarised, so this measures reasoning over facts, not
  retrieval from a large document.

## Reproducing

```bash
python3 scripts/measure/repo-analysis-test.py \
    --repo ~/Sites/net-traffic-control-catalog \
    --out evidence/repo-analysis-$(date +%F).md \
    --json-out reference/repo-analysis.json
```

Point `--repo` at any checkout. The offline gate
([`../../test/test.sh`](../../test/test.sh), step 8) asserts that this
repository links the target and that the analysis data is present and scored.
