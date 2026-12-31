package edu.itc.salesreport.engine;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.YearMonth;
import java.util.List;
import java.util.stream.Stream;

/** Lists and reads the CSV files of one month (minimal Lab-05 version). */
public final class MonthFiles {
    private MonthFiles() {
    }

    /** All CSV files of the month, sorted by name. */
    public static List<Path> files(YearMonth month, Path dataDir) {
        try (Stream<Path> s = Files.list(dataDir.resolve(month.toString()))) {
            return s.filter(p -> p.getFileName().toString().endsWith(".csv"))
                    .sorted().toList();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** "PNH-2026-09-01.csv" -> "PNH". */
    public static String branchOf(Path file) {
        String name = file.getFileName().toString();
        return name.substring(0, name.indexOf('-'));
    }

    public static List<String> readLines(Path file) {
        try {
            return Files.readAllLines(file);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }
}
