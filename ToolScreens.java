package org.example;

import java.awt.*;
import java.awt.geom.Rectangle2D;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Random;
import java.util.function.Consumer;
import javax.swing.*;
import javax.swing.border.EmptyBorder;

/**
 * The extra sidebar screens: Study plan, Quiz, Saved and Settings. They all share the same
 * glass look as the dashboard, and they read and write the same ProgressStore.
 */
public final class ToolScreens {

    private ToolScreens() {
    }

    // ------------------------------------------------------------------
    // shared pieces
    // ------------------------------------------------------------------

    /** A rounded frosted-glass card. */
    static class Card extends JPanel {
        Card(LayoutManager layout) {
            super(layout);
            setOpaque(false);
            setBorder(new EmptyBorder(16, 22, 16, 22));
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            Shape s = Glass.shape(6, 6, getWidth() - 12, getHeight() - 12, 28);
            Glass.shadow(g2, 6, 6, getWidth() - 12, getHeight() - 12, 28);
            Glass.fill(this, g2, s, 0, null);
            Glass.edge(g2, s, 0);
            g2.dispose();
        }
    }

    /** A small glass pill button. selected paints it in the accent colour. */
    static class PillButton extends JComponent {
        private String text;
        private boolean answer;
        private boolean selected;
        private boolean hover;

        PillButton(String text, Runnable action) {
            this.text = text;
            setOpaque(false);
            setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
            setFont(Fx.body(Font.BOLD, 14f));
            addMouseListener(new java.awt.event.MouseAdapter() {
                @Override
                public void mouseClicked(java.awt.event.MouseEvent e) {
                    if (action != null) {
                        action.run();
                    }
                }

                @Override
                public void mouseEntered(java.awt.event.MouseEvent e) {
                    hover = true;
                    repaint();
                }

                @Override
                public void mouseExited(java.awt.event.MouseEvent e) {
                    hover = false;
                    repaint();
                }
            });
        }

        void setSelected(boolean on) {
            selected = on;
            repaint();
        }

        /** Answer mode: the button takes its width from the layout and wraps long text. */
        void setAnswer(boolean on) {
            answer = on;
            revalidate();
            repaint();
        }

        void setText(String t) {
            text = t;
            revalidate();
            repaint();
        }

        @Override
        public Dimension getPreferredSize() {
            FontMetrics fm = getFontMetrics(getFont());
            if (answer) {
                return new Dimension(10, 64);
            }
            return new Dimension(fm.stringWidth(text) + 40, 38);
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            Shape s = Glass.shape(1, 1, getWidth() - 2, getHeight() - 2, getHeight());
            if (selected) {
                g2.setPaint(new GradientPaint(0, 0, new Color(0x6d5cf0), getWidth(), 0,
                        new Color(0x2f9bf5)));
                g2.fill(s);
            } else {
                g2.setColor(Theme.ink(hover ? 54 : 32));
                g2.fill(s);
                g2.setColor(Theme.ink(70));
                g2.draw(s);
            }
            g2.setFont(getFont());
            g2.setColor(selected ? Color.WHITE : Theme.text());
            FontMetrics fm = g2.getFontMetrics();
            if (answer) {
                java.util.List<String> lines = new java.util.ArrayList<>();
                StringBuilder cur = new StringBuilder();
                for (String word : text.split(" ")) {
                    if (cur.length() > 0 && fm.stringWidth(cur + " " + word) > getWidth() - 40) {
                        lines.add(cur.toString());
                        cur = new StringBuilder();
                    }
                    cur.append(cur.length() > 0 ? " " : "").append(word);
                }
                lines.add(cur.toString());
                int lh = fm.getHeight();
                float y = (getHeight() - lh * lines.size()) / 2f + fm.getAscent();
                for (String ln : lines) {
                    g2.drawString(ln, (getWidth() - fm.stringWidth(ln)) / 2f, y);
                    y += lh;
                }
            } else {
                g2.drawString(text, (getWidth() - fm.stringWidth(text)) / 2f,
                        (getHeight() + fm.getAscent() - fm.getDescent()) / 2f);
            }
            g2.dispose();
        }
    }

    /** A star that fills when the article is saved. */
    static class Star extends JComponent {
        private boolean on;

        Star(boolean on, Runnable onClick) {
            this.on = on;
            setOpaque(false);
            setPreferredSize(new Dimension(36, 36));
            setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
            addMouseListener(new java.awt.event.MouseAdapter() {
                @Override
                public void mouseClicked(java.awt.event.MouseEvent e) {
                    onClick.run();
                }
            });
        }

        void setOn(boolean on) {
            this.on = on;
            repaint();
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            java.awt.geom.Path2D p = new java.awt.geom.Path2D.Double();
            double cx = getWidth() / 2.0;
            double cy = getHeight() / 2.0 + 1;
            for (int i = 0; i < 10; i++) {
                double r = i % 2 == 0 ? 10 : 4.4;
                double a = -Math.PI / 2 + i * Math.PI / 5;
                if (i == 0) {
                    p.moveTo(cx + r * Math.cos(a), cy + r * Math.sin(a));
                } else {
                    p.lineTo(cx + r * Math.cos(a), cy + r * Math.sin(a));
                }
            }
            p.closePath();
            Color gold = Theme.accent(new Color(0xfbbf24));
            if (on) {
                g2.setColor(gold);
                g2.fill(p);
            }
            g2.setStroke(new BasicStroke(1.8f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
            g2.setColor(on ? gold : Theme.ink(150));
            g2.draw(p);
            g2.dispose();
        }
    }

    /** One article line: title, category, optional check, star and an Open button. */
    static JComponent articleRow(Article a, ProgressStore store, boolean done,
                                 Consumer<Article> onOpen, Runnable onStarChanged) {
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
        JLabel t = new JLabel((done ? "✓  " : "") + a.getTitle());
        t.setFont(Fx.body(Font.BOLD, 15f));
        t.setForeground(Theme.text());
        JLabel c = new JLabel(a.getCategory());
        c.setFont(Fx.body(Font.PLAIN, 12.5f));
        c.setForeground(Theme.muted());
        text.add(t);
        text.add(c);

        JPanel right = new JPanel(new FlowLayout(FlowLayout.RIGHT, 6, 0));
        right.setOpaque(false);
        Star star = new Star(store.isSaved(a.getTitle()), null);
        for (java.awt.event.MouseListener ml : star.getMouseListeners()) {
            star.removeMouseListener(ml);
        }
        star.addMouseListener(new java.awt.event.MouseAdapter() {
            @Override
            public void mouseClicked(java.awt.event.MouseEvent e) {
                star.setOn(store.toggleSaved(a.getTitle()));
                if (onStarChanged != null) {
                    onStarChanged.run();
                }
            }
        });
        PillButton open = new PillButton("Open", () -> onOpen.accept(a));
        right.add(star);
        right.add(open);
        row.add(text, BorderLayout.CENTER);
        row.add(right, BorderLayout.EAST);
        return row;
    }

    /** Title + subtitle + scrolling body, used by every tool screen. */
    static JPanel screen(String title, String subtitle, JComponent body, JComponent headerExtra) {
        Fx.FadePanel p = new Fx.FadePanel(new BorderLayout());
        p.setOpaque(false);
        JPanel head = new JPanel(new BorderLayout());
        head.setOpaque(false);
        head.setBorder(new EmptyBorder(22, 34, 6, 34));
        JPanel tt = new JPanel();
        tt.setOpaque(false);
        tt.setLayout(new BoxLayout(tt, BoxLayout.Y_AXIS));
        JLabel h = new JLabel(title);
        h.setFont(Fx.heading(Font.BOLD, 26f));
        h.setForeground(Theme.text());
        JLabel s = new JLabel(subtitle);
        s.setFont(Fx.body(Font.PLAIN, 14f));
        s.setForeground(Theme.muted());
        tt.add(h);
        tt.add(Box.createVerticalStrut(4));
        tt.add(s);
        head.add(tt, BorderLayout.WEST);
        if (headerExtra != null) {
            head.add(headerExtra, BorderLayout.EAST);
        }
        JScrollPane sp = new JScrollPane(body);
        sp.setBorder(null);
        sp.setOpaque(false);
        sp.getViewport().setOpaque(false);
        sp.getViewport().setScrollMode(JViewport.SIMPLE_SCROLL_MODE);
        sp.getVerticalScrollBar().setUnitIncrement(16);
        p.add(head, BorderLayout.NORTH);
        p.add(sp, BorderLayout.CENTER);
        return p;
    }

    private static JPanel column() {
        JPanel col = new JPanel();
        col.setOpaque(false);
        col.setLayout(new BoxLayout(col, BoxLayout.Y_AXIS));
        col.setBorder(new EmptyBorder(8, 34, 26, 34));
        return col;
    }

    private static JLabel plain(String text, Font f, Color c) {
        JLabel l = new JLabel(text);
        l.setFont(f);
        l.setForeground(c);
        return l;
    }

    // ------------------------------------------------------------------
    // Study plan
    // ------------------------------------------------------------------


    /**
     * A daily plan: pick how many articles to read today (1, 2, 3 or 5) and get a list of
     * unread ones, spread over different categories.
     */
    public static JPanel studyPlan(ArticleManager manager, ProgressStore store,
                                   Consumer<Article> onOpen) {
        JPanel body = column();
        JPanel goalBar = new JPanel(new FlowLayout(FlowLayout.RIGHT, 8, 0));
        goalBar.setOpaque(false);
        JPanel[] holder = new JPanel[1];
        Runnable[] rebuild = new Runnable[1];
        List<PillButton> chips = new ArrayList<>();
        for (int n : new int[]{1, 2, 3, 5}) {
            PillButton b = new PillButton(n + (n == 1 ? " article" : " articles"), () -> {
                Prefs.goal = n;
                Prefs.save();
                rebuild[0].run();
            });
            chips.add(b);
            goalBar.add(b);
        }
        JPanel p = screen("Study plan",
                "Pick how much you want to read today and Search IT lines it up for you.",
                body, goalBar);

        rebuild[0] = () -> {
            int[] goals = {1, 2, 3, 5};
            for (int i = 0; i < chips.size(); i++) {
                chips.get(i).setSelected(goals[i] == Prefs.goal);
            }
            body.removeAll();
            int doneToday = store.readToday();
            Card top = new Card(new BorderLayout(0, 8));
            top.setMaximumSize(new Dimension(Integer.MAX_VALUE, 110));
            top.add(plain("TODAY'S GOAL", Fx.body(Font.BOLD, 13f), Theme.kicker()),
                    BorderLayout.NORTH);
            top.add(plain(Math.min(doneToday, Prefs.goal) + " of " + Prefs.goal
                    + " articles done" + (doneToday >= Prefs.goal ? "  –  goal reached!" : ""),
                    Fx.heading(Font.BOLD, 20f), Theme.text()), BorderLayout.CENTER);
            double frac = Math.min(1.0, doneToday / (double) Prefs.goal);
            JComponent bar = new JComponent() {
                @Override
                protected void paintComponent(Graphics g) {
                    Graphics2D g2 = (Graphics2D) g.create();
                    Glass.sharp(g2);
                    g2.setColor(Theme.ink(30));
                    g2.fill(Glass.shape(0, 0, getWidth(), 10, 10));
                    if (frac > 0) {
                        g2.setPaint(new GradientPaint(0, 0, new Color(0x6d5cf0), getWidth(), 0,
                                new Color(0x2dd4bf)));
                        g2.fill(Glass.shape(0, 0, Math.max(10, getWidth() * frac), 10, 10));
                    }
                    g2.dispose();
                }
            };
            bar.setPreferredSize(new Dimension(10, 12));
            top.add(bar, BorderLayout.SOUTH);
            body.add(top);
            body.add(Box.createVerticalStrut(14));

            // unread articles, one category at a time so the plan is varied
            List<Article> pool = new ArrayList<>();
            for (Article a : manager.getAllArticles()) {
                if (!store.isRead(a.getTitle())) {
                    pool.add(a);
                }
            }
            List<Article> plan = new ArrayList<>();
            List<String> used = new ArrayList<>();
            while (plan.size() < Prefs.goal && !pool.isEmpty()) {
                Article pick = null;
                for (Article a : pool) {
                    if (!used.contains(a.getCategory())) {
                        pick = a;
                        break;
                    }
                }
                if (pick == null) {
                    used.clear();
                    pick = pool.get(0);
                }
                used.add(pick.getCategory());
                plan.add(pick);
                pool.remove(pick);
            }
            if (plan.isEmpty()) {
                body.add(plain("You have read every article. Amazing work!",
                        Fx.body(Font.BOLD, 16f), Theme.text()));
            } else {
                body.add(plain("UP NEXT", Fx.body(Font.BOLD, 13f), Theme.kicker()));
                body.add(Box.createVerticalStrut(8));
                for (Article a : plan) {
                    JComponent row = articleRow(a, store, false, onOpen, null);
                    row.setMaximumSize(new Dimension(Integer.MAX_VALUE, 66));
                    body.add(row);
                    body.add(Box.createVerticalStrut(8));
                }
            }
            body.revalidate();
            body.repaint();
        };
        Fx.onShow(p, rebuild[0]);
        rebuild[0].run();
        return p;
    }

    // ------------------------------------------------------------------
    // Saved
    // ------------------------------------------------------------------

    /** The articles the user starred, with a button to open each one. */
    public static JPanel saved(ArticleManager manager, ProgressStore store,
                               Consumer<Article> onOpen) {
        JPanel body = column();
        JPanel p = screen("Saved",
                "Articles you starred. Tap the star on any article to add or remove it.",
                body, null);
        Runnable[] rebuild = new Runnable[1];
        rebuild[0] = () -> {
            body.removeAll();
            List<String> titles = store.savedTitles();
            boolean any = false;
            for (String t : titles) {
                Article a = manager.getArticleByTitle(t);
                if (a == null) {
                    continue;
                }
                any = true;
                JComponent row = articleRow(a, store, store.isRead(t), onOpen, rebuild[0]);
                row.setMaximumSize(new Dimension(Integer.MAX_VALUE, 66));
                body.add(row);
                body.add(Box.createVerticalStrut(8));
            }
            if (!any) {
                Card empty = new Card(new BorderLayout(0, 6));
                empty.setMaximumSize(new Dimension(Integer.MAX_VALUE, 110));
                empty.add(plain("Nothing saved yet", Fx.heading(Font.BOLD, 18f), Theme.text()),
                        BorderLayout.NORTH);
                empty.add(plain("Open the Study plan and tap the star next to an article to keep it here.",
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

    // ------------------------------------------------------------------
    // Quiz
    // ------------------------------------------------------------------

    /** Ten random questions: real IT knowledge, with a reason after each answer. */
    public static JPanel quiz(ArticleManager manager, String[] categories) {
        JPanel body = column();
        JPanel p = screen("Quiz",
                "10 random questions from " + QuizBank.size() + " in the bank. Pick the correct answer.", body, null);
        int[] state = new int[3]; // question index, score, answered (0/1)
        List<QuizBank.Q>[] qs = new List[1];
        Runnable[] render = new Runnable[1];
        Runnable start = () -> {
            qs[0] = QuizBank.pick(categories);
            state[0] = 0;
            state[1] = 0;
            state[2] = 0;
            render[0].run();
        };
        render[0] = () -> {
            body.removeAll();
            Card card = new Card(new BorderLayout(0, 14));
            card.setMaximumSize(new Dimension(Integer.MAX_VALUE, 470));
            if (qs[0].isEmpty()) {
                card.add(plain("No questions available.", Fx.body(Font.BOLD, 16f),
                        Theme.text()), BorderLayout.CENTER);
            } else if (state[0] >= qs[0].size()) {
                int pct = (int) Math.round(100.0 * state[1] / qs[0].size());
                card.add(plain("RESULT", Fx.body(Font.BOLD, 13f), Theme.kicker()),
                        BorderLayout.NORTH);
                JPanel mid = new JPanel();
                mid.setOpaque(false);
                mid.setLayout(new BoxLayout(mid, BoxLayout.Y_AXIS));
                mid.add(plain(state[1] + " / " + qs[0].size() + "  (" + pct + "%)",
                        Fx.heading(Font.BOLD, 34f), Theme.accent(new Color(0x38bdf8))));
                mid.add(Box.createVerticalStrut(8));
                mid.add(plain(pct >= 80 ? "Excellent! You know your IT basics."
                        : pct >= 50 ? "Good job. A little more reading will make it perfect."
                        : "Keep going. Read the articles, then retake the quiz.",
                        Fx.body(Font.PLAIN, 15f), Theme.text()));
                card.add(mid, BorderLayout.CENTER);
                JPanel btn = new JPanel(new FlowLayout(FlowLayout.LEFT, 0, 0));
                btn.setOpaque(false);
                PillButton again = new PillButton("Try again", start);
                again.setSelected(true);
                btn.add(again);
                card.add(btn, BorderLayout.SOUTH);
            } else {
                QuizBank.Q q = qs[0].get(state[0]);
                card.add(plain("QUESTION " + (state[0] + 1) + " OF " + qs[0].size() + "   |   "
                        + q.category.toUpperCase(), Fx.body(Font.BOLD, 13f), Theme.kicker()),
                        BorderLayout.NORTH);
                JPanel mid = new JPanel();
                mid.setOpaque(false);
                mid.setLayout(new BoxLayout(mid, BoxLayout.Y_AXIS));
                JLabel question = plain(q.text, Fx.heading(Font.BOLD, 20f), Theme.text());
                mid.add(question);
                mid.add(Box.createVerticalStrut(16));
                JPanel grid = new JPanel(new GridLayout(0, 2, 10, 10));
                grid.setOpaque(false);
                JLabel feedback = plain(" ", Fx.body(Font.BOLD, 15f), Theme.text());
                JLabel why = plain(" ", Fx.body(Font.PLAIN, 14f), Theme.muted());
                List<String> options = QuizBank.shuffled(q);
                for (String opt : options) {
                    PillButton[] self = new PillButton[1];
                    self[0] = new PillButton(opt, () -> {
                        if (state[2] == 1) {
                            return;
                        }
                        state[2] = 1;
                        boolean ok = opt.equals(q.answers[0]);
                        if (ok) {
                            state[1]++;
                        }
                        self[0].setSelected(true);
                        feedback.setText(ok ? "Correct!" : "Not quite. The answer is: "
                                + q.answers[0]);
                        feedback.setForeground(Theme.accent(ok ? new Color(0x2dd4bf)
                                : new Color(0xf472b6)));
                        why.setText(q.why);
                        Fx.later(2600, () -> {
                            state[0]++;
                            state[2] = 0;
                            render[0].run();
                        });
                    });
                    self[0].setAnswer(true);
                    grid.add(self[0]);
                }
                mid.add(grid);
                mid.add(Box.createVerticalStrut(14));
                mid.add(feedback);
                mid.add(Box.createVerticalStrut(4));
                mid.add(why);
                card.add(mid, BorderLayout.CENTER);
            }
            body.add(card);
            body.revalidate();
            body.repaint();
        };
        Fx.onShow(p, start);
        start.run();
        return p;
    }

    private static String escapeHtml(String t) {
        return t.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    // ------------------------------------------------------------------
    // Settings
    // ------------------------------------------------------------------

    /** A settings card with a title, a short explanation and a row of choices. */
    private static Card choiceCard(String title, String about, String[] labels, int selected,
                                   java.util.function.IntConsumer onPick) {
        Card card = new Card(new BorderLayout(0, 10));
        card.setMaximumSize(new Dimension(Integer.MAX_VALUE, 140));
        card.add(plain(title, Fx.body(Font.BOLD, 13f), Theme.kicker()), BorderLayout.NORTH);
        card.add(plain(about, Fx.body(Font.PLAIN, 14f), Theme.muted()), BorderLayout.CENTER);
        JPanel row = new JPanel(new FlowLayout(FlowLayout.LEFT, 8, 0));
        row.setOpaque(false);
        List<PillButton> chips = new ArrayList<>();
        for (int i = 0; i < labels.length; i++) {
            final int idx = i;
            PillButton b = new PillButton(labels[i], () -> {
                for (int k = 0; k < chips.size(); k++) {
                    chips.get(k).setSelected(k == idx);
                }
                onPick.accept(idx);
            });
            b.setSelected(i == selected);
            chips.add(b);
            row.add(b);
        }
        card.add(row, BorderLayout.SOUTH);
        return card;
    }

    /**
     * The Settings screen. onRebuild redraws the whole window (needed when the look changes),
     * onMotion switches the moving background on or off, and store is the user's progress.
     */
    public static JPanel settings(Runnable onRebuild, Consumer<Boolean> onMotion,
                                  ProgressStore store) {
        JPanel body = column();
        Runnable gap = () -> body.add(Box.createVerticalStrut(12));

        body.add(choiceCard("THEME", "Dark is the default. Light is a soft, bright look. "
                + "The whole app switches.", new String[]{"Dark", "Light"},
                Theme.dark() ? 0 : 1, i -> {
                    Theme.set(i == 0 ? Theme.Mode.DARK : Theme.Mode.LIGHT);
                    Prefs.save();
                    onRebuild.run();
                }));
        gap.run();
        body.add(choiceCard("MOTION", "The small lights that travel along the circuit lines.",
                new String[]{"Animated", "Reduce motion"}, Prefs.motion ? 0 : 1, i -> {
                    Prefs.motion = i == 0;
                    Prefs.save();
                    onMotion.accept(Prefs.motion);
                }));
        gap.run();
        body.add(choiceCard("GLASS BLUR", "Frosted glass on the cards. Turn it off if the app "
                + "feels slow.", new String[]{"Blur on", "Blur off"}, Prefs.blur ? 0 : 1, i -> {
                    Prefs.blur = i == 0;
                    Glass.blur = Prefs.blur;
                    Prefs.save();
                    onRebuild.run();
                }));
        gap.run();
        body.add(choiceCard("READER TEXT SIZE", "The size of the text when you read an article "
                + "in Browse.", new String[]{"Small", "Medium", "Large"},
                Prefs.readerSize <= 15 ? 0 : Prefs.readerSize >= 20 ? 2 : 1, i -> {
                    Prefs.readerSize = i == 0 ? 15 : i == 1 ? 17 : 20;
                    Prefs.save();
                    onRebuild.run();
                }));
        gap.run();
        int[] goals = {1, 2, 3, 5};
        int gi = 2;
        for (int k = 0; k < goals.length; k++) {
            if (goals[k] == Prefs.goal) {
                gi = k;
            }
        }
        body.add(choiceCard("DAILY GOAL", "How many new articles you aim to read each day "
                + "(used by the Study plan).", new String[]{"1", "2", "3", "5"}, gi, i -> {
                    Prefs.goal = goals[i];
                    Prefs.save();
                }));
        gap.run();

        // reset progress: needs two clicks so it cannot happen by accident
        Card reset = new Card(new BorderLayout(0, 10));
        reset.setMaximumSize(new Dimension(Integer.MAX_VALUE, 140));
        reset.add(plain("RESET PROGRESS", Fx.body(Font.BOLD, 13f), Theme.kicker()),
                BorderLayout.NORTH);
        reset.add(plain("Clears your read articles, reading streak and saved articles.",
                Fx.body(Font.PLAIN, 14f), Theme.muted()), BorderLayout.CENTER);
        JPanel rr = new JPanel(new FlowLayout(FlowLayout.LEFT, 8, 0));
        rr.setOpaque(false);
        PillButton[] rb = new PillButton[1];
        boolean[] armed = new boolean[1];
        rb[0] = new PillButton("Reset progress", () -> {
            if (!armed[0]) {
                armed[0] = true;
                rb[0].setText("Click again to confirm");
                rb[0].setSelected(true);
                Fx.later(4000, () -> {
                    armed[0] = false;
                    rb[0].setText("Reset progress");
                    rb[0].setSelected(false);
                });
            } else {
                store.reset();
                onRebuild.run();
            }
        });
        rr.add(rb[0]);
        reset.add(rr, BorderLayout.SOUTH);
        body.add(reset);
        gap.run();

        Card about = new Card(new BorderLayout(0, 8));
        about.setMaximumSize(new Dimension(Integer.MAX_VALUE, 130));
        about.add(plain("ABOUT", Fx.body(Font.BOLD, 13f), Theme.kicker()), BorderLayout.NORTH);
        JPanel aboutText = new JPanel();
        aboutText.setOpaque(false);
        aboutText.setLayout(new BoxLayout(aboutText, BoxLayout.Y_AXIS));
        aboutText.add(plain("Search IT: A Java-Based IT Learning and Resource Discovery Platform.",
                Fx.body(Font.PLAIN, 14f), Theme.muted()));
        aboutText.add(plain("Built with Java Swing for the Programming 1 final project.",
                Fx.body(Font.PLAIN, 14f), Theme.muted()));
        about.add(aboutText, BorderLayout.CENTER);
        body.add(about);

        return screen("Settings", "Make Search IT look and move the way you like.", body, null);
    }
}
