# `scripts/release/` — shipping the data

| Script | What it does |
| :--- | :--- |
| [`build-manifest.py`](build-manifest.py) | Writes `manifest.json` (`manifest_version` 2) — the size, SHA-256, model count and challenge count of both reports (`report` and the byte-stable `archive_report`) and the results data. `--check` proves the committed one still matches. |
| [`export-hallucination-records.py`](export-hallucination-records.py) | Turns a hallucination JSON into the question-by-question Markdown record (`hallucination-records.md`). Runs off the committed JSON, no model needed. |

## Running

```bash
python3 scripts/release/build-manifest.py          # regenerate
python3 scripts/release/build-manifest.py --check  # verify (used by checks + CI)
```

`manifest.json` is the file an application reads before trusting the report: it
names the bytes and their hash. Editing the report without re-running this script
leaves the manifest stale, and `check-docs-fresh.py` fails.

The manual release run is documented in
[`../../docs/release/README.md`](../../docs/release/README.md).
