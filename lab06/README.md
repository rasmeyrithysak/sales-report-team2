# Lab-06 · Concept of Multitasking

| File | Task | Content |
|---|---|---|
| `observations.md` | 1 | Processes, threads, hardware, and answers |
| `thread-dump.txt` / `thread-dump-virtual.txt` | 1 | `jcmd <pid> Thread.print` dumps |
| `io-results.md` / `results-raw.txt` | 2 | Waiting work benchmark, table, and chart |
| `cpu-results.md` | 3 | Computing work benchmark (`pool-1` to `pool-64`, `virtual`) and speed-up chart |
| `process-run.md` | 4 | Worker process outputs, crash/hang drills, exit codes table |
| `comparison.md` | 5 | Four multitasking models comparison on `data-big` |
| `adr-006-multitasking-model.md` | 5 | Architecture Decision Record with evidence-based model choices |

## Inputs reused

| Input | From | Commit or tag |
|---|---|---|
| `ReportEngine`, `SequentialReportEngine`, `PoolReportEngine` | Lab-04 | `main` / starter kit A |
| `ExecutorReportEngine`, `CpuMeter`, `Stats`, `SlowStorage`, `ReportCheck` | Lab-06 | kit B |

## Contributions

| Member | Tasks Completed | Files |
|---|---|---|
| Teammate (`heang201718-bit`) | Tasks 1 & 2 | `ObserveRun.java`, `IoBenchmark.java`, `observations.md`, `thread-dump.txt`, `io-results.md`, `results-raw.txt`, `run-measurements.ps1` |
| Chin Menghong (`menghong22`) | Tasks 3, 4 & 5 | `CpuBenchmark.java`, `SummaryLine.java`, `WorkerMain.java`, `ProcessReportEngine.java`, `ProcessReportEngineTest.java`, `ModelComparison.java`, `cpu-results.md`, `process-run.md`, `comparison.md`, `adr-006-multitasking-model.md`, `README.md` |

## Change log

| Date | Author(s) | Change |
|---|---|---|
| 2026-12-31 | `heang201718-bit` | Completed Tasks 1 & 2 (`ObserveRun`, `IoBenchmark`, observations, I/O results) |
| 2027-01-02 | `menghong22` | Completed Tasks 3, 4 & 5 (`CpuBenchmark`, `WorkerMain`, `ProcessReportEngine`, `ModelComparison`, reports, ADR-006, README) |