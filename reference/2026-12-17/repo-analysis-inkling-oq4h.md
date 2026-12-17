# Repository analysis — `net-traffic-control-catalog`

**Target:** [https://github.com/mahirfatih/net-traffic-control-catalog](https://github.com/mahirfatih/net-traffic-control-catalog) — catalog.json v1, 6731 hosts, 27 categories, 22 services, 232151 bytes.

**Date:** 2026-12-17. Each model was given the same digest (file tree, README, data statistics) and the same analysis task, then measured.

| Model | Profile | Answer (s) | Tokens | tok/s | Facts recovered | Score |
|---|---|---:|---:|---:|---:|---:|
| `Inkling-2-Mini-oQ4h-mtp` | `inkling-oq4h-mtp` | 19.4 | 700 | 36.1 | 7/12 | **58%** |

_Facts recovered = how many of the repository's own documented facts (`6731, 27, 22, catalog.json, seeds, manifest, CC0, scripts, docs, test, finance, domain`) the answer cites. It is a recall proxy for whether the model read the digest rather than pattern-matched._

## `Inkling-2-Mini-oQ4h-mtp` · `inkling-oq4h-mtp`

- **Answer:** 19.4s, 700 tokens, 36.1 tok/s
- **Recovered 7/12**; missed: 6731, 27, 22, manifest, CC0

> 1. **What it is:** A JSON data catalog for the "Net Traffic Control" app that maps host names to a category (what a name is) and a service/product (whose it is), so Live Traffic / Allowed Sites screens can group and label domains.
> 
> 2. **Structure:** `catalog.json` (232 KB, v1) is the product; `seeds/` holds source seeds (categories.json, services.json, public-suffix-exceptions.json); `scripts/` is the bulk (6,863 files across analysis/catalog/checks/release/sources); `docs/` (39), `evidence/` (29), `reference/` (7) document it; only 2 test files plus CI workflows.
> 
> 3. **Data-quality risk:** Th
