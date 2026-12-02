#!/bin/bash
# Stage 4: reading progress, Saved, Study plan, Progress screen, 5-item menu, reset in Settings.
set -e
cd "$(dirname "$0")"
D=android/src/org/searchit/mobile
mkdir -p "$D"

# make the background fully opaque in Light mode too
python3 - <<'PY'
p = "android/src/org/searchit/mobile/CircuitView.java"
s = open(p).read()
if "canvas.drawColor(UI.BG);" not in s:
    s = s.replace("        paint.setStyle(Paint.Style.FILL);\n        paint.setShader(new LinearGradient(",
                  "        canvas.drawColor(UI.BG);\n        paint.setStyle(Paint.Style.FILL);\n        paint.setShader(new LinearGradient(", 1)
    open(p, "w").write(s)
PY

cat > "$D/Progress.java" <<'EOF'
package org.searchit.mobile;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Remembers, for one user, which articles were read (and the day they were first read),
 * which were saved with the star, and the daily reading goal.
 */
final class Progress {
    private final SharedPreferences sp;

    Progress(Context c, String user) {
        sp = c.getSharedPreferences("searchit_progress_" + user.trim().toLowerCase(),
                Context.MODE_PRIVATE);
    }

    private static String today() {
        return LocalDate.now().toString();
    }

    /** Counts an article as read. Safe to call every time it is opened. */
    void markRead(String title) {
        if (!sp.contains("r_" + title)) {
            sp.edit().putString("r_" + title, today()).apply();
        }
    }

    boolean isRead(String title) {
        return sp.contains("r_" + title);
    }

    int readCount(List<Store.Article> all) {
        int n = 0;
        for (Store.Article a : all) {
            if (isRead(a.title)) {
                n++;
            }
        }
        return n;
    }

    int readToday(List<Store.Article> all) {
        int n = 0;
        String d = today();
        for (Store.Article a : all) {
            if (d.equals(sp.getString("r_" + a.title, null))) {
                n++;
            }
        }
        return n;
    }

    int readInCategory(List<Store.Article> all, String category) {
        int n = 0;
        for (Store.Article a : all) {
            if (a.category.equals(category) && isRead(a.title)) {
                n++;
            }
        }
        return n;
    }

    /** Articles read for the first time on each of the last n days, oldest first. */
    int[] readsPerDay(List<Store.Article> all, int n) {
        int[] out = new int[n];
        LocalDate now = LocalDate.now();
        for (Store.Article a : all) {
            String d = sp.getString("r_" + a.title, null);
            if (d == null) {
                continue;
            }
            try {
                long ago = ChronoUnit.DAYS.between(LocalDate.parse(d), now);
                if (ago >= 0 && ago < n) {
                    out[(int) (n - 1 - ago)]++;
                }
            } catch (Exception e) {
                // ignore a damaged date
            }
        }
        return out;
    }

    /** Days in a row (ending today or yesterday) with at least one article read. */
    int streak(List<Store.Article> all) {
        Set<String> days = new HashSet<>();
        for (Store.Article a : all) {
            String d = sp.getString("r_" + a.title, null);
            if (d != null) {
                days.add(d);
            }
        }
        LocalDate d = LocalDate.now();
        if (!days.contains(d.toString())) {
            d = d.minusDays(1);
        }
        int s = 0;
        while (days.contains(d.toString())) {
            s++;
            d = d.minusDays(1);
        }
        return s;
    }

    List<String> savedList() {
        List<String> l = new ArrayList<>();
        String s = sp.getString("saved", "");
        if (!s.isEmpty()) {
            for (String x : s.split("\n")) {
                l.add(x);
            }
        }
        return l;
    }

    boolean isSaved(String title) {
        return savedList().contains(title);
    }

    /** Saves or un-saves an article. Returns true if it is now saved. */
    boolean toggleSaved(String title) {
        List<String> l = savedList();
        boolean now;
        if (l.contains(title)) {
            l.remove(title);
            now = false;
        } else {
            l.add(title);
            now = true;
        }
        sp.edit().putString("saved", TextUtils.join("\n", l)).apply();
        return now;
    }

    int goal() {
        return sp.getInt("goal", 3);
    }

    void setGoal(int g) {
        sp.edit().putInt("goal", g).apply();
    }

    /** Forgets read articles, reading days, saved articles and the goal. */
    void reset() {
        sp.edit().clear().apply();
    }
}
EOF

cat > "$D/BarsView.java" <<'EOF'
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
EOF

cat > "$D/MainActivity.java" <<'EOF'
package org.searchit.mobile;

import android.app.Activity;
import android.app.AlertDialog;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.text.InputType;
import android.text.TextUtils;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/** Stage 4: Browse, reader with Save, Study plan, Saved, Progress, Settings, login. */
public class MainActivity extends Activity {

    private static final int LOGIN = 0, BROWSE = 1, READER = 2, SETTINGS = 3,
            PLAN = 4, SAVED = 5, PROGRESS = 6;

    private Accounts accounts;
    private Progress prog;
    private List<Store.Article> all = new ArrayList<>();
    private CircuitView circuit;
    private FrameLayout stage;
    private String query = "";
    private String category = "All";
    private int screen = LOGIN;
    private int origin = BROWSE;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        accounts = new Accounts(this);
        UI.apply(accounts.dark());
        Fonts.load(this);
        all = Store.load(this);

        FrameLayout root = new FrameLayout(this);
        circuit = new CircuitView(this);
        root.addView(circuit);
        stage = new FrameLayout(this);
        root.addView(stage, new FrameLayout.LayoutParams(-1, -1));
        setContentView(root);
        getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
        paintBars();

        String who = accounts.current();
        if (who != null) {
            prog = new Progress(this, who);
            showBrowse();
        } else {
            showLogin(false);
        }
    }

    @Override
    public void onBackPressed() {
        if (screen == READER) {
            go(origin);
        } else if (screen != BROWSE && screen != LOGIN) {
            showBrowse();
        } else {
            super.onBackPressed();
        }
    }

    private void go(int tab) {
        if (tab == PLAN) {
            showPlan();
        } else if (tab == SAVED) {
            showSaved();
        } else if (tab == PROGRESS) {
            showProgress();
        } else if (tab == SETTINGS) {
            showSettings();
        } else {
            showBrowse();
        }
    }

    /** Colors the status bar, navigation bar and window to match the theme. */
    private void paintBars() {
        getWindow().setBackgroundDrawable(new ColorDrawable(UI.BG));
        getWindow().setStatusBarColor(UI.BG);
        getWindow().setNavigationBarColor(UI.BG);
        int flags = UI.dark ? 0
                : (View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR | View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR);
        getWindow().getDecorView().setSystemUiVisibility(flags);
        circuit.invalidate();
    }

    private LinearLayout column() {
        LinearLayout col = new LinearLayout(this);
        col.setOrientation(LinearLayout.VERTICAL);
        int pad = UI.dp(this, 20);
        col.setPadding(pad, pad, pad, pad);
        return col;
    }

    /** Puts a screen in the middle, no wider than maxDp, so tablets look tidy. */
    private void putColumn(View v, int maxDp) {
        stage.removeAllViews();
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                Math.min(UI.dp(this, maxDp), getResources().getDisplayMetrics().widthPixels), -1);
        lp.gravity = Gravity.CENTER_HORIZONTAL;
        stage.addView(v, lp);
    }

    private ScrollView scrollIn(LinearLayout col, LinearLayout body) {
        ScrollView scroll = new ScrollView(this);
        scroll.setVerticalScrollBarEnabled(false);
        scroll.addView(body);
        col.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1f));
        return scroll;
    }

    private LinearLayout vertical() {
        LinearLayout l = new LinearLayout(this);
        l.setOrientation(LinearLayout.VERTICAL);
        return l;
    }

    private LinearLayout logo() {
        LinearLayout logo = new LinearLayout(this);
        logo.setOrientation(LinearLayout.HORIZONTAL);
        logo.setGravity(Gravity.CENTER_VERTICAL);
        TextView name = UI.label(this, "SEARCH", 26, UI.TEXT, true);
        TextView tag = UI.label(this, "IT", 22, UI.ONACC, true);
        tag.setBackground(UI.gradientTag(this, 10));
        tag.setPadding(UI.dp(this, 10), UI.dp(this, 2), UI.dp(this, 10), UI.dp(this, 2));
        LinearLayout.LayoutParams tagLp = new LinearLayout.LayoutParams(-2, -2);
        tagLp.leftMargin = UI.dp(this, 10);
        logo.addView(name);
        logo.addView(tag, tagLp);
        return logo;
    }

    private TextView heading(String text) {
        TextView t = UI.label(this, text, 26, UI.TEXT, true);
        t.setPadding(0, 0, 0, UI.dp(this, 4));
        return t;
    }

    private TextView subtitle(String text) {
        TextView t = UI.label(this, text, 15, UI.MUTED, false);
        t.setPadding(0, 0, 0, UI.dp(this, 14));
        return t;
    }

    // ----------------------------------------------------------------- Login

    private EditText field(String hint, boolean password) {
        EditText e = new EditText(this);
        e.setHint(hint);
        e.setHintTextColor(UI.HINT);
        e.setTextColor(UI.TEXT);
        e.setTextSize(TypedValue.COMPLEX_UNIT_SP, 17);
        e.setSingleLine(true);
        e.setInputType(password
                ? (InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD)
                : (InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS));
        e.setTypeface(Fonts.body());
        e.setBackground(UI.glass(this, 14, UI.CARD, UI.EDGE));
        e.setPadding(UI.dp(this, 16), UI.dp(this, 12), UI.dp(this, 16), UI.dp(this, 12));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 10);
        e.setLayoutParams(lp);
        return e;
    }

    private TextView button(String text, Runnable click) {
        TextView b = UI.label(this, text, 18, UI.ONACC, false);
        b.setTypeface(Fonts.bold());
        b.setGravity(Gravity.CENTER);
        b.setBackground(UI.gradientTag(this, 14));
        b.setPadding(0, UI.dp(this, 12), 0, UI.dp(this, 12));
        b.setOnClickListener(v -> click.run());
        return b;
    }

    private void showLogin(boolean register) {
        screen = LOGIN;
        ScrollView sv = new ScrollView(this);
        sv.setFillViewport(true);
        sv.setVerticalScrollBarEnabled(false);
        LinearLayout col = column();
        col.setGravity(Gravity.CENTER);
        sv.addView(col);

        col.addView(logo());
        TextView sub = UI.label(this, "IT learning and resource discovery", 15, UI.MUTED, false);
        sub.setPadding(0, UI.dp(this, 6), 0, UI.dp(this, 22));
        col.addView(sub);

        LinearLayout card = vertical();
        card.setBackground(UI.glass(this, 22, UI.CARD, UI.EDGE));
        int p = UI.dp(this, 22);
        card.setPadding(p, p, p, p);
        col.addView(card, new LinearLayout.LayoutParams(-1, -2));

        TextView title = UI.label(this, register ? "Create account" : "Sign in", 20, UI.TEXT, true);
        title.setPadding(0, 0, 0, UI.dp(this, 14));
        card.addView(title);

        EditText user = field("Username", false);
        EditText pass = field("Password", true);
        EditText confirm = register ? field("Confirm password", true) : null;
        card.addView(user);
        card.addView(pass);
        if (confirm != null) {
            card.addView(confirm);
        }

        TextView error = UI.label(this, "", 15, UI.BAD, false);
        error.setPadding(UI.dp(this, 2), 0, 0, UI.dp(this, 8));
        card.addView(error);

        card.addView(button(register ? "Create account" : "Sign in", () -> {
            String u = user.getText().toString().trim();
            String pw = pass.getText().toString();
            String name = null;
            String err = null;
            if (u.isEmpty() || pw.isEmpty()) {
                err = "Enter your username and password.";
            } else if (register) {
                if (!pw.equals(confirm.getText().toString())) {
                    err = "Passwords do not match.";
                } else {
                    err = accounts.register(u, pw);
                    name = u;
                }
            } else {
                name = accounts.login(u, pw);
                if (name == null) {
                    err = "Wrong username or password.";
                }
            }
            if (err != null) {
                error.setText(err);
                return;
            }
            accounts.setCurrent(name);
            prog = new Progress(this, name);
            query = "";
            category = "All";
            showBrowse();
        }));

        TextView switcher = UI.label(this,
                register ? "Already have an account? Sign in" : "New here? Create an account",
                16, UI.ACCENT, false);
        switcher.setTypeface(Fonts.bold());
        switcher.setGravity(Gravity.CENTER);
        switcher.setPadding(0, UI.dp(this, 16), 0, UI.dp(this, 4));
        switcher.setOnClickListener(v -> showLogin(!register));
        card.addView(switcher);

        putColumn(sv, 460);
    }

    // ------------------------------------------------------------------- Nav

    private void addNav(LinearLayout col, int tab) {
        LinearLayout nav = new LinearLayout(this);
        nav.setOrientation(LinearLayout.HORIZONTAL);
        nav.setBackground(UI.glass(this, 26, UI.CARD, UI.EDGE_SOFT));
        int p = UI.dp(this, 5);
        nav.setPadding(p, p, p, p);
        String[] names = {"Browse", "Plan", "Saved", "Progress", "Settings"};
        int[] ids = {BROWSE, PLAN, SAVED, PROGRESS, SETTINGS};
        for (int i = 0; i < names.length; i++) {
            int id = ids[i];
            nav.addView(navItem(names[i], id == tab, () -> go(id)));
        }
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.topMargin = UI.dp(this, 10);
        col.addView(nav, lp);
    }

    private TextView navItem(String text, boolean on, Runnable click) {
        TextView t = UI.label(this, text, 14, on ? UI.ONACC : UI.TEXT, false);
        t.setTypeface(Fonts.bold());
        t.setGravity(Gravity.CENTER);
        t.setSingleLine(true);
        t.setPadding(0, UI.dp(this, 10), 0, UI.dp(this, 10));
        if (on) {
            t.setBackground(UI.gradientTag(this, 20));
        }
        t.setLayoutParams(new LinearLayout.LayoutParams(0, -2, 1f));
        t.setOnClickListener(v -> click.run());
        return t;
    }

    // ---------------------------------------------------------------- Browse

    private void showBrowse() {
        screen = BROWSE;
        LinearLayout col = column();

        col.addView(logo());
        TextView sub = UI.label(this, "IT learning and resource discovery", 15, UI.MUTED, false);
        sub.setPadding(0, UI.dp(this, 4), 0, UI.dp(this, 14));
        col.addView(sub);

        EditText box = new EditText(this);
        box.setHint("Search topics, terms, sections...");
        box.setHintTextColor(UI.HINT);
        box.setTextColor(UI.TEXT);
        box.setTypeface(Fonts.body());
        box.setTextSize(TypedValue.COMPLEX_UNIT_SP, 17);
        box.setSingleLine(true);
        box.setText(query);
        box.setBackground(UI.glass(this, 16, UI.CARD, UI.EDGE));
        box.setPadding(UI.dp(this, 16), UI.dp(this, 12), UI.dp(this, 16), UI.dp(this, 12));
        col.addView(box, new LinearLayout.LayoutParams(-1, -2));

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

        LinearLayout list = vertical();
        scrollIn(col, list);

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

        box.addTextChangedListener(new QueryWatcher(text -> {
            query = text.trim().toLowerCase();
            fillList(list, count);
        }));

        addNav(col, BROWSE);
        putColumn(col, 760);
    }

    private TextView chip(String text, boolean on, Runnable click) {
        TextView t = UI.label(this, text, 15, on ? UI.ONACC : UI.TEXT, false);
        t.setTypeface(Fonts.bold());
        t.setPadding(UI.dp(this, 16), UI.dp(this, 7), UI.dp(this, 16), UI.dp(this, 7));
        t.setBackground(on ? UI.gradientTag(this, 20) : UI.glass(this, 20, UI.CARD, UI.EDGE_SOFT));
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
            list.addView(card(a, BROWSE));
        }
        count.setText(shown + (shown == 1 ? " topic" : " topics"));
        if (shown == 0) {
            TextView none = UI.label(this, "No topics match your search.", 17, UI.MUTED, false);
            none.setPadding(UI.dp(this, 4), UI.dp(this, 20), 0, 0);
            list.addView(none);
        }
    }

    /** One article card. `from` is the screen to come back to from the reader. */
    private View card(Store.Article a, int from) {
        LinearLayout c = vertical();
        c.setBackground(UI.glass(this, 18, UI.CARD, UI.EDGE_SOFT));
        int p = UI.dp(this, 16);
        c.setPadding(p, p, p, p);

        String tag = a.category.toUpperCase() + (prog.isRead(a.title) ? "   |   READ" : "");
        TextView cat = UI.label(this, tag, 12, UI.ACCENT, false);
        cat.setTypeface(Fonts.bold());
        TextView title = UI.label(this, a.title, 20, UI.TEXT, false);
        title.setTypeface(Fonts.bold());
        title.setPadding(0, UI.dp(this, 2), 0, UI.dp(this, 4));
        TextView desc = UI.label(this, a.description, 15, UI.MUTED, false);
        desc.setMaxLines(2);
        desc.setEllipsize(TextUtils.TruncateAt.END);
        c.addView(cat);
        c.addView(title);
        c.addView(desc);

        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 10);
        c.setLayoutParams(lp);
        c.setOnClickListener(v -> openArticle(a, from));
        return c;
    }

    private void openArticle(Store.Article a, int from) {
        origin = from;
        prog.markRead(a.title);
        showReader(a);
    }

    // ---------------------------------------------------------------- Reader

    private void styleSave(TextView t, boolean saved) {
        t.setText(saved ? "Saved" : "+ Save");
        t.setTextColor(saved ? UI.ONACC : UI.ACCENT);
        t.setBackground(saved ? UI.gradientTag(this, 16) : UI.glass(this, 16, UI.CARD, UI.EDGE));
    }

    private void showReader(Store.Article a) {
        screen = READER;
        LinearLayout col = column();

        LinearLayout top = new LinearLayout(this);
        top.setOrientation(LinearLayout.HORIZONTAL);
        top.setGravity(Gravity.CENTER_VERTICAL);
        TextView back = UI.label(this, "<  Back", 16, UI.ACCENT, false);
        back.setTypeface(Fonts.bold());
        back.setOnClickListener(v -> go(origin));
        top.addView(back, new LinearLayout.LayoutParams(0, -2, 1f));
        TextView save = UI.label(this, "", 15, UI.ACCENT, false);
        save.setTypeface(Fonts.bold());
        save.setPadding(UI.dp(this, 16), UI.dp(this, 7), UI.dp(this, 16), UI.dp(this, 7));
        styleSave(save, prog.isSaved(a.title));
        save.setOnClickListener(v -> styleSave(save, prog.toggleSaved(a.title)));
        top.addView(save, new LinearLayout.LayoutParams(-2, -2));
        LinearLayout.LayoutParams topLp = new LinearLayout.LayoutParams(-1, -2);
        topLp.bottomMargin = UI.dp(this, 12);
        col.addView(top, topLp);

        LinearLayout body = vertical();
        int p = UI.dp(this, 20);
        body.setPadding(p, p, p, p);
        body.setBackground(UI.glass(this, 20, UI.CARD, UI.EDGE_SOFT));
        ScrollView scroll = scrollIn(col, body);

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

        addNav(col, origin);
        putColumn(col, 760);
        scroll.post(() -> scroll.scrollTo(0, 0));
    }

    // ------------------------------------------------------------ Study plan

    /** A thin progress bar. frac is between 0 and 1. */
    private View bar(float frac) {
        float f = Math.max(0f, Math.min(1f, frac));
        LinearLayout track = new LinearLayout(this);
        track.setOrientation(LinearLayout.HORIZONTAL);
        track.setBackground(UI.glass(this, 6, UI.CARD, UI.EDGE_SOFT));
        if (f > 0f) {
            View fill = new View(this);
            fill.setBackground(UI.gradientTag(this, 6));
            track.addView(fill, new LinearLayout.LayoutParams(0, -1, f));
        }
        track.addView(new View(this), new LinearLayout.LayoutParams(0, -1, 1f - f));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, UI.dp(this, 10));
        lp.topMargin = UI.dp(this, 8);
        track.setLayoutParams(lp);
        return track;
    }

    private LinearLayout panel(String heading) {
        LinearLayout p = vertical();
        p.setBackground(UI.glass(this, 20, UI.CARD, UI.EDGE_SOFT));
        int pad = UI.dp(this, 18);
        p.setPadding(pad, pad, pad, pad);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 12);
        p.setLayoutParams(lp);
        TextView h = UI.label(this, heading, 13, UI.ACCENT, false);
        h.setTypeface(Fonts.bold());
        h.setPadding(0, 0, 0, UI.dp(this, 6));
        p.addView(h);
        return p;
    }

    private void showPlan() {
        screen = PLAN;
        LinearLayout col = column();
        col.addView(heading("Study plan"));
        col.addView(subtitle("Pick how much you want to read today and Search IT lines it up for you."));

        HorizontalScrollView goals = new HorizontalScrollView(this);
        goals.setHorizontalScrollBarEnabled(false);
        LinearLayout goalRow = new LinearLayout(this);
        goalRow.setOrientation(LinearLayout.HORIZONTAL);
        goals.addView(goalRow);
        int goal = prog.goal();
        for (int n : new int[]{1, 2, 3, 5}) {
            goalRow.addView(chip(n + (n == 1 ? " article" : " articles"), n == goal, () -> {
                prog.setGoal(n);
                showPlan();
            }));
        }
        LinearLayout.LayoutParams gl = new LinearLayout.LayoutParams(-1, -2);
        gl.bottomMargin = UI.dp(this, 12);
        col.addView(goals, gl);

        LinearLayout body = vertical();
        scrollIn(col, body);

        int done = prog.readToday(all);
        LinearLayout top = panel("TODAY'S GOAL");
        String line = Math.min(done, goal) + " of " + goal + " articles done"
                + (done >= goal ? "  -  goal reached!" : "");
        top.addView(UI.label(this, line, 19, UI.TEXT, false));
        top.addView(bar(done / (float) goal));
        body.addView(top);

        // unread articles, one category at a time so the plan is varied
        List<Store.Article> pool = new ArrayList<>();
        for (Store.Article a : all) {
            if (!prog.isRead(a.title)) {
                pool.add(a);
            }
        }
        List<Store.Article> plan = new ArrayList<>();
        List<String> used = new ArrayList<>();
        while (plan.size() < goal && !pool.isEmpty()) {
            Store.Article pick = null;
            for (Store.Article a : pool) {
                if (!used.contains(a.category)) {
                    pick = a;
                    break;
                }
            }
            if (pick == null) {
                used.clear();
                pick = pool.get(0);
            }
            used.add(pick.category);
            plan.add(pick);
            pool.remove(pick);
        }
        if (plan.isEmpty()) {
            body.addView(UI.label(this, "You have read every article. Amazing work!", 18, UI.TEXT, false));
        } else {
            TextView next = UI.label(this, "UP NEXT", 13, UI.ACCENT, false);
            next.setTypeface(Fonts.bold());
            next.setPadding(UI.dp(this, 2), UI.dp(this, 4), 0, UI.dp(this, 8));
            body.addView(next);
            for (Store.Article a : plan) {
                body.addView(card(a, PLAN));
            }
        }
        addNav(col, PLAN);
        putColumn(col, 760);
    }

    // ----------------------------------------------------------------- Saved

    private void showSaved() {
        screen = SAVED;
        LinearLayout col = column();
        col.addView(heading("Saved"));
        col.addView(subtitle("Articles you saved. Open any article and tap Save to add or remove it."));
        LinearLayout body = vertical();
        scrollIn(col, body);

        boolean any = false;
        for (String t : prog.savedList()) {
            for (Store.Article a : all) {
                if (a.title.equals(t)) {
                    body.addView(card(a, SAVED));
                    any = true;
                }
            }
        }
        if (!any) {
            LinearLayout empty = panel("NOTHING SAVED YET");
            TextView msg = UI.label(this,
                    "Open an article from Browse or the Study plan and tap + Save to keep it here.",
                    16, UI.MUTED, false);
            empty.addView(msg);
            body.addView(empty);
        }
        addNav(col, SAVED);
        putColumn(col, 760);
    }

    // -------------------------------------------------------------- Progress

    private View tile(String value, String caption) {
        LinearLayout t = vertical();
        t.setGravity(Gravity.CENTER_HORIZONTAL);
        t.setBackground(UI.glass(this, 18, UI.CARD, UI.EDGE_SOFT));
        int p = UI.dp(this, 14);
        t.setPadding(p, p, p, p);
        t.addView(UI.label(this, value, 28, UI.ACCENT, true));
        TextView c = UI.label(this, caption, 14, UI.MUTED, false);
        c.setGravity(Gravity.CENTER);
        t.addView(c);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, -2, 1f);
        lp.rightMargin = UI.dp(this, 8);
        t.setLayoutParams(lp);
        return t;
    }

    private void showProgress() {
        screen = PROGRESS;
        LinearLayout col = column();
        col.addView(heading("Progress"));
        col.addView(subtitle("Your reading so far, saved on this device."));
        LinearLayout body = vertical();
        scrollIn(col, body);

        LinearLayout tiles = new LinearLayout(this);
        tiles.setOrientation(LinearLayout.HORIZONTAL);
        int read = prog.readCount(all);
        int streak = prog.streak(all);
        tiles.addView(tile(read + " / " + all.size(), "articles read"));
        tiles.addView(tile(String.valueOf(prog.readToday(all)), "read today"));
        tiles.addView(tile(streak + (streak == 1 ? " day" : " days"), "reading streak"));
        LinearLayout.LayoutParams tl = new LinearLayout.LayoutParams(-1, -2);
        tl.bottomMargin = UI.dp(this, 12);
        body.addView(tiles, tl);

        LinearLayout act = panel("ARTICLES READ - LAST 14 DAYS");
        act.addView(new BarsView(this, prog.readsPerDay(all, 14)),
                new LinearLayout.LayoutParams(-1, UI.dp(this, 110)));
        body.addView(act);

        LinearLayout cats = panel("BY CATEGORY");
        for (String c : Store.categories(all)) {
            int total = 0;
            for (Store.Article a : all) {
                if (a.category.equals(c)) {
                    total++;
                }
            }
            int got = prog.readInCategory(all, c);
            LinearLayout row = new LinearLayout(this);
            row.setOrientation(LinearLayout.HORIZONTAL);
            TextView n = UI.label(this, c, 16, UI.TEXT, false);
            row.addView(n, new LinearLayout.LayoutParams(0, -2, 1f));
            row.addView(UI.label(this, got + " / " + total, 16, UI.MUTED, false));
            LinearLayout.LayoutParams rl = new LinearLayout.LayoutParams(-1, -2);
            rl.topMargin = UI.dp(this, 8);
            cats.addView(row, rl);
            cats.addView(bar(total == 0 ? 0f : got / (float) total));
        }
        body.addView(cats);
        addNav(col, PROGRESS);
        putColumn(col, 760);
    }

    // -------------------------------------------------------------- Settings

    private void showSettings() {
        screen = SETTINGS;
        LinearLayout col = column();
        col.addView(heading("Settings"));
        LinearLayout body = vertical();
        scrollIn(col, body);

        LinearLayout acc = panel("ACCOUNT");
        String who = accounts.current() == null ? "" : accounts.current();
        acc.addView(UI.label(this, "Signed in as " + who, 18, UI.TEXT, false));
        TextView out = outline("Log out", UI.BAD);
        out.setOnClickListener(v -> {
            accounts.logout();
            prog = null;
            query = "";
            category = "All";
            showLogin(false);
        });
        acc.addView(out);
        body.addView(acc);

        LinearLayout theme = panel("THEME");
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.addView(chip("Dark", UI.dark, () -> setTheme(true)));
        row.addView(chip("Light", !UI.dark, () -> setTheme(false)));
        theme.addView(row);
        body.addView(theme);

        LinearLayout data = panel("DATA");
        data.addView(UI.label(this,
                "Clears your read articles, streak, saved list and daily goal. Your account stays.",
                15, UI.MUTED, false));
        TextView reset = outline("Reset progress", UI.BAD);
        reset.setOnClickListener(v -> new AlertDialog.Builder(this)
                .setTitle("Reset progress?")
                .setMessage("This clears your read articles, streak and saved list.")
                .setPositiveButton("Reset", (d, w) -> {
                    prog.reset();
                    showSettings();
                })
                .setNegativeButton("Cancel", null)
                .show());
        data.addView(reset);
        body.addView(data);

        LinearLayout about = panel("ABOUT");
        TextView t1 = UI.label(this, "Search IT 1.0", 18, UI.TEXT, false);
        t1.setTypeface(Fonts.bold());
        about.addView(t1);
        TextView t2 = UI.label(this,
                "A Java-based IT learning and resource discovery platform with "
                        + all.size() + " articles across " + Store.categories(all).size()
                        + " categories.", 15, UI.MUTED, false);
        t2.setPadding(0, UI.dp(this, 4), 0, 0);
        about.addView(t2);
        body.addView(about);

        addNav(col, SETTINGS);
        putColumn(col, 760);
    }

    private TextView outline(String text, int color) {
        TextView t = UI.label(this, text, 17, color, false);
        t.setTypeface(Fonts.bold());
        t.setGravity(Gravity.CENTER);
        t.setBackground(UI.glass(this, 14, UI.CARD, color));
        t.setPadding(0, UI.dp(this, 11), 0, UI.dp(this, 11));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.topMargin = UI.dp(this, 12);
        t.setLayoutParams(lp);
        return t;
    }

    private void setTheme(boolean dark) {
        accounts.setDark(dark);
        UI.apply(dark);
        paintBars();
        showSettings();
    }
}
EOF

echo "Stage 4 files created. Now run: bash android/build.sh"
