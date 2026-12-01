package org.example;

import java.awt.*;
import java.util.function.Consumer;
import javax.swing.*;
import javax.swing.plaf.basic.BasicScrollBarUI;

/** Gives scroll panes the minimalist look: see-through, with a thin rounded scroll bar. */
public final class Scroll {

    private Scroll() {
    }

    /** Styles this scroll pane and every scroll pane inside the given component. */
    public static void styleAll(Component c) {
        if (c instanceof JScrollPane) {
            slim((JScrollPane) c);
        }
        if (c instanceof Container) {
            for (Component k : ((Container) c).getComponents()) {
                styleAll(k);
            }
        }
    }

    public static JScrollPane slim(JScrollPane sp) {
        sp.setOpaque(false);
        sp.getViewport().setOpaque(false);
        sp.setBorder(null);
        sp.getVerticalScrollBar().setUnitIncrement(16);
        sp.getVerticalScrollBar().setPreferredSize(new Dimension(10, 0));
        sp.getVerticalScrollBar().setOpaque(false);
        sp.setHorizontalScrollBarPolicy(ScrollPaneConstants.HORIZONTAL_SCROLLBAR_NEVER);
        sp.getVerticalScrollBar().setUI(new BasicScrollBarUI() {
            @Override
            protected void configureScrollBarColors() {
                thumbColor = Theme.ink(70);
                trackColor = new Color(0, 0, 0, 0);
            }

            @Override
            protected JButton createDecreaseButton(int o) {
                return zero();
            }

            @Override
            protected JButton createIncreaseButton(int o) {
                return zero();
            }

            private JButton zero() {
                JButton b = new JButton();
                b.setPreferredSize(new Dimension(0, 0));
                return b;
            }

            @Override
            protected void paintTrack(Graphics g, JComponent c, Rectangle r) {
                // no track
            }

            @Override
            protected void paintThumb(Graphics g, JComponent c, Rectangle r) {
                if (r.isEmpty()) {
                    return;
                }
                Graphics2D g2 = (Graphics2D) g.create();
                Glass.sharp(g2);
                g2.setColor(Theme.ink(80));
                g2.fillRoundRect(r.x + 2, r.y + 2, r.width - 4, r.height - 4, 8, 8);
                g2.dispose();
            }
        });
        return sp;
    }
}
