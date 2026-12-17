# Time to first token across context lengths

- **Date:** 2026-12-17
- **Metric:** server time_to_first_token, after one untimed warmup per length
- **Repetitions:** 3 per length, median reported

| Model | Target tokens | Prompt tokens | TTFT (s) | Prefill (tok/s) | Runs |
| :--- | ---: | ---: | ---: | ---: | :--- |
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` (`qwen4u-mtp`) | 8192 | 8063 | **0.1** | 80630.0 | [0.22, 0.1, 0.1] |
|  | 16384 | 16203 | **0.19** | 85278.9 | [0.32, 0.19, 0.19] |
|  | 32768 | 32567 | **0.3** | 108556.7 | [0.55, 0.3, 0.3] |
|  | 60000 | 60667 | **0.46** | 131884.8 | [0.77, 0.46, 0.44] |
