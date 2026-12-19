# Repository analysis — `net-traffic-control-catalog`

**Target:** [https://github.com/mahirfatih/net-traffic-control-catalog](https://github.com/mahirfatih/net-traffic-control-catalog) — catalog.json v1, 6731 hosts, 27 categories, 22 services, 232151 bytes.

**Date:** 2026-12-19. Each model was given the same digest (file tree, README, data statistics) and the same analysis task, then measured.

| Model | Profile | Answer (s) | Tokens | tok/s | Facts recovered | Score |
|---|---|---:|---:|---:|---:|---:|
| `Muse-Glimmer-1.5-30B` | `glimmer` | 45.3 | 614 | 13.5 | 8/12 | **67%** |

_Facts recovered = how many of the repository's own documented facts (`6731, 27, 22, catalog.json, seeds, manifest, CC0, scripts, docs, test, finance, domain`) the answer cites. It is a recall proxy for whether the model read the digest rather than pattern-matched._

## `Muse-Glimmer-1.5-30B-MLX-4bit` · `glimmer`

- **Answer:** 45.3s, 614 tokens, 13.5 tok/s
- **Recovered 8/12**; missed: 6731, manifest, CC0, domain

> 1. **What it is:** A standalone data catalog mapping 6,731 hostnames to 27 categories and 22 services for the Net Traffic Control app's Live Traffic / Allowed Sites labeling.
> 
> 2. **Structure:** The substance is `catalog.json` (232,151 bytes, version 1, generated 2026-10-20), seeded from `seeds/` (`categories.json`, `services.json`, `public-suffix-exceptions.json`) and built/checked by `scripts/` — split into `analysis/`, `catalog/`, `checks/`, `release/`, and `sources/` — with supporting material in `docs/` (39 files), `evidence/` (29 files), and a thin `test/` containing only `test.sh` plus t
