# Challenge: Back-pressure with `java.util.concurrent.Flow`

## Hardware & Method
- **Hardware:** Apple M2, 8 physical / 8 logical cores, macOS, JDK 25
- **Data set:** `data` (90 files, 449,959 valid rows)
- **Expected revenue:** `4848903.39` (matches `SequentialReportEngine`)
- **Slow parser simulation:** `1 ms` sleep per batch of `256` rows

## Results

| Mode | Heap Limit | Rows | Revenue | Max Buffered | Wall Time | Peak Heap | Outcome |
|---|---|---:|---:|---:|---:|---:|---|
| `flow` | default | 449,959 | 4848903.39 | **288** | 3,174 ms | 105 MB | Passed |
| `unbounded` | default | 449,959 | 4848903.39 | **380,880** | 3,170 ms | 200 MB | Passed |
| `flow` | `-Xmx48m` | 449,959 | 4848903.39 | **288** | 3,137 ms | 47 MB | **Survived** |
| `unbounded` | `-Xmx48m` | — | — | — | — | — | **`OutOfMemoryError: Java heap space`** |

## Analysis

Both modes take about **3.17 seconds** because the slow parser (`1 ms` per batch) sets the pace. However, with `Flow` back-pressure, `ParsingSubscriber` requests only `BATCH` (256) rows at a time via `request(n)`, so `SubmissionPublisher.submit()` blocks when the buffer is full and at most **288 rows** sit in memory—allowing the process to survive inside a **48 MB** heap (`47 MB` peak). Without back-pressure, the reader never waits, piling up **380,880 rows** in `ConcurrentLinkedQueue` (`200 MB` peak heap) and crashing immediately with `OutOfMemoryError` when constrained to `-Xmx48m`.

## Why Dropping Rows Would Be Wrong for a Sales Report

Dropping rows when the buffer is full is acceptable for real-time telemetry, metrics, or live UI charts where a newer reading replaces an older one. For a **monthly sales report**, however, every single row represents a real financial transaction. Silently dropping even a few rows would corrupt branch revenue, discounts, receipt counts, and category totals—violating the project's core correctness rule that every model must produce the exact same totals as `SequentialReportEngine` (`ReportCheck.requireSameTotals`).
