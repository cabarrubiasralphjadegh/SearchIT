package org.example;

import javax.swing.*;
import javax.swing.border.EmptyBorder;
import javax.swing.border.LineBorder;
import javax.swing.text.html.HTMLEditorKit;
import javax.swing.text.html.StyleSheet;
import java.awt.*;
import java.awt.event.FocusAdapter;
import java.awt.event.FocusEvent;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.util.Random;
import java.util.function.Consumer;

public class SearchITWindow {
    private static String currentUser = "";

    private static final Color CARD = new Color(0x142039);
    private static final Color BORDER = new Color(0x263653);
    private static final Color ACCENT = new Color(0x38bdf8);
    private static final Color BLUE = new Color(0x2563eb);
    private static final Color VIOLET = new Color(0x8b5cf6);
    private static final Color TEXT = new Color(0xe2e8f0);
    private static final Color MUTED = new Color(0xaab6cc);
    private static final String FENCE = "```";

    private static final String[] CATEGORIES = {
        "Programming", "Computer Fundamentals", "Networking",
        "Web Development", "Database Management", "Cybersecurity",
        "Emerging Technologies"
    };

    private static final Color[] GLOWS = {
        new Color(0x38bdf8), new Color(0x8b5cf6), new Color(0x22d3ee),
        new Color(0xa78bfa), new Color(0x60a5fa), new Color(0xc084fc),
        new Color(0x2dd4bf)
    };

    public static void main(String[] args) {
        System.setProperty("awt.useSystemAAFontSettings", "on");
        System.setProperty("swing.aatext", "true");
        Theme.set(Theme.Mode.DARK);
        javax.swing.SwingUtilities.invokeLater(() -> {
            try {
                AccountStore store = new AccountStore();
                new LoginWindow(store, user -> showApp(user)).setVisible(true);
            } catch (Exception e) {
                javax.swing.JOptionPane.showMessageDialog(null,
                    "Could not start: " + e.getMessage());
            }
        });
    }

    public static void showApp(String username) {
        currentUser = username;
        Prefs.load();
        ArticleManager manager = new ArticleManager();
        ArticleData.loadArticles(manager);
        ArticleDataProgramming.load(manager);
        ArticleDataNetworking.load(manager);
        ArticleDataEmerging.load(manager);
        ArticleDataMore.load(manager);

        SwingUtilities.invokeLater(() -> createWindow(manager));
    }

    private static void createWindow(ArticleManager manager) {

        JFrame frame = new JFrame("SEARCH IT | IT Learning Platform");
        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        frame.setSize(1200, 780);
        frame.setMinimumSize(new Dimension(900, 600));
        frame.setLocationRelativeTo(null);

        Backdrop backdrop = new Backdrop(new BorderLayout());
        frame.setContentPane(backdrop);

        // ---------- search bar ----------
        HintField searchField = new HintField("Search topics: Java, DNS, blockchain...");
        NeonButton searchButton = new NeonButton("SEARCH", true);
        Pill pill = new Pill();
        pill.setLayout(new BorderLayout(6, 0));
        pill.add(searchField, BorderLayout.CENTER);
        pill.add(searchButton, BorderLayout.EAST);
        searchField.addFocusListener(new FocusAdapter() {
            @Override
            public void focusGained(FocusEvent e) {
                pill.setFocused(true);
                searchField.repaint();
            }

            @Override
            public void focusLost(FocusEvent e) {
                pill.setFocused(false);
                searchField.repaint();
            }
        });

        AppShell shell = new AppShell(currentUser, pill, null);

        // ---------- article list and reader ----------
        DefaultListModel<Article> model = new DefaultListModel<>();
        JList<Article> resultList = new JList<>(model);
        resultList.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        resultList.setOpaque(false);
        resultList.setBackground(new Color(0, 0, 0, 0));
        resultList.setForeground(Theme.text());
        resultList.setFont(Fx.body(Font.BOLD, 15f));
        resultList.setFixedCellHeight(42);
        resultList.setCellRenderer(new ListCell());

        String bodyFamily = Fx.body(Font.PLAIN, 14f).getFamily();
        String headFamily = Fx.heading(Font.PLAIN, 14f).getFamily();

        HTMLEditorKit kit = new HTMLEditorKit();
        StyleSheet css = new StyleSheet();
        css.addStyleSheet(kit.getStyleSheet());
        kit.setStyleSheet(css);
        boolean dk = Theme.dark();
        int px = Prefs.readerSize;
        css.addRule("body { color: " + (dk ? "#e2e8f0" : "#2a2150") + "; margin: 18px; font-size: "
                + px + "px; font-family: " + bodyFamily + "; }");
        css.addRule("h1 { color: " + (dk ? "#7dd3fc" : "#4f46e5") + "; font-size: " + (px + 8)
                + "px; font-family: " + headFamily + "; }");
        css.addRule("h2 { color: " + (dk ? "#c4b5fd" : "#7c3aed") + "; font-size: " + (px + 1)
                + "px; margin-top: 18px; font-family: " + headFamily + "; }");
        css.addRule("h3 { color: " + (dk ? "#7dd3fc" : "#0e7490") + "; font-size: " + (px + 1)
                + "px; }");
        css.addRule("pre { background-color: #0b1220; color: #7dd3fc; font-family: Monospaced; "
                + "font-size: " + (px - 4) + "px; padding: 8px; }");
        css.addRule("b { color: " + (dk ? "#ffffff" : "#1e1b4b") + "; }");
        css.addRule("li { margin-bottom: 4px; }");

        JEditorPane viewer = new JEditorPane();
        viewer.setEditorKit(kit);
        viewer.setEditable(false);
        viewer.setOpaque(false);
        viewer.setText(page("<p>Type a topic and press Search.</p>"));

        Runnable doSearch = () -> {
            shell.show("search");
            model.clear();
            for (Article a : manager.searchArticles(searchField.getText())) {
                model.addElement(a);
            }
            String msg = model.isEmpty()
                    ? "No matching articles found."
                    : model.size() + " result(s) found. Select an article from the list.";
            viewer.setText(page("<p>" + msg + "</p>"));
            if (!model.isEmpty()) {
                resultList.setSelectedIndex(0);
            }
        };

        searchButton.addActionListener(e -> doSearch.run());

        resultList.addListSelectionListener(e -> {
            if (!e.getValueIsAdjusting()) {
                Article a = resultList.getSelectedValue();
                if (a != null) {
                    viewer.setText(page(buildHtml(a)));
                    viewer.setCaretPosition(0);
                }
            }
        });

        Consumer<Article> openArticle = a -> {
            shell.show("search");
            model.clear();
            model.addElement(a);
            resultList.setSelectedIndex(0);
        };

                // ---------- search suggestions ----------
        DefaultListModel<Article> sugModel = new DefaultListModel<>();
        JList<Article> sugList = new JList<>(sugModel);
        sugList.setFocusable(false);
        sugList.setBackground((Theme.dark() ? new Color(0x0e1830) : new Color(0xf4f1ff)));
        sugList.setForeground(Theme.text());
        sugList.setSelectionBackground(BLUE);
        sugList.setSelectionForeground(Color.WHITE);
        sugList.setFont(Fx.body(Font.BOLD, 15f));
        sugList.setFixedCellHeight(38);
        sugList.setCellRenderer(new DefaultListCellRenderer() {
            @Override
            public Component getListCellRendererComponent(JList<?> list, Object value,
                    int index, boolean isSelected, boolean cellHasFocus) {
                super.getListCellRendererComponent(list, value, index, isSelected, cellHasFocus);
                Article a = (Article) value;
                setText(a.getTitle() + "   (" + a.getCategory() + ")");
                setBorder(new EmptyBorder(0, 14, 0, 14));
                return this;
            }
        });

        JPopupMenu sugPopup = new JPopupMenu();
        sugPopup.setFocusable(false);
        sugPopup.setBorder(new LineBorder(ACCENT));
            JPanel sugBox = new JPanel(new BorderLayout());
        sugBox.setBackground((Theme.dark() ? new Color(0x0e1830) : new Color(0xf4f1ff)));
        sugBox.add(sugList, BorderLayout.CENTER);
        sugPopup.add(sugBox);
        sugPopup.setBackground((Theme.dark() ? new Color(0x0e1830) : new Color(0xf4f1ff)));

        Runnable updateSuggestions = () -> {
            String q = searchField.getText().trim().toLowerCase();
            sugModel.clear();
            if (!q.isEmpty()) {
                for (Article a : manager.getAllArticles()) {
                    if (a.getTitle().toLowerCase().contains(q)) {
                        sugModel.addElement(a);
                        if (sugModel.size() >= 6) {
                            break;
                        }
                    }
                }
            }
            if (sugModel.isEmpty() || !searchField.isFocusOwner()) {
                sugPopup.setVisible(false);
            } else {
                sugList.setSelectedIndex(-1);
                sugPopup.setPopupSize(pill.getWidth(), sugModel.size() * 38 + 4);
                if (!sugPopup.isVisible()) {
                    sugPopup.show(pill, 0, pill.getHeight() + 4);
                }
            }
        };

        searchField.getDocument().addDocumentListener(new javax.swing.event.DocumentListener() {
            @Override
            public void insertUpdate(javax.swing.event.DocumentEvent e) {
                updateSuggestions.run();
            }

            @Override
            public void removeUpdate(javax.swing.event.DocumentEvent e) {
                updateSuggestions.run();
            }

            @Override
            public void changedUpdate(javax.swing.event.DocumentEvent e) {
                updateSuggestions.run();
            }
        });

        searchField.addActionListener(e -> {
            Article picked = sugPopup.isVisible() ? sugList.getSelectedValue() : null;
            sugPopup.setVisible(false);
            if (picked != null) {
                openArticle.accept(picked);
            } else {
                doSearch.run();
            }
        });
        searchButton.addActionListener(e -> sugPopup.setVisible(false));

        searchField.addFocusListener(new java.awt.event.FocusAdapter() {
            @Override
            public void focusLost(java.awt.event.FocusEvent e) {
                sugPopup.setVisible(false);
            }
        });

        sugList.addMouseMotionListener(new java.awt.event.MouseMotionAdapter() {
            @Override
            public void mouseMoved(java.awt.event.MouseEvent e) {
                sugList.setSelectedIndex(sugList.locationToIndex(e.getPoint()));
            }
        });
        sugList.addMouseListener(new java.awt.event.MouseAdapter() {
            @Override
            public void mousePressed(java.awt.event.MouseEvent e) {
                int i = sugList.locationToIndex(e.getPoint());
                if (i >= 0) {
                    Article a = sugModel.get(i);
                    sugPopup.setVisible(false);
                    openArticle.accept(a);
                }
            }
        });

        InputMap im = searchField.getInputMap(JComponent.WHEN_FOCUSED);
        ActionMap am = searchField.getActionMap();
        im.put(KeyStroke.getKeyStroke("DOWN"), "sugDown");
        im.put(KeyStroke.getKeyStroke("UP"), "sugUp");
        im.put(KeyStroke.getKeyStroke("ESCAPE"), "sugHide");
        am.put("sugDown", new AbstractAction() {
            @Override
            public void actionPerformed(java.awt.event.ActionEvent e) {
                int n = sugModel.size();
                if (sugPopup.isVisible() && n > 0) {
                    sugList.setSelectedIndex((sugList.getSelectedIndex() + 1) % n);
                }
            }
        });
        am.put("sugUp", new AbstractAction() {
            @Override
            public void actionPerformed(java.awt.event.ActionEvent e) {
                int n = sugModel.size();
                if (sugPopup.isVisible() && n > 0) {
                    int s = sugList.getSelectedIndex();
                    sugList.setSelectedIndex(s <= 0 ? n - 1 : s - 1);
                }
            }
        });
        am.put("sugHide", new AbstractAction() {
            @Override
            public void actionPerformed(java.awt.event.ActionEvent e) {
                sugPopup.setVisible(false);
            }
        });
        
        JScrollPane listScroll = Scroll.slim(new JScrollPane(resultList));
        JScrollPane viewerScroll = Scroll.slim(new JScrollPane(viewer));

        GlassBox listBox = new GlassBox(new BorderLayout());
        listBox.add(listScroll, BorderLayout.CENTER);
        listBox.setPreferredSize(new Dimension(300, 0));
        GlassBox viewerBox = new GlassBox(new BorderLayout());
        viewerBox.add(viewerScroll, BorderLayout.CENTER);

        JSplitPane split = new JSplitPane(JSplitPane.HORIZONTAL_SPLIT, listBox, viewerBox);
        split.setUI(new javax.swing.plaf.basic.BasicSplitPaneUI() {
            @Override
            public javax.swing.plaf.basic.BasicSplitPaneDivider createDefaultDivider() {
                return new javax.swing.plaf.basic.BasicSplitPaneDivider(this) {
                    @Override
                    public void paint(Graphics g) {
                        // invisible divider: the two glass cards float with a gap between them
                    }
                };
            }
        });
        split.setDividerLocation(300);
        split.setDividerSize(14);
        split.setContinuousLayout(true);
        split.setOpaque(false);
        split.setBorder(new EmptyBorder(6, 24, 24, 30));

        Fx.FadePanel searchView = new Fx.FadePanel(new BorderLayout());
        searchView.setOpaque(false);
        searchView.add(split, BorderLayout.CENTER);

        // ---------- dashboard ----------
        DashboardPanel dashboard = new DashboardPanel(currentUser, manager, CATEGORIES,
                name -> {
                    searchField.setText(name);
                    searchButton.doClick();
                }, openArticle);
        HistoryStore hist = new HistoryStore(currentUser);

                        resultList.addListSelectionListener(e -> {
            if (!e.getValueIsAdjusting()) {
                Article viewed = resultList.getSelectedValue();
                if (viewed != null) {
                    dashboard.addRecent(viewed);
                    hist.add(viewed.getTitle());
                }
            }
        });

        shell.addScreen("home", "Overview", "home", dashboard, true, null);
        shell.addScreen("search", "Browse", "browse", searchView, true, () -> {
            if (model.isEmpty()) {
                for (Article a : manager.getAllArticles()) {
                    model.addElement(a);
                }
                viewer.setText(page("<p>" + model.size()
                        + " articles. Select one from the list.</p>"));
            }
        });
        ProgressPanel progressPanel = new ProgressPanel(dashboard.progress(), manager, CATEGORIES);
        shell.addScreen("progress", "Progress", "chart", progressPanel, false,
                progressPanel::refresh);
        shell.addScreen("saved", "Saved", "star",
                ToolScreens.saved(manager, dashboard.progress(), openArticle), false, null);
        shell.addScreen("plan", "Study plan", "plan",
                ToolScreens.studyPlan(manager, dashboard.progress(), openArticle), false, null);
        shell.addScreen("quiz", "Quiz", "quiz", ToolScreens.quiz(manager, CATEGORIES),
                false, null);
        shell.addScreen("history", "History", "clock",
                MoreScreens.history(manager, hist, dashboard.progress(), openArticle), false, null);
        shell.addScreen("profile", "Profile", "user",
                MoreScreens.profile(currentUser, manager, dashboard.progress(), hist, CATEGORIES),
                false, null);
        shell.addScreen("about", "About", "info",
                MoreScreens.about(manager, CATEGORIES), false, null);
        shell.addScreen("settings", "Settings", "gear", ToolScreens.settings(() -> {
            frame.dispose();
            createWindow(manager);
        }, backdrop::setMotion, dashboard.progress()), false, null);
        shell.addAction("Log out", "logout", () -> {
            frame.dispose();
            main(new String[0]);
        });

        dashboard.setNavigator(shell::show);

        // ---------- assemble ----------
        backdrop.add(shell, BorderLayout.CENTER);
        backdrop.setActiveWhen(frame::isShowing);
        backdrop.setMotion(Prefs.motion);

        frame.setExtendedState(JFrame.MAXIMIZED_BOTH);
        frame.setVisible(true);
    }

    private static JPanel centered(JComponent c) {
        JPanel p = new JPanel(new GridBagLayout());
        p.setOpaque(false);
        GridBagConstraints gc = new GridBagConstraints();
        gc.weightx = 1;
        gc.fill = GridBagConstraints.HORIZONTAL;
        gc.anchor = GridBagConstraints.CENTER;
        p.add(c, gc);
        return p;
    }

    // ---------- custom components ----------

    /** A rounded frosted-glass box for the article list and the reader. */
    private static class GlassBox extends JPanel {
        GlassBox(LayoutManager layout) {
            super(layout);
            setOpaque(false);
            setBorder(new EmptyBorder(10, 10, 10, 10));
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            Shape sh = Glass.shape(2, 2, getWidth() - 4, getHeight() - 8, 26);
            Glass.shadow(g2, 2, 2, getWidth() - 4, getHeight() - 8, 26);
            Glass.fill(this, g2, sh, 0, null);
            Glass.edge(g2, sh, 0);
            g2.dispose();
        }
    }

    /** One row of the article list: plain text, with a soft gradient pill when selected. */
    private static class ListCell extends JLabel implements ListCellRenderer<Article> {
        private boolean selected;

        ListCell() {
            setOpaque(false);
            setBorder(new EmptyBorder(0, 16, 0, 12));
        }

        @Override
        public Component getListCellRendererComponent(JList<? extends Article> list,
                Article value, int index, boolean isSelected, boolean cellHasFocus) {
            setText(value.getTitle());
            setFont(list.getFont());
            selected = isSelected;
            setForeground(isSelected ? Color.WHITE : Theme.text());
            return this;
        }

        @Override
        protected void paintComponent(Graphics g) {
            if (selected) {
                Graphics2D g2 = (Graphics2D) g.create();
                Glass.sharp(g2);
                g2.setPaint(new GradientPaint(0, 0, new Color(0x2563eb), getWidth(), 0,
                        new Color(0x8b5cf6)));
                g2.fill(Glass.shape(2, 3, getWidth() - 4, getHeight() - 6, getHeight() - 6));
                g2.dispose();
            }
            super.paintComponent(g);
        }
    }

    /** Text field that shows a hint while it is empty. */
    private static class HintField extends JTextField {
        private final String hint;

        HintField(String hint) {
            this.hint = hint;
            setOpaque(false);
            setForeground(Theme.text());
            setCaretColor(ACCENT);
            setFont(Fx.body(Font.PLAIN, 16f));
            setBorder(new EmptyBorder(8, 16, 8, 8));
        }

        @Override
        protected void paintComponent(Graphics g) {
            super.paintComponent(g);
            if (getText().isEmpty() && !isFocusOwner()) {
                Graphics2D g2 = (Graphics2D) g.create();
                g2.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING,
                        RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
                g2.setColor(Theme.muted());
                g2.setFont(getFont());
                FontMetrics fm = g2.getFontMetrics();
                g2.drawString(hint, getInsets().left,
                        (getHeight() + fm.getAscent() - fm.getDescent()) / 2);
                g2.dispose();
            }
        }
    }

    /** Rounded search bar container that glows when focused. */
    private static class Pill extends JPanel {
        private boolean focused;

        Pill() {
            setOpaque(false);
            setBorder(new EmptyBorder(4, 4, 4, 4));
        }

        void setFocused(boolean focused) {
            this.focused = focused;
            repaint();
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING,
                    RenderingHints.VALUE_ANTIALIAS_ON);
            int w = getWidth() - 4;
            int h = getHeight() - 4;
            if (focused) {
                for (int i = 5; i >= 1; i--) {
                    g2.setColor(new Color(56, 189, 248, 26));
                    g2.setStroke(new BasicStroke(i * 2));
                    g2.drawRoundRect(2, 2, w, h, h, h);
                }
            }
            Shape body = Glass.shape(2, 2, w, h, h);
            Glass.fill(this, g2, body, focused ? 1 : 0, null);
            Glass.edge(g2, body, focused ? 1 : 0);
            g2.dispose();
            super.paintComponent(g);
        }
    }

    /** Dark translucent header with a glowing gradient line at the bottom. */
    private static class HeaderPanel extends JPanel {
        HeaderPanel() {
            setOpaque(false);
        }

        @Override
        protected void paintComponent(Graphics g) {
            int w = getWidth();
            int h = getHeight();
            if (w <= 0) {
                return;
            }
            Graphics2D g2 = (Graphics2D) g.create();
            g2.setColor(new Color(5, 8, 22, 185));
            g2.fillRect(0, 0, w, h);
            float[] stops = {0f, 0.5f, 1f};
            g2.setPaint(new LinearGradientPaint(0, 0, w, 0, stops, new Color[]{
                new Color(56, 189, 248, 70), new Color(139, 92, 246, 70), new Color(34, 211, 238, 70)}));
            g2.fillRect(0, h - 8, w, 6);
            g2.setPaint(new LinearGradientPaint(0, 0, w, 0, stops, new Color[]{
                new Color(0x38bdf8), new Color(0x8b5cf6), new Color(0x22d3ee)}));
            g2.fillRect(0, h - 2, w, 2);
            g2.dispose();
            super.paintComponent(g);
        }
    }

    /** Dark translucent sidebar with a thin glowing edge. */
    private static class SidePanel extends JPanel {
        SidePanel() {
            setOpaque(false);
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            g2.setColor(new Color(5, 8, 22, 160));
            g2.fillRect(0, 0, getWidth(), getHeight());
            g2.setColor(new Color(56, 189, 248, 70));
            g2.fillRect(getWidth() - 1, 0, 1, getHeight());
            g2.dispose();
            super.paintComponent(g);
        }
    }

    /** Large glowing sidebar button with a title and a small caption. */
    private static class NavButton extends JButton {
        private final String name;
        private final String sub;
        private final Color glow;
        private final Font subFont = Fx.body(Font.PLAIN, 12f);
        private boolean hover;
        private int fitWidth = -1;
        private Font fitFont;

        NavButton(String name, String sub, Color glow) {
            this.name = name;
            this.sub = sub;
            this.glow = glow;
            setContentAreaFilled(false);
            setBorderPainted(false);
            setFocusPainted(false);
            setOpaque(false);
            setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
            addMouseListener(new MouseAdapter() {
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

        private Font fit(Graphics2D g2, int maxWidth) {
            float size = 13f;
            Font f = Fx.heading(Font.BOLD, size);
            while (size > 8f && g2.getFontMetrics(f).stringWidth(name) > maxWidth) {
                size -= 0.5f;
                f = Fx.heading(Font.BOLD, size);
            }
            return f;
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING,
                    RenderingHints.VALUE_ANTIALIAS_ON);
            g2.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING,
                    RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
            int w = getWidth();
            int h = getHeight();

            if (hover) {
                for (int i = 4; i >= 1; i--) {
                    g2.setColor(new Color(glow.getRed(), glow.getGreen(), glow.getBlue(), 28));
                    g2.setStroke(new BasicStroke(i * 2));
                    g2.drawRoundRect(4, 4, w - 8, h - 8, 18, 18);
                }
            }

            g2.setColor(hover ? new Color(27, 47, 82, 240) : new Color(16, 27, 51, 205));
            g2.fillRoundRect(4, 4, w - 8, h - 8, 18, 18);

            g2.setColor(glow);
            g2.fillRoundRect(4, 12, 4, Math.max(8, h - 24), 4, 4);

            g2.setColor(new Color(glow.getRed(), glow.getGreen(), glow.getBlue(),
                    hover ? 255 : 110));
            g2.setStroke(new BasicStroke(1.3f));
            g2.drawRoundRect(4, 4, w - 8, h - 8, 18, 18);

            int avail = w - 52;
            if (fitFont == null || fitWidth != avail) {
                fitFont = fit(g2, avail);
                fitWidth = avail;
            }
            int cy = h / 2;
            g2.setFont(fitFont);
            g2.setColor(hover ? glow : TEXT);
            g2.drawString(name, 22, cy - 2);
            g2.setFont(subFont);
            g2.setColor(MUTED);
            g2.drawString(sub, 22, cy + 16);
            g2.dispose();
        }
    }

    // ---------- article formatting ----------

    private static String page(String body) {
        return "<html><body>" + body + "</body></html>";
    }

    private static String buildHtml(Article a) {

        StringBuilder sb = new StringBuilder();
        sb.append("<h1>").append(escape(a.getTitle())).append("</h1>");
        sb.append("<p><b>Category:</b> ").append(escape(a.getCategory())).append("</p>");
        sb.append("<p>").append(escape(a.getDescription())).append("</p>");

        if (!a.getSections().isEmpty()) {
            int n = 1;
            for (Section s : a.getSections()) {
                block(sb, n++, s.getTitle(), s.getContent());
            }
        } else {
            block(sb, 1, "Introduction", a.getDefinition());
            block(sb, 2, "History", a.getHistory());
            block(sb, 3, "Core Concepts", a.getCoreConcepts());
            block(sb, 4, "How It Works", a.getHowItWorks());
            block(sb, 5, "Types", a.getTypes());
            block(sb, 6, "Examples", a.getExamples());
            block(sb, 7, "Applications", a.getApplications());
            block(sb, 8, "Advantages", a.getAdvantages());
            block(sb, 9, "Limitations", a.getLimitations());
            block(sb, 10, "Related Topics", a.getRelatedTopics());
        }

        sb.append("<h2>References</h2><ul>");
        for (String ref : a.getReferences()) {
            sb.append("<li>").append(escape(ref)).append("</li>");
        }
        sb.append("</ul>");
        return sb.toString();
    }

    private static void block(StringBuilder sb, int number, String title, String text) {
        sb.append("<h2>").append(number).append(". ").append(escape(title)).append("</h2>");
        sb.append(renderContent(text));
    }

    private static String renderContent(String text) {

        String[] parts = text.split(FENCE, -1);
        StringBuilder html = new StringBuilder();

        for (int i = 0; i < parts.length; i++) {
            if (i % 2 == 1) {
                String code = parts[i];
                int nl = code.indexOf('\n');
                if (nl != -1 && code.substring(0, nl).trim().matches("[a-zA-Z]+")) {
                    code = code.substring(nl + 1);
                }
                code = code.replaceAll("^\\n|\\n$", "");
                html.append("<pre>").append(escape(code)).append("</pre>");
            } else {
                html.append(renderText(parts[i]));
            }
        }
        return html.toString();
    }

    private static String renderText(String text) {

        StringBuilder html = new StringBuilder();
        String list = null;

        for (String raw : text.split("\n")) {
            String line = raw.trim();
            if (line.isEmpty()) {
                continue;
            }

            if (line.startsWith("### ")) {
                list = closeList(html, list);
                html.append("<h3>").append(fmt(line.substring(4))).append("</h3>");
            } else if (line.startsWith("- ")) {
                if (!"ul".equals(list)) {
                    closeList(html, list);
                    html.append("<ul>");
                    list = "ul";
                }
                html.append("<li>").append(fmt(line.substring(2))).append("</li>");
            } else if (line.matches("^\\d+\\.\\s.*")) {
                if (!"ol".equals(list)) {
                    closeList(html, list);
                    html.append("<ol>");
                    list = "ol";
                }
                html.append("<li>").append(fmt(line.replaceFirst("^\\d+\\.\\s", ""))).append("</li>");
            } else {
                list = closeList(html, list);
                html.append("<p>").append(fmt(line)).append("</p>");
            }
        }

        closeList(html, list);
        return html.toString();
    }

    private static String closeList(StringBuilder html, String list) {
        if (list != null) {
            html.append("</").append(list).append(">");
        }
        return null;
    }

    private static String fmt(String s) {
        return escape(s).replaceAll("\\*\\*(.+?)\\*\\*", "<b>$1</b>");
    }

    private static String escape(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}