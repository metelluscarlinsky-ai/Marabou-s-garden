#!/usr/bin/env bash
# Marabou's Garden — Nouvo design LUX. Kouri nan dosye pwojè a:  bash instale-lux.sh
# Li fè kopi sekou nan backup-lux-AAAAMMJJ-HHMM/ anvan l ekri. Pa touche server.js, db.js, admin.html, track.css.
set -e
B="backup-lux-$(date +%Y%m%d-%H%M)"; mkdir -p "$B"
for f in style.css index.html menu.html ambians.html avis.html checkout.html rezèvasyon.html track.html; do [ -f "$f" ] && cp "$f" "$B/$f"; done; true

cat > 'style.css' <<'MG_LUX_1'
/* =====================================================================
   style.css — Marabou's Garden Bar & Grill  ·  "Lux" (nwa + vèt fonse + lò + wouj)
   Menm klas HTML yo ak anvan; ajoute kèk klas nouvo (brand, chips, cart-bar, steps...).
   ===================================================================== */
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Playfair+Display:wght@500;600;700;800&display=swap');

:root {
  --bg: #0a0d0b;
  --bg-2: #0f1411;
  --card: #141a16;
  --card-2: #1a221d;
  --line: rgba(255, 255, 255, .09);
  --text: #f5efe4;
  --muted: #a9a496;
  --accent-color: #fca311;          /* jòn anbre (non ansyen an kenbe) */
  --gold: #e9b44c;
  --gold-2: #fca311;
  --red: #c1121f;
  --green-deep: #0f2a1f;
  --success-color: #4ade80;
  --radius: 16px;
  --shadow: 0 18px 50px rgba(0, 0, 0, .45);
  --serif: 'Playfair Display', Georgia, 'Times New Roman', serif;
  --sans: 'Inter', system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif;
}

*, *::before, *::after { box-sizing: border-box; }
html { scroll-behavior: smooth; -webkit-text-size-adjust: 100%; }
body {
  margin: 0; font-family: var(--sans); color: var(--text); line-height: 1.6;
  background:
    radial-gradient(900px 500px at 85% -10%, rgba(15, 80, 50, .35), transparent 60%),
    radial-gradient(700px 400px at -10% 20%, rgba(193, 18, 31, .12), transparent 60%),
    var(--bg);
  background-attachment: fixed;
  min-height: 100vh; display: flex; flex-direction: column;
}
img { max-width: 100%; display: block; }
a { color: var(--gold); }
::selection { background: var(--gold-2); color: #1a1000; }
:focus-visible { outline: 3px solid var(--gold-2); outline-offset: 3px; border-radius: 6px; }

/* ---------- Header ---------- */
header {
  position: sticky; top: 0; z-index: 100;
  display: flex; align-items: center; justify-content: space-between; gap: 16px;
  padding: 10px clamp(14px, 4vw, 48px);
  background: rgba(10, 13, 11, .82); backdrop-filter: blur(14px); -webkit-backdrop-filter: blur(14px);
  border-bottom: 1px solid var(--line);
}
header::after { content: ''; position: absolute; left: 0; right: 0; bottom: -1px; height: 1px; background: linear-gradient(90deg, transparent, var(--gold-2), transparent); opacity: .55; }
.brand { display: flex; align-items: center; gap: 12px; text-decoration: none; color: var(--text); flex-shrink: 0; }
.brand img, header > img { width: 48px; height: 48px; border-radius: 50%; object-fit: cover; border: 2px solid var(--gold-2); box-shadow: 0 0 0 4px rgba(252, 163, 17, .12); }
.brand-text { font-family: var(--serif); font-weight: 700; font-size: 1.25rem; letter-spacing: .02em; line-height: 1.05; }
.brand-text small { display: block; font-family: var(--sans); font-weight: 500; font-size: .62rem; letter-spacing: .28em; text-transform: uppercase; color: var(--gold); margin-top: 3px; }
nav { display: flex; align-items: center; gap: 4px; }
nav a {
  position: relative; text-decoration: none; color: var(--text); opacity: .82;
  font-size: .82rem; font-weight: 600; letter-spacing: .12em; text-transform: uppercase;
  padding: 10px 14px; border-radius: 999px; transition: .25s; white-space: nowrap;
}
nav a:hover { opacity: 1; color: var(--gold); }
nav a.active { opacity: 1; color: var(--gold-2); }
nav a.active::after { content: ''; position: absolute; left: 14px; right: 14px; bottom: 4px; height: 2px; background: var(--gold-2); border-radius: 2px; }
nav a.cart-icon-btn {
  margin-left: 8px; opacity: 1; color: #1a1000; background: linear-gradient(135deg, #ffd27a, var(--gold-2));
  box-shadow: 0 6px 18px rgba(252, 163, 17, .3);
}
nav a.cart-icon-btn:hover { color: #1a1000; transform: translateY(-1px); box-shadow: 0 10px 24px rgba(252, 163, 17, .4); }
nav a.cart-icon-btn::after { display: none; }

/* ---------- Bouton ---------- */
.btn {
  display: inline-flex; align-items: center; justify-content: center; gap: 8px; cursor: pointer;
  font: 700 .85rem/1 var(--sans); letter-spacing: .12em; text-transform: uppercase; text-decoration: none;
  padding: 15px 28px; border-radius: 999px; border: 2px solid transparent;
  color: #1a1000; background: linear-gradient(135deg, #ffd27a 0%, var(--gold-2) 100%);
  box-shadow: 0 8px 24px rgba(252, 163, 17, .28); transition: transform .2s, box-shadow .2s, background .2s;
}
.btn:hover { transform: translateY(-2px); box-shadow: 0 14px 32px rgba(252, 163, 17, .42); }
.btn:active { transform: translateY(0); }
.btn:disabled { opacity: .6; cursor: not-allowed; transform: none; }
.btn-outline { background: transparent; color: var(--gold); border-color: var(--gold-2); box-shadow: none; }
.btn-outline:hover { background: var(--gold-2); color: #1a1000; }
.btn-success { background: linear-gradient(135deg, #5be08c, #22a559); color: #04210f; box-shadow: 0 8px 24px rgba(34, 165, 89, .3); }
.btn-success:hover { box-shadow: 0 14px 32px rgba(34, 165, 89, .45); }
.btn-sm { padding: 11px 18px; font-size: .75rem; }

/* ---------- Hero / slider ---------- */
.slider-container { position: relative; height: clamp(520px, 86vh, 800px); overflow: hidden; background: #000; }
.slide { position: absolute; inset: 0; background-size: cover; background-position: center; opacity: 0; transition: opacity 1.2s ease; }
.slide.active { opacity: 1; animation: kenburns 9s ease-out both; }
@keyframes kenburns { from { transform: scale(1.02); } to { transform: scale(1.1); } }
.slide-overlay {
  position: absolute; inset: 0; display: flex; flex-direction: column; justify-content: center; align-items: flex-start;
  padding: 0 clamp(20px, 8vw, 120px);
  background: linear-gradient(90deg, rgba(5, 8, 6, .92) 0%, rgba(5, 8, 6, .62) 48%, rgba(5, 8, 6, .15) 100%),
              linear-gradient(0deg, rgba(10, 13, 11, 1) 0%, transparent 28%);
}
.slide-overlay h1 { font-family: var(--serif); font-weight: 800; font-size: clamp(2.5rem, 7.5vw, 5.4rem); line-height: 1.02; margin: 0 0 18px; max-width: 14ch; letter-spacing: -.01em; text-shadow: 0 4px 30px rgba(0, 0, 0, .5); }
.slide-overlay h1::first-line { color: var(--text); }
.slide-overlay p { max-width: 520px; font-size: clamp(1rem, 2.2vw, 1.2rem); color: #e6dfd0; margin: 0 0 30px; }
.slide .btn-group, .btn-group { display: flex; flex-wrap: wrap; gap: 14px; }
.slide.active .slide-overlay > * { animation: fadeUp .9s .15s both cubic-bezier(.2, .7, .2, 1); }
.slide.active .slide-overlay > *:nth-child(2) { animation-delay: .3s; }
.slide.active .slide-overlay > *:nth-child(3) { animation-delay: .45s; }
@keyframes fadeUp { from { opacity: 0; transform: translateY(26px); } to { opacity: 1; transform: none; } }

.hero-badges { display: flex; flex-wrap: wrap; justify-content: center; gap: 12px 28px; padding: 18px 20px; background: var(--green-deep); border-block: 1px solid var(--line); font-size: .85rem; font-weight: 600; letter-spacing: .06em; color: #e9e3d4; }
.hero-badges span { display: inline-flex; align-items: center; gap: 8px; }
.hero-badges b { color: var(--gold-2); font-weight: 700; }

/* ---------- Seksyon jeneral ---------- */
.page-container { width: 100%; max-width: 1200px; margin: 0 auto; padding: clamp(36px, 6vw, 72px) clamp(16px, 4vw, 32px); flex: 1; }
.section { width: 100%; max-width: 1200px; margin: 0 auto; padding: clamp(48px, 7vw, 96px) clamp(16px, 4vw, 32px); }
.eyebrow { display: block; text-align: center; font-size: .72rem; font-weight: 700; letter-spacing: .38em; text-transform: uppercase; color: var(--gold-2); margin-bottom: 10px; }
.page-title {
  font-family: var(--serif); font-weight: 700; font-size: clamp(2rem, 5vw, 3.2rem); line-height: 1.12;
  text-align: center; margin: 0 0 clamp(28px, 5vw, 52px); color: var(--text);
}
.page-title::after { content: ''; display: block; width: 84px; height: 3px; margin: 18px auto 0; border-radius: 3px; background: linear-gradient(90deg, transparent, var(--gold-2), transparent); }
.section-sub { text-align: center; color: var(--muted); max-width: 620px; margin: -22px auto 40px; }

/* ---------- Features ---------- */
.features-section { width: 100%; max-width: 1200px; margin: 0 auto; padding: clamp(48px, 7vw, 96px) clamp(16px, 4vw, 32px); }
.features-grid-pro { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 24px; }
.feature-card-pro {
  background: linear-gradient(160deg, var(--card-2), var(--card)); border: 1px solid var(--line); border-radius: var(--radius);
  padding: 36px 28px; text-align: center; transition: .3s; position: relative; overflow: hidden;
}
.feature-card-pro::before { content: ''; position: absolute; inset: 0 0 auto 0; height: 3px; background: linear-gradient(90deg, var(--red), var(--gold-2)); transform: scaleX(0); transform-origin: left; transition: transform .4s; }
.feature-card-pro:hover { transform: translateY(-8px); border-color: rgba(252, 163, 17, .4); box-shadow: var(--shadow); }
.feature-card-pro:hover::before { transform: scaleX(1); }
.feature-icon { width: 72px; height: 72px; margin: 0 auto 20px; border-radius: 50%; display: grid; place-items: center; background: radial-gradient(circle at 30% 30%, rgba(252, 163, 17, .25), rgba(252, 163, 17, .06)); border: 1px solid rgba(252, 163, 17, .4); }
.feature-icon svg { width: 34px; height: 34px; fill: var(--gold-2); }
.feature-card-pro h3 { font-family: var(--serif); font-size: 1.4rem; margin: 0 0 10px; }
.feature-card-pro p { color: var(--muted); margin: 0; }

/* ---------- Etap yo (kijan sa mache) ---------- */
.steps { display: grid; grid-template-columns: repeat(auto-fit, minmax(230px, 1fr)); gap: 28px; counter-reset: st; }
.step { text-align: center; padding: 10px 14px; position: relative; }
.step::before { counter-increment: st; content: counter(st); display: grid; place-items: center; width: 58px; height: 58px; margin: 0 auto 16px; border-radius: 50%; font: 700 1.4rem var(--serif); color: #1a1000; background: linear-gradient(135deg, #ffd27a, var(--gold-2)); box-shadow: 0 0 0 8px rgba(252, 163, 17, .12); }
.step h3 { font-family: var(--serif); margin: 0 0 8px; font-size: 1.25rem; }
.step p { color: var(--muted); margin: 0; }

/* ---------- Bann imaj k ap defile ---------- */
.marquee-section { overflow: hidden; padding: 20px 0; border-block: 1px solid var(--line); background: var(--bg-2); }
.marquee-content { display: flex; width: max-content; animation: marquee 45s linear infinite; }
.marquee-section:hover .marquee-content { animation-play-state: paused; }
.marquee-content img { height: clamp(130px, 20vw, 200px); width: auto; aspect-ratio: 3 / 2; object-fit: cover; margin-right: 16px; border-radius: 14px; border: 1px solid var(--line); filter: saturate(1.1); }
@keyframes marquee { to { transform: translateX(-50%); } }

/* ---------- Vlog ---------- */
.vlog-section { text-align: center; width: 100%; max-width: 980px; margin: 0 auto; padding: clamp(48px, 7vw, 96px) clamp(16px, 4vw, 32px); }
.vlog-section p { color: var(--muted) !important; }
.video-wrapper { position: relative; padding-top: 56.25%; border-radius: 20px; overflow: hidden; border: 1px solid rgba(252, 163, 17, .35); box-shadow: var(--shadow); background: #000; }
.video-wrapper iframe { position: absolute; inset: 0; width: 100%; height: 100%; border: 0; }

/* ---------- CTA ---------- */
.cta-band {
  margin: 0 auto; max-width: 1200px; border-radius: 24px; text-align: center; overflow: hidden; position: relative;
  padding: clamp(40px, 6vw, 72px) 24px; border: 1px solid rgba(252, 163, 17, .3);
  background: radial-gradient(600px 240px at 50% 0, rgba(252, 163, 17, .22), transparent 70%), linear-gradient(135deg, #1a0a0c, var(--green-deep));
}
.cta-band h2 { font-family: var(--serif); font-size: clamp(1.8rem, 4.5vw, 3rem); margin: 0 0 10px; }
.cta-band p { color: #d9d2c3; margin: 0 0 26px; }

/* ---------- Meni ---------- */
.menu-hero { text-align: center; padding: 0 0 8px; }
.chips { display: flex; justify-content: center; flex-wrap: wrap; gap: 10px; margin: 0 0 22px; }
.chip { cursor: pointer; font: 600 .8rem var(--sans); letter-spacing: .1em; text-transform: uppercase; padding: 11px 20px; border-radius: 999px; background: transparent; color: var(--text); border: 1px solid var(--line); transition: .2s; }
.chip:hover { border-color: var(--gold-2); color: var(--gold); }
.chip.on { background: var(--gold-2); border-color: var(--gold-2); color: #1a1000; }
.search-box { max-width: 460px; margin: 0 auto 34px; }
.menu-grid, .dish-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(290px, 1fr)); gap: 28px; }
.menu-item {
  position: relative; display: flex; flex-direction: column; overflow: hidden; border-radius: 20px;
  background: linear-gradient(170deg, var(--card-2), var(--card)); border: 1px solid var(--line); transition: transform .35s, box-shadow .35s, border-color .35s;
}
.menu-item:hover { transform: translateY(-8px); box-shadow: var(--shadow); border-color: rgba(252, 163, 17, .45); }
.menu-item > img { width: 100%; aspect-ratio: 4 / 3; object-fit: cover; transition: transform .7s ease; background: var(--card); }
.menu-item:hover > img { transform: scale(1.07); }
.menu-item { isolation: isolate; }
.menu-item > img { position: relative; z-index: 0; }
.ribbon { position: absolute; top: 14px; left: 14px; z-index: 2; padding: 6px 12px; border-radius: 999px; font: 700 .68rem var(--sans); letter-spacing: .14em; text-transform: uppercase; color: #fff; background: var(--red); box-shadow: 0 6px 16px rgba(193, 18, 31, .45); }
.menu-item-info { display: flex; flex-direction: column; flex: 1; padding: 22px 22px 24px; }
.menu-item-info h3 { font-family: var(--serif); font-size: 1.45rem; margin: 0 0 8px; }
.menu-item-info p { color: var(--muted); margin: 0 0 16px; flex: 1; font-size: .95rem; }
.price { font-family: var(--serif); font-weight: 700; font-size: 1.6rem; color: var(--gold-2); margin-bottom: 14px; }
.menu-item-info .btn { width: 100%; }

/* ---------- Toast ---------- */
.toast-notification {
  position: fixed; left: 50%; bottom: 28px; z-index: 300; transform: translate(-50%, 30px); opacity: 0; pointer-events: none;
  max-width: calc(100vw - 32px); padding: 14px 24px; border-radius: 999px; font-weight: 600; text-align: center;
  background: rgba(20, 26, 22, .96); color: var(--text); border: 1px solid var(--gold-2); box-shadow: 0 14px 40px rgba(0, 0, 0, .55);
  transition: .35s cubic-bezier(.2, .8, .2, 1);
}
.toast-notification.show { opacity: 1; transform: translate(-50%, 0); }

/* ---------- Bar panye (mobil) ---------- */
.cart-bar {
  position: fixed; left: 12px; right: 12px; bottom: 12px; z-index: 150; display: none; align-items: center; justify-content: space-between; gap: 12px;
  padding: 14px 20px; border-radius: 999px; text-decoration: none; font-weight: 700; color: #1a1000;
  background: linear-gradient(135deg, #ffd27a, var(--gold-2)); box-shadow: 0 14px 40px rgba(0, 0, 0, .6);
}
.cart-bar.show { display: flex; animation: fadeUp .4s both; }
@media (min-width: 900px) { .cart-bar { left: auto; right: 28px; bottom: 28px; min-width: 320px; } }

/* ---------- Ambians ---------- */
.ambiance-content { display: grid; grid-template-columns: 1fr 1fr; gap: clamp(24px, 5vw, 64px); align-items: center; }
.ambiance-text h2 { font-family: var(--serif); font-size: clamp(1.7rem, 3.5vw, 2.5rem); margin: 0 0 18px; color: var(--gold) !important; }
.ambiance-text p { color: #d9d2c3; font-size: 1.05rem; }
.ambiance-img { position: relative; }
.ambiance-img::before { content: ''; position: absolute; inset: 18px -18px -18px 18px; border: 2px solid var(--gold-2); border-radius: 22px; opacity: .6; z-index: 0; }
.ambiance-img img { position: relative; z-index: 1; width: 100%; border-radius: 22px; box-shadow: var(--shadow); aspect-ratio: 4 / 3; object-fit: cover; }

/* ---------- Fòm ---------- */
label { display: block; font-size: .8rem; font-weight: 600; letter-spacing: .08em; text-transform: uppercase; color: var(--muted); margin-bottom: 8px; }
input, textarea, select {
  width: 100%; font: 500 1rem var(--sans); color: var(--text); background: rgba(255, 255, 255, .04);
  border: 1px solid var(--line); border-radius: 12px; padding: 14px 16px; transition: .2s;
}
input::placeholder, textarea::placeholder { color: #6f6b60; }
input:focus, textarea:focus, select:focus { outline: none; border-color: var(--gold-2); background: rgba(252, 163, 17, .06); box-shadow: 0 0 0 4px rgba(252, 163, 17, .15); }
textarea { resize: vertical; min-height: 90px; }
.form-group { margin-bottom: 20px; }
.form-container, .cart-container, .review-form-box, .reviews-list-box {
  background: linear-gradient(170deg, var(--card-2), var(--card)); border: 1px solid var(--line); border-radius: 22px;
  padding: clamp(22px, 4vw, 40px); box-shadow: var(--shadow);
}
.form-container { max-width: 620px; margin: 0 auto; }
.cart-container { max-width: 820px; margin: 0 auto; }
hr { border: 0 !important; height: 1px; background: var(--line); }

/* ---------- Panye ---------- */
.cart-item { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 16px 0; border-bottom: 1px solid var(--line); }
.cart-item-info h4 { margin: 0 0 4px; font-family: var(--serif); font-size: 1.15rem; }
.cart-item-info p { margin: 0; color: var(--muted); }
.cart-controls { display: inline-flex; align-items: center; gap: 12px; background: rgba(255, 255, 255, .05); border: 1px solid var(--line); border-radius: 999px; padding: 4px; }
.cart-controls button { width: 36px; height: 36px; border-radius: 50%; border: 0; cursor: pointer; font-size: 1.2rem; font-weight: 700; color: #1a1000; background: var(--gold-2); transition: .2s; }
.cart-controls button:hover { transform: scale(1.1); background: #ffd27a; }
.cart-controls span { min-width: 22px; text-align: center; font-weight: 700; }
.cart-total { text-align: right; font-family: var(--serif); font-size: 1.7rem; font-weight: 700; color: var(--gold-2); margin-top: 18px; }

/* ---------- Avis ---------- */
.reviews-layout { display: grid; grid-template-columns: minmax(280px, 420px) 1fr; gap: clamp(24px, 4vw, 48px); align-items: start; }
.review-form-box h2, .reviews-layout h2 { font-family: var(--serif); }
.star-rating { position: relative; display: inline-flex; flex-direction: row-reverse; justify-content: flex-end; gap: 4px; }
.star-rating input { position: absolute; opacity: 0; width: 1px; height: 1px; }
.star-rating label { margin: 0; font-size: 2.2rem; line-height: 1; letter-spacing: 0; color: #3a403b; cursor: pointer; transition: .15s; }
.star-rating input:checked ~ label, .star-rating label:hover, .star-rating label:hover ~ label { color: var(--gold-2); }
.star-rating input:focus-visible + label { outline: 3px solid var(--gold-2); border-radius: 6px; }
.reviews-list-box { max-height: 720px; overflow: auto; display: flex; flex-direction: column; gap: 16px; padding: 18px; }
.review-card { background: rgba(255, 255, 255, .035); border: 1px solid var(--line); border-left: 3px solid var(--gold-2); border-radius: 14px; padding: 18px 20px; }
.review-header { display: flex; justify-content: space-between; gap: 12px; align-items: baseline; margin-bottom: 4px; }
.review-header h4 { margin: 0; font-family: var(--serif); font-size: 1.1rem; }
.review-header span { color: var(--muted); font-size: .8rem; }
.review-stars { color: var(--gold-2); letter-spacing: 3px; margin-bottom: 8px; }

/* ---------- Top bar / footer ---------- */
.top-bar, .promo-strip { margin-top: auto; text-align: center; padding: 12px 16px; font-size: .78rem; font-weight: 700; letter-spacing: .2em; text-transform: uppercase; color: #1a1000; background: linear-gradient(90deg, var(--gold-2), #ffd27a, var(--gold-2)); }
footer { background: #060807; border-top: 1px solid var(--line); text-align: center; color: var(--muted); font-size: .9rem; }
footer > p { margin: 0; padding: 22px 16px; }
.site-footer .footer-grid { display: grid; grid-template-columns: 1.4fr 1fr 1fr 1fr; gap: 36px; max-width: 1200px; margin: 0 auto; padding: 56px clamp(16px, 4vw, 32px) 32px; text-align: left; }
.site-footer h4 { font-family: var(--serif); color: var(--text); font-size: 1.1rem; margin: 0 0 14px; }
.site-footer h4::after { content: ''; display: block; width: 32px; height: 2px; background: var(--gold-2); margin-top: 8px; }
.site-footer a { display: block; color: var(--muted); text-decoration: none; padding: 4px 0; transition: .2s; }
.site-footer a:hover { color: var(--gold-2); transform: translateX(4px); }
.footer-brand { display: flex; align-items: center; gap: 12px; margin-bottom: 14px; font-family: var(--serif); font-weight: 700; font-size: 1.3rem; color: var(--text); }
.footer-brand img { width: 48px; height: 48px; border-radius: 50%; object-fit: cover; border: 2px solid var(--gold-2); }
.footer-copy { border-top: 1px solid var(--line); padding: 20px 16px; text-align: center; font-size: .82rem; }

/* ---------- Ti anime ---------- */
.page-title, .menu-item, .feature-card-pro, .form-container, .cart-container, .review-card { animation: fadeUp .7s both cubic-bezier(.2, .7, .2, 1); }

/* ---------- Responsive ---------- */
@media (max-width: 1024px) {
  .site-footer .footer-grid { grid-template-columns: 1fr 1fr; }
  .reviews-layout { grid-template-columns: 1fr; }
}
@media (max-width: 900px) {
  header { flex-wrap: wrap; row-gap: 8px; padding-bottom: 6px; }
  nav { order: 3; width: 100%; overflow-x: auto; gap: 2px; padding-bottom: 6px; scrollbar-width: none; -webkit-overflow-scrolling: touch; }
  nav::-webkit-scrollbar { display: none; }
  nav a { padding: 9px 12px; font-size: .74rem; }
  nav a.active::after { left: 12px; right: 12px; bottom: 2px; }
  nav a.cart-icon-btn { margin-left: 4px; }
  .ambiance-content { grid-template-columns: 1fr; }
  .ambiance-img::before { inset: 12px -8px -12px 8px; }
}
@media (max-width: 768px) {
  .slide-overlay { background: linear-gradient(0deg, rgba(5, 8, 6, .95) 12%, rgba(5, 8, 6, .55) 65%, rgba(5, 8, 6, .3)); justify-content: flex-end; padding-bottom: 56px; }
  .slide-overlay h1 { max-width: none; }
  .cart-item { flex-wrap: wrap; }
  body { padding-bottom: 0; }
}
@media (max-width: 480px) {
  .brand-text small { display: none; }
  .btn { padding: 14px 22px; }
  .btn-group .btn { flex: 1 1 100%; }
  .site-footer .footer-grid { grid-template-columns: 1fr; text-align: center; }
  .site-footer h4::after { margin-inline: auto; }
  .footer-brand { justify-content: center; }
  .review-header { flex-direction: column; gap: 2px; }
  .toast-notification { bottom: 84px; }
}
@media (min-width: 1440px) { .page-container, .section, .features-section { max-width: 1320px; } }
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation: none !important; transition: none !important; scroll-behavior: auto !important; }
  .slide.active { opacity: 1; }
}
MG_LUX_1

cat > 'index.html' <<'MG_LUX_2'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Akèy - Marabou's Garden</title>
    <meta name="description" content="Marabou's Garden Bar &amp; Grill — burger, gou ak bon vibe. Kòmande an liy epi swiv kòmand ou an dirèk.">
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <a href="/" class="brand" aria-label="Marabou's Garden — Akèy">
            <img src="logo-marabou.jpg" alt="Logo Marabou's Garden">
            <span class="brand-text">Marabou's Garden<small>Bar &amp; Grill</small></span>
        </a>
        <nav aria-label="Navigasyon prensipal">
            <a href="/" class="active">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/avis">Avis</a>
            <a href="/rezervasyon">Rezèvasyon</a>
            <a href="/track">Swiv Kòmand</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <div id="toast" class="toast-notification" role="status" aria-live="polite">Ajoute nan panye w.</div>
    <a href="/checkout" class="cart-bar" id="cartBar" aria-label="Wè panye a"><span id="cartBarText">Wè panye a (0)</span><span id="cartBarTotal">0 HTG</span></a>

    <!-- Slider Show -->
    <div class="slider-container">
        <div class="slide active" style="background-image: url('produits-1.jpg');">
            <div class="slide-overlay">
                <h1>Marabou's Garden</h1>
                <p>Byenveni nan yon mond gou ak bon moman. Vinn goute pi bon burger nan vil la!</p>
                <div class="btn-group">
                    <a href="/menu" class="btn">Kòmande Kounye a</a>
                    <a href="/ambians" class="btn btn-outline">Dekouvri Ambians lan</a>
                </div>
            </div>
        </div>
        <div class="slide" style="background-image: url('image.jpg');">
            <div class="slide-overlay">
                <h1>Bon Vibe, Bon Manje</h1>
                <p>Yon eksperyans inik ap tann ou. Pase yon bon moman ak zanmi w ak fanmi w.</p>
                <div class="btn-group">
                    <a href="/menu" class="btn">Gade Menu a</a>
                </div>
            </div>
        </div>
        <div class="slide" style="background-image: url('produits-2.jpg');">
            <div class="slide-overlay">
                <h1>Gou Inik</h1>
                <p>Chak pla prepare ak lanmou ak engredyan fre. Kite gou a pale pou li menm.</p>
                <div class="btn-group">
                    <a href="/menu" class="btn">Kòmande Kounye a</a>
                </div>
            </div>
        </div>
    </div>

    <div class="hero-badges">
        <span><b>🛵</b> Livrezon oswa pickup</span>
        <span><b>🔥</b> Prepare fre chak jou</span>
        <span><b>📍</b> Swiv kòmand ou an dirèk</span>
        <span><b>🎟️</b> Kòd kupon MARABOU10 = -10%</span>
    </div>

    <!-- Plat Popilè -->
    <section class="section" id="popilè">
        <span class="eyebrow">Chwazi pi bon an</span>
        <h2 class="page-title">Plat Pi Popilè Nou Yo</h2>
        <div class="dish-grid">
            <div class="menu-item">
                <span class="ribbon">Pi Popilè</span><img src="produits-1.jpg" alt="Marabou Burger" loading="lazy">
                <div class="menu-item-info">
                    <h3>Marabou Burger</h3>
                    <p>Yon burger fonse, ak fwomaj fonn ak sòs sekrè lakay nou.</p>
                    <div class="price">1500 HTG</div>
                    <button class="btn" onclick="addToCart('Marabou Burger', 1500)">Ajoute nan Panye</button>
                </div>
            </div>            <div class="menu-item">
                <img src="produits-2.jpg" alt="Garden Special" loading="lazy">
                <div class="menu-item-info">
                    <h3>Garden Special</h3>
                    <p>Vini dekouvri gou inik sa a ak frit alawonnfrit.</p>
                    <div class="price">1200 HTG</div>
                    <button class="btn" onclick="addToCart('Garden Special', 1200)">Ajoute nan Panye</button>
                </div>
            </div>            <div class="menu-item">
                <span class="ribbon">Bon Pri</span><img src="produit-3.jpg" alt="Kombò Grill" loading="lazy">
                <div class="menu-item-info">
                    <h3>Kombò Grill</h3>
                    <p>Burger, frit, ak yon bwason fre pou konplete repa w.</p>
                    <div class="price">1800 HTG</div>
                    <button class="btn" onclick="addToCart('Kombò Grill', 1800)">Ajoute nan Panye</button>
                </div>
            </div>
        </div>
        <div style="text-align:center; margin-top:44px;"><a href="/menu" class="btn btn-outline">Gade tout meni an</a></div>
    </section>

    <!-- Kijan sa mache -->
    <section class="section" style="padding-top:0">
        <span class="eyebrow">Senp e rapid</span>
        <h2 class="page-title">Kijan Pou Kòmande</h2>
        <div class="steps">
            <div class="step"><h3>Chwazi manje w</h3><p>Navige nan meni an epi ajoute sa w anvi nan panye a.</p></div>
            <div class="step"><h3>Konfime kòmand lan</h3><p>Ranpli non, telefòn ak adrès ou. Kòd kupon ak livrezon oswa pickup disponib.</p></div>
            <div class="step"><h3>Swiv li an dirèk</h3><p>Resevwa yon kòd swivi epi gade estati kòmand ou sou paj <a href="/track">Swiv Kòmand</a>.</p></div>
        </div>
    </section>

    <section class="features-section">
        <span class="eyebrow">Sa ki fè nou diferan</span>
        <h2 class="page-title">Poukisa Chwazi Nou</h2>
        <div class="features-grid-pro">
            
            <div class="feature-card-pro">
                <div class="feature-icon">
                    <!-- SVG pou Engredyan -->
                    <svg viewBox="0 0 24 24"><path d="M12,2A10,10 0 0,0 2,12A10,10 0 0,0 12,22A10,10 0 0,0 22,12A10,10 0 0,0 12,2M12,4A8,8 0 0,1 20,12A8,8 0 0,1 12,20A8,8 0 0,1 4,12A8,8 0 0,1 12,4M11,7V13L16,16L16.72,14.78L12.5,12.25V7H11Z" /></svg>
                </div>
                <h3>Engredyan Fre</h3>
                <p>Nou itilize sèlman vyann ak legim ki fre chak jou pou n ka ba w pi bon gou nan peyi a.</p>
            </div>

            <div class="feature-card-pro">
                <div class="feature-icon">
                    <!-- SVG pou Livrezon -->
                    <svg viewBox="0 0 24 24"><path d="M3,4A2,2 0 0,0 1,6V17H3A3,3 0 0,0 6,20A3,3 0 0,0 9,17H15A3,3 0 0,0 18,20A3,3 0 0,0 21,17H23V12L20,8H17V4M10,6L14,10L10,14V11H4V9H10M17,9.5H19.5L21.47,12H17M6,15.5A1.5,1.5 0 0,1 7.5,17A1.5,1.5 0 0,1 6,18.5A1.5,1.5 0 0,1 4.5,17A1.5,1.5 0 0,1 6,15.5M18,15.5A1.5,1.5 0 0,1 19.5,17A1.5,1.5 0 0,1 18,18.5A1.5,1.5 0 0,1 16.5,17A1.5,1.5 0 0,1 18,15.5Z" /></svg>
                </div>
                <h3>Livrezon Rapid</h3>
                <p>Manje w ap rive cho, fre, epi nan tan rekò sou tout zòn nan vil la. Nou konnen w grangou!</p>
            </div>

            <div class="feature-card-pro">
                <div class="feature-icon">
                    <!-- SVG pou Pri -->
                    <svg viewBox="0 0 24 24"><path d="M12,2A10,10 0 0,0 2,12A10,10 0 0,0 12,22A10,10 0 0,0 22,12A10,10 0 0,0 12,2M12,4A8,8 0 0,1 20,12A8,8 0 0,1 12,20A8,8 0 0,1 4,12A8,8 0 0,1 12,4M11,7V11H7V13H11V17H13V13H17V11H13V7H11Z" /></svg>
                </div>
                <h3>Bon Pri</h3>
                <p>Nou ofri bon jan manje ak yon pri ki jis, pou tout moun ka jwi sa nou genyen.</p>
            </div>

        </div>
        
        <!-- Bouton ki mennen sou paj avis la -->
        <div style="text-align: center; margin-top: 50px;">
            <a href="/avis" class="btn btn-outline">Li Avis Kliyan Nou Yo</a>
        </div>
    </section>

    <!-- Bann Pwodwi k ap Defile -->
    <div class="marquee-section">
        <div class="marquee-content">
            <img src="produits-1.jpg" alt="Burger">
            <img src="produits-2.jpg" alt="Burger">
            <img src="produit-3.jpg" alt="Burger">
            <img src="image.jpg" alt="Ambians">
            <img src="produits-1.jpg" alt="Burger">
            <img src="produits-2.jpg" alt="Burger">
            <img src="produit-3.jpg" alt="Burger">
            <img src="image.jpg" alt="Ambians">
        </div>
    </div>

    <!-- Mini Vlog -->
    <section class="vlog-section">
        <h2 class="page-title" >Dekouvri Marabou's Garden an Videyo</h2>
        <p style="color: #bbb; max-width: 600px; margin: 0 auto 30px; font-size: 1.1rem;">Gade yon ti moso nan sa k ap pase lakay nou chak jou. Bon manje, bon moun, bon vibe.</p>
        <div class="video-wrapper">
            <iframe src="https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=0&controls=1" title="Marabou's Garden Vlog" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>
        </div>
    </section>

    <section class="section">
        <div class="cta-band">
            <h2>Grangou? Nou pare.</h2>
            <p>Kòmande kounye a epi swiv chak etap — soti nan kwizin nan jis lakay ou.</p>
            <div class="btn-group" style="justify-content:center">
                <a href="/menu" class="btn">Kòmande kounye a</a>
                <a href="/rezervasyon" class="btn btn-outline">Rezève yon tab</a>
            </div>
        </div>
        <p style="text-align:center; margin-top:28px;"><a href="/avis" class="btn btn-outline btn-sm">Li avis kliyan nou yo</a></p>
    </section>

    <div class="promo-strip">LIVREZON DISPONIBL · PASE KÒMAND OU KOUNYE A · TÈL: (509) 1234-5678</div>

    <footer class="site-footer">
        <div class="footer-grid">
            <div>
                <div class="footer-brand"><img src="logo-marabou.jpg" alt="" loading="lazy">Marabou's Garden</div>
                <p style="margin:0;max-width:300px">Bon vibe, bon manje. Burger, gou ak ambians pou chak okazyon. Kòmande an liy epi swiv kòmand ou an dirèk.</p>
            </div>
            <div>
                <h4>Navigasyon</h4>
                <a href="/">Akèy</a><a href="/menu">Menu</a><a href="/ambians">Ambians</a><a href="/avis">Avis kliyan</a>
            </div>
            <div>
                <h4>Sèvis</h4>
                <a href="/checkout">Kòmande an liy</a><a href="/track">Swiv kòmand ou</a><a href="/rezervasyon">Rezève yon tab</a>
            </div>
            <div>
                <h4>Kontak</h4>
                <a href="tel:+50912345678">(509) 1234-5678</a>
                <a href="/rezervasyon">Rezèvasyon</a>
            </div>
        </div>
        <div class="footer-copy">&copy; 2026 Marabou's Garden Bar &amp; Grill. Tout dwa rezève.</div>
    </footer>

    <script>
        function getCart() { try { return JSON.parse(localStorage.getItem('marabouCart')) || []; } catch (e) { return []; } }
        function updateCartCount() {
            const cart = getCart();
            const count = cart.reduce((total, item) => total + item.quantity, 0);
            const sum = cart.reduce((total, item) => total + item.price * item.quantity, 0);
            const el = document.getElementById('cartCount');
            if (el) el.innerText = count;
            const bar = document.getElementById('cartBar');
            if (bar) {
                bar.classList.toggle('show', count > 0);
                document.getElementById('cartBarText').innerText = 'Wè panye a (' + count + ')';
                document.getElementById('cartBarTotal').innerText = sum.toLocaleString() + ' HTG';
            }
        }
        let toastTimeout;
        function showToast(message) {
            const toast = document.getElementById('toast');
            toast.innerText = message;
            toast.classList.add('show');
            clearTimeout(toastTimeout);
            toastTimeout = setTimeout(() => toast.classList.remove('show'), 3000);
        }
        function addToCart(name, price) {
            let cart = getCart();
            const existingItem = cart.find(item => item.name === name);
            if (existingItem) existingItem.quantity += 1; else cart.push({ name, price, quantity: 1 });
            localStorage.setItem('marabouCart', JSON.stringify(cart));
            updateCartCount();
            showToast(name + ' ajoute nan panye w.');
        }
        updateCartCount();

        const slides = document.querySelectorAll('.slide');
        let currentSlide = 0;
        function nextSlide() {
            slides[currentSlide].classList.remove('active');
            currentSlide = (currentSlide + 1) % slides.length;
            slides[currentSlide].classList.add('active');
        }
        setInterval(nextSlide, 6000);
    </script>
</body>
</html>
MG_LUX_2

cat > 'menu.html' <<'MG_LUX_3'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menu - Marabou's Garden</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <a href="/" class="brand" aria-label="Marabou's Garden — Akèy">
            <img src="logo-marabou.jpg" alt="Logo Marabou's Garden">
            <span class="brand-text">Marabou's Garden<small>Bar &amp; Grill</small></span>
        </a>
        <nav aria-label="Navigasyon prensipal">
            <a href="/">Akèy</a>
            <a href="/menu" class="active">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/avis">Avis</a>
            <a href="/rezervasyon">Rezèvasyon</a>
            <a href="/track">Swiv Kòmand</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <div id="toast" class="toast-notification" role="status" aria-live="polite">Ajoute nan panye w.</div>
    <a href="/checkout" class="cart-bar" id="cartBar" aria-label="Wè panye a"><span id="cartBarText">Wè panye a (0)</span><span id="cartBarTotal">0 HTG</span></a>

    <div class="page-container">
        <span class="eyebrow">Gou ki fè w tounen</span>
        <h1 class="page-title">Meni Nou Yo</h1>

        <div class="chips" role="group" aria-label="Filtre pa kategori">
            <button class="chip on" type="button" data-filter="tout">Tout</button>
            <button class="chip" type="button" data-filter="burger">Burger</button>
            <button class="chip" type="button" data-filter="kombo">Kombo</button>
            <button class="chip" type="button" data-filter="spesyal">Spesyal</button>
        </div>
        <div class="search-box">
            <input type="search" id="menuSearch" placeholder="Chèche yon atik..." aria-label="Chèche yon atik nan meni an">
            <p id="menuEmpty" style="display:none; text-align:center; color:var(--muted); margin-top:12px;">Pa gen okenn atik ki koresponn.</p>
        </div>

        <div class="menu-grid">
            <div class="menu-item" data-cat="burger">
                <span class="ribbon">Pi Popilè</span><img src="produits-1.jpg" alt="Marabou Burger" loading="lazy">
                <div class="menu-item-info">
                    <h3>Marabou Burger</h3>
                    <p>Yon burger fonse, ak fwomaj fonn ak sòs sekrè lakay nou.</p>
                    <div class="price">1500 HTG</div>
                    <button class="btn" onclick="addToCart('Marabou Burger', 1500)">Ajoute nan Panye</button>
                </div>
            </div>
            <div class="menu-item" data-cat="spesyal">
                <img src="produits-2.jpg" alt="Garden Special" loading="lazy">
                <div class="menu-item-info">
                    <h3>Garden Special</h3>
                    <p>Vini dekouvri gou inik sa a ak frit alawonnfrit.</p>
                    <div class="price">1200 HTG</div>
                    <button class="btn" onclick="addToCart('Garden Special', 1200)">Ajoute nan Panye</button>
                </div>
            </div>
            <div class="menu-item" data-cat="kombo">
                <span class="ribbon">Bon Pri</span><img src="produit-3.jpg" alt="Kombò Grill" loading="lazy">
                <div class="menu-item-info">
                    <h3>Kombò Grill</h3>
                    <p>Burger, frit, ak yon bwason fre pou konplete repa w.</p>
                    <div class="price">1800 HTG</div>
                    <button class="btn" onclick="addToCart('Kombò Grill', 1800)">Ajoute nan Panye</button>
                </div>
            </div>
        </div>
    </div>

    <div class="promo-strip">LIVREZON DISPONIBL · PASE KÒMAND OU KOUNYE A · TÈL: (509) 1234-5678</div>

    <footer class="site-footer">
        <div class="footer-grid">
            <div>
                <div class="footer-brand"><img src="logo-marabou.jpg" alt="" loading="lazy">Marabou's Garden</div>
                <p style="margin:0;max-width:300px">Bon vibe, bon manje. Burger, gou ak ambians pou chak okazyon. Kòmande an liy epi swiv kòmand ou an dirèk.</p>
            </div>
            <div>
                <h4>Navigasyon</h4>
                <a href="/">Akèy</a><a href="/menu">Menu</a><a href="/ambians">Ambians</a><a href="/avis">Avis kliyan</a>
            </div>
            <div>
                <h4>Sèvis</h4>
                <a href="/checkout">Kòmande an liy</a><a href="/track">Swiv kòmand ou</a><a href="/rezervasyon">Rezève yon tab</a>
            </div>
            <div>
                <h4>Kontak</h4>
                <a href="tel:+50912345678">(509) 1234-5678</a>
                <a href="/rezervasyon">Rezèvasyon</a>
            </div>
        </div>
        <div class="footer-copy">&copy; 2026 Marabou's Garden Bar &amp; Grill. Tout dwa rezève.</div>
    </footer>

    <script>
        function getCart() { try { return JSON.parse(localStorage.getItem('marabouCart')) || []; } catch (e) { return []; } }
        function updateCartCount() {
            const cart = getCart();
            const count = cart.reduce((total, item) => total + item.quantity, 0);
            const sum = cart.reduce((total, item) => total + item.price * item.quantity, 0);
            const el = document.getElementById('cartCount');
            if (el) el.innerText = count;
            const bar = document.getElementById('cartBar');
            if (bar) {
                bar.classList.toggle('show', count > 0);
                document.getElementById('cartBarText').innerText = 'Wè panye a (' + count + ')';
                document.getElementById('cartBarTotal').innerText = sum.toLocaleString() + ' HTG';
            }
        }
        let toastTimeout;
        function showToast(message) {
            const toast = document.getElementById('toast');
            toast.innerText = message;
            toast.classList.add('show');
            clearTimeout(toastTimeout);
            toastTimeout = setTimeout(() => toast.classList.remove('show'), 3000);
        }
        function addToCart(name, price) {
            let cart = getCart();
            const existingItem = cart.find(item => item.name === name);
            if (existingItem) existingItem.quantity += 1; else cart.push({ name, price, quantity: 1 });
            localStorage.setItem('marabouCart', JSON.stringify(cart));
            updateCartCount();
            showToast(name + ' ajoute nan panye w.');
        }
        updateCartCount();

        // Filtre: kategori + rechèch ansanm
        let activeFilter = 'tout';
        function applyFilter() {
            const q = document.getElementById('menuSearch').value.trim().toLowerCase();
            let shown = 0;
            document.querySelectorAll('.menu-item').forEach(function (card) {
                const match = (activeFilter === 'tout' || card.dataset.cat === activeFilter) && card.innerText.toLowerCase().indexOf(q) !== -1;
                card.style.display = match ? '' : 'none';
                if (match) shown++;
            });
            document.getElementById('menuEmpty').style.display = shown === 0 ? 'block' : 'none';
        }
        document.getElementById('menuSearch').addEventListener('input', applyFilter);
        document.querySelectorAll('.chip').forEach(function (chip) {
            chip.addEventListener('click', function () {
                document.querySelectorAll('.chip').forEach(c => c.classList.remove('on'));
                chip.classList.add('on');
                activeFilter = chip.dataset.filter;
                applyFilter();
            });
        });
    </script>
</body>
</html>
MG_LUX_3

cat > 'ambians.html' <<'MG_LUX_4'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ambians - Marabou's Garden</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <a href="/" class="brand" aria-label="Marabou's Garden — Akèy">
            <img src="logo-marabou.jpg" alt="Logo Marabou's Garden">
            <span class="brand-text">Marabou's Garden<small>Bar &amp; Grill</small></span>
        </a>
        <nav aria-label="Navigasyon prensipal">
            <a href="/">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians" class="active">Ambians</a>
            <a href="/avis">Avis</a>
            <a href="/rezervasyon">Rezèvasyon</a>
            <a href="/track">Swiv Kòmand</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <div class="page-container">
        <h1 class="page-title">Bon Vibe, Bon Manje</h1>
        
        <div class="ambiance-content">
            <div class="ambiance-text">
                <h2>Yon Eksperyans Inik</h2>
                <p>Nan Marabou's Garden, nou pa sèlman ofri manje. Nou ofri yon eksperyans. Vini pase yon bon moman ak zanmi w, fanmi w, epi goute sa nou genyen pou w.</p>
                <br>
                <p>Koulè cho yo, mizik lan, ak bon manje a ap fè w santi w byen. Se plas ideyal la pou w dekonekte apre yon long jounen travay.</p>
            </div>
            <div class="ambiance-img">
                <!-- Imaj la ap byen kadre kounye a gras ak CSS la -->
                <img src="image.jpg" alt="Kliyan k ap manje">
            </div>
        </div>
    </div>

<div class="promo-strip">LIVREZON DISPONIBL · PASE KÒMAND OU KOUNYE A · TÈL: (509) 1234-5678</div>

    <footer class="site-footer">
        <div class="footer-grid">
            <div>
                <div class="footer-brand"><img src="logo-marabou.jpg" alt="" loading="lazy">Marabou's Garden</div>
                <p style="margin:0;max-width:300px">Bon vibe, bon manje. Burger, gou ak ambians pou chak okazyon. Kòmande an liy epi swiv kòmand ou an dirèk.</p>
            </div>
            <div>
                <h4>Navigasyon</h4>
                <a href="/">Akèy</a><a href="/menu">Menu</a><a href="/ambians">Ambians</a><a href="/avis">Avis kliyan</a>
            </div>
            <div>
                <h4>Sèvis</h4>
                <a href="/checkout">Kòmande an liy</a><a href="/track">Swiv kòmand ou</a><a href="/rezervasyon">Rezève yon tab</a>
            </div>
            <div>
                <h4>Kontak</h4>
                <a href="tel:+50912345678">(509) 1234-5678</a>
                <a href="/rezervasyon">Rezèvasyon</a>
            </div>
        </div>
        <div class="footer-copy">&copy; 2026 Marabou's Garden Bar &amp; Grill. Tout dwa rezève.</div>
    </footer>

    <script>
        function getCart() { return JSON.parse(localStorage.getItem('marabouCart')) || []; }
        function updateCartCount() {
            const cart = getCart();
            const count = cart.reduce((total, item) => total + item.quantity, 0);
            const el = document.getElementById('cartCount');
            if(el) el.innerText = count;
        }
        updateCartCount();
    </script>
</body>
</html>
MG_LUX_4

cat > 'avis.html' <<'MG_LUX_5'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Avis Kliyan - Marabou's Garden</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <a href="/" class="brand" aria-label="Marabou's Garden — Akèy">
            <img src="logo-marabou.jpg" alt="Logo Marabou's Garden">
            <span class="brand-text">Marabou's Garden<small>Bar &amp; Grill</small></span>
        </a>
        <nav aria-label="Navigasyon prensipal">
            <a href="/">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/avis" class="active">Avis</a>
            <a href="/rezervasyon">Rezèvasyon</a>
            <a href="/track">Swiv Kòmand</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <div class="page-container">
        <h1 class="page-title">Sa Kliyan Nou Yo Di</h1>
        
        <div class="reviews-layout">
            <!-- Fòm pou kite avis -->
            <div class="review-form-box">
                <h2 style="color: var(--accent-color); margin-bottom: 20px;">Kite yon Avis</h2>
                <form id="reviewForm">
                    <div class="form-group">
                        <label>Non w:</label>
                        <input type="text" id="revName" required placeholder="Non w oswa initial ou">
                    </div>
                    
                    <div class="form-group">
                        <label>Kijan ou evalye nou?</label>
                        <div class="star-rating">
                            <input type="radio" id="star5" name="rating" value="5" required /><label for="star5">★</label>
                            <input type="radio" id="star4" name="rating" value="4" /><label for="star4">★</label>
                            <input type="radio" id="star3" name="rating" value="3" /><label for="star3">★</label>
                            <input type="radio" id="star2" name="rating" value="2" /><label for="star2">★</label>
                            <input type="radio" id="star1" name="rating" value="1" /><label for="star1">★</label>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Kòmantè w:</label>
                        <textarea id="revComment" rows="4" required placeholder="Pale de eksperyans ou..."></textarea>
                    </div>
                    
                    <button type="submit" class="btn" style="width: 100%;">Voye Avis la</button>
                </form>
                <p id="reviewMsg" style="margin-top: 15px; text-align: center; font-weight: bold;"></p>
            </div>

            <!-- Lis Avis yo -->
            <div>
                <h2 style="color: #fff; margin-bottom: 20px;">Dènye Kòmantè yo</h2>
                <div class="reviews-list-box" id="reviewsList">
                    <!-- Ranpli ak JS -->
                    <p style="color: #94a3b8;">Ap chaje kòmantè yo...</p>
                </div>
            </div>
        </div>
    </div>

    <div class="promo-strip">LIVREZON DISPONIBL · PASE KÒMAND OU KOUNYE A · TÈL: (509) 1234-5678</div>

    <footer class="site-footer">
        <div class="footer-grid">
            <div>
                <div class="footer-brand"><img src="logo-marabou.jpg" alt="" loading="lazy">Marabou's Garden</div>
                <p style="margin:0;max-width:300px">Bon vibe, bon manje. Burger, gou ak ambians pou chak okazyon. Kòmande an liy epi swiv kòmand ou an dirèk.</p>
            </div>
            <div>
                <h4>Navigasyon</h4>
                <a href="/">Akèy</a><a href="/menu">Menu</a><a href="/ambians">Ambians</a><a href="/avis">Avis kliyan</a>
            </div>
            <div>
                <h4>Sèvis</h4>
                <a href="/checkout">Kòmande an liy</a><a href="/track">Swiv kòmand ou</a><a href="/rezervasyon">Rezève yon tab</a>
            </div>
            <div>
                <h4>Kontak</h4>
                <a href="tel:+50912345678">(509) 1234-5678</a>
                <a href="/rezervasyon">Rezèvasyon</a>
            </div>
        </div>
        <div class="footer-copy">&copy; 2026 Marabou's Garden Bar &amp; Grill. Tout dwa rezève.</div>
    </footer>

    <script>
        // Jere Kontè Panye
        function getCart() { return JSON.parse(localStorage.getItem('marabouCart')) || []; }
        function updateCartCount() {
            const cart = getCart();
            const count = cart.reduce((total, item) => total + item.quantity, 0);
            document.getElementById('cartCount').innerText = count;
        }
        updateCartCount();

        // Chaje Avis yo
        async function loadReviews() {
            try {
                const response = await fetch('/api/reviews');
                const reviews = await response.json();
                const list = document.getElementById('reviewsList');
                list.innerHTML = '';

                if(reviews.length === 0) {
                    list.innerHTML = '<p style="color: #94a3b8;">Poko gen okenn avis. Se ou menm ki premye a!</p>';
                    return;
                }

                reviews.forEach(rev => {
                    const stars = '★'.repeat(rev.rating) + '☆'.repeat(5 - rev.rating);
                    const date = new Date(rev.date).toLocaleDateString();
                    
                    const card = document.createElement('div');
                    card.className = 'review-card';
                    card.innerHTML = `
                        <div class="review-header">
                            <h4>${rev.name}</h4>
                            <span>${date}</span>
                        </div>
                        <div class="review-stars">${stars}</div>
                        <p style="color: #ddd; font-style: italic;">"${rev.comment}"</p>
                    `;
                    list.appendChild(card);
                });
            } catch(e) {
                console.error(e);
            }
        }

        // Voye yon nouvo avis
        document.getElementById('reviewForm').addEventListener('submit', async function(e) {
            e.preventDefault();
            const btn = this.querySelector('button');
            btn.innerText = "Ap voye...";
            btn.disabled = true;

            const data = {
                name: document.getElementById('revName').value,
                rating: document.querySelector('input[name="rating"]:checked').value,
                comment: document.getElementById('revComment').value
            };

            try {
                const response = await fetch('/api/reviews', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });
                const result = await response.json();
                
                const msgEl = document.getElementById('reviewMsg');
                if(result.success) {
                    msgEl.style.color = "var(--success-color)";
                    msgEl.innerText = "Mèsi anpil! Avis ou a parèt.";
                    this.reset();
                    loadReviews(); // Rechaje lis la
                } else {
                    msgEl.style.color = "#ef4444";
                    msgEl.innerText = result.message;
                }
            } catch(e) {
                document.getElementById('reviewMsg').innerText = "Erè rezo.";
            } finally {
                btn.innerText = "Voye Avis la";
                btn.disabled = false;
            }
        });

        loadReviews();
    </script>
</body>
</html>
MG_LUX_5

cat > 'checkout.html' <<'MG_LUX_6'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kòmand - Marabou's Garden</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <a href="/" class="brand" aria-label="Marabou's Garden — Akèy">
            <img src="logo-marabou.jpg" alt="Logo Marabou's Garden">
            <span class="brand-text">Marabou's Garden<small>Bar &amp; Grill</small></span>
        </a>
        <nav aria-label="Navigasyon prensipal">
            <a href="/">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/avis">Avis</a>
            <a href="/rezervasyon">Rezèvasyon</a>
            <a href="/track">Swiv Kòmand</a>
            <a href="/checkout" class="cart-icon-btn active">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <div class="page-container">
        <h1 class="page-title">Finalize Kòmand</h1>
        
        <div class="cart-container">
            <h2 style="color: var(--accent-color); margin-bottom: 20px;">Sa w chwazi yo</h2>
            <div id="cartItemsList"></div>
            <div class="cart-total" id="cartTotal">Total: 0 HTG</div>
            
            <hr style="border-color: #333; margin: 30px 0;">

            <h2 style="color: var(--accent-color); margin-bottom: 20px;">Enfòmasyon Livrezon</h2>
            <form id="orderForm">
                <div class="form-group">
                    <label for="non">Non w:</label>
                    <input type="text" id="non" required placeholder="Mete non w">
                </div>
                <div class="form-group">
                    <label for="telefon">Telefòn:</label>
                    <input type="text" id="telefon" required placeholder="Mete nimewo w">
                </div>
                <div class="form-group">
                    <label for="adres">Adrès Livrezon:</label>
                    <textarea id="adres" rows="3" required placeholder="Mete adrès kote w vle manje a rive"></textarea>
                </div>
                <div class="form-group">
                    <label for="kupon">Kòd kupon (opsyonèl):</label>
                    <input type="text" id="kupon" maxlength="30" autocomplete="off" placeholder="Egz: MARABOU10">
                </div>
                <button type="submit" class="btn btn-success" style="width: 100%;">Konfime Kòmand lan</button>
            </form>
            <p id="orderMessage" style="margin-top: 20px; text-align: center; font-weight: bold; font-size: 1.1rem;"></p>
        </div>
    </div>

<div class="promo-strip">LIVREZON DISPONIBL · PASE KÒMAND OU KOUNYE A · TÈL: (509) 1234-5678</div>

    <footer class="site-footer">
        <div class="footer-grid">
            <div>
                <div class="footer-brand"><img src="logo-marabou.jpg" alt="" loading="lazy">Marabou's Garden</div>
                <p style="margin:0;max-width:300px">Bon vibe, bon manje. Burger, gou ak ambians pou chak okazyon. Kòmande an liy epi swiv kòmand ou an dirèk.</p>
            </div>
            <div>
                <h4>Navigasyon</h4>
                <a href="/">Akèy</a><a href="/menu">Menu</a><a href="/ambians">Ambians</a><a href="/avis">Avis kliyan</a>
            </div>
            <div>
                <h4>Sèvis</h4>
                <a href="/checkout">Kòmande an liy</a><a href="/track">Swiv kòmand ou</a><a href="/rezervasyon">Rezève yon tab</a>
            </div>
            <div>
                <h4>Kontak</h4>
                <a href="tel:+50912345678">(509) 1234-5678</a>
                <a href="/rezervasyon">Rezèvasyon</a>
            </div>
        </div>
        <div class="footer-copy">&copy; 2026 Marabou's Garden Bar &amp; Grill. Tout dwa rezève.</div>
    </footer>

    <script>
        function getCart() {
            return JSON.parse(localStorage.getItem('marabouCart')) || [];
        }

        function updateCartUI() {
            const cart = getCart();
            const list = document.getElementById('cartItemsList');
            const totalEl = document.getElementById('cartTotal');
            const countEl = document.getElementById('cartCount');
            
            list.innerHTML = '';
            let total = 0;
            let count = 0;

            if (cart.length === 0) {
                list.innerHTML = '<p>Panye w vid. Ale nan meni an pou w chwazi manje.</p>';
            }

            cart.forEach((item, index) => {
                total += item.price * item.quantity;
                count += item.quantity;
                
                const div = document.createElement('div');
                div.className = 'cart-item';
                div.innerHTML = `
                    <div class="cart-item-info">
                        <h4>${item.name}</h4>
                        <p>${item.price} HTG x ${item.quantity}</p>
                    </div>
                    <div class="cart-controls">
                        <button onclick="changeQuantity(${index}, -1)">-</button>
                        <span>${item.quantity}</span>
                        <button onclick="changeQuantity(${index}, 1)">+</button>
                    </div>
                `;
                list.appendChild(div);
            });

            totalEl.innerText = 'Total: ' + total + ' HTG';
            countEl.innerText = count;
        }

        function changeQuantity(index, change) {
            let cart = getCart();
            cart[index].quantity += change;
            
            if (cart[index].quantity <= 0) {
                cart.splice(index, 1);
            }
            
            localStorage.setItem('marabouCart', JSON.stringify(cart));
            updateCartUI();
        }

        document.getElementById('orderForm').addEventListener('submit', async function(e) {
            e.preventDefault();
            const cart = getCart();
            if (cart.length === 0) {
                alert("Panye w vid. Ou pa ka kòmande.");
                return;
            }

            const btn = this.querySelector('button');
            btn.innerText = "Ap trete...";
            btn.disabled = true;

            const orderData = {
                customer: {
                    non: document.getElementById('non').value,
                    telefon: document.getElementById('telefon').value,
                    adres: document.getElementById('adres').value
                },
                items: cart,
                coupon: document.getElementById('kupon').value.trim()
            };

            try {
                const response = await fetch('/api/orders', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(orderData)
                });

                const result = await response.json();
                const msgEl = document.getElementById('orderMessage');
                
                if (result.success) {
                    msgEl.style.color = "var(--success-color)";
                    msgEl.innerText = result.message;
                    // NOUVO: montre ID a, kòd swivi a, rabè a, ak lyen pou swiv kòmand lan
                    if (result.orderId && result.trackingCode) {
                        const info = document.createElement('div');
                        info.style.cssText = 'margin-top:15px; line-height:1.8;';
                        info.append('ID kòmand: ' + result.orderId, document.createElement('br'),
                                    'Kòd swivi: ' + result.trackingCode, document.createElement('br'));
                        if (result.discount > 0) info.append('Rabè kupon: -' + result.discount + ' HTG', document.createElement('br'));
                        if (typeof result.total === 'number') info.append('Total pou peye: ' + result.total + ' HTG', document.createElement('br'));
                        const link = document.createElement('a');
                        link.href = '/track?code=' + encodeURIComponent(result.trackingCode);
                        link.className = 'btn';
                        link.style.cssText = 'display:inline-block; margin-top:10px; text-decoration:none;';
                        link.textContent = 'Swiv kòmand ou';
                        info.appendChild(link);
                        msgEl.appendChild(info);
                    }
                    localStorage.removeItem('marabouCart'); // Vide panye a
                    updateCartUI();
                    this.reset();
                } else {
                    msgEl.style.color = "#ef4444";
                    msgEl.innerText = result.message;
                }
            } catch (error) {
                document.getElementById('orderMessage').style.color = "#ef4444";
                document.getElementById('orderMessage').innerText = "Erè rezo. Tanpri eseye ankò.";
            } finally {
                btn.innerText = "Konfime Kòmand lan";
                btn.disabled = false;
            }
        });

        updateCartUI();
    </script>
</body>
</html>
MG_LUX_6

cat > 'rezèvasyon.html' <<'MG_LUX_7'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rezèvasyon - Marabou's Garden</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <a href="/" class="brand" aria-label="Marabou's Garden — Akèy">
            <img src="logo-marabou.jpg" alt="Logo Marabou's Garden">
            <span class="brand-text">Marabou's Garden<small>Bar &amp; Grill</small></span>
        </a>
        <nav aria-label="Navigasyon prensipal">
            <a href="/">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/avis">Avis</a>
            <a href="/rezervasyon" class="active">Rezèvasyon</a>
            <a href="/track">Swiv Kòmand</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <div class="page-container">
        <h1 class="page-title">Fè yon Rezèvasyon</h1>
        
        <div class="form-container">
            <form id="formRezèvasyon">
                <div class="form-group">
                    <label for="non">Non w:</label>
                    <input type="text" id="non" required placeholder="Mete non w">
                </div>
                <div class="form-group">
                    <label for="telefon">Telefòn:</label>
                    <input type="text" id="telefon" required placeholder="Mete nimewo w">
                </div>
                <div class="form-group">
                    <label for="dat">Dat ak Lè:</label>
                    <input type="datetime-local" id="dat" required>
                </div>
                <div class="form-group">
                    <label for="moun">Kantite moun:</label>
                    <input type="number" id="moun" min="1" max="20" required placeholder="Konbyen moun?">
                </div>
                <button type="submit" class="btn" style="width: 100%;">Voye Rezèvasyon</button>
            </form>
            <p id="mesajRepons" style="margin-top: 20px; text-align: center; color: #4ade80; font-weight: bold; font-size: 1.1rem;"></p>
        </div>
    </div>

<div class="promo-strip">LIVREZON DISPONIBL · PASE KÒMAND OU KOUNYE A · TÈL: (509) 1234-5678</div>

    <footer class="site-footer">
        <div class="footer-grid">
            <div>
                <div class="footer-brand"><img src="logo-marabou.jpg" alt="" loading="lazy">Marabou's Garden</div>
                <p style="margin:0;max-width:300px">Bon vibe, bon manje. Burger, gou ak ambians pou chak okazyon. Kòmande an liy epi swiv kòmand ou an dirèk.</p>
            </div>
            <div>
                <h4>Navigasyon</h4>
                <a href="/">Akèy</a><a href="/menu">Menu</a><a href="/ambians">Ambians</a><a href="/avis">Avis kliyan</a>
            </div>
            <div>
                <h4>Sèvis</h4>
                <a href="/checkout">Kòmande an liy</a><a href="/track">Swiv kòmand ou</a><a href="/rezervasyon">Rezève yon tab</a>
            </div>
            <div>
                <h4>Kontak</h4>
                <a href="tel:+50912345678">(509) 1234-5678</a>
                <a href="/rezervasyon">Rezèvasyon</a>
            </div>
        </div>
        <div class="footer-copy">&copy; 2026 Marabou's Garden Bar &amp; Grill. Tout dwa rezève.</div>
    </footer>

    <script>
        (function () {
            try {
                var c = JSON.parse(localStorage.getItem('marabouCart')) || [];
                document.getElementById('cartCount').innerText = c.reduce(function (t, i) { return t + i.quantity; }, 0);
            } catch (e) {}
        })();
        document.getElementById('formRezèvasyon').addEventListener('submit', async function(e) {
            e.preventDefault();
            const btn = this.querySelector('button');
            btn.innerText = "Ap voye...";
            
            const done = {
                non: document.getElementById('non').value,
                telefon: document.getElementById('telefon').value,
                dat: document.getElementById('dat').value,
                moun: document.getElementById('moun').value
            };

            try {
                const repons = await fetch('/api/rezèvasyon', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(done)
                });
                
                const rezilta = await repons.json();
                document.getElementById('mesajRepons').innerText = rezilta.mesaj;
                document.getElementById('mesajRepons').style.color = rezilta.siksè ? "#4ade80" : "#ef4444";
                if(rezilta.siksè) this.reset();
            } catch (erè) {
                document.getElementById('mesajRepons').innerText = "Gen yon erè ki pase. Tanpri eseye ankò.";
                document.getElementById('mesajRepons').style.color = "#ef4444";
            } finally {
                btn.innerText = "Voye Rezèvasyon";
            }
        });
    </script>
</body>
</html>
MG_LUX_7

cat > 'track.html' <<'MG_LUX_8'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Swiv Kòmand - Marabou's Garden</title>
    <link rel="stylesheet" href="style.css">
    <link rel="stylesheet" href="track.css">
</head>
<body>
    <header>
        <a href="/" class="brand" aria-label="Marabou's Garden — Akèy">
            <img src="logo-marabou.jpg" alt="Logo Marabou's Garden">
            <span class="brand-text">Marabou's Garden<small>Bar &amp; Grill</small></span>
        </a>
        <nav aria-label="Navigasyon prensipal">
            <a href="/">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/avis">Avis</a>
            <a href="/rezervasyon">Rezèvasyon</a>
            <a href="/track" class="active">Swiv Kòmand</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <div class="page-container">
        <h1 class="page-title">Swiv Kòmand Ou</h1>

        <div class="track-box">
            <form id="trackForm" class="track-form" novalidate>
                <div class="form-group">
                    <label for="code">Kòd swivi a (6 karaktè) oswa ID kòmand lan:</label>
                    <input type="text" id="code" maxlength="20" autocomplete="off" autocapitalize="characters" placeholder="Egz: K7M2QX oswa MAR-0001" required>
                </div>
                <button type="submit" class="btn" id="trackBtn">Chèche</button>
            </form>
            <p id="trackMsg" class="track-msg" role="alert"></p>
            <div id="trackResult" aria-live="polite"></div>
        </div>
    </div>

<div class="promo-strip">LIVREZON DISPONIBL · PASE KÒMAND OU KOUNYE A · TÈL: (509) 1234-5678</div>

    <footer class="site-footer">
        <div class="footer-grid">
            <div>
                <div class="footer-brand"><img src="logo-marabou.jpg" alt="" loading="lazy">Marabou's Garden</div>
                <p style="margin:0;max-width:300px">Bon vibe, bon manje. Burger, gou ak ambians pou chak okazyon. Kòmande an liy epi swiv kòmand ou an dirèk.</p>
            </div>
            <div>
                <h4>Navigasyon</h4>
                <a href="/">Akèy</a><a href="/menu">Menu</a><a href="/ambians">Ambians</a><a href="/avis">Avis kliyan</a>
            </div>
            <div>
                <h4>Sèvis</h4>
                <a href="/checkout">Kòmande an liy</a><a href="/track">Swiv kòmand ou</a><a href="/rezervasyon">Rezève yon tab</a>
            </div>
            <div>
                <h4>Kontak</h4>
                <a href="tel:+50912345678">(509) 1234-5678</a>
                <a href="/rezervasyon">Rezèvasyon</a>
            </div>
        </div>
        <div class="footer-copy">&copy; 2026 Marabou's Garden Bar &amp; Grill. Tout dwa rezève.</div>
    </footer>

    <script>
        // Kontè panye (menm kòd ak lòt paj yo)
        function getCart() { try { return JSON.parse(localStorage.getItem('marabouCart')) || []; } catch (e) { return []; } }
        (function () {
            var el = document.getElementById('cartCount');
            if (el) el.innerText = getCart().reduce(function (t, i) { return t + i.quantity; }, 0);
        })();

        var STEPS = [
            { key: 'Nouvo', icon: '🧾', label: 'Nouvo' },
            { key: 'An Preparasyon', icon: '👨‍🍳', label: 'An Preparasyon' },
            { key: 'An Wout', icon: '🛵', label: 'An Wout' },
            { key: 'Livre', icon: '✅', label: 'Livre' }
        ];
        var RESTO_TEL = '(509) 1234-5678';
        var POLL_MS = 30000;
        var currentCode = '';
        var timer = null;

        function h(tag, attrs, kids) {
            var el = document.createElement(tag);
            Object.keys(attrs || {}).forEach(function (k) {
                if (k === 'text') el.textContent = attrs[k]; else el.setAttribute(k, attrs[k]);
            });
            (kids || []).forEach(function (c) { if (c) el.appendChild(typeof c === 'string' ? document.createTextNode(c) : c); });
            return el;
        }
        function money(n) { return Number(n || 0).toLocaleString() + ' HTG'; }
        function slug(s) { return String(s).toLowerCase().replace(/\s+/g, '-'); }
        function setMsg(text, isErr) {
            var m = document.getElementById('trackMsg');
            m.textContent = text || '';
            m.className = 'track-msg' + (isErr ? ' err' : '');
        }

        function render(o) {
            var box = document.getElementById('trackResult');
            box.textContent = '';
            var cancelled = o.status === 'Anile';
            var idx = STEPS.findIndex(function (s) { return s.key === o.status; });

            var tl = h('ol', { 'class': 'timeline' + (cancelled ? ' cancelled' : '') });
            STEPS.forEach(function (s, i) {
                var cls = !cancelled && i < idx ? 'done' : (!cancelled && i === idx ? 'current' : '');
                if (!cancelled && o.status === 'Livre' && i === idx) cls = 'done';
                var li = h('li', { 'class': cls }, [h('div', { 'class': 'ico', 'aria-hidden': 'true', text: s.icon }), h('span', { text: s.label })]);
                if (cls === 'current') li.setAttribute('aria-current', 'step');
                tl.appendChild(li);
            });

            var rows = (o.items || []).map(function (i) {
                return h('tr', {}, [h('td', { text: i.quantity + ' x ' + i.name }), h('td', { text: money(i.price * i.quantity) })]);
            });
            if (o.discount > 0) rows.push(h('tr', {}, [h('td', { text: 'Rabè (' + (o.coupon || 'kupon') + ')' }), h('td', { text: '- ' + money(o.discount) })]));
            rows.push(h('tr', { 'class': 'track-total' }, [h('td', { text: 'Total' }), h('td', { text: money(o.total) })]));

            var meta = h('p', { 'class': 'track-meta' }, [
                h('strong', { text: 'Kliyan: ' }), o.customer.non, h('br'),
                h('strong', { text: 'Telefòn: ' }), o.customer.telefon || '-', h('br'),
                o.customer.adres ? h('strong', { text: 'Adrès: ' }) : null, o.customer.adres || null, o.customer.adres ? h('br') : null,
                h('small', { text: 'Pase kòmand: ' + new Date(o.createdAt).toLocaleString() })
            ]);

            var card = h('div', { 'class': 'track-card' }, [
                h('div', { 'class': 'track-head' }, [
                    h('div', { 'class': 'track-id', text: o.id }),
                    h('span', { 'class': 'track-badge s-' + slug(o.status), text: o.status })
                ]),
                tl,
                cancelled ? h('div', { 'class': 'track-cancel', text: 'Kòmand sa a anile. Si w gen kesyon, rele nou: ' + RESTO_TEL }) : null,
                h('h3', { text: 'Detay kòmand lan', style: 'margin-top:22px' }),
                h('table', { 'class': 'track-items' }, [h('tbody', {}, rows)]),
                meta,
                o.masked ? h('p', { 'class': 'track-note', text: 'Pou wè telefòn ak adrès konplè, itilize kòd swivi 6 karaktè ou te resevwa a.' }) : null,
                h('div', { 'class': 'track-actions' }, [
                    h('button', { 'class': 'btn', type: 'button', id: 'refreshBtn', text: 'Mete ajou' }),
                    h('a', { 'class': 'btn btn-outline', href: 'tel:+50912345678', text: 'Rele restoran an: ' + RESTO_TEL }),
                    h('small', { 'class': 'track-note', id: 'updatedAt', text: 'Dènye mizajou: ' + new Date().toLocaleTimeString() })
                ])
            ]);
            box.appendChild(card);
            document.getElementById('refreshBtn').addEventListener('click', function () { load(currentCode, true); });
        }

        function schedule(order) {
            clearTimeout(timer);
            if (order && order.status !== 'Livre' && order.status !== 'Anile') timer = setTimeout(function () { load(currentCode, false); }, POLL_MS);
        }

        async function load(code, manual) {
            code = String(code || '').trim().toUpperCase();
            if (!code) { setMsg('Antre kòd swivi a oswa ID kòmand lan.', true); return; }
            currentCode = code;
            var btn = document.getElementById('trackBtn');
            btn.disabled = true;
            if (manual !== false) setMsg('Ap chèche...', false);
            try {
                var res = await fetch('/api/track/' + encodeURIComponent(code), { cache: 'no-store' });
                var data = await res.json();
                if (!res.ok) {
                    document.getElementById('trackResult').textContent = '';
                    clearTimeout(timer);
                    setMsg(data.message || 'Pa jwenn kòmand lan.', true);
                } else {
                    setMsg('', false);
                    render(data);
                    schedule(data);
                    history.replaceState(null, '', '/track?code=' + encodeURIComponent(code));
                }
            } catch (e) {
                setMsg('Erè rezo. Tanpri eseye ankò.', true);
                schedule({ status: 'Nouvo' });
            } finally {
                btn.disabled = false;
            }
        }

        document.getElementById('trackForm').addEventListener('submit', function (e) {
            e.preventDefault();
            load(document.getElementById('code').value, true);
        });

        var initial = new URLSearchParams(location.search).get('code');
        if (initial) { document.getElementById('code').value = initial; load(initial, true); }
    </script>
</body>
</html>
MG_LUX_8

echo "✔ 8 fichye ekri. Rafrechi paj la nan navigatè a (sèvè a pa bezwen restart)."
echo "Foto: logo-marabou.jpg, image.jpg, produits-1.jpg, produits-2.jpg, produit-3.jpg dwe nan dosye a."
