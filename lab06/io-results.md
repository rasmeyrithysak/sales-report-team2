# Task 2: waiting work, platform pool vs virtual threads

## Method
`IoBenchmark` reads the small set as pages of 500 rows; each page blocks for 20 ms (`SlowStorage`). Each configuration runs in a fresh JVM: 1 warm-up run, then 5 measured runs, median reported. Latency is measured from submission. The whole set was run twice. Every run is checked against the revenue of `SequentialReportEngine`.

Hardware: Intel Core i5-13420H, 8 cores, 12 logical CPUs, 15.6 GB RAM, Windows 11, JDK 25.0.2. VS Code with its Java language server was running.

## Set 1
| mode | median ms | pages/s | p50 ms | p95 ms | CPU % |
|------|-----------|---------|--------|--------|-------|
| pool-4 | 4878 | 185 | 2457 | 4643 | 1.9 |
| pool-16 | 1255 | 717 | 633 | 1191 | 8.6 |
| pool-64 | 335 | 2687 | 168 | 315 | 21.0 |
| pool-256 | 118 | 7627 | 67 | 138 | 68.3 |
| virtual | 106 | 8491 | 71 | 144 | 73.1 |

## Set 2
| mode | median ms | pages/s | p50 ms | p95 ms | CPU % |
|------|-----------|---------|--------|--------|-------|
| pool-4 | 4961 | 181 | 2484 | 4705 | 2.2 |
| pool-16 | 1253 | 718 | 628 | 1184 | 6.3 |
| pool-64 | 329 | 2736 | 168 | 307 | 25.8 |
| pool-256 | 119 | 7563 | 60 | 152 | 73.0 |
| virtual | 109 | 8257 | 70 | 104 | 68.5 |

The two sets agree on median time and throughput (within 3 %). p95 differs more for pool-256 and virtual (virtual: 144 ms, then 104 ms).

## Throughput chart (1,000 pages/s, set 1)
```mermaid
xychart-beta
  title "Waiting work: throughput (1,000 pages/s)"
  x-axis [pool-4, pool-16, pool-64, pool-256, virtual]
  y-axis 0 --> 9
  bar [0.19, 0.72, 2.69, 7.63, 8.49]
```

## Pool-4 arithmetic
900 pages / 4 threads = 225 pages per thread.
W = 4878 ms / 225 = 21.7 ms per page (set 1).
Maximum throughput = 4 / 0.0217 s ≈ 185 pages/s (measured: 185).
W is a bit more than 20 ms because each page is also parsed and added up while the thread is held, and `sleep` wakes slightly late (OS timer).

## Questions
**Why is the CPU utilisation so low for pool-4?**
Only 4 tasks can be in progress, and each spends almost all of its time sleeping (waiting for storage). A sleeping thread uses no CPU, so the CPU is almost idle (about 2 %) while the other pages wait in the queue.

**Why does virtual need far fewer platform threads than pool-256 to be faster?**
A pool thread stays occupied while it waits, so at most 256 pages can wait at once. A virtual thread unmounts from its carrier when it blocks, so all 900 pages can wait at the same time while only 12 carrier threads (one per logical CPU) do the parsing.

On our machine the gain over pool-256 is small (106 ms against 118 ms in set 1). With 256 threads the waiting is already mostly overlapped, and with CPU use near 70 % for both, parsing takes a large share of the time. The main advantage is that virtual threads reach this speed without 256 platform threads or a pool size to tune.
