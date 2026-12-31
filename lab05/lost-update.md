CPU: 13th Gen Intel(R) Core(TM) i5-13420H  , 8 cores

| Threads | Rows per file | Wrong runs (of 20) | Lowest rows seen | Expected rows |
|---------|---------------|--------------------|------------------|---------------|
| 1       | 50            | 0                  | 4500             | 4500          |
| 2       | 50            | 20                 | 3805             | 4500          |
| 8       | 50            | 20                 | 2581             | 4500          |
| 8       | 500           | 20                 | 25422            | 45000         |

## Timeline: `rows++` loses one row (rows = 41 at the start)

| T1                       | T2                       |
|--------------------------|--------------------------|
| read rows → 41           |                          |
|                          | read rows → 41           |
| compute 41 + 1 = 42      |                          |
|                          | compute 41 + 1 = 42      |
| write rows = 42          |                          |
|                          | write rows = 42          |

Two rows were added, but rows is 42 instead of 43. One update is lost.

## Why
With one thread, the read, add and write steps always finish before the next
`add` starts, so nothing is overwritten. With more threads, the steps of
different threads interleave (read-modify-write is not atomic), so one thread
overwrites the other's result. More threads and more rows mean more overlaps,
so more updates are lost.