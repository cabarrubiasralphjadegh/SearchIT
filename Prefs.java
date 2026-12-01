package org.example;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.Properties;

/**
 * The user's settings, kept in data/settings.properties so they survive a restart:
 * theme, moving background, glass blur, reader text size and the daily reading goal.
 */
public final class Prefs {

    public static boolean motion = true;
    public static boolean blur = true;
    public static int readerSize = 17;   // pixels: 15, 17 or 20
    public static int goal = 3;          // articles per day: 1, 2, 3 or 5

    private static final File FILE = new File("data", "settings.properties");

    private Prefs() {
    }

    /** Reads the saved settings and applies them. Safe to call more than once. */
    public static void load() {
        Properties p = new Properties();
        if (FILE.exists()) {
            try (FileInputStream in = new FileInputStream(FILE)) {
                p.load(in);
            } catch (IOException ignored) {
                // use the defaults
            }
        }
        Theme.set("light".equals(p.getProperty("theme")) ? Theme.Mode.LIGHT : Theme.Mode.DARK);
        motion = !"false".equals(p.getProperty("motion"));
        blur = !"false".equals(p.getProperty("blur"));
        readerSize = number(p.getProperty("readerSize"), 17, 15, 20);
        goal = number(p.getProperty("goal"), 3, 1, 5);
        Glass.blur = blur;
    }

    public static void save() {
        Properties p = new Properties();
        p.setProperty("theme", Theme.dark() ? "dark" : "light");
        p.setProperty("motion", String.valueOf(motion));
        p.setProperty("blur", String.valueOf(blur));
        p.setProperty("readerSize", String.valueOf(readerSize));
        p.setProperty("goal", String.valueOf(goal));
        try {
            FILE.getParentFile().mkdirs();
            try (FileOutputStream out = new FileOutputStream(FILE)) {
                p.store(out, "Search IT settings");
            }
        } catch (IOException ignored) {
            // settings are a convenience, never stop the app because of them
        }
    }

    private static int number(String s, int fallback, int min, int max) {
        try {
            int v = Integer.parseInt(s.trim());
            return Math.max(min, Math.min(max, v));
        } catch (Exception e) {
            return fallback;
        }
    }
}
