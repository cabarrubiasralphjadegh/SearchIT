package org.example;

import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;

/**
 * Remembers, for one user, which articles they have opened ("read") and which
 * they have starred ("saved"). It is kept in data/progress_NAME.txt, one line
 * per fact, so it is easy to read and easy to explain.
 *
 *   READ|2026-11-29|Java Programming
 *   SAVE|Java Programming
 */
public class ProgressStore {

    private final File file;
    private final Map<String, String> firstRead = new LinkedHashMap<>(); // title -> date
    private final Set<String> readDays = new TreeSet<>();                // yyyy-MM-dd
    private final Set<String> saved = new LinkedHashSet<>();

    public ProgressStore(String username) {
        this.file = new File("data",
                "progress_" + username.replaceAll("[^A-Za-z0-9_-]", "_") + ".txt");
        load();
    }

    /** Counts an article as read. Safe to call every time it is opened. */
    public void markRead(String title) {
        String today = LocalDate.now().toString();
        readDays.add(today);
        if (!firstRead.containsKey(title)) {
            firstRead.put(title, today);
        }
        save();
    }

    public boolean isRead(String title) {
        return firstRead.containsKey(title);
    }

    public int readCount() {
        return firstRead.size();
    }

    /** How many articles were read for the first time today. */
    public int readToday() {
        String today = LocalDate.now().toString();
        int n = 0;
        for (String d : firstRead.values()) {
            if (d.equals(today)) {
                n++;
            }
        }
        return n;
    }

    /** How many articles of one category have been read. */
    public int readInCategory(ArticleManager manager, String category) {
        int n = 0;
        for (Article a : manager.getAllArticles()) {
            if (a.getCategory().equalsIgnoreCase(category) && isRead(a.getTitle())) {
                n++;
            }
        }
        return n;
    }

    /** Articles read for the first time on each of the last n days, oldest first. */
    public int[] readsPerDay(int n) {
        int[] out = new int[n];
        LocalDate today = LocalDate.now();
        for (String d : firstRead.values()) {
            for (int i = 0; i < n; i++) {
                if (d.equals(today.minusDays(n - 1 - i).toString())) {
                    out[i]++;
                }
            }
        }
        return out;
    }

    /** For each of the last n days, oldest first: was anything read that day? */
    public boolean[] activeDays(int n) {
        boolean[] out = new boolean[n];
        LocalDate today = LocalDate.now();
        for (int i = 0; i < n; i++) {
            out[i] = readDays.contains(today.minusDays(n - 1 - i).toString());
        }
        return out;
    }

    /** Days in a row (ending today or yesterday) with at least one article read. */
    public int streak() {
        LocalDate day = LocalDate.now();
        if (!readDays.contains(day.toString())) {
            day = day.minusDays(1);
        }
        int n = 0;
        while (readDays.contains(day.toString())) {
            n++;
            day = day.minusDays(1);
        }
        return n;
    }

    public boolean isSaved(String title) {
        return saved.contains(title);
    }

    /** Stars or un-stars an article. Returns true if it is now saved. */
    public boolean toggleSaved(String title) {
        boolean now = !saved.remove(title);
        if (now) {
            saved.add(title);
        }
        save();
        return now;
    }

    /** Forgets everything: read articles, reading days and saved articles. */
    public void reset() {
        firstRead.clear();
        readDays.clear();
        saved.clear();
        save();
    }

    public List<String> savedTitles() {
        return new ArrayList<>(saved);
    }

    private void load() {
        if (!file.exists()) {
            return;
        }
        try {
            for (String line : Files.readAllLines(file.toPath(), StandardCharsets.UTF_8)) {
                String[] p = line.split("\\|", 3);
                if (p.length == 3 && p[0].equals("READ")) {
                    firstRead.put(p[2], p[1]);
                    readDays.add(p[1]);
                } else if (p.length >= 2 && p[0].equals("SAVE")) {
                    saved.add(line.substring(5));
                } else if (p.length == 2 && p[0].equals("DAY")) {
                    readDays.add(p[1]);
                }
            }
        } catch (IOException ignored) {
            // no saved progress yet, start empty
        }
    }

    private void save() {
        List<String> lines = new ArrayList<>();
        for (Map.Entry<String, String> e : firstRead.entrySet()) {
            lines.add("READ|" + e.getValue() + "|" + e.getKey());
        }
        for (String d : readDays) {
            lines.add("DAY|" + d);
        }
        for (String t : saved) {
            lines.add("SAVE|" + t);
        }
        try {
            file.getParentFile().mkdirs();
            Files.write(file.toPath(), lines, StandardCharsets.UTF_8);
        } catch (IOException ignored) {
            // progress is a convenience, never stop the app because of it
        }
    }
}
