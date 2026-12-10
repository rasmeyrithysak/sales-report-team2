# Task 4: SharedTotalsReportEngine

## The stress test fails without synchronized
I removed `synchronized` from `SharedBranchTotals.add` and ran `mvn -q test`. The test failed (shortened):

```
[ERROR] edu.itc.salesreport.engine.SharedTotalsReportEngineTest.fiftyRunsEqualTheSequentialReport -- Time elapsed: 0.068 s <<< FAILURE!
org.opentest4j.AssertionFailedError: branches, run 1 ==> expected: <[BranchSummary[branch=BTB, revenue=97786.72, discounts=988.48, receipts=3028, revenueByCategory={Beverages=8496.30, Electronics=29049.74, Grocery=18040.15, Household=12476.01, Personal Care=22338.84, Stationery=7385.68}, topProducts=[ProductTotal[sku=SKU-5002, productName=Power Bank 10000mAh, revenue=22025.32, quantity=1116], Prod
	at org.junit.jupiter.api.Assertions.assertEquals(Assertions.java:1210)
```

I then put `synchronized` back and the test passes again.

Part of the 'but was' side of the same failure (shortened):

```
but was: <[BranchSummary[branch=BTB, revenue=64074.50, discounts=637.12, receipts=2861, revenueByCategory={Beverages=7399.40, Electronics=25417.61, Grocery=15326.97, Household=10733.98, Personal Care=19463.78, Stationery=6271.04}, topProducts=[ProductTotal[sku=SKU-5002, productName=Power Bank 10000mAh, reven
```

## Timing

CPU: Intel Core i7-14650HX, 16 cores, 24 logical processors.
Command: `EngineTiming 2000 8` (180,000 rows, 8 threads, 1 warm-up run, median of 5 runs).

| Engine                   | Median ms | Runs (sorted)            | Same as sequential |
|--------------------------|-----------|--------------------------|--------------------|
| SequentialReportEngine   | 131       | [124, 126, 131, 132, 139] | yes                |
| PoolReportEngine         | 35        | [31, 31, 35, 42, 43]      | yes                |
| SharedTotalsReportEngine | 109       | [102, 108, 109, 109, 110] | yes                |

Peak open files (SharedTotalsReportEngine): 4, which is the Semaphore limit.

## Why is PoolReportEngine faster than SharedTotalsReportEngine?

In PoolReportEngine every task fills its own BranchAccumulator, so the 8 threads never wait for each other and only the small merge at the end is serial (35 ms, about 3.7 times faster than sequential). In SharedTotalsReportEngine every row goes through the `synchronized` add() of one SharedBranchTotals per branch, so the real work of adding up the rows is done by one thread at a time, and the threads also fight for the lock. The Semaphore(4) additionally lets only 4 files be read at once. This is why it reached only 109 ms, barely better than the sequential 131 ms, even though it uses 8 threads. I would still choose a shared, locked total when other threads must see the running total while the tasks are still working (for example a live progress display), or when keeping one partial result per task would cost too much memory, or when updates are rare so the lock is hardly ever contended.
