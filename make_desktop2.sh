#!/bin/bash
# Desktop app: adds the History and Profile screens (new sidebar icons).
# Run it from the main folder (the one with SearchITWindow.java).
set -e
cd "$(dirname "$0")"
[ -f SearchITWindow.java ] && [ -f AppShell.java ] || { echo "Run this in the main folder"; exit 1; }

cat > HistoryStore.java <<'EOF'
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
EOF

cat > MoreScreens.java <<'EOF'
package org.example;

import java.awt.*;
import java.awt.geom.Ellipse2D;
import java.util.function.Consumer;
import javax.swing.*;
import javax.swing.border.EmptyBorder;

/** The History and Profile screens. They share the look of the other tool screens. */
final class MoreScreens {

    private MoreScreens() {
    }

    private static JPanel column() {
        JPanel col = new JPanel();
        col.setOpaque(false);
        col.setLayout(new BoxLayout(col, BoxLayout.Y_AXIS));
        col.setBorder(new EmptyBorder(8, 34, 26, 34));
        return col;
    }

    private static JLabel label(String text, Font f, Color c) {
        JLabel l = new JLabel(text);
        l.setFont(f);
        l.setForeground(c);
        return l;
    }

    // ------------------------------------------------------------------
    // History
    // ------------------------------------------------------------------

    /** The articles the user opened, newest first, each with the time it was opened. */
    static JPanel history(ArticleManager manager, HistoryStore hist, ProgressStore store,
                          Consumer<Article> onOpen) {
        JPanel body = column();
        Runnable[] rebuild = new Runnable[1];
        JPanel extra = new JPanel(new FlowLayout(FlowLayout.RIGHT, 8, 0));
        extra.setOpaque(false);
        extra.add(new ToolScreens.PillButton("Clear history", () -> {
            int ok = JOptionPane.showConfirmDialog(body,
                    "Clear your reading history? Your read articles, streak and saved list stay.",
                    "Clear history", JOptionPane.YES_NO_OPTION);
            if (ok == JOptionPane.YES_OPTION) {
                hist.clear();
                rebuild[0].run();
            }
        }));
        JPanel p = ToolScreens.screen("History",
                "Articles you opened recently, newest first.", body, extra);

        rebuild[0] = () -> {
            body.removeAll();
            int shown = 0;
            for (String[] r : hist.recent(60)) {
                Article a = manager.getArticleByTitle(r[1]);
                if (a == null) {
                    continue;
                }
                shown++;
                JComponent row = historyRow(a, r[0], store.isRead(a.getTitle()), onOpen);
                row.setMaximumSize(new Dimension(Integer.MAX_VALUE, 66));
                body.add(row);
                body.add(Box.createVerticalStrut(8));
            }
            if (shown == 0) {
                ToolScreens.Card empty = new ToolScreens.Card(new BorderLayout(0, 6));
                empty.setMaximumSize(new Dimension(Integer.MAX_VALUE, 110));
                empty.add(label("No history yet", Fx.heading(Font.BOLD, 18f), Theme.text()),
                        BorderLayout.NORTH);
                empty.add(label("Open an article from Browse and it will appear here.",
                        Fx.body(Font.PLAIN, 14f), Theme.muted()), BorderLayout.CENTER);
                body.add(empty);
            }
            body.revalidate();
            body.repaint();
        };
        Fx.onShow(p, rebuild[0]);
        rebuild[0].run();
        return p;
    }

    private static JComponent historyRow(Article a, String when, boolean done,
                                         Consumer<Article> onOpen) {
        JPanel row = new JPanel(new BorderLayout(12, 0)) {
            @Override
            protected void paintComponent(Graphics g) {
                Graphics2D g2 = (Graphics2D) g.create();
                Glass.sharp(g2);
                Shape s = Glass.shape(0, 0, getWidth(), getHeight(), 20);
                g2.setColor(Theme.ink(22));
                g2.fill(s);
                g2.setColor(Theme.accent(done ? new Color(0x2dd4bf) : new Color(0x38bdf8)));
                g2.fill(Glass.shape(0, 10, 4, getHeight() - 20, 4));
                g2.dispose();
            }
        };
        row.setOpaque(false);
        row.setBorder(new EmptyBorder(10, 18, 10, 12));

        JPanel text = new JPanel();
        text.setOpaque(false);
        text.setLayout(new BoxLayout(text, BoxLayout.Y_AXIS));
        text.add(label(a.getTitle(), Fx.body(Font.BOLD, 15f), Theme.text()));
        text.add(label(a.getCategory() + "   -   opened " + when,
                Fx.body(Font.PLAIN, 12.5f), Theme.muted()));

        JPanel right = new JPanel(new FlowLayout(FlowLayout.RIGHT, 6, 0));
        right.setOpaque(false);
        right.add(new ToolScreens.PillButton("Open", () -> onOpen.accept(a)));
        row.add(text, BorderLayout.CENTER);
        row.add(right, BorderLayout.EAST);
        return row;
    }

    // ------------------------------------------------------------------
    // Profile
    // ------------------------------------------------------------------

    /** The signed-in user and a summary of their learning, taken from the saved records. */
    static JPanel profile(String user, ArticleManager manager, ProgressStore store,
                          HistoryStore hist, String[] categories) {
        JPanel body = column();
        JPanel p = ToolScreens.screen("Profile",
                "Your account and learning summary, kept on this computer.", body, null);

        Runnable rebuild = () -> {
            body.removeAll();
            body.add(identity(user));
            body.add(Box.createVerticalStrut(16));

            int total = manager.getAllArticles().size();
            int streak = store.streak();
            String top = "None yet";
            int best = 0;
            for (String c : categories) {
                int n = store.readInCategory(manager, c);
                if (n > best) {
                    best = n;
                    top = c;
                }
            }
            JPanel grid = new JPanel(new GridLayout(0, 3, 14, 14));
            grid.setOpaque(false);
            grid.add(stat("ARTICLES READ", store.readCount() + " of " + total));
            grid.add(stat("READ TODAY", String.valueOf(store.readToday())));
            grid.add(stat("READING STREAK", streak + (streak == 1 ? " day" : " days")));
            grid.add(stat("SAVED ARTICLES", String.valueOf(store.savedTitles().size())));
            grid.add(stat("ARTICLES OPENED", String.valueOf(hist.distinctCount())));
            grid.add(stat("MOST READ TOPIC", top));
            grid.setMaximumSize(new Dimension(Integer.MAX_VALUE, 230));
            body.add(grid);
            body.revalidate();
            body.repaint();
        };
        Fx.onShow(p, rebuild);
        rebuild.run();
        return p;
    }

    private static JComponent identity(String user) {
        ToolScreens.Card card = new ToolScreens.Card(new BorderLayout(20, 0));
        card.setMaximumSize(new Dimension(Integer.MAX_VALUE, 120));
        String initial = user.isEmpty() ? "?" : user.substring(0, 1).toUpperCase();
        JComponent avatar = new JComponent() {
            @Override
            protected void paintComponent(Graphics g) {
                Graphics2D g2 = (Graphics2D) g.create();
                Glass.sharp(g2);
                int d = Math.min(getWidth(), getHeight()) - 4;
                g2.setPaint(new GradientPaint(0, 0, new Color(0x38bdf8), d, d, new Color(0x8b5cf6)));
                g2.fill(new Ellipse2D.Double(2, 2, d, d));
                g2.setColor(Color.WHITE);
                g2.setFont(Fx.heading(Font.BOLD, 30f));
                FontMetrics fm = g2.getFontMetrics();
                g2.drawString(initial, 2 + (d - fm.stringWidth(initial)) / 2,
                        2 + (d - fm.getHeight()) / 2 + fm.getAscent());
                g2.dispose();
            }
        };
        avatar.setPreferredSize(new Dimension(76, 76));
        JPanel text = new JPanel();
        text.setOpaque(false);
        text.setLayout(new BoxLayout(text, BoxLayout.Y_AXIS));
        text.add(Box.createVerticalGlue());
        text.add(label(user, Fx.heading(Font.BOLD, 24f), Theme.text()));
        text.add(Box.createVerticalStrut(4));
        text.add(label("Search IT learner", Fx.body(Font.PLAIN, 14f), Theme.muted()));
        text.add(Box.createVerticalGlue());
        card.add(avatar, BorderLayout.WEST);
        card.add(text, BorderLayout.CENTER);
        return card;
    }

    private static JComponent stat(String caption, String value) {
        ToolScreens.Card c = new ToolScreens.Card(new BorderLayout(0, 8));
        c.add(label(caption, Fx.body(Font.BOLD, 13f), Theme.kicker()), BorderLayout.NORTH);
        c.add(label(value, Fx.heading(Font.BOLD, 22f), Theme.text()), BorderLayout.CENTER);
        return c;
    }
}
EOF

python3 - <<'PY'
def patch(name, pairs):
    s = open(name).read()
    for old, new in pairs:
        if new in s:
            continue
        if old not in s:
            raise SystemExit("PATCH FAILED in " + name + ": " + old[:60])
        s = s.replace(old, new, 1)
    open(name, "w").write(s)

# two new sidebar icons
patch("AppShell.java", [(
    '            case "logout":\n',
    '''            case "clock":
                g.draw(new Ellipse2D.Double(-8, -8, 16, 16));
                p.moveTo(0, -4);
                p.lineTo(0, 0);
                p.lineTo(4, 2);
                g.draw(p);
                break;
            case "user":
                g.draw(new Ellipse2D.Double(-3.5, -8, 7, 7));
                p.moveTo(-8, 8);
                p.quadTo(-8, 1, 0, 1);
                p.quadTo(8, 1, 8, 8);
                g.draw(p);
                break;
            case "logout":
''')])

patch("SearchITWindow.java", [
    # the history store exists as soon as the dashboard does
    ("                    searchButton.doClick();\n                }, openArticle);\n",
     "                    searchButton.doClick();\n                }, openArticle);\n"
     "        HistoryStore hist = new HistoryStore(currentUser);\n"),
    # every article that is shown is added to the history
    ("                    dashboard.addRecent(viewed);\n",
     "                    dashboard.addRecent(viewed);\n                    hist.add(viewed.getTitle());\n"),
    # the two new screens in the sidebar
    ('        shell.addScreen("quiz", "Quiz", "quiz", ToolScreens.quiz(manager, CATEGORIES),\n                false, null);\n',
     '        shell.addScreen("quiz", "Quiz", "quiz", ToolScreens.quiz(manager, CATEGORIES),\n                false, null);\n'
     '        shell.addScreen("history", "History", "clock",\n'
     '                MoreScreens.history(manager, hist, dashboard.progress(), openArticle), false, null);\n'
     '        shell.addScreen("profile", "Profile", "user",\n'
     '                MoreScreens.profile(currentUser, manager, dashboard.progress(), hist, CATEGORIES),\n'
     '                false, null);\n'),
])
PY

echo "History and Profile added. Now compile and run as before."
