#!/bin/bash
# Desktop app: turns the icon-only sidebar into a wide sidebar with icons and names.
# Run it from the main folder (the one with SearchITWindow.java).
set -e
cd "$(dirname "$0")"
[ -f AppShell.java ] && [ -f SearchITWindow.java ] || { echo "Run this in the main folder"; exit 1; }

python3 - <<'PY'
s = open('AppShell.java').read()
if 'LabelNav' in s:
    print('AppShell.java already has the wide sidebar - nothing to do.')
    raise SystemExit

a = s.index('    private class IconNav extends JComponent {')
b = s.index('    // ------------------------------------------------------------------\n    // pill menu across the top')
new = '''    private class IconNav extends JComponent {
        private static final int W = 224;       // sidebar width
        private static final int ROW = 44;      // height of one item
        private static final int GAP = 6;
        private static final int PAD = 14;
        private static final int DIV = 16;      // extra room for the divider
        private double hy = PAD + ROW / 2.0;     // highlight centre, animated
        private int hover = -1;

        IconNav() {
            setOpaque(false);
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
                y += ROW + GAP + (isLastScreen(i) ? DIV : 0);
            }
            return y + ROW / 2.0;
        }

        /** There is a thin divider between the screens and the action buttons. */
        private boolean isLastScreen(int i) {
            return items.get(i).action == null && i + 1 < items.size()
                    && items.get(i + 1).action != null;
        }

        private int indexAt(int y) {
            for (int i = 0; i < items.size(); i++) {
                if (Math.abs(y - centerY(i)) <= ROW / 2.0) {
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

        private int itemsHeight() {
            int n = items.size();
            int extra = 0;
            for (int i = 0; i < n; i++) {
                if (isLastScreen(i)) {
                    extra += DIV;
                }
            }
            return n * (ROW + GAP) - GAP + 2 * PAD + extra;
        }

        @Override
        public Dimension getPreferredSize() {
            return new Dimension(W, itemsHeight() + 40);
        }

        @Override
        public Dimension getMinimumSize() {
            return new Dimension(W, itemsHeight());
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            Glass.sharp(g2);
            int w = getWidth();
            int h = getHeight();
            Shape body = Glass.shape(1, 1, w - 2, h - 2, 30);
            Glass.shadow(g2, 1, 1, w - 2, h - 2, 30);
            Glass.fill(this, g2, body, 0, null);
            Glass.edge(g2, body, 0);

            boolean dark = Theme.dark();
            Color on1 = dark ? new Color(0x2a9dff) : new Color(0x7b5cf0);
            Color on2 = dark ? new Color(0x1260e6) : new Color(0x4a3bc8);
            int bx = PAD;
            int bw = w - 2 * PAD;

            // the highlight bar that slides between items
            for (int i = 3; i >= 1; i--) {
                g2.setColor(new Color(on1.getRed(), on1.getGreen(), on1.getBlue(), 16));
                g2.fill(new RoundRectangle2D.Double(bx - i * 2, hy - ROW / 2.0 - i * 2,
                        bw + i * 4, ROW + i * 4, 18 + i * 3, 18 + i * 3));
            }
            g2.setPaint(new GradientPaint(bx, 0, on1, bx + bw, 0, on2));
            g2.fill(new RoundRectangle2D.Double(bx, hy - ROW / 2.0, bw, ROW, 18, 18));

            Font labelFont = Fx.heading(Font.BOLD, 15f);
            g2.setFont(labelFont);
            FontMetrics fm = g2.getFontMetrics();
            for (int i = 0; i < items.size(); i++) {
                double cy = centerY(i);
                if (isLastScreen(i)) {
                    g2.setColor(Theme.ink(50));
                    g2.fillRect(bx + 8, (int) (cy + ROW / 2.0 + GAP / 2.0 + DIV / 2.0 - 1),
                            bw - 16, 1);
                }
                boolean sel = Math.abs(cy - hy) < ROW / 2.0 && items.get(i).action == null;
                if (i == hover && !sel) {
                    g2.setColor(Theme.ink(34));
                    g2.fill(new RoundRectangle2D.Double(bx, cy - ROW / 2.0, bw, ROW, 18, 18));
                }
                Color c = sel ? Color.WHITE
                        : (dark ? new Color(0xe8f0ff) : new Color(0x3a2f80));
                drawIcon(g2, items.get(i).icon, bx + 28, cy, c);
                g2.setColor(c);
                g2.setFont(labelFont);
                g2.drawString(items.get(i).label, bx + 56,
                        (int) (cy + (fm.getAscent() - fm.getDescent()) / 2.0));
            }

            // footer: the version, and a quote when there is room
            int top = itemsHeight();
            if (h >= top + 150) {
                int qh = 74;
                int qy = h - 52 - qh;
                g2.setColor(Theme.ink(24));
                g2.fill(new RoundRectangle2D.Double(bx, qy, bw, qh, 18, 18));
                g2.setColor(Theme.ink(60));
                g2.draw(new RoundRectangle2D.Double(bx, qy, bw, qh, 18, 18));
                g2.setFont(Fx.heading(Font.ITALIC, 14f));
                g2.setColor(dark ? new Color(0xe8f0ff) : new Color(0x3a2f80));
                String[] lines = {"\\u201cKnowledge is the key", "to a smarter future.\\u201d"};
                FontMetrics qm = g2.getFontMetrics();
                for (int k = 0; k < lines.length; k++) {
                    g2.drawString(lines[k], bx + (bw - qm.stringWidth(lines[k])) / 2,
                            qy + 32 + k * 20);
                }
            }
            if (h >= top + 30) {
                g2.setFont(Fx.heading(Font.PLAIN, 11f));
                g2.setColor(Theme.ink(150));
                g2.fill(new Ellipse2D.Double(bx + 8, h - 33, 8, 8));
                g2.drawString("SEARCH IT v1.0.0", bx + 24, h - 25);
            }
            g2.dispose();
        }
    }

    // marker so this script can tell it has already run
    private static final String LabelNav = "wide";

'''
s = s[:a] + new + s[b:]
if 'java.awt.geom.RoundRectangle2D;' not in s:
    s = s.replace('import java.awt.geom.Path2D;', 'import java.awt.geom.Path2D;\nimport java.awt.geom.RoundRectangle2D;')

# the sidebar now stretches to the window height and gets a bit more room
old = '''        sc.anchor = GridBagConstraints.NORTH;
        sc.insets = new Insets(26, 22, 0, 0);
        sideWrap.add(iconNav, sc);
        sc.gridy = 1;
        sc.weighty = 1;
        sc.insets = new Insets(0, 0, 0, 0);
        sideWrap.add(Box.createGlue(), sc);'''
new2 = '''        sc.fill = GridBagConstraints.BOTH;
        sc.weighty = 1;
        sc.insets = new Insets(22, 22, 22, 0);
        sideWrap.add(iconNav, sc);'''
assert old in s
s = s.replace(old, new2)
open('AppShell.java', 'w').write(s)
print('AppShell.java updated.')
PY
