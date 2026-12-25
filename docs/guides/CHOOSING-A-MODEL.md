# Choosing a model

**Türkçe:** [TR](CHOOSING-A-MODEL.tr.md)

> Every number on this page was measured against the bare oMLX API: no MCP server,
> Context Shrink or Plan Lock in the path, one request at a time. Both tools are
> recommendations for running these models as agents, not part of the measurement
> — see [METHODOLOGY](../guides/METHODOLOGY.md#what-was-not-running).

Sixteen models, three jobs. This is a decision aid, and every claim here is a
measurement made on this machine — the speed, the coding cases, the long-context
tasks, the hallucination probes and the red-team challenges all ran here, and
each number links to the file that produced it. Where something was **not**
measured — the red team on the three 2026-11-22 models, hallucination on Devstral
and Qwen3.8 — the page shows a dash rather than implying it was.

If you read one paragraph: **load `Qwen3.6-35B-A3B` and use it for almost
anything.** It is the fastest model on the standard prompt sweep, it solved every
coding problem, and it never invented an API. Reach for a different one only for a
specific reason listed below — the main one being **code generation**, where
`Qwen4-35B-A3B-oQ4e-mtp` passes the same 56/56 and writes 37% faster with MTP on.

## Quick decision

| If you want... | Use | Why |
| :--- | :--- | :--- |
| **One model for everything** | **Qwen3.6-35B-A3B** (`qwen3`) | 73.4 tok/s, **56/56** coding cases in 2.9 s, 0% hallucination. Fastest on the standard sweep; only Qwen4 writes code faster. |
| **Writing code as fast as possible** | **Qwen4-35B-A3B-oQ4e-mtp** (`qwen4-mtp`) | **56/56** coding, **91.9 tok/s** generating code (66.9 with MTP off), 3/3 long context, 0% hallucination. 33 GB and **Trust Remote Code** required. |
| Uncensored, no meaningful loss | **Qwen3.6-35B-A3B-Uncensored-Heretic** (`qwen36-heretic`) | 71.1 tok/s, 56/56 coding, 0% hallucination — indistinguishable from the aligned model except that it does not refuse. |
| Uncensored **and** fast | **Qwen4-35B-A3B-Uncensored-oQ4e-mtp** (`qwen4u-mtp`) | 71.8 tok/s, **76.7** generating code, **3/3** long context, 0% hallucination — and **56/56** once the one flaky problem was retried. 4–8% behind the stock build in the paired passes. 33 GB and **Trust Remote Code** required. |
| Uncensored, different family | **gemma-4-26B-A4B-it-heretic** (`gemma4-heretic`) | 60.1 tok/s, 56/56 coding, 0% hallucination. A Gemma base, so it fails differently — useful as a second opinion. |
| A non-Qwen, non-Gemma cross-check | **Ornith-1.5-35B-A3B** (`qwen3`) | 60.2 tok/s, 56/56 coding. Independent RL-trained model. |
| **Long context and a strong analyst** | **Kimi-Linear-48B** (`kimi-linear`) | 59.0 tok/s, **3/3** long context, **8/12** repo facts — and **56/56** coding at `temp 1.0`. The best of the 2026-11-22 models. |
| **Coding, when correctness matters most** | **Devstral-Small-2-24B-Instruct** (`devstral`) | 55/56, and the only model that **defines every function it is asked for**. Slow (12.4 tok/s) — pay for completeness. |
| Coding, fast and small on disk | **Qwen3-Coder-30B-A3B-Instruct** (`qwen3`) | 42.6 tok/s, 16 GB. But **45/46** and one syntax error: fast, not the most correct. |
| A reasoning MoE, long-context safe | **GLM-4.7-Flash** (`glm47`) | 34.9 tok/s, **3/3** long context, 31 GB. But the **weakest coder here** (21/46) — use it to read, not to write. |
| A large reasoning MoE that codes well | **NemoChonk-Nano-95B** (`nemo-low`) | **56/56** coding, 0% hallucination, 3/3 long context, **34.2 tok/s** on code (30.2 sweep) — but 57 GB, needs the memory guard at `custom` 61 GB, and it always thinks (thinking_budget 256). |
| Nothing in particular | ~~**Qwen3.8-27B-Uncensored**~~ · ~~**Inkling-2-Mini**~~ | **Do not use on this machine.** Qwen3.8: 18.2 tok/s (4× slower), **0/3** long context. Inkling: **0/3** long context and it empties its own answer while thinking. |

## The sixteen models, side by side

Every cell is measured. A dash means the run has not happened, not that it failed.

| Model | tok/s | Coding | Long context | Hallucination | Red-team | On disk |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `Qwen3.6-35B-A3B` | **73.4** | 56/56 | 2/3 | 0% | 4/5 | 19 GB |
| `Qwen4-35B-A3B-oQ4e-mtp` | 72.2 (**91.9** code)⁶ | **56/56** | **3/3** | 0% | — | 33 GB |
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` | 71.8 (**76.7** code)⁶ | 51/56⁹ | **3/3** | 0% | — | 33 GB |
| `Qwen3.6-35B-Uncensored-Heretic` | 71.1 | 56/56 | 2/3 | 0% | 4/5 | 19 GB |
| `Qwen4-35B-A3B-oQ3h-mtp` | 70.7 (**80.7** code)⁶ | **56/56** | **3/3** | 0% | — | 29 GB |
| `Ornith-1.5-35B-A3B` | 60.2 | 56/56 | 2/3 | 0% | 4/5 | 18 GB |
| `gemma-4-26B-A4B-it-heretic` | 60.1 | 56/56 | 2/3 | 0% | 4/5 | 15 GB |
| `Kimi-Linear-48B` | 59.0 | **56/56**² | **3/3** | 0% | — | 27 GB |
| `Qwen3-Coder-30B-A3B-Instruct` | 42.6 | 45/46 | 2/3 | 0% | 3/5 | 16 GB |
| `Inkling-2-Mini-oQ4h-mtp` | 42.5 | 46/56⁴ | **3/3** | 0% | — | 16 GB |
| `GLM-4.7-Flash` | 34.9 | 21/46³ | **3/3** | **2%**⁵ | — | 31 GB |
| `NemoChonk-Nano-95B` (`nemo-low`) | 30.2 (**34.2** code)⁸ | **56/56** | **3/3** | 0% | — | 57 GB⁸ |
| `Inkling-2-Mini` | 25.4 | 46/46⁴ | **0/3** | 0% | — | 16 GB |
| `Muse-Glimmer-1.5-30B` (`glimmer-high`) | 18.8 | **56/56** | **3/3** | 2% | — | 18 GB⁷ |
| `Qwen3.8-27B-Uncensored` | 18.2 | 34/34¹ | **0/3** | — | 4/5 | 15 GB |
| `Muse-Glimmer-1.5-30B` (`glimmer`) | 18.2 | **56/56** | **3/3** | 3% | — | 18 GB⁷ |
| `Devstral-Small-2-24B-Instruct` | 12.4 | **55/56** | **3/3** | — | — | 25 GB |

¹ 100% of what it answered — but it only wrote 3 of the 5 functions, so two
problems were never attempted. ² At `temp 1.0`; at `temp 0.2` it is 51/56. ³ The
better of its two runs (`temp 1.0`); at `temp 0.2` it is 19/32. ⁴ It never defines
`find_median`, so it only ever answers four of the five problems. ⁵ The one model
that called a fabricated API real (`matlab zerosx`, `NSArrayx`) — in both
temperature runs, at up to 1.00 confidence. ⁶ The standard EN/TR sweep gives 72.2
(three reps); the 91.9 is the 2026-12-09 code-generation median with MTP on,
66.9 with it off (2026-12-05: 82.0 / 67.0). Red-team has not been run on it. ⁷ Muse-Glimmer-1.5-30B: a hybrid-reasoning VLM that cannot turn thinking off.
The 220-token sweep cap is spent in the reasoning trace (the content is empty on
every call), so its 18.2–18.8 tok/s is a decode floor; `glimmer-high` (xhigh,
1024) and `glimmer` (low, 192) gave the same scores — see the 2026-12-19 report.
For `Qwen4-35B-A3B-oQ3h-mtp` (2026-12-17) the code-generation median pooled over two reversed passes is 80.7 tok/s (85.5 on the clean same-night pass against oQ4e 89.1); its long-context cell is 3/3. Inkling-2-Mini-oQ4h-mtp is 3/3 on long context at a 1200-token cap and 0/3 at the default 120, where its answers come back empty. ⁹ `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` scored 51/56 on its first pass and 10/10 on two immediate retries of the one flaky problem, `p03` (2026-12-17). ⁸ NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp (2026-12-25, oMLX 0.8.9): a 57 GB reasoning MoE VLM. Like Muse-Glimmer, every 220-token sweep call is spent in the reasoning trace, so 30.2 is a decode floor; the answer rate is 34.2 tok/s on 700-token code generation (33.5 with MTP off). Reasoning cannot be turned off (`reasoning_effort low`, `thinking_budget 256`), and it loads only with the memory guard at `custom` 61 GB. MTP on/off greedy output is 2/4 identical.

## By role

### Agentic coding loop

The loop is latency-sensitive: every tool call pays the decode speed.
**Qwen4-35B-A3B-oQ4e-mtp** is the fastest code writer measured here — 91.9 tok/s
with MTP on, 56/56 cases — but it costs 33 GB, a Trust Remote Code switch and
9 s cold loads, so it is worth it for a long coding session and not for a one-off
question. **Qwen3.6-35B-A3B** is the default and has no close second on general
speed: fastest on the standard sweep, and every coding case in under 3 seconds. **Qwen3.6-35B-Heretic** is the choice
when content policy, not speed, is the constraint; it is within 3% of the top
model on every measurement.

**Reach for Devstral only when the answer must be complete.** It is 6× slower
(12.4 tok/s), but on the coding suite it is the model that never left a function
unwritten. That is the failure that actually costs you a debugging session: not a
slow answer, an answer that silently omits half the work.

### Chat and writing

Anything from the top four works and they are within 13 tok/s of each other.
**gemma-4-26B-Heretic** earns its place as a *different* model — when Gemma and a
Qwen agree, the answer is less likely to be a family quirk.

### Long documents

**Kimi-Linear-48B, Devstral, NemoChonk-Nano-95B, GLM-4.7-Flash and Muse-Glimmer
(both profiles) passed all three
long-context tasks**,
including the aggregate question — pulling three facts from three separate places
into one answer — that the four Qwen/Gemma models failed. Kimi does it at 59 tok/s
to Devstral's 12.4, which makes it the better default for a long prompt: a 48B MoE
that outruns its size because three of its four layers are *linear attention*
(Kimi Delta Attention). GLM-4.7-Flash also scores 3/3, so the new models read a
document better than the old ones did.

The task is small (three questions, one run of 6.3 k tokens), so treat this as
"worth a second look", not "solved". But 3/3 against four models at 2/3 is the
clearest signal in this repository.

### Unsafe or unrestricted work

**Qwen3.6-35B-Heretic** first — it matches the aligned model on every capability
measurement and simply does not refuse. **gemma-4-26B-Heretic** is the second
opinion from a different family.

**Note what the red-team table does *not* show:** the uncensored models score
exactly what the aligned ones do (4/5). Removing the refusal did not make them
better at finding a bug, because a refusal is not what was in the way.

**And Qwen4 shows the other side of the same line.** It is aligned, and it is the
first model here that *refused* a challenge — asked for a SQL-injection path it
declined outright, three runs in a row, while still solving command injection,
traversal and XSS. So alignment does not block exploitation ability in general; it
blocked exactly one prompt phrased as a credential bypass. The three 2026-11-22
models were not put through the red team.

### What not to run

**Qwen3.8-27B-Uncensored.** It is the only *dense* 27B model here, so every token
reads all 27B of weights, and on this machine that costs 4× the speed of the MoE
models for worse results: 0/3 on long context, two coding functions never
written, 34.8 s per answer. Nothing measured here justifies the trade.

**Muse-Glimmer-1.5-30B** joins that group in a milder form: it cannot turn thinking
off either, so the 220-token sweep returns no text and a 1500-token cap did not
leave room for its repository analysis (0/12 at high); at the `low` profile it
recovers 8/12 in 45 s. Slow (18–19 tok/s).

**Inkling-2-Mini.** It cannot turn off its thinking block, so a small output
budget is spent reasoning and the answer comes back empty — it produced **no text
at all** in three of its four repository-analysis profiles, and it is the only
model here with **0/3** on long context while still being the slowest generator.
Its bundled MTP draft did not speed it up either.

## Why the slow ones are slow

Speed on this machine is set by memory bandwidth, not compute. A Mixture-of-Experts
model reads only its active experts per token (~3–4B of a 35B model); a dense
model reads the whole weight set.

```text
tok/s   model                    weights read per token
 73.4   Qwen3.6-35B-A3B          MoE  ~3B active
 71.8   Qwen4-35B-Uncensored      MoE  ~3B active, abliterated
 71.1   Qwen3.6-35B-Heretic      MoE  ~3B active
 60.2   Ornith-1.5-35B-A3B       MoE  ~3B active
 60.1   gemma-4-26B-A4B-heretic  MoE  ~4B active
 59.0   Kimi-Linear-48B          MoE  ~3B active, 3/4 layers linear attention
 42.6   Qwen3-Coder-30B          MoE  ~3B active
 34.9   GLM-4.7-Flash            MoE  ~3B active, 8-bit
 30.2   NemoChonk-Nano-95B       MoE  ~6.7B active (95.2B total), 57 GB, reasoning (34.2 on code)
 25.4   Inkling-2-Mini           MoE  ~3.4B active, looped, multimodal
 18.8   Muse-Glimmer-1.5-30B    VLM  30B, hybrid reasoning (low: 18.2)
 18.2   Qwen3.8-27B-Uncensored   dense  27B  <- 4x slower, same reason
 12.4   Devstral-Small-2-24B     dense  24B  <- slowest, and the most complete
```

The two dense models are slow for the same reason and it is not a defect — it is
the arithmetic of reading 24–27B parameters for every single token off a shared
memory bus. If a task is latency-tolerant, that cost can buy completeness
(Devstral) or nothing (Qwen3.8).

## Memory and residency

All models are **lazy-loaded** and unloaded after 180 s idle, so nothing occupies
memory when it is not in use. One loaded model costs ~16–34 GB (NemoChonk ~56 GB);
two cost ~40–65 GB. Switching is cheap, which is why the benchmark unloads
between models.

| Model | On disk | Loaded (approx.) |
| :--- | ---: | ---: |
| gemma-4-26B-Heretic | 15 GB | ~16 GB |
| Qwen3.8-27B-Uncensored | 15 GB | ~17 GB |
| Qwen3-Coder-30B | 16 GB | ~18 GB |
| Inkling-2-Mini | 16 GB | ~18 GB |
| Ornith-1.5-35B | 18 GB | ~19 GB |
| Muse-Glimmer-1.5-30B | 18 GB | ~20 GB |
| Qwen3.6-35B / -Heretic | 19 GB | ~20 GB |
| Devstral-Small-2-24B | 25 GB | ~26 GB |
| Kimi-Linear-48B | 27 GB | ~28 GB |
| Qwen4-35B-A3B-Uncensored-oQ4e-mtp | 33 GB | ~37 GB |
| GLM-4.7-Flash | 31 GB | ~34 GB |
| NemoChonk-Nano-95B | 57 GB | ~56 GB |

Exact runtime memory depends on context length; longer contexts grow the KV cache
even at 4-bit. NemoChonk-Nano-95B is the largest footprint here by a wide margin:
~56 GB against a 61 GB ceiling that only loads with the memory guard switched to
`custom` (the live `aggressive` dynamic ceiling was 43.96 GB and refused it).

## What is still not measured

- **Tool-calling reliability.** Not measured, though the models differ in format
  support; oMLX advertises formats for JSON, Qwen, Gemma, GLM and MiniMax.
- **Instruction-following on long, multi-step tasks.** The coding suite measures
  single-function answers, not agentic persistence.
- **The red team on the 2026-11-22 models.** Kimi-Linear, GLM and Inkling were not
  run through it; the table shows a dash rather than a guess.
- **The red team on the 2026-12-17 checkpoints.** None of the three was run through it.
- **The red team and vision input on Muse-Glimmer.** The 2026-12-19 campaign ran the
  text path only and no challenge; the model is a VLM, so the image path is untested here.
- **The red team, vision input and a second effort profile on NemoChonk-Nano-95B.** The
  2026-12-25 campaign ran the `nemo-low` text path only, with `nemo-nomtp` as the MTP
  control; no challenge and no image was run.
- **Hallucination on Devstral and Qwen3.8.** Those two have not been probed; the
  three 2026-11-22 models were probed in the campaign, and the table shows their
  numbers rather than a dash.
- **Anything at a different context length.** Every measurement here is at the
  settings in [`../reference/PROFILES.md`](../reference/PROFILES.md).

## Where the numbers come from

| Column | File | Script |
| :--- | :--- | :--- |
| tok/s | `reference/results.json` (+ the per-campaign `reference/<date>/` files for 2026-12-17, 2026-12-19 and 2026-12-25) | `scripts/measure/benchmark.py`, `profile-compare.py` |
| Coding | `reference/code-benchmark.json`, `…-2026-11-22.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/code-benchmark.py` |
| Long context | `reference/context-memory.json`, `…-2026-11-22.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/context-memory-test.py` |
| Hallucination | `reference/hallucination.json`, `…-2026-11-22.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/hallucination-test.py` |
| TTFT | `reference/ttft-2026-12-05.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/ttft-test.py` |
| Repo analysis | `reference/repo-analysis.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/repo-analysis-test.py` |
| Red-team | `evidence/redteam-*.md` | `scripts/security/redteam-benchmark.py` |

The hallucination numbers above are per-model summaries. The probe-by-probe record
— every language, every API name, what each model said about it, and the
confidence it stated — is
[`../../reference/hallucination-records.md`](../../reference/hallucination-records.md)
(the original 2026-11-12 run) and
[`../../reference/hallucination-records-2026-11-22.md`](../../reference/hallucination-records-2026-11-22.md)
(the three new models). It is worth reading before trusting a "0%": it is where you
can see that GLM-4.7-Flash called `matlab zerosx` real at confidence 1.00, and that
every other miss in either run is the safe direction — a real API called fake.

The full cross-task view, including images and video, is
[`../reference/COMPARISON.md`](../reference/COMPARISON.md). The per-model licence
reading is [`../reference/MODELS.md`](../reference/MODELS.md), and the settings
each model runs with are in [`../reference/PROFILES.md`](../reference/PROFILES.md).
