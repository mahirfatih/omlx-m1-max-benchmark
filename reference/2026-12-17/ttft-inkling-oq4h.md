# Time to first token across context lengths

- **Date:** 2026-12-17
- **Metric:** server time_to_first_token, after one untimed warmup per length
- **Repetitions:** 3 per length, median reported

| Model | Target tokens | Prompt tokens | TTFT (s) | Prefill (tok/s) | Runs |
| :--- | ---: | ---: | ---: | ---: | :--- |
| `Inkling-2-Mini-oQ4h-mtp` (`inkling-oq4h-mtp`) | 8192 | 7288 | **0.06** | 121466.7 | [0.22, 0.06, 0.06] |
|  | 16384 | 14552 | **0.13** | 111938.5 | [0.34, 0.13, 0.13] |
|  | 32768 | 29016 | **0.21** | 138171.4 | [0.56, 0.21, 0.21] |
|  | 60000 | 53476 | **0.32** | 167112.5 | [0.83, 0.32, 0.32] |
