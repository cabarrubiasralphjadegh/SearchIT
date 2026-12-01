package org.searchit.mobile;

import android.text.Editable;
import android.text.TextWatcher;

/** Calls back whenever the search box text changes. */
final class QueryWatcher implements TextWatcher {
    interface Listener { void changed(String text); }

    private final Listener listener;

    QueryWatcher(Listener l) { listener = l; }

    @Override public void beforeTextChanged(CharSequence s, int a, int b, int c) { }
    @Override public void onTextChanged(CharSequence s, int a, int b, int c) { }
    @Override public void afterTextChanged(Editable e) { listener.changed(e.toString()); }
}
