# Contributing

Thanks for your interest! This repository is primarily a benchmark snapshot, but corrections and additional data points are welcome.

## Reporting a measurement

If you run the benchmark on different hardware, please include:

- Chip, RAM, macOS version
- oMLX version
- Quantization and context settings
- The raw output of `python3 scripts/measure/benchmark.py`

Open an issue or a pull request with the generated Markdown report under `benchmarks/`.

## Pull requests

1. Fork the repository and create a topic branch.
2. Keep changes focused and reproducible.
3. Update `README.md` if you add or change results.
4. Do **not** commit API keys, tokens or other secrets.
5. If you add a campaign, add one dated section at the top of
   [`CHANGELOG.md`](CHANGELOG.md) — `## [YYYY-MM-DD] — what the campaign was` — dated
   the day the data was collected. Do not open an `[Unreleased]` section and do
   not number it like a release; nothing here is published, and the offline gate
   fails on both (step 3b in [`test/README.md`](test/README.md)).

## Finishing a campaign

A campaign touches more files than the report. Every item below has been missed
at least once in this repository, and each one is silent when it is wrong:

| Update | Still wrong if you skip it | Caught by |
| :--- | :--- | :--- |
| `benchmarks/<date>-m1max.md` — the report | the campaign is not in the record | step 3 |
| `reference/<date>/` — every raw run file | the numbers have no source | step 3 (manifest) |
| **Every** raw file named in the report's raw-data table | a reader cannot find a run that exists | review |
| `CHANGELOG.md` — one dated section at the top | the change is invisible | step 3b |
| `manifest.json` — `python3 scripts/release/build-manifest.py` | the pinned hash no longer matches | step 3 |
| `benchmarks/README.md` — one row, and the `latest_report` note | the newest report is not indexed | review |
| `reference/README.md` — the new `reference/<date>/` directory | the data folder is not listed | review |
| README (EN **and** TR) — headline numbers, tables, chart notes | one language says yesterday's number | review |
| `docs/reference/` — RESULTS, COMPARISON, MODELS, PROFILES | the reference pages disagree with the README | review |
| Model-map HTML **and** both PNGs | the poster still shows the old figure | step 17 |
| `docs/analysis/` pages — code-benchmark, hallucination, net-traffic-control-catalog, redteam | the analysis pages stop at the previous campaign | review |
| `docs/guides/` and `docs/overview/` — counts, server version, CHOOSING-A-MODEL tables | the guides describe a machine with one model fewer | review |
| README badge counts (`gate-N`, `models-N`, `coding-N/N`) | the first thing a reader sees is wrong | step 18 |

Run `./test/test.sh` before opening the pull request. Steps 3, 3b, 17 and 18
catch the mechanical ones; the rest are why a second pair of eyes is worth it.

## Code style

- Python scripts should stay dependency-free (standard library only).
- Use clear, commented code and keep output human-readable.
