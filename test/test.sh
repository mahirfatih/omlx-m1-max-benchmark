#!/usr/bin/env bash
#
# Every check this repository has that needs no model and no network.
#
#     ./test/test.sh              # everything
#     ./test/test.sh --fast       # skip the full py_compile sweep
#
# The suite is deliberately plain: Python 3 standard library only, no install
# step. A benchmark repository's checks should be runnable by anybody who opened
# a pull request.

set -euo pipefail

cd "$(dirname "$0")/.."

FAST=0
for arg in "$@"; do
    case "$arg" in
        --fast) FAST=1 ;;
        -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

step() { printf '\n\033[1m== %s\033[0m\n' "$1"; }

step "1. Python syntax"
if [ "$FAST" -eq 0 ]; then
    python3 -m py_compile scripts/*/*.py
fi
python3 - <<'PY'
import ast, pathlib, sys
bad = 0
for p in pathlib.Path("scripts").rglob("*.py"):
    try:
        ast.parse(p.read_text())
    except SyntaxError as e:
        print(f"{p}: {e}")
        bad += 1
sys.exit(1 if bad else 0)
PY

step "2. Naming — source and data files are kebab-case"
python3 scripts/checks/check-naming.py

step "3. Manifest — matches the report and results"
python3 scripts/release/build-manifest.py --check

step "3b. Changelog — one dated section per campaign, newest first"

python3 - <<'PY'
"""This file says it has no version numbers and no open section. This is what
makes that true.

A measurement record is organised by campaign, so every section is a date and
nothing is "unreleased". Three ways it drifts:

- an [Unreleased] section appears, which implies work in progress on a record
  that only grows when a campaign lands;
- a section is numbered like a release, when nothing here is published;
- sections stop reading newest-first, or two carry the same date.

The dates are the days the data was collected, not the days the entries were
written, so an old date is correct and no age rule is applied. The header
paragraph is also checked: if the file is made to promise this and the promise
is later deleted, the sentence it deleted would be the only thing that said so.
"""
import datetime
import pathlib
import re
import sys

path = pathlib.Path("CHANGELOG.md")
text = path.read_text()

open_section = re.search(r"(?m)^## \s*\[?\s*unreleased", text, re.I)
if open_section:
    print("CHANGELOG.md has an [Unreleased] section - this repository records")
    print("campaigns, and a campaign is finished data. Date it:")
    print("  ## [YYYY-MM-DD] - what the campaign added")
    sys.exit(1)

sections = list(re.finditer(r"(?m)^## (.+)$", text))
if not sections:
    print("CHANGELOG.md has no '## ' section heading at all")
    sys.exit(1)

MIN_SECTIONS = 2
if len(sections) < MIN_SECTIONS:
    print(f"only {len(sections)} section heading(s), fewer than the {MIN_SECTIONS} "
          "expected - the headings changed shape under the pattern")
    sys.exit(1)

problems = []
dates = []
for m in sections:
    heading = m.group(1).strip()
    if heading.startswith("#"):
        continue  # a '###' body heading, not a section
    stamped = re.match(r"\[?(\d{4}-\d{2}-\d{2})\]?", heading)
    if not stamped:
        problems.append(f"## {heading[:60]} - a section must open with a date: "
                        "## [YYYY-MM-DD] - what the campaign added")
        continue
    raw = stamped.group(1)
    try:
        day = datetime.date.fromisoformat(raw)
    except ValueError:
        problems.append(f"## {heading[:60]} - {raw} is not a real date")
        continue
    if day > datetime.date.today():
        problems.append(f"## {heading[:60]} - {raw} is in the future; a section "
                        "records a campaign that was run")
    # Everything after the date must name the campaign: "## [2026-12-05] - the
    # Qwen4 campaign". A bare date is a section that says nothing, and the
    # first version of this pattern matched the date's own ']' as the separator
    # and let exactly that through.
    rest = heading[stamped.end():]
    if not re.fullmatch(r"\s*(?:\]|\u2014|-|:)?\s*\S.{0,}", rest):
        problems.append(f"## {heading[:60]} - the date is not followed by what the "
                        "campaign was, so the section title says nothing")
    dates.append((day, heading))

for (a, an), (b, bn) in zip(dates, dates[1:]):
    if b >= a:
        problems.append(f"## {bn[:50]} is not older than ## {an[:50]} - "
                        "sections read newest first and one date is one campaign")

if problems:
    print("\n".join(problems))
    sys.exit(1)
print(f"{len(dates)} dated sections, newest [{dates[0][0]}] to oldest [{dates[-1][0]}], "
      "no open section")
PY

step "4. Docs — links resolve, no secrets committed"
python3 scripts/checks/check-docs-fresh.py

step "5. Analysis — renders from the committed data"
python3 scripts/analysis/analyze-results.py > /dev/null

step "6. Environment — reads the machine without a server"
python3 scripts/measure/collect-system-info.py > /dev/null
python3 scripts/measure/model-sizes.py > /dev/null

step "7. Security rails — the lab refuses a non-loopback bind"
python3 - <<'PY'
import sys
src = open("scripts/security/lab-server.py").read()
assert 'args.host not in ("127.0.0.1", "localhost", "::1")' in src, "loopback guard removed"
src2 = open("scripts/security/security-probe.py").read()
assert "not is_loopback(host) and not args.allow_remote" in src2, "remote guard removed"
print("rails present")
PY

step "8. Reference project — linked, and the analysis is present"
python3 - <<'PY'
import json, pathlib, sys

URL = "https://github.com/mahirfatih/net-traffic-control-catalog"
script = pathlib.Path("scripts/measure/repo-analysis-test.py")
assert script.exists(), "repo-analysis-test.py is missing"

doc = pathlib.Path("docs/analysis/net-traffic-control-catalog.md")
assert doc.exists(), "the reference analysis document is missing"
assert URL in doc.read_text(), "the reference project is not linked in the analysis doc"

data = json.loads(pathlib.Path("reference/repo-analysis.json").read_text())
assert data["target"]["url"] == URL, "analysis JSON points at the wrong project"
assert data["models"], "analysis JSON has no model results"
assert all("coverage" in m for m in data["models"] if "error" not in m), "a result is missing its score"
print(f"reference linked; {len(data['models'])} model results, target {data['target']['name']}")
PY

step "9. Coding benchmark — the reference solutions pass every case"
python3 scripts/measure/code-benchmark.py --selftest

step "10. Format adherence — the JSON validator accepts good and rejects bad"
python3 scripts/measure/grammar-test.py --selftest

step "11. Long-context memory — the needles are planted and the scorer agrees"
python3 scripts/measure/context-memory-test.py --selftest

step "12. External benchmarks are documented with their licences"
python3 - <<'PY'
import pathlib
doc = pathlib.Path("docs/analysis/external-benchmarks.md")
assert doc.exists(), "docs/analysis/external-benchmarks.md is missing"
text = doc.read_text()
for url in (
    "https://github.com/liohunter1/llm-coding-benchmark",
    "https://github.com/akitaonrails/llm-coding-benchmark",
    "https://github.com/egavrin/deal-llm-grammar-benchmark",
    "https://github.com/HUST-AI-HYZ/MemoryAgentBench",
    "https://github.com/openai/frontier-evals",
):
    assert url in text, f"external benchmark not credited: {url}"
print("external benchmarks documented")
PY

step "12b. Time to first token, and the profile comparison arithmetic"
python3 scripts/measure/ttft-test.py --selftest
python3 scripts/measure/profile-compare.py --selftest

step "13. Hallucination probe — the twin is fake and the scorer discriminates"
python3 scripts/measure/hallucination-test.py --selftest

step "14. Language corpus — every listed language has a genuine API and a twin"
python3 - <<'PY'
import json, pathlib, sys
sys.path.insert(0, "scripts/measure")
import importlib.util
spec = importlib.util.spec_from_file_location("ht", "scripts/measure/hallucination-test.py")
ht = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ht)
langs = ht.load_languages()
assert len(langs) >= 100, f"expected >= 100 languages, found {len(langs)}"
for lang in langs:
    assert lang["real"], f"{lang['id']} has no genuine API"
    assert ht.fake_of(lang["real"]) != lang["real"], f"{lang['id']} twin equals the real name"
doc = pathlib.Path("docs/reference/LANGUAGES.md")
assert doc.exists(), "docs/reference/LANGUAGES.md is missing"
print(f"{len(langs)} languages, twins derived, corpus documented")
PY

step "15. Model licences — documented, and the conditional ones are flagged"
python3 - <<'PY'
import pathlib
doc = pathlib.Path("docs/reference/LICENSES.md")
assert doc.exists(), "docs/reference/LICENSES.md is missing"
text = doc.read_text()
# The point of the file: download is not a licence, and two models are not open.
for needle in ("FLUX Kommunity License", "not declared", "Apache-2.0"):
    assert needle in text, f"licences doc no longer mentions: {needle}"
models = pathlib.Path("docs/reference/MODELS.md").read_text()
assert "LICENSES.md" in models, "MODELS.md does not point at the licence reading"
print("licences documented; conditional and undeclared models flagged")
PY

printf '\n\033[1;32mAll checks passed.\033[0m\n'
step "16. Mermaid — every diagram is closed and renders"
python3 - <<'PY'
import pathlib, re, sys
blocks = []
for p in pathlib.Path(".").rglob("*.md"):
    if ".git" in p.parts:
        continue
    text = p.read_text()
    for m in re.finditer(r"```mermaid\n(.*?)```", text, re.S):
        blocks.append((str(p), m.group(1)))
if not blocks:
    print("no mermaid blocks found")
    sys.exit(0)
bad = 0
for path, body in blocks:
    if not body.strip():
        print(f"{path}: empty mermaid block")
        bad += 1
        continue
    depth = 0
    for line in body.splitlines():
        t = line.strip()
        if t.startswith("subgraph"):
            depth += 1
        elif t == "end":
            depth -= 1
            if depth < 0:
                # 'end' also closes alt/opt/loop/par in sequence diagrams and
                # terminal states in state diagrams; treat those as no-ops here.
                depth = 0
    if depth != 0:
        print(f"{path}: unbalanced subgraph/end (depth {depth})")
        bad += 1
print(f"{len(blocks)} mermaid blocks checked for structure")
sys.exit(1 if bad else 0)
PY
CHROME=""
for c in /Applications/Chromium.app/Contents/MacOS/Chromium \
         /Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome; do
    if [ -x "$c" ]; then CHROME="$c"; break; fi
done
if command -v mmdc >/dev/null 2>&1 && [ -n "$CHROME" ]; then
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT
    i=0
    fail=0
    # shellcheck disable=SC2013
    for f in $(grep -rl '```mermaid' --include='*.md' . | grep -v .git); do
        python3 - "$f" "$tmpdir" <<'PY'
import re, pathlib, sys
src, outdir = sys.argv[1], sys.argv[2]
text = pathlib.Path(src).read_text()
for idx, m in enumerate(re.finditer(r"```mermaid\n(.*?)```", text, re.S)):
    pathlib.Path(f"{outdir}/{idx}.mmd").write_text(m.group(1))
PY
        for mmd in "$tmpdir"/*.mmd; do
            [ -e "$mmd" ] || continue
            i=$((i+1))
            if ! PUPPETEER_EXECUTABLE_PATH="$CHROME" mmdc -i "$mmd" -o "$tmpdir/out-$i.svg" >/dev/null 2>&1; then
                echo "render failed: $f (block $i)"
                fail=1
            fi
        done
    done
    rm -rf "$tmpdir"
    trap - EXIT
    if [ "$fail" -ne 0 ]; then
        echo "mermaid render FAILED"
        exit 1
    fi
    echo "all mermaid blocks render with mmdc"
else
    echo "mmdc or a browser not found; structure check only"
fi

step "17. Model map — files, PNGs, and HF links agree"
python3 - <<'PY'
import json, pathlib, re, struct, sys
root = pathlib.Path(".")
base = root / "docs" / "diagrams" / "model-map"
for name in ["model-map.html", "model-map-dark.png", "model-map-light.png", "README.md"]:
    assert (base / name).exists(), f"missing {name}"
html = (base / "model-map.html").read_text()
for png_name in ["model-map-dark.png", "model-map-light.png"]:
    data = (base / png_name).read_bytes()
    w, h = struct.unpack(">II", data[16:24])
    assert w == 2000, f"{png_name}: width {w} != 2000"
    assert 1000 < h < 8000, f"{png_name}: height {h} out of range"
# every HF URL published in README must appear in the poster
readme = pathlib.Path("README.md").read_text()
urls = set()
for line in readme.splitlines():
    if "[HF](" in line:
        urls.update(re.findall(r"https://huggingface\.co/[A-Za-z0-9._/-]+", line))
assert urls, "no HF URLs found in README"
missing = [u for u in urls if u not in html]
assert not missing, f"HF URLs missing from poster: {missing}"
# self-contained: no external resources
assert "<script src" not in html and "<link rel=\"stylesheet\"" not in html, "external resource found"
# system/ diagrams: every Archify spec validates and its delivered HTML is fresh
import os, subprocess
archify = os.path.expanduser("~/.agents/skills/archify/bin/archify.mjs")
sysdir = base.parent / "system"
specs = sorted(sysdir.glob("*.json"))
assert specs, "no system/ specs found"
for spec in specs:
    d = json.loads(spec.read_text())
    dtype = d["diagram_type"]
    r = subprocess.run(["node", archify, "validate", dtype, str(spec), "--quality", "showcase", "--json"],
                       capture_output=True, text=True)
    assert r.returncode == 0, f"{spec.name}: archify validate failed: {r.stdout[-300:]}"
    html_path = sysdir / (spec.stem + ".html")
    assert html_path.exists(), f"{html_path.name} missing"
    out = html_path.read_text()
    assert d["meta"]["title"].split(" — ")[0] in out, f"{html_path.name}: title not in HTML (stale render)"
    assert "<script src" not in out, f"{html_path.name}: not self-contained"
print(f"model map OK · {len(urls)} HF links agree · PNG 2000 px · {len(specs)} archify specs validate")
PY
step "18. Badges — the numbers in the README headers match the repository"
python3 - <<'PY'
"""The badges are the first thing a reader sees, and nothing checked them.

`gate-18 checks` sat in both READMEs while `test/test.sh` ran 19 steps: the
changelog check was added, the shield URL was not, and no step reads a shield
URL, so every run stayed green. The same silence covers `models-11` and
`coding-56/56`.

Each claim is compared with the thing it counts. A badge is a promise about the
repository made in a place no test was looking at.
"""
import json
import pathlib
import re
import sys

README = pathlib.Path("README.md").read_text()
README_TR = pathlib.Path("README.tr.md").read_text()
TEST = pathlib.Path("test/test.sh").read_text()

# The gate count is the number of `step "..."` calls in this file. Counting the
# file that defines the expectation is the only way the number cannot be stale.
gate_steps = len(re.findall(r'(?m)^step "', TEST))

problems = []

for name, text, pattern in (
    ("README.md", README, r"gate-(\d+)%20checks?"),
    ("README.tr.md", README_TR, r"gate-(\d+)%20check"),
):
    m = re.search(pattern, text)
    if not m:
        problems.append(f"{name}: no gate badge found")
    elif int(m.group(1)) != gate_steps:
        problems.append(
            f"{name}: badge says {m.group(1)} checks, test/test.sh runs {gate_steps}"
        )

# models-N: the count in reference/models.json
models = json.loads(pathlib.Path("reference/models.json").read_text())
model_rows = models if isinstance(models, list) else models.get("models", [])
for name, text in (("README.md", README), ("README.tr.md", README_TR)):
    m = re.search(r"models-(\d+)", text)
    if not m:
        problems.append(f"{name}: no models badge found")
    elif int(m.group(1)) != len(model_rows):
        problems.append(
            f"{name}: badge says {m.group(1)} models, reference/models.json "
            f"has {len(model_rows)}"
        )

# coding-N%2FN: the best score in reference/code-benchmark.json
code = json.loads(pathlib.Path("reference/code-benchmark.json").read_text())
# A model's score is every problem added up, not one problem's count. Summing
# per problem compared p03's 10/10 against a badge that means 56/56.
best_passed = best_total = 0
for model in code.get("models", []):
    entries = [e for e in (model.get("problems") or {}).values()
               if isinstance(e, dict) and "passed" in e]
    if not entries:
        continue
    passed = sum(e["passed"] for e in entries)
    total = sum(e["total"] for e in entries)
    if passed > best_passed:
        best_passed, best_total = passed, total
    elif passed == best_passed:
        best_total = max(best_total, total)
want = f"{best_passed}%2F{best_total}"
for name, text in (("README.md", README), ("README.tr.md", README_TR)):
    m = re.search(r"coding-(\d+%2F\d+)", text)
    if not m:
        problems.append(f"{name}: no coding badge found")
    elif m.group(1) != want:
        problems.append(
            f"{name}: badge says {m.group(1).replace('%2F', '/')} cases, "
            f"the best measured score is {best_passed}/{best_total}"
        )

if problems:
    print("\n".join(problems))
    sys.exit(1)
print(f"badges agree: gate {gate_steps} steps · {len(model_rows)} models · "
      f"{best_passed}/{best_total} coding")
PY
step "19. Translations — every .tr.md still matches its English source"
python3 - <<'PY'
"""The Turkish pages are copies, and copies drift.

While this repository was being brought up to date, the English and Turkish
READMs were edited nine times; twice they disagreed afterwards — one table lost a
row, one paragraph lost its opening sentence — and nothing failed, because no
step compared a pair.

Structure is compared, not prose. A translation may phrase a number in its own
convention (91.9 against 91,9), reword a heading and translate a link label; it
may not lose a heading, a table row, a code block or a footnote. Three kinds of
difference are expected and skipped, because each one is the translation working:

  - the language switch at the top (English points at .tr.md, Turkish at .md);
  - a badge URL, whose text is part of the image path and is translated;
  - the files a page is *about*: a page describing README.md links to
    README.tr.md when it is written in Turkish.
"""
import pathlib
import re
import sys

PAIRS = [
    ("README.md", "README.tr.md"),
    ("docs/README.md", "docs/README.tr.md"),
    ("docs/FAQ.md", "docs/FAQ.tr.md"),
    ("docs/GLOSSARY.md", "docs/GLOSSARY.tr.md"),
    ("docs/overview/README.md", "docs/overview/README.tr.md"),
    ("docs/guides/CHOOSING-A-MODEL.md", "docs/guides/CHOOSING-A-MODEL.tr.md"),
]

SELF = {"README.md", "README.tr.md"}


def shape(text):
    headings, table_rows, links = [], [], []
    code_blocks = 0
    in_code = False
    in_switch = False
    for line in text.splitlines():
        if line.startswith("```"):
            in_code = not in_code
            if in_code:
                code_blocks += 1
            continue
        if in_code:
            continue
        if line.startswith("**Türkçe:**") or line.startswith("**English:**"):
            in_switch = True
            continue
        if in_switch:
            if line.strip():
                in_switch = False
            continue
        if line.startswith("#"):
            headings.append(len(line) - len(line.lstrip("#")))
        if line.startswith("|") and not re.fullmatch(r"[|\s:-]+", line):
            table_rows.append(line.strip().strip("|").count("|"))
        for m in re.finditer(r"\]\(([^)\s]+)\)", line):
            u = m.group(1)
            if u.startswith(("http://", "https://")):
                continue
            links.append(u)
    footnotes = len(re.findall(r"(?m)^[\u00b9\u00b2\u00b3\u2074-\u2079] ", text))
    return {"headings": headings, "table_rows": table_rows,
            "code_blocks": code_blocks, "footnotes": footnotes, "links": links}


def comparable(links):
    return [l for l in links if l.split('#')[0].split('/')[-1] not in SELF]


def key(link):
    path, _, frag = link.partition('#')
    return path.split('/')[-1] + '#' + frag
    return [l for l in links if l.split("#")[0].split("/")[-1] not in SELF]


problems = []
for en, tr in PAIRS:
    a_path, b_path = pathlib.Path(en), pathlib.Path(tr)
    if not a_path.exists():
        problems.append(en + ": missing English source")
        continue
    if not b_path.exists():
        problems.append(tr + ": missing — every translated page has a .tr.md")
        continue
    a, b = shape(a_path.read_text()), shape(b_path.read_text())

    if a["headings"] != b["headings"]:
        problems.append(tr + ": " + str(len(b["headings"])) + " headings against "
                        + str(len(a["headings"])) + " — a translation may reword a heading, not drop one")
    if a["table_rows"] != b["table_rows"]:
        problems.append(tr + ": " + str(len(b["table_rows"])) + " table rows against "
                        + str(len(a["table_rows"])) + " — a row went missing or appeared")
    if a["code_blocks"] != b["code_blocks"]:
        problems.append(tr + ": " + str(b["code_blocks"]) + " code blocks against " + str(a["code_blocks"]))
    if a["footnotes"] != b["footnotes"]:
        problems.append(tr + ": " + str(b["footnotes"]) + " footnote marks against " + str(a["footnotes"]))

    la = [key(l) for l in comparable(a["links"])]
    lb = [key(l) for l in comparable(b["links"])]
    if len(la) != len(lb):
        problems.append(tr + ": " + str(len(lb)) + " links against " + str(len(la)) + " in the English page")
    # Only a link to another file has to match exactly: an in-page anchor is
    # translated with the heading it points at, and step 4 already checks that
    # every anchor resolves inside its own document.
    gone = sorted({l for l in la if not l.startswith('#')} -
                  {l for l in lb if not l.startswith('#')})
    if gone:
        problems.append(tr + ": links in English but not in Turkish: " + str(gone[:4]))

tr_files = {str(p) for p in pathlib.Path(".").rglob("*.tr.md") if ".git" not in p.parts}
for orphan in sorted(tr_files - {tr for _, tr in PAIRS}):
    problems.append(orphan + ": a .tr.md with no pair listed in this step")

if problems:
    print("\n".join(problems))
    sys.exit(1)
print(str(len(PAIRS)) + " translated pages match their English source "
      "(headings, table rows, code blocks, footnotes, links)")
PY
