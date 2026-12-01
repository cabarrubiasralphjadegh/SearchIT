package org.example;

import java.awt.*;
import java.awt.geom.Rectangle2D;
import java.awt.geom.RoundRectangle2D;
import java.awt.image.BufferedImage;
import javax.swing.SwingUtilities;

/** Draws the frosted-glass look shared by cards, the sidebar and the pill menu. */
public final class Glass {

    private Glass() {
    }

    /** When false, glass cards are plain tinted glass without the blurred scene. */
    public static boolean blur = true;

    public static void sharp(Graphics2D g2) {
        g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g2.setRenderingHint(RenderingHints.KEY_STROKE_CONTROL, RenderingHints.VALUE_STROKE_PURE);
        g2.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING,
                RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
        g2.setRenderingHint(RenderingHints.KEY_FRACTIONALMETRICS,
                RenderingHints.VALUE_FRACTIONALMETRICS_ON);
    }

    public static RoundRectangle2D shape(double x, double y, double w, double h, double arc) {
        return new RoundRectangle2D.Double(x, y, w, h, arc, arc);
    }

    /** Soft shadow under a glass shape. */
    public static void shadow(Graphics2D g2, double x, double y, double w, double h, int arc) {
        for (int i = 6; i >= 2; i -= 2) {
            g2.setColor(Theme.dark() ? new Color(0, 0, 0, 22) : new Color(70, 50, 140, 14));
            g2.fillRoundRect((int) (x - i + 1), (int) (y + 6 - i / 2.0), (int) (w + 2 * i - 2),
                    (int) (h + 2 * i - 2), arc + i, arc + i);
        }
    }

    /** The glass itself: the blurred scene behind the shape, then a light tint. */
    public static void fill(java.awt.Component c, Graphics2D g2, Shape shape, double lift,
                            Color glow) {
        Rectangle2D b = shape.getBounds2D();
        Backdrop bd = (Backdrop) SwingUtilities.getAncestorOfClass(Backdrop.class, c);
        BufferedImage frost = bd == null || !blur ? null : bd.frost();
        if (frost != null) {
            Point p = SwingUtilities.convertPoint(c, 0, 0, bd);
            Graphics2D fg = (Graphics2D) g2.create();
            fg.clip(shape);
            fg.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                    RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            // draw only the part of the blurred scene that lies behind this shape
            double kx = frost.getWidth() / (double) bd.getWidth();
            double ky = frost.getHeight() / (double) bd.getHeight();
            int dx1 = (int) Math.floor(b.getX());
            int dy1 = (int) Math.floor(b.getY());
            int dx2 = (int) Math.ceil(b.getMaxX());
            int dy2 = (int) Math.ceil(b.getMaxY());
            int sx1 = (int) Math.floor((dx1 + p.x) * kx);
            int sy1 = (int) Math.floor((dy1 + p.y) * ky);
            int sx2 = (int) Math.ceil((dx2 + p.x) * kx);
            int sy2 = (int) Math.ceil((dy2 + p.y) * ky);
            fg.drawImage(frost, dx1, dy1, dx2, dy2, sx1, sy1, sx2, sy2, null);
            fg.dispose();
        }
        boolean dark = Theme.dark();
        int top = dark ? 46 + (int) (16 * lift) : 150 + (int) (30 * lift);
        int bot = dark ? 14 : 96;
        g2.setPaint(new GradientPaint((float) b.getX(), (float) b.getY(),
                new Color(255, 255, 255, top), (float) b.getMaxX(), (float) b.getMaxY(),
                new Color(255, 255, 255, bot)));
        g2.fill(shape);
        if (glow != null) {
            g2.setPaint(new GradientPaint((float) b.getX(), (float) b.getMaxY(),
                    new Color(glow.getRed(), glow.getGreen(), glow.getBlue(), dark ? 30 : 26),
                    (float) b.getCenterX(), (float) b.getCenterY(),
                    new Color(glow.getRed(), glow.getGreen(), glow.getBlue(), 0)));
            g2.fill(shape);
        }
    }

    /** Bright edge along the top, faint at the bottom. */
    public static void edge(Graphics2D g2, Shape shape, double lift) {
        Rectangle2D b = shape.getBounds2D();
        g2.setStroke(new BasicStroke(1.3f));
        g2.setPaint(new GradientPaint(0, (float) b.getY(),
                new Color(255, 255, 255, (Theme.dark() ? 130 : 230) + (int) (25 * lift)),
                0, (float) b.getMaxY(), new Color(255, 255, 255, Theme.dark() ? 36 : 90)));
        g2.draw(shape);
    }
}
