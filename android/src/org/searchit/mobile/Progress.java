package org.searchit.mobile;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Remembers, for one user, which articles were read (and the day they were first read),
 * which were saved with the star, and the daily reading goal.
 */
final class Progress {
    private final SharedPreferences sp;

    Progress(Context c, String user) {
        sp = c.getSharedPreferences("searchit_progress_" + user.trim().toLowerCase(),
                Context.MODE_PRIVATE);
    }

    private static String today() {
        return LocalDate.now().toString();
    }

    /** Counts an article as read. Safe to call every time it is opened. */
    void markRead(String title) {
        if (!sp.contains("r_" + title)) {
            sp.edit().putString("r_" + title, today()).apply();
        }
    }

    boolean isRead(String title) {
        return sp.contains("r_" + title);
    }

    int readCount(List<Store.Article> all) {
        int n = 0;
        for (Store.Article a : all) {
            if (isRead(a.title)) {
                n++;
            }
        }
        return n;
    }

    int readToday(List<Store.Article> all) {
        int n = 0;
        String d = today();
        for (Store.Article a : all) {
            if (d.equals(sp.getString("r_" + a.title, null))) {
                n++;
            }
        }
        return n;
    }

    int readInCategory(List<Store.Article> all, String category) {
        int n = 0;
        for (Store.Article a : all) {
            if (a.category.equals(category) && isRead(a.title)) {
                n++;
            }
        }
        return n;
    }

    /** Articles read for the first time on each of the last n days, oldest first. */
    int[] readsPerDay(List<Store.Article> all, int n) {
        int[] out = new int[n];
        LocalDate now = LocalDate.now();
        for (Store.Article a : all) {
            String d = sp.getString("r_" + a.title, null);
            if (d == null) {
                continue;
            }
            try {
                long ago = ChronoUnit.DAYS.between(LocalDate.parse(d), now);
                if (ago >= 0 && ago < n) {
                    out[(int) (n - 1 - ago)]++;
                }
            } catch (Exception e) {
                // ignore a damaged date
            }
        }
        return out;
    }

    /** Days in a row (ending today or yesterday) with at least one article read. */
    int streak(List<Store.Article> all) {
        Set<String> days = new HashSet<>();
        for (Store.Article a : all) {
            String d = sp.getString("r_" + a.title, null);
            if (d != null) {
                days.add(d);
            }
        }
        LocalDate d = LocalDate.now();
        if (!days.contains(d.toString())) {
            d = d.minusDays(1);
        }
        int s = 0;
        while (days.contains(d.toString())) {
            s++;
            d = d.minusDays(1);
        }
        return s;
    }

    List<String> savedList() {
        List<String> l = new ArrayList<>();
        String s = sp.getString("saved", "");
        if (!s.isEmpty()) {
            for (String x : s.split("\n")) {
                l.add(x);
            }
        }
        return l;
    }

    boolean isSaved(String title) {
        return savedList().contains(title);
    }

    /** Saves or un-saves an article. Returns true if it is now saved. */
    boolean toggleSaved(String title) {
        List<String> l = savedList();
        boolean now;
        if (l.contains(title)) {
            l.remove(title);
            now = false;
        } else {
            l.add(title);
            now = true;
        }
        sp.edit().putString("saved", TextUtils.join("\n", l)).apply();
        return now;
    }

    /** Remembers an opened article, newest first, at most 30. */
    void addHistory(String title) {
        List<String> l = historyList();
        l.remove(title);
        l.add(0, title);
        while (l.size() > 30) {
            l.remove(l.size() - 1);
        }
        sp.edit().putString("history", TextUtils.join("\n", l)).apply();
    }

    List<String> historyList() {
        List<String> l = new ArrayList<>();
        String s = sp.getString("history", "");
        if (!s.isEmpty()) {
            for (String x : s.split("\n")) {
                l.add(x);
            }
        }
        return l;
    }

    void clearHistory() {
        sp.edit().remove("history").apply();
    }

    int goal() {
        return sp.getInt("goal", 3);
    }

    void setGoal(int g) {
        sp.edit().putInt("goal", g).apply();
    }

    void quizDone(int score) {
        int best = Math.max(score, sp.getInt("q_best", 0));
        sp.edit().putInt("q_best", best).putInt("q_rounds", sp.getInt("q_rounds", 0) + 1).apply();
    }

    int quizBest() {
        return sp.getInt("q_best", 0);
    }

    int quizRounds() {
        return sp.getInt("q_rounds", 0);
    }

    /** Forgets read articles, reading days, saved articles and the goal. */
    void reset() {
        sp.edit().clear().apply();
    }
}
