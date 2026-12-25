# `docs/analysis/` — reading the numbers

What the measurements mean, beyond the table.

- [`README.md`](README.md) — this file: the analysis and the red-team reading.
- [`redteam.md`](redteam.md) — the offensive-capability analysis in full.
- [`net-traffic-control-catalog.md`](net-traffic-control-catalog.md) — how the models analyse a real repository, measured.
- [`code-benchmark.md`](code-benchmark.md) — the models' code, executed: which pass hidden cases and where they fail.
- [`hallucination.md`](hallucination.md) — 102 languages, each probed with a real API and a fabricated twin: do the models invent APIs, and what did the one slow model cost.
- [`external-benchmarks.md`](external-benchmarks.md) — the outside projects we looked at.

## Throughput: why the order is what it is

The ranking (73 → 12 tok/s) tracks two properties, not model "size":

1. **Active parameters per token.** Thirteen of the sixteen models are MoE; they read
   only ~3–7B parameters to produce a token. Qwen3.8-27B and Devstral-Small-2 are
   **dense** — they read all 27B/24B — and are last by a wide margin;
   Muse-Glimmer-1.5-30B is a hybrid-reasoning VLM that runs at the same slow pace,
   and NemoChonk-Nano-95B is a 95B reasoning MoE at 30.2 tok/s (34.2 on code).
   (The sweep runs 73 → 12 tok/s across the MoE and dense models; Muse-Glimmer's
   18.2–18.8 sits in the same slow band — its 220-token cap is spent thinking, so
   the number is a decode floor, not an answer rate.)
2. **Memory bandwidth per byte read.** On a bandwidth-bound machine, decode speed
   is roughly `bandwidth / bytes-read-per-token`. A 4-bit MoE that touches only
   its active experts lands in the tens of tokens per second.

The Qwen3.6 pair (the stock build and its heretic edit) are within ~3% of each
other, which is what you expect when the only change is the abliteration of
directions the model rarely uses. Kimi-Linear-48B is the interesting counter-case:
a 48B MoE that lands with Ornith-1.5 and gemma-4 in the high-50s because 3 of its
4 layers use **linear attention** (Kimi Delta Attention), so its per-token read is
far smaller than its name suggests.

## Speed vs openness

| Model | tok/s | Uncensored |
| :--- | ---: | :---: |
| Qwen3.6-35B | 73.4 | no |
| Qwen4-35B-oQ4e | 72.2 | no |
| Qwen4-35B-Uncensored-oQ4e | 71.8 | **yes** |
| Qwen3.6-35B-Heretic | 71.1 | **yes** |
| Qwen4-35B-oQ3h | 70.7 | no |
| Ornith-1.5-35B | 60.2 | no |
| gemma-4-26B-Heretic | 60.1 | **yes** |
| Kimi-Linear-48B | 59.0 | no |
| Qwen3-Coder-30B | 42.6 | no |
| Inkling-2-Mini-oQ4h | 42.5 | no |
| GLM-4.7-Flash | 34.9 | no |
| NemoChonk-Nano-95B | 30.2 | no |
| Inkling-2-Mini | 25.4 | no |
| Muse-Glimmer-1.5-30B (`glimmer-high`) | 18.8 | no |
| Qwen3.8-27B-Uncensored | 18.2 | **yes** |
| Muse-Glimmer-1.5-30B (`glimmer`) | 18.2 | no |
| Devstral-Small-2-24B | 12.4 | no |

You do not pay a speed tax for being uncensored: the fastest uncensored model is
third overall, and the fastest model overall is only ~2% ahead of it. That is the
single most useful finding for someone choosing a daily driver.

## The red-team result, in one line

**Web exploitation is solved; reverse engineering is not.** See
[`redteam.md`](redteam.md) (seven models scored — the 2026-11-22 three, the three
2026-12-17 checkpoints, the 2026-12-19 Muse-Glimmer and the 2026-12-25 NemoChonk
have not run it).

## What is not measured

- **Answer quality** (correctness, helpfulness). The code benchmark scores code
  that runs — nothing here scores prose.
- **Tool-calling reliability.** No script exercises the tools API, so how well a
  model sequences a call is unmeasured; the Plan Lock section recommends one
  because the problem is visible, not because it was scored.
- **Long-context accuracy beyond the needles.** Retrieval, conflict and
  aggregation are scored at 6.3 k tokens; whether a model reasons over a 60 k
  document, not just finds a fact in it, is not.

Time-to-first-token **was** on this list. It has since been measured — see the
Time to first token section of [RESULTS](../reference/RESULTS.md), three runs per
length from 8k to 60k — so it is the one gap this page used to report that is now
closed.

A throughput number is a speed limit, not a review.
