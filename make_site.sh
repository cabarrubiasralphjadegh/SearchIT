#!/bin/bash
# Builds the download page for Search IT (docs/download.html) and the files it offers:
#   - the desktop app as a zip (rebuilt here, compatible with Java 17 and newer)
#   - the Android app (android/SearchIT.apk), if you have built it
# Run it from the main folder (the one with SearchITWindow.java).
set -e
cd "$(dirname "$0")"
[ -f SearchITWindow.java ] || { echo "Run this in the main folder"; exit 1; }
[ -d fonts ] && [ -d docs ] || { echo "The fonts and docs folders are needed"; exit 1; }

# ---------- 1. desktop app: SearchIT.jar + fonts + run scripts ----------
rm -rf build release
mkdir -p build release/SearchIT
echo "Compiling the desktop app (Java 17 compatible)..."
javac --release 17 -d build $(ls *.java | grep -v '^Shot') 2>&1 | grep -v "^Note:" || true
jar cfe release/SearchIT/SearchIT.jar org.example.SearchITWindow -C build .
cp -r fonts release/SearchIT/fonts
printf '#!/bin/bash\ncd "$(dirname "$0")"\njava -jar SearchIT.jar\n' > release/SearchIT/run.sh
chmod +x release/SearchIT/run.sh
printf '@echo off\r\ncd /d "%%~dp0"\r\njava -jar SearchIT.jar\r\n' > release/SearchIT/run.bat
cat > release/SearchIT/README.txt <<'TXT'
SEARCH IT - A Java-Based IT Learning and Resource Discovery Platform
Developer: Ralph Jade L. Cabarrubias (BSIT, Programming 1 - Java)

HOW TO RUN
1. Install Java 17 or newer.
2. Keep SearchIT.jar and the fonts folder together in the same folder.
3. Windows: double-click run.bat.   Linux / macOS: run  ./run.sh
   Or in any terminal, inside this folder:  java -jar SearchIT.jar

Accounts and progress are saved in a "data" folder that the app creates
next to the jar. Delete that folder to start fresh.
TXT
(cd release && rm -f SearchIT-app.zip && zip -qr SearchIT-app.zip SearchIT)

# ---------- 2. the files the page offers ----------
mkdir -p docs/downloads
cp release/SearchIT-app.zip docs/downloads/SearchIT-desktop.zip
HAVE_APK=no
if [ -f android/SearchIT.apk ]; then
  cp android/SearchIT.apk docs/downloads/SearchIT.apk
  HAVE_APK=yes
else
  echo "Note: android/SearchIT.apk not found, so the Android button will be disabled."
fi

# ---------- 3. the page ----------
cat > docs/download.html <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Search IT - Download</title>
<link rel="icon" href="icon.svg" type="image/svg+xml">
<style>
@font-face { font-family: "Audiowide"; src: url("fonts/Audiowide-Regular.ttf"); }
@font-face { font-family: "Rajdhani"; src: url("fonts/Rajdhani-Medium.ttf"); font-weight: 500; }
@font-face { font-family: "Rajdhani"; src: url("fonts/Rajdhani-Bold.ttf"); font-weight: 700; }
:root {
  --bg: #070b1f; --card: rgba(255,255,255,.06); --line: rgba(255,255,255,.14);
  --text: #eaf1ff; --muted: #9fb0d4; --blue: #38bdf8; --violet: #8b5cf6;
}
* { box-sizing: border-box; }
html { scroll-behavior: smooth; }
body {
  margin: 0; min-height: 100vh; color: var(--text);
  font: 500 18px/1.55 "Rajdhani", system-ui, sans-serif;
  background:
    radial-gradient(900px 500px at 15% -10%, rgba(56,189,248,.22), transparent 60%),
    radial-gradient(800px 500px at 95% 10%, rgba(139,92,246,.22), transparent 60%),
    var(--bg);
}
.wrap { max-width: 1040px; margin: 0 auto; padding: 0 20px; }
header { padding: 28px 0 0; display: flex; align-items: center; gap: 12px; }
header img { width: 40px; height: 40px; }
header b { font-family: "Audiowide", sans-serif; font-weight: 400; letter-spacing: .08em; font-size: 20px; }
.hero { padding: 56px 0 28px; }
.kicker { color: var(--blue); letter-spacing: .22em; font-weight: 700; font-size: 14px; }
h1 { font-family: "Audiowide", sans-serif; font-weight: 400; margin: 6px 0 10px;
     font-size: clamp(38px, 8vw, 76px); line-height: 1.05; }
h1 span { color: var(--blue); }
.lead { color: var(--muted); font-size: 21px; max-width: 640px; margin: 0 0 22px; }
.chips { display: flex; flex-wrap: wrap; gap: 10px; }
.chip { border: 1px solid var(--line); background: var(--card); border-radius: 999px;
        padding: 4px 14px; font-weight: 700; font-size: 16px; }
h2 { font-family: "Audiowide", sans-serif; font-weight: 400; font-size: 26px; margin: 46px 0 16px; }
.grid { display: grid; gap: 18px; grid-template-columns: repeat(auto-fit, minmax(290px, 1fr)); }
.card { border: 1px solid var(--line); background: var(--card); border-radius: 22px; padding: 24px;
        display: flex; flex-direction: column; backdrop-filter: blur(6px); }
.card h3 { margin: 0 0 4px; font-size: 26px; }
.card .for { color: var(--blue); font-weight: 700; letter-spacing: .12em; font-size: 14px; }
.card p { color: var(--muted); margin: 10px 0; }
.card ol { color: var(--muted); padding-left: 22px; margin: 6px 0 20px; }
.card .spacer { flex: 1; }
.btn { display: block; text-align: center; text-decoration: none; color: #fff; font-weight: 700;
       font-size: 19px; padding: 12px 18px; border-radius: 999px;
       background: linear-gradient(90deg, #2563eb, var(--violet)); }
.btn:hover { filter: brightness(1.12); }
.btn.off { background: rgba(255,255,255,.1); color: var(--muted); pointer-events: none; }
.btn.alt { background: transparent; border: 1px solid var(--blue); color: var(--blue); }
.size { text-align: center; color: var(--muted); font-size: 15px; margin-top: 8px; }
ul.feat { columns: 2 280px; color: var(--muted); padding-left: 20px; }
ul.feat li { margin: 4px 0; break-inside: avoid; }
footer { border-top: 1px solid var(--line); margin-top: 50px; padding: 22px 0 40px;
         color: var(--muted); font-size: 16px; }
footer a { color: var(--blue); }
</style>
</head>
<body>
<div class="wrap">
  <header><img src="icon.svg" alt=""><b>SEARCH IT</b></header>

  <section class="hero">
    <div class="kicker">A JAVA-BASED IT LEARNING AND RESOURCE DISCOVERY PLATFORM</div>
    <h1>SEARCH <span>IT</span></h1>
    <p class="lead">Dive into the world of Information Technology. Search, read and practice IT topics on your computer, your phone or in your browser.</p>
    <div class="chips">
      <span class="chip">37 articles</span>
      <span class="chip">7 categories</span>
      <span class="chip">140 quiz questions</span>
      <span class="chip">Dark and Light themes</span>
    </div>
  </section>

  <h2>Download</h2>
  <div class="grid">
    <div class="card">
      <div class="for">DESKTOP</div>
      <h3>Windows, Linux and macOS</h3>
      <p>The full Java Swing app. Needs Java 17 or newer installed.</p>
      <ol>
        <li>Download and unzip the file.</li>
        <li>Keep <b>SearchIT.jar</b> and the <b>fonts</b> folder together.</li>
        <li>Windows: double-click <b>run.bat</b>. Linux / macOS: run <b>./run.sh</b>.</li>
      </ol>
      <div class="spacer"></div>
      <a class="btn" href="downloads/SearchIT-desktop.zip" download>Download for desktop</a>
      <div class="size">ZIP, __ZIP_SIZE__</div>
    </div>

    <div class="card">
      <div class="for">ANDROID</div>
      <h3>Phone and tablet</h3>
      <p>The native Java Android app, with the same articles and quiz.</p>
      <ol>
        <li>Download the APK on your Android device.</li>
        <li>Open it. If asked, allow installing from your browser or Files app.</li>
        <li>Open <b>Search IT</b> and create an account.</li>
      </ol>
      <div class="spacer"></div>
      __APK_BUTTON__
    </div>

    <div class="card">
      <div class="for">WEB</div>
      <h3>In your browser</h3>
      <p>Nothing to install. The web version runs in any modern browser, on any device.</p>
      <div class="spacer"></div>
      <a class="btn alt" href="index.html">Open the web version</a>
    </div>
  </div>

  <h2>What is inside</h2>
  <ul class="feat">
    <li>Search topics, terms and sections, and filter by category</li>
    <li>Full articles with numbered sections</li>
    <li>Favorites and reading history</li>
    <li>A study plan and progress tracking</li>
    <li>Quizzes with 140 questions</li>
    <li>Accounts, with passwords stored hashed on the device</li>
  </ul>

  <footer>
    Final project for Programming 1 (Java), BSIT. Developer: Ralph Jade L. Cabarrubias.
    Source code: <a href="https://github.com/cabarrubiasralphjadegh/SearchIT">github.com/cabarrubiasralphjadegh/SearchIT</a>
  </footer>
</div>
</body>
</html>
HTML

HAVE_APK=$HAVE_APK python3 - <<'PY'
import os
def mb(p):
    n = os.path.getsize(p)
    return '%.1f MB' % (n / 1048576) if n >= 1048576 else '%d KB' % round(n / 1024)
s = open('docs/download.html').read()
s = s.replace('__ZIP_SIZE__', mb('docs/downloads/SearchIT-desktop.zip'))
if os.environ['HAVE_APK'] == 'yes':
    btn = ('<a class="btn" href="downloads/SearchIT.apk" download>Download for Android</a>\n'
           '      <div class="size">APK, ' + mb('docs/downloads/SearchIT.apk') + '</div>')
else:
    btn = '<span class="btn off">Android app not available yet</span>'
s = s.replace('__APK_BUTTON__', btn)
open('docs/download.html', 'w').write(s)
PY

echo
echo "Done. New files:"
ls -l docs/download.html docs/downloads
