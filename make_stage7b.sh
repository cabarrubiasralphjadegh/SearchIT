#!/bin/bash
# Stage 7B: full sidebar (Home, Plan, Quiz, Favorites, History, Progress, Profile, About, Settings),
# History, Profile and About screens, and section tabs inside articles.
set -e
cd "$(dirname "$0")"
D=android/src/org/searchit/mobile
[ -f "$D/IconView.java" ] || { echo "Run make_stage7a.sh first"; exit 1; }

python3 - <<'PYEOF'
d = 'android/src/org/searchit/mobile/'

# ------------------------------------------------------------- Progress: history
p = d + 'Progress.java'
s = open(p).read()
if 'historyList' not in s:
    add = '''    /** Remembers an opened article, newest first, at most 30. */
    void addHistory(String title) {
        List<String> l = historyList();
        l.remove(title);
        l.add(0, title);
        while (l.size() > 30) {
            l.remove(l.size() - 1);
        }
        sp.edit().putString("history", TextUtils.join("\\n", l)).apply();
    }

    List<String> historyList() {
        List<String> l = new ArrayList<>();
        String s = sp.getString("history", "");
        if (!s.isEmpty()) {
            for (String x : s.split("\\n")) {
                l.add(x);
            }
        }
        return l;
    }

    void clearHistory() {
        sp.edit().remove("history").apply();
    }

'''
    s = s.replace('    int goal() {', add + '    int goal() {', 1)
    open(p, 'w').write(s)
    print('progress: history added')

# ------------------------------------------------------------------- MainActivity
p = d + 'MainActivity.java'
s = open(p).read()

# ids and the shared menu lists
if 'NAV_NAMES' not in s:
    s = s.replace('PLAN = 4, SAVED = 5, PROGRESS = 6, QUIZ = 7;',
        '''PLAN = 4, SAVED = 5, PROGRESS = 6, QUIZ = 7, HISTORY = 8, PROFILE = 9, ABOUT = 10;
    private static final String[] NAV_NAMES = {"Home", "Plan", "Quiz", "Favorites", "History",
            "Progress", "Profile", "About", "Settings"};
    private static final int[] NAV_IDS = {BROWSE, PLAN, QUIZ, SAVED, HISTORY, PROGRESS, PROFILE,
            ABOUT, SETTINGS};''', 1)
    print('ids added')

# go()
if 'showHistory();' not in s:
    s = s.replace('''        } else if (tab == SETTINGS) {
            showSettings();
        } else {
            showBrowse();
        }
    }''', '''        } else if (tab == SETTINGS) {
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
    }''', 1)
    print('go patched')

# bottom bar: scrollable, all nine items
a = s.index('    private void addNav(LinearLayout col, int tab) {')
b = s.index('    private TextView navItem(')
if 'HorizontalScrollView hs = new HorizontalScrollView(this);\n        hs.setHorizontalScrollBarEnabled(false);\n        hs.setBackground' not in s:
    s = s[:a] + '''    private void addNav(LinearLayout col, int tab) {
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
            TextView t = navItem(NAV_NAMES[i], id == tab, () -> go(id));
            t.setLayoutParams(new LinearLayout.LayoutParams(-2, -2));
            t.setPadding(UI.dp(this, 16), UI.dp(this, 10), UI.dp(this, 16), UI.dp(this, 10));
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

''' + s[b:]
    print('addNav replaced')

# sidebar uses the same list and is a little tighter
old = '''        String[] names = {"Browse", "Plan", "Quiz", "Saved", "Progress", "Settings"};
        int[] ids = {BROWSE, PLAN, QUIZ, SAVED, PROGRESS, SETTINGS};
        for (int i = 0; i < names.length; i++) {
            int id = ids[i];
            r.addView(railItem('''
if old in s:
    s = s.replace(old, '''        String[] names = NAV_NAMES;
        int[] ids = NAV_IDS;
        for (int i = 0; i < names.length; i++) {
            int id = ids[i];
            r.addView(railItem(''', 1)
    print('rail patched')
s = s.replace('t.setPadding(UI.dp(this, 16), UI.dp(this, 12), UI.dp(this, 16), UI.dp(this, 12));\n        if (on) {\n            t.setBackground(UI.gradientTag(this, 16));',
              't.setPadding(UI.dp(this, 16), UI.dp(this, 9), UI.dp(this, 16), UI.dp(this, 9));\n        if (on) {\n            t.setBackground(UI.gradientTag(this, 16));')

# history is recorded when an article is opened
if 'prog.addHistory' not in s:
    s = s.replace('        prog.markRead(a.title);\n        showReader(a);', '        prog.markRead(a.title);\n        prog.addHistory(a.title);\n        showReader(a);', 1)
    print('history hook added')

# Favorites wording
s = s.replace('col.addView(heading("Saved"));', 'col.addView(heading("Favorites"));')
s = s.replace('"Articles you saved. Open any article and tap Save to add or remove it."',
              '"Articles you marked as favorites. Open any article and tap Save to add or remove it."')

# article tabs: show one section at a time
a = s.find('        for (String[] s : a.sections) {')
endmark = '        addNav(col, origin);\n        putColumn(col, 760);\n        scroll.post(() -> scroll.scrollTo(0, 0));'
b = s.find(endmark)
if a != -1 and b != -1 and 'sectionTabs' not in s:
    s = s[:a] + '''        // sectionTabs: "All" plus one tab for each section of the article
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

''' + s[b:]
    print('reader tabs added')

# new screens
if 'private void showHistory()' not in s:
    screens = '''    // ------------------------------------------------- History, Profile, About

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
                "Final project for Programming 1 (Java), BSIT.\\nDeveloper: Ralph Jade L. Cabarrubias",
                16, UI.MUTED, false));
        body.addView(proj);
        addNav(col, ABOUT);
        putColumn(col, 760);
    }

'''
    mark = '    // -------------------------------------------------------------- Settings'
    s = s.replace(mark, screens + mark, 1)
    print('screens added')

open(p, 'w').write(s)
PYEOF

echo "Stage 7B applied. Now run: bash android/build.sh"
