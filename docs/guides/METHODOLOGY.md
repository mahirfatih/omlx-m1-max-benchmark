# Methodology

What was measured, how, and what a number in the table actually means.

## The metric

**Decode throughput**, in tokens per second:

```text
tok/s = completion_tokens / wall_time_seconds
```

`completion_tokens` is read from the server's `usage` field; if the server omits
it, the script falls back to `len(text) // 4`. `wall_time` is measured by the
client around the HTTP request, so it includes network and queueing on the
loopback socket — negligible here, since the server is on the same machine.

This is a **generation** metric. It is *not* time-to-first-token (prompt
processing) and *not* total request latency. A model can be fast at decoding and
slow to start.

TTFT is measured separately, by
[`scripts/measure/ttft-test.py`](../../scripts/measure/ttft-test.py): a fenced
filler document of 8k / 16k / 32k / 60k tokens with a one-line question appended,
one untimed warmup per length, then the server's `time_to_first_token` over three
runs. The table is in the README, and **the two rankings do not agree** — the
fastest code writer here is fourth on the 60k first-token column — which is the
reason both are kept. `max_context_window` is 65536, so 60k is the practical
ceiling; a 100k prompt is refused, not measured.

## The procedure, per model

1. **Unload everything.** Every known model is sent to `/v1/models/<id>/unload`,
   so the measurement does not compete for memory with a previously loaded model.
2. **Warm-up.** A one-token request loads the model into RAM and pays the cold
   load. Its wall time is recorded separately as **load (s)**.
3. **Measure.** The same prompt is sent in **English** and **Turkish**, **twice
   each**. Each response is capped at `max_tokens 220`.
4. **Average.** EN and TR averages are computed over their two reps; the model
   average is over all four.

**The sweep is a smoke test, not the throughput number.** The number this record
quotes for a model is the 400-token code-generation median, kept in the table at
the top of [RESULTS](../reference/RESULTS.md#throughput) and in COMPARISON. At 2–3 s answers the
wall time is dominated by load and scheduling as much as by decode, and the error
is large enough to invert a real ordering: on 2026-12-05 and again on 2026-12-09
the short sweep put Qwen4 **MTP off** ahead of **MTP on** (76.0 against 72.0 on
the second run), while a 400-token generation with three runs each puts MTP on
19.9 tok/s ahead going the other way (66.9 → 91.9). When a model's draft head is
being judged, quote the long generation, not this table. `--reps` sets the number
of repetitions per language; campaigns use 3.

The prompts are fixed and identical across models:

- **EN** — "Write a short technical explanation of about 120 words on how a hash
  table works, then give one small example."
- **TR** — the same request in Turkish.

**Greedy output identity.** A checkpoint that changes only a draft head should
not change what the model says. `scripts/measure/mtp-identity-test.py` tests that
directly: four prompts — prose, code, JSON and Turkish — go through the MTP-on
and MTP-off profiles with `temperature 0`, `top_k 0`, `top_p 1.0`, after an
untimed warmup each, and the returned texts are hashed. Identical hashes and
identical token counts mean the draft bought speed and nothing else. This is what
justifies quoting one model's speed twice with different draft settings as a
comparison of the *same* model.

Using one prompt pair keeps the comparison controlled. It also means the numbers
reflect *this* output length and *this* content; a different prompt length would
move the tokens-per-second figure somewhat, because fixed per-request overheads
amortise differently.

## Settings held constant

| Setting | Value |
| :--- | :--- |
| Context window | 65536 |
| Max tokens | 220 (benchmark cap) |
| Temperature | 0.2 |
| Top-p / Top-k | 0.95 / 20 |
| Repetition penalty | 1.1 |
| Min-p | 0.05 |
| Presence penalty | 0.3 |
| Thinking | off |
| KV cache | 4-bit (turboquant) |
| Model residency | lazy, one at a time, 180 s idle unload |

These match the shipped profiles except for `max_tokens`, which the benchmark
overrides to 220 so that every model stops at the same length.

> **Note — the table describes today's machine, not every run in the record.**
> These are the settings as the server stands now (**oMLX 0.8.9**,
> `max_context_window 65536`; 0.8.7 was the server for the 2026-12-19 campaign,
> 0.8.6rc2 for the 2026-12-16 and
> 2026-12-17 campaigns). The 2026-11-11 campaign was measured on **oMLX
> 0.7.3** with a **32768** window; [`../../benchmarks/2026-11-11-m1max.md`](../../benchmarks/2026-11-11-m1max.md)
> keeps those values verbatim as that run's record and is not edited retroactively.

## What varies and what does not

- **Varies:** model architecture (MoE vs dense), active parameter count, weight
  quantization details, tokenizer.
- **Does not vary *within a campaign*:** machine, OS, sampling settings, prompt,
  output cap, concurrency (always one request at a time). The oMLX version is
  constant inside a run but differs *between* the campaigns in this record —
  0.7.3 for 2026-11-11, 0.8.2 for 2026-11-22, 0.8.5 for 2026-12-05 and
  2026-12-09, 0.8.6rc2 for the 2026-12-16 recheck and the 2026-12-17 campaign,
  0.8.7 for the 2026-12-19 Muse-Glimmer campaign, 0.8.9 for the 2026-12-25 NemoChonk
  campaign — so
  cross-campaign numbers are a throughput comparison, not an apples-to-apples
  re-run. Qwen4 also ran with **KV compression off**, so its row is not directly
  comparable with the 4-bit-KV rows of the earlier campaigns.
- **MTP is a per-model switch here.** Only Inkling and Qwen4 ship a draft head.
  Qwen4's was measured both ways; the table's Qwen4 row uses it on.
- **Reasoning cannot be switched off for every model.** Muse-Glimmer-1.5-30B (2026-12-19)
  is a hybrid-reasoning VLM whose template default is `xhigh`; `enable_thinking` is
  ignored. Reasoning tokens are billed to `max_tokens`, so the 220-token sweep cap
  ends inside the reasoning trace and the content comes back empty. Its sweep speed
  (18.2–18.8 tok/s) is a decode floor, and its rows used `thinking_budget` 192 (low)
  and 1024 (xhigh) rather than the "thinking off" above. NemoChonk-Nano-95B
  (2026-12-25) is the same case with a 256-token budget: 30.2 tok/s on the sweep is a
  decode floor, its answer rate is 34.2 tok/s on 700-token code generation, and it
  needed the memory guard raised (`custom` 61 GB) to load.

## What was not running

**No MCP server was loaded during any measurement.** Everything in this record was
taken against the bare oMLX API with a single client request at a time. That
matters for two tools this repository recommends elsewhere:

- **[Context Shrink](https://github.com/mahirfatih/context-shrink-mcp)** was not in
  the path, so no prompt was trimmed or compacted before it reached the server.
  The long-context test sends its document intact and the TTFT test sends a full
  8k–60k prompt; both measure the server receiving exactly what was written.
- **[Plan Lock](https://github.com/mahirfatih/planlock-mcp)** was not loaded, so no
  tool-call sequencing constrained the models. The coding, repository-analysis and
  red-team results are what the model does on its own.

Both are recommendations for *using* these models as agents, written by the author
of this repository. Neither is part of the benchmark, and **no number here depends
on them**. If you run the measurement scripts with an MCP client attached, the
numbers are no longer comparable to these tables.

## Sources of noise

- **Background load.** Any other process using the GPU or memory shifts the
  numbers. The two reps and the EN/TR split are there partly to expose a noisy
  run — a large EN-vs-TR gap on a model that should be symmetric usually means
  interference, not a real difference.
- **Thermal state.** A long session throttles an M1 Max. Runs are kept short
  (one prompt pair per model) to stay within the boost window.
- **Cold vs warm.** Load time is measured once, on the first (cold) request. It
  is not a steady-state number.

## How to read the ranking

The ranking orders models by **decode speed only**. It is not a quality
ranking. The slowest model here — **Devstral-Small-2-24B-Instruct, at 12.4
tok/s** — would be a poor choice for a latency-sensitive loop; it may still be
the right model for tasks where its correctness (it is the one model that
defines every function it is asked for) matters more than speed.
**Qwen3.8-27B-Uncensored** is second-slowest at 18.2 tok/s and is likewise
unsuited to a latency-sensitive loop, though it may be right where its
uncensored behaviour matters more than speed. See
[`CHOOSING-A-MODEL.md`](CHOOSING-A-MODEL.md).
