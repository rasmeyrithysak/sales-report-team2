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