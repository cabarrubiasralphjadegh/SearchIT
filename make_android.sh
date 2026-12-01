#!/bin/bash
# Creates the Android project (stage 1) inside the android/ folder.
set -e
mkdir -p android/src/org/searchit/mobile android/assets
cd android

cat > AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="org.searchit.mobile"
    android:versionCode="1"
    android:versionName="1.0">

    <application
        android:label="Search IT"
        android:allowBackup="false"
        android:theme="@android:style/Theme.Material.NoActionBar">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:configChanges="orientation|screenSize|keyboardHidden">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > src/org/searchit/mobile/MainActivity.java <<'EOF'
package org.searchit.mobile;

import android.app.Activity;
import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.os.Bundle;
import android.view.View;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

/** Stage 1: proves the build works by drawing the circuit background and the logo. */
public class MainActivity extends Activity {

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(0xFF070A14);
        getWindow().setNavigationBarColor(0xFF070A14);
        setContentView(new HomeView(this));
    }

    /** Dark circuit-board background with the SEARCH IT name in the middle. */
    static class HomeView extends View {
        private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final List<float[]> traces = new ArrayList<>();
        private final float density;

        HomeView(Context c) {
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

            paint.setShader(new LinearGradient(0, 0, w * 0.6f, h,
                    new int[]{0xFF070A14, 0xFF0B1020, 0xFF0E1226},
                    new float[]{0f, 0.6f, 1f}, Shader.TileMode.CLAMP));
            canvas.drawRect(0, 0, w, h, paint);
            paint.setShader(null);

            // circuit traces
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
                paint.setColor(0x4D46C8FF);
                canvas.drawPath(path, paint);
                paint.setColor(0x8046C8FF);
                canvas.drawCircle(p[0], p[1], 4f * density, paint);
                canvas.drawCircle(p[p.length - 2], p[p.length - 1], 4f * density, paint);
            }

            // logo: SEARCH + IT tag
            paint.setStyle(Paint.Style.FILL);
            paint.setTypeface(Typeface.create(Typeface.DEFAULT, Typeface.BOLD));
            float size = 34f * density;
            paint.setTextSize(size);
            float wSearch = paint.measureText("SEARCH");
            float wIt = paint.measureText("IT");
            float gap = 12f * density;
            float pad = 12f * density;
            float total = wSearch + gap + wIt + pad * 2;
            float x = (w - total) / 2f;
            float base = h * 0.45f;
            paint.setColor(0xFFE8EEFF);
            canvas.drawText("SEARCH", x, base, paint);
            x += wSearch + gap;
            RectF tag = new RectF(x, base - size * 0.95f, x + wIt + pad * 2, base + size * 0.28f);
            paint.setShader(new LinearGradient(tag.left, tag.top, tag.right, tag.bottom,
                    0xFF38BDF8, 0xFFA78BFA, Shader.TileMode.CLAMP));
            canvas.drawRoundRect(tag, 12f * density, 12f * density, paint);
            paint.setShader(null);
            paint.setColor(0xFF070A14);
            canvas.drawText("IT", x + pad, base, paint);

            paint.setTypeface(Typeface.DEFAULT);
            paint.setTextSize(15f * density);
            paint.setColor(0xFF93A4C3);
            String sub = "IT learning and resource discovery";
            canvas.drawText(sub, (w - paint.measureText(sub)) / 2f, base + 40f * density, paint);
        }
    }
}
EOF

cat > build.sh <<'EOF'
#!/bin/bash
# Builds SearchIT.apk without Gradle.
set -e
SDK="$HOME/android-sdk"
BT="$SDK/build-tools/34.0.0"
JAR="$SDK/platforms/android-34/android.jar"
cd "$(dirname "$0")"

rm -rf build
mkdir -p build/classes
if [ ! -f debug.keystore ]; then
  keytool -genkeypair -keystore debug.keystore -storepass android -keypass android \
    -alias debug -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=SearchIT" >/dev/null 2>&1
fi

echo "1/5 packaging resources"
LINK_RES=""
if [ -d res ] && [ -n "$(ls -A res 2>/dev/null)" ]; then
  "$BT/aapt2" compile --dir res -o build/res.zip
  LINK_RES="-R build/res.zip"
fi
"$BT/aapt2" link -o build/base.apk -I "$JAR" --manifest AndroidManifest.xml \
  $LINK_RES -A assets --min-sdk-version 26 --target-sdk-version 34

echo "2/5 compiling Java"
javac --release 8 -Xlint:-options -cp "$JAR" -d build/classes $(find src -name '*.java')

echo "3/5 converting to Android code"
"$BT/d8" --release --lib "$JAR" --min-api 26 --output build $(find build/classes -name '*.class')

echo "4/5 adding code to the app"
python3 -c "import zipfile;z=zipfile.ZipFile('build/base.apk','a');z.write('build/classes.dex','classes.dex');z.close()"

echo "5/5 signing"
"$BT/zipalign" -f 4 build/base.apk build/aligned.apk
"$BT/apksigner" sign --ks debug.keystore --ks-pass pass:android --key-pass pass:android \
  --out SearchIT.apk build/aligned.apk
ls -l SearchIT.apk
echo "DONE: android/SearchIT.apk"
EOF
chmod +x build.sh
echo "Android project created in the android/ folder."
