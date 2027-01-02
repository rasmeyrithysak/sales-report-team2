# Task 5: Comparison of Four Multitasking Models (`ModelComparison`)

## Method & Hardware
- **Hardware:** Apple M2, 8 physical cores, 8 logical CPUs
- **OS / JDK:** macOS, JDK 25
- **Data set:** `data-big` (90 files, 1,800,000 rows)
- **Method:** 1 warm-up run followed by 5 measured runs per model; median wall time, speed-up relative to `sequential`, average CPU %, and peak parent JVM thread count are reported. All outputs were verified with `ReportCheck.requireSameTotals`. Executed twice.

## Results — Run 1

| Model | Median (ms) | Speed-up | CPU % | Peak Threads | Crash in one branch |
|---|---:|---:|---:|---:|---|
| sequential | 1,001 | 1.00× | 17.4% | 6 | Stops remaining branches (same JVM) |
| pool-8 | 417 | 2.40× | 69.5% | 14 | `System.exit` kills entire JVM; unhandled exception fails future |
| virtual | 385 | 2.60× | 76.8% | 15 | Same JVM fault domain as platform pool |
| process | 900 | 1.11× | 0.1% | 18 | Isolated: other 2 branches finish normally with exit code `0` |

## Results — Run 2

| Model | Median (ms) | Speed-up | CPU % | Peak Threads | Crash in one branch |
|---|---:|---:|---:|---:|---|
| sequential | 990 | 1.00× | 17.6% | 6 | Stops remaining branches (same JVM) |
| pool-8 | 381 | 2.60× | 68.7% | 14 | `System.exit` kills entire JVM; unhandled exception fails future |
| virtual | 345 | 2.87× | 74.2% | 15 | Same JVM fault domain as platform pool |
| process | 895 | 1.11× | 0.1% | 18 | Isolated: other 2 branches finish normally with exit code `0` |

## Explaining Two Surprising Numbers

1. **Why `process` shows `0.1%` CPU:** `CpuMeter` measures CPU time consumed by the **parent JVM** process only. In the process model, the actual CSV parsing and aggregation happen inside the three child `WorkerMain` JVMs, so the parent JVM spends almost all of its time waiting on pipes and `waitFor()`.
2. **Why `process` (`895–900 ms`, `1.11×`) is slower than `pool-8` (`381–417 ms`, `2.40–2.60×`):** Each child JVM has to start up cold (loading classes and JIT-warming from scratch) and processes its entire branch sequentially on a single thread, whereas `pool-8` and `virtual` reuse a warm JVM and spread all 90 files across all 8 cores.
