package org.example;

import java.awt.Color;

/** The app's colour mode. Dark is the default; Light is the soft lavender look. */
public final class Theme {

    public enum Mode { DARK, LIGHT }

    private static Mode mode = Mode.DARK;

    private Theme() {
    }

    public static Mode mode() {
        return mode;
    }

    public static boolean dark() {
        return mode == Mode.DARK;
    }

    public static void set(Mode m) {
        mode = m;
    }

    public static Color text() {
        return dark() ? new Color(0xf2f6ff) : new Color(0x2a2150);
    }

    public static Color muted() {
        return dark() ? new Color(0xd0daf2) : new Color(0x645c8f);
    }

    /** Small spaced-out headings on cards. */
    public static Color kicker() {
        return dark() ? new Color(0xe3d9ff) : new Color(0x6a54d6);
    }

    /** Bright info colour (dates, links). */
    public static Color info() {
        return dark() ? new Color(0x9fe0ff) : new Color(0x4338ca);
    }

    /** Makes a bright accent colour readable: unchanged in dark, deeper in light. */
    public static Color accent(Color c) {
        return dark() ? c : mix(c, new Color(0x2a2150), 0.38);
    }

    /** A translucent overlay for tracks, chips and bars inside glass cards. */
    public static Color ink(int alpha) {
        return dark() ? new Color(255, 255, 255, alpha)
                : new Color(58, 42, 128, (int) Math.round(alpha * 0.55));
    }

    public static Color mix(Color a, Color b, double t) {
        return new Color(
                (int) Math.round(a.getRed() + (b.getRed() - a.getRed()) * t),
                (int) Math.round(a.getGreen() + (b.getGreen() - a.getGreen()) * t),
                (int) Math.round(a.getBlue() + (b.getBlue() - a.getBlue()) * t));
    }
}
