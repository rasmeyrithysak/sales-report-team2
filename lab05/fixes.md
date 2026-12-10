## Experiment 1: wrong lock
`synchronized (new Object())`: 20 of 20 runs wrong (lowest rows 2559 of 4500).
Each call to add() creates its own new Object and locks that one, so two
threads never lock the same object and never block each other. The code looks
synchronized but protects nothing. A lock only works if all threads use the
same lock for the same data.

## Experiment 2: volatile
`volatile` on rows and revenue: 20 of 20 runs wrong (lowest rows 3008 of 4500).
volatile only makes a write visible to other threads. It does not make
`rows++` atomic: it is still three steps (read, add, write), and another
thread can slip in between them, so updates are still lost. volatile also does
nothing for the HashMap, where get then put is a check-then-act race.

## Why is t.revenue() computed before the synchronized block?
It only reads `t` (an immutable record) and touches no shared data, so it needs
no lock. Keeping it outside makes the critical section shorter, so threads wait
less for each other.
## Task 3: atomics and ConcurrentHashMap.merge

### Why getOrDefault + put still loses updates
With `getOrDefault` + `put`, rows (4500) and revenue (32010.50) were right, but 20 of 20 runs were wrong because the category totals were too low
(for example Grocery 5439.50 instead of 5509.50). Each call on a ConcurrentHashMap is thread-safe, but the two calls together are not atomic.
Two threads can read the same old value, and the second `put` overwrites the first one's addition.
`merge` does the read, add and write as one atomic step, giving 0 wrong runs.

### Timing
CPU: Intel Core i7-14650HX, 16 cores, 24 logical processors. 180,000 rows, 1 warm-up, median of 5 runs.

| impl   | threads | median ms |
|--------|---------|-----------|
| sync   | 1       | 13        |
| sync   | 2       | 20        |
| sync   | 4       | 25        |
| sync   | 8       | 24        |
| atomic | 1       | 11        |
| atomic | 2       | 24        |
| atomic | 4       | 34        |
| atomic | 8       | 49        |

### Do more threads make these totals faster?
No. One thread was the fastest for both versions. Every row updates the same few shared values, so there is high contention.
With `synchronized`, threads wait for the single lock. With atomics, `AtomicReference` has to retry its compare-and-swap when another thread
changed the value first, repeating the BigDecimal addition, and updates to the same category in `merge` must wait for each other.
This is why atomic with 8 threads (49 ms) was slower than sync with 8 threads (24 ms).
