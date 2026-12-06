#!/bin/bash
# Builds the desktop app as a runnable file: SearchIT.jar, plus a ready-to-share folder and zip.
# Run it from the main folder (the one with SearchITWindow.java).
set -e
cd "$(dirname "$0")"
[ -f SearchITWindow.java ] || { echo "Run this in the main folder"; exit 1; }
[ -d fonts ] || { echo "The fonts folder is missing"; exit 1; }

rm -rf build release
mkdir -p build release/SearchIT

echo "Compiling..."
javac -d build $(ls *.java | grep -v '^Shot') 2>&1 | grep -v "^Note:" || true

echo "Packing SearchIT.jar..."
jar cfe release/SearchIT/SearchIT.jar org.example.SearchITWindow -C build .
cp -r fonts release/SearchIT/fonts

cat > release/SearchIT/run.sh <<'RUN'
#!/bin/bash
cd "$(dirname "$0")"
java -jar SearchIT.jar
RUN
chmod +x release/SearchIT/run.sh

printf '@echo off\r\ncd /d "%%~dp0"\r\njava -jar SearchIT.jar\r\n' > release/SearchIT/run.bat

cat > release/SearchIT/README.txt <<'TXT'
SEARCH IT - A Java-Based IT Learning and Resource Discovery Platform
Developer: Ralph Jade L. Cabarrubias (BSIT, Programming 1 - Java)

HOW TO RUN
1. Install Java 17 or newer (Java 21 is what it was built and tested with).
2. Keep SearchIT.jar and the fonts folder together in the same folder.
3. Windows: double-click run.bat.   Linux / macOS: run  ./run.sh
   Or in any terminal, inside this folder:  java -jar SearchIT.jar

Accounts and progress are saved in a "data" folder that the app creates
next to the jar. Delete that folder to start fresh.
TXT

(cd release && rm -f SearchIT-app.zip && zip -qr SearchIT-app.zip SearchIT)
echo
echo "Done. Runnable folder: release/SearchIT"
echo "Zip for sharing:        release/SearchIT-app.zip"
ls -l release/SearchIT release/SearchIT-app.zip
