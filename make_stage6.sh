#!/bin/bash
# Stage 6: app icon, animations (screen transitions, animated circuit, press effects),
# logo with magnifier mark, left sidebar on wide screens, Motion switch in Settings.
set -e
cd "$(dirname "$0")"
A=android
D=$A/src/org/searchit/mobile
[ -f "$D/MainActivity.java" ] || { echo "Run the earlier stages first"; exit 1; }

# ------------------------------------------------------------------ app icon
mkdir -p $A/res/mipmap-anydpi-v26 $A/res/drawable-nodpi $A/res/values
cat > $A/res/mipmap-anydpi-v26/ic_launcher.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_bg" />
    <foreground android:drawable="@drawable/ic_fg" />
    <monochrome android:drawable="@drawable/ic_fg" />
</adaptive-icon>
EOF
cat > $A/res/values/colors.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_bg">#0B1020</color>
</resources>
EOF
base64 -d > $A/res/drawable-nodpi/ic_fg.png <<'EOF'
iVBORw0KGgoAAAANSUhEUgAAAbAAAAGwCAYAAADITjAqAABB4ElEQVR42u3de5ycR3kn+t9TVe+l
Z3RBvmJCIAFiQAKyDgjOhiySAkKGbIAEemJs7vgSjoGYEJOcZDk9HXa5Hg4+C06wDTaENZgZSMBc
bGETyRCSgAjkggU4DmQDgWAbS7Kmp99b1XP+6O6ZntHIkq3u6ZnR7/v5gD1yazTdb+v99VP1VBVA
RERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERE
RERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERE
RERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERE
RERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERE
RERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERERE
RERERERERERERERERERERERERERERERERERERERERERERERERERE1Ef4EtCaoDr3Xq5Pwxzr4Ztv
hzYnofN/E0T5IhIxwIiGkVAC7YTTXad33rdn3A3dXIc2AT3RAGqoGgDYu7cTfmfcDZ0LOYYbEQOM
6AEkiqlvgdx1OmT7doSmSLi/h//al3WTuwfq7WEXTLrZQWyFCoCD639gVcGtSxGy/D+0TH48fhqk
/DGy6QlpH/VHaajZ3/1Zzrh7Wqfr9cBQI2KAEfVSwtS3TMpdp0Nu2wEPLAyI+pRaPBSntO5rPz6o
fYxL7M+GonqksfJzweu4CM6GQgEYFycbRTA3Prj4TS4CVLNZEMUhWCPqw2EjcieACiJfU/XtKIn2
+dL/IJqd/dH0xCmHFv+49Sm1c4E2UQ+Lf14iYoDRms4sNXu3w2zfi9BsLqywnn+b/mxR4nHIs6er
ml8WwcON4GHGxRtNBIgF4AENgCoQSt95QysQfBl66SVLvukVItaIsQAAYyxM1Plv3V+CeqCczYKo
/NRYu1+Mfk/FfClI2F+dFn3rs0+R2SMCFsB0HazOiBhgtJZD67bt8P03+nM/33q4cfFT1eO/AOHp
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
1dvv3bgh3fgWQbg4jlxSVEBVllANHtIdWOyGlwDGmsjEsYEBUFT+9uDLN573e7XdnYpMheHFACMi
GjptqJGmBAC4/v/JHmcie56o1EMIZydx5KzphJcRIASgrIDKlz8V4CuRkQ/6g9+9eaL5hKIThgjg
ycsMMCKiZQsxVZmehul1DE5NqXV34+yqrB5XBX2S90ET66SqwqEg+EZsom9NvFHmNumdqqudmGa3
IRERjUijoWZqSu3xVm6dxyoLA1ZgREQrpiaTRgOyZQtk8UnKd2+Bsj2eiIiIiIiIiIiIiIiIiIiI
iIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiI
iIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiI
iIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiI
iIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiI
iIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIaGX6/wGJxRJRLRGqQQAAAABJRU5ErkJggg==
EOF
if ! grep -q 'android:icon' $A/AndroidManifest.xml; then
  sed -i 's|android:label="Search IT"|android:label="Search IT"\n        android:icon="@mipmap/ic_launcher"|' $A/AndroidManifest.xml
fi

# --------------------------------------------------------------- new classes
cat > "$D/MarkView.java" <<'EOF'
package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Shader;
import android.view.View;

/** The magnifier mark that sits beside the SEARCH IT name. */
final class MarkView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);

    MarkView(Context c) {
        super(c);
    }

    @Override
    protected void onDraw(Canvas canvas) {
        float w = getWidth();
        float h = getHeight();
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeWidth(w * 0.11f);
        paint.setShader(new LinearGradient(0, 0, w, h, UI.ACCENT, UI.VIOLET, Shader.TileMode.CLAMP));
        canvas.drawCircle(w * 0.43f, h * 0.43f, w * 0.27f, paint);
        canvas.drawLine(w * 0.64f, h * 0.64f, w * 0.88f, h * 0.88f, paint);
        paint.setShader(null);
    }
}
EOF

cat > "$D/CircuitView.java" <<'EOF'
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
EOF

python3 - <<'PY'
d = "android/src/org/searchit/mobile/"

def patch(name, pairs):
    s = open(d + name).read()
    for old, new in pairs:
        if new in s:
            continue
        if old not in s:
            raise SystemExit("PATCH FAILED in " + name + ": " + old[:60])
        s = s.replace(old, new, 1)
    open(d + name, "w").write(s)

# ---- Motion switch kept in the account preferences
patch("UI.java", [("    static boolean dark = true;\n",
                   "    static boolean dark = true;\n    static boolean motion = true;\n")])
patch("Accounts.java", [(
    '    boolean dark() { return sp.getBoolean("dark", true); }',
    '    boolean motion() { return sp.getBoolean("motion", true); }\n'
    '    void setMotion(boolean m) { sp.edit().putBoolean("motion", m).apply(); }\n'
    '    boolean dark() { return sp.getBoolean("dark", true); }')])

# ---- MainActivity
s = open(d + "MainActivity.java").read()

def rep(old, new, count=1):
    global s
    if new in s and old != new:
        return
    if old not in s:
        raise SystemExit("PATCH FAILED in MainActivity: " + old[:60])
    s = s.replace(old, new, count)

rep("import android.os.Bundle;\n",
    "import android.content.res.Configuration;\nimport android.os.Bundle;\n")
rep("import android.view.View;\n",
    "import android.view.MotionEvent;\nimport android.view.View;\nimport android.view.ViewGroup;\n"
    "import android.view.animation.AlphaAnimation;\nimport android.view.animation.Animation;\n")
rep("    private String quizCat = \"All\";\n",
    "    private String quizCat = \"All\";\n    private Store.Article curArticle;\n    private int navTab = 0;\n")
rep("        UI.apply(accounts.dark());\n",
    "        UI.apply(accounts.dark());\n        UI.motion = accounts.motion();\n")
rep("    private void showReader(Store.Article a) {\n        screen = READER;\n",
    "    private void showReader(Store.Article a) {\n        screen = READER;\n        curArticle = a;\n")
rep("    private void addNav(LinearLayout col, int tab) {\n",
    "    private void addNav(LinearLayout col, int tab) {\n        navTab = tab;\n        if (isWide()) {\n            return;\n        }\n")
s = s.replace("col.addView(logo());", "col.addView(logo(26f, true));")

# new putColumn (supports the left sidebar and the animations)
i = s.find("    private boolean isWide() {")
if i < 0:
    i = s.index("    /** Puts a screen in the middle")
j = s.index("    private ScrollView scrollIn(")
s = s[:i] + '''    private boolean isWide() {
        android.util.DisplayMetrics dm = getResources().getDisplayMetrics();
        return dm.widthPixels / dm.density >= 840f;
    }

    /** Puts a screen in the middle, no wider than maxDp. On wide screens a sidebar sits on the left. */
    private void putColumn(View v, int maxDp) {
        stage.removeAllViews();
        int widthPx = getResources().getDisplayMetrics().widthPixels;
        boolean side = navTab != 0 && isWide();
        int railW = UI.dp(this, 232);
        int left = side ? railW + UI.dp(this, 32) : 0;
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                Math.min(UI.dp(this, maxDp), widthPx - left), -1);
        lp.gravity = Gravity.CENTER_HORIZONTAL;
        lp.leftMargin = left;
        stage.addView(v, lp);
        if (side) {
            LinearLayout r = rail(navTab);
            FrameLayout.LayoutParams rp = new FrameLayout.LayoutParams(railW, -2);
            rp.gravity = Gravity.TOP | Gravity.START;
            rp.leftMargin = UI.dp(this, 16);
            rp.topMargin = UI.dp(this, 20);
            stage.addView(r, rp);
            pressAll(r);
        }
        navTab = 0;
        pressAll(v);
        animateIn(v);
    }

    /** Fades the screen in and lets the first cards slide up one after another. */
    private void animateIn(View v) {
        if (!UI.motion) {
            return;
        }
        v.setAlpha(0f);
        v.animate().alpha(1f).setDuration(240).start();
        ScrollView sv = firstScroll(v);
        if (sv != null && sv.getChildCount() > 0 && sv.getChildAt(0) instanceof ViewGroup) {
            ViewGroup g = (ViewGroup) sv.getChildAt(0);
            int n = Math.min(g.getChildCount(), 9);
            for (int i = 0; i < n; i++) {
                View c = g.getChildAt(i);
                c.setAlpha(0f);
                c.setTranslationY(UI.dp(this, 22));
                c.animate().alpha(1f).translationY(0f).setStartDelay(60L * i + 80)
                        .setDuration(320).start();
            }
        }
    }

    private ScrollView firstScroll(View v) {
        if (v instanceof ScrollView) {
            return (ScrollView) v;
        }
        if (v instanceof ViewGroup) {
            ViewGroup g = (ViewGroup) v;
            for (int i = 0; i < g.getChildCount(); i++) {
                ScrollView f = firstScroll(g.getChildAt(i));
                if (f != null) {
                    return f;
                }
            }
        }
        return null;
    }

    /** Every tappable view gets a small press effect. */
    private void pressAll(View v) {
        if (v.hasOnClickListeners()) {
            v.setOnTouchListener((view, e) -> {
                if (UI.motion) {
                    int a = e.getAction();
                    if (a == MotionEvent.ACTION_DOWN) {
                        view.animate().scaleX(0.97f).scaleY(0.97f).setDuration(90).start();
                    } else if (a == MotionEvent.ACTION_UP || a == MotionEvent.ACTION_CANCEL) {
                        view.animate().scaleX(1f).scaleY(1f).setDuration(140).start();
                    }
                }
                return false;
            });
        }
        if (v instanceof ViewGroup) {
            ViewGroup g = (ViewGroup) v;
            for (int i = 0; i < g.getChildCount(); i++) {
                pressAll(g.getChildAt(i));
            }
        }
    }

    @Override
    public void onConfigurationChanged(Configuration cfg) {
        super.onConfigurationChanged(cfg);
        if (screen == LOGIN || prog == null) {
            return;
        }
        if (screen == READER && curArticle != null) {
            showReader(curArticle);
        } else if (!(screen == QUIZ && quiz != null)) {
            go(screen);
        }
    }

''' + s[j:]

# new logo: magnifier mark + SEARCH + IT tag + blinking cursor
i = s.find("    private LinearLayout logo() {")
j = s.index("    private TextView heading(String text) {")
if i < 0:
    i = j
s = s[:i] + '''    private LinearLayout logo(float sp, boolean mark) {
        LinearLayout logo = new LinearLayout(this);
        logo.setOrientation(LinearLayout.HORIZONTAL);
        logo.setGravity(Gravity.CENTER_VERTICAL);
        if (mark) {
            int m = UI.dp(this, 34);
            LinearLayout.LayoutParams mlp = new LinearLayout.LayoutParams(m, m);
            mlp.rightMargin = UI.dp(this, 10);
            logo.addView(new MarkView(this), mlp);
        }
        TextView name = UI.label(this, "SEARCH", sp, UI.TEXT, true);
        TextView tag = UI.label(this, "IT", sp * 0.85f, UI.ONACC, true);
        tag.setBackground(UI.gradientTag(this, 10));
        tag.setPadding(UI.dp(this, 10), UI.dp(this, 2), UI.dp(this, 10), UI.dp(this, 2));
        LinearLayout.LayoutParams tagLp = new LinearLayout.LayoutParams(-2, -2);
        tagLp.leftMargin = UI.dp(this, 10);
        logo.addView(name);
        logo.addView(tag, tagLp);
        TextView cursor = UI.label(this, "_", sp, UI.ACCENT, true);
        cursor.setPadding(UI.dp(this, 4), 0, 0, 0);
        if (UI.motion) {
            AlphaAnimation blink = new AlphaAnimation(1f, 0.1f);
            blink.setDuration(650);
            blink.setRepeatMode(Animation.REVERSE);
            blink.setRepeatCount(Animation.INFINITE);
            cursor.startAnimation(blink);
        }
        logo.addView(cursor);
        return logo;
    }

''' + s[j:]

# sidebar for wide screens
rep("    private void showBrowse() {\n", '''    private LinearLayout rail(int tab) {
        LinearLayout r = vertical();
        r.setBackground(UI.glass(this, 26, UI.CARD, UI.EDGE_SOFT));
        int p = UI.dp(this, 14);
        r.setPadding(p, p, p, p);
        LinearLayout lg = logo(20f, false);
        lg.setPadding(UI.dp(this, 4), UI.dp(this, 4), 0, UI.dp(this, 14));
        r.addView(lg);
        String[] names = {"Browse", "Plan", "Quiz", "Saved", "Progress", "Settings"};
        int[] ids = {BROWSE, PLAN, QUIZ, SAVED, PROGRESS, SETTINGS};
        for (int i = 0; i < names.length; i++) {
            int id = ids[i];
            r.addView(railItem(names[i], id == tab, () -> go(id)));
        }
        return r;
    }

    private TextView railItem(String text, boolean on, Runnable click) {
        TextView t = UI.label(this, text, 17, on ? UI.ONACC : UI.TEXT, false);
        t.setTypeface(Fonts.bold());
        t.setGravity(Gravity.CENTER_VERTICAL);
        t.setPadding(UI.dp(this, 16), UI.dp(this, 12), UI.dp(this, 16), UI.dp(this, 12));
        if (on) {
            t.setBackground(UI.gradientTag(this, 16));
        }
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 6);
        t.setLayoutParams(lp);
        t.setOnClickListener(v -> click.run());
        return t;
    }

    private void showBrowse() {
''')

# Motion panel in Settings
rep('        LinearLayout theme = panel("THEME");\n', '''        LinearLayout motionPanel = panel("MOTION");
        LinearLayout mrow = new LinearLayout(this);
        mrow.setOrientation(LinearLayout.HORIZONTAL);
        mrow.addView(chip("On", UI.motion, () -> setMotion(true)));
        mrow.addView(chip("Off", !UI.motion, () -> setMotion(false)));
        motionPanel.addView(mrow);
        TextView mnote = UI.label(this,
                "Animated background, screen transitions and press effects.", 14, UI.MUTED, false);
        mnote.setPadding(0, UI.dp(this, 8), 0, 0);
        motionPanel.addView(mnote);
        body.addView(motionPanel);

        LinearLayout theme = panel("THEME");
''')
rep("    private void setTheme(boolean dark) {\n", '''    private void setMotion(boolean on) {
        accounts.setMotion(on);
        UI.motion = on;
        circuit.invalidate();
        showSettings();
    }

    private void setTheme(boolean dark) {
''')
open(d + "MainActivity.java", "w").write(s)
PY

echo "Stage 6 done. Now run: bash android/build.sh"
