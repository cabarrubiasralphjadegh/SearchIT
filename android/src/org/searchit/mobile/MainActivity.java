package org.searchit.mobile;

import android.app.Activity;
import android.app.AlertDialog;
import android.graphics.drawable.ColorDrawable;
import android.content.res.Configuration;
import android.os.Bundle;
import android.text.InputType;
import android.text.TextUtils;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.animation.AlphaAnimation;
import android.view.animation.Animation;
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
            PLAN = 4, SAVED = 5, PROGRESS = 6, QUIZ = 7, HISTORY = 8, PROFILE = 9, ABOUT = 10;
    private static final String[] NAV_NAMES = {"Home", "Plan", "Quiz", "Favorites", "History",
            "Progress", "Profile", "About", "Settings"};
    private static final int[] NAV_IDS = {BROWSE, PLAN, QUIZ, SAVED, HISTORY, PROGRESS, PROFILE,
            ABOUT, SETTINGS};
    private static final String[] NAV_ICONS = {"home", "plan", "quiz", "star", "clock", "chart",
            "user", "info", "gear"};

    private Accounts accounts;
    private Progress prog;
    private List<Store.Article> all = new ArrayList<>();
    private CircuitView circuit;
    private FrameLayout stage;
    private String query = "";
    private String category = "All";
    private int screen = LOGIN;
    private int origin = BROWSE;
    private List<QuizBank.Q> quiz;
    private int qi = 0;
    private int qscore = 0;
    private String quizCat = "All";
    private Store.Article curArticle;
    private int navTab = 0;
    private boolean loginRegister = false;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        accounts = new Accounts(this);
        UI.apply(accounts.dark());
        UI.motion = accounts.motion();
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
        } else if (tab == QUIZ) {
            showQuiz();
        } else if (tab == SETTINGS) {
            showSettings();
        } else if (tab == HISTORY) {
            showHistory();
        } else if (tab == PROFILE) {
            showProfile();
        } else if (tab == ABOUT) {
            showAbout();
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

    private boolean isWide() {
        return getResources().getConfiguration().screenWidthDp >= 840;
    }

    /** Puts a screen in the middle, no wider than maxDp. On wide screens a sidebar sits on the left. */
    private void putColumn(View v, int maxDp) {
        stage.removeAllViews();
        boolean side = navTab != 0 && isWide();
        int railW = UI.dp(this, 232);
        int left = side ? railW + UI.dp(this, 32) : 0;
        FrameLayout holder = new FrameLayout(this);
        CappedFrame cap = new CappedFrame(this, UI.dp(this, maxDp));
        cap.addView(v, new FrameLayout.LayoutParams(-1, -1));
        FrameLayout.LayoutParams cp = new FrameLayout.LayoutParams(-1, -1);
        cp.gravity = Gravity.CENTER_HORIZONTAL;
        holder.addView(cap, cp);
        FrameLayout.LayoutParams hp = new FrameLayout.LayoutParams(-1, -1);
        hp.leftMargin = left;
        stage.addView(holder, hp);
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
        v.setTranslationX(UI.dp(this, 48));
        v.animate().alpha(1f).translationX(0f).setDuration(320)
                .setInterpolator(new android.view.animation.DecelerateInterpolator(1.6f)).start();
        ScrollView sv = firstScroll(v);
        if (sv != null && sv.getChildCount() > 0 && sv.getChildAt(0) instanceof ViewGroup) {
            ViewGroup g = (ViewGroup) sv.getChildAt(0);
            int n = Math.min(g.getChildCount(), 9);
            for (int i = 0; i < n; i++) {
                View c = g.getChildAt(i);
                c.setAlpha(0f);
                c.setTranslationY(UI.dp(this, 14));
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
        if (screen == LOGIN) {
            showLogin(loginRegister);
            return;
        }
        if (prog == null) {
            return;
        }
        if (screen == READER && curArticle != null) {
            showReader(curArticle);
        } else if (!(screen == QUIZ && quiz != null)) {
            go(screen);
        }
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

    private LinearLayout logo(float sp, boolean mark) {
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

    /** A password box with a show/hide eye on its right edge. */
    private FrameLayout passField(EditText e) {
        FrameLayout f = new FrameLayout(this);
        LinearLayout.LayoutParams flp = new LinearLayout.LayoutParams(-1, -2);
        flp.bottomMargin = UI.dp(this, 10);
        f.setLayoutParams(flp);
        e.setLayoutParams(new FrameLayout.LayoutParams(-1, -2));
        e.setPadding(UI.dp(this, 16), UI.dp(this, 12), UI.dp(this, 52), UI.dp(this, 12));
        f.addView(e);
        IconView eye = new IconView(this, "eye");
        FrameLayout.LayoutParams elp = new FrameLayout.LayoutParams(UI.dp(this, 26), UI.dp(this, 26));
        elp.gravity = Gravity.END | Gravity.CENTER_VERTICAL;
        elp.rightMargin = UI.dp(this, 14);
        boolean[] shown = {false};
        eye.setOnClickListener(v -> {
            shown[0] = !shown[0];
            int pos = Math.max(0, e.getSelectionStart());
            if (shown[0]) {
                e.setTransformationMethod(android.text.method.HideReturnsTransformationMethod.getInstance());
            } else {
                e.setTransformationMethod(android.text.method.PasswordTransformationMethod.getInstance());
            }
            e.setSelection(Math.min(pos, e.getText().length()));
            eye.setKind(shown[0] ? "eyeoff" : "eye");
        });
        f.addView(eye, elp);
        return f;
    }

    private void showLogin(boolean register) {
        screen = LOGIN;
        loginRegister = register;
        boolean wide = isWide();
        ScrollView sv = new ScrollView(this);
        sv.setFillViewport(true);
        sv.setVerticalScrollBarEnabled(false);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(wide ? LinearLayout.HORIZONTAL : LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        int pad = UI.dp(this, 20);
        root.setPadding(pad, pad, pad, pad);
        sv.addView(root);

        LinearLayout brand = vertical();
        brand.setGravity(Gravity.CENTER);
        int bs = UI.dp(this, wide ? 150 : 96);
        brand.addView(new MarkView(this), new LinearLayout.LayoutParams(bs, bs));
        LinearLayout lg = logo(wide ? 36f : 28f, false);
        lg.setPadding(0, UI.dp(this, 8), 0, 0);
        brand.addView(lg);
        TextView tag = UI.label(this, "Search. Learn. Discover.", 17, UI.MUTED, false);
        tag.setGravity(Gravity.CENTER);
        tag.setPadding(0, UI.dp(this, 6), 0, UI.dp(this, wide ? 0 : 20));
        brand.addView(tag);
        if (wide) {
            root.addView(brand, new LinearLayout.LayoutParams(0, -2, 1f));
        } else {
            root.addView(brand, new LinearLayout.LayoutParams(-1, -2));
        }

        LinearLayout card = vertical();
        card.setBackground(UI.glass(this, 22, UI.CARD, UI.EDGE));
        int p = UI.dp(this, 22);
        card.setPadding(p, p, p, p);
        if (wide) {
            root.addView(card, new LinearLayout.LayoutParams(UI.dp(this, 440), -2));
            root.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 0.35f));
        } else {
            root.addView(card, new LinearLayout.LayoutParams(Math.min(UI.dp(this, 460),
                    getResources().getDisplayMetrics().widthPixels - 2 * pad), -2));
        }

        LinearLayout tabs = new LinearLayout(this);
        tabs.setOrientation(LinearLayout.HORIZONTAL);
        tabs.setBackground(UI.glass(this, 24, UI.CARD, UI.EDGE_SOFT));
        int tp = UI.dp(this, 4);
        tabs.setPadding(tp, tp, tp, tp);
        tabs.addView(navItem("Login", !register, () -> {
            if (register) {
                showLogin(false);
            }
        }));
        tabs.addView(navItem("Register", register, () -> {
            if (!register) {
                showLogin(true);
            }
        }));
        LinearLayout.LayoutParams tabsLp = new LinearLayout.LayoutParams(-1, -2);
        tabsLp.bottomMargin = UI.dp(this, 16);
        card.addView(tabs, tabsLp);

        TextView title = UI.label(this, register ? "Create your account" : "Welcome back", 20, UI.TEXT, true);
        title.setPadding(0, 0, 0, UI.dp(this, 14));
        card.addView(title);

        EditText user = field("Username", false);
        EditText pass = field("Password", true);
        EditText confirm = register ? field("Confirm password", true) : null;
        card.addView(user);
        card.addView(passField(pass));
        if (confirm != null) {
            card.addView(passField(confirm));
        }

        TextView error = UI.label(this, "", 15, UI.BAD, false);
        error.setPadding(UI.dp(this, 2), 0, 0, UI.dp(this, 8));
        card.addView(error);

        card.addView(button(register ? "Create account" : "Login", () -> {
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

        putColumn(sv, 1100);
    }

    /** The Popular Topics row on the Home screen. Tapping a tile filters the list. */
    private View popularRow() {
        LinearLayout wrap = vertical();
        TextView head = UI.label(this, "Popular Topics", 17, UI.TEXT, true);
        head.setPadding(UI.dp(this, 2), UI.dp(this, 16), 0, UI.dp(this, 8));
        wrap.addView(head);
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        hs.addView(row);
        String[] names = {"Programming", "Networking", "Cybersecurity", "Database Management", "Web Development"};
        String[] shortNames = {"Programming", "Networking", "Cybersecurity", "Databases", "Web Dev"};
        String[] kinds = {"code", "network", "shield", "db", "web"};
        for (int i = 0; i < names.length; i++) {
            String full = names[i];
            boolean on = category.equals(full);
            LinearLayout t = vertical();
            t.setGravity(Gravity.CENTER_HORIZONTAL);
            t.setBackground(UI.glass(this, 16, UI.CARD, on ? UI.ACCENT : UI.EDGE_SOFT));
            t.setPadding(UI.dp(this, 8), UI.dp(this, 12), UI.dp(this, 8), UI.dp(this, 10));
            int is = UI.dp(this, 34);
            t.addView(new IconView(this, kinds[i]), new LinearLayout.LayoutParams(is, is));
            TextView l = UI.label(this, shortNames[i], 13, UI.TEXT, false);
            l.setTypeface(Fonts.bold());
            l.setSingleLine(true);
            l.setPadding(0, UI.dp(this, 6), 0, 0);
            t.addView(l);
            t.setOnClickListener(v -> {
                category = on ? "All" : full;
                showBrowse();
            });
            LinearLayout.LayoutParams tlp = new LinearLayout.LayoutParams(UI.dp(this, 104), -2);
            tlp.rightMargin = UI.dp(this, 10);
            row.addView(t, tlp);
        }
        wrap.addView(hs);
        return wrap;
    }

    // ------------------------------------------------------------------- Nav

    private void addNav(LinearLayout col, int tab) {
        navTab = tab;
        if (isWide()) {
            return;
        }
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        hs.setBackground(UI.glass(this, 26, UI.CARD, UI.EDGE_SOFT));
        LinearLayout nav = new LinearLayout(this);
        nav.setOrientation(LinearLayout.HORIZONTAL);
        int p = UI.dp(this, 5);
        nav.setPadding(p, p, p, p);
        View[] active = new View[1];
        for (int i = 0; i < NAV_NAMES.length; i++) {
            int id = NAV_IDS[i];
            View t = navIcon(NAV_NAMES[i], NAV_ICONS[i], id == tab, () -> go(id));
            nav.addView(t);
            if (id == tab) {
                active[0] = t;
            }
        }
        hs.addView(nav);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.topMargin = UI.dp(this, 10);
        col.addView(hs, lp);
        hs.post(() -> {
            if (active[0] != null) {
                hs.scrollTo(Math.max(0, active[0].getLeft() - UI.dp(this, 48)), 0);
            }
        });
    }

    private TextView navItem(String text, boolean on, Runnable click) {
        TextView t = UI.label(this, text, 13, on ? UI.ONACC : UI.TEXT, false);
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

    private LinearLayout rail(int tab) {
        LinearLayout r = vertical();
        r.setBackground(UI.glass(this, 26, UI.CARD, UI.EDGE_SOFT));
        int p = UI.dp(this, 14);
        r.setPadding(p, p, p, p);
        LinearLayout lg = logo(20f, false);
        lg.setPadding(UI.dp(this, 4), UI.dp(this, 4), 0, UI.dp(this, 14));
        r.addView(lg);
        String[] names = NAV_NAMES;
        int[] ids = NAV_IDS;
        for (int i = 0; i < names.length; i++) {
            int id = ids[i];
            r.addView(railItem(names[i], NAV_ICONS[i], id == tab, () -> go(id)));
        }
        return r;
    }

    private LinearLayout railItem(String text, String icon, boolean on, Runnable click) {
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

    private void showBrowse() {
        screen = BROWSE;
        LinearLayout col = column();

        col.addView(UI.label(this, "Welcome to", 16, UI.MUTED, false));
        col.addView(logo(28f, true));
        TextView sub = UI.label(this, "Explore the world of IT", 15, UI.MUTED, false);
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
        col.addView(popularRow());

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
        prog.addHistory(a.title);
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
        curArticle = a;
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

        // sectionTabs: "All" plus one tab for each section of the article
        HorizontalScrollView tabScroll = new HorizontalScrollView(this);
        tabScroll.setHorizontalScrollBarEnabled(false);
        LinearLayout tabRow = new LinearLayout(this);
        tabRow.setOrientation(LinearLayout.HORIZONTAL);
        tabScroll.addView(tabRow);
        LinearLayout.LayoutParams tabLp = new LinearLayout.LayoutParams(-1, -2);
        tabLp.topMargin = UI.dp(this, 14);
        body.addView(tabScroll, tabLp);
        LinearLayout sectionBox = vertical();
        body.addView(sectionBox);
        String[] picked = {"All"};
        Runnable[] show = new Runnable[1];
        show[0] = () -> {
            tabRow.removeAllViews();
            tabRow.addView(chip("All", picked[0].equals("All"), () -> {
                picked[0] = "All";
                show[0].run();
            }));
            for (String[] sec : a.sections) {
                String name = sec[0];
                tabRow.addView(chip(name, picked[0].equals(name), () -> {
                    picked[0] = name;
                    show[0].run();
                }));
            }
            sectionBox.removeAllViews();
            for (String[] sec : a.sections) {
                if (!picked[0].equals("All") && !picked[0].equals(sec[0])) {
                    continue;
                }
                TextView st = UI.label(this, sec[0], 20, UI.ACCENT, false);
                st.setTypeface(Fonts.bold());
                st.setPadding(0, UI.dp(this, 20), 0, UI.dp(this, 4));
                sectionBox.addView(st);
                TextView sc = UI.label(this, sec[1], 17, UI.TEXT, false);
                sc.setLineSpacing(0f, 1.2f);
                sectionBox.addView(sc);
            }
            if (picked[0].equals("All") && !a.refs.isEmpty()) {
                TextView rt = UI.label(this, "References", 20, UI.VIOLET, false);
                rt.setTypeface(Fonts.bold());
                rt.setPadding(0, UI.dp(this, 24), 0, UI.dp(this, 4));
                sectionBox.addView(rt);
                for (String r : a.refs) {
                    TextView rv = UI.label(this, r, 15, UI.MUTED, false);
                    rv.setPadding(0, UI.dp(this, 3), 0, UI.dp(this, 3));
                    sectionBox.addView(rv);
                }
            }
        };
        show[0].run();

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
        col.addView(heading("Favorites"));
        col.addView(subtitle("Articles you marked as favorites. Open any article and tap Save to add or remove it."));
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

    // ------------------------------------------------------------------ Quiz

    private TextView answerButton(String text) {
        TextView b = UI.label(this, text, 17, UI.TEXT, false);
        b.setTypeface(Fonts.bold());
        b.setBackground(UI.glass(this, 14, UI.CARD, UI.EDGE_SOFT));
        b.setPadding(UI.dp(this, 16), UI.dp(this, 13), UI.dp(this, 16), UI.dp(this, 13));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.bottomMargin = UI.dp(this, 10);
        b.setLayoutParams(lp);
        return b;
    }

    private void mark(TextView t, int color) {
        t.setBackground(UI.glass(this, 14, UI.CARD, color));
        t.setTextColor(color);
    }

    /** The quiz start screen: choose a topic and see the best score. */
    private void showQuiz() {
        screen = QUIZ;
        quiz = null;
        LinearLayout col = column();
        col.addView(heading("Quiz"));
        col.addView(subtitle(QuizBank.size() + " real questions in the bank. Each round asks "
                + QuizBank.ROUND + " at random. Pick the correct answer."));
        LinearLayout body = vertical();
        scrollIn(col, body);

        LinearLayout topic = panel("CHOOSE A TOPIC");
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        hs.addView(row);
        List<String> cats = new ArrayList<>();
        cats.add("All");
        cats.addAll(Store.categories(all));
        for (String c : cats) {
            row.addView(chip(c, c.equals(quizCat), () -> {
                quizCat = c;
                showQuiz();
            }));
        }
        topic.addView(hs);
        body.addView(topic);

        LinearLayout best = panel("YOUR BEST");
        int rounds = prog.quizRounds();
        String line = rounds == 0 ? "No rounds played yet"
                : prog.quizBest() + " / " + QuizBank.ROUND + "   (" + rounds
                + (rounds == 1 ? " round" : " rounds") + " played)";
        best.addView(UI.label(this, line, 19, UI.TEXT, false));
        body.addView(best);

        TextView start = button("Start quiz", () -> startQuiz());
        body.addView(start);
        addNav(col, QUIZ);
        putColumn(col, 760);
    }

    private void startQuiz() {
        String[] cats = quizCat.equals("All")
                ? Store.categories(all).toArray(new String[0])
                : new String[]{quizCat};
        quiz = QuizBank.pick(cats);
        qi = 0;
        qscore = 0;
        if (quiz.isEmpty()) {
            showQuiz();
        } else {
            showQuestion();
        }
    }

    private void showQuestion() {
        screen = QUIZ;
        if (quiz == null || qi >= quiz.size()) {
            showQuizResult();
            return;
        }
        QuizBank.Q q = quiz.get(qi);
        LinearLayout col = column();
        col.addView(heading("Quiz"));
        TextView where = UI.label(this, "Question " + (qi + 1) + " of " + quiz.size()
                + "   |   Score " + qscore, 15, UI.MUTED, false);
        col.addView(where);
        View progress = bar(qi / (float) quiz.size());
        col.addView(progress);
        LinearLayout body = vertical();
        body.setPadding(0, UI.dp(this, 14), 0, 0);
        scrollIn(col, body);

        LinearLayout card = panel(q.category.toUpperCase());
        TextView text = UI.label(this, q.text, 21, UI.TEXT, false);
        text.setTypeface(Fonts.bold());
        text.setLineSpacing(0f, 1.1f);
        card.addView(text);
        body.addView(card);

        String correct = q.answers[0];
        List<String> options = QuizBank.shuffled(q);
        TextView[] buttons = new TextView[options.size()];
        TextView why = UI.label(this, "", 16, UI.MUTED, false);
        why.setLineSpacing(0f, 1.15f);
        why.setPadding(UI.dp(this, 2), UI.dp(this, 4), 0, UI.dp(this, 10));
        boolean last = qi + 1 >= quiz.size();
        TextView next = button(last ? "See result" : "Next question", () -> {
            qi++;
            showQuestion();
        });
        next.setVisibility(View.GONE);
        boolean[] answered = new boolean[1];

        for (int i = 0; i < options.size(); i++) {
            String option = options.get(i);
            TextView b = answerButton(option);
            buttons[i] = b;
            b.setOnClickListener(v -> {
                if (answered[0]) {
                    return;
                }
                answered[0] = true;
                boolean right = option.equals(correct);
                if (right) {
                    qscore++;
                }
                for (TextView t : buttons) {
                    String s = t.getText().toString();
                    if (s.equals(correct)) {
                        mark(t, UI.GOOD);
                    } else if (t == b) {
                        mark(t, UI.BAD);
                    }
                }
                why.setText((right ? "Correct. " : "Not quite. ") + q.why);
                why.setTextColor(right ? UI.GOOD : UI.BAD);
                where.setText("Question " + (qi + 1) + " of " + quiz.size()
                        + "   |   Score " + qscore);
                next.setVisibility(View.VISIBLE);
            });
            body.addView(b);
        }
        body.addView(why);
        body.addView(next);
        addNav(col, QUIZ);
        putColumn(col, 760);
    }

    private void showQuizResult() {
        int total = quiz == null ? QuizBank.ROUND : quiz.size();
        prog.quizDone(qscore);
        LinearLayout col = column();
        col.addView(heading("Quiz"));
        LinearLayout body = vertical();
        body.setPadding(0, UI.dp(this, 14), 0, 0);
        scrollIn(col, body);

        LinearLayout res = panel("RESULT");
        res.addView(UI.label(this, qscore + " / " + total, 40, UI.ACCENT, true));
        String msg = qscore >= total * 0.8 ? "Excellent work!"
                : qscore >= total * 0.5 ? "Good effort. Review the articles you missed."
                : "Keep going. Read the articles, then retake the quiz.";
        TextView m = UI.label(this, msg, 18, UI.TEXT, false);
        m.setPadding(0, UI.dp(this, 6), 0, 0);
        res.addView(m);
        body.addView(res);

        body.addView(button("Retake quiz", () -> startQuiz()));
        TextView other = outline("Change topic", UI.ACCENT);
        other.setOnClickListener(v -> showQuiz());
        body.addView(other);
        addNav(col, QUIZ);
        putColumn(col, 760);
    }

    // ------------------------------------------------- History, Profile, About

    private void showHistory() {
        screen = HISTORY;
        LinearLayout col = column();
        col.addView(heading("History"));
        col.addView(subtitle("Articles you opened recently, newest first."));
        LinearLayout body = vertical();
        scrollIn(col, body);

        boolean any = false;
        for (String t : prog.historyList()) {
            for (Store.Article a : all) {
                if (a.title.equals(t)) {
                    body.addView(card(a, HISTORY));
                    any = true;
                }
            }
        }
        if (any) {
            TextView clear = outline("Clear history", UI.BAD);
            clear.setOnClickListener(v -> {
                prog.clearHistory();
                showHistory();
            });
            body.addView(clear);
        } else {
            LinearLayout empty = panel("NO HISTORY YET");
            empty.addView(UI.label(this,
                    "Articles you open will appear here so you can find them again quickly.",
                    16, UI.MUTED, false));
            body.addView(empty);
        }
        addNav(col, HISTORY);
        putColumn(col, 760);
    }

    private LinearLayout statRow(String label, String value) {
        LinearLayout r = new LinearLayout(this);
        r.setOrientation(LinearLayout.HORIZONTAL);
        r.setPadding(0, UI.dp(this, 8), 0, UI.dp(this, 8));
        r.addView(UI.label(this, label, 16, UI.MUTED, false), new LinearLayout.LayoutParams(0, -2, 1f));
        TextView v = UI.label(this, value, 18, UI.TEXT, false);
        v.setTypeface(Fonts.bold());
        r.addView(v);
        return r;
    }

    private void showProfile() {
        screen = PROFILE;
        LinearLayout col = column();
        col.addView(heading("Profile"));
        LinearLayout body = vertical();
        scrollIn(col, body);

        String who = accounts.current() == null ? "" : accounts.current();
        LinearLayout head = vertical();
        head.setGravity(Gravity.CENTER_HORIZONTAL);
        head.setPadding(0, UI.dp(this, 6), 0, UI.dp(this, 16));
        int size = UI.dp(this, 84);
        TextView avatar = UI.label(this, who.isEmpty() ? "?" : who.substring(0, 1).toUpperCase(),
                36, UI.ONACC, true);
        avatar.setGravity(Gravity.CENTER);
        avatar.setBackground(UI.gradientTag(this, 60));
        head.addView(avatar, new LinearLayout.LayoutParams(size, size));
        TextView name = UI.label(this, who, 22, UI.TEXT, true);
        name.setPadding(0, UI.dp(this, 10), 0, 0);
        name.setGravity(Gravity.CENTER);
        head.addView(name);
        body.addView(head);

        LinearLayout act = panel("MY ACTIVITY");
        act.addView(statRow("Articles read", prog.readCount(all) + " of " + all.size()));
        act.addView(statRow("Favorites", String.valueOf(prog.savedList().size())));
        act.addView(statRow("In history", String.valueOf(prog.historyList().size())));
        act.addView(statRow("Day streak", String.valueOf(prog.streak(all))));
        act.addView(statRow("Quizzes taken", String.valueOf(prog.quizRounds())));
        body.addView(act);

        TextView out = outline("Log out", UI.BAD);
        out.setOnClickListener(v -> {
            accounts.logout();
            prog = null;
            query = "";
            category = "All";
            showLogin(false);
        });
        body.addView(out);
        addNav(col, PROFILE);
        putColumn(col, 760);
    }

    private void showAbout() {
        screen = ABOUT;
        LinearLayout col = column();
        col.addView(heading("About"));
        LinearLayout body = vertical();
        scrollIn(col, body);

        LinearLayout intro = panel("SEARCH IT 1.0");
        LinearLayout lg = logo(24f, true);
        lg.setPadding(0, 0, 0, UI.dp(this, 8));
        intro.addView(lg);
        TextView d = UI.label(this,
                "A Java-based IT learning and resource discovery platform with " + all.size()
                        + " articles across " + Store.categories(all).size() + " categories.",
                16, UI.MUTED, false);
        d.setLineSpacing(0f, 1.1f);
        intro.addView(d);
        body.addView(intro);

        LinearLayout can = panel("WHAT YOU CAN DO");
        String[] items = {"Search topics, terms and sections", "Filter by category",
                "Read full articles, one section at a time", "Save favorites and see your history",
                "Follow a study plan and track your progress", "Take quizzes", "Use Dark or Light theme"};
        for (String it : items) {
            TextView t = UI.label(this, "+  " + it, 16, UI.TEXT, false);
            t.setPadding(0, UI.dp(this, 4), 0, UI.dp(this, 4));
            can.addView(t);
        }
        body.addView(can);

        LinearLayout built = panel("BUILT WITH");
        built.addView(UI.label(this,
                "Java, native Android with code-built screens. Accounts and progress are stored on this device only.",
                16, UI.MUTED, false));
        body.addView(built);

        LinearLayout proj = panel("PROJECT");
        proj.addView(UI.label(this,
                "Final project for Programming 1 (Java), BSIT.\nDeveloper: Ralph Jade L. Cabarrubias",
                16, UI.MUTED, false));
        body.addView(proj);
        addNav(col, ABOUT);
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

        LinearLayout motionPanel = panel("MOTION");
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

    private void setMotion(boolean on) {
        accounts.setMotion(on);
        UI.motion = on;
        circuit.invalidate();
        showSettings();
    }

    private void setTheme(boolean dark) {
        accounts.setDark(dark);
        UI.apply(dark);
        paintBars();
        showSettings();
    }
}
