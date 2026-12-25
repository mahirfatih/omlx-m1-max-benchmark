# reference

Public, machine-readable copies of the facts in this repository. An application
can read these without parsing Markdown.

| File | What it holds |
| :--- | :--- |
| [`results.json`](results.json) → `redteam` | The offensive-capability scorecard: seven models, five challenges each, Qwen4 added on 2026-12-05. |
| [`models.json`](models.json) | Every model: id, size, HuggingFace repo, classification. |
| [`huggingface.json`](huggingface.json) | The HuggingFace links and upstream base models, verified against the API on 2026-11-11, 2026-11-22, 2026-12-17, 2026-12-19 and 2026-12-25. |
| [`results.json`](results.json) | Every measured number: throughput, disk, and the red-team scorecard. |
| [`repo-analysis.json`](repo-analysis.json) | The repository-analysis run: per-model answer time, decode speed and fact recall on [`net-traffic-control-catalog`](https://github.com/mahirfatih/net-traffic-control-catalog). **One row per model at its base profile**, thirteen models, each row carrying the campaign date it came from; the `*-hot` and MTP variant runs stay in their dated files beside it. Devstral has no row because it was never run on this task. |
| [`code-benchmark.json`](code-benchmark.json) | The coding-correctness run: per-model, per-problem pass counts and the code that produced them. |
| [`grammar.json`](grammar.json) | The format/grammar run: per-model, per-schema validity. |
| [`context-memory.json`](context-memory.json) | The long-context memory run: retrieval, conflict and aggregate answers. |
| [`hallucination.json`](hallucination.json) | The 2026-11-12 hallucination run: per-model accuracy, fake-positive rate, false alarms and Brier. |
| [`code-benchmark-devstral.json`](code-benchmark-devstral.json) | Devstral's coding run, measured on its own pass on 2026-11-12. |
| [`throughput-2026-11-22.json`](throughput-2026-11-22.json) | The 2026-11-22 throughput sweep (8 profiles, both temperatures, Inkling MTP on/off). |
| [`code-benchmark-2026-11-22.json`](code-benchmark-2026-11-22.json) | The 2026-11-22 coding run for the three new models (both temperatures, MTP). |
| [`grammar-2026-11-22.json`](grammar-2026-11-22.json) · [`context-memory-2026-11-22.json`](context-memory-2026-11-22.json) · [`repo-analysis-2026-11-22.json`](repo-analysis-2026-11-22.json) · [`hallucination-2026-11-22.json`](hallucination-2026-11-22.json) | The rest of the 2026-11-22 campaign. |
| [`grammar-devstral.json`](grammar-devstral.json) · [`context-memory-devstral.json`](context-memory-devstral.json) | Devstral's format-adherence and long-context runs, recorded on its own pass. |
| [`ttft-2026-12-05.json`](ttft-2026-12-05.json) | Time to first token across 8k/16k/32k/60k prompts for the six models on disk, three runs each. |
| [`hallucination-records.md`](hallucination-records.md) · [`hallucination-records-2026-11-22.md`](hallucination-records-2026-11-22.md) | Every hallucination probe, per name and per model — the raw record behind the two summary tables. |
| [`throughput-2026-12-05.json`](throughput-2026-12-05.json) | The 2026-12-05 Qwen4 throughput: the EN/TR sweep, three-run code and prose medians, memory and cold load, MTP on/off. |
| [`2026-12-09/`](2026-12-09/) | The 2026-12-09 Qwen4 re-measurement: 27 raw files, 22 JSON and 5 Markdown (sweep, 400-token code timing, coding suite and retries, code matrix, grammar, long context, hallucination, repository analysis, TTFT, greedy output identity and campaign timing). The dated report is [`benchmarks/2026-12-09-m1max.md`](../benchmarks/2026-12-09-m1max.md). |
| [`2026-12-16/`](2026-12-16/) | The 2026-12-16 Qwen4 recheck on oMLX 0.8.6rc2: three JSON files — the profile comparison in two reversed orders (`profile-compare-order-a.json`, `profile-compare-order-b.json`) and the greedy output identity run (`mtp-identity.json`). The dated report is [`benchmarks/2026-12-16-m1max.md`](../benchmarks/2026-12-16-m1max.md). |
| [`2026-12-17/`](2026-12-17/) | The 2026-12-17 campaign: Qwen4 oQ3h against oQ4e, Inkling oQ4h, and the same-night Qwen4-Uncensored oQ4e — 81 raw files (throughput in two reversed passes, SSD-offload A/B, coding/grammar/context/repo/TTFT/hallucination suites, code matrices and retries, greedy MTP identity at two token caps, load smoke, model sizes, run configs). The dated report is [`benchmarks/2026-12-17-m1max.md`](../benchmarks/2026-12-17-m1max.md). |
| [`2026-12-25/`](2026-12-25/) | The 2026-12-25 NemoChonk-Nano-95B campaign: 16 raw files — throughput, TTFT, coding, code matrix, grammar, long context, repository analysis, hallucination, profile comparison (MTP on/off) and greedy identity. The dated report is [`benchmarks/2026-12-25-m1max.md`](../benchmarks/2026-12-25-m1max.md). |
| [`code-benchmark-2026-12-05.json`](code-benchmark-2026-12-05.json) · [`-nomtp`](code-benchmark-2026-12-05-nomtp.json) | The 2026-12-05 coding run for Qwen4, MTP on and off. |
| [`grammar-2026-12-05-qwen4-mtp.json`](grammar-2026-12-05-qwen4-mtp.json) · [`-nomtp`](grammar-2026-12-05-qwen4-nomtp.json) · [`context-memory-2026-12-05-qwen4-mtp.json`](context-memory-2026-12-05-qwen4-mtp.json) · [`-nomtp`](context-memory-2026-12-05-qwen4-nomtp.json) · [`hallucination-2026-12-05-qwen4-mtp.json`](hallucination-2026-12-05-qwen4-mtp.json) · [`-nomtp`](hallucination-2026-12-05-qwen4-nomtp.json) · [`repo-analysis-2026-12-05-qwen4-mtp.json`](repo-analysis-2026-12-05-qwen4-mtp.json) · [`-nomtp`](repo-analysis-2026-12-05-qwen4-nomtp.json) | The rest of the 2026-12-05 Qwen4 campaign, each in both MTP states. |

The hallucination corpus itself lives in
[`../data/languages.json`](../data/languages.json) and is tabulated in
[`../docs/reference/LANGUAGES.md`](../docs/reference/LANGUAGES.md).

The **licences** of the models are read from their own cards and tabulated in
[`../docs/reference/LICENSES.md`](../docs/reference/LICENSES.md): download is not
the same as a grant, so that file separates the Apache-2.0 models from the
conditional (FLUX 3), the non-commercial (Anima Turbo) and the undeclared
(Ornith-1.5).

These are the public counterparts of [`../config/sources.json`](../config/sources.json)
(the registry) and the prose in [`../docs/reference/`](../docs/reference/). The
analysis script reads `results.json`; the manifest hashes it.

`results.json` is the **single source** of the numbers in the README and the
charts. If you re-measure, edit it (or regenerate it from a new run) and re-run
`python3 scripts/analysis/analyze-results.py`.
