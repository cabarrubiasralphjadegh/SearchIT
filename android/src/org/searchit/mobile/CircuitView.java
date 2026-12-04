package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PathMeasure;
import android.graphics.Shader;
import android.view.View;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

/** The circuit-board background (Dark or Light) with glowing data packets that travel along it. */
final class CircuitView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final List<float[]> traces = new ArrayList<>();
    private final List<Path> paths = new ArrayList<>();
    private final List<PathMeasure> measures = new ArrayList<>();
    private final float[] pos = new float[2];
    private final float density;

    CircuitView(Context c) {
        super(c);
        density = c.getResources().getDisplayMetrics().density;
    }

    @Override
    protected void onSizeChanged(int w, int h, int ow, int oh) {
        traces.clear();
        paths.clear();
        measures.clear();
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
            Path path = new Path();
            path.moveTo(p[0], p[1]);
            for (int k = 2; k < p.length; k += 2) {
                path.lineTo(p[k], p[k + 1]);
            }
            paths.add(path);
            measures.add(new PathMeasure(path, false));
        }
    }

    @Override
    protected void onDraw(Canvas canvas) {
        int w = getWidth();
        int h = getHeight();
        int[] bg = UI.dark
                ? new int[]{0xFF070A14, 0xFF0B1020, 0xFF0E1226}
                : new int[]{0xFFF6FAFF, 0xFFEAF1FB, 0xFFDCE7F6};
        canvas.drawColor(UI.BG);
        paint.setColor(0xFFFFFFFF);
        paint.setAlpha(255);
        paint.setStyle(Paint.Style.FILL);
        paint.setShader(new LinearGradient(0, 0, w * 0.6f, h, bg,
                new float[]{0f, 0.6f, 1f}, Shader.TileMode.CLAMP));
        canvas.drawRect(0, 0, w, h, paint);
        paint.setShader(null);

        int line = UI.dark ? 0x3346C8FF : 0x400284C7;
        int dot = UI.dark ? 0x6646C8FF : 0x800284C7;
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setStrokeWidth(1.4f * density);
        for (int i = 0; i < traces.size(); i++) {
            float[] p = traces.get(i);
            paint.setColor(line);
            canvas.drawPath(paths.get(i), paint);
            paint.setColor(dot);
            canvas.drawCircle(p[0], p[1], 4f * density, paint);
            canvas.drawCircle(p[p.length - 2], p[p.length - 1], 4f * density, paint);
        }

        if (UI.motion && !measures.isEmpty()) {
            paint.setStyle(Paint.Style.FILL);
            long now = System.currentTimeMillis();
            int glow = UI.dark ? 0x3038BDF8 : 0x300284C7;
            int core = UI.dark ? 0xFFB8ECFF : 0xFF0284C7;
            for (int k = 0; k < 5; k++) {
                PathMeasure pm = measures.get((k * 3 + 1) % measures.size());
                float len = pm.getLength();
                if (len <= 0f) {
                    continue;
                }
                float period = 5200f + k * 1300f;
                float t = ((now % (long) period) / period + k * 0.23f) % 1f;
                if (pm.getPosTan(len * t, pos, null)) {
                    paint.setColor(glow);
                    canvas.drawCircle(pos[0], pos[1], 11f * density, paint);
                    paint.setColor(core);
                    canvas.drawCircle(pos[0], pos[1], 3f * density, paint);
                }
            }
            postInvalidateDelayed(33);
        }
    }
}
