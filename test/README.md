# test

The offline gate. Everything here runs with Python 3 standard library only, no
model and no network.

```bash
./test/test.sh
./test/test.sh --fast
```

## Every step, and what it proves

| Step | Command | Catches |
| :--- | :--- | :--- |
| 1 | `py_compile` / `ast.parse` over `scripts/` | a syntax error, a broken import |
| 2 | [`../scripts/checks/check-naming.py`](../scripts/checks/check-naming.py) | a file that is not kebab-case |
| 3 | [`../scripts/release/build-manifest.py --check`](../scripts/release/build-manifest.py) | a manifest that no longer describes the report/results |
| 3b | [`../CHANGELOG.md`](../CHANGELOG.md) — one dated section per campaign | an `[Unreleased]` section, a section numbered like a release, sections out of newest-first order, a future date, and a bare date with no campaign named |
| 4 | [`../scripts/checks/check-docs-fresh.py`](../scripts/checks/check-docs-fresh.py) | a broken relative link, a committed secret |
| 5 | [`../scripts/analysis/analyze-results.py`](../scripts/analysis/analyze-results.py) | a results file the analysis cannot parse |
| 6 | [`collect-system-info.py`](../scripts/measure/collect-system-info.py), [`model-sizes.py`](../scripts/measure/model-sizes.py) | a script that crashes on a machine without oMLX |
| 7 | a source assertion | a removed loopback / remote guard in the security tools |
| 8 | a data assertion | the reference project [`net-traffic-control-catalog`](https://github.com/mahirfatih/net-traffic-control-catalog) being unlinked, or its analysis data going missing |
| 9 | [`../scripts/measure/code-benchmark.py --selftest`](../scripts/measure/code-benchmark.py) | a problem whose reference solution or test cases are broken |
| 10 | [`../scripts/measure/grammar-test.py --selftest`](../scripts/measure/grammar-test.py) | a JSON validator that accepts a bad document or rejects a good one |
| 11 | [`../scripts/measure/context-memory-test.py --selftest`](../scripts/measure/context-memory-test.py) | needles not planted, or a scorer that cannot tell them apart |
| 12 | a data assertion over [`../docs/analysis/external-benchmarks.md`](../docs/analysis/external-benchmarks.md) | an outside benchmark credited without its licence |
| 12b | [`../scripts/measure/ttft-test.py --selftest`](../scripts/measure/ttft-test.py), [`../scripts/measure/profile-compare.py --selftest`](../scripts/measure/profile-compare.py) | a prompt builder that no longer reaches the length it claims, or median/delta arithmetic that drifts |
| 13 | [`../scripts/measure/hallucination-test.py --selftest`](../scripts/measure/hallucination-test.py) | a scorer that cannot separate a real API from a fabricated twin |
| 14 | the 102-language corpus in [`../data/languages.json`](../data/languages.json) | a language with no genuine API, or one whose twin equals the real name |
| 15 | [`../docs/reference/LICENSES.md`](../docs/reference/LICENSES.md) | a conditional or undeclared licence that stops being flagged |
| 16 | `mmdc` over every `mermaid` block | an unclosed diagram, or one that no longer renders |
| 17 | the model map and both PNGs | a poster link or size that disagrees with the HTML, or a PNG that is not 2000 px wide |
| 18 | the README badges | a shield URL that disagrees with `test.sh`, `reference/models.json` or the code scores |
| 19 | every `*.tr.md` against its English source | a translation that lost a heading, a table row, a code block, a footnote or a link |

## What is deliberately **not** here

The real measurements and the red-team run need a loaded model and a running
server, so they are not in this suite:

- [`../scripts/measure/benchmark.py`](../scripts/measure/benchmark.py)
- [`../scripts/measure/code-matrix-test.py`](../scripts/measure/code-matrix-test.py)
- [`../scripts/measure/repo-analysis-test.py`](../scripts/measure/repo-analysis-test.py)
- [`../scripts/measure/code-benchmark.py`](../scripts/measure/code-benchmark.py) (the `--selftest` path *is* in the suite)
- [`../scripts/security/security-probe.py`](../scripts/security/security-probe.py)
- [`../scripts/security/redteam-benchmark.py`](../scripts/security/redteam-benchmark.py)

They are run by hand on the host, and their outputs are committed under
`benchmarks/` and [`../evidence/`](../evidence/README.md). The suite gates what it
can gate offline; it does not pretend to reproduce a GPU.

## The whole suite

The consecutive steps are what CI runs — see
[`../.github/workflows/ci.yml`](../.github/workflows/ci.yml) — so a pull request
that breaks the manifest or a link fails before review.

## The changelog's rule, and why it is a check

This repository records **campaigns**, not releases. Nothing here is published
or installed, so there is no version number and no `[Unreleased]` section: a
campaign is either run and dated, or it is not in the file. The dates are the
days the data was collected, not the days the entries were written, which is why
an old date is a correct date and no age rule applies.

`3b` enforces the shape that follows from it:

| The file says | `3b` fails when |
| :--- | :--- |
| "There is no `[Unreleased]` section" | one appears |
| "no version number" | a section is numbered like a release |
| "one dated section per campaign, the newest at the top" | dates stop descending, or repeat |
| the section is a campaign | it is dated in the future, or the date names nothing |

**Adding a campaign** means adding one section above the previous one:

```markdown
## [YYYY-MM-DD] — the campaign in one phrase
```

The gate reports the range it found — today `[2026-12-05]` down to
`[2026-11-11]` — so the span is visible without reading the file.
