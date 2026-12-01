package org.searchit.mobile;

import android.content.Context;
import android.graphics.Typeface;

/** Loads Audiowide (headings) and Rajdhani (body) from the app's assets. */
final class Fonts {
    private static Typeface head, body, bold;

    static void load(Context c) {
        head = get(c, "fonts/Audiowide-Regular.ttf", Typeface.DEFAULT_BOLD);
        body = get(c, "fonts/Rajdhani-Medium.ttf", Typeface.DEFAULT);
        bold = get(c, "fonts/Rajdhani-Bold.ttf", Typeface.DEFAULT_BOLD);
    }

    private static Typeface get(Context c, String path, Typeface fallback) {
        try {
            return Typeface.createFromAsset(c.getAssets(), path);
        } catch (Exception e) {
            return fallback;
        }
    }

    static Typeface head() { return head; }
    static Typeface body() { return body; }
    static Typeface bold() { return bold; }
}
