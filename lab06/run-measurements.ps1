# Lab-06 Tasks 1 and 2: collects every number in one run.
# From the project folder:  powershell -ExecutionPolicy Bypass -File lab06\run-measurements.ps1
# Close browser video, games and IDE indexing first. Takes about 10 minutes.

Set-Location (Split-Path $PSScriptRoot -Parent)
$out = "lab06/results-raw.txt"
Set-Content -Path $out -Value "Lab-06 raw results" -Encoding utf8

function Log($text) {
    Write-Host $text
    Add-Content -Path $out -Value $text -Encoding utf8
}

Log "== Hardware =="
$cpu = @(Get-CimInstance Win32_Processor)[0]
$ram = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory
Log "CPU: $($cpu.Name)"
Log "Cores: $($cpu.NumberOfCores), logical CPUs: $($cpu.NumberOfLogicalProcessors)"
Log ("RAM: {0:N1} GB" -f ($ram / 1GB))
Log "OS: $((Get-CimInstance Win32_OperatingSystem).Caption)"
Log (javac --version | Out-String).Trim()
Log (mvn -v | Out-String).Trim()

mvn -q verify
if ($LASTEXITCODE -ne 0) { Log "BUILD FAILED: send me the console output"; exit 1 }
Log "mvn -q verify: OK"

$gen = "edu.itc.salesreport.ingest.SalesDataGenerator"
$seq = "edu.itc.salesreport.engine.SequentialReportEngine"
if (-not (Test-Path data/2026-09)) { java -cp target/classes $gen 2026-09 5000 data }
if (-not (Test-Path data-big/2026-09)) { java -cp target/classes $gen 2026-09 20000 data-big }

function Observe($mode, $seconds) {
    Log ""
    Log "== Task 1: $mode =="
    $log = "target/observe-$mode.txt"
    $p = Start-Process java -NoNewWindow -PassThru -RedirectStandardOutput $log `
        -ArgumentList "-cp", "target/classes", "edu.itc.salesreport.engine.ObserveRun", $mode, $seconds, "data-big"
    Start-Sleep -Seconds 6
    # take the pid from the program itself (java.exe may be only a launcher)
    $javaPid = [int](Select-String -Path $log -Pattern '^pid\s+(\d+)').Matches[0].Groups[1].Value

    $proc = Get-Process -Id $javaPid
    $before = $proc.TotalProcessorTime
    Start-Sleep -Seconds 4
    $proc.Refresh()
    $percent = ($proc.TotalProcessorTime - $before).TotalSeconds / 4 / $cpu.NumberOfLogicalProcessors * 100
    Log "OS threads: $($proc.Threads.Count)"
    Log ("Memory (working set): {0:N0} MB" -f ($proc.WorkingSet64 / 1MB))
    Log ("CPU: {0:N0} %" -f $percent)
    Log "jcmd -l:"
    Log (jcmd -l | Out-String).Trim()

    # the pool is closed after each run, so retry until worker threads show up
    foreach ($try in 1..5) {
        $dump = jcmd $javaPid Thread.print
        if ($dump -match '^"(pool-|ForkJoinPool-)') { break }
        Start-Sleep -Milliseconds 700
    }
    $file = if ($mode -eq "pool") { "lab06/thread-dump.txt" } else { "lab06/thread-dump-virtual.txt" }
    $dump | Out-File -FilePath $file -Encoding utf8

    $names = @($dump | Where-Object { $_.StartsWith('"') })
    Log "jcmd thread entries: $($names.Count)"
    $kinds = [ordered]@{
        'pool-...-thread-...'  = '^"pool-'
        'ForkJoinPool workers' = '^"ForkJoinPool'
        'GC Thread#'           = '^"GC Thread'
        'other G1 threads'     = '^"G1 '
        'C1/C2 compiler'       = '^"C[12] CompilerThread'
        'main'                 = '^"main"'
    }
    $counted = 0
    foreach ($k in $kinds.Keys) {
        $n = @($names | Where-Object { $_ -match $kinds[$k] }).Count
        $counted += $n
        Log "  ${k}: $n"
    }
    Log "  other JVM threads: $($names.Count - $counted)"

    $p.WaitForExit()
    Log (Get-Content $log | Out-String).Trim()
}

Observe "pool" 60
Observe "virtual" 20

foreach ($set in 1, 2) {
    Log ""
    Log "== Task 2: set $set =="
    foreach ($m in "pool-4", "pool-16", "pool-64", "pool-256", "virtual") {
        Log (java -cp target/classes edu.itc.salesreport.engine.IoBenchmark $m data | Out-String).Trim()
    }
}
Log ""
Log "DONE"
