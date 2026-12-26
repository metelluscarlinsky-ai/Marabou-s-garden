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
