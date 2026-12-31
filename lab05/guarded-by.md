# Guarded by: every shared field that changes

| Class | Field | Guard | Why |
|-------|-------|-------|-----|
| UnsafeRunningTotals | rows, revenue, byCategory | none (on purpose) | the broken version of Task 1; threads lose updates |
| SynchronizedRunningTotals | rows, revenue, byCategory | lock of `this` | all three change together in add(), so one lock keeps them consistent |
| AtomicRunningTotals | rows | LongAdder (atomic) | a counter updated by every row; the sum is only read at the end |
| AtomicRunningTotals | revenue | AtomicReference + accumulateAndGet(BigDecimal::add) | one value, replaced by an atomic read-modify-write instead of get + set |
| AtomicRunningTotals | byCategory | ConcurrentHashMap + merge(...) | merge is atomic per key; get + put would lose updates |
| SharedBranchTotals | acc (BranchAccumulator) | lock of `this` | BranchAccumulator is not thread-safe, so add() and copy() both synchronize on the wrapper |
| BranchAccumulator | revenue, discounts, receipts, byCategory, byProduct, byPayment, byDay | none itself: confined to one thread (Sequential, Pool) or guarded by the lock of its SharedBranchTotals | it has no lock of its own; the owner is responsible |
| SharedTotalsReportEngine | open | AtomicInteger | counts files being read right now; changed by many threads |
| SharedTotalsReportEngine | peakOpen | AtomicInteger + accumulateAndGet(now, Math::max) | a running maximum must be updated atomically, otherwise a lower value could overwrite a higher one |
| SharedTotalsReportEngine | openFiles (Semaphore) | Semaphore (thread-safe itself) | the field is final; the semaphore guards its own permit count |
| SharedTotalsReportEngine | branches (local in generate) | ConcurrentHashMap + computeIfAbsent | every task may create the shared object of its branch; it must be created only once |
| SharedTotalsReportEngine | invalidRows (local in generate) | ConcurrentLinkedQueue | all tasks append; a plain ArrayList would lose entries |
| SharedTotalsReportEngine | done (local in generate, CountDownLatch) | CountDownLatch (thread-safe itself) | each task counts down once, in finally; main waits with a timeout |
| BranchLedger | revenue | lock of `this` | add() and revenue() are synchronized; move() also holds both ledger locks, always the smaller branch code first |
