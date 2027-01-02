# Task 3: Computing work — pool sizing (`CpuBenchmark`)

## Method & Hardware
- **Hardware:** Apple M2, 8 physical cores, 8 logical CPUs
- **OS / JDK:** macOS, JDK 25
- **Data set:** `data-big` (90 files, 1,800,000 rows)
- **Method:** Each configuration ran inside the same benchmark script with 1 warm-up run followed by 5 measured runs; the median wall time and average CPU utilisation are reported. The full set was executed twice to verify consistency.

## Results — Run 1

| Engine | Median (ms) | Speed-up | CPU % |
|---|---:|---:|---:|
| pool-1 | 1,046 | 1.00× | 19.2% |
| pool-2 | 641 | 1.63× | 33.4% |
| pool-4 | 374 | 2.80× | 57.5% |
| pool-8 | 332 | 3.15× | 74.6% |
| pool-8 *(cores)* | 321 | 3.26× | 76.5% |
| pool-16 | 331 | 3.16× | 75.7% |
| pool-64 | 451 | 2.32× | 66.4% |
| virtual | 384 | 2.72× | 72.2% |

## Results — Run 2

| Engine | Median (ms) | Speed-up | CPU % |
|---|---:|---:|---:|
| pool-1 | 1,073 | 1.00× | 19.3% |
| pool-2 | 594 | 1.81× | 34.2% |
| pool-4 | 399 | 2.69× | 66.3% |
| pool-8 | 323 | 3.32× | 83.5% |
| pool-8 *(cores)* | 330 | 3.25× | 82.4% |
| pool-16 | 352 | 3.05× | 72.4% |
| pool-64 | 361 | 2.97× | 73.1% |
| virtual | 413 | 2.60× | 72.0% |

*(Note: `pool-8` appears twice because `List.of(1, 2, 4, 8, cores, 2 * cores, 8 * cores)` evaluates `cores = 8` on this 8-core Apple M2.)*

## Speed-up Chart (Run 2 vs Ideal)

```mermaid
xychart-beta
  title "CPU-bound speed-up vs ideal (Apple M2, 8 cores)"
  x-axis ["pool-1", "pool-2", "pool-4", "pool-8", "pool-16", "pool-64", "virtual"]
  y-axis "Speed-up (x)" 0 --> 9
  bar [1.00, 1.81, 2.69, 3.32, 3.05, 2.97, 2.60]
  line [1, 2, 4, 8, 8, 8, 8]