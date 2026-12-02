#!/bin/bash
# Stage 5: Quiz (140 questions), fix for the grey Light/Dark background, 6-tab menu.
# Run it from the main folder (the one that contains QuizBank.java).
set -e
cd "$(dirname "$0")"
D=android/src/org/searchit/mobile
[ -f QuizBank.java ] || { echo "QuizBank.java not found in this folder"; exit 1; }
[ -f "$D/MainActivity.java" ] || { echo "Run make_stage4.sh first"; exit 1; }

# the quiz questions are the same file the desktop app uses
sed 's/^package org.example;/package org.searchit.mobile;/' QuizBank.java > "$D/QuizBank.java"

python3 - <<'PY'
d = "android/src/org/searchit/mobile/"

def patch(name, pairs):
    s = open(d + name).read()
    for old, new in pairs:
        if new in s:
            continue
        if old not in s:
            raise SystemExit("PATCH FAILED in " + name + ": " + old[:50])
        s = s.replace(old, new, 1)
    open(d + name, "w").write(s)

# 1. background bug: the paint kept a half-transparent color from the last frame
patch("CircuitView.java", [(
    "        canvas.drawColor(UI.BG);\n",
    "        canvas.drawColor(UI.BG);\n        paint.setColor(0xFFFFFFFF);\n        paint.setAlpha(255);\n")])

# 2. a green color for correct answers
patch("UI.java", [
    ("BG, BAD;", "BG, BAD, GOOD;"),
    ("BAD = 0xFFFF7A90;", "BAD = 0xFFFF7A90;\n            GOOD = 0xFF4ADE80;"),
    ("BAD = 0xFFC62847;", "BAD = 0xFFC62847;\n            GOOD = 0xFF15803D;"),
])

# 3. remember quiz results
patch("Progress.java", [(
    "    /** Forgets read articles",
    "    void quizDone(int score) {\n"
    "        int best = Math.max(score, sp.getInt(\"q_best\", 0));\n"
    "        sp.edit().putInt(\"q_best\", best).putInt(\"q_rounds\", sp.getInt(\"q_rounds\", 0) + 1).apply();\n"
    "    }\n\n"
    "    int quizBest() {\n        return sp.getInt(\"q_best\", 0);\n    }\n\n"
    "    int quizRounds() {\n        return sp.getInt(\"q_rounds\", 0);\n    }\n\n"
    "    /** Forgets read articles")])

QUIZ = '''    // ------------------------------------------------------------------ Quiz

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

'''

patch("MainActivity.java", [
    ("PLAN = 4, SAVED = 5, PROGRESS = 6;", "PLAN = 4, SAVED = 5, PROGRESS = 6, QUIZ = 7;"),
    ("    private int origin = BROWSE;\n",
     "    private int origin = BROWSE;\n    private List<QuizBank.Q> quiz;\n    private int qi = 0;\n"
     "    private int qscore = 0;\n    private String quizCat = \"All\";\n"),
    ("        } else if (tab == SETTINGS) {\n            showSettings();\n",
     "        } else if (tab == QUIZ) {\n            showQuiz();\n        } else if (tab == SETTINGS) {\n            showSettings();\n"),
    ('String[] names = {"Browse", "Plan", "Saved", "Progress", "Settings"};\n        int[] ids = {BROWSE, PLAN, SAVED, PROGRESS, SETTINGS};',
     'String[] names = {"Browse", "Plan", "Quiz", "Saved", "Progress", "Settings"};\n        int[] ids = {BROWSE, PLAN, QUIZ, SAVED, PROGRESS, SETTINGS};'),
    ("UI.label(this, text, 14, on ? UI.ONACC : UI.TEXT, false);", "UI.label(this, text, 13, on ? UI.ONACC : UI.TEXT, false);"),
    ("    // -------------------------------------------------------------- Settings\n",
     QUIZ + "    // -------------------------------------------------------------- Settings\n"),
])
PY

echo "Stage 5 done. Now run: bash android/build.sh"
