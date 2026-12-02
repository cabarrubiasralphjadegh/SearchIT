package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Shader;
import android.view.View;

/** A small bar chart: one bar per day, newest on the right. */
final class BarsView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final int[] data;
    private final float density;

    BarsView(Context c, int[] data) {
        super(c);
        this.data = data;
        this.density = c.getResources().getDisplayMetrics().density;
    }

    @Override
    protected void onDraw(Canvas canvas) {
        int n = data.length;
        int max = 1;
        for (int v : data) {
            max = Math.max(max, v);
        }
        float w = getWidth();
        float h = getHeight();
        float gap = 6f * density;
        float bw = (w - gap * (n - 1)) / n;
        float base = h - 4f * density;
        float usable = h - 10f * density;
        for (int i = 0; i < n; i++) {
            float x = i * (bw + gap);
            float bh = data[i] == 0 ? 3f * density : Math.max(8f * density, usable * data[i] / max);
            RectF r = new RectF(x, base - bh, x + bw, base);
            if (data[i] == 0) {
                paint.setShader(null);
                paint.setColor(UI.EDGE);
            } else {
                paint.setShader(new LinearGradient(0, r.top, 0, r.bottom,
                        UI.VIOLET, UI.ACCENT, Shader.TileMode.CLAMP));
            }
            canvas.drawRoundRect(r, 4f * density, 4f * density, paint);
        }
        paint.setShader(null);
    }
}
