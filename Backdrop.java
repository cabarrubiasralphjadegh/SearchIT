package org.example;

import java.awt.*;
import java.awt.image.BufferedImage;
import java.util.function.BooleanSupplier;
import javax.swing.JPanel;

/**
 * The IT scene behind the whole app (see TechScene). It keeps a blurred copy that glass
 * cards use to look frosted, and a gentle animation of data packets on the circuit traces.
 */
public class Backdrop extends JPanel {

    // Time between animation frames in milliseconds. Raise it if the app feels laggy.
    private static final int FRAME_MS = 60;

    private final javax.swing.Timer timer;
    private final long t0 = System.currentTimeMillis();
    private final TechScene tech = new TechScene();
    private BooleanSupplier active = () -> true;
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

    /** Turns the moving data packets on or off ("Reduce motion"). */
    public void setMotion(boolean on) {
        this.motion = on;
        repaint();
    }

    /** The blurred copy of the scene, or null before the first paint. */
    public BufferedImage frost() {
        return tech.frost();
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
        tech.paint(g2, w, h, (System.currentTimeMillis() - t0) / 1000.0, motion, 1.0);
        g2.dispose();
    }
}
