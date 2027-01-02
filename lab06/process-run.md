# Task 4: One worker process per branch (`ProcessReportEngine`)

## 1. Single Worker Manual Checks (`WorkerMain`)

```text
$ java -cp target/classes edu.itc.salesreport.ipc.WorkerMain PNH 2026-09 data; echo "exit=$?"
[worker 13845] PNH started
SUMMARY|branch=PNH|revenue=1619781.97|discounts=16182.03|receipts=49849|cat.Beverages=143122.95|cat.Electronics=493124.35|cat.Grocery=295478.03|cat.Household=209040.46|cat.Personal Care=356568.32|cat.Stationery=122447.86
[worker 13845] PNH done, 149985 rows
exit=0

$ java -cp target/classes edu.itc.salesreport.ipc.WorkerMain PNH; echo "exit=$?"
usage: WorkerMain BRANCH yyyy-MM dataDir
exit=2

$ java -cp target/classes edu.itc.salesreport.ipc.WorkerMain XYZ 2026-09 data; echo "exit=$?"
[worker 13847] XYZ started
[worker 13847] no files for XYZ
exit=3