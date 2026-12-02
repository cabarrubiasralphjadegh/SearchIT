#!/bin/bash
# Stage 3: login / create account, bottom menu, Settings with Dark and Light themes.
set -e
cd "$(dirname "$0")"
D=android/src/org/searchit/mobile
mkdir -p "$D"

cat > "$D/UI.java" <<'EOF'
package org.searchit.mobile;

import android.content.Context;
import android.graphics.drawable.GradientDrawable;
import android.util.TypedValue;
import android.widget.TextView;

/** Shared colors and small helpers so every screen has the same minimalist glass look. */
final class UI {
    static boolean dark = true;
    static int TEXT, MUTED, ACCENT, VIOLET, CARD, EDGE, EDGE_SOFT, ONACC, HINT, BG, BAD;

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

/** The circuit-board background used behind every screen (Dark or Light). */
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
        int[] bg = UI.dark
                ? new int[]{0xFF070A14, 0xFF0B1020, 0xFF0E1226}
                : new int[]{0xFFF6FAFF, 0xFFEAF1FB, 0xFFDCE7F6};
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
        for (float[] p : traces) {
            Path path = new Path();
            path.moveTo(p[0], p[1]);
            for (int k = 2; k < p.length; k += 2) {
                path.lineTo(p[k], p[k + 1]);
            }
            paint.setColor(line);
            canvas.drawPath(path, paint);
            paint.setColor(dot);
            canvas.drawCircle(p[0], p[1], 4f * density, paint);
            canvas.drawCircle(p[p.length - 2], p[p.length - 1], 4f * density, paint);
        }
    }
}
EOF

cat > "$D/Accounts.java" <<'EOF'
package org.searchit.mobile;

import android.content.Context;
import android.content.SharedPreferences;
import android.util.Base64;
import java.security.MessageDigest;
import java.security.SecureRandom;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/** Accounts kept on the device. Passwords are never stored: only a salted PBKDF2 hash. */
final class Accounts {
    private static final int ROUNDS = 120000;
    private final SharedPreferences sp;

    Accounts(Context c) {
        sp = c.getSharedPreferences("searchit_accounts", Context.MODE_PRIVATE);
    }

    private static String key(String user) {
        return user.trim().toLowerCase();
    }

    private static byte[] hash(String pass, byte[] salt) {
        try {
            PBEKeySpec spec = new PBEKeySpec(pass.toCharArray(), salt, ROUNDS, 256);
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                    .generateSecret(spec).getEncoded();
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    /** Returns an error message, or null when the account was created. */
    String register(String user, String pass) {
        String name = user.trim();
        if (name.length() < 3) {
            return "Username must be at least 3 characters.";
        }
        if (!name.matches("[A-Za-z0-9_.]+")) {
            return "Username can use letters, numbers, _ and . only.";
        }
        if (pass.length() < 6) {
            return "Password must be at least 6 characters.";
        }
        if (sp.contains("h_" + key(name))) {
            return "That username is already taken.";
        }
        byte[] salt = new byte[16];
        new SecureRandom().nextBytes(salt);
        sp.edit()
                .putString("n_" + key(name), name)
                .putString("s_" + key(name), Base64.encodeToString(salt, Base64.NO_WRAP))
                .putString("h_" + key(name), Base64.encodeToString(hash(pass, salt), Base64.NO_WRAP))
                .apply();
        return null;
    }

    /** Returns the saved username when the password is right, otherwise null. */
    String login(String user, String pass) {
        String k = key(user);
        String s = sp.getString("s_" + k, null);
        String h = sp.getString("h_" + k, null);
        if (s == null || h == null) {
            return null;
        }
        byte[] got = hash(pass, Base64.decode(s, Base64.NO_WRAP));
        boolean ok = MessageDigest.isEqual(got, Base64.decode(h, Base64.NO_WRAP));
        return ok ? sp.getString("n_" + k, user.trim()) : null;
    }

    String current() { return sp.getString("current", null); }
    void setCurrent(String name) { sp.edit().putString("current", name).apply(); }
    void logout() { sp.edit().remove("current").apply(); }
    boolean dark() { return sp.getBoolean("dark", true); }
    void setDark(boolean d) { sp.edit().putBoolean("dark", d).apply(); }
}
EOF

cat > "$D/MainActivity.java" <<'EOF'
package org.searchit.mobile;

import android.app.Activity;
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

/** Stage 3: login, bottom menu (Browse / Settings), article reader and Dark/Light themes. */
public class MainActivity extends Activity {

    private static final int LOGIN = 0, BROWSE = 1, READER = 2, SETTINGS = 3;

    private Accounts accounts;
    private List<Store.Article> all = new ArrayList<>();
    private CircuitView circuit;
    private FrameLayout stage;
    private String query = "";
    private String category = "All";
    private int screen = LOGIN;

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

        if (accounts.current() != null) {
            showBrowse();
        } else {
            showLogin(false);
        }
    }

    @Override
    public void onBackPressed() {
        if (screen == READER || screen == SETTINGS) {
            showBrowse();
        } else {
            super.onBackPressed();
        }
    }

    /** Colors the status bar and navigation bar to match the theme. */
    private void paintBars() {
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

        LinearLayout card = new LinearLayout(this);
        card.setOrientation(LinearLayout.VERTICAL);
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
        int p = UI.dp(this, 6);
        nav.setPadding(p, p, p, p);
        nav.addView(navItem("Browse", tab == BROWSE, () -> showBrowse()));
        nav.addView(navItem("Settings", tab == SETTINGS, () -> showSettings()));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.topMargin = UI.dp(this, 10);
        col.addView(nav, lp);
    }

    private TextView navItem(String text, boolean on, Runnable click) {
        TextView t = UI.label(this, text, 17, on ? UI.ONACC : UI.TEXT, false);
        t.setTypeface(Fonts.bold());
        t.setGravity(Gravity.CENTER);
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
        c.setBackground(UI.glass(this, 18, UI.CARD, UI.EDGE_SOFT));
        int p = UI.dp(this, 16);
        c.setPadding(p, p, p, p);

        TextView cat = UI.label(this, a.category.toUpperCase(), 12, UI.ACCENT, false);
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
        c.setOnClickListener(v -> showReader(a));
        return c;
    }

    // ---------------------------------------------------------------- Reader

    private void showReader(Store.Article a) {
        screen = READER;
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
        body.setBackground(UI.glass(this, 20, UI.CARD, UI.EDGE_SOFT));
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

        addNav(col, BROWSE);
        putColumn(col, 760);
        scroll.post(() -> scroll.scrollTo(0, 0));
    }

    // -------------------------------------------------------------- Settings

    private LinearLayout panel(String heading) {
        LinearLayout p = new LinearLayout(this);
        p.setOrientation(LinearLayout.VERTICAL);
        p.setBackground(UI.glass(this, 20, UI.CARD, UI.EDGE_SOFT));
        int pad = UI.dp(this, 18);
        p.setPadding(pad, pad, pad, pad);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 12);
        p.setLayoutParams(lp);
        TextView h = UI.label(this, heading, 13, UI.ACCENT, false);
        h.setTypeface(Fonts.bold());
        h.setPadding(0, 0, 0, UI.dp(this, 8));
        p.addView(h);
        return p;
    }

    private void showSettings() {
        screen = SETTINGS;
        LinearLayout col = column();
        TextView title = UI.label(this, "Settings", 26, UI.TEXT, true);
        title.setPadding(0, 0, 0, UI.dp(this, 14));
        col.addView(title);

        ScrollView scroll = new ScrollView(this);
        scroll.setVerticalScrollBarEnabled(false);
        LinearLayout body = new LinearLayout(this);
        body.setOrientation(LinearLayout.VERTICAL);
        scroll.addView(body);
        col.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1f));

        LinearLayout acc = panel("ACCOUNT");
        String who = accounts.current() == null ? "" : accounts.current();
        acc.addView(UI.label(this, "Signed in as " + who, 18, UI.TEXT, false));
        TextView out = UI.label(this, "Log out", 17, UI.BAD, false);
        out.setTypeface(Fonts.bold());
        out.setGravity(Gravity.CENTER);
        out.setBackground(UI.glass(this, 14, UI.CARD, UI.BAD));
        out.setPadding(0, UI.dp(this, 11), 0, UI.dp(this, 11));
        LinearLayout.LayoutParams outLp = new LinearLayout.LayoutParams(-1, -2);
        outLp.topMargin = UI.dp(this, 12);
        out.setLayoutParams(outLp);
        out.setOnClickListener(v -> {
            accounts.logout();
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

    private void setTheme(boolean dark) {
        accounts.setDark(dark);
        UI.apply(dark);
        paintBars();
        showSettings();
    }
}
EOF

echo "Stage 3 files created. Now run: bash android/build.sh"
