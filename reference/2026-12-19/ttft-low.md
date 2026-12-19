# Time to first token across context lengths

- **Date:** 2026-12-19
- **Metric:** server time_to_first_token, after one untimed warmup per length
- **Repetitions:** 3 per length, median reported

| Model | Target tokens | Prompt tokens | TTFT (s) | Prefill (tok/s) | Runs |
| :--- | ---: | ---: | ---: | ---: | :--- |
| `Muse-Glimmer-1.5-30B-MLX-4bit` (`glimmer`) | 8192 | 6967 | **0.24** | 29029.2 | [0.36, 0.24, 0.24] |
|  | 16384 | 13777 | **0.25** | 55108.0 | [0.57, 0.24, 0.25] |
|  | 32768 | 27337 | **0.32** | 85428.1 | [0.85, 0.32, 0.32] |
|  | 60000 | 50309 | **0.46** | 109367.4 | [0.96, 0.46, 0.45] |
