# `docs/overview/` — what was measured

**Türkçe:** [TR](README.tr.md)

The benchmark in one page, and the background needed to read the numbers.

- [`README.md`](README.md) — machine, method, headline result.
- [`BACKGROUND.md`](BACKGROUND.md) — what oMLX is, and why the measurements look the way they do.

## The one-paragraph version

Sixteen local LLMs — eight 4-bit MLX builds, two 8-bit and six oQ mixed-precision —
were served by [oMLX](https://omlx.ai) **0.8.5** and re-checked on **0.8.6rc2** (2026-12-16; the 2026-12-17 campaign ran on it too; the 2026-12-19 Muse-Glimmer campaign ran on **0.8.7**, the 2026-12-25 NemoChonk campaign on **0.8.9** — 0.8.2 for the 2026-11-22 campaign, 0.7.3 for 2026-11-11)
on an **Apple M1 Max with 64 GB** of unified memory running **macOS
27.2.1** (27.3 for the 2026-12-17 and 2026-12-19 campaigns). Each model was unloaded, loaded on demand, warmed up, then asked the
same English and Turkish prompt twice. Throughput was
`completion_tokens / wall_time`. The fastest model on the standard sweep was **Qwen3.6-35B-A3B** at
**73.4 tok/s** average; **Qwen4-35B-A3B-oQ4e-mtp** generates code faster still
(**91.9 tok/s** with MTP, re-measured 2026-12-09), and the slowest was **Devstral-Small-2** at **12.4 tok/s**. Muse-Glimmer-1.5-30B (2026-12-19) sits in the same slow band at **18.2–18.8 tok/s**, and its 220-token sweep is spent in the reasoning trace rather than an answer; NemoChonk-Nano-95B (2026-12-25) is a 57 GB reasoning MoE at **30.2 tok/s** (34.2 on code) that needed the memory guard raised to load.
Full numbers are in [`../reference/RESULTS.md`](../reference/RESULTS.md).

## Why this exists

Two questions motivate the repository:

1. **How fast is a single Apple M1 Max actually, on a 35B-class MoE model, with a
   tuned server?** The headline answer — around 60–73 tok/s for the fast
   MoE models — is what makes local agentic coding practical on this hardware.
2. **Which of the locally installed models are uncensored, and by which method?**
   Several are abliterated ("heretic") builds. The repository documents that
   classification with source evidence, in
   [`../reference/MODELS.md`](../reference/MODELS.md).

## What this is not

- It is **not** a model-quality leaderboard. Throughput says nothing about
  reasoning, coding or instruction-following quality.
- It is **not** a comparison against cloud APIs or other hardware. Every number
  is one machine, one server version, one prompt pair.
- It is **not** a tuning guide for other Apple chips. An M1 Max has ~400 GB/s of
  memory bandwidth; an M3 Ultra has several times that, so the relative ranking
  may hold while the absolute numbers do not.
