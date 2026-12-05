#!/bin/bash
# Stage 7C: the layout adapts to any screen size and rotation (sidebar and content no longer
# overflow the window; the login screen rebuilds when the tablet is rotated or resized).
set -e
cd "$(dirname "$0")"
D=android/src/org/searchit/mobile
[ -f "$D/IconView.java" ] || { echo "Run the earlier stages first"; exit 1; }

python3 - <<'PYEOF'
d = 'android/src/org/searchit/mobile/'

open(d + 'CappedFrame.java', 'w').write('''package org.searchit.mobile;

import android.content.Context;
import android.widget.FrameLayout;

/** A frame that never grows wider than max pixels, however wide the screen is. */
final class CappedFrame extends FrameLayout {
    private final int max;

    CappedFrame(Context c, int max) {
        super(c);
        this.max = max;
    }

    @Override
    protected void onMeasure(int w, int h) {
        if (android.view.View.MeasureSpec.getSize(w) > max) {
            w = android.view.View.MeasureSpec.makeMeasureSpec(max, android.view.View.MeasureSpec.EXACTLY);
        }
        super.onMeasure(w, h);
    }
}
''')
print('CappedFrame written')

# manifest: do not restart the activity when the window is resized or rotated
m = 'android/AndroidManifest.xml'
s = open(m).read()
if 'smallestScreenSize' not in s:
    s = s.replace('orientation|screenSize|keyboardHidden',
                  'orientation|screenSize|smallestScreenSize|screenLayout|density|keyboardHidden')
    open(m, 'w').write(s)
    print('manifest updated')

p = d + 'MainActivity.java'
s = open(p).read()

# 1. wide/narrow is decided from the real window width in dp
a = s.index('    private boolean isWide() {')
b = s.index('    /** Puts a screen in the middle')
s = s[:a] + '''    private boolean isWide() {
        return getResources().getConfiguration().screenWidthDp >= 840;
    }

''' + s[b:]

# 2. the column is centred in the space to the right of the sidebar and never overflows
a = s.index('    private void putColumn(View v, int maxDp) {')
b = s.index('    /** Fades the screen in')
s = s[:a] + '''    private void putColumn(View v, int maxDp) {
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

''' + s[b:]
print('layout replaced')

# 3. the login screen is rebuilt when the screen is rotated or resized
if 'loginRegister' not in s:
    s = s.replace('    private int navTab = 0;', '    private int navTab = 0;\n    private boolean loginRegister = false;', 1)
    s = s.replace('    private void showLogin(boolean register) {\n        screen = LOGIN;',
                  '    private void showLogin(boolean register) {\n        screen = LOGIN;\n        loginRegister = register;', 1)
    s = s.replace('''        if (screen == LOGIN || prog == null) {
            return;
        }''', '''        if (screen == LOGIN) {
            showLogin(loginRegister);
            return;
        }
        if (prog == null) {
            return;
        }''', 1)
    print('login rotation added')
open(p, 'w').write(s)
PYEOF

echo "Stage 7C applied. Now run: bash android/build.sh"
