package org.example;

import java.awt.*;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.awt.geom.Ellipse2D;
import java.awt.geom.Path2D;
import java.awt.image.BufferedImage;
import java.util.ArrayList;
import java.util.List;
import javax.swing.*;
import javax.swing.border.EmptyBorder;

/**
 * The frame around every screen: logo, a pill menu and the search bar on top, a floating
 * icon sidebar on the left, and the current screen in the middle. Switching screens
 * blurs and dissolves the old screen while the new one comes into focus.
 */
public class AppShell extends JPanel {

    private static class Item {
        final String key;
        final String label;
        final String icon;
        final boolean pill;
        final Runnable onOpen;      // runs when the user picks it from a menu
        final Runnable action;      // for buttons that do something instead of showing a screen

        Item(String key, String label, String icon, boolean pill, Runnable onOpen,
             Runnable action) {
            this.key = key;
            this.label = label;
            this.icon = icon;
            this.pill = pill;
            this.onOpen = onOpen;
            this.action = action;
        }
    }

    private final List<Item> items = new ArrayList<>();
    private final Host host = new Host();
    private final IconNav iconNav = new IconNav();
    private final PillNav pillNav = new PillNav();
    private int selected = 0;

    public AppShell(String username, JComponent searchBar, JComponent topRight) {
        setOpaque(false);
        setLayout(new BorderLayout());

        JLabel logo = new JLabel("SEARCH IT");
        logo.setFont(Fx.heading(Font.BOLD, 20f));
        logo.setForeground(Theme.dark() ? new Color(0x9fe0ff) : new Color(0x4338ca));

        JPanel center = new JPanel(new GridBagLayout());
        center.setOpaque(false);
        center.add(pillNav);

        JPanel right = new JPanel(new GridBagLayout());
        right.setOpaque(false);
        GridBagConstraints rc = new GridBagConstraints();
        rc.gridx = 0;
        rc.insets = new Insets(0, 0, 0, 12);
        searchBar.setPreferredSize(new Dimension(340, 50));
        right.add(searchBar, rc);
        rc.gridx = 1;
        rc.insets = new Insets(0, 0, 0, 0);
        right.add(new Avatar(username), rc);
        if (topRight != null) {
            rc.gridx = 2;
            rc.insets = new Insets(0, 10, 0, 0);
            right.add(topRight, rc);
        }

        JPanel top = new JPanel(new BorderLayout(18, 0));
        top.setOpaque(false);
        top.setBorder(new EmptyBorder(16, 26, 4, 26));
        top.add(logo, BorderLayout.WEST);
        top.add(center, BorderLayout.CENTER);
        top.add(right, BorderLayout.EAST);

        JPanel sideWrap = new JPanel(new GridBagLayout());
        sideWrap.setOpaque(false);
        GridBagConstraints sc = new GridBagConstraints();
        sc.anchor = GridBagConstraints.NORTH;
        sc.insets = new Insets(26, 22, 0, 0);
        sideWrap.add(iconNav, sc);
        sc.gridy = 1;
        sc.weighty = 1;
        sc.insets = new Insets(0, 0, 0, 0);
        sideWrap.add(Box.createGlue(), sc);

        add(top, BorderLayout.NORTH);
        add(sideWrap, BorderLayout.WEST);
        add(host, BorderLayout.CENTER);
    }

    /** A screen reachable from the sidebar (and from the pill menu when pill is true). */
    public void addScreen(String key, String label, String icon, JComponent comp,
                          boolean pill, Runnable onOpen) {
        items.add(new Item(key, label, icon, pill, onOpen, null));
        host.add(comp, key);
        if (items.size() == 1) {
            host.cl.show(host, key);
            selected = 0;
        }
        iconNav.relayout();
        pillNav.relayout();
    }

    /** A sidebar button that runs something (like logging out) and shows no screen. */
    public void addAction(String label, String icon, Runnable action) {
        items.add(new Item(null, label, icon, false, null, action));
        iconNav.relayout();
    }

    /** Shows a screen from code (for example after a search). */
    public void show(String key) {
        for (int i = 0; i < items.size(); i++) {
            if (key.equals(items.get(i).key)) {
                select(i, false);
                return;
            }
        }
    }

    private void select(int index, boolean fromUser) {
        Item it = items.get(index);
        if (it.action != null) {
            it.action.run();
            return;
        }
        if (index != selected) {
            host.swap(it.key);
            selected = index;
            iconNav.moveTo(index);
            pillNav.moveTo(index);
        }
        if (fromUser && it.onOpen != null) {
            it.onOpen.run();
        }
    }

    // ------------------------------------------------------------------
    // screen host with the blur-dissolve transition
    // ------------------------------------------------------------------

    private static class Host extends JPanel {
        final CardLayout cl = new CardLayout();
        private BufferedImage sharp;
        private BufferedImage blur;
        private double t = 1;

        Host() {
            setOpaque(false);
            setLayout(cl);
        }

        void swap(String key) {
            int w = getWidth();
            int h = getHeight();
            if (w > 0 && h > 0 && isShowing()) {
                sharp = new BufferedImage(w, h, BufferedImage.TYPE_INT_ARGB);
                Graphics2D g = sharp.createGraphics();
                super.paintChildren(g);
                g.dispose();
                blur = blurred(sharp);
                t = 0;
            }
            cl.show(this, key);
            if (sharp != null) {
                Fx.animate(420, p -> {
                    t = p;
                    if (p >= 1) {
                        sharp = null;
                        blur = null;
                    }
                    repaint();
                });
            }
        }

        private static BufferedImage blurred(BufferedImage src) {
            int w = Math.max(2, src.getWidth() / 10);
            int h = Math.max(2, src.getHeight() / 10);
            BufferedImage small = new BufferedImage(w, h, BufferedImage.TYPE_INT_ARGB);
            Graphics2D g = small.createGraphics();
            g.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                    RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            g.drawImage(src, 0, 0, w, h, null);
            g.dispose();
            return small;
        }

        @Override
        protected void paintChildren(Graphics g) {
            super.paintChildren(g);
            if (sharp != null && blur != null && t < 1) {
                Graphics2D g2 = (Graphics2D) g.create();
                g2.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                        RenderingHints.VALUE_INTERPOLATION_BILINEAR);
                // the old screen goes soft first, then fades away
                float blurAlpha = (float) Math.max(0, 1 - t * 1.25);
                float sharpAlpha = (float) Math.max(0, 1 - t * 4.5);
                g2.setComposite(AlphaComposite.SrcOver.derive(blurAlpha * blurAlpha));
                g2.drawImage(blur, 0, 0, getWidth(), getHeight(), null);
                g2.setComposite(AlphaComposite.SrcOver.derive(sharpAlpha));
                g2.drawImage(sharp, 0, 0, getWidth(), getHeight(), null);
                g2.dispose();
            }
        }
    }

    // ------------------------------------------------------------------
    // floating icon sidebar with a sliding highlight
    // ------------------------------------------------------------------

    private class IconNav extends JComponent {
        private static final int D = 46;
        private static final int GAP = 12;
        private static final int PAD = 13;
        private double hy = PAD + D / 2.0;     // highlight centre, animated
        private int hover = -1;

        IconNav() {
            setOpaque(false);
            setToolTipText("");
            addMouseMotionListener(new java.awt.event.MouseMotionAdapter() {
                @Override
                public void mouseMoved(MouseEvent e) {
                    int i = indexAt(e.getY());
                    if (i != hover) {
                        hover = i;
                        setCursor(i >= 0 ? Cursor.getPredefinedCursor(Cursor.HAND_CURSOR)
                                : Cursor.getDefaultCursor());
                        repaint();
                    }
                }
            });
            addMouseListener(new MouseAdapter() {
                @Override
                public void mouseExited(MouseEvent e) {
                    hover = -1;
                    repaint();
                }

                @Override
                public void mousePressed(MouseEvent e) {
                    int i = indexAt(e.getY());
                    if (i >= 0) {
                        select(i, true);
                    }
                }
            });
        }

        void relayout() {
            revalidate();
            repaint();
        }

        private double centerY(int index) {
            double y = PAD;
            for (int i = 0; i < index; i++) {
                y += D + GAP + (isLastScreen(i) ? 14 : 0);
            }
            return y + D / 2.0;
        }

        /** There is a thin divider between the screens and the action buttons. */
        private boolean isLastScreen(int i) {
            return items.get(i).action == null && i + 1 < items.size()
                    && items.get(i + 1).action != null;
        }

        private int indexAt(int y) {
            for (int i = 0; i < items.size(); i++) {
                if (Math.abs(y - centerY(i)) <= D / 2.0) {
                    return i;
                }
            }
            return -1;
        }

        void moveTo(int index) {
            double from = hy;
            double to = centerY(index);
            Fx.animate(340, p -> {
                hy = from + (to - from) * p;
                repaint();
            });
        }

        @Override
        public String getToolTipText(MouseEvent e) {
            int i = indexAt(e.getY());
            return i < 0 ? null : items.get(i).label;
        }

        @Override
        public Dimension getPreferredSize() {
            int n = items.size();
            int extra = 0;
            for (int i = 0; i < n; i++) {
                if (isLastScreen(i)) {
                    extra += 14;
                }
            }
            return new Dimension(D + 2 * 13, Math.max(D + 2 * PAD,
                    n * (D + GAP) - GAP + 2 * PAD + extra));
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            int w = getWidth();
            int h = getHeight();
            Shape body = Glass.shape(1, 1, w - 2, h - 2, w);
            Glass.shadow(g2, 1, 1, w - 2, h - 2, w);
            Glass.fill(this, g2, body, 0, null);
            Glass.edge(g2, body, 0);

            boolean dark = Theme.dark();
            // the glowing highlight
            double cx = w / 2.0;
            for (int i = 4; i >= 1; i--) {
                g2.setColor(dark ? new Color(127, 212, 255, 20) : new Color(106, 84, 214, 18));
                double r = D / 2.0 + i * 3;
                g2.fill(new Ellipse2D.Double(cx - r, hy - r, r * 2, r * 2));
            }
            g2.setColor(dark ? Color.WHITE : new Color(0x5b46d6));
            g2.fill(new Ellipse2D.Double(cx - D / 2.0, hy - D / 2.0, D, D));

            for (int i = 0; i < items.size(); i++) {
                double cy = centerY(i);
                if (isLastScreen(i)) {
                    g2.setColor(Theme.ink(60));
                    g2.fillRect(w / 2 - 15, (int) (cy + D / 2.0 + GAP / 2.0 + 2), 30, 1);
                }
                if (i == hover && i != selected) {
                    g2.setColor(Theme.ink(40));
                    g2.fill(new Ellipse2D.Double(cx - D / 2.0, cy - D / 2.0, D, D));
                }
                boolean on = Math.abs(cy - hy) < D / 2.0 && items.get(i).action == null;
                Color c = on ? (dark ? new Color(0x14183a) : Color.WHITE)
                        : (dark ? new Color(0xe8f0ff) : new Color(0x3a2f80));
                drawIcon(g2, items.get(i).icon, cx, cy, c);
            }
            g2.dispose();
        }
    }

    // ------------------------------------------------------------------
    // pill menu across the top with a sliding highlight
    // ------------------------------------------------------------------

    private class PillNav extends JComponent {
        private static final int H = 38;
        private static final int PAD = 8;
        private static final int GAP = 4;
        private double hx = PAD;
        private double hw = 90;
        private int hover = -1;

        PillNav() {
            setOpaque(false);
            addMouseMotionListener(new java.awt.event.MouseMotionAdapter() {
                @Override
                public void mouseMoved(MouseEvent e) {
                    int i = indexAt(e.getX());
                    if (i != hover) {
                        hover = i;
                        setCursor(i >= 0 ? Cursor.getPredefinedCursor(Cursor.HAND_CURSOR)
                                : Cursor.getDefaultCursor());
                        repaint();
                    }
                }
            });
            addMouseListener(new MouseAdapter() {
                @Override
                public void mouseExited(MouseEvent e) {
                    hover = -1;
                    repaint();
                }

                @Override
                public void mousePressed(MouseEvent e) {
                    int i = indexAt(e.getX());
                    if (i >= 0) {
                        select(i, true);
                    }
                }
            });
        }

        private final Font font = Fx.body(Font.BOLD, 15f);

        private List<Integer> pillIdx() {
            List<Integer> l = new ArrayList<>();
            for (int i = 0; i < items.size(); i++) {
                if (items.get(i).pill) {
                    l.add(i);
                }
            }
            return l;
        }

        private int textW(String s) {
            return getFontMetrics(font).stringWidth(s) + 44;
        }

        private double xOf(int itemIndex) {
            double x = PAD;
            for (int i : pillIdx()) {
                if (i == itemIndex) {
                    return x;
                }
                x += textW(items.get(i).label) + GAP;
            }
            return PAD;
        }

        private int indexAt(int px) {
            for (int i : pillIdx()) {
                double x = xOf(i);
                if (px >= x && px <= x + textW(items.get(i).label)) {
                    return i;
                }
            }
            return -1;
        }

        void relayout() {
            if (!items.isEmpty() && items.get(selected).pill) {
                hx = xOf(selected);
                hw = textW(items.get(selected).label);
            }
            revalidate();
            repaint();
        }

        void moveTo(int index) {
            if (!items.get(index).pill) {
                return;
            }
            double fx = hx;
            double fw = hw;
            double tx = xOf(index);
            double tw = textW(items.get(index).label);
            Fx.animate(340, p -> {
                hx = fx + (tx - fx) * p;
                hw = fw + (tw - fw) * p;
                repaint();
            });
        }

        @Override
        public Dimension getPreferredSize() {
            double w = PAD * 2 - GAP;
            for (int i : pillIdx()) {
                w += textW(items.get(i).label) + GAP;
            }
            return new Dimension((int) Math.max(120, w), H + 2 * PAD);
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            int w = getWidth();
            int h = getHeight();
            Shape body = Glass.shape(1, 1, w - 2, h - 2, h);
            Glass.shadow(g2, 1, 1, w - 2, h - 2, h);
            Glass.fill(this, g2, body, 0, null);
            Glass.edge(g2, body, 0);

            boolean dark = Theme.dark();
            if (items.get(selected).pill) {
                g2.setColor(dark ? new Color(255, 255, 255, 62) : new Color(91, 70, 214, 230));
                g2.fill(Glass.shape(hx, PAD, hw, H, H));
            }
            g2.setFont(font);
            FontMetrics fm = g2.getFontMetrics();
            for (int i : pillIdx()) {
                double x = xOf(i);
                int tw = textW(items.get(i).label);
                double overlap = Math.max(0, Math.min(x + tw, hx + hw) - Math.max(x, hx)) / tw;
                Color base = dark ? new Color(0xdfe8ff) : new Color(0x3a2f80);
                Color active = dark ? Color.WHITE : Color.WHITE;
                g2.setColor(Theme.mix(base, active, overlap));
                if (i == hover && overlap < 0.5) {
                    g2.setColor(dark ? Color.WHITE : new Color(0x5b46d6));
                }
                String label = items.get(i).label;
                g2.drawString(label, (float) (x + (tw - fm.stringWidth(label)) / 2.0),
                        (float) (PAD + (H + fm.getAscent() - fm.getDescent()) / 2.0));
            }
            g2.dispose();
        }
    }

    // ------------------------------------------------------------------
    // avatar and icons
    // ------------------------------------------------------------------

    private static class Avatar extends JComponent {
        private final String initial;

        Avatar(String username) {
            this.initial = username.isEmpty() ? "?" : username.substring(0, 1).toUpperCase();
            setToolTipText(username);
            setPreferredSize(new Dimension(50, 50));
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            int d = 44;
            int x = (getWidth() - d) / 2;
            int y = (getHeight() - d) / 2;
            g2.setColor(new Color(255, 255, 255, Theme.dark() ? 70 : 200));
            g2.fill(new Ellipse2D.Double(x - 3, y - 3, d + 6, d + 6));
            g2.setPaint(new GradientPaint(x, y, new Color(0xfbbf24), x + d, y + d,
                    new Color(0xf472b6)));
            g2.fill(new Ellipse2D.Double(x, y, d, d));
            g2.setFont(Fx.heading(Font.BOLD, 16f));
            g2.setColor(new Color(0x2a1030));
            FontMetrics fm = g2.getFontMetrics();
            g2.drawString(initial, x + (d - fm.stringWidth(initial)) / 2f,
                    y + (d + fm.getAscent() - fm.getDescent()) / 2f);
            g2.dispose();
        }
    }

    /** Simple line icons drawn with shapes, so they stay sharp at any size. */
    private static void drawIcon(Graphics2D g2, String name, double cx, double cy, Color c) {
        Graphics2D g = (Graphics2D) g2.create();
        g.translate(cx, cy);
        g.setColor(c);
        g.setStroke(new BasicStroke(2f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
        Path2D p = new Path2D.Double();
        switch (name) {
            case "home":
                p.moveTo(-9, 1);
                p.lineTo(0, -8);
                p.lineTo(9, 1);
                p.moveTo(-6.5, -1);
                p.lineTo(-6.5, 8);
                p.lineTo(6.5, 8);
                p.lineTo(6.5, -1);
                p.moveTo(-2.5, 8);
                p.lineTo(-2.5, 3);
                p.lineTo(2.5, 3);
                p.lineTo(2.5, 8);
                g.draw(p);
                break;
            case "browse":
                for (int i = 0; i < 2; i++) {
                    for (int j = 0; j < 2; j++) {
                        g.draw(Glass.shape(-9 + i * 10.5, -9 + j * 10.5, 7.5, 7.5, 3));
                    }
                }
                break;
            case "search":
                g.draw(new Ellipse2D.Double(-8, -8, 13, 13));
                g.drawLine(3, 3, 9, 9);
                break;
            case "chart":
                g.drawLine(-7, 8, -7, -1);
                g.drawLine(0, 8, 0, -8);
                g.drawLine(7, 8, 7, 2);
                break;
            case "star":
                for (int i = 0; i < 10; i++) {
                    double r = i % 2 == 0 ? 9.5 : 4.2;
                    double a = -Math.PI / 2 + i * Math.PI / 5;
                    if (i == 0) {
                        p.moveTo(r * Math.cos(a), r * Math.sin(a) + 0.6);
                    } else {
                        p.lineTo(r * Math.cos(a), r * Math.sin(a) + 0.6);
                    }
                }
                p.closePath();
                g.draw(p);
                break;
            case "book":
                p.moveTo(-7, -8);
                p.lineTo(4, -8);
                p.quadTo(8, -8, 8, -4);
                p.lineTo(8, 9);
                p.lineTo(-3, 9);
                p.quadTo(-7, 9, -7, 5);
                p.closePath();
                p.moveTo(-7, 5);
                p.quadTo(-7, 1, -3, 1);
                p.lineTo(8, 1);
                g.draw(p);
                break;
            case "logout":
                p.moveTo(-1, -8);
                p.lineTo(-8, -8);
                p.lineTo(-8, 8);
                p.lineTo(-1, 8);
                p.moveTo(2, -4);
                p.lineTo(7, 0);
                p.lineTo(2, 4);
                p.moveTo(7, 0);
                p.lineTo(-3, 0);
                g.draw(p);
                break;
            default:
                g.draw(new Ellipse2D.Double(-7, -7, 14, 14));
        }
        g.dispose();
    }
}
