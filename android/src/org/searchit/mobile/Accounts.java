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
    boolean motion() { return sp.getBoolean("motion", true); }
    void setMotion(boolean m) { sp.edit().putBoolean("motion", m).apply(); }
    boolean dark() { return sp.getBoolean("dark", true); }
    void setDark(boolean d) { sp.edit().putBoolean("dark", d).apply(); }
}
