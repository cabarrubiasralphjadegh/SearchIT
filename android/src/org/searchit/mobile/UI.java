package org.searchit.mobile;

import android.content.Context;
import android.graphics.drawable.GradientDrawable;
import android.util.TypedValue;
import android.widget.TextView;

/** Small helpers so every screen shares the same minimalist glass look. */
final class UI {
    static final int TEXT = 0xFFE8EEFF;
    static final int MUTED = 0xFF93A4C3;
    static final int ACCENT = 0xFF38BDF8;
    static final int VIOLET = 0xFFA78BFA;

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
