# Task 5: Deadlock

## What I did
I ran `DeadlockDemo broken` (pid 26900), waited for "clerks still running: deadlock?" and saved
`jcmd 26900 Thread.print` into `lab05/deadlock-dump.txt`. The dump contains "Found one Java-level deadlock".

## Reading the dump

| Thread | State | Lock it holds | Lock it waits for | Source line |
|--------|-------|---------------|-------------------|-------------|
| clerk-PNH-to-REP | BLOCKED (on object monitor) | 0x0000000715a22d38 (BranchLedger PNH) | 0x0000000715949ef0 (BranchLedger REP) | RevenueCorrections.java:16, called from DeadlockDemo.java:19 |
| clerk-REP-to-PNH | BLOCKED (on object monitor) | 0x0000000715949ef0 (BranchLedger REP) | 0x0000000715a22d38 (BranchLedger PNH) | RevenueCorrections.java:16, called from DeadlockDemo.java:28 |

Line 16 of the broken version is `from.add(amount.negate());`. The dump reports line 16, but the lock the thread waits for is the inner `synchronized (to)` on line 15: the thread already holds `from`, and locking `from` again would succeed (monitors are reentrant). The reported line is the first statement inside the block that is being entered.

moveBroken locks `from` first, so I know clerk-PNH-to-REP holds the PNH ledger and clerk-REP-to-PNH holds the REP ledger.
The dump itself only shows the addresses.

Excerpt from the dump:

```
"clerk-PNH-to-REP":
  waiting to lock monitor 0x000001ff5c440ab0 (object 0x0000000715949ef0, a edu.itc.salesreport.engine.BranchLedger),
  which is held by "clerk-REP-to-PNH"

"clerk-REP-to-PNH":
  waiting to lock monitor 0x000001ff5c2351f0 (object 0x0000000715a22d38, a edu.itc.salesreport.engine.BranchLedger),
  which is held by "clerk-PNH-to-REP"
```

## Why it deadlocks
The two threads take the same two locks in opposite order. Each one holds one lock and waits for the other,
so neither can ever continue (a cycle: circular wait). A monitor lock is held until the block ends and a
BLOCKED thread cannot give up, so nothing breaks the cycle.

## The fix: one global lock order
`move` now always locks the ledger with the alphabetically smaller branch code first, whatever the direction
of the transfer. Both clerks then ask for PNH before REP, so a cycle cannot form: the thread that gets PNH
first also gets REP, finishes, and releases both.
