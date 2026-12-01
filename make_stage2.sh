#!/bin/bash
# Stage 2: real fonts, articles from articles.json, Browse + search + categories + reader.
set -e
cd "$(dirname "$0")"
D=android/src/org/searchit/mobile
mkdir -p "$D"

cat > "$D/Fonts.java" <<'EOF'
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
EOF

cat > "$D/Store.java" <<'EOF'
package org.searchit.mobile;

import android.content.Context;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/** Reads the learning articles from assets/articles.json. */
final class Store {

    static final class Article {
        String title = "";
        String category = "";
        String description = "";
        final List<String[]> sections = new ArrayList<>(); // {title, content}
        final List<String> refs = new ArrayList<>();
        String haystack = "";                              // lower-case text used by search
    }

    static List<Article> load(Context c) {
        List<Article> out = new ArrayList<>();
        try {
            InputStream in = c.getAssets().open("articles.json");
            ByteArrayOutputStream bo = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) {
                bo.write(buf, 0, n);
            }
            in.close();
            JSONArray arr = new JSONArray(bo.toString("UTF-8"));
            for (int i = 0; i < arr.length(); i++) {
                JSONObject o = arr.getJSONObject(i);
                Article a = new Article();
                a.title = o.optString("title");
                a.category = o.optString("category");
                a.description = o.optString("description");
                StringBuilder h = new StringBuilder();
                h.append(a.title).append(' ').append(a.category).append(' ').append(a.description);
                JSONArray s = o.optJSONArray("sections");
                if (s != null) {
                    for (int j = 0; j < s.length(); j++) {
                        JSONObject so = s.getJSONObject(j);
                        String st = so.optString("title");
                        String sc = so.optString("content");
                        a.sections.add(new String[]{st, sc});
                        h.append(' ').append(st).append(' ').append(sc);
                    }
                }
                JSONArray r = o.optJSONArray("references");
                if (r != null) {
                    for (int k = 0; k < r.length(); k++) {
                        a.refs.add(String.valueOf(r.get(k)));
                    }
                }
                a.haystack = h.toString().toLowerCase();
                out.add(a);
            }
        } catch (Exception e) {
            // an empty list is shown if the file cannot be read
        }
        return out;
    }

    static List<String> categories(List<Article> all) {
        List<String> cats = new ArrayList<>();
        for (Article a : all) {
            if (!cats.contains(a.category)) {
                cats.add(a.category);
            }
        }
        return cats;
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
EOF

cat > "$D/UI.java" <<'EOF'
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
EOF

cat > "$D/MainActivity.java" <<'EOF'
package org.searchit.mobile;

import android.app.Activity;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/** Stage 2: Browse (search + categories) and the article reader. */
public class MainActivity extends Activity {

    private List<Store.Article> all = new ArrayList<>();
    private FrameLayout stage;
    private String query = "";
    private String category = "All";
    private boolean reading = false;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(0xFF070A14);
        getWindow().setNavigationBarColor(0xFF070A14);
        Fonts.load(this);
        all = Store.load(this);

        FrameLayout root = new FrameLayout(this);
        root.addView(new CircuitView(this));
        stage = new FrameLayout(this);
        root.addView(stage, new FrameLayout.LayoutParams(-1, -1));
        setContentView(root);
        showBrowse();
    }

    @Override
    public void onBackPressed() {
        if (reading) {
            showBrowse();
        } else {
            super.onBackPressed();
        }
    }

    /** Centers content in a column no wider than 760dp so tablets look tidy. */
    private LinearLayout column() {
        LinearLayout col = new LinearLayout(this);
        col.setOrientation(LinearLayout.VERTICAL);
        int pad = UI.dp(this, 20);
        col.setPadding(pad, pad, pad, pad);
        return col;
    }

    private void putColumn(View v) {
        stage.removeAllViews();
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                Math.min(UI.dp(this, 760), getResources().getDisplayMetrics().widthPixels), -1);
        lp.gravity = Gravity.CENTER_HORIZONTAL;
        stage.addView(v, lp);
    }

    // ---------------------------------------------------------------- Browse

    private void showBrowse() {
        reading = false;
        LinearLayout col = column();

        // logo
        LinearLayout logo = new LinearLayout(this);
        logo.setOrientation(LinearLayout.HORIZONTAL);
        logo.setGravity(Gravity.CENTER_VERTICAL);
        TextView name = UI.label(this, "SEARCH", 26, UI.TEXT, true);
        TextView tag = UI.label(this, "IT", 22, 0xFF070A14, true);
        tag.setBackground(UI.gradientTag(this, 10));
        tag.setPadding(UI.dp(this, 10), UI.dp(this, 2), UI.dp(this, 10), UI.dp(this, 2));
        LinearLayout.LayoutParams tagLp = new LinearLayout.LayoutParams(-2, -2);
        tagLp.leftMargin = UI.dp(this, 10);
        logo.addView(name);
        logo.addView(tag, tagLp);
        col.addView(logo);

        TextView sub = UI.label(this, "IT learning and resource discovery", 15, UI.MUTED, false);
        sub.setPadding(0, UI.dp(this, 4), 0, UI.dp(this, 14));
        col.addView(sub);

        // search box
        EditText box = new EditText(this);
        box.setHint("Search topics, terms, sections...");
        box.setHintTextColor(0xFF5F7090);
        box.setTextColor(UI.TEXT);
        box.setTypeface(Fonts.body());
        box.setTextSize(TypedValue.COMPLEX_UNIT_SP, 17);
        box.setSingleLine(true);
        box.setText(query);
        box.setBackground(UI.glass(this, 16, 0x14FFFFFF, 0x4046C8FF));
        box.setPadding(UI.dp(this, 16), UI.dp(this, 12), UI.dp(this, 16), UI.dp(this, 12));
        col.addView(box, new LinearLayout.LayoutParams(-1, -2));

        // category chips
        HorizontalScrollView chipScroll = new HorizontalScrollView(this);
        chipScroll.setHorizontalScrollBarEnabled(false);
        LinearLayout chips = new LinearLayout(this);
        chips.setOrientation(LinearLayout.HORIZONTAL);
        chipScroll.addView(chips);
        LinearLayout.LayoutParams chipsLp = new LinearLayout.LayoutParams(-1, -2);
        chipsLp.topMargin = UI.dp(this, 12);
        col.addView(chipScroll, chipsLp);

        TextView count = UI.label(this, "", 14, UI.MUTED, false);
        count.setPadding(UI.dp(this, 2), UI.dp(this, 12), 0, UI.dp(this, 6));
        col.addView(count);

        ScrollView scroll = new ScrollView(this);
        scroll.setVerticalScrollBarEnabled(false);
        LinearLayout list = new LinearLayout(this);
        list.setOrientation(LinearLayout.VERTICAL);
        scroll.addView(list);
        col.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1f));

        List<String> cats = new ArrayList<>();
        cats.add("All");
        cats.addAll(Store.categories(all));
        Runnable[] refresh = new Runnable[1];
        refresh[0] = () -> {
            chips.removeAllViews();
            for (String c : cats) {
                chips.addView(chip(c, c.equals(category), () -> {
                    category = c;
                    refresh[0].run();
                }));
            }
            fillList(list, count);
        };
        refresh[0].run();

        box.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int b, int c) { }
            @Override public void onTextChanged(CharSequence s, int a, int b, int c) { }
            @Override public void afterTextChanged(Editable e) {
                query = e.toString().trim().toLowerCase();
                fillList(list, count);
            }
        });

        putColumn(col);
    }

    private TextView chip(String text, boolean on, Runnable click) {
        TextView t = UI.label(this, text, 15, on ? 0xFF070A14 : UI.TEXT, false);
        t.setTypeface(Fonts.bold());
        t.setPadding(UI.dp(this, 16), UI.dp(this, 7), UI.dp(this, 16), UI.dp(this, 7));
        t.setBackground(on ? UI.gradientTag(this, 20) : UI.glass(this, 20, 0x14FFFFFF, 0x3346C8FF));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2);
        lp.rightMargin = UI.dp(this, 8);
        t.setLayoutParams(lp);
        t.setOnClickListener(v -> click.run());
        return t;
    }

    private void fillList(LinearLayout list, TextView count) {
        list.removeAllViews();
        int shown = 0;
        for (Store.Article a : all) {
            if (!category.equals("All") && !a.category.equals(category)) {
                continue;
            }
            if (!query.isEmpty() && !a.haystack.contains(query)) {
                continue;
            }
            shown++;
            list.addView(card(a));
        }
        count.setText(shown + (shown == 1 ? " topic" : " topics"));
        if (shown == 0) {
            TextView none = UI.label(this, "No topics match your search.", 17, UI.MUTED, false);
            none.setPadding(UI.dp(this, 4), UI.dp(this, 20), 0, 0);
            list.addView(none);
        }
    }

    private View card(Store.Article a) {
        LinearLayout c = new LinearLayout(this);
        c.setOrientation(LinearLayout.VERTICAL);
        c.setBackground(UI.glass(this, 18, 0x14FFFFFF, 0x2646C8FF));
        int p = UI.dp(this, 16);
        c.setPadding(p, p, p, p);

        TextView cat = UI.label(this, a.category.toUpperCase(), 12, UI.ACCENT, false);
        cat.setTypeface(Fonts.bold());
        TextView title = UI.label(this, a.title, 20, UI.TEXT, false);
        title.setTypeface(Fonts.bold());
        title.setPadding(0, UI.dp(this, 2), 0, UI.dp(this, 4));
        TextView desc = UI.label(this, a.description, 15, UI.MUTED, false);
        desc.setMaxLines(2);
        desc.setEllipsize(android.text.TextUtils.TruncateAt.END);
        c.addView(cat);
        c.addView(title);
        c.addView(desc);

        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 10);
        c.setLayoutParams(lp);
        c.setOnClickListener(v -> showReader(a));
        return c;
    }

    // ---------------------------------------------------------------- Reader

    private void showReader(Store.Article a) {
        reading = true;
        LinearLayout col = column();

        TextView back = UI.label(this, "<  Back to Browse", 16, UI.ACCENT, false);
        back.setTypeface(Fonts.bold());
        back.setPadding(0, 0, 0, UI.dp(this, 12));
        back.setOnClickListener(v -> showBrowse());
        col.addView(back);

        ScrollView scroll = new ScrollView(this);
        scroll.setVerticalScrollBarEnabled(false);
        LinearLayout body = new LinearLayout(this);
        body.setOrientation(LinearLayout.VERTICAL);
        int p = UI.dp(this, 20);
        body.setPadding(p, p, p, p);
        body.setBackground(UI.glass(this, 20, 0x14FFFFFF, 0x2646C8FF));
        scroll.addView(body);
        col.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1f));

        TextView cat = UI.label(this, a.category.toUpperCase(), 13, UI.ACCENT, false);
        cat.setTypeface(Fonts.bold());
        body.addView(cat);
        TextView title = UI.label(this, a.title, 24, UI.TEXT, true);
        title.setPadding(0, UI.dp(this, 4), 0, UI.dp(this, 8));
        body.addView(title);
        TextView desc = UI.label(this, a.description, 17, UI.MUTED, false);
        desc.setLineSpacing(0f, 1.1f);
        body.addView(desc);

        for (String[] s : a.sections) {
            TextView st = UI.label(this, s[0], 20, UI.ACCENT, false);
            st.setTypeface(Fonts.bold());
            st.setPadding(0, UI.dp(this, 20), 0, UI.dp(this, 4));
            body.addView(st);
            TextView sc = UI.label(this, s[1], 17, UI.TEXT, false);
            sc.setLineSpacing(0f, 1.2f);
            body.addView(sc);
        }

        if (!a.refs.isEmpty()) {
            TextView rt = UI.label(this, "References", 20, UI.VIOLET, false);
            rt.setTypeface(Fonts.bold());
            rt.setPadding(0, UI.dp(this, 24), 0, UI.dp(this, 4));
            body.addView(rt);
            for (String r : a.refs) {
                TextView rv = UI.label(this, r, 15, UI.MUTED, false);
                rv.setPadding(0, UI.dp(this, 3), 0, UI.dp(this, 3));
                body.addView(rv);
            }
        }

        putColumn(col);
        scroll.post(() -> scroll.scrollTo(0, 0));
    }
}
EOF

echo "Stage 2 files created in android/src. Now run: bash android/build.sh"
