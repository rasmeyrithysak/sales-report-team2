# Lab-05: Threads communication and synchronization

## Files of this lab

| Path | Task | Purpose |
|------|------|---------|
| engine/RunningTotals.java | 1 | interface of the shared running totals |
| engine/UnsafeRunningTotals.java | 1 | totals without any guard: shows the lost update |
| engine/LostUpdateExperiment.java | 1, 2, 3 | runs the totals with many threads and counts wrong runs |
| lab05/lost-update.md | 1 | four runs, timeline of the lost update |
| engine/SynchronizedRunningTotals.java | 2 | totals guarded by the lock of `this` |
| test/.../RunningTotalsTest.java | 2, 3 | stress test of the totals classes |
| lab05/fixes.md | 2, 3 | explanation of the synchronized and atomic fixes |
| engine/AtomicRunningTotals.java | 3 | totals with LongAdder, AtomicReference, ConcurrentHashMap |
| engine/TotalsTiming.java | 3 | timing of the totals classes |
| engine/SharedBranchTotals.java | 4 | thread-safe wrapper around BranchAccumulator |
| engine/SharedTotalsReportEngine.java | 4 | one task per file, shared totals, latch and semaphore |
| test/.../SharedTotalsReportEngineTest.java | 4 | 50 runs equal to the sequential report, peak open files <= 4 |
| engine/EngineTiming.java | 4 | median timing of three engines |
| lab05/engine.md | 4 | failure without the lock, timing table, sharing answer |
| engine/BranchLedger.java | 5 | revenue of one branch, guarded by `this` |
| engine/RevenueCorrections.java | 5 | moveBroken (deadlock) and move (global lock order) |
| engine/DeadlockDemo.java | 5 | two clerks moving revenue in opposite directions |
| test/.../RevenueCorrectionsTest.java | 5 | opposite moves finish and keep the sum 2000.00 |
| lab05/deadlock-dump.txt | 5 | jcmd Thread.print of the broken demo |
| lab05/deadlock.md | 5 | reading of the dump and the fix |
| lab05/guarded-by.md | 5 | guard of every shared changing field |
| lab05/README.md | 5 | this file |

## Inputs from earlier work

| Input | Source |
|-------|--------|
| engine/BranchAccumulator, ReportAssembler, ReportEngine, SequentialReportEngine, PoolReportEngine, model/MonthlyReport | fallback kit (added in commit 27c5552; no lab-04 tag exists in this repository) |
| ingest/SalesDataGenerator | fallback kit version (commit 27c5552 step), so the data matches the lab's numbers |
| model/, ingest/ parser classes, SalesAggregator, MonthFiles | earlier lab05 work (commit d053731) |

## Change log

| Date | Who | What |
|------|-----|------|
| 2026-12-10 | Rasmey Rithysak | Task 4 and 5: shared-totals engine, deadlock demo and fix, guarded-by table, README |
