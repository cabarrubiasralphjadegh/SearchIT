package org.example;

import java.awt.*;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.awt.geom.*;
import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.time.LocalDate;
import java.time.format.TextStyle;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Random;
import java.util.function.Consumer;
import javax.swing.*;
import javax.swing.border.EmptyBorder;

/**
 * The Overview screen: welcome banner, four stat cards, progress per category,
 * recently viewed articles and a daily suggestion. It stretches to fill the
 * window and scrolls only when the window is too small for everything.
 */
public class DashboardPanel extends JPanel {

    private static final Color VIOLET = new Color(0x8b5cf6);
    private static final Color[] GLOWS = {
        new Color(0x38bdf8), new Color(0x8b5cf6), new Color(0x22d3ee),
        new Color(0xa78bfa), new Color(0x60a5fa), new Color(0xc084fc),
        new Color(0x2dd4bf)
    };

    private static final int RECENT_MAX = 4;

    private final List<GlowCard> cards = new ArrayList<>();
    private final List<Article> recent = new ArrayList<>();
    private final ArticleManager manager;
    private final Consumer<Article> openHandler;
    private final Consumer<String> categoryHandler;
    private final String[] categories;
    private final List<Article> all;
    private final File recentFile;
    private final ProgressStore progress;

    private final JLabel[] statBig = new JLabel[3];
    private final JLabel[] statSub = new JLabel[3];
    private final int[] statTarget = new int[3];
    private final JLabel contTitle = new JLabel(" ");
    private final JLabel contSub = new JLabel(" ");
    private final JLabel sub = new JLabel(" ");
    private final CategoryBars bars;
    private final WeekChart week = new WeekChart();
    private final Spark[] sparks = new Spark[3];
    private final ArticleRows recentRows = new ArticleRows(RECENT_MAX,
            "Open an article and it will show up here");
    private final ArticleRows suggestRows = new ArticleRows(2,
            "You have read every article. Great job!");
    private final String subText =
            "Search. Discover. Learn. Pick a topic below, or type in the search bar above.";
    private Article continueArticle;
    private Consumer<String> navigator = k -> { };
    private Runnable profileRefresh = () -> { };

    /** Lets the Quick Access tiles open other screens (keys like "saved" or "quiz"). */
    public void setNavigator(Consumer<String> n) {
        this.navigator = n;
    }

    public DashboardPanel(String username, ArticleManager manager,
                          String[] categories, Consumer<String> onCategory) {
        this(username, manager, categories, onCategory, a -> { });
    }

    public DashboardPanel(String username, ArticleManager manager, String[] categories,
                          Consumer<String> onCategory, Consumer<Article> onOpen) {

        setOpaque(false);
        setLayout(new BorderLayout());

        this.manager = manager;
        this.openHandler = onOpen;
        this.categoryHandler = onCategory;
        this.categories = categories;
        this.all = manager.getAllArticles();
        this.progress = new ProgressStore(username);
        this.recentFile = new File("data",
                "recent_" + username.replaceAll("[^A-Za-z0-9_-]", "_") + ".txt");
        loadRecent();

        int refs = 0;
        for (Article a : all) {
            refs += a.getReferences().size();
        }

        // ---------- welcome banner ----------
        GlowCard banner = card(GLOWS[0]);
        banner.setLayout(new BorderLayout(26, 0));
        banner.setBorder(new EmptyBorder(18, 28, 18, 28));
        MarkIcon mark = new MarkIcon();
        mark.setPreferredSize(new Dimension(132, 132));
        mark.setMinimumSize(new Dimension(132, 132));
        banner.add(mark, BorderLayout.WEST);

        JPanel hero = new JPanel();
        hero.setOpaque(false);
        hero.setLayout(new BoxLayout(hero, BoxLayout.Y_AXIS));
        JLabel kick = kicker("IT LEARNING PLATFORM", GLOWS[0]);
        // two plain labels, not HTML: HTML labels can draw a dark box behind the text
        JLabel t1 = new JLabel("SEARCH ");
        t1.setFont(Fx.heading(Font.BOLD, 44f));
        t1.setForeground(Theme.text());
        JLabel t2 = new JLabel("IT");
        t2.setFont(Fx.heading(Font.BOLD, 44f));
        t2.setForeground(Theme.accent(GLOWS[0]));
        JPanel title = new JPanel(new FlowLayout(FlowLayout.LEFT, 0, 0));
        title.setOpaque(false);
        title.add(t1);
        title.add(t2);
        JLabel tagline = new JLabel("Dive into the world of Information Technology.");
        tagline.setFont(Fx.body(Font.BOLD, 18f));
        tagline.setForeground(Theme.text());
        JLabel hello1 = new JLabel("Welcome back, ");
        hello1.setFont(Fx.body(Font.PLAIN, 15f));
        hello1.setForeground(Theme.muted());
        JLabel hello2 = new JLabel(username);
        hello2.setFont(Fx.body(Font.BOLD, 15f));
        hello2.setForeground(Theme.accent(GLOWS[0]));
        JPanel hello = new JPanel(new FlowLayout(FlowLayout.LEFT, 0, 0));
        hello.setOpaque(false);
        hello.add(hello1);
        hello.add(hello2);
        sub.setFont(Fx.body(Font.PLAIN, 14f));
        sub.setForeground(Theme.muted());
        LocalDate today = LocalDate.now();
        JLabel info = new JLabel(today.getDayOfWeek().getDisplayName(TextStyle.FULL, Locale.ENGLISH)
                + " " + today.getDayOfMonth() + " "
                + today.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH)
                + "  ·  " + all.size() + " articles  ·  " + categories.length
                + " categories  ·  " + refs + " references");
        info.setFont(Fx.body(Font.BOLD, 13f));
        info.setForeground(Theme.info());
        JPanel go = new JPanel(new FlowLayout(FlowLayout.LEFT, 0, 0));
        go.setOpaque(false);
        go.add(new ToolScreens.PillButton("Start Searching  \u203a", () -> categoryHandler.accept("")));
        for (JComponent part : new JComponent[] {kick, title, tagline, hello, sub, info, go}) {
            part.setAlignmentX(Component.LEFT_ALIGNMENT);
        }
        hero.add(kick);
        hero.add(title);
        hero.add(Box.createVerticalStrut(2));
        hero.add(tagline);
        hero.add(Box.createVerticalStrut(8));
        hero.add(hello);
        hero.add(sub);
        hero.add(info);
        hero.add(Box.createVerticalStrut(10));
        hero.add(go);
        hero.setMinimumSize(hero.getPreferredSize());
        banner.add(hero, BorderLayout.CENTER);

        // ---------- popular topics ----------
        GlowCard topicsCard = card(GLOWS[1]);
        topicsCard.setLayout(new BorderLayout(0, 10));
        topicsCard.add(kicker("POPULAR IT TOPICS", GLOWS[1]), BorderLayout.NORTH);
        JPanel tiles = new JPanel(new GridLayout(1, 0, 14, 0));
        tiles.setOpaque(false);
        String[][] topics = {
            {"Programming", "Programming", "code"},
            {"Networking", "Networking", "globe"},
            {"Cybersecurity", "Cybersecurity", "shield"},
            {"Databases", "Database Management", "db"},
            {"Web Dev", "Web Development", "monitor"},
            {"Emerging Tech", "Emerging Technologies", "chip"}};
        for (String[] t : topics) {
            int n = 0;
            for (Article x : all) {
                if (x.getCategory().equals(t[1])) {
                    n++;
                }
            }
            String full = t[1];
            tiles.add(new TopicTile(t[0], t[2], n + (n == 1 ? " article" : " articles"),
                    () -> categoryHandler.accept(full)));
        }
        topicsCard.add(tiles, BorderLayout.CENTER);

        // ---------- quick access + profile ----------
        GlowCard quickCard = card(GLOWS[2]);
        quickCard.setLayout(new BorderLayout(0, 10));
        quickCard.add(kicker("QUICK ACCESS", GLOWS[2]), BorderLayout.NORTH);
        JPanel quickTiles = new JPanel(new GridLayout(1, 0, 14, 0));
        quickTiles.setOpaque(false);
        quickTiles.add(new TopicTile("Search", "search", "Find any topic",
                () -> navigator.accept("search")));
        quickTiles.add(new TopicTile("Favorites", "star", "Saved articles",
                () -> navigator.accept("saved")));
        quickTiles.add(new TopicTile("Progress", "chart", "Your learning",
                () -> navigator.accept("progress")));
        quickTiles.add(new TopicTile("Take a Quiz", "quiz", "Test yourself",
                () -> navigator.accept("quiz")));
        quickCard.add(quickTiles, BorderLayout.CENTER);

        HistoryStore histStore = new HistoryStore(username);
        JLabel savedValue = new JLabel("0");
        JLabel openedValue = new JLabel("0");
        JLabel streakValue = new JLabel("0");
        profileRefresh = () -> {
            savedValue.setText(String.valueOf(progress.savedTitles().size()));
            openedValue.setText(String.valueOf(histStore.distinctCount()));
            int st = progress.streak();
            streakValue.setText(st + (st == 1 ? " day" : " days"));
        };
        GlowCard profileCard = card(GLOWS[0]);
        profileCard.setLayout(new BorderLayout(0, 10));
        profileCard.add(kicker("YOUR PROFILE", GLOWS[0]), BorderLayout.NORTH);
        JPanel who = new JPanel(new BorderLayout(14, 0));
        who.setOpaque(false);
        who.add(new ProfileAvatar(username), BorderLayout.WEST);
        JPanel whoText = new JPanel();
        whoText.setOpaque(false);
        whoText.setLayout(new BoxLayout(whoText, BoxLayout.Y_AXIS));
        JLabel nameLabel = new JLabel(username);
        nameLabel.setFont(Fx.body(Font.BOLD, 18f));
        nameLabel.setForeground(Theme.text());
        JLabel roleLabel = new JLabel("Search IT learner");
        roleLabel.setFont(Fx.body(Font.PLAIN, 13f));
        roleLabel.setForeground(Theme.muted());
        whoText.add(Box.createVerticalGlue());
        whoText.add(nameLabel);
        whoText.add(roleLabel);
        whoText.add(Box.createVerticalGlue());
        who.add(whoText, BorderLayout.CENTER);
        JPanel lines = new JPanel(new GridLayout(3, 1, 0, 4));
        lines.setOpaque(false);
        lines.add(profileLine("Saved articles", savedValue));
        lines.add(profileLine("Articles opened", openedValue));
        lines.add(profileLine("Reading streak", streakValue));
        JPanel profileBody = new JPanel(new BorderLayout(0, 10));
        profileBody.setOpaque(false);
        profileBody.add(who, BorderLayout.NORTH);
        profileBody.add(lines, BorderLayout.CENTER);
        profileCard.add(profileBody, BorderLayout.CENTER);
        lines.setPreferredSize(new Dimension(200, 78));
        lines.setMinimumSize(new Dimension(200, 78));
        profileBody.setMinimumSize(new Dimension(250, 160));
        profileCard.setMinimumSize(new Dimension(250, 210));

        JPanel quickRow = new JPanel(new GridBagLayout());
        quickRow.setOpaque(false);
        GridBagConstraints qc = new GridBagConstraints();
        qc.fill = GridBagConstraints.BOTH;
        qc.weighty = 1;
        qc.gridx = 0;
        qc.weightx = 2.2;
        quickRow.add(quickCard, qc);
        qc.gridx = 1;
        qc.weightx = 1;
        qc.insets = new Insets(0, 14, 0, 0);
        quickRow.add(profileCard, qc);

        // ---------- four stat cards ----------
        JPanel stats = new JPanel(new GridLayout(1, 4, 14, 14));
        stats.setOpaque(false);
        stats.add(stat(0, "ARTICLES READ", GLOWS[0]));
        stats.add(stat(1, "CATEGORIES STARTED", GLOWS[1]));
        stats.add(stat(2, "READING STREAK", GLOWS[6]));
        stats.add(continueCard());

        // ---------- progress by category ----------
        bars = new CategoryBars();
        GlowCard progressCard = card(GLOWS[0]);
        progressCard.setLayout(new BorderLayout(0, 10));
        progressCard.add(kicker("PROGRESS BY CATEGORY", GLOWS[0]), BorderLayout.NORTH);
        progressCard.add(bars, BorderLayout.CENTER);

        // ---------- recent + suggestion ----------
        GlowCard recentCard = card(GLOWS[3]);
        recentCard.setLayout(new BorderLayout(0, 10));
        recentCard.add(kicker("RECENTLY VIEWED", GLOWS[3]), BorderLayout.NORTH);
        recentCard.add(recentRows, BorderLayout.CENTER);

        GlowCard suggestCard = card(GLOWS[2]);
        suggestCard.setLayout(new BorderLayout(0, 10));
        suggestCard.add(kicker("SUGGESTED TODAY", GLOWS[2]), BorderLayout.NORTH);
        suggestCard.add(suggestRows, BorderLayout.CENTER);

        JPanel right = new JPanel(new GridBagLayout());
        right.setOpaque(false);
        GridBagConstraints rc = new GridBagConstraints();
        rc.gridx = 0;
        rc.weightx = 1;
        rc.fill = GridBagConstraints.BOTH;
        rc.weighty = 1.2;
        rc.gridy = 0;
        right.add(recentCard, rc);
        rc.weighty = 0.8;
        rc.gridy = 1;
        rc.insets = new Insets(14, 0, 0, 0);
        right.add(suggestCard, rc);

        JPanel lower = new JPanel(new GridBagLayout());
        lower.setOpaque(false);
        GridBagConstraints lc = new GridBagConstraints();
        lc.fill = GridBagConstraints.BOTH;
        lc.weighty = 1;
        lc.gridy = 0;
        GlowCard weekCard = card(GLOWS[1]);
        weekCard.setLayout(new BorderLayout(0, 8));
        weekCard.add(kicker("ARTICLES READ THIS WEEK", GLOWS[1]), BorderLayout.NORTH);
        weekCard.add(week, BorderLayout.CENTER);

        JPanel left = new JPanel(new GridBagLayout());
        left.setOpaque(false);
        GridBagConstraints kc = new GridBagConstraints();
        kc.gridx = 0;
        kc.weightx = 1;
        kc.fill = GridBagConstraints.BOTH;
        kc.gridy = 0;
        kc.weighty = 0.75;
        left.add(weekCard, kc);
        kc.gridy = 1;
        kc.weighty = 1.25;
        kc.insets = new Insets(14, 0, 0, 0);
        left.add(progressCard, kc);

        lc.gridx = 0;
        lc.weightx = 1.5;
        lower.add(left, lc);
        lc.gridx = 1;
        lc.weightx = 1;
        lc.insets = new Insets(0, 14, 0, 0);
        lower.add(right, lc);

        // ---------- page ----------
        ScrollContent content = new ScrollContent();
        content.setOpaque(false);
        content.setLayout(new GridBagLayout());
        content.setBorder(new EmptyBorder(22, 26, 22, 26));
        GridBagConstraints c = new GridBagConstraints();
        c.gridx = 0;
        c.weightx = 1;
        c.fill = GridBagConstraints.BOTH;
        c.gridy = 0;
        content.add(banner, c);
        c.gridy = 1;
        c.insets = new Insets(14, 0, 0, 0);
        content.add(topicsCard, c);
        c.gridy = 2;
        content.add(quickRow, c);
        c.gridy = 3;
        content.add(stats, c);
        c.gridy = 4;
        c.weighty = 1;
        content.add(lower, c);

        JScrollPane scroll = new JScrollPane(content);
        scroll.setBorder(null);
        scroll.setOpaque(false);
        scroll.getViewport().setOpaque(false);
        scroll.getViewport().setScrollMode(JViewport.SIMPLE_SCROLL_MODE);
        scroll.getVerticalScrollBar().setUnitIncrement(16);
        add(scroll, BorderLayout.CENTER);

        refreshAll();

        // Replay the intro animation every time the dashboard is shown
        Fx.onShow(this, () -> {
            scroll.getVerticalScrollBar().setValue(0);
            refreshAll();
            playIntro();
        });
    }

    // ------------------------------------------------------------------
    // data -> screen
    // ------------------------------------------------------------------

    /** Recomputes every number, bar and list from the saved progress. */
    private void refreshAll() {
        profileRefresh.run();
        int total = all.size();
        int read = progress.readCount();
        int started = 0;
        for (String cat : categories) {
            if (progress.readInCategory(manager, cat) > 0) {
                started++;
            }
        }
        int streak = progress.streak();

        statTarget[0] = read;
        statTarget[1] = started;
        statTarget[2] = streak;
        statSub[0].setText("of " + total
                + (total == 0 ? "" : "  ·  " + Math.round(100.0 * read / total) + "%"));
        statSub[1].setText("of " + categories.length);
        statSub[2].setText(streak == 0 ? "read today"
                : (streak == 1 ? "day" : "days"));
        for (int i = 0; i < 3; i++) {
            statBig[i].setText(String.valueOf(statTarget[i]));
        }

        // Continue learning: the last article opened, or a friendly first one
        continueArticle = recent.isEmpty() ? firstArticle() : recent.get(0);
        if (continueArticle == null) {
            contTitle.setText("Nothing yet");
            contSub.setText(" ");
        } else {
            contTitle.setText(continueArticle.getTitle());
            contSub.setText((recent.isEmpty() ? "Start here  ·  " : "")
                    + continueArticle.getCategory());
        }

        int[] days = progress.readsPerDay(7);
        double[] cum = new double[7];
        int run = read - java.util.Arrays.stream(days).sum();
        for (int i = 0; i < 7; i++) {
            run += days[i];
            cum[i] = run;
        }
        sparks[0].setLine(cum);
        boolean[] startedFlags = new boolean[categories.length];
        for (int i = 0; i < categories.length; i++) {
            startedFlags[i] = progress.readInCategory(manager, categories[i]) > 0;
        }
        sparks[1].setDots(startedFlags);
        sparks[2].setDots(progress.activeDays(7));
        week.setData(days);

        bars.reload();
        recentRows.setItems(new ArrayList<>(recent));
        suggestRows.setItems(suggestions());
        repaint();
    }

    private Article firstArticle() {
        Article start = manager.getArticleByTitle("Introduction to Programming");
        if (start == null && !all.isEmpty()) {
            start = all.get(0);
        }
        return start;
    }

    /** Up to two unread articles, the same two all day, new ones tomorrow. */
    private List<Article> suggestions() {
        List<Article> unread = new ArrayList<>();
        for (Article a : all) {
            if (!progress.isRead(a.getTitle())) {
                unread.add(a);
            }
        }
        Collections.shuffle(unread, new Random(LocalDate.now().toEpochDay()));
        return new ArrayList<>(unread.subList(0, Math.min(2, unread.size())));
    }

    private void playIntro() {
        // Cards fade and slide in one after another
        for (int i = 0; i < cards.size(); i++) {
            GlowCard gc = cards.get(i);
            gc.setAlpha(0f);
            Fx.later(60 * i, () -> Fx.animate(450, p -> gc.setAlpha((float) p)));
        }

        // Numbers count up
        for (int i = 0; i < 3; i++) {
            JLabel l = statBig[i];
            int k = i;
            l.setText("0");
            Fx.later(200, () -> Fx.animate(1000,
                    p -> l.setText(String.valueOf((int) Math.round(statTarget[k] * p)))));
        }

        // Progress bars fill up
        bars.setFill(0);
        week.setFill(0);
        Fx.later(350, () -> Fx.animate(1100, p -> {
            bars.setFill(p);
            week.setFill(p);
        }));

        // Welcome line types itself out
        sub.setText(" ");
        Fx.later(300, () -> Fx.animate(1500, p -> {
            int n = (int) Math.round(subText.length() * p);
            sub.setText(n == 0 ? " " : subText.substring(0, n));
        }));
    }

    /** Called by the main window whenever an article is opened in the reader. */
    public void addRecent(Article a) {
        recent.removeIf(x -> x.getTitle().equals(a.getTitle()));
        recent.add(0, a);
        while (recent.size() > RECENT_MAX) {
            recent.remove(recent.size() - 1);
        }
        saveRecent();
        progress.markRead(a.getTitle());
        refreshAll();
    }

    /** Reading and saved-article data, shared with the other screens. */
    public ProgressStore progress() {
        return progress;
    }

    // ------------------------------------------------------------------
    // building blocks
    // ------------------------------------------------------------------

    private GlowCard card(Color glow) {
        GlowCard c = new GlowCard(glow);
        cards.add(c);
        return c;
    }

    private static JLabel kicker(String text, Color color) {
        JLabel l = new JLabel(text);
        l.setFont(Fx.body(Font.BOLD, 13f).deriveFont(java.util.Map.of(
                java.awt.font.TextAttribute.TRACKING, 0.16)));
        l.setForeground(Theme.dark() ? Theme.mix(color, Color.WHITE, 0.72) : Theme.accent(color));
        return l;
    }

    private JComponent stat(int index, String title, Color glow) {
        GlowCard c = card(glow);
        c.setLayout(new BorderLayout(0, 4));
        JPanel text = new JPanel(new GridLayout(0, 1, 0, 2));
        text.setOpaque(false);
        sparks[index] = new Spark(glow);
        JPanel sparkBox = new JPanel(new BorderLayout());
        sparkBox.setOpaque(false);
        sparkBox.add(sparks[index], BorderLayout.SOUTH);
        c.add(kicker(title, Theme.kicker()), BorderLayout.NORTH);
        c.add(text, BorderLayout.CENTER);
        c.add(sparkBox, BorderLayout.EAST);
        statBig[index] = new JLabel("0");
        statBig[index].setFont(Fx.heading(Font.BOLD, 30f));
        statBig[index].setForeground(Theme.dark() ? Theme.mix(glow, Color.WHITE, 0.3) : Theme.accent(glow));
        statSub[index] = new JLabel(" ");
        statSub[index].setFont(Fx.body(Font.PLAIN, 13f));
        statSub[index].setForeground(Theme.muted());
        text.add(statBig[index]);
        text.add(statSub[index]);
        return c;
    }

    private JComponent continueCard() {
        GlowCard c = card(VIOLET);
        c.setLayout(new GridLayout(0, 1, 0, 2));
        c.setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
        contTitle.setFont(Fx.body(Font.BOLD, 19f));
        contTitle.setForeground(Theme.text());
        contSub.setFont(Fx.body(Font.PLAIN, 13f));
        contSub.setForeground(Theme.muted());
        JLabel open = new JLabel("OPEN  ›");
        open.setFont(Fx.body(Font.BOLD, 14f).deriveFont(java.util.Map.of(
                java.awt.font.TextAttribute.TRACKING, 0.16)));
        open.setForeground(Theme.info());
        c.add(kicker("CONTINUE LEARNING", Theme.kicker()));
        c.add(contTitle);
        c.add(contSub);
        c.add(open);
        c.addMouseListener(new MouseAdapter() {
            @Override
            public void mouseEntered(MouseEvent e) {
                c.setHover(true);
            }

            @Override
            public void mouseExited(MouseEvent e) {
                c.setHover(false);
            }

            @Override
            public void mouseClicked(MouseEvent e) {
                if (continueArticle != null) {
                    openHandler.accept(continueArticle);
                }
            }
        });
        return c;
    }

    private static void sharp(Graphics2D g2) {
        g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g2.setRenderingHint(RenderingHints.KEY_STROKE_CONTROL, RenderingHints.VALUE_STROKE_PURE);
        g2.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING,
                RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
        g2.setRenderingHint(RenderingHints.KEY_FRACTIONALMETRICS,
                RenderingHints.VALUE_FRACTIONALMETRICS_ON);
    }

    private static String ellipsize(FontMetrics fm, String s, int max) {
        if (fm.stringWidth(s) <= max) {
            return s;
        }
        String dots = "…";
        while (s.length() > 1 && fm.stringWidth(s + dots) > max) {
            s = s.substring(0, s.length() - 1);
        }
        return s + dots;
    }

    private Color colorOf(String category) {
        for (int i = 0; i < categories.length; i++) {
            if (categories[i].equalsIgnoreCase(category)) {
                return GLOWS[i % GLOWS.length];
            }
        }
        return GLOWS[0];
    }

    private void loadRecent() {
        if (!recentFile.exists()) {
            return;
        }
        try {
            for (String line : Files.readAllLines(recentFile.toPath(), StandardCharsets.UTF_8)) {
                Article a = manager.getArticleByTitle(line.trim());
                if (a != null && recent.size() < RECENT_MAX) {
                    recent.add(a);
                }
            }
        } catch (IOException ignored) {
            // no saved history yet, start empty
        }
    }

    private void saveRecent() {
        List<String> lines = new ArrayList<>();
        for (Article a : recent) {
            lines.add(a.getTitle());
        }
        try {
            recentFile.getParentFile().mkdirs();
            Files.write(recentFile.toPath(), lines, StandardCharsets.UTF_8);
        } catch (IOException ignored) {
            // history is a convenience, never stop the app because of it
        }
    }

    private static String hex(Color c) {
        return String.format("#%02x%02x%02x", c.getRed(), c.getGreen(), c.getBlue());
    }

    private static String esc(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    // ------------------------------------------------------------------
    // custom components
    // ------------------------------------------------------------------

    /** One bar per category: name, "x of y read" and a filling bar. Click to open it. */
    private class CategoryBars extends JComponent {
        private int[] read = new int[0];
        private int[] total = new int[0];
        private double fill = 1.0;
        private int hover = -1;

        CategoryBars() {
            setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
            addMouseMotionListener(new java.awt.event.MouseMotionAdapter() {
                @Override
                public void mouseMoved(MouseEvent e) {
                    setHover(rowAt(e.getY()));
                }
            });
            addMouseListener(new MouseAdapter() {
                @Override
                public void mouseExited(MouseEvent e) {
                    setHover(-1);
                }

                @Override
                public void mouseClicked(MouseEvent e) {
                    int i = rowAt(e.getY());
                    if (i >= 0) {
                        categoryHandler.accept(categories[i]);
                    }
                }
            });
        }

        void reload() {
            read = new int[categories.length];
            total = new int[categories.length];
            for (int i = 0; i < categories.length; i++) {
                for (Article a : all) {
                    if (a.getCategory().equalsIgnoreCase(categories[i])) {
                        total[i]++;
                        if (progress.isRead(a.getTitle())) {
                            read[i]++;
                        }
                    }
                }
            }
            repaint();
        }

        void setFill(double f) {
            fill = f;
            repaint();
        }

        private void setHover(int i) {
            if (i != hover) {
                hover = i;
                repaint();
            }
        }

        private int rowAt(int y) {
            int n = categories.length;
            if (n == 0 || getHeight() == 0) {
                return -1;
            }
            int i = y * n / getHeight();
            return i >= 0 && i < n ? i : -1;
        }

        @Override
        public Dimension getPreferredSize() {
            return new Dimension(320, Math.max(1, categories.length) * 46);
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            int n = categories.length;
            if (n == 0) {
                g2.dispose();
                return;
            }
            int w = getWidth();
            double rowH = getHeight() / (double) n;
            Font nameFont = Fx.body(Font.BOLD, 15f);
            Font numFont = Fx.body(Font.PLAIN, 13f);

            for (int i = 0; i < n; i++) {
                int y = (int) Math.round(i * rowH);
                int h = (int) Math.round((i + 1) * rowH) - y;
                Color glow = GLOWS[i % GLOWS.length];

                if (i == hover) {
                    g2.setColor(Theme.ink(18));
                    g2.fillRoundRect(0, y + 2, w, h - 4, 14, 14);
                }

                String count = read[i] + " of " + total[i] + " read";
                g2.setFont(numFont);
                FontMetrics nf = g2.getFontMetrics();
                int cw = nf.stringWidth(count);
                g2.setColor(Theme.muted());
                int textY = y + Math.max(16, h / 2 - 4);
                g2.drawString(count, w - cw - 10, textY);

                g2.setFont(nameFont);
                g2.setColor(i == hover ? glow : Theme.text());
                g2.drawString(ellipsize(g2.getFontMetrics(), categories[i], w - cw - 40),
                        10, textY);

                int barH = 8;
                int barY = textY + 9;
                int barW = w - 20;
                g2.setColor(Theme.ink(26));
                g2.fillRoundRect(10, barY, barW, barH, barH, barH);
                double frac = total[i] == 0 ? 0 : (double) read[i] / total[i];
                int fw = (int) Math.round(barW * frac * fill);
                if (fw > 0) {
                    fw = Math.max(fw, barH);
                    g2.setPaint(new GradientPaint(10, 0, glow.darker(), 10 + barW, 0, glow));
                    g2.fillRoundRect(10, barY, fw, barH, barH, barH);
                }
            }
            g2.dispose();
        }
    }

    /** A short list of articles, each row with a coloured edge and an OPEN pill. */
    private class ArticleRows extends JComponent {
        private List<Article> items = new ArrayList<>();
        private final int maxRows;
        private final String emptyText;
        private int hover = -1;

        ArticleRows(int maxRows, String emptyText) {
            this.maxRows = maxRows;
            this.emptyText = emptyText;
            addMouseMotionListener(new java.awt.event.MouseMotionAdapter() {
                @Override
                public void mouseMoved(MouseEvent e) {
                    setHover(rowAt(e.getY()));
                }
            });
            addMouseListener(new MouseAdapter() {
                @Override
                public void mouseExited(MouseEvent e) {
                    setHover(-1);
                }

                @Override
                public void mouseClicked(MouseEvent e) {
                    int i = rowAt(e.getY());
                    if (i >= 0) {
                        openHandler.accept(items.get(i));
                    }
                }
            });
        }

        void setItems(List<Article> list) {
            items = list;
            hover = -1;
            repaint();
        }

        private void setHover(int i) {
            if (i != hover) {
                hover = i;
                setCursor(i >= 0 ? Cursor.getPredefinedCursor(Cursor.HAND_CURSOR)
                        : Cursor.getDefaultCursor());
                repaint();
            }
        }

        private int rowHeight() {
            return Math.max(46, Math.min(66, getHeight() / maxRows));
        }

        private int rowAt(int y) {
            int i = y / rowHeight();
            return i >= 0 && i < items.size() && i < maxRows ? i : -1;
        }

        @Override
        public Dimension getPreferredSize() {
            return new Dimension(260, maxRows * 50);
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            int w = getWidth();
            int rh = rowHeight();

            if (items.isEmpty()) {
                g2.setFont(Fx.body(Font.PLAIN, 14f));
                g2.setColor(Theme.muted());
                g2.drawString(ellipsize(g2.getFontMetrics(), emptyText, w), 2, 22);
                g2.dispose();
                return;
            }

            Font titleFont = Fx.body(Font.BOLD, 15f);
            Font subFont = Fx.body(Font.PLAIN, 12f);
            Font pillFont = Fx.heading(Font.BOLD, 10f);
            for (int i = 0; i < items.size() && i < maxRows; i++) {
                Article a = items.get(i);
                int y = i * rh;
                Color glow = colorOf(a.getCategory());

                g2.setColor(i == hover ? Theme.ink(30)
                        : Theme.ink(14));
                g2.fillRoundRect(0, y + 3, w, rh - 6, 14, 14);
                g2.setColor(glow);
                g2.fillRoundRect(0, y + 10, 3, rh - 20, 3, 3);

                int pillW = 64;
                int pillH = 24;
                int pillX = w - pillW - 10;
                int pillY = y + (rh - pillH) / 2;
                g2.setColor(i == hover ? new Color(glow.getRed(), glow.getGreen(),
                        glow.getBlue(), 90) : Theme.ink(36));
                g2.fillRoundRect(pillX, pillY, pillW, pillH, pillH, pillH);
                g2.setFont(pillFont);
                g2.setColor(Theme.text());
                FontMetrics pf = g2.getFontMetrics();
                g2.drawString("OPEN", pillX + (pillW - pf.stringWidth("OPEN")) / 2,
                        pillY + (pillH + pf.getAscent() - pf.getDescent()) / 2);

                int textMax = pillX - 24;
                g2.setFont(titleFont);
                g2.setColor(i == hover ? glow : Theme.text());
                g2.drawString(ellipsize(g2.getFontMetrics(), a.getTitle(), textMax),
                        14, y + rh / 2 - 3);
                g2.setFont(subFont);
                g2.setColor(Theme.muted());
                g2.drawString(ellipsize(g2.getFontMetrics(), a.getCategory(), textMax),
                        14, y + rh / 2 + 14);
            }
            g2.dispose();
        }
    }

    /** A tiny chart inside a stat card: a line, or a row of lit/unlit dots. */
    private static class Spark extends JComponent {
        private final Color color;
        private double[] line;
        private boolean[] dots;

        Spark(Color color) {
            this.color = color;
            setOpaque(false);
        }

        void setLine(double[] v) {
            line = v;
            dots = null;
            repaint();
        }

        void setDots(boolean[] d) {
            dots = d;
            line = null;
            repaint();
        }

        @Override
        public Dimension getPreferredSize() {
            return new Dimension(96, 44);
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            int w = getWidth();
            int h = getHeight();
            if (line != null && line.length > 1) {
                double min = Double.MAX_VALUE;
                double max = -Double.MAX_VALUE;
                for (double v : line) {
                    min = Math.min(min, v);
                    max = Math.max(max, v);
                }
                double span = Math.max(1, max - min);
                Path2D path = new Path2D.Double();
                double lastX = 0;
                double lastY = 0;
                for (int i = 0; i < line.length; i++) {
                    double x = 4 + (w - 8) * i / (double) (line.length - 1);
                    double y = h - 6 - (h - 12) * (line[i] - min) / span;
                    if (i == 0) {
                        path.moveTo(x, y);
                    } else {
                        path.lineTo(x, y);
                    }
                    lastX = x;
                    lastY = y;
                }
                g2.setColor(new Color(color.getRed(), color.getGreen(), color.getBlue(), 60));
                g2.setStroke(new BasicStroke(6f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
                g2.draw(path);
                g2.setColor(color);
                g2.setStroke(new BasicStroke(2.4f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
                g2.draw(path);
                g2.fill(new java.awt.geom.Ellipse2D.Double(lastX - 3.5, lastY - 3.5, 7, 7));
            } else if (dots != null && dots.length > 0) {
                int n = dots.length;
                int d = 10;
                int gap = Math.max(4, Math.min(8, (w - n * d) / Math.max(1, n - 1)));
                int total = n * d + (n - 1) * gap;
                int x = w - total;
                int y = h - d - 6;
                for (int i = 0; i < n; i++) {
                    if (dots[i]) {
                        g2.setColor(new Color(color.getRed(), color.getGreen(),
                                color.getBlue(), 70));
                        g2.fillOval(x - 3, y - 3, d + 6, d + 6);
                        g2.setColor(color);
                    } else {
                        g2.setColor(Theme.ink(40));
                    }
                    g2.fillOval(x, y, d, d);
                    x += d + gap;
                }
            }
            g2.dispose();
        }
    }

    /** Bars for the last 7 days: how many articles were read for the first time each day. */
    private static class WeekChart extends JComponent {
        private int[] data = new int[7];
        private double fill = 1.0;

        void setData(int[] d) {
            data = d;
            repaint();
        }

        void setFill(double f) {
            fill = f;
            repaint();
        }

        @Override
        public Dimension getPreferredSize() {
            return new Dimension(320, 120);
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            int w = getWidth();
            int h = getHeight();
            int n = data.length;
            int max = 1;
            int sum = 0;
            for (int v : data) {
                max = Math.max(max, v);
                sum += v;
            }
            int labelH = 20;
            int chartH = Math.max(20, h - labelH - 4);
            int gap = 12;
            int bw = Math.max(10, (w - gap * (n - 1)) / n);
            LocalDate today = LocalDate.now();
            Font lf = Fx.body(Font.PLAIN, 12f);

            for (int i = 0; i < n; i++) {
                int x = i * (bw + gap);
                boolean isToday = i == n - 1;
                int bh = (int) Math.round((8 + (chartH - 8) * (data[i] / (double) max)) * fill);
                bh = Math.max(data[i] == 0 ? 6 : 10, bh);
                int y = chartH - bh;
                Color top = isToday ? new Color(0x60a5fa) : Theme.ink(90);
                Color bottom = isToday ? new Color(0x3b6bff) : Theme.ink(22);
                if (isToday && data[i] > 0) {
                    g2.setColor(new Color(59, 130, 246, 60));
                    g2.fillRoundRect(x - 3, y - 3, bw + 6, bh + 6, 14, 14);
                }
                g2.setPaint(new GradientPaint(0, y, top, 0, chartH, bottom));
                g2.fillRoundRect(x, y, bw, bh, 10, 10);

                g2.setFont(lf);
                g2.setColor(isToday ? new Color(0x7dd3fc) : Theme.muted());
                String day = today.minusDays(n - 1 - i).getDayOfWeek()
                        .getDisplayName(TextStyle.SHORT, Locale.ENGLISH);
                FontMetrics fm = g2.getFontMetrics();
                g2.drawString(day, x + (bw - fm.stringWidth(day)) / 2, h - 4);
                if (data[i] > 0) {
                    String v = String.valueOf(data[i]);
                    g2.setColor(Theme.text());
                    g2.drawString(v, x + (bw - fm.stringWidth(v)) / 2, Math.max(12, y - 5));
                }
            }
            if (sum == 0) {
                g2.setFont(Fx.body(Font.PLAIN, 13f));
                g2.setColor(Theme.muted());
                g2.drawString("Read an article and your week fills in here", 4, 16);
            }
            g2.dispose();
        }
    }

    // Frosted-glass card: translucent gradient, bright top edge, soft shadow, hover lift
    private static class GlowCard extends JPanel {
        private final Color glow;
        private boolean hover;
        private float alpha = 1f;
        private double lift;

        GlowCard(Color glow) {
            this.glow = glow;
            setOpaque(false);
            setBorder(new EmptyBorder(16, 22, 16, 22));
        }

        void setHover(boolean hover) {
            this.hover = hover;
            double from = lift;
            Fx.animate(180, p -> {
                lift = hover ? from + (1 - from) * p : from * (1 - p);
                repaint();
            });
        }

        void setAlpha(float a) {
            this.alpha = Math.max(0f, Math.min(1f, a));
            repaint();
        }

        @Override
        public void paint(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            g2.setComposite(AlphaComposite.SrcOver.derive(alpha));
            g2.translate(0, (1 - alpha) * 14 - lift * 4);
            super.paint(g2);
            g2.dispose();
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            int x = 6;
            int y = 6;
            int w = getWidth() - 12;
            int h = getHeight() - 12;
            int arc = 28;

            // soft shadow, coloured glow, the frosted glass, then the bright edge
            Glass.shadow(g2, x, y, w, h, arc);
            int a = (int) (14 + 30 * lift);
            for (int i = 4; i >= 2; i -= 2) {
                g2.setColor(new Color(glow.getRed(), glow.getGreen(), glow.getBlue(), a * 3 / 2));
                g2.setStroke(new BasicStroke(i * 2));
                g2.drawRoundRect(x, y, w, h, arc, arc);
            }
            Shape cardShape = Glass.shape(x, y, w, h, arc);
            Glass.fill(this, g2, cardShape, lift, glow);
            Glass.edge(g2, cardShape, lift);

            g2.dispose();
            super.paintComponent(g);
        }
    }


    // ------------------------------------------------------------------
    // hero mark and topic tiles
    // ------------------------------------------------------------------

    /** The open book with a magnifier: the Search IT mark. */
    private static class MarkIcon extends JComponent {
        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            double size = Math.min(getWidth(), getHeight()) - 8;
            g2.translate((getWidth() - size) / 2, (getHeight() - size) / 2);
            g2.setPaint(new GradientPaint(0, 0, new Color(0x38bdf8), (float) size, (float) size,
                    new Color(0xa78bfa)));
            g2.setStroke(new BasicStroke((float) (size * 0.065), BasicStroke.CAP_ROUND,
                    BasicStroke.JOIN_ROUND));
            double cx = size * 0.66;
            double cy = size * 0.62;
            double r = size * 0.19;
            Area visible = new Area(new Rectangle2D.Double(-size, -size, size * 3, size * 3));
            visible.subtract(new Area(new Ellipse2D.Double(cx - r, cy - r, 2 * r, 2 * r)));
            g2.setClip(visible);
            for (int side = 0; side < 2; side++) {
                double m = side == 0 ? 1 : -1;
                double o = side == 0 ? 0 : size;
                Path2D.Double page = new Path2D.Double();
                page.moveTo(o + m * size * 0.5, size * 0.26);
                page.quadTo(o + m * size * 0.3, size * 0.16, o + m * size * 0.08, size * 0.22);
                page.lineTo(o + m * size * 0.08, size * 0.68);
                page.quadTo(o + m * size * 0.3, size * 0.62, o + m * size * 0.5, size * 0.74);
                page.closePath();
                g2.draw(page);
            }
            g2.setClip(null);
            g2.setStroke(new BasicStroke((float) (size * 0.075), BasicStroke.CAP_ROUND,
                    BasicStroke.JOIN_ROUND));
            g2.draw(new Ellipse2D.Double(cx - r, cy - r, 2 * r, 2 * r));
            g2.draw(new Line2D.Double(cx + r * 0.72, cy + r * 0.72, size * 0.9, size * 0.9));
            g2.dispose();
        }
    }

    /** One clickable Popular Topics tile: an icon, the topic name and how many articles it has. */
    private static class TopicTile extends JComponent {
        private final String title;
        private final String icon;
        private final String sub;
        private boolean hover;

        TopicTile(String title, String icon, String sub, Runnable action) {
            this.title = title;
            this.icon = icon;
            this.sub = sub;
            setOpaque(false);
            setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
            setPreferredSize(new Dimension(120, 112));
            setMinimumSize(new Dimension(60, 112));
            addMouseListener(new MouseAdapter() {
                @Override
                public void mouseClicked(MouseEvent e) {
                    action.run();
                }

                @Override
                public void mouseEntered(MouseEvent e) {
                    hover = true;
                    repaint();
                }

                @Override
                public void mouseExited(MouseEvent e) {
                    hover = false;
                    repaint();
                }
            });
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            int w = getWidth();
            int h = getHeight();
            RoundRectangle2D shape = new RoundRectangle2D.Double(1, 1, w - 3, h - 3, 22, 22);
            g2.setColor(Theme.ink(hover ? 44 : 22));
            g2.fill(shape);
            g2.setColor(hover ? Theme.accent(new Color(0x38bdf8)) : Theme.ink(60));
            g2.setStroke(new BasicStroke(hover ? 1.6f : 1.1f));
            g2.draw(shape);

            g2.setPaint(new GradientPaint(0, 12, new Color(0x38bdf8), w, 56, new Color(0xa78bfa)));
            drawIcon(g2, icon, w / 2.0, 36, 30);

            g2.setFont(Fx.body(Font.BOLD, 15f));
            FontMetrics fm = g2.getFontMetrics();
            String t = ellipsize(fm, title, w - 16);
            g2.setColor(Theme.text());
            g2.drawString(t, (w - fm.stringWidth(t)) / 2, 78);
            g2.setFont(Fx.body(Font.PLAIN, 12f));
            fm = g2.getFontMetrics();
            String s2 = ellipsize(fm, sub, w - 16);
            g2.setColor(Theme.muted());
            g2.drawString(s2, (w - fm.stringWidth(s2)) / 2, 97);
            g2.dispose();
        }
    }

    private static JPanel profileLine(String label, JLabel value) {
        JPanel row = new JPanel(new BorderLayout());
        row.setOpaque(false);
        JLabel l = new JLabel(label);
        l.setFont(Fx.body(Font.PLAIN, 14f));
        l.setForeground(Theme.muted());
        value.setFont(Fx.body(Font.BOLD, 14f));
        value.setForeground(Theme.text());
        row.add(l, BorderLayout.WEST);
        row.add(value, BorderLayout.EAST);
        return row;
    }

    /** The round letter badge on the profile card. */
    private static class ProfileAvatar extends JComponent {
        private final String letter;

        ProfileAvatar(String name) {
            this.letter = name.isEmpty() ? "?" : name.substring(0, 1).toUpperCase();
            setPreferredSize(new Dimension(64, 64));
            setMinimumSize(new Dimension(64, 64));
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            sharp(g2);
            int s = Math.min(getWidth(), getHeight()) - 2;
            int y = (getHeight() - s) / 2;
            g2.setPaint(new GradientPaint(0, y, new Color(0x38bdf8), s, y + s, new Color(0x8b5cf6)));
            g2.fill(new Ellipse2D.Double(1, y, s, s));
            g2.setColor(Color.WHITE);
            g2.setFont(Fx.heading(Font.BOLD, 28f));
            FontMetrics fm = g2.getFontMetrics();
            g2.drawString(letter, 1 + (s - fm.stringWidth(letter)) / 2,
                    y + (s + fm.getAscent() - fm.getDescent()) / 2);
            g2.dispose();
        }
    }

    /** Draws a line icon about s pixels wide, centred on (cx, cy), in the current paint. */
    private static void drawIcon(Graphics2D g, String kind, double cx, double cy, double s) {
        Graphics2D g2 = (Graphics2D) g.create();
        g2.translate(cx, cy);
        g2.scale(s / 16.0, s / 16.0);
        g2.setStroke(new BasicStroke(1.5f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
        Path2D.Double p = new Path2D.Double();
        switch (kind) {
            case "code":
                p.moveTo(-3, -5);
                p.lineTo(-8, 0);
                p.lineTo(-3, 5);
                p.moveTo(3, -5);
                p.lineTo(8, 0);
                p.lineTo(3, 5);
                p.moveTo(1.5, -6.5);
                p.lineTo(-1.5, 6.5);
                g2.draw(p);
                break;
            case "globe":
                g2.draw(new Ellipse2D.Double(-8, -8, 16, 16));
                g2.draw(new Ellipse2D.Double(-3.5, -8, 7, 16));
                g2.draw(new Line2D.Double(-8, 0, 8, 0));
                g2.draw(new Line2D.Double(0, -8, 0, 8));
                break;
            case "shield":
                p.moveTo(0, -8);
                p.lineTo(7, -5);
                p.lineTo(7, 1);
                p.quadTo(7, 6, 0, 9);
                p.quadTo(-7, 6, -7, 1);
                p.lineTo(-7, -5);
                p.closePath();
                p.moveTo(-3, 0);
                p.lineTo(-1, 2.5);
                p.lineTo(3, -2.5);
                g2.draw(p);
                break;
            case "db":
                g2.draw(new Ellipse2D.Double(-6, -8, 12, 5));
                g2.draw(new Line2D.Double(-6, -5.5, -6, 5.5));
                g2.draw(new Line2D.Double(6, -5.5, 6, 5.5));
                g2.draw(new Arc2D.Double(-6, -3, 12, 5, 180, 180, Arc2D.OPEN));
                g2.draw(new Arc2D.Double(-6, 3, 12, 5, 180, 180, Arc2D.OPEN));
                break;
            case "monitor":
                g2.draw(new RoundRectangle2D.Double(-8, -7, 16, 11, 3, 3));
                g2.draw(new Line2D.Double(0, 4, 0, 7));
                g2.draw(new Line2D.Double(-4, 7.5, 4, 7.5));
                break;
            case "search":
                g2.draw(new Ellipse2D.Double(-7, -7, 11, 11));
                g2.draw(new Line2D.Double(1.5, 1.5, 7.5, 7.5));
                break;
            case "star":
                for (int i = 0; i < 10; i++) {
                    double r = i % 2 == 0 ? 8 : 3.5;
                    double a = -Math.PI / 2 + i * Math.PI / 5;
                    if (i == 0) {
                        p.moveTo(r * Math.cos(a), r * Math.sin(a));
                    } else {
                        p.lineTo(r * Math.cos(a), r * Math.sin(a));
                    }
                }
                p.closePath();
                g2.draw(p);
                break;
            case "chart":
                g2.draw(new Line2D.Double(-6, 7, -6, 0));
                g2.draw(new Line2D.Double(0, 7, 0, -4));
                g2.draw(new Line2D.Double(6, 7, 6, -8));
                g2.draw(new Line2D.Double(-8, 7.5, 8, 7.5));
                break;
            case "quiz":
                g2.draw(new Ellipse2D.Double(-8, -8, 16, 16));
                p.moveTo(-3, -3);
                p.quadTo(-3, -6, 0, -6);
                p.quadTo(3, -6, 3, -3);
                p.quadTo(3, -1, 0, 0.5);
                p.lineTo(0, 2);
                g2.draw(p);
                g2.fill(new Ellipse2D.Double(-0.8, 4, 1.6, 1.6));
                break;
            default:
                g2.draw(new RoundRectangle2D.Double(-4.5, -4.5, 9, 9, 2, 2));
                for (int i = -1; i <= 1; i += 2) {
                    g2.draw(new Line2D.Double(i * 2, -4.5, i * 2, -8));
                    g2.draw(new Line2D.Double(i * 2, 4.5, i * 2, 8));
                    g2.draw(new Line2D.Double(-4.5, i * 2, -8, i * 2));
                    g2.draw(new Line2D.Double(4.5, i * 2, 8, i * 2));
                }
        }
        g2.dispose();
    }

    // A panel that matches the width of the scroll area, and its height whenever the
    // window is taller than the content, so the cards stretch to fill the screen.
    private static class ScrollContent extends JPanel implements Scrollable {
        @Override
        public Dimension getPreferredScrollableViewportSize() {
            return getPreferredSize();
        }

        @Override
        public int getScrollableUnitIncrement(Rectangle r, int orientation, int direction) {
            return 16;
        }

        @Override
        public int getScrollableBlockIncrement(Rectangle r, int orientation, int direction) {
            return 100;
        }

        @Override
        public boolean getScrollableTracksViewportWidth() {
            return true;
        }

        @Override
        public boolean getScrollableTracksViewportHeight() {
            return getParent() instanceof JViewport
                    && getParent().getHeight() > getPreferredSize().height;
        }
    }
}
