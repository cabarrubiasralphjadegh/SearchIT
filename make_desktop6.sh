#!/bin/bash
# Desktop Overview, part 2: a Quick Access row and a profile card (real numbers only).
# Run it from the main folder (the one with SearchITWindow.java).
set -e
cd "$(dirname "$0")"
[ -f DashboardPanel.java ] && [ -f AppShell.java ] && [ -f SearchITWindow.java ] || { echo "Run this in the main folder"; exit 1; }

python3 - <<'PY'
d = open('DashboardPanel.java').read()
if 'QUICK ACCESS' in d:
    print('Overview part 2 is already applied - nothing to do.')
    raise SystemExit

def rep(s, old, new):
    assert old in s, 'anchor not found: ' + old[:50]
    return s.replace(old, new, 1)

# 1. fields + setter
d = rep(d, '    private Article continueArticle;\n', '''    private Article continueArticle;
    private Consumer<String> navigator = k -> { };
    private Runnable profileRefresh = () -> { };

    /** Lets the Quick Access tiles open other screens (keys like "saved" or "quiz"). */
    public void setNavigator(Consumer<String> n) {
        this.navigator = n;
    }
''')

# 2. the Quick Access card and the profile card
block = '''        // ---------- quick access + profile ----------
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
'''
d = rep(d, '        // ---------- four stat cards ----------\n', block)

# 3. page order
d = rep(d, '''        c.gridy = 2;
        content.add(stats, c);
        c.gridy = 3;
        c.weighty = 1;''', '''        c.gridy = 2;
        content.add(quickRow, c);
        c.gridy = 3;
        content.add(stats, c);
        c.gridy = 4;
        c.weighty = 1;''')

# 4. refresh the profile numbers with everything else
d = rep(d, '    private void refreshAll() {\n', '    private void refreshAll() {\n        profileRefresh.run();\n')

# 5. helper + avatar classes, new icons
helpers = '''    private static JPanel profileLine(String label, JLabel value) {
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

    /** Draws a line icon about s pixels wide'''
d = rep(d, '    /** Draws a line icon about s pixels wide', helpers)

icons = '''            case "search":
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
                g2.draw(new RoundRectangle2D.Double(-4.5, -4.5, 9, 9, 2, 2));'''
d = rep(d, '''            default:
                g2.draw(new RoundRectangle2D.Double(-4.5, -4.5, 9, 9, 2, 2));''', icons)
open('DashboardPanel.java', 'w').write(d)

# 6. the window hands the dashboard a way to open screens
w = open('SearchITWindow.java').read()
if 'dashboard.setNavigator' not in w:
    w = rep(w, '        // ---------- assemble ----------\n',
            '        dashboard.setNavigator(shell::show);\n\n        // ---------- assemble ----------\n')
    open('SearchITWindow.java', 'w').write(w)

# 7. opening a screen from code now also refreshes it, like clicking the sidebar
a = open('AppShell.java').read()
if 'select(i, false);' in a:
    a = a.replace('select(i, false);', 'select(i, true);', 1)
    open('AppShell.java', 'w').write(a)
print('Overview part 2 applied.')
PY
