package org.example;

import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

/**
 * Remembers, for one user, the articles they opened, newest last. It is kept in
 * data/history_NAME.txt, one line per visit:
 *
 *   2026-12-04 07:53|Java Programming
 */
public class HistoryStore {

    private static final DateTimeFormatter WHEN = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final int KEEP = 200;

    private final File file;
    private final List<String[]> rows = new ArrayList<>(); // {when, title}

    public HistoryStore(String username) {
        this.file = new File("data",
                "history_" + username.replaceAll("[^A-Za-z0-9_-]", "_") + ".txt");
        load();
    }

    /** Records that an article was opened. Opening the same article twice in a row counts once. */
    public void add(String title) {
        if (!rows.isEmpty() && rows.get(rows.size() - 1)[1].equals(title)) {
            return;
        }
        rows.add(new String[]{LocalDateTime.now().format(WHEN), title});
        while (rows.size() > KEEP) {
            rows.remove(0);
        }
        save();
    }

    /** The last n visits, newest first. */
    public List<String[]> recent(int n) {
        List<String[]> out = new ArrayList<>();
        for (int i = rows.size() - 1; i >= 0 && out.size() < n; i--) {
            out.add(rows.get(i));
        }
        return out;
    }

    /** How many different articles have been opened. */
    public int distinctCount() {
        List<String> seen = new ArrayList<>();
        for (String[] r : rows) {
            if (!seen.contains(r[1])) {
                seen.add(r[1]);
            }
        }
        return seen.size();
    }

    public void clear() {
        rows.clear();
        save();
    }

    private void load() {
        if (!file.exists()) {
            return;
        }
        try {
            for (String line : Files.readAllLines(file.toPath(), StandardCharsets.UTF_8)) {
                String[] p = line.split("\\|", 2);
                if (p.length == 2) {
                    rows.add(p);
                }
            }
        } catch (IOException ignored) {
            // no history yet, start empty
        }
    }

    private void save() {
        List<String> lines = new ArrayList<>();
        for (String[] r : rows) {
            lines.add(r[0] + "|" + r[1]);
        }
        try {
            file.getParentFile().mkdirs();
            Files.write(file.toPath(), lines, StandardCharsets.UTF_8);
        } catch (IOException ignored) {
            // history is a convenience, never stop the app because of it
        }
    }
}
