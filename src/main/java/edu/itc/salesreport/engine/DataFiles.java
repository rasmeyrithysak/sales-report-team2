package edu.itc.salesreport.engine;

import java.nio.file.Path;
import java.time.YearMonth;
import java.util.List;

/** Day files of one branch, on top of MonthFiles. */
public final class DataFiles {
    private DataFiles() { }

    /** The day files of one branch, sorted by date. */
    public static List<Path> files(YearMonth month, Path dataDir,
                                   String branch) {
        return MonthFiles.files(month, dataDir).stream()
                .filter(f -> MonthFiles.branchOf(f).equals(branch))
                .toList();
    }

    /** All lines of a file except the header. */
    public static List<String> dataRows(Path file) {
        List<String> all = MonthFiles.readLines(file);
        return all.subList(1, all.size());
    }

    /** Reads, parses and adds up one day file. */
    public static BranchTotals totalsOf(Path file) {
        return BranchTotals.fromRows(dataRows(file));
    }
}
