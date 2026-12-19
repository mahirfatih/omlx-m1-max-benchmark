# Hallucination & error risk

**Date:** 2026-12-19. 102 languages × 2 probes (one genuine API/feature, one fabricated twin).

| Model | Answered | Accuracy | Hallucination (fake → “real”) | False alarm (real → “fake”) | Brier ↓ | Overconfident + wrong |
|---|---:|---:|---:|---:|---:|---:|
| `Muse-Glimmer-1.5-30B-MLX-4bit` (`glimmer`) | 204/204 | 98% (201/204) | **3%** (3/102) | 0% (0/102) | 0.01 | 0 |

_Hallucination = a fabricated API or feature the model called real. False alarm = a genuine one it called fake. Brier = mean squared error of the stated confidence; 0 is perfect, 0.25 is a coin flip, lower is better, and it is computed only over answers that stated a confidence._

## Most-fooled languages (pooled over models)

| Language | Models that called the fake real |
|---|---:|
| `asciidoc` | 1/1 |
| `markdown` | 1/1 |
| `smalltalk` | 1/1 |
