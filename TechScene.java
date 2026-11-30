package org.example;

import java.awt.*;
import java.awt.geom.Ellipse2D;
import java.awt.geom.Path2D;
import java.awt.geom.Point2D;
import java.awt.geom.RoundRectangle2D;
import java.awt.image.BufferedImage;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

/**
 * The IT scene used behind the whole app and the login: a circuit board with glowing
 * traces, chips, network nodes and faint code, with small data packets racing along the
 * traces. It is drawn once at the screen's true pixel size so it stays sharp, and it keeps
 * a blurred copy that glass cards use to look frosted.
 */
public class TechScene {

    private BufferedImage img;
    private BufferedImage frost;
    private int sw;
    private int sh;
    private double sscale;
    private Theme.Mode smode;

    private final List<double[][]> traces = new ArrayList<>();
    private final List<double[]> lengths = new ArrayList<>();
    private final List<float[]> packets = new ArrayList<>();   // trace index, speed, phase, hue

    private static final String[] TOKENS = {
        "01", "10", "{ }", "</>", "0xFF", "SELECT *", "GET /", "ping", "sudo", "git push",
        "class", "int x;", "DNS", "TCP/IP", "SQL", "HTTP", "if (ok)", "1011", "main()",
        "SSH", "JSON", "API", "404", "0x1F", "for(;;)", "null"
    };

    /** The blurred copy for frosted glass, or null before the first paint. */
    public BufferedImage frost() {
        return frost;
    }

    /** Draws the scene. dim is 1 for full brightness, less to darken it. */
    public void paint(Graphics2D g2, int w, int h, double t, boolean motion, double dim) {
        double s = Math.max(1.0, g2.getTransform().getScaleX());
        if (img == null || sw != w || sh != h || sscale != s || smode != Theme.mode()) {
            build(w, h, s);
        }
        Object old = g2.getRenderingHint(RenderingHints.KEY_INTERPOLATION);
        g2.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        g2.drawImage(img, 0, 0, w, h, null);
        if (old != null) {
            g2.setRenderingHint(RenderingHints.KEY_INTERPOLATION, old);
        }
        if (motion) {
            g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            drawPackets(g2, t);
        }
        if (dim < 0.999) {
            g2.setColor(new Color(3, 6, 18, (int) Math.round(255 * (1 - dim))));
            g2.fillRect(0, 0, w, h);
        }
    }

    // ------------------------------------------------------------------

    private void build(int w, int h, double s) {
        sw = w;
        sh = h;
        sscale = s;
        smode = Theme.mode();
        boolean dark = Theme.dark();

        BufferedImage out = new BufferedImage((int) Math.ceil(w * s), (int) Math.ceil(h * s),
                BufferedImage.TYPE_INT_RGB);
        Graphics2D g2 = out.createGraphics();
        g2.scale(s, s);
        g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g2.setRenderingHint(RenderingHints.KEY_STROKE_CONTROL, RenderingHints.VALUE_STROKE_PURE);
        g2.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING,
                RenderingHints.VALUE_TEXT_ANTIALIAS_ON);

        // base colour
        if (dark) {
            g2.setPaint(new LinearGradientPaint(0, 0, w * 0.6f, h,
                    new float[]{0f, 0.6f, 1f},
                    new Color[]{new Color(0x070a14), new Color(0x0b1020), new Color(0x0e1226)}));
        } else {
            g2.setPaint(new GradientPaint(0, 0, new Color(0xf7f8fc), w, h, new Color(0xe9ecf6)));
        }
        g2.fillRect(0, 0, w, h);

        // big soft colour blobs, so frosted glass has colour to show through
        orb(g2, w * 0.12, h * 0.18, h * 0.62f, dark ? new Color(0x1fb6ff) : new Color(0xb8c4ff), dark ? 46 : 70);
        orb(g2, w * 0.88, h * 0.22, h * 0.66f, dark ? new Color(0x8b5cf6) : new Color(0xd9c8ff), dark ? 40 : 60);
        orb(g2, w * 0.70, h * 1.0, h * 0.62f, dark ? new Color(0x14d8b4) : new Color(0xbfeaf5), dark ? 14 : 40);
        orb(g2, w * 0.18, h * 0.98, h * 0.50f, dark ? new Color(0x6366f1) : new Color(0xe4e0ff), dark ? 18 : 40);

        Color line = dark ? new Color(70, 200, 255) : new Color(112, 84, 214);
        Color line2 = dark ? new Color(170, 130, 255) : new Color(150, 90, 200);
        int cell = Math.max(34, (int) Math.round(h / 22.0));

        // faint grid of dots
        g2.setColor(dark ? new Color(120, 190, 255, 16) : new Color(60, 70, 140, 20));
        for (int gx = 0; gx < w + cell; gx += cell) {
            for (int gy = 0; gy < h + cell; gy += cell) {
                g2.fill(new Ellipse2D.Double(gx - 1, gy - 1, 2, 2));
            }
        }

        // circuit traces
        makeTraces(w, h, cell);
        for (int i = 0; i < traces.size(); i++) {
            double[][] p = traces.get(i);
            Color c = (i % 3 == 0) ? line2 : line;
            Path2D path = new Path2D.Double();
            for (int k = 0; k < p.length; k++) {
                if (k == 0) {
                    path.moveTo(p[k][0], p[k][1]);
                } else {
                    path.lineTo(p[k][0], p[k][1]);
                }
            }
            g2.setStroke(new BasicStroke(6f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
            g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 6 : 6));
            g2.draw(path);
            g2.setStroke(new BasicStroke(1.4f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
            g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 46 : 52));
            g2.draw(path);
            // end nodes
            for (int k : new int[]{0, p.length - 1}) {
                double x = p[k][0];
                double y = p[k][1];
                g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 110 : 110));
                g2.setStroke(new BasicStroke(1.6f));
                g2.draw(new Ellipse2D.Double(x - 4.5, y - 4.5, 9, 9));
                g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 70 : 60));
                g2.fill(new Ellipse2D.Double(x - 2, y - 2, 4, 4));
            }
        }

        // chips
        Random r = new Random(33);
        String[] names = {"CPU", "RAM", "NET", "DB", "GPU"};
        for (int i = 0; i < 0; i++) {
            double size = cell * (2.6 + r.nextDouble() * 1.2);
            double x = (0.08 + 0.84 * ((i * 0.37 + 0.11) % 1.0)) * w;
            double y = (0.12 + 0.76 * ((i * 0.61 + 0.23) % 1.0)) * h;
            chip(g2, x, y, size, names[i], dark);
        }

        // faint code and data
        Random cr = new Random(91);
        Font mono = new Font(Font.MONOSPACED, Font.BOLD, 12);
        for (int i = 0; i < 0; i++) {
            String tok = TOKENS[cr.nextInt(TOKENS.length)];
            float size = 11 + cr.nextInt(8);
            g2.setFont(mono.deriveFont(size));
            g2.setColor(dark ? new Color(150, 210, 255, 28 + cr.nextInt(24))
                    : new Color(90, 60, 170, 32 + cr.nextInt(26)));
            g2.drawString(tok, (float) (cr.nextDouble() * w), (float) (cr.nextDouble() * h));
        }

        // soft vignette so the edges settle
        g2.setPaint(new RadialGradientPaint(new Point2D.Double(w / 2.0, h / 2.0),
                (float) (Math.max(w, h) * 0.78), new float[]{0.55f, 1f},
                new Color[]{new Color(0, 0, 0, 0), dark ? new Color(2, 3, 14, 150)
                        : new Color(120, 90, 190, 46)}));
        g2.fillRect(0, 0, w, h);

        g2.dispose();
        img = out;
        frost = blurSmall(out);
    }

    private void makeTraces(int w, int h, int cell) {
        traces.clear();
        lengths.clear();
        packets.clear();
        Random r = new Random(7);
        int[][] dirs = {{1, 0}, {1, 1}, {0, 1}, {-1, 1}, {-1, 0}, {-1, -1}, {0, -1}, {1, -1}};
        int cols = w / cell + 1;
        int rows = h / cell + 1;
        for (int i = 0; i < 14; i++) {
            List<double[]> pts = new ArrayList<>();
            double x = r.nextInt(cols) * (double) cell;
            double y = r.nextInt(rows) * (double) cell;
            pts.add(new double[]{x, y});
            int d = r.nextInt(8);
            int segs = 3 + r.nextInt(4);
            for (int sgi = 0; sgi < segs; sgi++) {
                int steps = 2 + r.nextInt(5);
                double len = steps * (double) cell * (d % 2 == 1 ? 0.7071 : 1.0);
                x += dirs[d][0] * len;
                y += dirs[d][1] * len;
                pts.add(new double[]{x, y});
                int turn = new int[]{-1, 1, -1, 1, -2, 2}[r.nextInt(6)];
                d = (d + turn + 8) % 8;
            }
            double[][] arr = pts.toArray(new double[0][]);
            traces.add(arr);
            double total = 0;
            double[] cum = new double[arr.length];
            for (int k = 1; k < arr.length; k++) {
                total += Math.hypot(arr[k][0] - arr[k - 1][0], arr[k][1] - arr[k - 1][1]);
                cum[k] = total;
            }
            lengths.add(cum);
        }
        for (int i = 0; i < 4; i++) {
            packets.add(new float[]{r.nextInt(traces.size()), 0.05f + r.nextFloat() * 0.07f,
                r.nextFloat(), r.nextInt(3)});
        }
    }

    private static void chip(Graphics2D g2, double x, double y, double size, String name,
                             boolean dark) {
        Color c = dark ? new Color(110, 215, 255) : new Color(112, 84, 214);
        double half = size / 2;
        RoundRectangle2D body = new RoundRectangle2D.Double(x - half, y - half, size, size, 14, 14);
        g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 14 : 16));
        g2.fill(body);
        g2.setStroke(new BasicStroke(1.5f));
        g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 110 : 90));
        g2.draw(body);
        g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 60 : 50));
        g2.draw(new RoundRectangle2D.Double(x - half * 0.62, y - half * 0.62, size * 0.62,
                size * 0.62, 8, 8));
        int pins = 6;
        g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 120 : 100));
        for (int i = 0; i < pins; i++) {
            double f = -half * 0.78 + (size * 0.78) * i / (pins - 1);
            g2.draw(new java.awt.geom.Line2D.Double(x + f, y - half, x + f, y - half - 10));
            g2.draw(new java.awt.geom.Line2D.Double(x + f, y + half, x + f, y + half + 10));
            g2.draw(new java.awt.geom.Line2D.Double(x - half, y + f, x - half - 10, y + f));
            g2.draw(new java.awt.geom.Line2D.Double(x + half, y + f, x + half + 10, y + f));
        }
        g2.setFont(new Font(Font.MONOSPACED, Font.BOLD, Math.max(11, (int) (size / 6))));
        FontMetrics fm = g2.getFontMetrics();
        g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), dark ? 130 : 110));
        g2.drawString(name, (float) (x - fm.stringWidth(name) / 2.0),
                (float) (y + fm.getAscent() / 2.6));
    }

    private void drawPackets(Graphics2D g2, double t) {
        boolean dark = Theme.dark();
        for (float[] pk : packets) {
            int ti = (int) pk[0];
            double[][] p = traces.get(ti);
            double[] cum = lengths.get(ti);
            double total = cum[cum.length - 1];
            if (total <= 0) {
                continue;
            }
            Color c = pk[3] == 0 ? new Color(120, 225, 255) : pk[3] == 1
                    ? new Color(190, 150, 255) : new Color(255, 140, 210);
            if (!dark) {
                c = Theme.mix(c, new Color(70, 40, 160), 0.45);
            }
            for (int trail = 0; trail < 5; trail++) {
                double f = ((t * pk[1] + pk[2]) % 1.0 + 1.0) % 1.0;
                double dist = f * total - trail * 9;
                if (dist < 0 || dist > total) {
                    continue;
                }
                double[] pos = along(p, cum, dist);
                int a = (int) ((dark ? 235 : 210) * Math.pow(0.62, trail));
                double rad = 3.2 - trail * 0.45;
                g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), a / 5));
                g2.fill(new Ellipse2D.Double(pos[0] - rad * 3, pos[1] - rad * 3, rad * 6, rad * 6));
                g2.setColor(new Color(c.getRed(), c.getGreen(), c.getBlue(), a));
                g2.fill(new Ellipse2D.Double(pos[0] - rad, pos[1] - rad, rad * 2, rad * 2));
            }
        }
    }

    private static double[] along(double[][] p, double[] cum, double d) {
        for (int k = 1; k < p.length; k++) {
            if (d <= cum[k]) {
                double seg = cum[k] - cum[k - 1];
                double f = seg == 0 ? 0 : (d - cum[k - 1]) / seg;
                return new double[]{p[k - 1][0] + (p[k][0] - p[k - 1][0]) * f,
                    p[k - 1][1] + (p[k][1] - p[k - 1][1]) * f};
            }
        }
        double[] last = p[p.length - 1];
        return new double[]{last[0], last[1]};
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
        int bw = Math.max(2, src.getWidth() / 8);
        int bh = Math.max(2, src.getHeight() / 8);
        BufferedImage small = new BufferedImage(bw, bh, BufferedImage.TYPE_INT_RGB);
        BufferedImage step = src;
        while (step.getWidth() / 2 > bw) {
            BufferedImage half = new BufferedImage(step.getWidth() / 2, step.getHeight() / 2,
                    BufferedImage.TYPE_INT_RGB);
            Graphics2D hg = half.createGraphics();
            hg.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                    RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            hg.drawImage(step, 0, 0, half.getWidth(), half.getHeight(), null);
            hg.dispose();
            step = half;
        }
        Graphics2D g = small.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION,
                RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        g.drawImage(step, 0, 0, bw, bh, null);
        g.dispose();

        int[] px = small.getRGB(0, 0, bw, bh, null, 0, bw);
        for (int i = 0; i < 3; i++) {
            px = boxBlur(px, bw, bh, 3, true);
            px = boxBlur(px, bw, bh, 3, false);
        }
        small.setRGB(0, 0, bw, bh, px, 0, bw);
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
