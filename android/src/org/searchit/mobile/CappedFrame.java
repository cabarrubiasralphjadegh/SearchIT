package org.searchit.mobile;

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
