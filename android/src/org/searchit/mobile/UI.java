package org.searchit.mobile;

import android.content.Context;
import android.graphics.drawable.GradientDrawable;
import android.util.TypedValue;
import android.widget.TextView;

/** Shared colors and small helpers so every screen has the same minimalist glass look. */
final class UI {
    static boolean dark = true;
    static boolean motion = true;
    static int TEXT, MUTED, ACCENT, VIOLET, CARD, EDGE, EDGE_SOFT, ONACC, HINT, BG, BAD, GOOD;

    static {
        apply(true);
    }

    static void apply(boolean isDark) {
        dark = isDark;
        if (isDark) {
            TEXT = 0xFFE8EEFF;
            MUTED = 0xFF93A4C3;
            ACCENT = 0xFF38BDF8;
            VIOLET = 0xFFA78BFA;
            CARD = 0x14FFFFFF;
            EDGE = 0x4046C8FF;
            EDGE_SOFT = 0x2646C8FF;
            ONACC = 0xFF070A14;
            HINT = 0xFF5F7090;
            BG = 0xFF070A14;
            BAD = 0xFFFF7A90;
            GOOD = 0xFF4ADE80;
        } else {
            TEXT = 0xFF0F1A33;
            MUTED = 0xFF50607F;
            ACCENT = 0xFF0284C7;
            VIOLET = 0xFF7C3AED;
            CARD = 0xB3FFFFFF;
            EDGE = 0x550284C7;
            EDGE_SOFT = 0x330284C7;
            ONACC = 0xFFFFFFFF;
            HINT = 0xFF8A98B3;
            BG = 0xFFEAF1FB;
            BAD = 0xFFC62847;
            GOOD = 0xFF15803D;
        }
    }

    static int dp(Context c, float v) {
        return Math.round(v * c.getResources().getDisplayMetrics().density);
    }

    /** A translucent "glass" panel with a thin glowing edge. */
    static GradientDrawable glass(Context c, float radiusDp, int fill, int edge) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(fill);
        g.setCornerRadius(dp(c, radiusDp));
        g.setStroke(Math.max(1, dp(c, 1)), edge);
        return g;
    }

    static GradientDrawable gradientTag(Context c, float radiusDp) {
        GradientDrawable g = new GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT,
                new int[]{ACCENT, VIOLET});
        g.setCornerRadius(dp(c, radiusDp));
        return g;
    }

    static TextView label(Context c, String text, float sp, int color, boolean heading) {
        TextView t = new TextView(c);
        t.setText(text);
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        t.setTextColor(color);
        t.setTypeface(heading ? Fonts.head() : Fonts.body());
        return t;
    }
}
