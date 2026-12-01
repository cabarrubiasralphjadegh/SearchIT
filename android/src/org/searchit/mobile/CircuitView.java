package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Shader;
import android.view.View;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

/** The dark circuit-board background used behind every screen. */
final class CircuitView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final List<float[]> traces = new ArrayList<>();
    private final float density;

    CircuitView(Context c) {
        super(c);
        density = c.getResources().getDisplayMetrics().density;
    }

    @Override
    protected void onSizeChanged(int w, int h, int ow, int oh) {
        traces.clear();
        Random r = new Random(7);
        float cell = Math.max(34f * density, h / 22f);
        int[][] dirs = {{1, 0}, {1, 1}, {0, 1}, {-1, 1}, {-1, 0}, {-1, -1}, {0, -1}, {1, -1}};
        for (int i = 0; i < 16; i++) {
            int segs = 3 + r.nextInt(3);
            float[] p = new float[(segs + 1) * 2];
            float x = r.nextInt((int) (w / cell) + 1) * cell;
            float y = r.nextInt((int) (h / cell) + 1) * cell;
            p[0] = x;
            p[1] = y;
            int d = r.nextInt(8);
            for (int s = 1; s <= segs; s++) {
                float len = (2 + r.nextInt(4)) * cell * (d % 2 == 1 ? 0.7071f : 1f);
                x += dirs[d][0] * len;
                y += dirs[d][1] * len;
                p[s * 2] = x;
                p[s * 2 + 1] = y;
                int[] turn = {-1, 1, -1, 1, -2, 2};
                d = (d + turn[r.nextInt(6)] + 8) % 8;
            }
            traces.add(p);
        }
    }

    @Override
    protected void onDraw(Canvas canvas) {
        int w = getWidth();
        int h = getHeight();
        paint.setStyle(Paint.Style.FILL);
        paint.setShader(new LinearGradient(0, 0, w * 0.6f, h,
                new int[]{0xFF070A14, 0xFF0B1020, 0xFF0E1226},
                new float[]{0f, 0.6f, 1f}, Shader.TileMode.CLAMP));
        canvas.drawRect(0, 0, w, h, paint);
        paint.setShader(null);

        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setStrokeWidth(1.4f * density);
        for (float[] p : traces) {
            Path path = new Path();
            path.moveTo(p[0], p[1]);
            for (int k = 2; k < p.length; k += 2) {
                path.lineTo(p[k], p[k + 1]);
            }
            paint.setColor(0x3346C8FF);
            canvas.drawPath(path, paint);
            paint.setColor(0x6646C8FF);
            canvas.drawCircle(p[0], p[1], 4f * density, paint);
            canvas.drawCircle(p[p.length - 2], p[p.length - 1], 4f * density, paint);
        }
    }
}
