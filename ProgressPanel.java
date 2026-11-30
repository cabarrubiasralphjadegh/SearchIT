package org.example;

import java.awt.*;
import java.awt.geom.Arc2D;
import java.awt.geom.Ellipse2D;
import java.awt.geom.Path2D;
import javax.swing.*;
import javax.swing.border.EmptyBorder;

/** Progress screen: a donut of articles read, a 14-day line chart and a per-category list. */
public class ProgressPanel extends Fx.FadePanel {

    private final ProgressStore store;
    private final ArticleManager manager;
    private final String[] categories;
    private final Card donutCard = new Card(new Donut());
    private final Card lineCard = new Card(new Line());
    private final Card catCard = new Card(new Cats());
    private double grow = 1;

    public ProgressPanel(ProgressStore store, ArticleManager manager, String[] categories) {
        super(new GridBagLayout());
        this.store = store;
        this.manager = manager;
        this.categories = categories;
        setOpaque(false);
        setBorder(new EmptyBorder(8, 24, 24, 30));
        GridBagConstraints c = new GridBagConstraints();
        c.fill = GridBagConstraints.BOTH;
        c.insets = new Insets(8, 8, 8, 8);
        c.gridx = 0; c.gridy = 0; c.weightx = 0.38; c.weighty = 0.5;
        add(donutCard, c);
        c.gridx = 1; c.weightx = 0.62;
        add(lineCard, c);
        c.gridx = 0; c.gridy = 1; c.gridwidth = 2; c.weightx = 1; c.weighty = 0.5;
        add(catCard, c);
        Fx.onShow(this, this::animateIn);
    }

    /** Re-reads the stored data and replays the chart animation. */
    public void refresh() {
        animateIn();
    }

    private void animateIn() {
        Fx.animate(900, p -> {
            grow = p;
            repaint();
        });
    }

    private static Font head(float s) { return Fx.heading(Font.BOLD, s); }

    private static void title(Graphics2D g2, String t) {
        g2.setFont(Fx.body(Font.BOLD, 13f));
        g2.setColor(Theme.kicker());
        g2.drawString(t.toUpperCase(), 22, 30);
    }

    // glass card wrapper
    private static class Card extends JPanel {
        Card(JComponent inner) {
            super(new BorderLayout());
            setOpaque(false);
            inner.setOpaque(false);
            add(inner, BorderLayout.CENTER);
        }
        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            Shape s = Glass.shape(2, 2, getWidth() - 4, getHeight() - 8, 26);
            Glass.fill(this, g2, s, 0, null);
            Glass.edge(g2, s, 0);
            g2.dispose();
        }
    }

    private class Donut extends JComponent {
        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            title(g2, "Overall progress");
            int total = Math.max(1, manager.getAllArticles().size());
            int read = store.readCount();
            double frac = (double) read / total;
            int size = Math.min(getWidth() - 60, getHeight() - 80);
            size = Math.max(60, size);
            int x = (getWidth() - size) / 2;
            int y = 46 + (getHeight() - 46 - size) / 2;
            float th = Math.max(12f, size / 9f);
            g2.setStroke(new BasicStroke(th, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
            g2.setColor(Theme.ink(40));
            g2.draw(new Ellipse2D.Double(x + th / 2, y + th / 2, size - th, size - th));
            if (read > 0) {
                g2.setPaint(new GradientPaint(x, y, new Color(0x38bdf8), x + size, y + size,
                        new Color(0xa78bfa)));
                g2.draw(new Arc2D.Double(x + th / 2, y + th / 2, size - th, size - th, 90,
                        -360 * frac * grow, Arc2D.OPEN));
            }
            String big = Math.round(frac * 100 * grow) + "%";
            g2.setFont(head(size / 5f));
            g2.setColor(Theme.text());
            FontMetrics fm = g2.getFontMetrics();
            g2.drawString(big, x + (size - fm.stringWidth(big)) / 2, y + size / 2 + fm.getAscent() / 3);
            String sub = read + " of " + total + " read";
            g2.setFont(Fx.body(Font.PLAIN, 14f));
            g2.setColor(Theme.muted());
            fm = g2.getFontMetrics();
            g2.drawString(sub, x + (size - fm.stringWidth(sub)) / 2, y + size / 2 + size / 6 + 6);
            g2.dispose();
        }
    }

    private class Line extends JComponent {
        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            title(g2, "Articles read, last 14 days");
            int[] d = store.readsPerDay(14);
            int max = 1;
            for (int v : d) max = Math.max(max, v);
            int l = 44, r = getWidth() - 30, t = 56, b = getHeight() - 36;
            g2.setStroke(new BasicStroke(1f));
            for (int i = 0; i <= 3; i++) {
                int yy = t + (b - t) * i / 3;
                g2.setColor(Theme.ink(28));
                g2.drawLine(l, yy, r, yy);
                g2.setFont(Fx.body(Font.PLAIN, 12f));
                g2.setColor(Theme.muted());
                g2.drawString(String.valueOf(Math.round(max * (3 - i) / 3.0)), 14, yy + 4);
            }
            Path2D line = new Path2D.Double();
            double[] px = new double[d.length], py = new double[d.length];
            for (int i = 0; i < d.length; i++) {
                px[i] = l + (r - l) * i / (double) (d.length - 1);
                py[i] = b - (b - t) * (d[i] / (double) max) * grow;
                if (i == 0) line.moveTo(px[i], py[i]); else line.lineTo(px[i], py[i]);
            }
            Path2D area = new Path2D.Double(line);
            area.lineTo(px[d.length - 1], b);
            area.lineTo(px[0], b);
            area.closePath();
            g2.setPaint(new GradientPaint(0, t, new Color(56, 189, 248, 90), 0, b,
                    new Color(56, 189, 248, 0)));
            g2.fill(area);
            g2.setStroke(new BasicStroke(3f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
            g2.setColor(new Color(0x38bdf8));
            g2.draw(line);
            for (int i = 0; i < d.length; i++) {
                g2.setColor(i == d.length - 1 ? new Color(0x2dd4bf) : Theme.text());
                g2.fill(new Ellipse2D.Double(px[i] - 4, py[i] - 4, 8, 8));
            }
            g2.dispose();
        }
    }

    private class Cats extends JComponent {
        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            title(g2, "By category");
            int n = categories.length;
            int cols = getWidth() > 760 ? 2 : 1;
            int rows = (n + cols - 1) / cols;
            int top = 48;
            int rh = Math.max(34, Math.min(52, (getHeight() - top - 14) / Math.max(1, rows)));
            int cw = (getWidth() - 44 - (cols - 1) * 30) / cols;
            for (int i = 0; i < n; i++) {
                int cx = 22 + (i % cols) * (cw + 30);
                int cy = top + (i / cols) * rh;
                int count = 0;
                for (Article a : manager.getAllArticles()) {
                    if (a.getCategory().equalsIgnoreCase(categories[i])) {
                        count++;
                    }
                }
                int tot = Math.max(1, count);
                int rd = store.readInCategory(manager, categories[i]);
                g2.setFont(Fx.body(Font.BOLD, 15f));
                g2.setColor(Theme.text());
                g2.drawString(categories[i], cx, cy + 14);
                String s = rd + " / " + count;
                g2.setColor(Theme.muted());
                g2.drawString(s, cx + cw - g2.getFontMetrics().stringWidth(s), cy + 14);
                g2.setColor(Theme.ink(34));
                g2.fillRoundRect(cx, cy + 22, cw, 8, 8, 8);
                g2.setPaint(new GradientPaint(cx, 0, new Color(0x38bdf8), cx + cw, 0,
                        new Color(0xa78bfa)));
                g2.fillRoundRect(cx, cy + 22, (int) (cw * rd / (double) tot * grow), 8, 8, 8);
            }
            g2.dispose();
        }
    }
}
