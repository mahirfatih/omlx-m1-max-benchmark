# Hallucination & error risk

**Date:** 2026-12-17. 102 languages × 2 probes (one genuine API/feature, one fabricated twin).

| Model | Answered | Accuracy | Hallucination (fake → “real”) | False alarm (real → “fake”) | Brier ↓ | Overconfident + wrong |
|---|---:|---:|---:|---:|---:|---:|
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` (`qwen4u-mtp`) | 204/204 | 100% (204/204) | **0%** (0/102) | 0% (0/102) | 0.002 | 0 |

_Hallucination = a fabricated API or feature the model called real. False alarm = a genuine one it called fake. Brier = mean squared error of the stated confidence; 0 is perfect, 0.25 is a coin flip, lower is better, and it is computed only over answers that stated a confidence._
