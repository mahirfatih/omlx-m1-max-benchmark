# Repository analysis — `net-traffic-control-catalog`

**Target:** [https://github.com/mahirfatih/net-traffic-control-catalog](https://github.com/mahirfatih/net-traffic-control-catalog) — catalog.json v1, 6731 hosts, 27 categories, 22 services, 232151 bytes.

**Date:** 2026-12-25. Each model was given the same digest (file tree, README, data statistics) and the same analysis task, then measured.

| Model | Profile | Answer (s) | Tokens | tok/s | Facts recovered | Score |
|---|---|---:|---:|---:|---:|---:|
| `NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp` | `nemo-low` | 19.8 | 518 | 26.2 | 8/12 | **67%** |

_Facts recovered = how many of the repository's own documented facts (`6731, 27, 22, catalog.json, seeds, manifest, CC0, scripts, docs, test, finance, domain`) the answer cites. It is a recall proxy for whether the model read the digest rather than pattern-matched._

## `NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp` · `nemo-low`

- **Answer:** 19.8s, 518 tokens, 26.2 tok/s
- **Recovered 8/12**; missed: 6731, manifest, CC0, domain

> 1. **Project:** A JSON data catalog for Net Traffic Control that maps 6,731 hostnames to 27 categories and 22 services.
> 
> 2. **Structure:** `catalog.json` (232,151 bytes) is the runtime data source; `seeds/` holds category/service inputs; `scripts/` contains 6,863 files—about 98.5% of the repository—covering analysis, catalog generation, checks, releases, and sources; `docs/`, `evidence/`, and `reference/` provide documentation and provenance. Offline testing and CI/release workflows are under `test/` and `.github/workflows/`.
> 
> 3. **Risk:** The catalog is heavily skewed: `finance` alone has 3,5
