#!/bin/bash
# Web stage 2, part 2 of 2: second half of the page, then joins both halves.
set -e
cd "$(dirname "$0")"
[ -f docs/index.part1 ] || { echo "Run make_web2a.sh first"; exit 1; }
cat > docs/index.part2 <<'HTMLEOF'
  h += `<section ${rise()}><div class="glass"><p class="kick" style="--c:#8b5cf6">POPULAR IT TOPICS</p><div class="tiles">` + TOPICS.map((t) => {
    const n = catTotal(t[1]);
    return `<a class="tile" href="#/browse/${encodeURIComponent(t[1])}">${ic(t[2], 34)}<b>${t[0]}</b><small>${n} ${n === 1 ? "article" : "articles"}</small></a>`;
  }).join("") + `</div></div></section>`;
  h += `<section class="duo" ${rise()}><div class="glass"><p class="kick" style="--c:#a78bfa">QUICK ACCESS</p><div class="tiles">` +
    [["Search", "search", "Find any topic", "#/browse"], ["Favorites", "star", "Saved articles", "#/saved"], ["Progress", "chart", "Your learning", "#/progress"], ["Take a Quiz", "quiz", "Test yourself", "#/quiz"]]
      .map((t) => `<a class="tile" href="${t[3]}">${ic(t[1], 34)}<b>${t[0]}</b><small>${t[2]}</small></a>`).join("") +
    `</div></div><div class="glass" style="--c:#38bdf8"><p class="kick">YOUR PROFILE</p><div class="who"><div class="big">${esc(currentUser.charAt(0).toUpperCase())}</div><div><b>${esc(currentUser)}</b><span>Search IT learner</span></div></div>` +
    `<div class="line"><span>Saved articles</span><b>${d.saved.length}</b></div><div class="line"><span>Articles opened</span><b>${d.hist.length}</b></div><div class="line"><span>Reading streak</span><b>${st} ${st === 1 ? "day" : "days"}</b></div></div></section>`;
  h += `<section class="stats4" ${rise()}>` +
    `<div class="glass stat4" style="--c:#38bdf8"><p class="kick">ARTICLES READ</p><strong data-n="${read}">0</strong><span>of ${total} &middot; ${total ? Math.round(100 * read / total) : 0}%</span></div>` +
    `<div class="glass stat4" style="--c:#8b5cf6"><p class="kick">CATEGORIES STARTED</p><strong data-n="${startedCats()}">0</strong><span>of ${cats.length}</span></div>` +
    `<div class="glass stat4" style="--c:#2dd4bf"><p class="kick">READING STREAK</p><strong data-n="${st}">0</strong><span>${st === 1 ? "day" : "days"}</span></div>` +
    `<div class="glass stat4" style="--c:#a78bfa"><p class="kick">CONTINUE LEARNING</p>` + (cont >= 0
      ? `<h3>${esc(ARTICLES[cont].title)}</h3><span>${esc(ARTICLES[cont].category)}</span><a class="go2" href="#/article/${cont}">OPEN &rsaquo;</a>`
      : `<span>You have read every article. Great job!</span>`) + `</div></section>`;
  h += `<section class="cols" ${rise()}><div class="glass"><p class="kick">PROGRESS BY CATEGORY</p>${bars()}</div><div class="stack"><div class="glass"><p class="kick" style="--c:#c084fc">RECENTLY VIEWED</p>` +
    (recent.length ? recent.map((i) => rowLink(i)).join("") : `<p class="empty">Nothing here yet. Open an article and it will show up here.</p>`) +
    `</div><div class="glass"><p class="kick" style="--c:#2dd4bf">SUGGESTED TODAY</p>` +
    (sugg.length ? sugg.map((i) => rowLink(i)).join("") : `<p class="empty">You have read every article. Great job!</p>`) + `</div></div></section>`;
  h += `</div>`;
  show(h);
  view.querySelectorAll("strong[data-n]").forEach((el) => countUp(el, +el.dataset.n));
  growBars();
}

const B = { cat: "", q: "" };
function browseView(sel) {
  const cats = categoryNames();
  let ids = search(B.q);
  if (B.cat) ids = ids.filter((i) => ARTICLES[i].category === B.cat);
  const a = sel >= 0 ? ARTICLES[sel] : null;
  if (a) recordOpen(a);

  const chips = [["All", "#/browse", !B.cat]].concat(cats.map((c) => [c, "#/browse/" + encodeURIComponent(c), B.cat === c]))
    .map((c) => `<a class="chip${c[2] ? " on" : ""}" href="${c[1]}">${esc(c[0])}</a>`).join("");
  const note = B.q ? `<p class="empty" style="margin:0 0 10px">${ids.length} result${ids.length === 1 ? "" : "s"} for &ldquo;${esc(B.q)}&rdquo;</p>` : "";
  const list = ids.length
    ? ids.map((i) => `<a href="#/article/${i}" class="${i === sel ? "sel" : ""}">${esc(ARTICLES[i].title)}<small>${esc(ARTICLES[i].category)}</small></a>`).join("")
    : `<p class="empty" style="padding:10px 14px">No matching articles found.</p>`;

  let reader;
  if (a) {
    let n = 1;
    const sections = a.sections.map((s) => `<h2><span>${n++}.</span> ${esc(s.title)}</h2>${renderContent(s.content)}`).join("");
    const refs = a.references.map((r) => "<li>" + esc(r).replace(/(https?:\/\/[^\s)]+)/g, '<a href="$1" target="_blank" rel="noopener">$1</a>') + "</li>").join("");
    reader = `<button class="back" type="button" data-act="back">&larr; BACK TO LIST</button><article class="glass reader sz${data().size}"><div class="meta"><span class="tag">${esc(a.category)}</span><button class="btn2 star${isSaved(a.title) ? " on" : ""}" type="button" data-act="star" data-t="${esc(a.title)}">${ic("star", 18)} <span>${isSaved(a.title) ? "Saved" : "Save"}</span></button></div><h1>${esc(a.title)}</h1><p class="desc">${esc(a.description)}</p>${sections}<h2>References</h2><ul class="refs">${refs}</ul></article>`;
  } else {
    reader = `<div class="glass reader empty-reader">${ARTICLES.length} articles. Select one from the list.</div>`;
  }
  show(`<div class="chips">${chips}</div><div class="split${a ? " reading" : ""}"><div class="listcol">${note}<div class="glass alist">${list}</div></div><div class="readcol">${reader}</div></div>`);
}

function progressView() {
  const total = ARTICLES.length, read = readCount(), st = streak();
  const wk = weekCounts(), max = Math.max(1, ...wk.map((w) => w[1]));
  show(head("Progress", "How far you have come. Opening an article counts it as read.") + `<div class="stack">` +
    `<section class="stats4" ${rise()}><div class="glass stat4" style="--c:#38bdf8"><p class="kick">ARTICLES READ</p><strong data-n="${read}">0</strong><span>of ${total}</span></div>` +
    `<div class="glass stat4" style="--c:#8b5cf6"><p class="kick">CATEGORIES STARTED</p><strong data-n="${startedCats()}">0</strong><span>of ${categoryNames().length}</span></div>` +
    `<div class="glass stat4" style="--c:#2dd4bf"><p class="kick">READING STREAK</p><strong data-n="${st}">0</strong><span>${st === 1 ? "day" : "days"}</span></div>` +
    `<div class="glass stat4" style="--c:#a78bfa"><p class="kick">SAVED ARTICLES</p><strong data-n="${data().saved.length}">0</strong><span>favorites</span></div></section>` +
    `<section class="cols" ${rise()}><div class="glass"><p class="kick">PROGRESS BY CATEGORY</p>${bars()}</div><div class="glass"><p class="kick" style="--c:#8b5cf6">ARTICLES READ THIS WEEK</p><div class="week">` +
    wk.map((w) => `<div><i style="height:${Math.round(100 * w[1] / max)}%"></i>${w[1]}<br>${w[0]}</div>`).join("") + `</div></div></section></div>`);
  view.querySelectorAll("strong[data-n]").forEach((el) => countUp(el, +el.dataset.n));
  growBars();
}

function savedView() {
  const ids = data().saved.map(idxOf).filter((i) => i >= 0);
  show(head("Saved", "Your favorite articles, kept on this device.") +
    (ids.length ? `<div class="glass">${ids.map((i) => rowLink(i)).join("")}</div>` : `<div class="glass"><p class="note">Nothing saved yet. Open an article and tap Save.</p></div>`));
}

function historyView() {
  const items = data().hist.map((h) => [idxOf(h.t), h.at]).filter((p) => p[0] >= 0);
  show(head("History", "The articles you opened most recently.") +
    (items.length ? `<div class="glass">${items.map((p) => rowLink(p[0], whenText(p[1]))).join("")}<div class="opts"><button class="btn2 danger" type="button" data-act="clearHist">Clear history</button></div></div>` : `<div class="glass"><p class="note">Nothing here yet. Open an article and it will show up here.</p></div>`));
}

function profileView() {
  let email = "";
  try { const a = JSON.parse(localStorage.getItem("searchit.accounts")) || {}; email = (a[currentUser.toLowerCase()] || {}).email || ""; } catch (e) { /* ignore */ }
  const d = data(), st = streak(), today = dayStr(0);
  const todayN = Object.values(d.read).filter((v) => v === today).length;
  const cards = [["ARTICLES READ", readCount() + " of " + ARTICLES.length, "#38bdf8"], ["READ TODAY", String(todayN), "#8b5cf6"], ["READING STREAK", st + (st === 1 ? " day" : " days"), "#2dd4bf"],
    ["SAVED ARTICLES", String(d.saved.length), "#a78bfa"], ["ARTICLES OPENED", String(d.hist.length), "#60a5fa"], ["MOST READ TOPIC", topCategory(), "#c084fc"]];
  show(head("Profile", "Your account and learning summary, kept on this device.") + `<div class="stack"><div class="glass who" style="margin:0"><div class="big">${esc(currentUser.charAt(0).toUpperCase())}</div><div><b>${esc(currentUser)}</b><span>Search IT learner${email ? " &middot; " + esc(email) : ""}</span></div></div>` +
    `<section class="stats4">` + cards.map((c) => `<div class="glass stat4" style="--c:${c[2]}"><p class="kick">${c[0]}</p><strong style="font-size:26px">${esc(c[1])}</strong></div>`).join("") + `</section></div>`);
}

function aboutView() {
  const total = ARTICLES.length, n = categoryNames().length;
  const cards = [["SEARCH IT 1.0", `A Java-based IT learning and resource discovery platform with ${total} articles across ${n} categories.`],
    ["WHAT YOU CAN DO", "Search topics, terms and sections, and filter by category.<br>Read full articles, with numbered sections.<br>Save favorites and see your reading history.<br>Follow a study plan and track your progress by category and by week.<br>Take quizzes (" + QUIZ.length + " questions)."],
    ["BUILT WITH", "Java and Swing for the desktop app, Java for the Android app, and plain HTML, CSS and JavaScript for this web version. Accounts (passwords are stored hashed) and progress are saved on your own device only."],
    ["PROJECT", "Final project for Programming 1 (Java), BSIT.<br>Developer: Ralph Jade L. Cabarrubias"],
    ["GET THE APPS", `<a href="download.html">Download the desktop and Android apps</a>`]];
  show(head("About", "What Search IT is and what it can do.") + `<div class="stack">` + cards.map((c) => `<div class="glass" ${rise()}><p class="kick">${c[0]}</p><p class="note" style="color:var(--text)">${c[1]}</p></div>`).join("") + `</div>`);
}

function settingsView() {
  const d = data();
  const opt = (act, val, label, on) => `<button class="btn2${on ? " on" : ""}" type="button" data-act="${act}" data-v="${val}">${label}</button>`;
  show(head("Settings", "Make Search IT move and read the way you like.") + `<div class="stack">` +
    `<div class="glass"><p class="kick">READER TEXT SIZE</p><p class="note">The size of the text when you read an article in Browse.</p><div class="opts">${opt("size", 0, "Small", d.size === 0)}${opt("size", 1, "Medium", d.size === 1)}${opt("size", 2, "Large", d.size === 2)}</div></div>` +
    `<div class="glass"><p class="kick" style="--c:#8b5cf6">MOTION</p><p class="note">Slide and fade effects, and the moving light behind the page.</p><div class="opts">${opt("motion", 0, "Animated", !d.reduce)}${opt("motion", 1, "Reduce motion", d.reduce)}</div></div>` +
    `<div class="glass"><p class="kick" style="--c:#fb7185">RESET</p><p class="note">Clears your reads, streak, saved articles and history on this device.</p><div class="opts"><button class="btn2 danger" type="button" data-act="reset">Reset my progress</button></div></div></div>`);
}


/* ---------- study plan ---------- */
function planView() {
  const d = data(), goal = d.goal || 3, today = dayStr(0);
  const done = ARTICLES.filter((a) => d.read[a.title] === today).length;
  const pool = ARTICLES.map((a, i) => i).filter((i) => !d.read[ARTICLES[i].title]);
  const plan = [], used = [];
  while (plan.length < goal && pool.length) {
    let k = pool.findIndex((i) => !used.includes(ARTICLES[i].category));
    if (k < 0) { used.length = 0; k = 0; }
    used.push(ARTICLES[pool[k]].category);
    plan.push(pool.splice(k, 1)[0]);
  }
  const pct = Math.min(100, Math.round(100 * done / goal));
  const chips = [1, 2, 3, 5].map((n) => `<button class="btn2${n === goal ? " on" : ""}" type="button" data-act="goal" data-v="${n}">${n} ${n === 1 ? "article" : "articles"}</button>`).join("");
  show(head("Study plan", "Pick how much you want to read today and Search IT lines it up for you.") +
    `<div class="stack"><div class="glass" ${rise()}><p class="kick">TODAY'S GOAL</p><h3 style="margin:0 0 8px;font-size:24px">${Math.min(done, goal)} of ${goal} articles done${done >= goal ? " &ndash; goal reached!" : ""}</h3><div class="bar2" style="--c:#6d5cf0;margin:0"><div class="track"><div class="fill" data-w="${pct}" style="width:0"></div></div></div><div class="opts">${chips}</div></div>` +
    `<div class="glass" ${rise()}><p class="kick" style="--c:#2dd4bf">UP NEXT</p>` + (plan.length ? plan.map((i) => rowLink(i)).join("") : `<p class="empty">You have read every article. Amazing work!</p>`) + `</div></div>`);
  growBars();
}

/* ---------- quiz ---------- */
let qz = null;
const shuffle = (arr) => { const a = arr.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
function startQuiz() {
  const pools = categoryNames().map((c) => shuffle(QUIZ.filter((x) => x.c === c)));
  const out = [];
  for (let k = 0; out.length < 10; k++) {
    let any = false;
    pools.forEach((p) => { if (k < p.length && out.length < 10) { out.push(p[k]); any = true; } });
    if (!any) break;
  }
  qz = { list: shuffle(out), i: 0, score: 0, locked: false, opts: null };
}
function quizView(fresh) {
  if (!QUIZ.length) { show(head("Quiz", "Questions could not be loaded.") + `<div class="glass"><p class="note">Open this page from the website address and try again.</p></div>`); return; }
  if (fresh || !qz) startQuiz();
  const sub = `10 random questions from ${QUIZ.length} in the bank. Pick the correct answer.`;
  if (qz.i >= qz.list.length) {
    const pct = Math.round(100 * qz.score / qz.list.length);
    show(head("Quiz", sub) + `<div class="glass qbox"><p class="kick">RESULT</p><div class="big-score">${qz.score} / ${qz.list.length} (${pct}%)</div><p class="note" style="color:var(--text);margin:8px 0 18px">${pct >= 80 ? "Excellent! You know your IT basics." : pct >= 50 ? "Good job. A little more reading will make it perfect." : "Keep going. Read the articles, then retake the quiz."}</p><button class="btn2 on" type="button" data-act="again">Try again</button></div>`);
    return;
  }
  const q = qz.list[qz.i];
  if (!qz.opts) qz.opts = shuffle(q.a);
  show(head("Quiz", sub) + `<div class="glass qbox" id="qbox"><p class="kick">QUESTION ${qz.i + 1} OF ${qz.list.length} &nbsp;|&nbsp; ${esc(q.c.toUpperCase())}</p><h2 class="qq">${esc(q.q)}</h2><div class="qgrid">` +
    qz.opts.map((o, k) => `<button class="qopt" type="button" data-act="answer" data-k="${k}">${esc(o)}</button>`).join("") + `</div><div class="fb" id="fb"></div><div class="why" id="why"></div></div>`);
}
function answerQuiz(btn) {
  if (!qz || qz.locked) return;
  qz.locked = true;
  const q = qz.list[qz.i], picked = qz.opts[+btn.dataset.k], ok = picked === q.a[0];
  if (ok) qz.score++;
  view.querySelectorAll(".qopt").forEach((b) => { b.disabled = true; if (qz.opts[+b.dataset.k] === q.a[0]) b.classList.add("ok"); });
  if (!ok) btn.classList.add("bad");
  const fb = $("#fb");
  fb.textContent = ok ? "Correct!" : "Not quite. The answer is: " + q.a[0];
  fb.style.color = ok ? "#2dd4bf" : "#f472b6";
  $("#why").textContent = q.why;
  const mine = qz;
  setTimeout(() => {
    if (qz !== mine || !$("#qbox")) return;
    qz.i++; qz.locked = false; qz.opts = null;
    quizView(false);
  }, 2600);
}

/* ---------- routing ---------- */
const NAV = [["Overview", "home", "#/"], ["Browse", "browse", "#/browse"], ["Progress", "chart", "#/progress"], ["Saved", "star", "#/saved"], ["Study plan", "plan", "#/plan"], ["Quiz", "quiz", "#/quiz"], ["History", "clock", "#/history"], ["Profile", "user", "#/profile"], ["About", "info", "#/about"], ["Settings", "gear", "#/settings"]];
function buildNav(active) {
  $("#nav").innerHTML = NAV.map((n) => `<button type="button" data-href="${n[2]}" class="${n[2] === active ? "on" : ""}">${ic(n[1], 22)}<span>${n[0]}</span></button>`).join("") +
    `<hr><button type="button" data-act="logout">${ic("logout", 22)}<span>Log out</span></button>`;
}
function route() {
  if (!ARTICLES.length || !currentUser) return;
  const h = location.hash || "#/";
  closeSugg(); closeDrawer();
  let m, active = "#/";
  if ((m = h.match(/^#\/article\/(\d+)/))) { active = "#/browse"; if (ARTICLES[+m[1]]) browseView(+m[1]); else location.hash = "#/browse"; }
  else if ((m = h.match(/^#\/search\/(.*)/))) { active = "#/browse"; B.cat = ""; B.q = decodeURIComponent(m[1]); $("#q").value = B.q; browseView(-1); }
  else if ((m = h.match(/^#\/browse\/(.+)/))) { active = "#/browse"; B.q = ""; B.cat = decodeURIComponent(m[1]); browseView(-1); }
  else if (h === "#/browse") { active = "#/browse"; B.q = ""; B.cat = ""; browseView(-1); }
  else if (h === "#/progress") { active = h; progressView(); }
  else if (h === "#/saved") { active = h; savedView(); }
  else if (h === "#/plan") { active = h; planView(); }
  else if (h === "#/quiz") { active = h; quizView(true); }
  else if (h === "#/history") { active = h; historyView(); }
  else if (h === "#/profile") { active = h; profileView(); }
  else if (h === "#/about") { active = h; aboutView(); }
  else if (h === "#/settings") { active = h; settingsView(); }
  else overviewView();
  buildNav(active);
}
function applyPrefs() { document.body.classList.toggle("reduce", !!data().reduce); }
function paintUser() {
  $("#avatar").textContent = currentUser ? currentUser.charAt(0).toUpperCase() : "?";
  applyPrefs();
  buildNav(location.hash || "#/");
}
const closeDrawer = () => { $("#side").classList.remove("open"); $("#scrim").hidden = true; };
$("#menuBtn").addEventListener("click", () => { const o = $("#side").classList.toggle("open"); $("#scrim").hidden = !o; });
$("#scrim").addEventListener("click", closeDrawer);
$("#avatar").addEventListener("click", () => { location.hash = "#/profile"; });
const doLogout = () => { location.hash = "#/"; showLogin(); };

$("#nav").addEventListener("click", (e) => {
  const b = e.target.closest("button");
  if (!b) return;
  if (b.dataset.act === "logout") { doLogout(); return; }
  if (b.dataset.href) { if (location.hash === b.dataset.href || (!location.hash && b.dataset.href === "#/")) route(); else location.hash = b.dataset.href; }
});
view.addEventListener("click", (e) => {
  const b = e.target.closest("[data-act]");
  if (!b) return;
  const act = b.dataset.act, d = data();
  if (act === "back") { location.hash = B.q ? "#/search/" + encodeURIComponent(B.q) : B.cat ? "#/browse/" + encodeURIComponent(B.cat) : "#/browse"; }
  else if (act === "star") { const on = toggleSaved(b.dataset.t); b.classList.toggle("on", on); b.querySelector("span").textContent = on ? "Saved" : "Save"; }
  else if (act === "goal") { d.goal = +b.dataset.v; save(); route(); }
  else if (act === "answer") { answerQuiz(b); }
  else if (act === "again") { quizView(true); }
  else if (act === "clearHist") { d.hist = []; save(); route(); }
  else if (act === "size") { d.size = +b.dataset.v; save(); route(); }
  else if (act === "motion") { d.reduce = b.dataset.v === "1"; save(); applyPrefs(); route(); }
  else if (act === "reset") { if (confirm("Reset all of your progress on this device?")) { d.read = {}; d.opens = {}; d.saved = []; d.hist = []; save(); route(); } }
});

/* ---------- search box and suggestions ---------- */
const input = $("#q"), sugg = $("#sugg");
let suggItems = [], suggIndex = -1;
function closeSugg() { sugg.classList.remove("open"); suggIndex = -1; }
function paintSugg() { [...sugg.children].forEach((b, k) => b.classList.toggle("on", k === suggIndex)); }
input.addEventListener("input", () => {
  const q = input.value.trim().toLowerCase();
  suggItems = q ? ARTICLES.map((a, i) => [a, i]).filter((p) => p[0].title.toLowerCase().includes(q)).slice(0, 6) : [];
  if (!suggItems.length) { closeSugg(); return; }
  sugg.innerHTML = suggItems.map((p) => `<button type="button" data-i="${p[1]}">${esc(p[0].title)} <span>(${esc(p[0].category)})</span></button>`).join("");
  suggIndex = -1;
  sugg.classList.add("open");
});
input.addEventListener("keydown", (e) => {
  if (!sugg.classList.contains("open")) return;
  if (e.key === "ArrowDown") { suggIndex = (suggIndex + 1) % suggItems.length; paintSugg(); e.preventDefault(); }
  else if (e.key === "ArrowUp") { suggIndex = suggIndex <= 0 ? suggItems.length - 1 : suggIndex - 1; paintSugg(); e.preventDefault(); }
  else if (e.key === "Escape") closeSugg();
  else if (e.key === "Enter" && suggIndex >= 0) { e.preventDefault(); location.hash = "#/article/" + suggItems[suggIndex][1]; input.blur(); }
});
sugg.addEventListener("mousedown", (e) => e.preventDefault());
sugg.addEventListener("click", (e) => { const b = e.target.closest("button"); if (b) { location.hash = "#/article/" + b.dataset.i; input.blur(); } });
input.addEventListener("blur", () => setTimeout(closeSugg, 150));
$("#form").addEventListener("submit", (e) => {
  e.preventDefault();
  closeSugg();
  const q = input.value.trim();
  location.hash = q ? "#/search/" + encodeURIComponent(q) : "#/browse";
  input.blur();
});


/* ---------- login: the same lamp scene as the desktop app, accounts kept in this browser ---------- */
const ACC_KEY = "searchit.accounts", SESSION_KEY = "searchit.session", ITER = 100000;
const loginEl = $("#login"), lampBtn = $("#lampBtn");
const auUser = $("#auUser"), auEmail = $("#auEmail"), auPass = $("#auPass"), auMsg = $("#auMsg"), auGo = $("#auGo");
let registerMode = false;

function loadAccounts() { try { return JSON.parse(localStorage.getItem(ACC_KEY)) || {}; } catch (e) { return {}; } }
function saveAccounts(a) { try { localStorage.setItem(ACC_KEY, JSON.stringify(a)); return true; } catch (e) { return false; } }
const toB64 = (buf) => btoa(String.fromCharCode(...new Uint8Array(buf)));
const fromB64 = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));
async function hashPw(pw, salt, iter) {
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(pw), "PBKDF2", false, ["deriveBits"]);
  return toB64(await crypto.subtle.deriveBits({ name: "PBKDF2", hash: "SHA-256", salt, iterations: iter }, key, 256));
}
function sameText(a, b) {
  if (a.length !== b.length) return false;
  let d = 0;
  for (let i = 0; i < a.length; i++) d |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return d === 0;
}
function findAccount(idf) {
  const accts = loadAccounts(), k = idf.toLowerCase();
  return accts[k] || Object.values(accts).find((a) => (a.email || "").toLowerCase() === k) || null;
}
function setMsg(text, bad) { auMsg.textContent = text; auMsg.className = "msg" + (text ? (bad ? " err" : " ok") : ""); }

/* ----- the lamp scene (canvas port of LampScene.java; sizes are in "units" = height / 900) ----- */
const cv = $("#scene"), ctx = cv.getContext("2d");
const THEMES = ["#38bdf8", "#a78bfa", "#f472b6", "#2dd4bf"];
const THEME_RGB = THEMES.map((h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16)));
let themeIdx = -1, theme = THEME_RGB[0], lit = false, busy = false, glow = 0, pullAmt = 0, tickV = 0, lastT = 0, raf = 0;

function seeded(seed) {
  return () => { seed |= 0; seed = (seed + 0x6D2B79F5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}
const rnd = seeded(11);
const dots = Array.from({ length: 30 }, () => ({ x: rnd(), y: rnd(), r: 6 + rnd() * 40, sp: 0.0004 + rnd() * 0.0012, ph: rnd() * 6.28, ring: Math.floor(rnd() * 3) === 0 }));

const rgba = (c, a) => `rgba(${c[0]},${c[1]},${c[2]},${Math.max(0, Math.min(1, a))})`;
const hexRgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const mixC = (a, b, t) => { t = Math.max(0, Math.min(1, t)); return [0, 1, 2].map((i) => Math.round(a[i] + (b[i] - a[i]) * t)); };
const rgbStr = (c) => `rgb(${c[0]},${c[1]},${c[2]})`;
const C = { dark1: hexRgb("#1b2238"), dark2: hexRgb("#0e1324"), leg: hexRgb("#2a3552"), pole: hexRgb("#8f9db8"), hub: hexRgb("#aab6cc"), white: [255, 255, 255] };

/* phone (portrait): the lamp sits on the left side and shrinks to fit above the card, so it can always be touched */
let uPort = null;
function portraitTarget() {
  const w = cv.clientWidth, h = cv.clientHeight;
  const base = Math.min(w / 460, h / 900) * 0.8;
  if (!lit) return base;
  const top = document.querySelector(".lcard").getBoundingClientRect().top;
  return Math.max(0.34, Math.min(base, (top - 14) / 505));
}
function geom() {
  const w = cv.clientWidth, h = cv.clientHeight, portrait = h > w;
  if (!portrait) return { w, h, u: h / 900, cx: w * 0.26, portrait, yo: 0 };
  if (uPort === null) uPort = portraitTarget();
  const u = uPort;
  return { w, h, u, cx: Math.max(w * 0.27, 125 * u + 8), portrait, yo: -60 * u };
}
function cordLen(u) { return (170 + 45 * pullAmt) * u; }
function hitLamp(x, y) {
  const g = geom(), u = g.u, cx = g.cx, pad = 8;
  y -= g.yo;
  const inShade = x >= cx - 115 * u - pad && x <= cx + 115 * u + pad && y >= 140 * u - pad && y <= 340 * u + pad;
  const cordX = cx + 24 * u, bottom = 336 * u + cordLen(u) + 24 * u;
  const inCord = x >= cordX - 18 * u - pad && x <= cordX + 18 * u + pad && y >= 330 * u && y <= bottom + pad;
  return inShade || inCord;
}

function animate(ms, fn) {
  const t0 = performance.now();
  const f = (now) => { const t = Math.min(1, (now - t0) / ms); fn(1 - Math.pow(1 - t, 3), t); if (t < 1) requestAnimationFrame(f); };
  requestAnimationFrame(f);
}

function pullCord() {
  if (busy) return;
  busy = true;
  animate(380, (e, t) => { pullAmt = Math.sin(Math.PI * t); });
  lit = !lit;
  if (lit) {
    themeIdx = (themeIdx + 1) % THEMES.length;
    theme = THEME_RGB[themeIdx];
    loginEl.style.setProperty("--acc", THEMES[themeIdx]);
    if (window.matchMedia("(hover: hover)").matches) setTimeout(() => { if (lit) auUser.focus({ preventScroll: true }); }, 400);
  }
  loginEl.classList.toggle("lit", lit);
  const from = glow, to = lit ? 1 : 0;
  animate(lit ? 900 : 600, (e) => { glow = from + (to - from) * e; });
  setTimeout(() => { busy = false; }, 1000);
}
cv.addEventListener("pointerdown", (e) => { const r = cv.getBoundingClientRect(); if (hitLamp(e.clientX - r.left, e.clientY - r.top)) pullCord(); });
cv.addEventListener("pointermove", (e) => { const r = cv.getBoundingClientRect(); cv.style.cursor = hitLamp(e.clientX - r.left, e.clientY - r.top) ? "pointer" : "default"; });
lampBtn.addEventListener("click", pullCord);

function draw() {
  const g = geom(), w = g.w, h = g.h, u = g.u, cx = g.cx;
  const dpr = window.devicePixelRatio || 1;
  if (cv.width !== Math.round(w * dpr) || cv.height !== Math.round(h * dpr)) { cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr); }
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  const shadeTop = 160 * u, shadeBottom = 330 * u, floor = 800 * u;

  // room
  let gr = ctx.createLinearGradient(0, 0, 0, h);
  gr.addColorStop(0, "#060914"); gr.addColorStop(1, "#0b1020");
  ctx.fillStyle = gr; ctx.fillRect(0, 0, w, h);
  ctx.save(); ctx.translate(0, g.yo);
  if (glow > 0.01) {
    gr = ctx.createRadialGradient(cx, 300 * u, 0, cx, 300 * u, 720 * u);
    gr.addColorStop(0, rgba(theme, 0.333 * glow)); gr.addColorStop(1, rgba(theme, 0));
    ctx.fillStyle = gr; ctx.fillRect(0, 0, w, h);
  }

  // floating light circles
  const k = 0.18 + 0.82 * glow;
  for (const d of dots) {
    const x = d.x * w + Math.sin(tickV * 0.6 + d.ph) * 14, y = d.y * h, r = d.r * u;
    ctx.beginPath(); ctx.arc(x, y, r, 0, 6.2832);
    if (d.ring) { ctx.strokeStyle = rgba(theme, 0.275 * k); ctx.lineWidth = 1.4; ctx.stroke(); }
    else { ctx.fillStyle = rgba(theme, 0.133 * k); ctx.fill(); }
  }

  // light cone, floor pool and halo
  if (glow > 0.01) {
    ctx.beginPath();
    ctx.moveTo(cx - 105 * u, shadeBottom); ctx.lineTo(cx + 105 * u, shadeBottom);
    ctx.lineTo(cx + 430 * u, floor); ctx.lineTo(cx - 430 * u, floor); ctx.closePath();
    gr = ctx.createLinearGradient(0, shadeBottom, 0, floor);
    gr.addColorStop(0, rgba(theme, 0.41 * glow)); gr.addColorStop(1, rgba(theme, 0.031 * glow));
    ctx.fillStyle = gr; ctx.fill();

    ctx.save(); ctx.translate(cx, floor); ctx.scale(1, 0.16);
    gr = ctx.createRadialGradient(0, 0, 0, 0, 0, 420 * u);
    gr.addColorStop(0, rgba(theme, 0.43 * glow)); gr.addColorStop(1, rgba(theme, 0));
    ctx.fillStyle = gr; ctx.fillRect(-420 * u, -420 * u, 840 * u, 840 * u);
    ctx.restore();

    gr = ctx.createRadialGradient(cx, shadeBottom - 40 * u, 0, cx, shadeBottom - 40 * u, 260 * u);
    gr.addColorStop(0, rgba(theme, 0.37 * glow)); gr.addColorStop(1, rgba(theme, 0));
    ctx.fillStyle = gr; ctx.fillRect(cx - 260 * u, shadeBottom - 300 * u, 520 * u, 520 * u);
  }

  // legs, pole, hub
  ctx.lineCap = "round"; ctx.lineJoin = "round"; ctx.setLineDash([]);
  ctx.lineWidth = 7 * u; ctx.strokeStyle = rgbStr(C.leg);
  ctx.beginPath();
  ctx.moveTo(cx, 620 * u); ctx.lineTo(cx - 130 * u, floor);
  ctx.moveTo(cx, 620 * u); ctx.lineTo(cx + 130 * u, floor);
  ctx.moveTo(cx, 620 * u); ctx.lineTo(cx + 28 * u, floor - 30 * u);
  ctx.stroke();
  ctx.lineWidth = 6 * u; ctx.strokeStyle = rgbStr(C.pole);
  ctx.beginPath(); ctx.moveTo(cx, shadeBottom); ctx.lineTo(cx, 620 * u); ctx.stroke();
  ctx.fillStyle = rgbStr(C.hub);
  ctx.beginPath(); ctx.ellipse(cx, 620 * u, 9 * u, 14 * u, 0, 0, 6.2832); ctx.fill();

  // finial
  ctx.lineWidth = 3 * u; ctx.strokeStyle = rgbStr(C.pole);
  ctx.beginPath(); ctx.moveTo(cx, shadeTop); ctx.lineTo(cx, shadeTop - 22 * u); ctx.stroke();
  ctx.fillStyle = rgbStr(C.pole);
  ctx.beginPath(); ctx.arc(cx, shadeTop - 25 * u, 5 * u, 0, 6.2832); ctx.fill();

  // shade
  const bright = mixC(theme, C.white, 0.35);
  const shadePath = () => { ctx.beginPath(); ctx.moveTo(cx - 50 * u, shadeTop); ctx.lineTo(cx + 50 * u, shadeTop); ctx.lineTo(cx + 115 * u, shadeBottom); ctx.lineTo(cx - 115 * u, shadeBottom); ctx.closePath(); };
  gr = ctx.createLinearGradient(cx - 115 * u, 0, cx + 115 * u, 0);
  const edge = rgbStr(mixC(C.dark2, theme, 0.55 * glow));
  gr.addColorStop(0, edge); gr.addColorStop(0.5, rgbStr(mixC(C.dark1, bright, 0.85 * glow))); gr.addColorStop(1, edge);
  shadePath(); ctx.fillStyle = gr; ctx.fill();

  ctx.save(); shadePath(); ctx.clip();
  ctx.lineWidth = 1; ctx.strokeStyle = `rgba(0,0,0,${(60 - 30 * glow) / 255})`;
  ctx.beginPath();
  for (let i = 1; i < 18; i++) {
    ctx.moveTo(cx - 50 * u + i * (100 * u / 18), shadeTop);
    ctx.lineTo(cx - 115 * u + i * (230 * u / 18), shadeBottom);
  }
  ctx.stroke(); ctx.restore();

  ctx.beginPath(); ctx.ellipse(cx, shadeBottom, 115 * u, 14 * u, 0, 0, 6.2832);
  ctx.fillStyle = rgbStr(mixC(C.dark2, bright, 0.95 * glow)); ctx.fill();
  ctx.lineWidth = 1.5; ctx.strokeStyle = rgbStr(mixC(C.leg, theme, glow)); ctx.stroke();
  ctx.beginPath(); ctx.ellipse(cx, shadeTop, 50 * u, 5 * u, 0, 0, 6.2832);
  ctx.fillStyle = rgbStr(mixC(C.dark1, theme, 0.4 * glow)); ctx.fill();

  // pull cord
  const cordX = cx + 24 * u, y0 = 336 * u, y1 = y0 + cordLen(u);
  ctx.lineWidth = 2.4 * u; ctx.setLineDash([2 * u, 3 * u]); ctx.strokeStyle = rgbStr(mixC(C.pole, theme, 0.5 * glow));
  ctx.beginPath(); ctx.moveTo(cordX, y0); ctx.lineTo(cordX, y1); ctx.stroke(); ctx.setLineDash([]);
  ctx.fillStyle = rgbStr(mixC(C.hub, theme, 0.6 * glow));
  ctx.beginPath(); ctx.ellipse(cordX, y1 + 6 * u, 6 * u, 8 * u, 0, 0, 6.2832); ctx.fill();

  // hint text
  const pulse = lit ? 0.6 : 0.5 + 0.35 * Math.sin(tickV * 1.6);
  ctx.font = "700 12px Rajdhani, 'Segoe UI', sans-serif";
  if ("letterSpacing" in ctx) ctx.letterSpacing = "2.6px";
  ctx.fillStyle = `rgba(170,182,204,${pulse})`;
  ctx.textBaseline = "middle";
  const hint = lit ? "PULL AGAIN TO DIM" : "PULL THE CORD TO LIGHT UP";
  ctx.textAlign = "left";
  if (g.portrait) {
    const words = hint.split(" "), half = Math.ceil(words.length / 2);
    ctx.fillText(words.slice(0, half).join(" "), cordX + 22 * u, y1 + 2 * u);
    ctx.fillText(words.slice(half).join(" "), cordX + 22 * u, y1 + 2 * u + 18);
  } else { ctx.fillText(hint, cordX + 26 * u, y1 + 6 * u); }
  ctx.restore();
}

function frame(now) {
  raf = requestAnimationFrame(frame);
  const dt = Math.min(100, now - (lastT || now)); lastT = now;
  tickV += 0.12 * dt / 60;
  if (cv.clientHeight > cv.clientWidth) { const t = portraitTarget(); uPort = uPort === null ? t : uPort + (t - uPort) * 0.14; }
  for (const d of dots) { d.y -= d.sp * dt / 60; if (d.y < -0.1) d.y = 1.1; }
  draw();
}
if (document.fonts && document.fonts.load) {
  ["700 12px Rajdhani", "500 17px Rajdhani", "700 34px Audiowide"].forEach((f) => document.fonts.load(f).catch(() => {}));
}
function startScene() { if (!raf) { lastT = 0; raf = requestAnimationFrame(frame); } }
function stopScene() { if (raf) { cancelAnimationFrame(raf); raf = 0; } }

/* ----- locking, login, logout ----- */
function lockPage(locked) {
  document.body.classList.toggle("locked", locked);
  $("#app").inert = locked;
}
function enter(user) {
  currentUser = user;
  try { localStorage.setItem(SESSION_KEY, user); } catch (e) { /* storage blocked */ }
  paintUser();
  auPass.value = "";
  setMsg("");
  loginEl.classList.add("gone");
  lockPage(false);
  setTimeout(() => { loginEl.hidden = true; stopScene(); }, 550);
  if (ARTICLES.length) route();
}
function showLogin() {
  currentUser = null;
  try { localStorage.removeItem(SESSION_KEY); } catch (e) { /* ignore */ }
  lit = false; glow = 0; busy = false; loginEl.classList.remove("lit");
  setMode(false);
  loginEl.hidden = false;
  void loginEl.offsetWidth;
  loginEl.classList.remove("gone");
  lockPage(true);
  startScene();
}

function setMode(register) {
  registerMode = register;
  $("#auTitle").textContent = register ? "Create account" : "Welcome back";
  $("#auSub").textContent = register ? "Join Search IT in a few seconds" : "The light's on. Log in to continue.";
  $("#auUserL").textContent = register ? "USERNAME" : "USERNAME OR EMAIL";
  $("#auEmailRow").hidden = !register;
  auGo.textContent = register ? "CREATE ACCOUNT" : "LOG IN";
  $("#auToggle").textContent = register ? "Already have an account? Log in" : "New here? Create an account";
  auPass.autocomplete = register ? "new-password" : "current-password";
}
$("#auToggle").addEventListener("click", () => { setMode(!registerMode); setMsg(""); });

$("#authForm").addEventListener("submit", async (e) => {
  e.preventDefault();
  setMsg("");
  const user = auUser.value.trim(), email = auEmail.value.trim(), pw = auPass.value;
  if (!window.crypto || !crypto.subtle) { setMsg("This browser cannot protect passwords here. Open the https website address.", true); return; }
  if (!user || !pw) { setMsg("Please enter your username and password.", true); return; }
  auGo.disabled = true;
  try {
    if (registerMode) {
      if (!/^[A-Za-z0-9_.-]{3,20}$/.test(user)) { setMsg("Username: 3-20 letters, numbers, . _ or -", true); return; }
      if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) { setMsg("Please enter a valid email address.", true); return; }
      if (pw.length < 6) { setMsg("Password must be at least 6 characters.", true); return; }
      if (findAccount(user) || findAccount(email)) { setMsg("That username or email is already taken.", true); return; }
      const accts = loadAccounts(), salt = crypto.getRandomValues(new Uint8Array(16));
      accts[user.toLowerCase()] = { user, email, salt: toB64(salt), iter: ITER, hash: await hashPw(pw, salt, ITER) };
      if (!saveAccounts(accts)) { setMsg("Could not save the account (browser storage is blocked).", true); return; }
      setMode(false); auEmail.value = ""; auPass.value = "";
      setMsg("Account created. You can log in now.", false);
    } else {
      const a = findAccount(user);
      if (!a || !sameText(await hashPw(pw, fromB64(a.salt), a.iter), a.hash)) { setMsg("Wrong username or password.", true); return; }
      enter(a.user);
    }
  } finally { auGo.disabled = false; }
});
$("#auEye").addEventListener("click", () => {
  const show = auPass.type === "password";
  auPass.type = show ? "text" : "password";
  const eye = $("#auEye");
  eye.classList.toggle("on", show);
  eye.setAttribute("aria-pressed", String(show));
  eye.setAttribute("aria-label", show ? "Hide password" : "Show password");
  auPass.focus({ preventScroll: true });
});
(function initSession() {
  let saved = null;
  try { saved = localStorage.getItem(SESSION_KEY); } catch (e) { /* ignore */ }
  const a = saved && loadAccounts()[saved.toLowerCase()];
  if (a) { currentUser = a.user; paintUser(); loginEl.hidden = true; }
  else { lockPage(true); startScene(); }
})();

/* ---------- start ---------- */
window.addEventListener("hashchange", route);
fetch("articles.json")
  .then((r) => { if (!r.ok) throw new Error("HTTP " + r.status); return r.json(); })
  .then((list) => { ARTICLES = list; return fetch("quiz.json").then((r) => r.ok ? r.json() : []).then((qs) => { QUIZ = qs; }).catch(() => {}); })
  .then(() => route())
  .catch((err) => { view.innerHTML = `<p class="empty">Could not load the articles (${esc(err.message)}). Open this page from the website address, not as a file.</p>`; });

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => navigator.serviceWorker.register("service-worker.js").catch(() => {}));
}
</script>
</body>
</html>
HTMLEOF
cat docs/index.part1 docs/index.part2 > docs/index.html
rm docs/index.part1 docs/index.part2
echo "docs/index.html written. Done."
