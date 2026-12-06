#!/bin/bash
# Desktop app, Overview screen part 1: big SEARCH IT welcome banner with the book-and-magnifier
# mark and a Start Searching button, plus a Popular IT Topics row of clickable icon tiles.
# Run it from the main folder (the one with DashboardPanel.java).
set -e
cd "$(dirname "$0")"
[ -f DashboardPanel.java ] || { echo "Run this in the main folder"; exit 1; }

python3 - <<'PY'
s = open('DashboardPanel.java').read()

if 'class TopicTile' in s:
    print('already applied')
    raise SystemExit

s = s.replace('import java.awt.geom.Path2D;', 'import java.awt.geom.*;', 1)

# ---------------------------------------------------------------- banner
a = s.index('        // ---------- welcome banner ----------')
b = s.index('        // ---------- four stat cards ----------')
banner = '''        // ---------- welcome banner ----------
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
        go.add(new ToolScreens.PillButton("Start Searching  \\u203a", () -> categoryHandler.accept("")));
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

'''
s = s[:a] + banner + s[b:]

# ---------------------------------------------------------------- page order
old = '''        c.gridy = 1;
        c.insets = new Insets(14, 0, 0, 0);
        content.add(stats, c);
        c.gridy = 2;
        c.weighty = 1;
        content.add(lower, c);'''
assert old in s, 'page layout not found'
s = s.replace(old, '''        c.gridy = 1;
        c.insets = new Insets(14, 0, 0, 0);
        content.add(topicsCard, c);
        c.gridy = 2;
        content.add(stats, c);
        c.gridy = 3;
        c.weighty = 1;
        content.add(lower, c);''', 1)

# ---------------------------------------------------------------- new components
comp = '''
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
'''
marker = '    // A panel that matches the width of the scroll area'
assert marker in s, 'marker not found'
s = s.replace(marker, comp + '\n' + marker, 1)
open('DashboardPanel.java', 'w').write(s)
print('Overview redesign part 1 applied')
PY

echo "Overview updated. Now compile and run as before."
