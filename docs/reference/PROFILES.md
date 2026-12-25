# Profiles

oMLX keeps model settings in two layers:

- **Global profiles** (`~/.omlx/global_templates.json`) — named setting bundles.
- **Model → profile mapping** (`~/.omlx/model_settings.json`) — which profile each
  model uses, as `active_profile_name`.

The machine-readable snapshot is
[`profiles/omlx-profiles.json`](../../profiles/omlx-profiles.json). Reconcile a
live install with it using `python3 scripts/config/apply-profiles.py`.

## The global profiles

Six global templates now exist. The three original ones are identical except for
`max_tokens`; the 2026-11-22 campaign added one per new model, each a clone of the
`qwen3`/`qwen36-heretic` baseline (64K, 4-bit KV, thinking off, temp 0.2) so the new
models run under the same conditions as the originals.

| Setting | `qwen3` | `qwen36-heretic` | `gemma4-heretic` | `glm47` | `kimi-linear` | `inkling` |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `max_context_window` | 65536 | 65536 | 65536 | 65536 | 65536 | 65536 |
| `max_tokens` | **4096** | 2048 | 2048 | **4096** | **4096** | 2048 |
| `temperature` | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 |
| `top_p` | 0.95 | 0.95 | 0.95 | 0.95 | 0.95 | 0.95 |
| `top_k` | 20 | 20 | 20 | 20 | 20 | 20 |
| `repetition_penalty` | 1.1 | 1.1 | 1.1 | 1.1 | 1.1 | 1.1 |
| `min_p` | 0.05 | 0.05 | 0.05 | 0.05 | 0.05 | 0.05 |
| `presence_penalty` | 0.3 | 0.3 | 0.3 | 0.3 | 0.3 | 0.3 |
| `enable_thinking` | false | false | false | false | false | false |
| `turboquant_kv_enabled` | true | true | true | true | true | true |
| `turboquant_kv_bits` | 4.0 | 4.0 | 4.0 | 4.0 | 4.0 | 4.0 |
| `turboquant_skip_last` | true | true | true | true | true | true |
| `force_sampling` | false | false | false | false | false | false |
| `guided_grammar_enabled` | false | false | false | false | false | false |
| `specprefill_enabled` | false | false | false | false | false | false |
| `mtp_enabled` | false | false | false | false | false | false |
| `dflash_enabled` | false | false | false | false | false | false |

The code-oriented profiles (`qwen3`, `glm47`, `kimi-linear`) use `max_tokens 4096`;
the rest use 2048.

<a id="trust-remote-code--what-the-switch-actually-does"></a>

### ⚠️ Trust Remote Code — what the switch actually does

`trust_remote_code` is a **per-model** switch that lets the MLX loaders execute
**Python that ships inside the model repository** — `modeling_*.py`,
`tokenization_*.py`, a custom chat template, and anything those import. oMLX keeps
it off for every model by default, and only **Qwen4** in this record turns it on:
its tokenizer and chat rendering are `tokenization_qwen4.py` and
`encoding_qwen4.py`, so the model cannot be tokenized correctly without it.

It is not a sandbox and it is not a permission prompt. Once enabled, that code runs
with the same rights as oMLX itself — read files, make network calls, run shell
commands — inside the server process.

**Turn it on only for a repository whose contents you trust**, which in practice
means:

- the weights and the code come from the same source you downloaded from, and you
  know who that is — `mlx-community`, `Qwen`, `zai-org`, `moonshotai` and the other
  official organisations in [`MODELS.md`](MODELS.md) are the trusted set here;
- a **community quant or a fine-tune** (a heretic build, an anonymous oQ upload)
  whose repository carries Python is not the same proposition as an official
  conversion: read the file list first, and prefer a conversion that ships no code;
- it is worth **not** enabling it globally, and worth turning back off after the one
  model that needs it has been measured.

The measured cost of the switch on this machine is zero — Qwen4 cold-loads in
**9.0 s** with it off and **9.0 s** with it on — so there is no speed argument for
leaving it on when it is not needed.

**`qwen4-nomtp` is a control, not a configuration to run.** Dropping the MTP head
costs Qwen4 **37% of its code-generation speed** (66.9 against 91.9 tok/s,
re-measured 2026-12-09) and buys nothing back — accuracy and greedy output are the
same either way. The profile exists so the campaign could measure what the draft
is worth; use `qwen4-mtp`.

**Thinking is off everywhere, in the profile *and* in the model entry.**

A profile value only applies while that profile is active, and OpenCode keeps a
model's own entry as the fallback. Six models had `enable_thinking` unset on the
model entry while their profile carried `false` — fine in the picker, but the
moment a profile is cleared or the entry is saved from the UI, the model falls
back to its own default. For **GLM-4.7-Flash that default is *thinking on***, and
Inkling is the model here that cannot suppress its reasoning trace at all, so the
gap was a real risk on exactly the two models where it cost the most.

At the time of that fix, both layers said the same thing:

- `model_settings.json` carried `enable_thinking: false` and
  `thinking_budget_enabled: false` on every model then in the live config —
  thirteen at the time, sixteen today — including Devstral, GLM, Inkling,
  Qwen3-Coder and Qwen3.8, which
  were missing it.
- All eighteen profiles then in the snapshot carried
  `enable_thinking: false`; the eight that lacked
  `thinking_budget_enabled` (`glm47`, `glm47-hot`, `kimi-linear`,
  `kimi-linear-hot`, `inkling`, `inkling-hot`, `inkling-mtp`,
  `inkling-mtp-hot`) gained it too.

**NemoChonk-Nano-95B (2026-12-25) is the reasoning exception that runs.** Its chat
template maps `enable_thinking: false` to `reasoning_effort = 'low'` and nothing
to 'none' (oMLX's `mistral_large5` path remaps the lower efforts to `low`), so
reasoning cannot be switched off. The two profiles carry `chat_template_kwargs:
{"reasoning_effort": "low"}` plus `thinking_budget_enabled: true`,
`thinking_budget_tokens: 256`: the budget, not the effort name, is what stops the
trace (254 reasoning tokens, then the answer).

Profiles and settings for checkpoints deleted since then (see
[`MODELS.md`](MODELS.md)) have been removed from the live config and from
the snapshot in [`../../profiles/omlx-profiles.json`](../../profiles/omlx-profiles.json);
the tables below are the record of the profiles each campaign ran with.

Verified on the live server: three code requests to `qwen4-mtp` return
`reasoning_tokens = 0` every time, 165 tokens in 2.0 s warm — 82 tok/s, the same
rate as the campaign table. The GLM and Inkling entries were corrected too, but
those two weights are no longer on this machine, so the setting is what gets
tested when they are downloaded again.

**The Qwen4 profiles are the exception on KV compression.** The three `qwen4-*`
profiles carry `turboquant_kv_enabled: false`: the model ships with a 20B n-gram
table and an MTP head, the oMLX build was already tested at 37 GB against a 53 GB
ceiling, and a compressed KV cache would make the MTP draft/verify path harder to
reason about on the first model here that needs it. It is a deliberate omission,
not an oversight; turning it on is a one-line change and was not measured.

### Sampling-variant and MTP profiles (exposed, per model)

Beyond the global templates, some models carry **requestable per-model profiles**
that oMLX exposes as `Model:api_name`, so two sampling regimes can be compared on the
same machine. They are not global templates — they live only on their own model.
The three 2026-11-22 models each have a sampling-variant pair, and Inkling adds an
MTP pair; Qwen4 adds a sampling pair and an **MTP-off control**; `Devstral` has a single exposed profile, derived from the `qwen3`
template but capped at 2048 tokens rather than the template's 4096.

| Model | Profile | Sampling | Notes |
| :--- | :--- | :--- | :--- |
| `Devstral-Small-2-24B-Instruct-2512-8bit` | `devstral` | temp 0.2 | Exposed code profile (2048-token cap); no sampling or MTP variant |
| `GLM-4.7-Flash-8bit` | `glm47` / `glm47-hot` | temp 0.2 / **1.0** | 1.0 is the model card's default |
| `Kimi-Linear-48B-A3B-Instruct-4bit` | `kimi-linear` / `kimi-linear-hot` | temp 0.2 / **1.0** | |
| `Inkling-2-Mini-oQ4e-mtp` | `inkling` / `inkling-hot` | temp 0.2 / **1.0** | MTP off |
| `Inkling-2-Mini-oQ4e-mtp` | `inkling-mtp` / `inkling-mtp-hot` | temp 0.2 / **1.0** | **Lightning MTP on** (bundled DSpark draft) |
| `Qwen4-35B-A3B-oQ4e-mtp` | `qwen4-mtp` / `qwen4-mtp-hot` | temp 0.2 / **1.0** | **MTP on**, Trust Remote Code on, KV compression **off** |
| `Qwen4-35B-A3B-oQ4e-mtp` | `qwen4-nomtp` | temp 0.2 | MTP off — the control the MTP numbers are measured against |
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` | `qwen4u-mtp` / `qwen4u-mtp-hot` | temp 0.2 / **1.0** | **MTP on**, Trust Remote Code on, abliterated build (2026-12-17) |
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` | `qwen4u-nomtp` | temp 0.2 | MTP off — the control; pooled code 76.7 on vs 64.3 off |
| `Qwen4-35B-A3B-oQ3h-mtp` | `oq3h-mtp` | temp 0.2 | **MTP on**, Trust Remote Code on, KV compression **off** (2026-12-17; deleted with the checkpoint) |
| `Qwen4-35B-A3B-oQ3h-mtp` | `oq3h-nomtp` | temp 0.2 | MTP off — the control; pooled code 80.7 on vs 62.9 off |
| `Inkling-2-Mini-oQ4h-mtp` | `inkling-oq4h-mtp` | temp 0.2 | **Lightning MTP on** (bundled DSpark draft), turboquant KV on (2026-12-17; deleted with the checkpoint) |
| `Inkling-2-Mini-oQ4h-mtp` | `inkling-oq4h-nomtp` | temp 0.2 | MTP off — and faster here: pooled code 42.4 off vs 40.1 on |
| `Muse-Glimmer-1.5-30B-MLX-4bit` | `glimmer` / `glimmer-high` | temp 0.2 | **Hybrid reasoning** (2026-12-19, oMLX 0.8.7): `glimmer` is `reasoning_effort low` with `thinking_budget 192` (active); `glimmer-high` is `xhigh` with `thinking_budget 1024`. `enable_thinking` is accepted but ignored by the template; no Trust Remote Code, KV 4-bit, 64K context |
| `NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp` | `nemo-low` / `nemo-nomtp` | temp 0.2 | **Reasoning VLM** (2026-12-25, oMLX 0.8.9): `reasoning_effort low`, `thinking_budget 256`, KV 4-bit, 64K context, no Trust Remote Code; `nemo-low` is MTP on (active), `nemo-nomtp` is the MTP-off control. 57 GB model — loads only with the memory guard at `custom` 61 GB |

## Model → profile

The campaign record, including checkpoints deleted from disk since (see
[`MODELS.md`](MODELS.md)); those rows are no longer in the live config or
the snapshot.

| Model | Profile |
| :--- | :--- |
| `Qwen3-Coder-30B-A3B-Instruct-4bit` | `qwen3` |
| `Ornith-1.5-35B-A3B-MLX-4bit` | `qwen3` |
| `Qwen3.6-35B-A3B-4bit` | `qwen3` |
| `Qwen3.6-35B-A3B-Uncensored-Heretic-MLX-4bit` | `qwen36-heretic` |
| `Qwen3.8-27B-Uncensored-MLX` | `qwen36-heretic` |
| `gemma-4-26B-A4B-it-heretic-4bit` | `gemma4-heretic` |
| `Devstral-Small-2-24B-Instruct-2512-8bit` | `devstral` |
| `GLM-4.7-Flash-8bit` | `glm47` |
| `Kimi-Linear-48B-A3B-Instruct-4bit` | `kimi-linear` |
| `Inkling-2-Mini-oQ4e-mtp` | `inkling` |
| `Qwen4-35B-A3B-oQ4e-mtp` | `qwen4-mtp` |
| `Qwen4-35B-A3B-oQ3h-mtp` | `oq3h-mtp` |
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` | `qwen4u-mtp` |
| `Inkling-2-Mini-oQ4h-mtp` | `inkling-oq4h-mtp` |
| `Muse-Glimmer-1.5-30B-MLX-4bit` | `glimmer` (active), `glimmer-high` |
| `NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp` | `nemo-low` (active), `nemo-nomtp` |

## Global settings (not per-profile)

| Setting | Value | Where |
| :--- | :--- | :--- |
| Host / port | `127.0.0.1:8000` | `settings.json` → `server` |
| Idle unload | 180 s | `settings.json` → `idle_timeout` |
| Memory guard | enabled, tier `aggressive`, soft 0.85, hard 0.95; `custom` 61 GB for the 2026-12-25 NemoChonk load (57 GB model — the `aggressive` dynamic ceiling was 43.96 GB) | `settings.json` → `memory` |
| Model residency | lazy, `is_pinned = false` for all models | `model_settings.json` |
| Max concurrent requests | 1 | `scheduler` |

A sanitized example of the global settings is in
[`config/settings.example.json`](../../config/settings.example.json). **API keys
are never included**; the example uses the placeholder `REPLACE_WITH_YOUR_KEY`.

## Why these settings

- **64K context + 4-bit KV cache.** The KV cache is the thing that grows with
  context. Quantizing it to 4-bit (turboquant) keeps the runtime footprint around
  ~17–37 GB per model (Qwen4 at 37 GB and the 8-bit GLM sit at the top of that range), which is what lets
  the memory guard accept a load on a
  64 GB machine instead of rejecting it. NemoChonk (57 GB) is the exception: it
  needs the guard at `custom` 61 GB (its ~56 GB is the largest footprint here).
- **`trust_remote_code` is per model, and only Qwen4 sets it.** The switch lets
  the loaders execute Python that ships inside the model repository. Qwen4 needs it
  for its tokenizer and chat rendering; the other fifteen models keep it off. The
  measured effect on cold load was zero (9.0 s with it off, 9.0 s with it on).
- **`is_pinned = false` everywhere.** Pinning would load models at startup and
  spike RAM before any request arrives. Lazy loading plus a 180 s idle unload
  means the common case — one model in use — costs one model's memory.
- **`temperature 0.2`, `presence_penalty 0.3`, `repetition_penalty 1.1`.** Low
  temperature for stable code, mild repetition pressure against loops, and a
  small presence penalty against verbatim reuse.
- **Thinking off.** Reasoning-token overhead is off by default here for
  predictable latency; enable it per-request if a task needs it.
- **`max_tokens 4096` on `qwen3`.** Coding tasks emit whole files; chat does not,
  so the heretic profiles stay at 2048.

<a id="long-prompts--context-shrink"></a>

## Long prompts — Context Shrink

64K context is a deliberate speed/memory trade-off, so a long session can still
end with the server refusing the request:

```text
Prompt is too long: 39514 tokens > 32768 maximum context length
```

Raising `max_context_window` moves that wall but does not remove it, and it costs
prefill time and KV cache. If you would rather keep 64K, use
[Context Shrink](https://github.com/mahirfatih/context-shrink-mcp),
an MCP server that measures the context before the request and either drops the
oldest messages or compacts them into a summary when the estimate crosses the
limit:

| Tool | What it does |
| :--- | :--- |
| `estimate_context` | Approximate token count, remaining budget and `should_trim` |
| `trim_context` | Returns the message list with the oldest messages dropped |
| `compact_context` | Returns the list with the oldest messages replaced by a summary |

`compact_context` summarises with the local model through the OpenAI-compatible
endpoint, accepts a summary the caller wrote (no model call), or returns the
`summary_prompt` for the caller to run it in two steps.

It is plain Python and runs with the system `python3`
(`pip install mcp`), so it works beside `omlx-server` on the same Mac. Two
numbers must line up with this repository's profile, or the guard and the server
disagree:

- **Context Shrink's own window.** Its built-in default is `32768`; pin it to
  this profile with `--max-context 65536` (or
  `CONTEXT_SHRINK_MAX_CONTEXT_TOKENS=65536`). `keep_last` defaults to `8`.
- **OpenCode's window.** OpenCode plans its auto-compaction from the provider's
  `limit.context`, so the oMLX provider entry must also carry
  `"limit": { "context": 65536, "output": 4096 }` — equal to
  `max_context_window`, with `output` no larger than the profile's `max_tokens`.

> **Measured, oMLX 0.8.2, 2026-12-03. Treat the two numbers as independent.**
> `max_context_window` bounds the **prompt**, not the prompt plus the reply.
> The boundary was found by varying the prompt size against a live server:
>
> | Prompt tokens | `max_tokens` | Prompt + reply | Result |
> | ---: | ---: | ---: | :--- |
> | 52 000 | 4096 | 56 096 | ✅ answered |
> | 60 012 | 8192 | 68 204 | ✅ answered |
> | 64 012 | 4096 | 68 096 | ✅ answered |
> | 65 000 | 8192 | 73 192 | ✅ answered |
> | 66 012 | 4096 | 70 108 | ❌ `Prompt is too long: 66012 > 65536` |
> | 100 012 | 4096 | 104 108 | ❌ `Prompt is too long: 100012 > 65536` |
>
> The decisive detail is the third column: every accepted row has a prompt +
> reply total **above** 65 536, the largest reaching 73 192. Had the reply counted
> against the ceiling, those rows would have been rejected. Only the prompt is
> compared, and the wall sits exactly at 65 536 — 64 K passes, 66 K does not.
>
> So **do not lower `limit.context` to reserve space for `output`** — that
> throws away window for nothing. An earlier version of this note implied
> `context + output` had to fit into `max_context_window`; setting
> `context: 49152` "to leave room" for 8 192 was based on that and is wrong.
> Likewise a large `limit.output` never triggers `Prompt is too long`; the server
> clamps `max_tokens` silently (`max_tokens: 999999` is accepted on a 13-token
> prompt without error). `output` should still not exceed the profile's
> `max_tokens`, but only so OpenCode does not reserve a budget the server cannot
> fill.

The full OpenCode configuration (provider and MCP entries side by side) is in
[Context Shrink's README](https://github.com/mahirfatih/context-shrink-mcp#a-real-setup-this-projects-development-machine).

## Changing a profile

Either edit it in the oMLX dashboard, or change
[`profiles/omlx-profiles.json`](../../profiles/omlx-profiles.json) and run:

```bash
python3 scripts/config/apply-profiles.py --apply
~/.omlx/bin/omlx stop; sleep 4; ~/.omlx/bin/omlx start
```

`--apply` backs up each live file first (`<file>.bak-<timestamp>`). Run without
`--apply` for a dry-run diff, or with `--check` to exit non-zero when the live
configuration has drifted from the snapshot.

## Image and video — a separate repository

**oMLX serves text and nothing else.** It has no profile for an image or a video
model, because it cannot run one — images go through
[mflux](https://github.com/filipstrand/mflux) (and
[mlx-gen](https://github.com/lpalbou/mlx-gen) for two of them) and video through
[VideoX-Fun-mlx](https://github.com/dgrauet/VideoX-Fun-mlx) and mlx-gen. Keeping
them out of `profiles/omlx-profiles.json` is deliberate: `apply-profiles.py` writes
the oMLX snapshot to `~/.omlx/`, and an image or video entry there would be applied
to a server that cannot run it.

Those layers have their own profile files, their own harnesses and their own
documentation, all in:

### → [**mahirfatih/local-generation-benchmark-m1-max**](https://github.com/mahirfatih/local-generation-benchmark-m1-max)

| Layer | Profile file (there) | What it sets |
| :--- | :--- | :--- |
| Image (mflux / mlx-gen) | `profiles/mflux-profiles.json` | `klein-q4`, `klein-q8` (4 steps), `anima-turbo-q8` (8), `z-image-turbo-q4` (9), `klein-base-q8` (20), `flux3-klein-q8` (16), and the mlx-gen pair `ernie-image-turbo-q8` / `qwen-image-4bit`; `bonsai-image-ternary-2bit` is recorded but does not run on mlx-gen 0.38.0 |
| Video (VideoX-Fun-mlx / mlx-gen) | `profiles/video-profiles.json` | `cogvideox-fun-1.5-5b-inp-q4`, `cogvideox-fun-1.5-5b-inp-q8`, `wan22-ti2v-5b-q8` |

Both links above are relative to that repository, not to this one — no image or
video profile file exists here.

## Running these yourself

The tables above describe the settings; these are the commands. oMLX runs on one
GPU, and so do the image and video tools — **never run two GPU jobs at once**,
text included. The image and video harnesses check this themselves (they refuse
to start next to another job), but if you are typing by hand, that is on you.

### Text — oMLX

Profiles are applied through oMLX, not through a flag. Point the client at
`http://127.0.0.1:8000/v1` and select the model; oMLX picks the profile from the
model → profile map above.

```bash
curl -s http://127.0.0.1:8000/v1/chat/completions \
  -H "Authorization: Bearer $OMLX_KEY" -H 'Content-Type: application/json' \
  -d '{"model":"Qwen3.6-35B-A3B-4bit",
       "messages":[{"role":"user","content":"hello"}],
       "max_tokens":220,"temperature":0.2}'
```

Reconcile a live install with the committed snapshot:

```bash
python3 scripts/config/apply-profiles.py            # dry-run diff
python3 scripts/config/apply-profiles.py --check    # non-zero if drifted
python3 scripts/config/apply-profiles.py --apply    # write, with a .bak first
```

### Image and video — mflux and VideoX-Fun-mlx

The commands for the two generation layers are in
[the generation repository](https://github.com/mahirfatih/local-generation-benchmark-m1-max),
beside their profiles: `mflux-generate-flux2` and `mflux-generate-flux3` (plus
`mlxgen` for the ERNIE and Qwen image models) for images, and `mlxgen` /
`quick_infer.py` for video, each with the settings that produced the committed
outputs.
