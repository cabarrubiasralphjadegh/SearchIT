#!/bin/bash
# Stage 7D: an icon beside every sidebar / bottom-bar option, and a slide + fade transition
# between screens.
set -e
cd "$(dirname "$0")"
D=android/src/org/searchit/mobile
[ -f "$D/CappedFrame.java" ] || { echo "Run make_stage7c.sh first"; exit 1; }

cat > $D/IconView.java <<'JEOF'
package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.graphics.Shader;
import android.view.View;

/** Small line icons drawn in code, so the app needs no image files. */
final class IconView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path path = new Path();
    private final RectF box = new RectF();
    private String kind;
    private int solid = 0;

    IconView(Context c, String kind) {
        super(c);
        this.kind = kind;
    }

    void setKind(String k) {
        kind = k;
        invalidate();
    }

    /** Draws in one flat color instead of the blue-to-violet gradient. */
    void setColor(int color) {
        solid = color;
        invalidate();
    }

    @Override
    protected void onDraw(Canvas c) {
        float w = getWidth();
        float h = getHeight();
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setStrokeWidth(w * 0.075f);
        if (solid != 0) {
            paint.setShader(null);
            paint.setColor(solid);
        } else {
            paint.setColor(0xFFFFFFFF);
            paint.setShader(new LinearGradient(0, 0, w, h, UI.ACCENT, UI.VIOLET, Shader.TileMode.CLAMP));
        }
        path.reset();
        if (kind.equals("code")) {
            path.moveTo(w * 0.38f, h * 0.28f);
            path.lineTo(w * 0.16f, h * 0.5f);
            path.lineTo(w * 0.38f, h * 0.72f);
            path.moveTo(w * 0.62f, h * 0.28f);
            path.lineTo(w * 0.84f, h * 0.5f);
            path.lineTo(w * 0.62f, h * 0.72f);
            path.moveTo(w * 0.56f, h * 0.22f);
            path.lineTo(w * 0.44f, h * 0.78f);
            c.drawPath(path, paint);
        } else if (kind.equals("network")) {
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.36f, paint);
            box.set(w * 0.34f, h * 0.14f, w * 0.66f, h * 0.86f);
            c.drawOval(box, paint);
            c.drawLine(w * 0.14f, h * 0.5f, w * 0.86f, h * 0.5f, paint);
            c.drawLine(w * 0.5f, h * 0.14f, w * 0.5f, h * 0.86f, paint);
        } else if (kind.equals("shield")) {
            path.moveTo(w * 0.5f, h * 0.1f);
            path.lineTo(w * 0.84f, h * 0.22f);
            path.lineTo(w * 0.84f, h * 0.5f);
            path.quadTo(w * 0.84f, h * 0.8f, w * 0.5f, h * 0.92f);
            path.quadTo(w * 0.16f, h * 0.8f, w * 0.16f, h * 0.5f);
            path.lineTo(w * 0.16f, h * 0.22f);
            path.close();
            path.moveTo(w * 0.35f, h * 0.5f);
            path.lineTo(w * 0.46f, h * 0.62f);
            path.lineTo(w * 0.66f, h * 0.38f);
            c.drawPath(path, paint);
        } else if (kind.equals("db")) {
            box.set(w * 0.2f, h * 0.12f, w * 0.8f, h * 0.34f);
            c.drawOval(box, paint);
            c.drawLine(w * 0.2f, h * 0.23f, w * 0.2f, h * 0.76f, paint);
            c.drawLine(w * 0.8f, h * 0.23f, w * 0.8f, h * 0.76f, paint);
            box.set(w * 0.2f, h * 0.36f, w * 0.8f, h * 0.58f);
            c.drawArc(box, 0, 180, false, paint);
            box.set(w * 0.2f, h * 0.65f, w * 0.8f, h * 0.87f);
            c.drawArc(box, 0, 180, false, paint);
        } else if (kind.equals("web")) {
            box.set(w * 0.12f, h * 0.2f, w * 0.88f, h * 0.8f);
            c.drawRoundRect(box, w * 0.08f, w * 0.08f, paint);
            c.drawLine(w * 0.12f, h * 0.38f, w * 0.88f, h * 0.38f, paint);
            c.drawPoint(w * 0.24f, h * 0.29f, paint);
            c.drawPoint(w * 0.36f, h * 0.29f, paint);
        } else if (kind.equals("home")) {
            path.moveTo(w * 0.12f, h * 0.5f);
            path.lineTo(w * 0.5f, h * 0.16f);
            path.lineTo(w * 0.88f, h * 0.5f);
            path.moveTo(w * 0.24f, h * 0.42f);
            path.lineTo(w * 0.24f, h * 0.84f);
            path.lineTo(w * 0.76f, h * 0.84f);
            path.lineTo(w * 0.76f, h * 0.42f);
            path.moveTo(w * 0.42f, h * 0.84f);
            path.lineTo(w * 0.42f, h * 0.62f);
            path.lineTo(w * 0.58f, h * 0.62f);
            path.lineTo(w * 0.58f, h * 0.84f);
            c.drawPath(path, paint);
        } else if (kind.equals("plan")) {
            box.set(w * 0.14f, h * 0.2f, w * 0.86f, h * 0.86f);
            c.drawRoundRect(box, w * 0.1f, w * 0.1f, paint);
            c.drawLine(w * 0.14f, h * 0.4f, w * 0.86f, h * 0.4f, paint);
            c.drawLine(w * 0.34f, h * 0.1f, w * 0.34f, h * 0.28f, paint);
            c.drawLine(w * 0.66f, h * 0.1f, w * 0.66f, h * 0.28f, paint);
            c.drawLine(w * 0.3f, h * 0.58f, w * 0.7f, h * 0.58f, paint);
            c.drawLine(w * 0.3f, h * 0.72f, w * 0.55f, h * 0.72f, paint);
        } else if (kind.equals("quiz")) {
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.38f, paint);
            box.set(w * 0.37f, h * 0.27f, w * 0.63f, h * 0.5f);
            c.drawArc(box, 180, 220, false, paint);
            path.moveTo(w * 0.6f, h * 0.46f);
            path.lineTo(w * 0.5f, h * 0.58f);
            path.lineTo(w * 0.5f, h * 0.62f);
            c.drawPath(path, paint);
            c.drawPoint(w * 0.5f, h * 0.74f, paint);
        } else if (kind.equals("star")) {
            for (int i = 0; i < 10; i++) {
                double ang = Math.toRadians(-90 + i * 36);
                float r = (i % 2 == 0) ? 0.4f : 0.18f;
                float px = w * (0.5f + r * (float) Math.cos(ang));
                float py = h * (0.54f + r * (float) Math.sin(ang));
                if (i == 0) {
                    path.moveTo(px, py);
                } else {
                    path.lineTo(px, py);
                }
            }
            path.close();
            c.drawPath(path, paint);
        } else if (kind.equals("clock")) {
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.38f, paint);
            path.moveTo(w * 0.5f, h * 0.28f);
            path.lineTo(w * 0.5f, h * 0.5f);
            path.lineTo(w * 0.66f, h * 0.6f);
            c.drawPath(path, paint);
        } else if (kind.equals("chart")) {
            c.drawLine(w * 0.12f, h * 0.88f, w * 0.88f, h * 0.88f, paint);
            c.drawLine(w * 0.26f, h * 0.76f, w * 0.26f, h * 0.52f, paint);
            c.drawLine(w * 0.5f, h * 0.76f, w * 0.5f, h * 0.26f, paint);
            c.drawLine(w * 0.74f, h * 0.76f, w * 0.74f, h * 0.42f, paint);
        } else if (kind.equals("user")) {
            c.drawCircle(w * 0.5f, h * 0.32f, w * 0.17f, paint);
            box.set(w * 0.2f, h * 0.58f, w * 0.8f, h * 1.1f);
            c.drawArc(box, 180, 180, false, paint);
        } else if (kind.equals("info")) {
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.38f, paint);
            c.drawLine(w * 0.5f, h * 0.46f, w * 0.5f, h * 0.72f, paint);
            c.drawPoint(w * 0.5f, h * 0.3f, paint);
        } else if (kind.equals("gear")) {
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.14f, paint);
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.29f, paint);
            for (int i = 0; i < 8; i++) {
                double ang = Math.toRadians(i * 45);
                float cs = (float) Math.cos(ang);
                float sn = (float) Math.sin(ang);
                c.drawLine(w * (0.5f + 0.29f * cs), h * (0.5f + 0.29f * sn),
                        w * (0.5f + 0.41f * cs), h * (0.5f + 0.41f * sn), paint);
            }
        } else {
            box.set(w * 0.1f, h * 0.28f, w * 0.9f, h * 0.72f);
            c.drawOval(box, paint);
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.1f, paint);
            if (kind.equals("eyeoff")) {
                c.drawLine(w * 0.2f, h * 0.84f, w * 0.8f, h * 0.16f, paint);
            }
        }
        paint.setShader(null);
    }
}
JEOF

python3 - <<'PYEOF'
d = 'android/src/org/searchit/mobile/'
p = d + 'MainActivity.java'
s = open(p).read()

if 'NAV_ICONS' not in s:
    s = s.replace('''            ABOUT, SETTINGS};''', '''            ABOUT, SETTINGS};
    private static final String[] NAV_ICONS = {"home", "plan", "quiz", "star", "clock", "chart",
            "user", "info", "gear"};''', 1)
    print('icon names added')

# sidebar item with an icon
if 'private LinearLayout railItem(' not in s:
    s = s.replace('r.addView(railItem(names[i], id == tab,', 'r.addView(railItem(names[i], NAV_ICONS[i], id == tab,', 1)
    a = s.index('    private TextView railItem(')
    b = s.index('    private void showBrowse() {')
    s = s[:a] + '''    private LinearLayout railItem(String text, String icon, boolean on, Runnable click) {
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setPadding(UI.dp(this, 16), UI.dp(this, 9), UI.dp(this, 16), UI.dp(this, 9));
        IconView ic = new IconView(this, icon);
        ic.setColor(on ? UI.ONACC : UI.ACCENT);
        row.addView(ic, new LinearLayout.LayoutParams(UI.dp(this, 22), UI.dp(this, 22)));
        TextView t = UI.label(this, text, 17, on ? UI.ONACC : UI.TEXT, false);
        t.setTypeface(Fonts.bold());
        t.setPadding(UI.dp(this, 14), 0, 0, 0);
        row.addView(t);
        if (on) {
            row.setBackground(UI.gradientTag(this, 16));
            if (UI.motion) {
                AlphaAnimation glow = new AlphaAnimation(0f, 1f);
                glow.setDuration(300);
                row.startAnimation(glow);
            }
        }
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 6);
        row.setLayoutParams(lp);
        row.setOnClickListener(v -> click.run());
        return row;
    }

    /** A bottom-bar item for narrow screens: icon above the name. */
    private LinearLayout navIcon(String text, String icon, boolean on, Runnable click) {
        LinearLayout col = vertical();
        col.setGravity(Gravity.CENTER_HORIZONTAL);
        col.setPadding(UI.dp(this, 14), UI.dp(this, 8), UI.dp(this, 14), UI.dp(this, 8));
        IconView ic = new IconView(this, icon);
        ic.setColor(on ? UI.ONACC : UI.ACCENT);
        col.addView(ic, new LinearLayout.LayoutParams(UI.dp(this, 22), UI.dp(this, 22)));
        TextView t = UI.label(this, text, 12, on ? UI.ONACC : UI.TEXT, false);
        t.setTypeface(Fonts.bold());
        t.setSingleLine(true);
        t.setPadding(0, UI.dp(this, 3), 0, 0);
        col.addView(t);
        if (on) {
            col.setBackground(UI.gradientTag(this, 20));
        }
        col.setLayoutParams(new LinearLayout.LayoutParams(-2, -2));
        col.setOnClickListener(v -> click.run());
        return col;
    }

''' + s[b:]
    print('rail item with icon added')

old = '''            TextView t = navItem(NAV_NAMES[i], id == tab, () -> go(id));
            t.setLayoutParams(new LinearLayout.LayoutParams(-2, -2));
            t.setPadding(UI.dp(this, 16), UI.dp(this, 10), UI.dp(this, 16), UI.dp(this, 10));
            nav.addView(t);'''
if old in s:
    s = s.replace(old, '''            View t = navIcon(NAV_NAMES[i], NAV_ICONS[i], id == tab, () -> go(id));
            nav.addView(t);''', 1)
    print('bottom bar icons added')

# transition: the page slides in from the right while fading in
old = '''        v.setAlpha(0f);
        v.animate().alpha(1f).setDuration(240).start();'''
if old in s:
    s = s.replace(old, '''        v.setAlpha(0f);
        v.setTranslationX(UI.dp(this, 48));
        v.animate().alpha(1f).translationX(0f).setDuration(320)
                .setInterpolator(new android.view.animation.DecelerateInterpolator(1.6f)).start();''', 1)
    s = s.replace('c.setTranslationY(UI.dp(this, 22));', 'c.setTranslationY(UI.dp(this, 14));', 1)
    print('slide + fade transition added')
open(p, 'w').write(s)
PYEOF

echo "Stage 7D applied. Now run: bash android/build.sh"
