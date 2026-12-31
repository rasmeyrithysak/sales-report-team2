package edu.itc.salesreport.engine;

import edu.itc.salesreport.ingest.CsvTransactionParser;
import edu.itc.salesreport.ingest.InvalidRowException;
import edu.itc.salesreport.ingest.TransactionParser;
import edu.itc.salesreport.model.MonthlyReport;
import java.nio.file.Path;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeMap;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.function.Supplier;

/**
 * Same structure as PoolReportEngine (one task per day file, merge after
 * all futures), but the caller chooses the executor.
 */
public final class ExecutorReportEngine implements ReportEngine {
    private final Supplier<ExecutorService> executorFactory;

    public ExecutorReportEngine(Supplier<ExecutorService> executorFactory) {
        this.executorFactory = executorFactory;
    }

    private record FileResult(String branch, BranchAccumulator totals,
                              List<String> invalidRows) { }

    @Override
    public MonthlyReport generate(YearMonth month, Path dataDir) {
        List<Future<FileResult>> futures = new ArrayList<>();
        try (ExecutorService executor = executorFactory.get()) {
            for (Path file : MonthFiles.files(month, dataDir)) {
                futures.add(executor.submit(() -> readFile(file)));
            }
            var branches = new TreeMap<String, BranchAccumulator>();
            var invalidRows = new ArrayList<String>();
            for (Future<FileResult> future : futures) {
                FileResult r = future.get();
                branches.computeIfAbsent(r.branch(),
                        b -> new BranchAccumulator()).merge(r.totals());
                invalidRows.addAll(r.invalidRows());
            }
            return ReportAssembler.assemble(month, branches, invalidRows);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException(e);
        } catch (ExecutionException e) {
            throw new IllegalStateException("a file task failed", e.getCause());
        }
    }

    private static FileResult readFile(Path file) {
        TransactionParser parser = new CsvTransactionParser();
        var totals = new BranchAccumulator();
        var invalid = new ArrayList<String>();
        List<String> lines = MonthFiles.readLines(file);
        for (int i = 1; i < lines.size(); i++) {
            try {
                totals.add(parser.parse(lines.get(i)));
            } catch (InvalidRowException e) {
                invalid.add("invalid row " + file.getFileName() + ":" + (i + 1));
            }
        }
        return new FileResult(MonthFiles.branchOf(file), totals, invalid);
    }
}
