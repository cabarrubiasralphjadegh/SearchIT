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
  LINK_RES="--auto-add-overlay -R build/res.zip"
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
