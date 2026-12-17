# Repository analysis — `net-traffic-control-catalog`

**Target:** [https://github.com/mahirfatih/net-traffic-control-catalog](https://github.com/mahirfatih/net-traffic-control-catalog) — catalog.json v1, 6731 hosts, 27 categories, 22 services, 232151 bytes.

**Date:** 2026-12-17. Each model was given the same digest (file tree, README, data statistics) and the same analysis task, then measured.

| Model | Profile | Answer (s) | Tokens | tok/s | Facts recovered | Score |
|---|---|---:|---:|---:|---:|---:|
| `Qwen4-35B-A3B-oQ3h-mtp` | `oq3h-mtp` | 5.8 | 326 | 55.9 | 9/12 | **75%** |

_Facts recovered = how many of the repository's own documented facts (`6731, 27, 22, catalog.json, seeds, manifest, CC0, scripts, docs, test, finance, domain`) the answer cites. It is a recall proxy for whether the model read the digest rather than pattern-matched._

## `Qwen4-35B-A3B-oQ3h-mtp` · `oq3h-mtp`

- **Answer:** 5.8s, 326 tokens, 55.9 tok/s
- **Recovered 9/12**; missed: 6731, manifest, CC0

> **1. What is it?**
> A curated host-to-category mapping catalog (6,731 domains across 27 categories and 22 services) used by a network traffic-control app to classify and label domains in its filtering UI.
> 
> **2. Structure that matters.**
> `catalog.json` is the single data artifact consumed by the app. `seeds/` holds source-of-truth inputs (categories, services, exceptions). `scripts/` (6,863 files — 98.5% of the repo) generates and validates the catalog from those seeds via subdirectories for sources, analysis, checks, and release. `docs/` (39 files) provides reference material; `test/` has a min
