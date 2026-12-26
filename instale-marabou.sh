#!/usr/bin/env bash
# Marabou's Garden — vèsyon minimal. Kouri nan dosye pwojè ou a:  bash instale-marabou.sh
# Li fè yon kopi sekou (backup-AAAAMMJJ-HHMM/) anvan l ekri, epi li pa touche style.css, index.html, ambians.html, avis.html, rezèvasyon.html.
set -e
B="backup-$(date +%Y%m%d-%H%M)"; mkdir -p "$B"
for f in server.js db.js track.html track.css checkout.html admin.html menu.html package.json env.example CHANGEMENTS.md; do [ -f "$f" ] && cp "$f" "$B/$f"; done; true

cat > 'server.js' <<'MG_EOF_1'
// =====================================================================
//  server.js — Marabou's Garden Bar & Grill
//  Menm sit la, menm wout, menm fòma done. Nou ajoute sèlman:
//   - baz done SQLite (db.js) olye memwa
//   - swivi kòmand (/track, /api/track/:code)
//   - login admin ak cookie (modpas la soti nan .env, pa nan kliyan an)
//   - sekirite minimòm (rate limit, netwayaj XSS, validasyon)
//   - kupon MARABOU10 ak ekspòte CSV
// =====================================================================
try { require('dotenv').config(); } catch (e) { console.warn('[env] dotenv pa enstale — m sèvi ak varyab sistèm yo sèlman.'); }

const express = require('express');
const path = require('path');
const crypto = require('crypto');
const db = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;
const IS_PROD = process.env.NODE_ENV === 'production';
const TIMEZONE = process.env.TIMEZONE || 'America/Port-au-Prince';

// ---------- Konfigirasyon sekirite ----------
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || 'admin123'; // 'admin123' = devlopman sèlman
if (IS_PROD && (!process.env.ADMIN_PASSWORD || ADMIN_PASSWORD === 'admin123')) {
  console.error('ERÈ: an pwodiksyon, mete yon ADMIN_PASSWORD solid nan .env (pa "admin123").');
  process.exit(1);
}
if (!IS_PROD && ADMIN_PASSWORD === 'admin123') {
  console.warn('[sekirite] ADMIN_PASSWORD = admin123 (devlopman). Chanje l nan .env anvan w mete sit la sou entènèt.');
}
// Sekrè pou siyen token yo. Si pa gen SESSION_SECRET, nou jenere youn (login yo anile lè sèvè a restart).
const SESSION_SECRET = process.env.SESSION_SECRET || crypto.randomBytes(32).toString('hex');
const SESSION_HOURS = 8;
const COOKIE_NAME = 'mg_admin';

if (IS_PROD || process.env.TRUST_PROXY) app.set('trust proxy', process.env.TRUST_PROXY ? Number(process.env.TRUST_PROXY) || 1 : 1);

// ---------- Done biznis (menm pri ak meni an) ----------
// Pri sa yo gen priyorite sou sa kliyan an voye (pou pesonn pa ka chanje pri a nan navigatè a).
// Si w ajoute yon nouvo atik nan menu.html, ajoute l la tou. Yon atik ki pa nan lis la pase ak pri kliyan an.
const MENU_PRICES = { 'Marabou Burger': 1500, 'Garden Special': 1200, 'Kombò Grill': 1800 };
const COUPONS = { MARABOU10: 10 }; // kòd → pousantaj rabè
const ORDER_STATUSES = ['Nouvo', 'An Preparasyon', 'An Wout', 'Livre', 'Anile'];
const RESERVATION_STATUSES = ['Annatant', 'Konfime', 'Anile'];

// ---------- Fonksyon itil ----------
/** Retire tag HTML ak karaktè kontwòl (pwoteksyon XSS), epi limite longè. */
function clean(value, max) {
  let s = String(value === undefined || value === null ? '' : value);
  s = s.replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, '');
  let prev;
  do { prev = s; s = s.replace(/<[^>]*>/g, ''); } while (s !== prev);
  s = s.replace(/[<>]/g, '');
  return s.trim().slice(0, max);
}
function validPhone(t) {
  return /^[0-9+\-\s().]{6,20}$/.test(t) && (t.match(/\d/g) || []).length >= 6;
}
function parseCookies(req) {
  const out = {};
  String(req.headers.cookie || '').split(';').forEach((p) => {
    const i = p.indexOf('=');
    if (i > 0) out[p.slice(0, i).trim()] = decodeURIComponent(p.slice(i + 1).trim());
  });
  return out;
}
const b64 = (b) => Buffer.from(b).toString('base64url');
function sign(data) { return crypto.createHmac('sha256', SESSION_SECRET).update(data).digest('base64url'); }
function makeToken() {
  const payload = b64(JSON.stringify({ role: 'admin', exp: Date.now() + SESSION_HOURS * 3600 * 1000 }));
  return payload + '.' + sign(payload);
}
function verifyToken(token) {
  if (!token || token.indexOf('.') < 1) return false;
  const [payload, sig] = token.split('.');
  const good = sign(payload);
  const a = Buffer.from(sig || ''); const b = Buffer.from(good);
  if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) return false;
  try { const p = JSON.parse(Buffer.from(payload, 'base64url').toString()); return p.role === 'admin' && p.exp > Date.now(); } catch (e) { return false; }
}
function samePassword(input) {
  const h = (x) => crypto.createHash('sha256').update(String(x)).digest();
  return crypto.timingSafeEqual(h(input), h(ADMIN_PASSWORD));
}
/** "Kounye a" nan fizo Ayiti a, fòma YYYY-MM-DDTHH:mm (konparezon tèks la mache pou dat datetime-local yo). */
function nowLocalString() {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: TIMEZONE, year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
  }).formatToParts(new Date()).reduce((a, p) => { a[p.type] = p.value; return a; }, {});
  return `${parts.year}-${parts.month}-${parts.day}T${parts.hour}:${parts.minute}`;
}
function csvCell(v) {
  let s = String(v === undefined || v === null ? '' : v);
  if (/^[=+\-@\t\r]/.test(s)) s = "'" + s; // pwoteksyon kont fòmil Excel
  return '"' + s.replace(/"/g, '""') + '"';
}

// ---------- Rate limiting senp (san pake) ----------
function makeLimiter(max, windowMs, message) {
  const hits = new Map();
  setInterval(() => { const now = Date.now(); for (const [k, v] of hits) if (v.reset < now) hits.delete(k); }, 60 * 1000).unref();
  return (req, res, next) => {
    const now = Date.now();
    const key = req.ip || 'unknown';
    let h = hits.get(key);
    if (!h || h.reset < now) { h = { n: 0, reset: now + windowMs }; hits.set(key, h); }
    h.n++;
    if (h.n > max) {
      res.set('Retry-After', String(Math.ceil((h.reset - now) / 1000)));
      return res.status(429).json({ success: false, siksè: false, message: message, mesaj: message });
    }
    next();
  };
}
const apiLimiter = makeLimiter(100, 15 * 60 * 1000, 'Twòp demann. Tann kèk minit epi eseye ankò.');
const loginLimiter = makeLimiter(10, 15 * 60 * 1000, 'Twòp esè koneksyon. Tann 15 minit.');

// ---------- Middleware global ----------
app.use((req, res, next) => {
  res.set({ 'X-Content-Type-Options': 'nosniff', 'Referrer-Policy': 'strict-origin-when-cross-origin' });
  next();
});
app.use(express.json({ limit: '50kb' }));
app.use(express.urlencoded({ extended: true, limit: '50kb' }));

// Ansyen sèvè a te sèvi TOUT dosye a (express.static(__dirname)) — sa t ap ekspoze server.js, .env ak baz done a.
// Nou kenbe menm jan an (imaj/CSS rete nan menm dosye a) men nou bloke fichye sansib yo.
app.use((req, res, next) => {
  let p = req.path;
  try { p = decodeURIComponent(p); } catch (e) { return res.status(400).end(); }
  p = p.toLowerCase();
  const blocked = /(^|\/)\./.test(p) ||
    /^\/(server\.js|db\.js|package(-lock)?\.json|changements\.md|data|node_modules)(\/|$)/.test(p) ||
    /\.(db|sqlite|sqlite3|env|log)(-wal|-shm)?$/.test(p);
  if (blocked) return res.status(404).send('Pa jwenn.');
  next();
});
app.use(express.static(__dirname, { dotfiles: 'ignore' }));

// ---------- Wout pou paj yo (menm jan ak anvan + /track + rezèvasyon) ----------
app.get('/', (req, res) => res.sendFile(path.join(__dirname, 'index.html')));
app.get('/menu', (req, res) => res.sendFile(path.join(__dirname, 'menu.html')));
app.get('/ambians', (req, res) => res.sendFile(path.join(__dirname, 'ambians.html')));
app.get('/checkout', (req, res) => res.sendFile(path.join(__dirname, 'checkout.html')));
app.get('/avis', (req, res) => res.sendFile(path.join(__dirname, 'avis.html')));
app.get('/admin-marabou', (req, res) => res.sendFile(path.join(__dirname, 'admin.html')));
app.get('/track', (req, res) => res.sendFile(path.join(__dirname, 'track.html')));
// Navigatè a voye "è" an fòm kode (%C3%A8) — se sa ki fè /rezèvasyon pa t mache avan. Nou ajoute tou de fòm yo + vèsyon san aksan.
['/rez%C3%A8vasyon', '/rezevasyon', '/rezervasyon'].forEach((r) =>
  app.get(r, (req, res) => res.sendFile(path.join(__dirname, 'rezèvasyon.html'))));

// ---------- API ----------
app.use('/api', apiLimiter);

// --- Kòmand (kliyan) ---
app.post('/api/orders', (req, res) => {
  try {
    const body = req.body || {};
    const c = body.customer || {};
    const non = clean(c.non, 80);
    const telefon = clean(c.telefon, 20);
    const adres = clean(c.adres, 300);
    const rawItems = Array.isArray(body.items) ? body.items : [];

    if (non.length < 2 || !telefon || !rawItems.length) {
      return res.status(400).json({ success: false, message: 'Tanpri ranpli non, telefòn, epi chwazi omwen yon atik.' });
    }
    if (!validPhone(telefon)) {
      return res.status(400).json({ success: false, message: 'Nimewo telefòn lan pa valid.' });
    }
    if (rawItems.length > 40) {
      return res.status(400).json({ success: false, message: 'Twòp atik nan panye a.' });
    }

    const items = [];
    for (const it of rawItems) {
      const name = clean(it && it.name, 80);
      const quantity = Math.floor(Number(it && it.quantity));
      let price = Math.round(Number(it && it.price));
      if (Object.prototype.hasOwnProperty.call(MENU_PRICES, name)) price = MENU_PRICES[name];
      if (!name || !Number.isFinite(quantity) || quantity < 1 || quantity > 50 || !Number.isFinite(price) || price < 0 || price > 1000000) {
        return res.status(400).json({ success: false, message: 'Gen yon atik ki pa valid nan panye a.' });
      }
      items.push({ name, price, quantity });
    }

    const subtotal = items.reduce((t, i) => t + i.price * i.quantity, 0);

    // Kupon (opsyonèl)
    let discount = 0;
    let coupon = '';
    const code = clean(body.coupon, 30).toUpperCase();
    if (code) {
      if (!Object.prototype.hasOwnProperty.call(COUPONS, code)) {
        return res.status(400).json({ success: false, message: 'Kòd kupon an pa valid.' });
      }
      coupon = code;
      discount = Math.round((subtotal * COUPONS[code]) / 100);
    }
    const total = subtotal - discount;

    const order = db.saveOrder({ customer: { non, telefon, adres }, items, subtotal, discount, coupon, total });
    res.json({
      success: true,
      message: `Mèsi ${non}! Kòmand ${order.id} lan anrejistre. Kenbe kòd swivi a: ${order.trackingCode}`,
      orderId: order.id,
      trackingCode: order.trackingCode,
      discount,
      total,
    });
  } catch (error) {
    console.error('[orders]', error);
    res.status(500).json({ success: false, message: 'Erè sèvè.' });
  }
});

// --- Swivi kòmand ---
// Pa kòd swivi (6 karaktè) → tout detay. Pa ID (MAR-0001) → detay san telefòn/adrès konplè ni kòd swivi a,
// paske ID yo fasil pou devine epi nou pa vle moun wè done prive lòt kliyan.
app.get('/api/track/:code', (req, res) => {
  try {
    const raw = clean(req.params.code, 30).toUpperCase();
    let order = null;
    let byId = false;
    if (/^[A-Z0-9]{6}$/.test(raw)) order = db.getOrderByTrackingCode(raw);
    else if (/^MAR-\d{1,8}$/.test(raw)) { order = db.getOrderById(raw); byId = true; }
    if (!order) return res.status(404).json({ success: false, message: 'Pa jwenn okenn kòmand ak kòd sa a.' });
    if (byId) {
      order.customer = { non: order.customer.non, telefon: '••••' + String(order.customer.telefon).replace(/\D/g, '').slice(-4), adres: '' };
      delete order.trackingCode;
      order.masked = true;
    }
    res.set('Cache-Control', 'no-store');
    res.json(order);
  } catch (error) {
    console.error('[track]', error);
    res.status(500).json({ success: false, message: 'Erè sèvè.' });
  }
});

// --- Avis ---
app.get('/api/reviews', (req, res) => {
  res.json(db.getReviews());
});

app.post('/api/reviews', (req, res) => {
  try {
    const b = req.body || {};
    const name = clean(b.name, 60);
    const comment = clean(b.comment, 1000);
    const rating = parseInt(b.rating, 10);
    if (!name || !comment || !b.rating) {
      return res.status(400).json({ success: false, message: 'Tanpri ranpli tout chan yo.' });
    }
    if (!Number.isInteger(rating) || rating < 1 || rating > 5) {
      return res.status(400).json({ success: false, message: 'Nòt la dwe ant 1 ak 5.' });
    }
    db.saveReview({ name, rating, comment });
    res.json({ success: true, message: 'Mèsi anpil pou avis ou a!' });
  } catch (error) {
    console.error('[reviews]', error);
    res.status(500).json({ success: false, message: 'Erè sèvè.' });
  }
});

// --- Rezèvasyon ---
// Fòm rezèvasyon an (rezèvasyon.html) voye sou /api/rezèvasyon (kode: /api/rez%C3%A8vasyon); sa a pa t gen wout.
// Nou aksepte tou de: /api/reservations ak /api/rezèvasyon. Repons lan: { siksè, mesaj } (sa fòm nan li).
function reservationHandler(req, res) {
  try {
    const b = req.body || {};
    const non = clean(b.non, 80);
    const telefon = clean(b.telefon, 20);
    const dat = String(b.dat || '').trim();
    const moun = parseInt(b.moun, 10);
    const fail = (mesaj) => res.status(400).json({ success: false, message: mesaj, siksè: false, mesaj });

    if (non.length < 2 || !telefon || !dat || !b.moun) return fail('Tanpri ranpli tout chan yo.');
    if (!validPhone(telefon)) return fail('Nimewo telefòn lan pa valid.');
    if (!Number.isInteger(moun) || moun < 1 || moun > 20) return fail('Kantite moun lan dwe ant 1 ak 20.');
    if (!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2})?$/.test(dat) || Number.isNaN(new Date(dat).getTime())) return fail('Dat la pa valid.');
    if (dat.slice(0, 16) <= nowLocalString()) return fail('Dat la deja pase. Chwazi yon dat nan lavni.');

    db.saveReservation({ non, telefon, dat: dat.slice(0, 16), moun });
    const mesaj = 'Rezèvasyon ou a anrejistre! N ap kontakte w pou konfime.';
    res.json({ success: true, message: mesaj, siksè: true, mesaj });
  } catch (error) {
    console.error('[reservations]', error);
    res.status(500).json({ success: false, message: 'Erè sèvè.', siksè: false, mesaj: 'Gen yon erè ki pase. Tanpri eseye ankò.' });
  }
}
app.post('/api/reservations', reservationHandler);
app.post('/api/rez%C3%A8vasyon', reservationHandler);
app.post('/api/rezevasyon', reservationHandler);

// ---------- API ADMIN ----------
app.post('/api/admin/login', loginLimiter, (req, res) => {
  const password = req.body && typeof req.body.password === 'string' ? req.body.password : '';
  if (!password || !samePassword(password)) {
    return res.status(401).json({ success: false, message: 'Modpas la pa bon.' });
  }
  const cookie = [
    `${COOKIE_NAME}=${makeToken()}`, 'Path=/', 'HttpOnly', 'SameSite=Strict', `Max-Age=${SESSION_HOURS * 3600}`,
    IS_PROD ? 'Secure' : '',
  ].filter(Boolean).join('; ');
  res.set('Set-Cookie', cookie);
  res.json({ success: true });
});

app.post('/api/admin/logout', (req, res) => {
  res.set('Set-Cookie', `${COOKIE_NAME}=; Path=/; HttpOnly; SameSite=Strict; Max-Age=0${IS_PROD ? '; Secure' : ''}`);
  res.json({ success: true });
});

// Tout lòt wout /api/admin/* mande token an
app.use('/api/admin', (req, res, next) => {
  if (!verifyToken(parseCookies(req)[COOKIE_NAME])) {
    return res.status(401).json({ success: false, message: 'Ou dwe konekte kòm admin.' });
  }
  res.set('Cache-Control', 'no-store');
  next();
});

app.get('/api/admin/orders', (req, res) => res.json(db.getOrders()));

app.get('/api/admin/orders.csv', (req, res) => {
  const head = ['ID', 'Kòd swivi', 'Dat', 'Kliyan', 'Telefòn', 'Adrès', 'Atik', 'Rabè', 'Total (HTG)', 'Estati'];
  const rows = db.getOrders().map((o) => [
    o.id, o.trackingCode, o.createdAt, o.customer.non, o.customer.telefon, o.customer.adres,
    o.items.map((i) => `${i.quantity}x ${i.name}`).join(' | '), o.discount, o.total, o.status,
  ]);
  const csv = '\uFEFF' + [head].concat(rows).map((r) => r.map(csvCell).join(',')).join('\r\n');
  res.set({ 'Content-Type': 'text/csv; charset=utf-8', 'Content-Disposition': 'attachment; filename="komand-marabou.csv"' });
  res.send(csv);
});

app.patch('/api/admin/orders/:id', (req, res) => {
  const id = String(req.params.id);
  const status = req.body && req.body.status;
  if (!/^MAR-\d{1,8}$/.test(id)) return res.status(404).json({ success: false, message: 'Kòmand pa jwenn.' });
  if (!ORDER_STATUSES.includes(status)) {
    return res.status(400).json({ success: false, message: 'Estati a pa valid. Chwa yo: ' + ORDER_STATUSES.join(', ') });
  }
  const order = db.updateOrderStatus(id, status);
  if (!order) return res.status(404).json({ success: false, message: 'Kòmand pa jwenn.' });
  res.json({ success: true, order });
});

app.get('/api/admin/reservations', (req, res) => res.json(db.getReservations()));

app.patch('/api/admin/reservations/:id', (req, res) => {
  const id = parseInt(req.params.id, 10);
  const status = req.body && req.body.status;
  if (!Number.isInteger(id)) return res.status(404).json({ success: false, message: 'Rezèvasyon pa jwenn.' });
  if (!RESERVATION_STATUSES.includes(status)) {
    return res.status(400).json({ success: false, message: 'Estati a pa valid. Chwa yo: ' + RESERVATION_STATUSES.join(', ') });
  }
  const r = db.updateReservationStatus(id, status);
  if (!r) return res.status(404).json({ success: false, message: 'Rezèvasyon pa jwenn.' });
  res.json({ success: true, reservation: r });
});

// ---------- Erè ----------
app.use('/api', (req, res) => res.status(404).json({ success: false, message: 'Wout la pa egziste.' }));
// JSON pa valid, elatriye — pa janm montre stack trace
app.use((err, req, res, next) => { // eslint-disable-line no-unused-vars
  if (err && err.type === 'entity.parse.failed') return res.status(400).json({ success: false, message: 'Done yo pa valid.' });
  if (err && err.type === 'entity.too.large') return res.status(413).json({ success: false, message: 'Demann nan twò gwo.' });
  console.error('[erè]', err && err.message);
  res.status(500).json({ success: false, message: 'Erè sèvè.' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Sèvè ap kouri sou pò ${PORT}`);
});

module.exports = app;
MG_EOF_1

cat > 'db.js' <<'MG_EOF_2'
'use strict';
/**
 * db.js — baz done SQLite pèmanan (./data/marabou.db)
 * Sèvi ak better-sqlite3. Si better-sqlite3 pa enstale (egz: Termux san zouti konpilasyon)
 * epi Node a gen "node:sqlite" (Node 22+), li sèvi ak sa a olye. Menm kòd SQL, menm repons.
 * Tout rekèt itilize "prepared statements" (pa gen konkatenasyon SQL).
 */
const fs = require('fs');
const path = require('path');

const DB_PATH = process.env.DATABASE_PATH || path.join(__dirname, 'data', 'marabou.db');
if (DB_PATH !== ':memory:') fs.mkdirSync(path.dirname(DB_PATH), { recursive: true });

let db;
try {
  const Database = require('better-sqlite3');
  db = new Database(DB_PATH);
} catch (e) {
  try {
    const { DatabaseSync } = require('node:sqlite');
    db = new DatabaseSync(DB_PATH);
    console.warn('[db] better-sqlite3 pa disponib — m sèvi ak node:sqlite.');
  } catch (e2) {
    console.error('[db] Pa gen SQLite. Kouri: npm install  (better-sqlite3)');
    throw e;
  }
}
db.exec('PRAGMA journal_mode = WAL;');

// ---------- Tab yo (menm chan ak done aktyèl yo) ----------
db.exec(`
CREATE TABLE IF NOT EXISTS orders (
  id            TEXT PRIMARY KEY,             -- MAR-0001
  tracking_code TEXT NOT NULL UNIQUE,         -- K7M2QX
  customer_non  TEXT NOT NULL,
  customer_telefon TEXT NOT NULL,
  customer_adres TEXT NOT NULL DEFAULT '',
  items_json    TEXT NOT NULL,                -- [{name, price, quantity}]
  subtotal      INTEGER NOT NULL DEFAULT 0,
  discount      INTEGER NOT NULL DEFAULT 0,
  coupon        TEXT NOT NULL DEFAULT '',
  total         INTEGER NOT NULL,
  status        TEXT NOT NULL DEFAULT 'Nouvo',
  created_at    TEXT NOT NULL,
  updated_at    TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS reviews (
  id      INTEGER PRIMARY KEY AUTOINCREMENT,
  name    TEXT NOT NULL,
  rating  INTEGER NOT NULL,
  comment TEXT NOT NULL,
  date    TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS reservations (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  non        TEXT NOT NULL,
  telefon    TEXT NOT NULL,
  dat        TEXT NOT NULL,
  moun       INTEGER NOT NULL,
  status     TEXT NOT NULL DEFAULT 'Annatant',
  created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_orders_created ON orders(created_at);
`);

// ---------- Migrasyon: 2 avis de baz yo ki te nan memwa ----------
// (Ansyen kòmand/rezèvasyon yo te pèdi chak fwa sèvè a te restart, kidonk pa gen anyen pou enpòte.)
const reviewCount = db.prepare('SELECT COUNT(*) AS n FROM reviews').get().n;
if (reviewCount === 0) {
  const ins = db.prepare('INSERT INTO reviews (name, rating, comment, date) VALUES (?, ?, ?, ?)');
  const now = new Date().toISOString();
  ins.run('Jean-Marc D.', 5, 'Pi bon burger mwen te manje nan anpil tan! Vyann nan te byen kuit epi sòs la te gou.', now);
  ins.run('Sarah L.', 5, 'Ambians lan trè bèl epi mizik lan byen chwazi. Mwen te pase yon bèl moman ak fanmi mwen.', now);
}

// ---------- Fòma kòmand: menm jan ak ansyen /api/admin/orders ----------
function rowToOrder(r) {
  if (!r) return null;
  return {
    id: r.id,
    trackingCode: r.tracking_code,
    customer: { non: r.customer_non, telefon: r.customer_telefon, adres: r.customer_adres },
    items: JSON.parse(r.items_json),
    subtotal: r.subtotal,
    discount: r.discount,
    coupon: r.coupon,
    total: r.total,
    status: r.status,
    createdAt: r.created_at,
    updatedAt: r.updated_at,
  };
}

function nextOrderId() {
  // MAR-0001, MAR-0002 ... (nimewo a kontinye menm apre restart)
  const row = db.prepare("SELECT id FROM orders ORDER BY CAST(SUBSTR(id, 5) AS INTEGER) DESC LIMIT 1").get();
  const n = row ? parseInt(row.id.slice(4), 10) + 1 : 1;
  return 'MAR-' + String(n).padStart(4, '0');
}

// Alfabè san karaktè ki konfonn (pa gen 0/O, 1/I/L)
const CODE_CHARS = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
function randomCode() {
  const crypto = require('crypto');
  let s = '';
  for (let i = 0; i < 6; i++) s += CODE_CHARS[crypto.randomInt(CODE_CHARS.length)];
  return s;
}

/** Sove yon kòmand. order = { customer:{non,telefon,adres}, items:[...], subtotal, discount, coupon, total } */
function saveOrder(order) {
  const now = new Date().toISOString();
  const insert = db.prepare(
    `INSERT INTO orders (id, tracking_code, customer_non, customer_telefon, customer_adres, items_json,
       subtotal, discount, coupon, total, status, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Nouvo', ?, ?)`
  );
  // Eseye ankò si ID oswa kòd la tonbe sou yon dosye ki deja egziste (ra anpil)
  for (let attempt = 0; attempt < 8; attempt++) {
    const id = nextOrderId();
    const code = randomCode();
    try {
      insert.run(id, code, order.customer.non, order.customer.telefon, order.customer.adres || '',
        JSON.stringify(order.items), order.subtotal, order.discount, order.coupon || '', order.total, now, now);
      return getOrderById(id);
    } catch (e) {
      if (!/UNIQUE|constraint/i.test(String(e.message))) throw e;
    }
  }
  throw new Error('Pa kapab kreye ID kòmand lan.');
}

function getOrders() {
  return db.prepare('SELECT * FROM orders ORDER BY created_at DESC, id DESC').all().map(rowToOrder);
}
function getOrderById(id) {
  return rowToOrder(db.prepare('SELECT * FROM orders WHERE id = ?').get(id));
}
function getOrderByTrackingCode(code) {
  return rowToOrder(db.prepare('SELECT * FROM orders WHERE tracking_code = ?').get(code));
}
function updateOrderStatus(id, status) {
  const info = db.prepare('UPDATE orders SET status = ?, updated_at = ? WHERE id = ?').run(status, new Date().toISOString(), id);
  if (!info.changes) return null;
  return getOrderById(id);
}

// ---------- Avis ----------
function saveReview({ name, rating, comment }) {
  const date = new Date().toISOString();
  const info = db.prepare('INSERT INTO reviews (name, rating, comment, date) VALUES (?, ?, ?, ?)').run(name, rating, comment, date);
  return { id: Number(info.lastInsertRowid), name, rating, comment, date };
}
function getReviews() {
  return db.prepare('SELECT id, name, rating, comment, date FROM reviews ORDER BY id DESC').all();
}

// ---------- Rezèvasyon ----------
function rowToReservation(r) {
  return r && { id: r.id, non: r.non, telefon: r.telefon, dat: r.dat, moun: r.moun, status: r.status, createdAt: r.created_at };
}
function saveReservation({ non, telefon, dat, moun }) {
  const createdAt = new Date().toISOString();
  const info = db.prepare('INSERT INTO reservations (non, telefon, dat, moun, status, created_at) VALUES (?, ?, ?, ?, ?, ?)')
    .run(non, telefon, dat, moun, 'Annatant', createdAt);
  return rowToReservation(db.prepare('SELECT * FROM reservations WHERE id = ?').get(Number(info.lastInsertRowid)));
}
function getReservations() {
  return db.prepare('SELECT * FROM reservations ORDER BY dat ASC, id ASC').all().map(rowToReservation);
}
function updateReservationStatus(id, status) {
  const info = db.prepare('UPDATE reservations SET status = ? WHERE id = ?').run(status, id);
  if (!info.changes) return null;
  return rowToReservation(db.prepare('SELECT * FROM reservations WHERE id = ?').get(id));
}

module.exports = {
  db,
  saveOrder, getOrders, getOrderById, getOrderByTrackingCode, updateOrderStatus,
  saveReview, getReviews,
  saveReservation, getReservations, updateReservationStatus,
};
MG_EOF_2

cat > 'track.html' <<'MG_EOF_3'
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
        <img src="logo-marabou.jpg" alt="Logo">
        <nav>
            <a href="/">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/avis">Avis</a>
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

        <div class="top-bar">
        LIVREZON DISPONIBL - PASE KÒMAND OU KOUNYE A - TÈL: (509) 1234-5678
    </div>

    <footer>
        <p>&copy; 2026 Marabou's Garden Bar & Grill. Tout dwa rezève.</p>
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
MG_EOF_3

cat > 'track.css' <<'MG_EOF_4'
/* track.css — sèlman pou paj /track la. style.css la rete entak (pa chanje). */
.track-box { max-width: 760px; margin: 0 auto 30px; }
.track-form { display: flex; gap: 10px; flex-wrap: wrap; align-items: flex-end; }
.track-form .form-group { flex: 1 1 220px; margin-bottom: 0; }
.track-form input { width: 100%; padding: 12px; border-radius: 6px; border: 1px solid #334155; background: #0f172a; color: #fff; font-size: 1rem; text-transform: uppercase; }
.track-form .btn { flex: 0 0 auto; }
.track-msg { margin-top: 14px; font-weight: bold; min-height: 1.2em; }
.track-msg.err { color: #ef4444; }
.track-card { background: rgba(255,255,255,.05); border: 1px solid rgba(255,255,255,.1); border-radius: 10px; padding: 22px; margin-top: 24px; }
.track-card h2, .track-card h3 { color: var(--accent-color, #fca311); margin-bottom: 12px; }
.track-head { display: flex; justify-content: space-between; flex-wrap: wrap; gap: 10px; align-items: center; }
.track-id { font-size: 1.3rem; font-weight: bold; }
.track-badge { display: inline-block; padding: 6px 14px; border-radius: 20px; font-weight: bold; font-size: .9rem; background: #fca311; color: #000; }
.track-badge.s-livre { background: #4ade80; }
.track-badge.s-anile { background: #ef4444; color: #fff; }
.track-badge.s-an-wout, .track-badge.s-an-preparasyon { background: #38bdf8; }

.timeline { list-style: none; display: flex; margin: 26px 0 8px; padding: 0; }
.timeline li { flex: 1; text-align: center; position: relative; font-size: .85rem; color: #94a3b8; }
.timeline li::before { content: ''; position: absolute; top: 24px; left: -50%; width: 100%; height: 4px; background: #334155; z-index: 0; }
.timeline li:first-child::before { display: none; }
.timeline li.done::before, .timeline li.current::before { background: #4ade80; }
.timeline .ico { position: relative; z-index: 1; width: 52px; height: 52px; margin: 0 auto 8px; border-radius: 50%; background: #1e293b; border: 3px solid #334155; display: flex; align-items: center; justify-content: center; font-size: 1.5rem; }
.timeline li.done .ico { border-color: #4ade80; background: #14532d; }
.timeline li.current .ico { border-color: #fca311; background: #422006; box-shadow: 0 0 0 6px rgba(252,163,17,.25); animation: trackPulse 1.6s infinite; }
.timeline li.current, .timeline li.done { color: #fff; font-weight: bold; }
.timeline.cancelled li { opacity: .35; }
@keyframes trackPulse { 50% { box-shadow: 0 0 0 10px rgba(252,163,17,0); } }
@media (prefers-reduced-motion: reduce) { .timeline li.current .ico { animation: none; } }

.track-cancel { background: rgba(239,68,68,.12); border: 1px solid #ef4444; border-radius: 8px; padding: 12px 16px; margin-top: 16px; font-weight: bold; }
.track-items { width: 100%; border-collapse: collapse; }
.track-items td { padding: 8px 0; border-bottom: 1px solid rgba(255,255,255,.1); }
.track-items td:last-child { text-align: right; white-space: nowrap; }
.track-total td { font-weight: bold; color: var(--accent-color, #fca311); border-bottom: 0; }
.track-meta { margin-top: 14px; line-height: 1.7; }
.track-meta small, .track-note { color: #94a3b8; }
.track-actions { display: flex; gap: 12px; flex-wrap: wrap; align-items: center; margin-top: 18px; }
.track-actions a.btn { text-decoration: none; }

@media (max-width: 480px) {
  .timeline li { font-size: .7rem; }
  .timeline .ico { width: 42px; height: 42px; font-size: 1.2rem; }
  .timeline li::before { top: 19px; }
}
MG_EOF_4

cat > 'checkout.html' <<'MG_EOF_5'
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
        <img src="logo-marabou.jpg" alt="Logo">
        <nav>
            <a href="/">Akèy</a>
            <a href="/menu">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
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

        <div class="top-bar">
        LIVREZON DISPONIBL - PASE KÒMAND OU KOUNYE A - TÈL: (509) 1234-5678
    </div>

    <footer>
        <p>&copy; 2026 Marabou's Garden Bar & Grill. Tout dwa rezève.</p>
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
MG_EOF_5

cat > 'admin.html' <<'MG_EOF_6'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Marabou</title>
    <style>
        /* CSS apa pou Admin lan pou l pa depann de style.css piblik la */
        :root {
            --bg: #0f172a; --card: #1e293b; --text: #f8fafc; --primary: #c1121f; --accent: #fca311; --success: #4ade80;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
        body { background-color: var(--bg); color: var(--text); min-height: 100vh; }

        /* Ekran Koneksyon */
        #login-screen {
            display: flex; justify-content: center; align-items: center; height: 100vh;
            background: linear-gradient(rgba(15, 23, 42, 0.9), rgba(15, 23, 42, 0.9)), url('produits-1.jpg') center/cover;
        }
        .login-box {
            background: var(--card); padding: 40px; border-radius: 10px; text-align: center;
            width: 100%; max-width: 400px; box-shadow: 0 10px 30px rgba(0,0,0,0.5); border-top: 5px solid var(--primary);
        }
        .login-box h2 { margin-bottom: 20px; color: var(--accent); }
        .login-box input {
            width: 100%; padding: 12px; margin-bottom: 20px; border-radius: 5px; border: 1px solid #334155;
            background: #0f172a; color: white; font-size: 1rem;
        }
        .login-box button {
            width: 100%; padding: 12px; background: var(--primary); color: white;
            border: none; border-radius: 5px; font-size: 1.1rem; cursor: pointer; font-weight: bold;
        }
        .login-box button:hover { background: #a00e19; }

        /* Dashboard */
        #dashboard-screen { display: none; padding: 30px; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; border-bottom: 1px solid #334155; padding-bottom: 15px; }
        .header h1 { color: var(--accent); }
        .logout-btn { background: #ef4444; color: white; border: none; padding: 10px 20px; border-radius: 5px; cursor: pointer; font-weight: bold; }
        
        .stats { display: flex; gap: 20px; margin-bottom: 30px; flex-wrap: wrap; }
        .stat-card { background: var(--card); padding: 20px; border-radius: 8px; flex: 1; min-width: 200px; border-left: 4px solid var(--primary); }
        .stat-card h3 { color: #94a3b8; font-size: 0.9rem; margin-bottom: 5px; }
        .stat-card .number { font-size: 2rem; font-weight: bold; color: var(--text); }

        /* Tablo */
        .table-container { background: var(--card); border-radius: 8px; padding: 20px; overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; text-align: left; }
        th { padding: 15px; border-bottom: 2px solid #334155; color: var(--accent); }
        td { padding: 15px; border-bottom: 1px solid #334155; vertical-align: top; }
        .status-badge { padding: 5px 10px; border-radius: 20px; font-size: 0.8rem; font-weight: bold; }
        .status-nouvo { background: #fca311; color: #000; }
        .status-livre { background: var(--success); color: #000; }
        .action-btn { background: #334155; color: white; border: none; padding: 5px 10px; border-radius: 4px; cursor: pointer; margin-top: 5px; font-size: 0.8rem; }
        .action-btn:hover { background: var(--primary); }
        /* NOUVO: koulè pou nouvo estati yo + bouton CSV */
        .status-an-preparasyon { background: #38bdf8; color: #000; }
        .status-an-wout { background: #a78bfa; color: #000; }
        .status-anile { background: #ef4444; color: #fff; }
        .action-btn.danger:hover { background: #ef4444; }
        .csv-btn { background: #334155; color: white; border: none; padding: 10px 20px; border-radius: 5px; cursor: pointer; font-weight: bold; text-decoration: none; display: inline-block; margin-right: 10px; }
        .csv-btn:hover { background: var(--primary); }
    </style>
</head>
<body>

    <!-- Ekran Koneksyon an -->
    <div id="login-screen">
        <div class="login-box">
            <h2>Admin Access</h2>
            <p style="color: #94a3b8; font-size: 0.9rem; margin-bottom: 20px;">Antre modpas la pou w jere kòmand yo.</p>
            <input type="password" id="admin-pass" placeholder="Modpas Sekrè...">
            <button onclick="checkLogin()">Konekte</button>
            <p id="login-error" style="color: #ef4444; margin-top: 10px; font-size: 0.9rem; display: none;">Modpas la pa bon.</p>
        </div>
    </div>

    <!-- Dashboard lan (Kache pa default) -->
    <div id="dashboard-screen">
        <div class="header">
            <h1>Marabou's Garden - Admin</h1>
            <div>
                <a class="csv-btn" href="/api/admin/orders.csv">Telechaje CSV</a>
                <button class="logout-btn" onclick="logout()">Dekonekte</button>
            </div>
        </div>

        <div class="stats">
            <div class="stat-card">
                <h3>Total Kòmand</h3>
                <div class="number" id="total-orders">0</div>
            </div>
            <div class="stat-card">
                <h3>Kòmand k ap tann</h3>
                <div class="number" id="pending-orders" style="color: #fca311;">0</div>
            </div>
            <div class="stat-card">
                <h3>Total Lajan (HTG)</h3>
                <div class="number" id="total-revenue" style="color: #4ade80;">0</div>
            </div>
        </div>

        <div class="table-container">
            <h2 style="margin-bottom: 15px;">Lis Kòmand yo</h2>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Kliyan</th>
                        <th>Atik</th>
                        <th>Total</th>
                        <th>Estati</th>
                        <th>Aksyon</th>
                    </tr>
                </thead>
                <tbody id="orders-body">
                    <!-- Ranpli ak JavaScript -->
                </tbody>
            </table>
        </div>
    </div>

    <script>
        // Modpas la PA nan kliyan an ankò: sèvè a verifye l (POST /api/admin/login) epi bay yon cookie sekirize.
        async function checkLogin() {
            const pass = document.getElementById('admin-pass').value;
            const errEl = document.getElementById('login-error');
            try {
                const res = await fetch('/api/admin/login', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ password: pass })
                });
                const data = await res.json();
                if (res.ok && data.success) {
                    errEl.style.display = 'none';
                    sessionStorage.setItem('isAdminLoggedIn', 'true'); // menm kle ak anvan (sèlman pou afichaj)
                    showDashboard();
                } else {
                    errEl.innerText = data.message || 'Modpas la pa bon.';
                    errEl.style.display = 'block';
                }
            } catch (error) {
                errEl.innerText = 'Erè rezo. Eseye ankò.';
                errEl.style.display = 'block';
            }
        }

        async function logout() {
            try { await fetch('/api/admin/logout', { method: 'POST' }); } catch (e) {}
            sessionStorage.removeItem('isAdminLoggedIn');
            window.location.reload();
        }

        // Si sesyon an ekspire oswa pa gen cookie: retounen sou ekran koneksyon an
        function backToLogin() {
            sessionStorage.removeItem('isAdminLoggedIn');
            document.getElementById('dashboard-screen').style.display = 'none';
            document.getElementById('login-screen').style.display = 'flex';
        }

        // Anpeche done kliyan yo vin HTML (pwoteksyon XSS)
        function esc(v) {
            return String(v === undefined || v === null ? '' : v).replace(/[&<>"']/g, function (c) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
            });
        }

        document.getElementById('admin-pass').addEventListener('keydown', function (e) {
            if (e.key === 'Enter') checkLogin();
        });

        function showDashboard() {
            document.getElementById('login-screen').style.display = 'none';
            document.getElementById('dashboard-screen').style.display = 'block';
            loadOrders();
        }

        // Chaje kòmand yo soti sou sèvè a
        async function loadOrders() {
            try {
                const response = await fetch('/api/admin/orders');
                if (response.status === 401) { backToLogin(); return; }
                const orders = await response.json();
                renderOrders(orders);
            } catch (error) {
                console.error("Erè pandan n ap chaje kòmand yo:", error);
            }
        }

        function renderOrders(orders) {
            const tbody = document.getElementById('orders-body');
            tbody.innerHTML = '';
            
            let totalRev = 0;
            let pending = 0;

            if (orders.length === 0) {
                tbody.innerHTML = '<tr><td colspan="6" style="text-align:center; color:#94a3b8;">Poko gen okenn kòmand.</td></tr>';
            }

            // Triye yo pou pi nouvo a parèt anlè
            orders.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt)).forEach(order => {
                // Kòmand anile pa konte nan lajan an; "k ap tann" = poko Livre ni Anile
                if (order.status !== "Anile") totalRev += order.total;
                if (order.status !== "Livre" && order.status !== "Anile") pending++;

                const itemsList = order.items.map(i => `${i.quantity}x ${esc(i.name)}`).join('<br>');
                const statusClass = "status-" + String(order.status).toLowerCase().replace(/\s+/g, '-');
                const nextStep = { "Nouvo": "An Preparasyon", "An Preparasyon": "An Wout" }[order.status];
                
                const tr = document.createElement('tr');
                tr.innerHTML = `
                    <td><strong>${esc(order.id)}</strong><br>${order.trackingCode ? '<small style="color:#94a3b8">Kòd: ' + esc(order.trackingCode) + '</small><br>' : ''}<small style="color:#94a3b8">${new Date(order.createdAt).toLocaleTimeString()}</small></td>
                    <td>${esc(order.customer.non)}<br><small style="color:#94a3b8">${esc(order.customer.telefon)}</small><br><small style="color:#94a3b8">${esc(order.customer.adres)}</small></td>
                    <td>${itemsList}</td>
                    <td><strong style="color:#fca311">${order.total} HTG</strong>${order.discount > 0 ? '<br><small style="color:#4ade80">Rabè: -' + order.discount + '</small>' : ''}</td>
                    <td><span class="status-badge ${statusClass}">${esc(order.status)}</span></td>
                    <td>
                        ${order.status !== "Livre" && order.status !== "Anile"
                            ? (nextStep ? `<button class="action-btn" onclick="updateStatus('${esc(order.id)}', '${nextStep}')">Mete ${nextStep}</button><br>` : '')
                              + `<button class="action-btn" onclick="updateStatus('${esc(order.id)}', 'Livre')">Make Livre</button><br>`
                              + `<button class="action-btn danger" onclick="updateStatus('${esc(order.id)}', 'Anile')">Anile</button>`
                            : `<span style="color:${order.status === "Livre" ? "#4ade80" : "#ef4444"}; font-weight:bold;">${order.status === "Livre" ? "Fini" : "Anile"}</span>`}
                    </td>
                `;
                tbody.appendChild(tr);
            });

            // Mete stat yo ajou
            document.getElementById('total-orders').innerText = orders.length;
            document.getElementById('pending-orders').innerText = pending;
            document.getElementById('total-revenue').innerText = totalRev.toLocaleString();
        }

        // Fonksyon pou chanje estati kòmand lan
        async function updateStatus(orderId, newStatus) {
            const question = newStatus === "Livre"
                ? "Ou sèten ou vle make kòmand sa a kòm livré ?"
                : `Ou sèten ou vle mete kòmand sa a "${newStatus}" ?`;
            if(confirm(question)) {
                try {
                    const response = await fetch(`/api/admin/orders/${encodeURIComponent(orderId)}`, {
                        method: 'PATCH',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ status: newStatus })
                    });
                    if (response.status === 401) { backToLogin(); return; }
                    if (!response.ok) { alert("Erè pandan w ap mete ajou."); return; }
                    loadOrders(); // Rechaje tablo a
                } catch (error) {
                    alert("Erè pandan w ap mete ajou.");
                }
            }
        }

        // Tcheke si moun nan te deja konekte lè l ap rechaje paj la
        if (sessionStorage.getItem('isAdminLoggedIn') === 'true') {
            showDashboard();
        }
    </script>
</body>
</html>
MG_EOF_6

cat > 'menu.html' <<'MG_EOF_7'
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
        <img src="logo-marabou.jpg" alt="Logo">
        <nav>
            <a href="/">Akèy</a>
            <a href="/menu" class="active">Menu</a>
            <a href="/ambians">Ambians</a>
            <a href="/checkout" class="cart-icon-btn">Panye (<span id="cartCount">0</span>)</a>
        </nav>
    </header>

    <!-- Bwat Toast la kache la a -->
    <div id="toast" class="toast-notification">Ajoute nan panye w.</div>

    <div class="page-container">
        <h1 class="page-title">Meni Nou Yo</h1>
        
        <!-- NOUVO: rechèch pou filtre atik yo -->
        <div style="max-width: 420px; margin: 0 auto 25px;">
            <input type="search" id="menuSearch" placeholder="Chèche yon atik..." aria-label="Chèche yon atik nan meni an"
                   style="width:100%; padding:12px; border-radius:6px; border:1px solid #334155; background:#0f172a; color:#fff; font-size:1rem;">
            <p id="menuEmpty" style="display:none; text-align:center; color:#94a3b8; margin-top:12px;">Pa gen okenn atik ki koresponn.</p>
        </div>

        <div class="menu-grid">
            <div class="menu-item">
                <img src="produits-1.jpg" alt="Marabou Burger">
                <div class="menu-item-info">
                    <h3>Marabou Burger</h3>
                    <p>Yon burger fonse, ak fwomaj fonn ak sòs sekrè lakay nou.</p>
                    <div class="price">1500 HTG</div>
                    <button class="btn" onclick="addToCart('Marabou Burger', 1500)">Ajoute nan Panye</button>
                </div>
            </div>
            <div class="menu-item">
                <img src="produits-2.jpg" alt="Garden Special">
                <div class="menu-item-info">
                    <h3>Garden Special</h3>
                    <p>Vini dekouvri gou inik sa a ak frit alawonnfrit.</p>
                    <div class="price">1200 HTG</div>
                    <button class="btn" onclick="addToCart('Garden Special', 1200)">Ajoute nan Panye</button>
                </div>
            </div>
            <div class="menu-item">
                <img src="produit-3.jpg" alt="Kombò Grill">
                <div class="menu-item-info">
                    <h3>Kombò Grill</h3>
                    <p>Burger, frit, ak yon bwason fre pou konplete repa w.</p>
                    <div class="price">1800 HTG</div>
                    <button class="btn" onclick="addToCart('Kombò Grill', 1800)">Ajoute nan Panye</button>
                </div>
            </div>
        </div>
    </div>

        <div class="top-bar">
        LIVREZON DISPONIBL - PASE KÒMAND OU KOUNYE A - TÈL: (509) 1234-5678
    </div>

    <footer>
        <p>&copy; 2026 Marabou's Garden Bar & Grill. Tout dwa rezève.</p>
    </footer>

    <script>
        function getCart() { return JSON.parse(localStorage.getItem('marabouCart')) || []; }
        
        function updateCartCount() {
            const cart = getCart();
            const count = cart.reduce((total, item) => total + item.quantity, 0);
            document.getElementById('cartCount').innerText = count;
        }

        // Fonksyon pou montre bèl ti bwat mesaj la
        let toastTimeout;
        function showToast(message) {
            const toast = document.getElementById('toast');
            toast.innerText = message;
            toast.classList.add('show'); // Fè l parèt
            
            clearTimeout(toastTimeout);
            toastTimeout = setTimeout(() => {
                toast.classList.remove('show'); // Kache l apre 3 segond
            }, 3000);
        }

        function addToCart(name, price) {
            let cart = getCart();
            const existingItem = cart.find(item => item.name === name);
            
            if (existingItem) {
                existingItem.quantity += 1;
            } else {
                cart.push({ name, price, quantity: 1 });
            }
            
            localStorage.setItem('marabouCart', JSON.stringify(cart));
            updateCartCount();
            
            // Nou ranplase alert la ak showToast
            showToast(name + ' ajoute nan panye w.');
        }

        updateCartCount();

        // NOUVO: filtre atik yo pandan w ap tape
        document.getElementById('menuSearch').addEventListener('input', function () {
            const q = this.value.trim().toLowerCase();
            let shown = 0;
            document.querySelectorAll('.menu-item').forEach(function (card) {
                const match = card.innerText.toLowerCase().indexOf(q) !== -1;
                card.style.display = match ? '' : 'none';
                if (match) shown++;
            });
            document.getElementById('menuEmpty').style.display = shown === 0 ? 'block' : 'none';
        });
    </script>
</body>
</html>
MG_EOF_7

cat > 'package.json' <<'MG_EOF_8'
{
  "name": "marabou-garden",
  "version": "1.0.0",
  "description": "Site ofisyèl pou Marabou's Garden Bar & Grill",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "better-sqlite3": "^12.2.0",
    "dotenv": "^16.4.5",
    "express": "^4.18.2"
  },
  "engines": {
    "node": ">=18.0.0"
  }
}
MG_EOF_8

cat > 'env.example' <<'MG_EOF_9'
# Kopye fichye sa a:  cp env.example .env   (epi modifye .env). PA mete .env sou GitHub.
ADMIN_PASSWORD=ChanjeMwenAnvanW0nl1n
# Sekrè pou siyen token admin yo (opsyonèl men rekòmande; yon fraz long o aza)
SESSION_SECRET=
PORT=3000
# NODE_ENV=production   (sou entènèt: ADMIN_PASSWORD obligatwa epi pa kapab "admin123")
# TRUST_PROXY=1         (si w dèyè Render/Nginx, pou rate limit wè vrè IP a)
# TIMEZONE=America/Port-au-Prince
# DATABASE_PATH=./data/marabou.db
MG_EOF_9

cat > 'CHANGEMENTS.md' <<'MG_EOF_10'
# CHANGEMENTS — sa m ajoute nan Marabou's Garden (san kase anyen)

Mwen pa re-ekri sit la. Mwen te pran kòd ou a epi m ajoute sèlman sa ki manke.

> **Nòt enpòtan:** nan fichye ou te voye a, kò `POST /api/orders`, `POST /api/reservations` ak `PATCH /api/admin/...` te mete
> `/* Menm kòd la */` (pa t gen kòd reyèl). Se pou sa m te oblije ekri **server.js** nèt. Mwen te konstwi yo a pati de sa
> HTML yo itilize (non chan yo, fòma repons yo). Si ou gen vrè kòd ansyen an, voye l pou m konpare.

## 1. Fichye ki modifye (chanjman minimòm)

| Fichye | Liy (nan ansyen an → nouvo a) | Sa m chanje ak POUKISA |
|---|---|---|
| `server.js` | rekri nèt | Gen wout nouvo, DB, login, sekirite. Tout ansyen wout/non chan rete (gade seksyon 3). |
| `checkout.html` | +44-47 | Chan "Kòd kupon (opsyonèl)" (`#kupon`) anvan bouton an. Fòm nan rete menm jan. |
| | 131 → 135-136 | `orderData` resevwa yon chan `coupon` (chan `customer`/`items` pa chanje). |
| | +152-167 | Apre siksè: montre ID, kòd swivi, rabè, total ak lyen "Swiv kòmand ou" (tout ak `createElement`, pa innerHTML). |
| `admin.html` | +56-62 | CSS pou nouvo estati yo + bouton CSV (anplis, pa retire anyen). |
| | 75 → 82-85 | Bouton "Telechaje CSV" bò bouton Dekonekte. |
| | 114-123 → 124-145 | **`SECRET_PASSWORD = "XXXX"` retire.** `checkLogin()` kounye a rele `POST /api/admin/login`. Modpas la pa nan kliyan an ankò. `sessionStorage 'isAdminLoggedIn'` rete menm kle a. |
| | 127 → 149-172 | `logout()` rele `/api/admin/logout`; ajoute `backToLogin()` (si sesyon ekspire), `esc()` (anpeche XSS) ak touche Enter. |
| | 141 → 183 | Si API a reponn 401 → retounen sou login. |
| | 162-178 → 204-224 | Kolòn yo escape (XSS). Bouton etap: "Mete An Preparasyon" → "Mete An Wout" → **"Make Livre" (kenbe, pa chanje)** + "Anile". Montre kòd swivi ak rabè. "K ap tann" = poko Livre/Anile; lajan total pa konte kòmand Anile. |
| | 192-198 → 238-249 | `updateStatus` jere nenpòt estati, verifye repons lan ak 401. |
| `menu.html` | +26-32 | Ti chan rechèch (priyorite #4). |
| | +112-123 | Ti script ki filtre atik yo. `addToCart` ak `marabouCart` pa touche. |
| `package.json` | +10-11 | Ajoute `better-sqlite3` ak `dotenv`. `express`, `start`, `engines` rete. |

## 2. Nouvo fichye
- `db.js` — SQLite (`./data/marabou.db`): `saveOrder, getOrders, saveReview, getReviews, saveReservation, getReservations, updateOrderStatus` (+ `getOrderById, getOrderByTrackingCode, updateReservationStatus`). Si `better-sqlite3` pa enstale (egz. Termux), li sèvi ak `node:sqlite` (Node 22+) otomatikman.
- `track.html` — paj swivi (menm header/footer, timeline ak ikòn, detay, telefòn restoran, bouton "Mete ajou", polling 30 s).
- `track.css` — style pou `/track` sèlman. **`style.css` pa touche.**
- `env.example` — kopye l kòm `.env`.
- `CHANGEMENTS.md` — fichye sa a.

## 3. Wout
**Nouvo:** `GET /track`, `GET /api/track/:code`, `POST /api/admin/login`, `POST /api/admin/logout`, `GET /api/admin/orders.csv`,
`GET /rez%C3%A8vasyon` (+ `/rezevasyon`, `/rezervasyon`) → `rezèvasyon.html`, `POST /api/rez%C3%A8vasyon` (+ `/api/rezevasyon`).
**Rete menm jan:** `/`, `/menu`, `/ambians`, `/checkout`, `/avis`, `/admin-marabou`, `POST /api/orders`, `POST /api/reservations`,
`GET|POST /api/reviews`, `GET /api/admin/orders`, `GET /api/admin/reservations`, `PATCH /api/admin/orders/:id`, `PATCH /api/admin/reservations/:id`.

Fòma repons: `POST /api/orders` → `{success, message, orderId, trackingCode, discount, total}` (success + message kenbe).
`GET /api/track/:code` → yon kòmand, menm fòma ak `/api/admin/orders` (+ `trackingCode`, `discount`...).
Rezèvasyon: repons lan gen `siksè`/`mesaj` (sa `rezèvasyon.html` li) **ak** `success`/`message`.
Admin: `PATCH` pran `{ "status": "Livre" }`; estati: `Nouvo, An Preparasyon, An Wout, Livre, Anile` (rezèvasyon: `Annatant, Konfime, Anile`).

## 4. Sa m PA touche
`style.css`, `index.html`, `ambians.html`, `avis.html`, `rezèvasyon.html` (menm fichye, menm kontni), non fichye yo, URL yo, `marabouCart`, `isAdminLoggedIn`, non chan JSON yo (`customer, non, telefon, adres, items, name, price, quantity, rating, comment`), design la.

## 5. Dis bagay ou dwe konnen (desizyon m pran)
1. **Ansyen `express.static(__dirname)` t ap ekspoze `server.js`, `.env` ak baz done a** (nenpòt moun ka telechaje yo). Mwen kenbe sèvis imaj/CSS la men m bloke fichye sansib yo.
2. **Pri yo:** pou 3 atik meni an, sèvè a itilize pri li (`MENU_PRICES` anlè server.js) — pa sa navigatè a voye. Si w chanje yon pri nan `menu.html`, chanje l la tou.
3. **Swivi pa ID** (`MAR-0001`) fasil pou devine, kidonk li montre telefòn mask ak okenn adrès/kòd. Kòd 6 karaktè a montre tout detay.
4. **Rezèvasyon:** `rezèvasyon.html` te voye sou `/api/rezèvasyon` (ki pa t egziste). Mwen ajoute wout la; dat la konpare ak lè Ayiti.
5. Login admin: cookie `HttpOnly + SameSite=Strict` (+ `Secure` an pwodiksyon), 8 è, 10 esè/15 min. Rate limit jeneral: 100 demann/15 min/IP. An pwodiksyon sèvè a refize demare ak `admin123`.
6. Avis ak non/adrès: tag HTML retire sou sèvè a; admin.html escape tou.
7. Ansyen done yo te nan memwa (pèdi chak restart) → pa gen anyen pou migre. Sèlman 2 avis de baz yo mete nan baz la.
8. `.env`: mwen pa voye youn ak modpas reyèl; kopye `env.example`.
9. Pa gen CSRF token (pa t mande); `SameSite=Strict` pwoteje admin lan.
10. Pa gen estati kliyan "ETA" ni SSE (ou te di polling sèlman).

## 6. Kijan pou teste
```bash
cp env.example .env && nano .env      # mete ADMIN_PASSWORD
npm install
npm start                             # http://localhost:3000
```
**Swivi:** 1) /menu → ajoute → /checkout → kòd `MARABOU10` → konfime → w wè ID + kòd + lyen. 2) Louvri lyen an: estati "Nouvo". 3) `/admin-marabou` → modpas → "Mete An Preparasyon" (konfime) → 4) tounen sou /track, klike "Mete ajou" (oswa tann 30 s): "An Preparasyon". Fè menm bagay ak "An Wout", "Make Livre", "Anile".
**Sekirite:** a) Louvri `/api/admin/orders` san login → 401. b) Modpas move → "Modpas la pa bon", apre 10 esè → 429. c) Gade sous admin.html: pa gen modpas. d) Voye yon avis ak non `<script>alert(1)</script>` → pa egzekite. e) `/server.js`, `/db.js`, `/.env`, `/data/marabou.db` → 404.
**Lòt:** /rezèvasyon louvri; rezève yon dat pase → refize, dat nan lavni → siksè; restart sèvè a → kòmand yo toujou la; "Telechaje CSV" louvri nan Excel; rechèch nan /menu filtre.

**Sa m verifye vre:** server.js ak db.js kouri (ak yon ti ranplasan Express pou tès, paske pakè npm pa t ka enstale isit la): kòmand, kupon, swivi, login/401, chanjman estati, CSV, avis, rezèvasyon, rate limit, fichye bloke, + tès navigatè sou /track ak admin (san erè JS). **Pa verifye:** Express reyèl la ak better-sqlite3 (fallback node:sqlite a se sa m teste) — fè `npm install && npm start` epi di m si gen yon erè.
MG_EOF_10

rmdir "$B" 2>/dev/null || true
echo "✔ 10 fichye ekri."
echo "Pwochen etap:  cp env.example .env && nano .env   (mete ADMIN_PASSWORD)  puis  npm install && npm start"
