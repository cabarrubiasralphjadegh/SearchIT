package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Shader;
import android.view.View;

/** The open book with a magnifier: the Search IT mark. */
final class MarkView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path page = new Path();

    MarkView(Context c) {
        super(c);
    }

    @Override
    protected void onDraw(Canvas canvas) {
        float w = getWidth();
        float h = getHeight();
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setStrokeWidth(w * 0.065f);
        paint.setShader(new LinearGradient(0, 0, w, h, UI.ACCENT, UI.VIOLET, Shader.TileMode.CLAMP));
        for (int side = 0; side < 2; side++) {
            page.reset();
            page.moveTo(x(side, 0.5f, w), h * 0.26f);
            page.quadTo(x(side, 0.3f, w), h * 0.16f, x(side, 0.08f, w), h * 0.22f);
            page.lineTo(x(side, 0.08f, w), h * 0.68f);
            page.quadTo(x(side, 0.3f, w), h * 0.62f, x(side, 0.5f, w), h * 0.74f);
            page.close();
            canvas.drawPath(page, paint);
        }
        float cx = w * 0.66f;
        float cy = h * 0.62f;
        float r = w * 0.19f;
        paint.setShader(null);
        paint.setStyle(Paint.Style.FILL);
        paint.setColor(UI.BG);
        canvas.drawCircle(cx, cy, r, paint);
        paint.setStyle(Paint.Style.STROKE);
        paint.setShader(new LinearGradient(0, 0, w, h, UI.ACCENT, UI.VIOLET, Shader.TileMode.CLAMP));
        paint.setStrokeWidth(w * 0.075f);
        canvas.drawCircle(cx, cy, r, paint);
        canvas.drawLine(cx + r * 0.72f, cy + r * 0.72f, w * 0.9f, h * 0.9f, paint);
        paint.setShader(null);
        paint.setColor(0xFFFFFFFF);
    }

    private static float x(int side, float u, float w) {
        return side == 0 ? u * w : (1f - u) * w;
    }
}
