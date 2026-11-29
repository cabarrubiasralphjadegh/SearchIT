package org.example;

import java.awt.*;
import java.awt.geom.Ellipse2D;
import java.awt.geom.Point2D;
import java.awt.image.BufferedImage;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.function.BooleanSupplier;
import javax.swing.JPanel;

/**
 * The scene behind the whole app: a dusk city in Dark mode, a soft lavender sky in
 * Light mode. It is drawn once at the screen's true pixel size, so it stays sharp.
 * It also keeps a blurred copy that glass cards use to look frosted.
 */
public class Backdrop extends JPanel {

    // Time between glow/twinkle frames in milliseconds. Raise it if the app feels laggy.
    private static final int FRAME_MS = 100;

    private final javax.swing.Timer timer;
    private final long t0 = System.currentTimeMillis();
    private BooleanSupplier active = () -> true;

    private BufferedImage scene;
    private BufferedImage frost;          // small, blurred copy used by glass cards
    private int sceneW;
    private int sceneH;
    private double sceneScale;
    private Theme.Mode sceneMode;
    private final List<float[]> lights = new ArrayList<>();   // x, y, w, h, phase
    private boolean motion = true;

    public Backdrop(LayoutManager layout) {
        super(layout);
        setOpaque(true);
        timer = new javax.swing.Timer(FRAME_MS, e -> tick());
        timer.start();
    }

    /** The animation only runs while this returns true. */
    public void setActiveWhen(BooleanSupplier supplier) {
        this.active = supplier;
    }

    /** Turns the gentle glow and twinkle on or off ("Reduce motion"). */
    public void setMotion(boolean on) {
        this.motion = on;
        repaint();
    }

    /** The blurred copy of the scene, or null before the first paint. */
    public BufferedImage frost() {
        return frost;
    }

    private void tick() {
        if (!motion || !isShowing() || !active.getAsBoolean()) {
            return;
        }
        repaint();
    }

    @Override
    public void removeNotify() {
        timer.stop();
        super.removeNotify();
    }

    @Override
    protected void paintComponent(Graphics g) {
        int w = getWidth();
        int h = getHeight();
        if (w <= 0 || h <= 0) {
            return;
        }
        Graphics2D g2 = (Graphics2D) g.create();
        double s = Math.max(1.0, g2.getTransform().getScaleX());
        if (scene == null || sceneW != w || sceneH != h || sceneScale != s
                || sceneMode != Theme.mode()) {
            build(w, h, s);
        }
        g2.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        g2.drawImage(scene, 0, 0, w, h, null);

        if (motion) {
            g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            double t = (System.currentTimeMillis() - t0) / 1000.0;
            drawLiving(g2, w, h, t);
        }
        g2.dispose();
    }

    /** The slow, gentle parts: the sun breathes and a few windows twinkle. */
    private void drawLiving(Graphics2D g2, int w, int h, double t) {
        if (Theme.dark()) {
            double breathe = 0.5 + 0.5 * Math.sin(t * 0.6);
            float r = (float) (h * (0.34 + 0.04 * breathe));
            Point2D c = new Point2D.Double(w * 0.71, h * 0.68);
            g2.setPaint(new RadialGradientPaint(c, r, new float[]{0f, 1f},
                    new Color[]{new Color(255, 214, 150, (int) (46 + 30 * breathe)),
                        new Color(255, 160, 110, 0)}));
            g2.fill(new Ellipse2D.Double(c.getX() - r, c.getY() - r, r * 2, r * 2));
            for (float[] L : lights) {
                double p = 0.5 + 0.5 * Math.sin(t * 1.3 + L[4]);
                int a = (int) (p * p * 150);
                if (a > 6) {
                    g2.setColor(new Color(255, 232, 170, a));
                    g2.fillRect(Math.round(L[0]), Math.round(L[1]),
                            Math.round(L[2]), Math.round(L[3]));
                }
            }
        } else {
            double breathe = 0.5 + 0.5 * Math.sin(t * 0.5);
            float r = (float) (h * (0.40 + 0.03 * breathe));
            Point2D c = new Point2D.Double(w * 0.78, h * 0.20);
            g2.setPaint(new RadialGradientPaint(c, r, new float[]{0f, 1f},
                    new Color[]{new Color(255, 255, 255, (int) (50 + 30 * breathe)),
                        new Color(255, 255, 255, 0)}));
            g2.fill(new Ellipse2D.Double(c.getX() - r, c.getY() - r, r * 2, r * 2));
        }
    }

    // ------------------------------------------------------------------
    // the scene itself (drawn once per size / mode)
    // ------------------------------------------------------------------

    private void build(int w, int h, double s) {
        sceneW = w;
        sceneH = h;
        sceneScale = s;
        sceneMode = Theme.mode();
        lights.clear();

        BufferedImage img = new BufferedImage((int) Math.ceil(w * s), (int) Math.ceil(h * s),
                BufferedImage.TYPE_INT_RGB);
        Graphics2D g2 = img.createGraphics();
        g2.scale(s, s);
        g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g2.setRenderingHint(RenderingHints.KEY_STROKE_CONTROL, RenderingHints.VALUE_STROKE_PURE);
        if (Theme.dark()) {
            drawDusk(g2, w, h);
        } else {
            drawLavender(g2, w, h);
        }
        g2.dispose();
        scene = img;
        frost = blurSmall(img);
    }

    private void drawDusk(Graphics2D g2, int w, int h) {
        float[] stops = {0f, 0.35f, 0.62f, 0.8f, 1f};
        g2.setPaint(new LinearGradientPaint(0, 0, 0, h, stops, new Color[]{
            new Color(0x1b1646), new Color(0x5b3b8c), new Color(0xd4607e),
            new Color(0xf59a6b), new Color(0xfcd29a)}));
        g2.fillRect(0, 0, w, h);

        // sun glow
        Point2D sun = new Point2D.Double(w * 0.71, h * 0.68);
        float sr = h * 0.38f;
        g2.setPaint(new RadialGradientPaint(sun, sr, new float[]{0f, 0.25f, 1f}, new Color[]{
            new Color(0xfff3c8), new Color(255, 208, 138, 230), new Color(255, 138, 106, 0)}));
        g2.fill(new Ellipse2D.Double(sun.getX() - sr, sun.getY() - sr, sr * 2, sr * 2));

        // stars in the upper sky
        Random r = new Random(5);
        for (int i = 0; i < 70; i++) {
            double sx = r.nextDouble() * w;
            double sy = r.nextDouble() * h * 0.38;
            double rad = 0.6 + r.nextDouble() * 1.1;
            g2.setColor(new Color(255, 255, 255, 90 + r.nextInt(130)));
            g2.fill(new Ellipse2D.Double(sx, sy, rad * 2, rad * 2));
        }

        // far mountains
        g2.setColor(new Color(0x6b4a8e));
        int[] mx = new int[14];
        int[] my = new int[14];
        Random mr = new Random(9);
        for (int i = 0; i < 12; i++) {
            mx[i] = (int) (w * i / 11.0);
            my[i] = (int) (h * (0.70 + 0.08 * mr.nextDouble()));
        }
        mx[12] = w;
        my[12] = h;
        mx[13] = 0;
        my[13] = h;
        g2.setComposite(AlphaComposite.SrcOver.derive(0.55f));
        g2.fillPolygon(mx, my, 14);
        g2.setComposite(AlphaComposite.SrcOver);

        // three layers of buildings, far to near
        skyline(g2, w, h, 0.58, 0.16, new Color(0x3a2f66), new Color(0x151236), 0.55, false, 21);
        skyline(g2, w, h, 0.66, 0.15, new Color(0x241d52), new Color(0x0c0b26), 0.50, true, 33);
        skyline(g2, w, h, 0.78, 0.12, new Color(0x15123a), new Color(0x06061a), 0.38, false, 47);

        // ground and foreground
        g2.setColor(new Color(10, 10, 34));
        g2.fillRect(0, (int) (h * 0.93), w, h);
        g2.setColor(new Color(11, 15, 36));
        g2.fill(new Ellipse2D.Double(-w * 0.05, h * 0.93, w * 0.14, h * 0.12));
        g2.fill(new Ellipse2D.Double(w * 0.92, h * 0.94, w * 0.16, h * 0.14));
    }

    /** One row of buildings with lit windows. Crisp edges, no blur. */
    private void skyline(Graphics2D g2, int w, int h, double topFrac, double varFrac,
                         Color top, Color bottom, double litChance, boolean cyan, long seed) {
        Random r = new Random(seed);
        double u = h / 950.0;
        int x = (int) (-30 * u);
        while (x < w) {
            int bw = (int) ((90 + r.nextInt(80)) * u);
            int bt = (int) (h * (topFrac + varFrac * r.nextDouble()));
            g2.setPaint(new GradientPaint(0, bt, top, 0, h, bottom));
            g2.fillRect(x, bt, bw, h - bt);
            // windows
            int cw = Math.max(8, (int) (22 * u));
            int ch = Math.max(10, (int) (26 * u));
            for (int wy = bt + ch / 2; wy < h * 0.92; wy += ch) {
                for (int wx = x + cw / 2; wx + cw < x + bw; wx += cw) {
                    if (r.nextDouble() < litChance * 0.55) {
                        boolean cool = cyan && r.nextDouble() < 0.45;
                        g2.setColor(cool ? new Color(159, 224, 255, 175) : new Color(255, 216, 155, 215));
                        int ww = Math.max(4, cw * 2 / 5);
                        int wh = Math.max(6, ch / 2);
                        g2.fillRect(wx, wy, ww, wh);
                        if (!cool && lights.size() < 70 && r.nextDouble() < 0.06) {
                            lights.add(new float[]{wx, wy, ww, wh, (float) (r.nextDouble() * 6.28)});
                        }
                    }
                }
            }
            x += bw + (int) (r.nextInt(14) * u);
        }
    }

    private void drawLavender(Graphics2D g2, int w, int h) {
        g2.setPaint(new GradientPaint(0, 0, new Color(0xf5f0ff), w, h, new Color(0xe6d8fb)));
        g2.fillRect(0, 0, w, h);
        orb(g2, w * 0.15, h * 0.20, h * 0.55f, new Color(0xc4b5fd), 150);
        orb(g2, w * 0.85, h * 0.18, h * 0.60f, new Color(0xfbcfe8), 160);
        orb(g2, w * 0.70, h * 0.95, h * 0.55f, new Color(0xa5f3fc), 120);
        orb(g2, w * 0.20, h * 0.95, h * 0.45f, new Color(0xfde68a), 90);

        // a pale skyline, like a soft memory of the city
        skyline(g2, w, h, 0.72, 0.14, new Color(0xd9ccf5), new Color(0xcdbdf0), 0.0, false, 61);
        skyline(g2, w, h, 0.82, 0.10, new Color(0xcab9f0), new Color(0xbfa9ea), 0.0, false, 71);
        g2.setPaint(new GradientPaint(0, h * 0.9f, new Color(0xe6d8fb, true), 0, h,
                new Color(0xb9a3ea)));
        g2.fillRect(0, (int) (h * 0.9), w, h);
    }

    private static void orb(Graphics2D g2, double cx, double cy, float radius, Color c, int alpha) {
        g2.setPaint(new RadialGradientPaint(new Point2D.Double(cx, cy), radius,
                new float[]{0f, 1f}, new Color[]{
                    new Color(c.getRed(), c.getGreen(), c.getBlue(), alpha),
                    new Color(c.getRed(), c.getGreen(), c.getBlue(), 0)}));
        g2.fill(new Ellipse2D.Double(cx - radius, cy - radius, radius * 2, radius * 2));
    }

    // ------------------------------------------------------------------
    // frosted-glass blur: shrink, blur a few times, then glass cards stretch it back
    // ------------------------------------------------------------------

    private static BufferedImage blurSmall(BufferedImage src) {
        int sw = Math.max(2, src.getWidth() / 8);
        int sh = Math.max(2, src.getHeight() / 8);
        BufferedImage small = new BufferedImage(sw, sh, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = small.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        BufferedImage step = src;
        while (step.getWidth() / 2 > sw) {          // halve repeatedly so it averages, not skips
            BufferedImage half = new BufferedImage(step.getWidth() / 2, step.getHeight() / 2,
                    BufferedImage.TYPE_INT_RGB);
            Graphics2D hg = half.createGraphics();
            hg.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                    RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            hg.drawImage(step, 0, 0, half.getWidth(), half.getHeight(), null);
            hg.dispose();
            step = half;
        }
        g.drawImage(step, 0, 0, sw, sh, null);
        g.dispose();

        int[] px = small.getRGB(0, 0, sw, sh, null, 0, sw);
        for (int i = 0; i < 3; i++) {
            px = boxBlur(px, sw, sh, 3, true);
            px = boxBlur(px, sw, sh, 3, false);
        }
        small.setRGB(0, 0, sw, sh, px, 0, sw);
        return small;
    }

    private static int[] boxBlur(int[] in, int w, int h, int radius, boolean horizontal) {
        int[] out = new int[in.length];
        int outer = horizontal ? h : w;
        int len = horizontal ? w : h;
        for (int o = 0; o < outer; o++) {
            for (int i = 0; i < len; i++) {
                int r = 0;
                int gr = 0;
                int b = 0;
                int n = 0;
                for (int k = -radius; k <= radius; k++) {
                    int j = Math.max(0, Math.min(len - 1, i + k));
                    int p = horizontal ? in[o * w + j] : in[j * w + o];
                    r += (p >> 16) & 255;
                    gr += (p >> 8) & 255;
                    b += p & 255;
                    n++;
                }
                int v = ((r / n) << 16) | ((gr / n) << 8) | (b / n);
                if (horizontal) {
                    out[o * w + i] = v;
                } else {
                    out[i * w + o] = v;
                }
            }
        }
        return out;
    }
}
