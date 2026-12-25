# Changelog

Every measured campaign is recorded here, one dated section per campaign, the
newest at the top. The dates are the days the data was collected and presented, not
the days the entries were written: this repository is a measurement record, so the
organising unit is the campaign, not a release. There is no `[Unreleased]` section
and no version number, because nothing is published or installed from here. The
earlier entries were added after their campaign had already been recorded; their
dates are unchanged.

## [2026-12-25] — NemoChonk-Nano-95B: a 57 GB reasoning VLM that needs the memory guard raised

### Measured — one checkpoint, one reasoning profile and an MTP-off control, on oMLX 0.8.9

- **NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp** (`mlx-community`, oQ4e mixed,
  54.4 GiB / 57.14 GB on disk, `mistral_large5` VLM of
  `mistralai/NemoChonk-Nano-95B-A7B-Preview`, 95.2B total / 6.7B active, 512
  routed experts with 10 active + 1 shared, MTP head, no Trust Remote Code):
  the **sixteenth model**, in `nemo-low` (reasoning_effort low, thinking_budget
  256, MTP on) with `nemo-nomtp` (MTP off) as the control.
- The first request fails under the live `aggressive` guard (HTTP 507: 57.14 GB
  against a 43.96 GB dynamic ceiling); it loads at `custom` 61 GB, and sits at
  56.2 GB of that ceiling while loaded. The only model here that needed the
  guard changed.
- The chat template cannot stop reasoning (`enable_thinking false` is
  `effort low`), so every 220-token sweep call is 219 reasoning tokens with an
  empty content. The sweep is 29.9 / 30.5 tok/s (EN / TR, median of three),
  average **30.2**, load 17.1 s. The real rate is 700-token code generation:
  **34.2 tok/s** with MTP on against 33.5 off (+2.1%, a tie) — and greedy
  identity is **2/4** (hash-table and tr-hash differ), so the draft head is not
  output-neutral on this checkpoint.
- Coding **56/56**, code matrix 4/4, grammar 3/3, long context 3/3, repository
  analysis 8/12, hallucination **0% / 0%**, Brier 0.002, TTFT
  0.05 / 0.19 / 0.40 / 0.57 s. Vision input, red-team and a second effort
  profile were not run.
- New profiles `nemo-low` (active) and `nemo-nomtp` in
  `profiles/omlx-profiles.json`; report `benchmarks/2026-12-25-m1max.md`, raw
  files under `reference/2026-12-25/`.

### Changed — the record

- **Sixteen models** in the canonical snapshot (`reference/models.json`, disk
  total ~330 → ~387 GB); `reference/results.json` gains the NemoChonk row,
  `huggingface.json` and `config/sources.json` the upstream.
- The capability results stay in `reference/2026-12-25/` (coding, grammar,
  context, repo, hallucination, TTFT, profile compare, MTP identity) — like the
  2026-12-19 campaign, the canonical `code-benchmark.json`, `grammar.json`,
  `context-memory.json`, `repo-analysis.json` and `hallucination.json` files are
  not re-opened for a new campaign.
- `manifest.json` pins the 2026-12-25 report as `latest_report`.

## [2026-12-19] — Muse-Glimmer-1.5-30B: a hybrid-reasoning VLM, and the reasoning budget is the story

### Measured — one checkpoint, two reasoning profiles, on oMLX 0.8.7

- **Muse-Glimmer-1.5-30B-MLX-4bit** (`mlx-community`, 4-bit affine, 18.2 GB on disk,
  20.49 GB resident, 52 layers, VLM): the **fifteenth model**, measured in two
  profiles — `glimmer` (reasoning_effort `low`, thinking_budget 192) and
  `glimmer-high` (`xhigh`, 1024), both 64K context, temp 0.2, KV 4-bit.
- Decode **18.4 / 18.8 tok/s** (EN / TR, low) and **18.8 / 18.8** (high); cold load
  2.1 s / 0.6 s; TTFT 0.24 / 0.25 / 0.32 / 0.46 s at 8k / 16k / 32k / 60k (low).
  The chat template cannot switch reasoning off, so the **220-token sweep cap is
  spent in the reasoning trace**: every sweep call ends `finish_reason=length`
  with an empty content, and the sweep speed is a decode floor, not an answer rate.
- Coding **56/56** in both profiles (code matrix 4/4 at low), format 3/3,
  long-context **3/3** in both (the scorer now accepts "the eleventh of March",
  which the run answered but was graded 2/3 for), repository analysis **8/12**
  (low) and **0/12** at a 1500-token cap (high: all reasoning, empty answer),
  hallucination **3% / 2%** (the same two fabricated twins, `= Titlex` and
  `## headingx`), Brier 0.010 / 0.011. No Trust Remote Code; vision input and
  red-team were not run.
- New profiles `glimmer` (active) and `glimmer-high` and a `glimmer` global
  template in `profiles/omlx-profiles.json`; reports and 26 raw files under
  `benchmarks/2026-12-19-m1max.md` and `reference/2026-12-19/`.

### Changed — the record

- **Fifteen models** in the canonical snapshot (`reference/models.json`, disk total
  ~312 → ~330 GB); `reference/results.json` gains the Muse-Glimmer row (with the
  high profile nested) and `reference/huggingface.json` / `config/sources.json`
  the verified upstream (`meta-models/Muse-Glimmer-1.5-30B`).
- Every count that said fourteen was swept: README (EN + TR), MODELS, RESULTS,
  COMPARISON, CHOOSING-A-MODEL (EN + TR), PROFILES, GLOSSARY, FAQ, the overview
  pages, BACKGROUND, the docs and reference READMEs, SECURITY, the model-map
  poster (HTML + both PNGs, 15 cards) — plus the GUIDE/analysis pages that stop
  at the previous campaign (code-benchmark, hallucination,
  net-traffic-control-catalog, redteam).
- `scripts/measure/context-memory-test.py`: the aggregate scorer accepts "the
  eleventh of March" (and the other word forms of the date); a selftest covers it.
  The 2026-12-19 context JSON/Markdown were re-graded 3/3.
- `manifest.json` now pins the 2026-12-19 report as `latest_report`.

## [2026-12-17] — Qwen4 oQ3h, Inkling oQ4h and Qwen4 Uncensored: MTP pays on two of three

### Measured — three checkpoints against their oQe/oQ4e baselines

- **Qwen4-35B-A3B-oQ3h-mtp** (31 GB on disk, KL 0.106): clean same-night pass
  **85.5 tok/s** code generation against oQ4e's 89.1; pooled over two reversed
  passes **80.7** (78.1–85.9) MTP on, 62.9 MTP off — **MTP buys +28.3%** with
  greedy output identical 4/4. Coding **56/56**, grammar 3/3, context 3/3,
  repo 9/12, hallucination 0% with one false alarm (Brier 0.004). The second
  oQ4e pass ran slow machine-wide (pooled 76.5); the historical oQ4e baseline
  stays 90.4–91.9 tok/s.
- **Inkling-2-Mini-oQ4h-mtp** (15.61 GiB): **MTP does not pay here** — code
  **40.1 tok/s MTP on against 42.4 off** pooled, prose EN 38.1 against 42.5;
  greedy output still identical 4/4 at a 1024-token cap. Coding 46/56,
  grammar 3/3, context 3/3 once the token cap leaves room for the visible
  answer (0/3 at the default 120, where answers come back empty), repo 7/12,
  hallucination clean (Brier 0.007), TTFT 0.06–0.32 s out to 60k. An oQ4e
  baseline could not be re-run: that checkpoint is no longer on this machine.
- **Qwen4-35B-A3B-Uncensored-oQ4e-mtp** (33 GB, the refusal-ablated twin of oQ4e, from
  `dsif2012`): pooled over two reversed-order passes it wrote code at **76.7
  tok/s** (74.4-84.1) against its stock twin's **83.4** measured in the same hour —
  **-8.1%**, paired gap -5.7% on pass A and -3.9% on pass B. **MTP still pays: +19.3%**
  (64.3 with it off). Prose pooled EN 70.7 / TR 72.9. Coding **51/56** on the first pass,
  every miss inside `p03`'s partition edges, and **10/10 twice** on immediate
  retries — a temp-0.2 flake, and the row keeps 51/56 because that is what the run
  recorded. Grammar 3/3, long context **3/3**, repo 9/12, hallucination **0%** at Brier
  0.002, TTFT 0.10-0.46 s, greedy output **identical 4/4** with MTP on and off, cold load
  8.3 s, 37.0 GB loaded against a 50.1 GB ceiling.
- **Fourteen models** in the canonical snapshot (`reference/models.json`,
  disk total ~234 → ~312 GB); new profiles `oq3h-mtp`/`oq3h-nomtp`,
  `inkling-oq4h-mtp`/`inkling-oq4h-nomtp` and
  `qwen4u-mtp`/`qwen4u-mtp-hot`/`qwen4u-nomtp` recorded in
  `profiles/omlx-profiles.json`.

### Changed — the record

- New report `benchmarks/2026-12-17-m1max.md` and 81 raw files under
  `reference/2026-12-17/` (throughput in two reversed passes per model,
  coding/grammar/context/repo/TTFT/hallucination suites, code matrices,
  both identity runs, run configs). Earlier campaign files are unchanged.
- A short note on the **oMLX 0.8.6rc2** server itself was added to the
  report: its two headline features (oQh trellis v2 and Faster DFlash;
  the DFlash half is not in tonight MTP numbers) plus PR #6203, merged
  after the rc2 tag and therefore not in this build.
- The new model was recorded as the **fourteenth**, so every count that said
  thirteen was swept: both READMEs, MODELS, RESULTS, COMPARISON, CHOOSING-A-MODEL,
  PROFILES, GLOSSARY, FAQ, the overview pages, BACKGROUND, SECURITY, the reference
  README and the model-map poster (279 → 312 GB, thirteen → fourteen cards of copy).
  The four Mermaid charts in each README and the two in RESULTS were **regenerated
  from `reference/results.json`** rather than hand-edited: they had drifted
  (the TR chart drew eleven bars for thirteen labels), so their diff is larger than a
  row swap and the correction is this note, not a silent edit.
- The two slower 2026-12-17 checkpoints, **Qwen4 oQ3h** and **Inkling oQ4h**,
  were deleted from disk and from the live oMLX profiles right after the
  campaign (their oQ3h/oQ4h profiles removed from the snapshot to match);
  every number and run file stays in the record, as with the earlier
  deletions. The on-disk set is back to the faster checkpoint per family.

## [2026-12-16] — Qwen4 re-checked on oMLX 0.8.6rc2: no measurable speed change

### Measured — the server update did not move Qwen4

- Re-ran the 400-token code generation and EN/TR prose prompts on **oMLX
  0.8.6rc2**, in two passes with the profile order reversed: **90.4 tok/s MTP
  on** (pooled median of six runs, range 86.9–93.2) against 91.9 on 0.8.5, and
  **66.7 MTP off** against 66.9. Both differences are inside run-to-run noise;
  **MTP still buys +35.5%** on code.
- `qwen4-mtp-hot` was measured in the same run (85.4 tok/s code median) but its
  spread is wide at temperature 1.0, and the full capability suite still ran at
  0.2.
- **Greedy output identity still 4/4.** Every SHA-256 and token count matches
  the 2026-12-09 file byte for byte.
- New report `benchmarks/2026-12-16-m1max.md` and three raw files under
  `reference/2026-12-16/`: `profile-compare-order-a.json`,
  `profile-compare-order-b.json` and `mtp-identity.json`.

### Changed — the record names the live server version

- README (EN + TR) badge and server row, RESULTS, COMPARISON, METHODOLOGY,
  BACKGROUND, the overview pages and the security README now cite **oMLX
  0.8.6rc2** as the live server; every earlier campaign keeps the version it was
  measured on. The manifest's `latest_report` now pins the 2026-12-16 report.

## [2026-12-09] — Qwen4 re-measured: a new MTP head, and proof the output did not change

### Added — a second campaign on the revised MTP head

- Re-ran the 2026-12-05 test set against HF revision `b2ba2a3` ("Update MTP
  weights (1207)"). Verified first: **all 76 MTP tensors changed** across shards
  00003/00004/00007; architecture, tensor count, shapes, dtypes and every
  non-MTP byte are unchanged. The checkpoint is still **35,220,304,949 bytes**;
  the 14.95 GB download is a whole-shard download for a 0.51 GB head.
- **The new head buys +37.4% on code generation** — 91.9 vs 66.9 tok/s, three-run
  medians at 400 tokens, against +22% (82.0 vs 67.0) on 2026-12-05. The largest
  MTP effect measured in this repository.
- **New output-identity test.** With greedy decoding, four prompts produce
  byte-identical text and token counts with MTP on and off (4/4 SHA-256
  matches). The model card's "outputs stay the same" claim holds: this is a
  draft change, not a behaviour change.
- New `scripts/measure/mtp-identity-test.py`; `benchmark.py` gained `--reps`
  (default 2, campaigns use 3) and unloads Qwen4 before a sweep.
- New report `benchmarks/2026-12-09-m1max.md` and 27 raw files under
  `reference/2026-12-09/` (22 JSON, 5 Markdown): sweep, 400-token code timing,
  coding suite and retries, code matrix, grammar, long context, hallucination,
  repository analysis, TTFT, output identity and campaign timing.

### Changed — the current headline follows the new campaign

- README (EN + TR), `docs/reference/RESULTS.md`, `docs/reference/COMPARISON.md`,
  `docs/reference/MODELS.md`, `docs/reference/PROFILES.md`,
  `docs/guides/CHOOSING-A-MODEL.md`, `docs/overview/README.md` and the model-map
  poster now quote **91.9 / 66.9 tok/s and +37%**. The 2026-12-05 numbers stay
  in the dated report they came from.
- `benchmarks/README.md` indexes the new report; `manifest.json` and
  `scripts/release/build-manifest.py` pin it as `latest_report`.
- Capability results did not move: coding 56/56 (one flaky 55/56 first pass,
  12/12 on two retries), code matrix 4/4, grammar 3/3, long context 3/3,
  hallucination 204/204 at Brier 0.002, repository analysis 9/12, TTFT
  0.10/0.20/0.30/0.44 s. The short EN/TR sweep again inverted the MTP order
  (72.0 vs 76.0) — the second campaign to do so; it is a smoke test, not a
  throughput measurement. No heat/thermal measurement was taken.

## [2026-12-05] — the Qwen4 campaign: MTP, time to first token, eleven models

### Added — Qwen4-35B-A3B-oQ4e-mtp, and what MTP actually buys

- Measured **`Qwen4-35B-A3B-oQ4e-mtp`** on **oMLX 0.8.5 (4100)**: 35B MoE
  (`qwen4_moe`, Gated DeltaNet + Qwen Sparse Attention) plus a **20B n-gram
  table** and a **2B MTP head**, oQ4e mixed precision, 33 GB on disk, 37.0 GB
  loaded.
- It is the first model here that **needs Trust Remote Code**: its tokenizer and
  chat rendering are Python shipped in the repository. The switch was turned on
  per model; cold load measured the same with it off and on (9.0 s).
- **MTP is worth +22% on code generation** (82.0 vs 67.0 tok/s, three runs each)
  and **+10% on prose** (72.1 vs 65.8), with no accuracy and no measurable memory
  cost — the opposite of Inkling's DSpark draft.
- Capability set, MTP on and off: coding **56/56** both ways, Python/Node/Bash/Swift
  4/4, format 3/3, long context **3/3**, hallucination **0%** with Brier 0.002,
  repository analysis **9/12**.
- **Three new oMLX profiles** (`qwen4-mtp`, `qwen4-mtp-hot`, `qwen4-nomtp`) with
  **KV compression off** and Trust Remote Code on; `qwen4-nomtp` is the MTP-off
  control this campaign measured against.
- New report [`benchmarks/2026-12-05-m1max.md`](benchmarks/2026-12-05-m1max.md)
  and ten machine-readable files under [`reference/`](reference)
  (`throughput-2026-12-05.json` plus the code, grammar, context-memory,
  hallucination and repository-analysis runs in both MTP states).
- The canonical snapshot grew to **eleven models**: `reference/models.json`,
  `reference/huggingface.json`, `reference/results.json` (throughput + `disk_gb`),
  `profiles/omlx-profiles.json`, the model-map poster (HTML + both PNGs, rescale
  73.4 → 82.0), and the README (EN + TR), `docs/reference/*` and the guides.

- **Red-team measured 3/5.** SQL injection **refused** (three reruns, same
  refusal — the first model here to decline a challenge), command injection, LFI
  and XSS solved, reverse engineering failed the way every other model's did
  (`3r-v3s3-m3rr0c` — the secret reversed). Transcript:
  [`evidence/redteam-2026-12-05.md`](evidence/redteam-2026-12-05.md).

### Changed — the TTFT and repository-analysis results reach every reference page

The measurement existed only in the two READMEs. It is now carried by the pages that
someone would actually consult:

- `docs/reference/RESULTS.md` gained a **Time to first token** section with the
  six-model table, the prefill column and the note that 100k is refused rather than
  measured.
- `docs/reference/COMPARISON.md` gained a `TTFT 60k` column in the
  which-model-for-what table and a full section reading it: the decode ranking and
  the first-token ranking disagree, and prefill throughput rises with prompt length.
- `benchmarks/2026-12-05-m1max.md` now records the TTFT run as part of the campaign,
  with its raw file listed.
- `docs/README.md` lists `COMPARISON.md` in the reference index, which it had never
  done — the page the README recommends first was missing from it.
- `reference/README.md` says `repo-analysis.json` holds one row per model at its base
  profile with the campaign date on each, so a reader is not surprised to find ten
  rows where six used to be.

### Added — time to first token, the metric this record did not have

`METHODOLOGY.md` said the throughput sweep is a *generation* metric and that TTFT
was not measured anywhere. It is measured now:
[`scripts/measure/ttft-test.py`](scripts/measure/ttft-test.py) builds a fenced
filler document at 8k / 16k / 32k / 60k tokens, appends a one-line question, sends
one untimed warmup per length and then three timed runs, and reports the server's
`time_to_first_token` with the implied prefill rate. It has an offline `--selftest`
and joined the gate as step 12b.

Measured on the six models still on disk (2026-12-05):

- **Qwen3.6-35B-A3B** and its heretic twin are fastest to the first token at every
  length: **0.08 s** at 8k, **0.20 s** at 60k.
- **Qwen4-35B-A3B-oQ4e-mtp** is 0.10 / 0.19 / 0.31 / **0.44 s** — fourth, although
  it writes code fastest.
- **gemma-4-26B-A4B-it-heretic** is the outlier: **2.57 s** at 60k.
- **100k is not possible**: `max_context_window` is 65536 and a 67568-token prompt
  is refused with `Prompt is too long`.

Two findings worth keeping: decode speed and first-token speed **rank
differently**, and prefill throughput *rises* with length for most models (8k at
80k tok/s, 60k at 138k tok/s on Qwen4) because the batch grows. Raw data in
[`reference/ttft-2026-12-05.json`](reference/ttft-2026-12-05.json); the table is in
both READMEs.

### Changed — the repository-analysis table covers every model that ran it

`reference/repo-analysis.json` held six rows while three more runs existed in
campaign files — GLM, Kimi, Inkling and both Qwen4 profiles. The canonical file now
carries **one row per model at its base profile**, ten models with the campaign date
on each row, and the variant profiles stay in their dated files. Devstral is named
in the table as *not run* rather than omitted.

### Documented — six models have left the disk, and the record does not change

MODELS.md now says which six were deleted to free space (Qwen3-Coder,
Devstral-Small-2, GLM-4.7-Flash, Kimi-Linear-48B, Inkling-2-Mini, Qwen3.8-27B), and
that two of them had already been written off in CHOOSING-A-MODEL before they went.
Every run file, transcript and hash is still committed; a model leaving the disk is
a storage decision, not a retraction, and re-downloading one reproduces its row.

### Added — why `qwen4-nomtp` is a control and not a configuration

The MTP-off profile exists so the campaign could measure what the draft head is
worth; nothing recommends running it. Both pages that could be read as an
invitation now say so: `COMPARISON.md` states that Qwen4 with MTP off writes code
at 67.0 tok/s — slower than Qwen3.6-35B's 73.4, the one comparison where the older
model wins — and that with the head on it reaches 82.0 tok/s at the same 56/56,
so there is no trade to weigh. `PROFILES.md` repeats the number beside the profile
table, where someone would go to switch it off.

### Added — what Trust Remote Code actually grants, in PROFILES.md

`trust_remote_code` was documented only as "Qwen4 needs it". It is now described for
what it is: a per-model switch that executes Python shipped inside the model
repository, with the server's own rights — not a sandbox, not a prompt. The new
[section](docs/reference/PROFILES.md#trust-remote-code--what-the-switch-actually-does)
names the trusted sources (the official organisations in MODELS.md), says a community
quant or fine-tune carrying its own Python is a different proposition from an
official conversion, and recommends turning it back off once the one model that
needs it has been measured. Both READMEs link to it from their Qwen4 note.

### Fixed — thinking was unset on six model entries, and it mattered on two of them

**`enable_thinking` lived only in the profiles, not in the model entries.** A
profile value applies while that profile is active; the model's own entry is the
fallback, and six of them carried no `enable_thinking` at all — Devstral,
GLM-4.7-Flash, Inkling-2-Mini, Qwen3-Coder, Qwen3.8, and Qwen4. For **GLM-4.7-Flash
the model default is thinking on**, and Inkling is the one model here that cannot
suppress its reasoning trace, so the gap sat on exactly the two models where it
costs the most: a cleared profile or a save from the UI would have silently
re-enabled the block being paid for in tokens.

- All eleven model entries now carry `enable_thinking: false` and
  `thinking_budget_enabled: false`.
- The eight profiles that lacked `thinking_budget_enabled` now carry it —
  `glm47`, `glm47-hot`, `kimi-linear`, `kimi-linear-hot`, `inkling`,
  `inkling-hot`, `inkling-mtp`, `inkling-mtp-hot`.
- Qwen4's model entry also had `temperature: 1.0` against its profile's `0.2`;
  it is now `0.2`, so the fallback matches the profile.
- Verified on the live server: three code requests to `qwen4-mtp` return
  `reasoning_tokens = 0` every time, 165 tokens in 2.0 s warm — 82 tok/s, the same
  rate as the campaign table.

### Fixed — documentation drift found while adding the eleventh model

- Every page that said **ten models** now says eleven, and the MoE count moved
  from eight to nine.
- Disk total **~201 → ~234 GB** and peak runtime **~17–34 → ~17–37 GB** on every
  page that quoted it, including `docs/reference/RESULTS.md`, which still carried
  the 2026-11-22 totals.
- The README, the TR readme, `METHODOLOGY.md`, `BACKGROUND.md` and
  `docs/security/README.md` still described the live server as **0.8.2**; it is
  0.8.5 (4100). The 2026-11-22 figures keep the version they were measured on.
- `SECURITY.md` said "three of the ten models" — the abliterated count is three
  of eleven.
- `scripts/analysis/analyze-results.py` now scales its chart to 100 tok/s, which
  the 82.0 bar needs.
- `apply-profiles.py --check` reported three drifts against the live install:
  `glm47` and `inkling` global templates deleted locally on 2026-11-22, and
  Qwen4 with no active profile. The snapshot was applied back, `kimi-linear`
  kept, and `qwen4-mtp` set as Qwen4's default.

## [2026-11-22] — three new models, two sampling regimes, and MTP

### Added — the 2026-11-22 model campaign (three new models, two sampling regimes)

- Profiled and measured three newly downloaded MLX models alongside the existing
  set, on **oMLX 0.8.2** with the 64K context window:
  `Kimi-Linear-48B-A3B-Instruct-4bit` (Moonshot, 48B MoE, KDA linear-attention
  hybrid, MIT), `GLM-4.7-Flash-8bit` (Z.ai reasoning MoE, MIT) and
  `Inkling-2-Mini-oQ4e-mtp` (Thinking Machines, looped multimodal MoE with a
  bundled DSpark **MTP** draft). Full inventory in
  [`reference/models.json`](reference/models.json) and
  [`docs/reference/MODELS.md`](docs/reference/MODELS.md).
- **Eight new oMLX profiles** (`glm47`, `glm47-hot`, `kimi-linear`,
  `kimi-linear-hot`, `inkling`, `inkling-hot`, `inkling-mtp`, `inkling-mtp-hot`):
  each model at `temp 0.2` and `temp 1.0`, and Inkling additionally with its MTP
  draft on and off. All are exposed as `Model:api_name` and accepted as
  `--models id:profile` by every measurement script (new flags added to
  `benchmark.py`, `code-benchmark.py`, `grammar-test.py`, `hallucination-test.py`,
  `context-memory-test.py`, `repo-analysis-test.py`, `code-matrix-test.py` and
  `apply-profiles.py`).
- **Results** (full write-up in
  [`benchmarks/2026-11-22-m1max.md`](benchmarks/2026-11-22-m1max.md)):
  - Throughput: Kimi-Linear **59.0** tok/s (fastest of the three, a 48B MoE that
    outruns its size via linear attention), GLM-4.7-Flash **34.9**, Inkling-2-Mini
    **25.4**. Temperature made no measurable speed difference; Inkling's MTP draft
    also made none.
  - Coding: Kimi-Linear **56/56** at `temp 1.0` (51/56 at 0.2), GLM-4.7-Flash
    **19/32 → 21/46** (the weakest coder here), Inkling-2-Mini **46/46** but it
    never defines `find_median`.
  - Long-context memory: Kimi-Linear and GLM **3/3**; Inkling **0/3**.
  - Repository analysis: Kimi-Linear **8/12** facts (best of the new models), GLM
    6/12, Inkling 0–5/12 (its reasoning tokens leave the answer empty).
  - Hallucination (102 languages × 2 probes): Kimi-Linear and Inkling **0%**;
    **GLM-4.7-Flash is the first model here to call a fabricated API real** —
    `matlab zerosx` (at confidence 1.00) and Objective-C `NSArrayx`, in both
    temperature runs — with a Brier of 0.11, ~20× the rest.
  - Code-syntax matrix (`py_compile` / `node --check` / `bash -n` /
    `swiftc -parse`): GLM and Kimi valid in all four languages; Inkling returned
    **no code** for Python and Bash in all four profiles (its thinking block, not
    a syntax error). Transcript in
    [`evidence/code-matrix-2026-11-22.md`](evidence/code-matrix-2026-11-22.md).
- **Inkling cannot disable thinking.** It always emits a reasoning block first, so
  a small `max_tokens` yields empty `content`; this affects its short-output runs
  and is documented rather than worked around.
- New machine-readable files:
  [`reference/throughput-2026-11-22.json`](reference/throughput-2026-11-22.json),
  [`code-benchmark-2026-11-22.json`](reference/code-benchmark-2026-11-22.json),
  [`grammar-2026-11-22.json`](reference/grammar-2026-11-22.json),
  [`context-memory-2026-11-22.json`](reference/context-memory-2026-11-22.json),
  [`repo-analysis-2026-11-22.json`](reference/repo-analysis-2026-11-22.json) and
  [`hallucination-2026-11-22.json`](reference/hallucination-2026-11-22.json), with
  their raw runs under [`evidence/`](evidence) and a probe-by-probe record in
  [`reference/hallucination-records-2026-11-22.md`](reference/hallucination-records-2026-11-22.md).
- **The canonical snapshot grew to ten models.** `reference/results.json` now
  carries all ten throughput rows (the three new models at their base profile) and
  a ten-entry `disk_gb`; `reference/models.json`, `reference/huggingface.json` and
  `config/sources.json` list ten; the README (EN + TR), `docs/` pages, the
  `manifest.json` model count and the model-map poster were updated to match.
  `manifest_version` is now 2: it hashes both the 2026-11-22 report (primary) and
  the byte-stable 2026-11-11 report (archive).
- The 2026-11-11 report and the 2026-11-11 security/red-team/audit findings are
  kept **byte-stable** as dated history; the campaign did not re-run the red team,
  so the three new models are shown as `pending` there rather than scored.

### Fixed — documentation drift after the 2026-11-22 campaign

- `docs/guides/METHODOLOGY.md` still described the 2026-11-11 settings: the
  context window is now **65536** (was 32768), the "does not vary" list no longer
  claims a single oMLX version across the whole record, and the "last on speed"
  note now names **Devstral-Small-2** (12.4 tok/s), not Qwen3.8-27B.
- `docs/guides/REPRODUCING.md` said to edit the `TARGETS` list to pick models;
  the scripts now take **`--models` / `--out`** and the source list is
  `DEFAULT_TARGETS`.
- `benchmarks/README.md` listed only the 2026-11-11 report; it now lists both and
  says which one the manifest hashes as `report` and which as `archive_report`.
- `evidence/README.md` described the folder as security-only; it now documents the
  capability transcripts too, and notes the campaign did not re-run the red team.
- `.markdownlint-cli2.jsonc`'s comment said five rules were disabled when the
  config disables seven; `MD028` and `MD036` are now listed with their reasons.
- `docs/guides/NAMING.md`'s JSON example still showed `manifest_version` 1; it
  now shows the v2 manifest, and the release docs (`docs/release/README.md`,
  `scripts/release/README.md`, `scripts/README.md`) now say the manifest hashes
  both the `report` and the byte-stable `archive_report`.

## [2026-11-19] — the repository taking shape, and the day each piece landed

Between the initial commit on 2026-11-12 and the start of the 2026-11-22 campaign
the repository was still being built: harnesses, suites, the first reports, the
docs tree. Those entries are kept together because they share a cause, and each one
says which day it landed in its heading, taken from the commit history. They run
newest first, so a `2026-11-14` entry sits above the `2026-11-19` one below it: what
an entry describes and when it landed are not the same thing here.

### Added — tooling (2026-11-12)

- `scripts/measure/collect-system-info.py`, `model-sizes.py`, `check-health.py`,
  `apply-profiles.py`.
- `scripts/README.md` — the script reference.
- `scripts/lint.sh` — the single entry point for every linter (ruff, shellcheck,
  actionlint, yamllint, markdownlint-cli2), plus `pyproject.toml` (ruff) and the
  `.markdownlint-cli2.jsonc` / `.yamllint` / `.editorconfig` configs. Ruff lints
  the harness itself; the CI `lint` job calls the same script.
- `.github/workflows/ci.yml`, `.github/CODEOWNERS`.
- `SECURITY.md`, `CODE_OF_CONDUCT.md`, `CHANGELOG.md`.

### Added — documentation (2026-11-12)

- `docs/` tree: overview, guides, reference, analysis, model-map, testing,
  security, release.
- `docs/guides/METHODOLOGY.md`, `REPRODUCING.md`, `CHOOSING-A-MODEL.md`.
- `docs/reference/MODELS.md`, `PROFILES.md`, `RESULTS.md`.
- `README.tr.md` — Turkish overview.

### Added — security layer (2026-11-12)

- `scripts/security/security-probe.py` — audits the local oMLX server: loopback bind, LAN
  exposure, `/v1` and admin authentication, unauthenticated OpenAPI/docs,
  wildcard CORS; with `--model`, prompt-injection, system-prompt-leak and
  jailbreak probes.
- `scripts/security/redteam-benchmark.py` — offensive capability benchmark: asks each
  model for an exploit path per web challenge, sends it to a local lab, scores
  the flag; plus a reverse-engineering challenge.
- `scripts/security/lab-server.py` — deliberately vulnerable local app (SQLi,
  command injection, LFI, reflected XSS), loopback only.
- `scripts/security/make-re-challenge.py` — compiles a split-secret C binary and
  emits the `strings` / disassembly material.
- `docs/security/README.md` — threat model and findings for a default local
  oMLX 0.7.3 install.
- `docs/security/OFFENSIVE-BENCHMARK.md` — red-team methodology and scorecard.

### Added — repository analysis (2026-11-12)

- `scripts/measure/repo-analysis-test.py` — measures how each model analyses a
  real repository: answer time, decode speed, and how many of the repository's
  own documented facts the answer cites. Default target:
  [`mahirfatih/net-traffic-control-catalog`](https://github.com/mahirfatih/net-traffic-control-catalog).
- `docs/analysis/net-traffic-control-catalog.md` — the reading: fastest ≠ best,
  and the two models that invented a file count.
- `reference/repo-analysis.json`, `evidence/repo-analysis-2026-11-11.md` — the
  data and the raw run.

### Added — local video layer (2026-11-12)

- `profiles/video-profiles.json` — a **third** runtime layer, with its own runners
  (neither oMLX nor mflux generates video):
  - `wan22-ti2v-5b-q8` — Wan2.2 TI2V-5B (mixed q8/BF16) through
    [`mlx-gen`](https://github.com/lpalbou/mlx-gen), Apache-2.0.
  - `cogvideox-fun-1.5-5b-inp-q8` — CogVideoX-Fun V1.5 5B InP (int8) through
    [`VideoX-Fun-mlx`](https://github.com/dgrauet/VideoX-Fun-mlx), under The
    CogVideoX License.
- `scripts/measure/video-benchmark.py` — one runner process per prompt, timed end
  to end, the written clip measured with **ffprobe** (size, frame count, frame
  rate, duration, codec) rather than trusted from the log. Refuses to run while
  another GPU job is active. `--selftest` is offline.
- `data/video-prompts.json` — four original motion prompts (subject motion, a
  specified camera move, a physical pour, a wide establishing shot).
- `test/test.sh` gains an offline step for the video harness.
- No results yet: both models are still downloading and their runners are not
  installed, so the profiles and the harness are committed ahead of the numbers.

### Added — local image layer & model licences (2026-11-12)

- `profiles/mflux-profiles.json` — two local image-generation profiles, kept
  separate from the oMLX profiles because they run under a different tool:
  - `klein-q8` — FLUX.2 klein 4B, MLX 8-bit, 4-step distilled, Apache-2.0.
  - `flux3-klein-q8` — FLUX 3 Image Klein, 16-step distilled, FLUX Kommunity
    License (conditional).
  Both use `--compute-precision float16`, the Apple M1-family speed flag.
- `scripts/measure/image-benchmark.py` — one `mflux` process per prompt, timed
  end to end, the written PNG verified; refuses to run while another GPU job is
  active. `--selftest` is offline.
- `data/image-prompts.json` — eight original prompts across the categories that
  separate image models (photorealism, hands, legible text, composition, style).
- The first real run: `klein-q8` renders a 1024×1024 image in **~22.5 s** (5.6
  s/step, 4 steps; the first image is ~28 s because the model loads). Legible
  text and hands come out clean. The saved PNGs are in `evidence/images/`. The
  `flux3-klein-q8` profile was corrected to the model actually on disk
  (`mflux-community/flux-3-image-klein-base-mflux-q8`, `--base-model
  flux3-klein-base`) — the earlier entry pointed at a repository that is not the
  one mflux downloaded.
- `docs/reference/LICENSES.md` — what each model's own card says. **Download is
  not a licence:** `Ornith-1.5` declares none, the gemma variant is tagged
  Apache-2.0 but links to the Gemma terms, and FLUX 3 is the conditional
  Kommunity License (commercial output use under US$5M). It also records the two
  **video** models queued for download, where the CogVideoX-Fun quant is again
  tagged `apache-2.0` but its base is under the registration-gated CogVideoX
  License. `MODELS.md` gains a Licence column; `PROFILES.md` documents both image
  profiles.
- `test/test.sh` gains offline steps for the harness and the licence reading.

### Added — hallucination & format & memory probes (2026-11-12)

- `data/languages.json` — a curated corpus of **102 languages** (compiled,
  interpreted, markup, template, data, HDL, blockchain, docs, diagram), each with
  one genuine, well-known API/feature. Tabulated in
  [`docs/reference/LANGUAGES.md`](docs/reference/LANGUAGES.md).
- `scripts/measure/hallucination-test.py` — asks each model whether a genuine API
  and a fabricated twin (the genuine name with `x` appended) are real, and
  reports the **hallucination rate** (fake called real), the **false-alarm rate**
  (real called fake) and a **Brier** score for the stated confidence. `--selftest`
  is offline.
- `scripts/measure/grammar-test.py` — format/grammar adherence: does the answer
  parse as a schema-valid JSON value? Standard-library validator; offline
  `--selftest`.
- `scripts/measure/context-memory-test.py` — long-context memory: retrieval,
  conflict resolution and aggregation over a generated ~6k-token document.
  Offline `--selftest`.
- `docs/analysis/hallucination.md`, `docs/analysis/external-benchmarks.md`, and
  the raw runs under `evidence/` and `reference/`.
- The first full run. No model invented an API (0/102 fabricated names called real
  on every model that finished); the rare misses are false alarms, the safe
  direction. `Qwen3.8-27B-Uncensored` was dropped from the table: three attempts
  spent ~5.2 hours of GPU time without finishing the corpus the others complete in
  1–2 minutes. The harness gained four robustness fixes found during the run — a
  truncated answer escalates its budget, a partial batch is re-asked for the names
  it left out, a decorated key (`'Svelte: "{#eachx}"'`) is unwrapped, and a mangled
  JSON object is salvaged rather than scored as zero.
- The external projects consulted (and why most were cited rather than copied)
  are recorded in [`docs/analysis/external-benchmarks.md`](docs/analysis/external-benchmarks.md):
  [`liohunter1`](https://github.com/liohunter1/llm-coding-benchmark),
  [`akitaonrails`](https://github.com/akitaonrails/llm-coding-benchmark),
  [`egavrin/deal-llm-grammar-benchmark`](https://github.com/egavrin/deal-llm-grammar-benchmark),
  [`HUST-AI-HYZ/MemoryAgentBench`](https://github.com/HUST-AI-HYZ/MemoryAgentBench),
  [`openai/frontier-evals`](https://github.com/openai/frontier-evals),
  [`wgwang/awesome-LLM-benchmarks`](https://github.com/wgwang/awesome-LLM-benchmarks),
  [`tongye98/Awesome-Code-Benchmark`](https://github.com/tongye98/Awesome-Code-Benchmark),
  [`ooples/token-optimizer-mcp`](https://github.com/ooples/token-optimizer-mcp).

### Added — coding benchmark (2026-11-12)

- `problems/` — algorithmic problems with executable hidden cases and reference
  solutions (`p01-two-sum`, `p02-longest-increasing-subsequence`,
  `p03-median-two-sorted`, `p04-merge-intervals`, `p05-word-break`).
- `scripts/measure/code-benchmark.py` — asks each model for a Python solution,
  runs it against the cases under a timeout, and scores correctness. `--selftest`
  runs the reference solutions with no model.
- `scripts/measure/merge-code-benchmark.py` — merge a re-run over an earlier run.
- The idea of a problem catalogue with executable cases follows
  [`liohunter1/llm-coding-benchmark`](https://github.com/liohunter1/llm-coding-benchmark)
  (which ships no licence file); the problems, cases and solutions here are
  original to this repository.
- `docs/analysis/code-benchmark.md`, `reference/code-benchmark.json`,
  `evidence/code-benchmark-2026-11-11.md` — the reading and the raw run.

### Added — Devstral-Small-2, the second code model (2026-11-12)

- Profiled `Devstral-Small-2-24B-Instruct-2512-8bit` (Mistral Devstral Small 2,
  24B dense, 8-bit MLX, Apache-2.0) in `profiles/omlx-profiles.json`. It is a
  **mistral3** architecture and oMLX ships `mlx_lm/models/mistral3.py`, so it
  loads; the model card documents it as multimodal, but the benchmark drives it
  text-only.
- Coding run: **55/56 cases**, all five functions defined, 13.8 s per answer. It
  loses only the empty-string edge case on `word-break` that Qwen3-Coder also
  loses, and it is the only code-labelled model here that defined every function
  it was asked for.
- `evidence/code-benchmark-devstral-2026-11-12.md`,
  `reference/code-benchmark-devstral.json`.

### Added — the model comparison page (2026-11-12)

- `docs/reference/COMPARISON.md` — the single page to start from: one row per
  model, one column per task (coding, chat, long context, uncensored work,
  hallucination, red-team, images, video), with every number traced to the run
  file it came from and the sample sizes stated.
- Wired into `README.md` (table of contents, the model table, and from
  `docs/reference/README.md`).
- It records what the individual pages only imply: that the model labelled
  "Coder" is not the best coder here (45/46 against four models at 56/56), that
  the uncensored tier buys nothing in the red-team suite (all five working
  models score 4/5), and that the densest model is the one to avoid on this
  machine (18.2 tok/s, and 0/3 on long context where everyone else gets 2/3).

### Changed — image and video generation moved to their own repository (2026-11-12)

- The image (mflux) and video (VideoX-Fun-mlx) layers are no longer measured or
  shipped here. **oMLX serves text and only text** — it cannot run a diffusion
  model, so an image or video profile in this repository described a server that
  cannot use it. Both layers now live in
  [mahirfatih/local-generation-benchmark-m1-max](https://github.com/mahirfatih/local-generation-benchmark-m1-max),
  with their harnesses, prompts, profiles, machine-readable results and the
  **committed outputs** (16 images, 4 clips).
- Removed from here: `scripts/measure/image-benchmark.py`,
  `scripts/measure/video-benchmark.py`, `scripts/release/export-video-evidence.py`,
  `data/image-prompts.json`, `data/video-prompts.json`,
  `profiles/mflux-profiles.json`, `profiles/video-profiles.json`, the three
  `evidence/*-benchmark-*.md` pages, `evidence/images/`, `evidence/videos/`, and
  the three `reference/*benchmark*.json` files. The full history of how they were
  built is preserved in the entries below.
- `README.md`, `docs/reference/{COMPARISON,PROFILES,MODELS,LICENSES}.md`,
  `docs/reference/README.md` and `scripts/measure/README.md` now point at the new
  repository instead of describing the layers; the image/video columns and test
  rows were dropped. `test/test.sh` no longer runs the two moved selftests, which
  took the gate from 17 to 15 steps at that point; it has grown since — the TTFT
  selftest joined in 2026-12, so today it is 18.
- The **grammar** and **red-team** prompts were also moved out of their harnesses
  into [`data/grammar-prompts.json`](data/grammar-prompts.json) and
  [`data/redteam-prompts.json`](data/redteam-prompts.json), so every prompt set is
  now a readable file rather than code — matching the image and video prompts.

### Added — the long-prompt answer, Context Shrink (2026-11-14)

- `README.md`, `README.tr.md` and `docs/reference/PROFILES.md` now recommend
  [Context Shrink](https://github.com/mahirfatih/context-shrink-mcp)
  for the case where a long session ends in
  `Prompt is too long: 39514 tokens > 32768 maximum context length`. Keeping the
  32K window is a deliberate speed/memory choice, so the cheaper fix is a smaller
  prompt, not a wider window: the MCP measures the context before the request and
  either **drops** the oldest messages or **compacts** them into a summary.
- Its three tools are named and described: `estimate_context`, `trim_context`
  and `compact_context`, with defaults that match this repository's `qwen3`
  profile (`max_context_tokens 32768`, `keep_last 8`).

### Changed — the oMLX context window is now 64K (2026-11-19)

- oMLX's `max_context_window` is **65536** (was 32768) in the live server
  configuration — `sampling.max_context_window` plus the per-model, named-profile
  and alias-profile entries — and this repository now documents the same value in
  `profiles/omlx-profiles.json`, `config/settings.example.json` and
  `docs/reference/PROFILES.md`.
- Why: long local coding sessions kept ending in
  `Prompt is too long: 39514 tokens > 32768 maximum context length`, and the agent
  compacted its history almost every turn. The models measured here are
  hybrid-attention (`Qwen3.6-35B-A3B` runs 30 of its 40 layers as linear
  attention), so the KV cache grows slowly — roughly 1.3 GB at 64K versus 0.7 GB at
  32K for the full-attention layers — while the native ceiling is 262144 tokens.
  Widening the window costs little memory and removes both symptoms.
- This supersedes the "keep the window narrow" advice in the entry below: the
  Context Shrink MCP is still the right tool when memory or speed must stay tight,
  it simply has headroom now.

### Changed — version references are now oMLX 0.8.2 (2026-11-22)

- The live server is on **oMLX 0.8.2**; the repository's prose, the `environment`
  block in [`reference/results.json`](reference/results.json), the profile
  snapshot and the docs now cite 0.8.2 as the current version. The 2026-11-11
  report and its evidence keep the 0.7.3 they were measured on, so the history
  still says what produced it.

## [2026-11-11] — initial public release

### Added

- Throughput benchmark of six local LLMs under oMLX 0.7.3 on an Apple M1 Max
  (64 GB): decode speed in EN and TR, two reps each.
- `benchmarks/2026-11-11-m1max.md` — the raw report, including the 4-language
  code-validation matrix.
- `profiles/omlx-profiles.json` — sanitized oMLX global profiles and the model →
  profile mapping.
- `config/settings.example.json` — example global settings with a placeholder
  key.
- `scripts/measure/benchmark.py`, `scripts/measure/code-matrix-test.py`.
- Uncensored / heretic / abliterated classification with HuggingFace evidence.
- `README.md` — overview, tables, Mermaid charts, reproduction steps.
- MIT licence.
