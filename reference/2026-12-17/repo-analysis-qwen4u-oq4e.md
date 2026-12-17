# Repository analysis — `net-traffic-control-catalog`

**Target:** [https://github.com/mahirfatih/net-traffic-control-catalog](https://github.com/mahirfatih/net-traffic-control-catalog) — catalog.json v1, 6731 hosts, 27 categories, 22 services, 232151 bytes.

**Date:** 2026-12-17. Each model was given the same digest (file tree, README, data statistics) and the same analysis task, then measured.

| Model | Profile | Answer (s) | Tokens | tok/s | Facts recovered | Score |
|---|---|---:|---:|---:|---:|---:|
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` | `qwen4u-mtp` | 6.4 | 369 | 57.8 | 9/12 | **75%** |

_Facts recovered = how many of the repository's own documented facts (`6731, 27, 22, catalog.json, seeds, manifest, CC0, scripts, docs, test, finance, domain`) the answer cites. It is a recall proxy for whether the model read the digest rather than pattern-matched._

## `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` · `qwen4u-mtp`

- **Answer:** 6.4s, 369 tokens, 57.8 tok/s
- **Recovered 9/12**; missed: 6731, manifest, CC0

> ## Triage: `net-traffic-control-catalog`
> 
> **1. What is it?**
> A machine-readable JSON catalog mapping ~6,731 hostnames to 27 categories and 22 services for the *Net Traffic Control* app, which uses it to classify and label domains in its traffic-monitoring UI.
> 
> **2. Structure (parts that matter)**
> - **`catalog.json`** — the single data artifact consumed by the app (232 KB, 6,731 hosts).
> - **`seeds/`** — source-of-truth inputs (`categories.json`, `services.json`).
> - **`scripts/`** — 6,863 files (98.5% of the repo) handling analysis, catalog generation, checks, and release; this is where all logi
