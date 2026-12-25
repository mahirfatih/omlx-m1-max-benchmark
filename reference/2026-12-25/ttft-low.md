# Time to first token across context lengths

- **Date:** 2026-12-25
- **Metric:** server time_to_first_token, after one untimed warmup per length
- **Repetitions:** 3 per length, median reported

| Model | Target tokens | Prompt tokens | TTFT (s) | Prefill (tok/s) | Runs |
| :--- | ---: | ---: | ---: | ---: | :--- |
| `NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp` (`nemo-low`) | 8192 | 7059 | **0.05** | 141180.0 | [0.31, 0.04, 0.05] |
|  | 16384 | 14096 | **0.19** | 74189.5 | [0.52, 0.19, 0.1] |
|  | 32768 | 28108 | **0.4** | 70270.0 | [1.14, 0.4, 0.34] |
|  | 60000 | 51824 | **0.57** | 90919.3 | [1.6, 0.44, 0.57] |
