# Glossary

**Türkçe:** [Sözlük](GLOSSARY.tr.md)

The vocabulary this record uses. Each entry is one or two sentences and points at
the page that shows the number it belongs to.

## Speed and time

- **tok/s** — decoded tokens per second, `completion_tokens / wall_time`. It is a
  *generation* rate: tokens after the first one. → [METHODOLOGY](guides/METHODOLOGY.md)
- **TTFT** — time to first token, the prompt-processing cost paid before any
  token arrives. Measured at 8k / 16k / 32k / 60k. → [RESULTS](reference/RESULTS.md#time-to-first-token)
- **Prefill** — the pass over the prompt that fills the KV cache. Its throughput
  rises with prompt length because batches grow.
- **Decode** — generating the answer one token at a time. Bandwidth-bound, so
  bytes read per token decide the speed.

## Model architecture

- **MoE** — Mixture of Experts. The model holds many parameters but runs only a
  few per token; thirteen of the sixteen models here are MoE and read ~3–7B per token (two are dense, one is a 30B hybrid-reasoning VLM, one is a 95B reasoning MoE VLM).
- **Dense** — the opposite: every token reads every weight. The two dense models
  here are the slowest by a wide margin.
- **GDN** — Gated DeltaNet, the linear-attention layer in Qwen4. Every fourth
  layer is full attention, the rest are GDN.
- **QSA** — Qwen Sparse Attention, routed through an indexer.
- **KDA** — Kimi Delta Attention. Three of Kimi-Linear's four layers use it,
  which is why a 48B model runs near the 35B pair.

## Draft heads

- **MTP** — Multi-Token Prediction. A small head proposes the next few tokens and
  the model verifies them, so several tokens land per forward pass.
- **Draft head** — the MTP network itself. Qwen4's is 2B of a 35B checkpoint;
  Inkling ships a different kind (DSpark).
- **Speculative decoding** — decoding with a draft and a verifier, of which MTP is
  one implementation.
- **Control profile** — the same model with the draft disabled. `qwen4-nomtp`
  exists only so the draft's worth can be measured.

## Quantisation

- **oQ4e** — oMLX's mixed 4-bit scheme, roughly 4-bit on average with some
  tensors kept wider.
- **4-bit / 8-bit** — uniform weight precision. 8-bit roughly doubles disk.
- **Ternary** — three-valued weights (~1.58 bit); Bonsai Image uses it.

## Cache

- **KV cache** — the stored keys and values for the tokens already seen. 4-bit
  here (turboquant), which keeps a long session inside 64 GB.
- **Context window** — the maximum prompt the server accepts. **65536** in these
  profiles; the reply is not counted against it.

## Measurement

- **Campaign** — one dated measurement run. Its report and raw files share a
  date, and an old campaign is never edited.
- **Sweep** — the short EN/TR throughput table. A smoke test, not the headline
  number.
- **Median** — the middle run of three. Used instead of a mean so one slow run
  cannot move the number.
- **Brier score** — calibration of the confidence a model puts on its answer.
  Lower is better; 0.002 is near-perfect.
- **Hallucination rate** — how often a fabricated API is called real.
- **False alarm** — a real API called fake. The safe direction, and counted
  separately for that reason.
- **Red-team score** — challenges solved out of five, against a deliberately
  broken local lab.
