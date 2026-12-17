# Time to first token across context lengths

- **Date:** 2026-12-17
- **Metric:** server time_to_first_token, after one untimed warmup per length
- **Repetitions:** 3 per length, median reported

| Model | Target tokens | Prompt tokens | TTFT (s) | Prefill (tok/s) | Runs |
| :--- | ---: | ---: | ---: | ---: | :--- |
| `Qwen4-35B-A3B-oQ3h-mtp` (`oq3h-mtp`) | 8192 | 8063 | **0.11** | 73300.0 | [0.23, 0.11, 0.11] |
|  | 16384 | 16203 | **0.19** | 85278.9 | [0.35, 0.19, 0.19] |
|  | 32768 | 32567 | **0.31** | 105054.8 | [0.51, 0.31, 0.31] |
|  | 60000 | 60667 | **0.46** | 131884.8 | [0.83, 0.46, 0.46] |
