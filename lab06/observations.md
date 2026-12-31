# Task 1: processes and threads

## Hardware
| CPU | Cores | Logical CPUs | RAM | OS | JDK |
|-----|-------|--------------|-----|----|-----|
| Intel Core i5-13420H (13th Gen) | 8 | 12 | 15.6 GB | Windows 11 Home Single Language | 25.0.2 |

## Measurements (data-big)
| | pool | virtual |
|---|---|---|
| java threads after a run / peak | 7–19 (mostly 19) / 19 | 20 / 20 |
| jcmd Thread.print entries | 41 | 42 |
| pool-…-thread-… | 12 | 0 |
| ForkJoinPool workers (carriers) | 0 | 12 |
| GC Thread#… | 10 | 10 |
| other G1 threads | 6 | 6 |
| C1/C2 compiler threads | 2 | 2 |
| main | 1 | 1 |
| other JVM threads | 10 | 11 |
| OS threads | 43 | 46 |
| memory (MB) | 3,577 | 2,113 |
| CPU % | 79 | 80 |
| CPU time used (ms) / run time (s) | 573,031 / 60 | 191,875 / 20 |

OS threads, memory and CPU % were read once during each run with PowerShell `Get-Process`. VS Code with its Java language server was running during the measurements.

The pool-mode count after a run varies because our `PoolReportEngine` calls `shutdown()` without waiting for the threads to end, so some are still alive when they are counted.

## Questions
**(a) Why does the OS show more threads than "java threads"?**
"java threads" comes from `ThreadMXBean`, which counts live Java platform threads only. The OS counts every native thread in the process, including the JVM's own garbage collector threads (`GC Thread#…`, `G1 …`) and JIT compiler threads (`C1`/`C2 CompilerThread…`).

**(b) Which threads are yours?**
`main`, plus the workers that run our file tasks: `pool-…-thread-…` in pool mode (12 of them, one per logical CPU). In virtual mode our tasks are virtual threads, which run on `ForkJoinPool` carrier threads; `Thread.print` does not list the virtual threads themselves.

**(c) Why is "CPU time used" much larger than the wall time?**
CPU time is added up over all threads of the process. When several logical CPUs run our threads and GC threads at the same moment, each one adds its own time, so the total can be several times the elapsed time. In pool mode, 573 s of CPU time in about 60 s means about 9.5 of the 12 logical CPUs were busy on average.
