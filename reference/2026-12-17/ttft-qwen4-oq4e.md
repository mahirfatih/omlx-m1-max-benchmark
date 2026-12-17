# Time to first token across context lengths

- **Date:** 2026-12-17
- **Metric:** server time_to_first_token, after one untimed warmup per length
- **Repetitions:** 3 per length, median reported

| Model | Target tokens | Prompt tokens | TTFT (s) | Prefill (tok/s) | Runs |
| :--- | ---: | ---: | ---: | ---: | :--- |
| `Qwen4-35B-A3B-oQ4e-mtp` (`qwen4-mtp`) | 8192 | 8063 | **0.1** | 80630.0 | [0.22, 0.1, 0.1] |
|  | 16384 | 16203 | **0.19** | 85278.9 | [0.35, 0.19, 0.18] |
|  | 32768 | 32567 | **0.31** | 105054.8 | [0.57, 0.3, 0.31] |
|  | 60000 | 60667 | **0.56** | 108333.9 | [0.83, 0.56, 0.46] |
