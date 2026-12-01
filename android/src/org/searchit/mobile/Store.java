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
