# ADR-006: Multitasking model for the monthly report system

- **Status:** proposed
- **Date:** 2027-01-02
- **Deciders:** Chin Menghong (`menghong22`), Teammate (`heang201718-bit`)
- **Reviewed by:** *(add names of the reviewing pair after peer review)*

## Context
The Angkor Mart monthly report processes 90 daily CSV files (~1.8 million rows in `data-big`) on an Apple M2 (8 physical / 8 logical cores, macOS, JDK 25). Every multitasking model must produce identical totals to `SequentialReportEngine`. In addition, the PDF rendering library uses native code and crashed twice last month, requiring fault isolation so one crash cannot bring down the whole report system.

## Decision

| Part of the work | Model | Evidence (file: number) |
|---|---|---|
| Download day files from branches | **Virtual threads** | `io-results.md`: blocking I/O scales dramatically better on virtual threads without allocating hundreds of OS threads |
| Parse and add up the rows | **Platform thread pool (`pool-8`)** | `cpu-results.md`: `pool-8` hits **321–332 ms** (**3.26×–3.32×** speed-up) on 8 cores, beating `pool-16` (331–352 ms) and `pool-64` (361–451 ms) |
| Render the PDF (native library) | **Separate worker process (`ProcessBuilder`)** | `process-run.md`: when `PNH` crashed (`exit code 1`) or `REP` hung (killed after 10 s), the other two branches still finished normally |
| Report viewer UI (Lab-03) | **Single UI thread + background tasks** | `comparison.md`: keeps the UI responsive without spawning unnecessary child JVMs |
| Run an analyst's Python script | **Separate worker process (`ProcessBuilder`)** | `process-run.md`: external scripts need OS-level isolation, exit-code checking, and timeout termination (`destroyForcibly()`) |

## Consequences
- **Good:** Strong fault isolation for native/external code (crashes and hangs are contained per process), optimal CPU throughput for CSV parsing (`pool-8`), and low overhead for slow network I/O (virtual threads).
- **Bad (the price we accept):** Higher startup overhead and memory footprint for each worker JVM (as seen in `comparison.md`: `895–900 ms` vs `381–417 ms` in-process), plus the need to serialize data over stdout/IPC pipes (`SummaryLine`).

## Alternatives we rejected
1. **Run everything in a single `pool-8` JVM** — rejected because native PDF crashes or `System.exit(1)` would kill the entire report process instead of isolating the failed branch.
2. **Run every stage as a separate JVM process** — rejected because starting cold JVMs for CPU-bound CSV parsing reduced speed-up to **1.11×** (`895–900 ms`) compared to **2.40×–3.32×** in-process.