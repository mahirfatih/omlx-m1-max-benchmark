# Model map

One page that answers a single question: **which local model for which job**, and how fast
it actually ran on this machine.

- [`model-map-light.png`](model-map-light.png) — the poster, light theme, 2000 px wide (default)
- [`model-map-dark.png`](model-map-dark.png) — the same poster, dark theme
- Size: 2000×4378 px (~0.69 MB), 16 rows sorted by speed (tok/s descending)
- [`model-map.html`](model-map.html) — the interactive original; the theme button switches
  between the two without a reload

## What it shows

The sixteen LLMs this repository benchmarks, **ordered by measured speed** (tok/s,
descending): Qwen4 oQ4e 91.9 -> Devstral 12.4. The left column says which job the model
takes (default, second opinion, uncensored, fast coding, long context, and the one that
is not worth loading); the bar is decode throughput in tokens per second, linear from 0
to the fastest model (91.9 tok/s, Qwen4 code generation, re-measured 2026-12-09). Dated
badges mark the 2026-12-17, 2026-12-19 and 2026-12-25 checkpoints; three cards underneath summarise
the measurement (coding 9/16, hallucination 12/14, long context 10/16). Each row is colour-striped by job (legend under the header); the Hugging Face links are hidden anchors kept for the test that checks every README link appears in the poster.

Every number comes from the tables in this repository; none of it is new measurement.

## Scope

Text only. Image and video generation do not run on oMLX, so they are not on this poster.

## Regenerating the PNGs

```sh
python3 scripts/render/render-model-map.py
```

With no arguments it renders both themes to the committed paths. To send one
theme somewhere else, name the page, the output and the theme:

```sh
python3 scripts/render/render-model-map.py docs/model-map/model-map.html \
  /tmp/model-map-dark.png dark
```

The script needs Chromium at `/Applications/Chromium.app/Contents/MacOS/Chromium` and
nothing else — it renders at 2×, finds the last non-background row, and crops to it, so the
PNG never carries empty space and never cuts the footer. It deletes its own temporary files.

If a number in the poster changes, change it in the HTML, re-run both commands, and commit
the HTML and both PNGs together — `test/test.sh` fails if they disagree with the tables.
