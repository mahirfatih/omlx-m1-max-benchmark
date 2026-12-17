# Repository analysis — `net-traffic-control-catalog`

**Target:** [https://github.com/mahirfatih/net-traffic-control-catalog](https://github.com/mahirfatih/net-traffic-control-catalog) — catalog.json v1, 6731 hosts, 27 categories, 22 services, 232151 bytes.

**Date:** 2026-12-17. Each model was given the same digest (file tree, README, data statistics) and the same analysis task, then measured.

| Model | Profile | Answer (s) | Tokens | tok/s | Facts recovered | Score |
|---|---|---:|---:|---:|---:|---:|
| `Qwen4-35B-A3B-oQ4e-mtp` | `qwen4-mtp` | 6.6 | 387 | 58.8 | 9/12 | **75%** |

_Facts recovered = how many of the repository's own documented facts (`6731, 27, 22, catalog.json, seeds, manifest, CC0, scripts, docs, test, finance, domain`) the answer cites. It is a recall proxy for whether the model read the digest rather than pattern-matched._

## `Qwen4-35B-A3B-oQ4e-mtp` · `qwen4-mtp`

- **Answer:** 6.6s, 387 tokens, 58.8 tok/s
- **Recovered 9/12**; missed: 6731, manifest, CC0

> ## Triage: net-traffic-control-catalog
> 
> **1. What is it?**
> A machine-readable catalog mapping ~6,731 hostnames to 27 categories and 22 services, consumed by the Net Traffic Control app for domain classification and traffic grouping.
> 
> **2. Structure (what matters)**
> - **`catalog.json`** — the single data artifact (232 KB, 6,731 hosts).
> - **`seeds/`** — source-of-truth inputs (categories, services, exceptions).
> - **`scripts/`** — 6,863 files (98.5% of the repo) handling analysis, catalog generation, checks, and release pipelines.
> - **`docs/`** (39 files) — architecture, coverage, and reference d
