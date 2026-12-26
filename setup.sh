#!/usr/bin/env bash
# Marabou's Garden v2 — kreye tout fichye yo ak cat > (pa touche foto ou yo nan public/img/)
# Itilizasyon:  bash setup.sh   (nan dosye kote w vle pwojè a)
set -e
mkdir -p marabou-garden && cd marabou-garden

mkdir -p "."
cat > '.env.example' <<'MG_EOF_1'
# ===== Marabou's Garden — konfigirasyon =====
# Kopye fichye sa a:  cp .env.example .env   epi chanje valè yo. PA JANM mete .env nan Git.

NODE_ENV=development          # development | production | test
PORT=3000
BASE_URL=http://localhost:3000   # URL piblik sit la (egz: https://marabou.example.com)
TRUST_PROXY=                  # 1 si w dèyè yon proxy (Render, Nginx...). Vid = otomatik
FORCE_HTTPS=                  # true/false (default: true an pwodiksyon)
COOKIE_SECURE=auto            # auto | true | false
CORS_ORIGINS=                 # lòt orijin ki otorize, separe ak virgil

DATABASE_PATH=./data/marabou.db

# --- Sekirite (OBLIGATWA an pwodiksyon) ---
# Jenere yon sekrè long:  node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
JWT_SECRET=
JWT_EXPIRES_HOURS=8

# --- Admin premye fwa (kreye pa npm run seed / premye demaraj) ---
ADMIN_EMAIL=admin@marabou.local
ADMIN_PASSWORD=               # omwen 12 karaktè. Chanje l tou de suit.
ADMIN_NAME=Administratè

# --- Enfòmasyon restoran ---
RESTAURANT_NAME=Marabou's Garden Bar & Grill
RESTAURANT_TAGLINE=Bon vibe, bon manje
RESTAURANT_PHONE=(509) 1234-5678
RESTAURANT_WHATSAPP=
RESTAURANT_EMAIL=kontak@marabou.local
RESTAURANT_ADDRESS=
RESTAURANT_HOURS=Chak jou: 11:00 AM – 10:00 PM
RESTAURANT_LAT=
RESTAURANT_LNG=
SOCIAL_FACEBOOK=
SOCIAL_INSTAGRAM=
SOCIAL_TIKTOK=
VLOG_YOUTUBE_ID=              # ID videyo YouTube (vid = pa montre seksyon an)

# --- Kòmand ---
DELIVERY_FEE=200
FREE_DELIVERY_THRESHOLD=3000
ETA_PREP_MIN=20
ETA_DELIVERY_MIN=25

# --- Rezèvasyon ---
TIMEZONE=America/Port-au-Prince
RESERVATION_OPEN=11:00
RESERVATION_LAST_SEATING=21:00
RESERVATION_MAX_PARTY=20
RESERVATION_MAX_DAYS_AHEAD=60
RESERVATION_MIN_LEAD_MIN=60
RESERVATION_CAPACITY=40       # kantite moun maksimòm pa kreno 30 minit

LOG_LEVEL=
LOG_TO_FILE=
MG_EOF_1
mkdir -p "."
cat > '.gitignore' <<'MG_EOF_2'
node_modules/
.env
data/
logs/
*.db
*.db-wal
*.db-shm
test-results/
playwright-report/
MG_EOF_2
mkdir -p "."
cat > 'README.md' <<'MG_EOF_3'
# Marabou's Garden Bar & Grill — Sit konplè (v2)

Sit restoran an Kreyòl Ayisyen: meni, panye, kòmand ak **swivi kòmand**, rezèvasyon, avis modere, kont kliyan, ak yon **panèl admin** sekirize. Node.js + Express + SQLite.

## 1. Enstalasyon rapid

```bash
cp .env.example .env        # epi modifye .env (gade pi ba)
npm install
npm start                   # http://localhost:3000
```

Nan `.env`, **omwen** mete:
- `JWT_SECRET` — yon sekrè long. Jenere l: `node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"`
- `ADMIN_EMAIL` ak `ADMIN_PASSWORD` (omwen 12 karaktè). Admin an kreye otomatikman premye fwa sèvè a demare.

Admin: **/admin-marabou**. Baz done a (`data/marabou.db`) kreye tèt li, migrasyon yo kouri otomatikman, epi meni an gen 3 atik de baz + kipon `MARABOU10`.

**Imaj:** kopye imaj orijinal ou yo (`produits-1.jpg`, `produits-2.jpg`, `produit-3.jpg`, `image.jpg`, `logo-marabou.jpg`) nan `public/img/`. Si yon imaj manke, sit la montre yon imaj ranplasman.

## 2. Kòmand itil

| Kòmand | Sa l fè |
|---|---|
| `npm start` | Demare sèvè a |
| `npm run dev` | Demare ak rechajman otomatik |
| `npm run migrate` | Aplike migrasyon baz done a |
| `npm run seed` | Mete done de baz (meni, kipon, admin) |
| `npm run create-user -- imèl "Modpas12345" manager "Non"` | Kreye/ajoute yon itilizatè (admin, manager, kliyan) |
| `npm run import-legacy -- ./ansyen-komand.json` | Enpòte ansyen kòmand (gade seksyon 6) |
| `npm run check` | Verifye sentaks tout fichye JS |
| `npm test` | Tès API (Vitest + supertest) |
| `npm run test:e2e` | Tès navigatè (Playwright) |

## 3. Estrikti

```
server.js            bootstrap (demare, fèmen pwòp)
app.js               konfigirasyon Express (helmet, CSRF, wout)
config.js            tout konfigirasyon (soti nan .env)
routes/              pages, menu, orders, track, reviews, reservations, auth, account, admin
middleware/          auth (JWT), csrf, rateLimit, validate (Joi), schemas, errorHandler
services/            lojik biznis (pri, kòmand, rezèvasyon, avis, stats ...)
db/                  db.js, migrate.js, seed.js, migrations/*.sql
utils/               helpers, logger (winston), sse, notify (SMS/imèl simile), render
views/               paj HTML (template senp + partials)
public/              css, js, img, manifest, service worker
scripts/             create-user, import-legacy-orders, check-syntax
tests/               tès API (Vitest) + tests/e2e (Playwright)
```

## 4. Fonksyonalite

- **Swivi kòmand (priyorite #1):** chak kòmand resevwa yon ID (`MAR-2026-0001`) ak yon kòd swivi 6 karaktè. Paj `/track` aksepte kòd la, oswa ID a + 4 dènye chif telefòn. Li montre estati (Nouvo → An Preparasyon → An Wout → Livre / Anile), timeline, detay, ETA, kontak restoran, ak mizajou an tan reyèl (SSE, ak polling si SSE pa disponib).
- **Admin:** chanje estati ak yon klik + nòt pou kliyan; dashboard Chart.js; rechèch/filtre/paginasyon; CSV ak PDF (enprime); CRUD meni; rezèvasyon + kalandriye + dat bloke; modere avis ak repons; kipon; notifikasyon nouvo kòmand (son + badge); jounal SMS/imèl simile.
- **Panye:** localStorage, kipon `MARABOU10` (10%), livrezon gratis pi wo pase 3000 HTG, 200 HTG livrezon, pickup/delivery, nòt kòmand. Sèvè a **rekalkile tout pri** a pati de baz done a (kliyan an voye sèlman id + kantite).
- **Rezèvasyon:** kapasite pa kreno, limit moun, dat bloke, pa gen dat pase, konfimasyon simile.
- **Avis:** modere anvan piblikasyon, repons, filtre pa zetwal, 10 pa paj, limit pa IP, honeypot anti-spam.
- **Kont (opsyonèl):** kliyan ka kreye kont pou wè istwa kòmand yo. Wòl: `admin`, `manager`, `kliyan`.
- **Lòt:** rechèch global, breadcrumbs, mòd fonse/klè, PWA (offline), SEO (meta, sitemap, JSON-LD), pwen aksè WCAG AA.

## 5. Sekirite

- Admin: JWT nan cookie **HttpOnly + SameSite=Strict + Secure (prod)**; modpas hash ak bcrypt. **Pa gen modpas nan kòd kliyan an.**
- Tout `/api/admin/*` mande wòl `admin` oswa `manager` (efase meni/avis ak kipon = `admin` sèlman).
- CSRF (double-submit cookie + header `X-CSRF-Token`), Helmet + CSP (pa gen script inline), CORS limite, `express-rate-limit` pa IP, validasyon Joi, netwayaj tag/karaktè kontwòl, HTML echape, kliyan pa itilize `innerHTML` ak done itilizatè.
- SQL: prepared statements sèlman. CSV: pwoteksyon kont enjeksyon fòmil.
- `.env` pou tout sekrè; erè santralize (pa gen stack trace an pwodiksyon); jounal morgan + winston (`logs/`).
- An pwodiksyon: redireksyon HTTPS (`FORCE_HTTPS`), `TRUST_PROXY=1` dèyè yon proxy. Sèvè a refize demare ak `JWT_SECRET` fèb.

## 6. Plan migrasyon

Ansyen sèvè a te kenbe done yo nan memwa, kidonk yo te pèdi a chak restart. Si w pa gen anyen pou enpòte, pa fè anyen: baz la kòmanse pwòp.
Si w te sove kòmand yo (JSON), kouri `npm run import-legacy -- ./fichye.json`. Chak kòmand resevwa yon nouvo ID + kòd swivi. Ansyen panye yo (localStorage `marabouCart`) konvèti otomatikman nan nouvo fòma a.
Redireksyon: `/rezèvasyon` → `/rezervasyon`, `/panye` → `/checkout`.

## 7. API (rezime)

Tout repons an JSON. Mutasyon (POST/PATCH/DELETE) mande header `X-CSRF-Token` (valè cookie `mg_csrf`) — front-end la fè sa otomatikman.

**Piblik**
- `GET /api/menu` · `GET /api/config` · `GET /api/search?q=` · `POST /api/quote` (kalkile total)
- `POST /api/orders` — `{name, phone, fulfillment: "delivery"|"pickup", address, notes, coupon, items:[{id, quantity}]}` → ID + kòd swivi
- `GET /api/track?code=K7M2QX` oswa `?code=MAR-2026-0001&phone=5678` · `GET /api/track/:code/stream` (SSE)
- `GET /api/reviews?stars=&sort=&page=` · `POST /api/reviews` · `POST /api/reviews/:id/replies`
- `GET /api/reservations/availability?date=` · `POST /api/reservations`
- `POST /api/auth/register` · `POST /api/auth/login` · `POST /api/auth/logout` · `GET /api/auth/me` · `GET /api/account/orders`

**Admin** (cookie JWT oswa `Authorization: Bearer`, wòl admin/manager)
- `GET /api/admin/orders` (`q, status, page, from, to`) · `GET /api/admin/orders/export.csv` · `GET|PATCH /api/admin/orders/:id` (`{status, note}`)
- `GET /api/admin/stats` · `GET /api/admin/stream` (SSE)
- `GET /api/admin/reservations` · `GET /api/admin/reservations/calendar` · `PATCH /api/admin/reservations/:id`
- `GET|POST /api/admin/blocked-dates` · `DELETE /api/admin/blocked-dates/:date`
- `GET /api/admin/reviews` · `PATCH|DELETE /api/admin/reviews/:id` · `POST /api/admin/reviews/:id/replies` · `PATCH|DELETE /api/admin/review-replies/:id`
- `GET|POST /api/admin/menu` · `PATCH|DELETE /api/admin/menu/:id`
- `GET|POST /api/admin/coupons` · `PATCH /api/admin/coupons/:code`
- `GET /api/admin/outbox` (SMS/imèl simile)

Transisyon estati ki pèmèt: `nouvo → preparasyon|anile`, `preparasyon → an_wout|livre|anile`, `an_wout → livre|anile` (pickup pa pase pa `an_wout`).

## 8. SMS / imèl

Se **simile**: mesaj yo ekri nan tab `outbox` (wè l nan admin). Pou voye vre, ranplase kò `utils/notify.js` ak yon founisè (Twilio, WhatsApp API, SMTP).

## 9. Tès ak checklist

```bash
npm run check && npm test
npx playwright install chromium && npm run test:e2e
```
GitHub Actions (`.github/workflows/ci.yml`) kouri sa yo a chak push.

Checklist manyèl:
1. [ ] `npm install && npm start` demare san erè; tout paj yo louvri (nav + footer + hamburger sou telefòn).
2. [ ] Mòd fonse/klè chanje epi sonje apre rechajman.
3. [ ] Menu → ajoute → panye → kipon `MARABOU10` → kòmand → w resevwa ID + kòd.
4. [ ] `/track` ak kòd la montre estati + ETA. Ak ID + 4 dènye chif telefòn tou.
5. [ ] Admin login (`/admin-marabou`) → louvri kòmand → "→ An Preparasyon": paj `/track` la mizajou san rechaje.
6. [ ] Nouvo kòmand rive pandan admin louvri: son + badge + toast.
7. [ ] `GET /api/admin/orders` san login → 401.
8. [ ] Rezèvasyon → admin konfime → li parèt nan jounal SMS.
9. [ ] Avis → pa vizib → admin apwouve → vizib; jwenn filtre pa zetwal.
10. [ ] Eseye `<script>` nan avis/non: li parèt kòm tèks, pa egzekite.
11. [ ] CSV egzporte louvri nan Excel; PDF via "Enprime".
12. [ ] Lighthouse mobil: aksesibilite/SEO ≥ 90.

## 10. Deplwaman

Nenpòt òt Node ≥ 18 (Render, Railway, VPS). Mete `NODE_ENV=production`, `BASE_URL=https://…`, `JWT_SECRET`, `ADMIN_PASSWORD`. Mete `data/` sou yon disk pèsistan epi fè kopi regilye `data/marabou.db`.

## 11. Sa ki verifye ak sa ki pa

Nan anviwònman kote kòd la te ekri a, rezo a te fèmen: **pa t gen posibilite pou enstale pakè npm**. Kidonk:
- Verifye: sentaks tout fichye, lojik sèvis yo (55 tès sou SQL reyèl), ak front-end la nan yon vrè navigatè (mobil + desktop, klè + fonse, san erè JS) kont yon sèvè tès ki itilize menm sèvis yo.
- **Poko egzekite:** kouch Express reyèl la (wout, middleware, Joi, Helmet/CSP, CSRF, rate limit), pakèt Vitest la, ak spec Playwright yo. Yo ekri, men premye `npm install && npm test && npm run test:e2e` ou a ka montre ti ajisteman. Si yon bagay echwe, voye m mesaj erè a.
MG_EOF_3
mkdir -p "."
cat > 'app.js' <<'MG_EOF_4'
'use strict';
const path = require('path');
const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const morgan = require('morgan');
const cookieParser = require('cookie-parser');

const defaultConfig = require('./config');
const { createLogger } = require('./utils/logger');
const { createRenderer } = require('./utils/render');
const { buildServices } = require('./services');
const createAuth = require('./middleware/auth');
const createCsrf = require('./middleware/csrf');
const createLimiters = require('./middleware/rateLimit');
const buildSchemas = require('./middleware/schemas');
const { validate } = require('./middleware/validate');
const { createNotFound, createErrorHandler } = require('./middleware/errorHandler');

const pagesRoutes = require('./routes/pages');
const menuRoutes = require('./routes/menu');
const ordersRoutes = require('./routes/orders');
const trackRoutes = require('./routes/track');
const reviewsRoutes = require('./routes/reviews');
const reservationsRoutes = require('./routes/reservations');
const authRoutes = require('./routes/auth');
const accountRoutes = require('./routes/account');
const adminRoutes = require('./routes/admin');

const PUBLIC_DIR = path.join(__dirname, 'public'); // SÈL dosye ki ekspoze piblikman (pa janm __dirname!)

/** Redireksyon HTTP -> HTTPS an pwodiksyon (dèyè pwoksi tankou Render, grasa trust proxy). */
function httpsRedirect(req, res, next) {
  if (req.secure || req.headers['x-forwarded-proto'] === 'https') return next();
  if (['localhost', '127.0.0.1', '::1'].includes(req.hostname)) return next();
  return res.redirect(301, `https://${req.headers.host}${req.originalUrl}`);
}

/**
 * Fabrike aplikasyon Express la. `db` ka se yon baz done ki nan memwa pou tès yo.
 * Retounen app la; sèvis yo disponib nan app.locals.services.
 */
function createApp({ db, config = defaultConfig, logger = createLogger(config) }) {
  const services = buildServices({ db, config, logger });
  const auth = createAuth({ config, services });
  const csrf = createCsrf(config);
  const limiters = createLimiters(config);
  const schemas = buildSchemas(config);
  const renderer = createRenderer(config);
  const ctx = { db, config, logger, services, auth, csrf, limiters, schemas, validate, renderer };

  const app = express();
  app.locals.services = services;
  app.disable('x-powered-by');
  if (config.trustProxy) app.set('trust proxy', config.trustProxy);

  app.get('/health', (_req, res) => res.json({ status: 'ok' })); // avan redireksyon HTTPS (kontwòl sante)
  if (config.forceHttps) app.use(httpsRedirect);

  // ---- Header sekirite (Helmet + CSP). Script yo sèlman soti nan sit nou an (ak Chart.js sou jsDelivr). ----
  app.use(
    helmet({
      contentSecurityPolicy: {
        useDefaults: true,
        directives: {
          'default-src': ["'self'"],
          'script-src': ["'self'", 'https://cdn.jsdelivr.net'],
          'style-src': ["'self'", "'unsafe-inline'", 'https://fonts.googleapis.com'],
          'font-src': ["'self'", 'https://fonts.gstatic.com', 'data:'],
          'img-src': ["'self'", 'data:', 'https:'],
          'connect-src': ["'self'"],
          'frame-src': ['https://www.openstreetmap.org', 'https://www.youtube-nocookie.com'],
          'worker-src': ["'self'"],
          'manifest-src': ["'self'"],
          'object-src': ["'none'"],
          'base-uri': ["'self'"],
          'form-action': ["'self'"],
          'frame-ancestors': ["'self'"],
          ...(config.isProd ? {} : { 'upgrade-insecure-requests': null }),
        },
      },
      crossOriginEmbedderPolicy: false,
    })
  );

  app.use(
    morgan(config.isProd ? 'combined' : 'dev', {
      stream: { write: (m) => logger.info(m.trim()) },
      skip: (req) => /^\/(css|js|img|sw\.js|manifest|favicon)/.test(req.path),
    })
  );

  app.use(cookieParser());
  app.use(express.json({ limit: '50kb' }));

  app.use(
    express.static(PUBLIC_DIR, {
      index: false,
      maxAge: config.isProd ? '1d' : 0,
      setHeaders: (res, file) => {
        if (file.endsWith('sw.js')) res.setHeader('Cache-Control', 'no-cache');
      },
    })
  );

  app.use(pagesRoutes(ctx));

  // ---- API ----
  app.use(
    '/api',
    cors({
      origin: (origin, cb) => cb(null, !origin || [config.baseUrl, ...config.corsOrigins].includes(origin)),
      credentials: true,
    })
  );
  app.use('/api', limiters.api, auth.authenticate);
  app.get('/api/csrf', csrf.route);
  app.use('/api', csrf.protect);

  app.use('/api', menuRoutes(ctx));
  app.use('/api/orders', ordersRoutes(ctx));
  app.use('/api/track', trackRoutes(ctx));
  app.use('/api/reviews', reviewsRoutes(ctx));
  app.use('/api/reservations', reservationsRoutes(ctx));
  app.use('/api/auth', authRoutes(ctx));
  app.use('/api/account', accountRoutes(ctx));
  app.use('/api/admin', adminRoutes(ctx));

  app.use(createNotFound(renderer));
  app.use(createErrorHandler({ logger, config }));
  return app;
}

module.exports = { createApp };
MG_EOF_4
mkdir -p "."
cat > 'config.js' <<'MG_EOF_5'
'use strict';
/**
 * Konfigirasyon santral. Tout sekrè ak paramèt yo soti nan varyab anviwònman (.env).
 * Pa gen okenn sekrè ki ekri nan kòd la.
 */
require('dotenv').config();
const crypto = require('crypto');
const path = require('path');

const env = process.env;
const nodeEnv = env.NODE_ENV || 'development';
const isProd = nodeEnv === 'production';
const isTest = nodeEnv === 'test';

const int = (v, d) => {
  const n = Number.parseInt(v, 10);
  return Number.isFinite(n) ? n : d;
};
const str = (v, d) => (v === undefined || v === '' ? d : String(v));
const bool = (v, d) =>
  v === undefined || v === '' ? d : ['1', 'true', 'yes', 'on'].includes(String(v).toLowerCase());
const list = (v) =>
  String(v || '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);

// JWT_SECRET: obligatwa an pwodiksyon. An devlopman nou jenere yon sekrè tanporè.
let jwtSecret = env.JWT_SECRET || '';
let jwtTemporary = false;
if (jwtSecret.length < 32) {
  if (isProd) {
    throw new Error('JWT_SECRET manke oswa twò kout (omwen 32 karaktè). Mete l nan varyab anviwònman yo.');
  }
  jwtSecret = crypto.randomBytes(48).toString('hex');
  jwtTemporary = true;
}

const baseUrl = str(env.BASE_URL, `http://localhost:${int(env.PORT, 3000)}`).replace(/\/+$/, '');
const lat = Number.parseFloat(env.RESTAURANT_LAT);
const lng = Number.parseFloat(env.RESTAURANT_LNG);

const hourly = (prod, dev) => (isTest ? 100000 : isProd ? prod : dev);

const config = {
  nodeEnv,
  isProd,
  isTest,
  port: int(env.PORT, 3000),
  baseUrl,
  trustProxy: env.TRUST_PROXY !== undefined && env.TRUST_PROXY !== '' ? int(env.TRUST_PROXY, 1) : isProd ? 1 : 0,
  forceHttps: bool(env.FORCE_HTTPS, isProd),
  cookieSecure: str(env.COOKIE_SECURE, 'auto') === 'auto' ? isProd : bool(env.COOKIE_SECURE, isProd),
  corsOrigins: list(env.CORS_ORIGINS),
  databasePath: isTest ? ':memory:' : path.resolve(str(env.DATABASE_PATH, path.join(__dirname, 'data', 'marabou.db'))),
  bcryptRounds: isTest ? 4 : 12,

  jwt: {
    secret: jwtSecret,
    temporary: jwtTemporary,
    expiresHours: int(env.JWT_EXPIRES_HOURS, 8),
    cookieName: 'mg_token',
    csrfCookieName: 'mg_csrf',
  },

  admin: {
    email: str(env.ADMIN_EMAIL, 'admin@marabou.local').toLowerCase(),
    password: str(env.ADMIN_PASSWORD, ''),
    name: str(env.ADMIN_NAME, 'Administratè'),
  },

  restaurant: {
    name: str(env.RESTAURANT_NAME, "Marabou's Garden Bar & Grill"),
    shortName: "Marabou's Garden",
    tagline: str(env.RESTAURANT_TAGLINE, 'Bon vibe, bon manje'),
    phone: str(env.RESTAURANT_PHONE, '(509) 1234-5678'),
    whatsapp: str(env.RESTAURANT_WHATSAPP, ''),
    email: str(env.RESTAURANT_EMAIL, 'kontak@marabou.local'),
    address: str(env.RESTAURANT_ADDRESS, 'Adrès restoran an (modifye RESTAURANT_ADDRESS)'),
    hoursText: str(env.RESTAURANT_HOURS, 'Chak jou: 11:00 AM – 10:00 PM'),
    lat: Number.isFinite(lat) ? lat : 18.5944,
    lng: Number.isFinite(lng) ? lng : -72.3074,
    facebook: str(env.SOCIAL_FACEBOOK, ''),
    instagram: str(env.SOCIAL_INSTAGRAM, ''),
    tiktok: str(env.SOCIAL_TIKTOK, ''),
    vlogYoutubeId: str(env.VLOG_YOUTUBE_ID, ''),
  },

  ordering: {
    currency: 'HTG',
    deliveryFee: int(env.DELIVERY_FEE, 200),
    freeDeliveryThreshold: int(env.FREE_DELIVERY_THRESHOLD, 3000),
    etaPrepMin: int(env.ETA_PREP_MIN, 20),
    etaDeliveryMin: int(env.ETA_DELIVERY_MIN, 25),
    maxItemQty: 20,
    maxItemsPerOrder: 30,
  },

  reservations: {
    timezone: str(env.TIMEZONE, 'America/Port-au-Prince'),
    open: str(env.RESERVATION_OPEN, '11:00'),
    lastSeating: str(env.RESERVATION_LAST_SEATING, '21:00'),
    maxParty: int(env.RESERVATION_MAX_PARTY, 20),
    maxDaysAhead: int(env.RESERVATION_MAX_DAYS_AHEAD, 60),
    minLeadMinutes: int(env.RESERVATION_MIN_LEAD_MIN, 60),
    capacityPerSlot: int(env.RESERVATION_CAPACITY, 40),
    slotMinutes: 30,
    diningMinutes: 90,
  },

  rateLimit: {
    api: { windowMs: 15 * 60 * 1000, max: hourly(400, 2000) },
    login: { windowMs: 15 * 60 * 1000, max: hourly(10, 50) },
    orders: { windowMs: 60 * 60 * 1000, max: hourly(10, 100) },
    reviews: { windowMs: 60 * 60 * 1000, max: hourly(5, 50) },
    reservations: { windowMs: 60 * 60 * 1000, max: hourly(10, 100) },
    track: { windowMs: 15 * 60 * 1000, max: hourly(60, 500) },
  },

  logging: {
    level: str(env.LOG_LEVEL, isProd ? 'info' : 'debug'),
    toFile: bool(env.LOG_TO_FILE, !isTest),
  },
};

module.exports = config;
MG_EOF_5
mkdir -p "."
cat > 'package.json' <<'MG_EOF_6'
{
  "name": "marabou-garden",
  "version": "2.0.0",
  "private": true,
  "description": "Sit ofisyèl Marabou's Garden Bar & Grill — kòmand, swivi kòmand, rezèvasyon, avis ak panèl admin.",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "node --watch server.js",
    "migrate": "node db/migrate.js",
    "seed": "node db/seed.js",
    "create-user": "node scripts/create-user.js",
    "import-legacy": "node scripts/import-legacy-orders.js",
    "check": "node scripts/check-syntax.js",
    "test": "vitest run",
    "test:e2e": "playwright test"
  },
  "dependencies": {
    "bcryptjs": "^2.4.3",
    "better-sqlite3": "^12.0.0",
    "cookie-parser": "^1.4.7",
    "cors": "^2.8.5",
    "dotenv": "^16.4.7",
    "express": "^4.21.2",
    "express-rate-limit": "^7.5.0",
    "helmet": "^8.0.0",
    "joi": "^17.13.3",
    "jsonwebtoken": "^9.0.2",
    "morgan": "^1.10.0",
    "winston": "^3.17.0"
  },
  "devDependencies": {
    "@playwright/test": "^1.50.0",
    "supertest": "^7.0.0",
    "vitest": "^3.0.0"
  },
  "engines": {
    "node": ">=18.0.0"
  }
}
MG_EOF_6
mkdir -p "."
cat > 'playwright.config.js' <<'MG_EOF_7'
'use strict';
const os = require('os');
const path = require('path');
const { defineConfig, devices } = require('@playwright/test');

const PORT = 4100;
const DB = path.join(os.tmpdir(), `marabou-e2e-${Date.now()}.db`);

// `npm run test:e2e` demare sèvè a tout bon (baz done tanporè), epi kouri tès navigatè yo.
module.exports = defineConfig({
  testDir: './tests/e2e',
  timeout: 45000,
  retries: process.env.CI ? 1 : 0,
  workers: 1, // yon sèl baz done pataje: tès yo kouri youn apre lòt
  reporter: process.env.CI ? [['list'], ['html', { open: 'never' }]] : 'list',
  use: { baseURL: `http://localhost:${PORT}`, trace: 'retain-on-failure', serviceWorkers: 'block' },
  projects: [
    { name: 'desktop', use: { ...devices['Desktop Chrome'] } },
    { name: 'mobile', use: { ...devices['Pixel 7'] }, grep: /smoke/ },
  ],
  webServer: {
    command: 'node server.js',
    url: `http://localhost:${PORT}/health`,
    timeout: 30000,
    reuseExistingServer: false,
    env: {
      NODE_ENV: 'development',
      PORT: String(PORT),
      BASE_URL: `http://localhost:${PORT}`,
      DATABASE_PATH: DB,
      JWT_SECRET: 'e2e-secret-e2e-secret-e2e-secret-e2e-secret',
      ADMIN_EMAIL: 'admin@e2e.local',
      ADMIN_PASSWORD: 'E2eAdminPass123',
      LOG_TO_FILE: 'false',
      LOG_LEVEL: 'warn',
    },
  },
});
MG_EOF_7
mkdir -p "."
cat > 'server.js' <<'MG_EOF_8'
'use strict';
/**
 * Bootstrap sèvè a: konfig -> baz done -> migrasyon -> done pa defo -> Express -> koute.
 * Tout lojik la nan app.js (pou tès yo ka itilize l san louvri yon pò).
 */
const config = require('./config');
const { createLogger } = require('./utils/logger');
const { openDatabase, runMigrations } = require('./db/db');
const { seedDefaults } = require('./db/seed');
const { createApp } = require('./app');

const logger = createLogger(config);

const db = openDatabase(config.databasePath);
const applied = runMigrations(db);
if (applied.length) logger.info(`Migrasyon aplike: ${applied.join(', ')}`);
seedDefaults(db, config, logger, { includeContent: applied.includes('001_init.sql') });

if (config.jwt.temporary) {
  logger.warn('JWT_SECRET pa defini: yon sekrè tanporè ap itilize (sesyon yo pèdi lè sèvè a restart). Defini JWT_SECRET nan .env.');
}

const app = createApp({ db, config, logger });
const server = app.listen(config.port, '0.0.0.0', () => {
  logger.info(`Sèvè ap kouri sou pò ${config.port} (${config.nodeEnv}) — ${config.baseUrl}`);
});

function shutdown(signal) {
  logger.info(`${signal} resevwa, n ap fèmen sèvè a...`);
  server.close(() => {
    db.close();
    process.exit(0);
  });
  setTimeout(() => process.exit(1), 10000).unref();
}
process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));
process.on('unhandledRejection', (err) => logger.error(`unhandledRejection: ${err && err.stack ? err.stack : err}`));
MG_EOF_8
mkdir -p "."
cat > 'vitest.config.mjs' <<'MG_EOF_9'
import { defineConfig } from 'vitest/config';

// Tès API yo itilize yon baz done nan memwa (config.js: NODE_ENV=test -> ':memory:'). Pa gen anyen ki ekri sou disk.
export default defineConfig({
  test: {
    include: ['tests/**/*.test.mjs'],
    exclude: ['tests/e2e/**', 'node_modules/**'],
    environment: 'node',
    pool: 'forks',
    testTimeout: 15000,
    env: {
      NODE_ENV: 'test',
      JWT_SECRET: 'test-secret-test-secret-test-secret-123456',
      ADMIN_EMAIL: 'admin@test.local',
      ADMIN_PASSWORD: 'AdminPass12345',
      BASE_URL: 'http://localhost:3000',
    },
  },
});
MG_EOF_9
mkdir -p ".github/workflows"
cat > '.github/workflows/ci.yml' <<'MG_EOF_10'
name: CI
on:
  push:
    branches: [main]
  pull_request:
jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        node: [20, 22]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node }}
          cache: npm
      - run: npm install
      - run: npm run check
      - run: npm test
      - run: npx playwright install --with-deps chromium
      - run: npm run test:e2e
      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: playwright-report
          path: |
            playwright-report
            test-results
MG_EOF_10
mkdir -p "db"
cat > 'db/db.js' <<'MG_EOF_11'
'use strict';
const fs = require('fs');
const path = require('path');
const Database = require('better-sqlite3');

/** Louvri baz done a (SQLite). Toujou ak foreign keys + WAL (pi bon pou lekti ak ekriti an menm tan). */
function openDatabase(file) {
  if (file !== ':memory:') fs.mkdirSync(path.dirname(file), { recursive: true });
  const db = new Database(file);
  db.pragma('journal_mode = WAL');
  db.pragma('foreign_keys = ON');
  db.pragma('busy_timeout = 5000');
  return db;
}

/**
 * Egzekite migrasyon yo (db/migrations/*.sql) nan lòd alfabetik. Chak migrasyon pase yon sèl fwa;
 * non li anrejistre nan tab schema_migrations. Retounen lis migrasyon ki tou fèk aplike.
 */
function runMigrations(db) {
  db.exec(`CREATE TABLE IF NOT EXISTS schema_migrations (name TEXT PRIMARY KEY, applied_at TEXT NOT NULL)`);
  const dir = path.join(__dirname, 'migrations');
  const files = fs.readdirSync(dir).filter((f) => f.endsWith('.sql')).sort();
  const applied = new Set(db.prepare('SELECT name FROM schema_migrations').all().map((r) => r.name));
  const mark = db.prepare('INSERT INTO schema_migrations (name, applied_at) VALUES (?, ?)');
  const apply = db.transaction((name, sql) => {
    db.exec(sql);
    mark.run(name, new Date().toISOString());
  });
  const done = [];
  for (const f of files) {
    if (applied.has(f)) continue;
    apply(f, fs.readFileSync(path.join(dir, f), 'utf8'));
    done.push(f);
  }
  return done;
}

module.exports = { openDatabase, runMigrations };
MG_EOF_11
mkdir -p "db"
cat > 'db/migrate.js' <<'MG_EOF_12'
'use strict';
/** `npm run migrate` — kreye/mete ajou tab yo nan baz done a. */
const config = require('../config');
const { openDatabase, runMigrations } = require('./db');

if (require.main === module) {
  const db = openDatabase(config.databasePath);
  const done = runMigrations(db);
  console.log(done.length ? `Migrasyon aplike: ${done.join(', ')}` : 'Baz done a deja ajou. Anyen pou fè.');
  console.log(`Baz done: ${config.databasePath}`);
  db.close();
}

module.exports = { runMigrations };
MG_EOF_12
mkdir -p "db"
cat > 'db/seed.js' <<'MG_EOF_13'
'use strict';
/**
 * Done inisyal (idempotan — ou ka kouri l plizyè fwa san danje):
 *  - 3 atik meni ki te deja sou sit la (modifye pri/imaj yo nan panèl admin lan)
 *  - kupon MARABOU10 (10% rabè)
 *  - kont admin (ADMIN_EMAIL / ADMIN_PASSWORD nan .env)
 */
const crypto = require('crypto');
const bcrypt = require('bcryptjs');

const DEFAULT_MENU = [
  { name: 'Marabou Burger', description: 'Yon burger fonse, ak fwomaj fonn ak sòs sekrè lakay nou.', price: 1500, image_url: '/img/produits-1.jpg', category: 'Burger', sort_order: 1 },
  { name: 'Garden Special', description: 'Vini dekouvri gou inik sa a ak frit alawonnfrit.', price: 1200, image_url: '/img/produits-2.jpg', category: 'Espesyalite', sort_order: 2 },
  { name: 'Kombò Grill', description: 'Burger, frit, ak yon bwason fre pou konplete repa w.', price: 1800, image_url: '/img/produit-3.jpg', category: 'Kombò', sort_order: 3 },
];

function seedMenu(db) {
  const count = db.prepare('SELECT COUNT(*) AS n FROM menu_items').get().n;
  if (count > 0) return 0;
  const ins = db.prepare(
    `INSERT INTO menu_items (name, description, price, image_url, category, available, sort_order, created_at)
     VALUES (@name, @description, @price, @image_url, @category, 1, @sort_order, @created_at)`
  );
  const now = new Date().toISOString();
  db.transaction(() => DEFAULT_MENU.forEach((m) => ins.run({ ...m, created_at: now })))();
  return DEFAULT_MENU.length;
}

function seedCoupon(db) {
  const exists = db.prepare("SELECT 1 FROM coupons WHERE code = 'MARABOU10'").get();
  if (exists) return false;
  db.prepare("INSERT INTO coupons (code, percent, min_subtotal, active) VALUES ('MARABOU10', 10, 0, 1)").run();
  return true;
}

/** Kreye admin lan si poko genyen. An pwodiksyon ADMIN_PASSWORD obligatwa (nou pa jenere modpas an kachèt). */
function ensureAdmin(db, config, logger = console) {
  const has = db.prepare("SELECT 1 FROM users WHERE role = 'admin' LIMIT 1").get();
  if (has) return null;

  let password = config.admin.password;
  let generated = false;
  if (!password) {
    if (config.isProd) {
      logger.warn('ADMIN_PASSWORD pa defini: kont admin lan PA kreye. Mete ADMIN_PASSWORD (omwen 10 karaktè) epi restart.');
      return null;
    }
    password = crypto.randomBytes(9).toString('base64url');
    generated = true;
  }
  if (password.length < 10 && config.isProd) {
    logger.warn('ADMIN_PASSWORD twò kout (omwen 10 karaktè). Kont admin lan pa kreye.');
    return null;
  }

  const hash = bcrypt.hashSync(password, config.bcryptRounds);
  db.prepare(
    "INSERT INTO users (email, name, password_hash, role, created_at) VALUES (?, ?, ?, 'admin', ?)"
  ).run(config.admin.email, config.admin.name, hash, new Date().toISOString());
  logger.info(`Kont admin kreye: ${config.admin.email}`);
  if (generated) logger.warn(`Modpas tanporè admin (sèlman yon fwa, chanje l): ${password}`);
  return { email: config.admin.email, generated };
}

/**
 * includeContent=true  -> ajoute meni/kupon pa defo (premye demaraj, oswa `npm run seed`)
 * includeContent=false -> sèlman verifye kont admin lan (pa re-kreye atik ou te efase)
 */
function seedDefaults(db, config, logger = console, { includeContent = true } = {}) {
  const menu = includeContent ? seedMenu(db) : 0;
  const coupon = includeContent ? seedCoupon(db) : false;
  const admin = ensureAdmin(db, config, logger);
  return { menu, coupon, admin };
}

if (require.main === module) {
  const config = require('../config');
  const { openDatabase, runMigrations } = require('./db');
  const db = openDatabase(config.databasePath);
  runMigrations(db);
  console.log('Seed:', seedDefaults(db, config));
  db.close();
}

module.exports = { seedDefaults, ensureAdmin, seedMenu, seedCoupon, DEFAULT_MENU };
MG_EOF_13
mkdir -p "db/migrations"
cat > 'db/migrations/001_init.sql' <<'MG_EOF_14'
-- Schema inisyal Marabou's Garden (SQLite).
-- Tout dat yo se tèks ISO 8601 UTC (egzanp 2026-12-15T21:57:00.000Z),
-- eksepte reservations.datetime ki se lè mi restoran an ("YYYY-MM-DDTHH:MM").

CREATE TABLE users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  email         TEXT NOT NULL UNIQUE COLLATE NOCASE,
  name          TEXT NOT NULL DEFAULT '',
  phone         TEXT,
  password_hash TEXT NOT NULL,
  role          TEXT NOT NULL DEFAULT 'kliyan' CHECK (role IN ('admin', 'manager', 'kliyan')),
  created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE menu_items (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  price       INTEGER NOT NULL CHECK (price >= 0),
  image_url   TEXT NOT NULL DEFAULT '',
  category    TEXT NOT NULL DEFAULT 'Lòt',
  available   INTEGER NOT NULL DEFAULT 1 CHECK (available IN (0, 1)),
  sort_order  INTEGER NOT NULL DEFAULT 0,
  created_at  TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE coupons (
  code         TEXT PRIMARY KEY COLLATE NOCASE,
  percent      INTEGER NOT NULL CHECK (percent BETWEEN 1 AND 100),
  min_subtotal INTEGER NOT NULL DEFAULT 0,
  active       INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  expires_at   TEXT,
  max_uses     INTEGER,
  uses         INTEGER NOT NULL DEFAULT 0,
  created_at   TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE orders (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  order_code    TEXT NOT NULL UNIQUE,
  tracking_code TEXT NOT NULL UNIQUE,
  user_id       INTEGER REFERENCES users(id) ON DELETE SET NULL,
  customer_name TEXT NOT NULL,
  phone         TEXT NOT NULL,
  address       TEXT NOT NULL DEFAULT '',
  fulfillment   TEXT NOT NULL DEFAULT 'delivery' CHECK (fulfillment IN ('delivery', 'pickup')),
  subtotal      INTEGER NOT NULL,
  discount      INTEGER NOT NULL DEFAULT 0,
  delivery_fee  INTEGER NOT NULL DEFAULT 0,
  coupon_code   TEXT,
  total         INTEGER NOT NULL,
  status        TEXT NOT NULL DEFAULT 'nouvo'
                CHECK (status IN ('nouvo', 'preparasyon', 'an_wout', 'livre', 'anile')),
  notes         TEXT NOT NULL DEFAULT '',
  eta_at        TEXT,
  created_at    TEXT NOT NULL,
  updated_at    TEXT NOT NULL
);
CREATE INDEX idx_orders_status     ON orders(status);
CREATE INDEX idx_orders_created_at ON orders(created_at);
CREATE INDEX idx_orders_user       ON orders(user_id);

CREATE TABLE order_items (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id     INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id INTEGER,
  name         TEXT NOT NULL,
  price        INTEGER NOT NULL,
  quantity     INTEGER NOT NULL CHECK (quantity > 0)
);
CREATE INDEX idx_order_items_order ON order_items(order_id);

-- Istorik estati (timeline kliyan an wè nan /track)
CREATE TABLE order_events (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id   INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  status     TEXT NOT NULL,
  message    TEXT NOT NULL,
  note       TEXT,
  created_at TEXT NOT NULL
);
CREATE INDEX idx_order_events_order ON order_events(order_id);

CREATE TABLE reservations (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  name       TEXT NOT NULL,
  phone      TEXT NOT NULL,
  datetime   TEXT NOT NULL,
  party_size INTEGER NOT NULL CHECK (party_size > 0),
  notes      TEXT NOT NULL DEFAULT '',
  status     TEXT NOT NULL DEFAULT 'annatant' CHECK (status IN ('annatant', 'konfime', 'anile')),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
CREATE INDEX idx_reservations_datetime ON reservations(datetime);

CREATE TABLE blocked_dates (
  date       TEXT PRIMARY KEY,
  reason     TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL
);

CREATE TABLE reviews (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  name       TEXT NOT NULL,
  rating     INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment    TEXT NOT NULL,
  approved   INTEGER NOT NULL DEFAULT 0 CHECK (approved IN (0, 1)),
  created_at TEXT NOT NULL
);
CREATE INDEX idx_reviews_approved ON reviews(approved, created_at);

CREATE TABLE review_replies (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  review_id  INTEGER NOT NULL REFERENCES reviews(id) ON DELETE CASCADE,
  name       TEXT NOT NULL,
  comment    TEXT NOT NULL,
  is_staff   INTEGER NOT NULL DEFAULT 0 CHECK (is_staff IN (0, 1)),
  approved   INTEGER NOT NULL DEFAULT 0 CHECK (approved IN (0, 1)),
  created_at TEXT NOT NULL
);
CREATE INDEX idx_review_replies_review ON review_replies(review_id);

-- Mesaj "SMS/imèl" simile (gade utils/notify.js)
CREATE TABLE outbox (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  channel    TEXT NOT NULL,
  recipient  TEXT NOT NULL,
  subject    TEXT NOT NULL DEFAULT '',
  message    TEXT NOT NULL,
  created_at TEXT NOT NULL
);
MG_EOF_14
mkdir -p "middleware"
cat > 'middleware/auth.js' <<'MG_EOF_15'
'use strict';
const jwt = require('jsonwebtoken');
const { HttpError } = require('../utils/helpers');

/**
 * Otantifikasyon JWT. Token an ap viv nan yon cookie HTTP-only (JavaScript pa ka li l),
 * SameSite=Strict (+ Secure an pwodiksyon). Wòl itilizatè a toujou li nan baz done a,
 * kidonk si yon moun pèdi dwa li, sa pran efè imedyatman.
 */
module.exports = function createAuth({ config, services }) {
  const { cookieName, secret, expiresHours } = config.jwt;
  const cookieOpts = { httpOnly: true, secure: config.cookieSecure, sameSite: 'strict', path: '/' };

  const sign = (user) =>
    jwt.sign({ sub: String(user.id), role: user.role }, secret, {
      expiresIn: `${expiresHours}h`,
      issuer: 'marabou-garden',
      algorithm: 'HS256',
    });

  const setCookie = (res, user) => res.cookie(cookieName, sign(user), { ...cookieOpts, maxAge: expiresHours * 3600 * 1000 });
  const clearCookie = (res) => res.clearCookie(cookieName, cookieOpts);

  function readToken(req) {
    if (req.cookies && req.cookies[cookieName]) return req.cookies[cookieName];
    const h = req.headers.authorization || '';
    return h.startsWith('Bearer ') ? h.slice(7).trim() : null;
  }

  /** Opsyonèl: ranpli req.user si token an valid, sinon req.user = null. */
  function authenticate(req, _res, next) {
    req.user = null;
    const token = readToken(req);
    if (token) {
      try {
        const payload = jwt.verify(token, secret, { issuer: 'marabou-garden', algorithms: ['HS256'] });
        const user = services.auth.getById(Number(payload.sub));
        if (user) req.user = services.auth.publicUser(user);
      } catch (_) {
        // token ekspire oswa fo: nou trete l kòm "pa konekte"
      }
    }
    next();
  }

  const requireAuth = (req, _res, next) => (req.user ? next() : next(new HttpError(401, 'Ou dwe konekte.')));

  const requireRole = (...roles) => (req, _res, next) => {
    if (!req.user) return next(new HttpError(401, 'Ou dwe konekte.'));
    if (!roles.includes(req.user.role)) return next(new HttpError(403, 'Ou pa gen dwa pou fè aksyon sa a.'));
    return next();
  };

  return { sign, setCookie, clearCookie, authenticate, requireAuth, requireRole };
};
MG_EOF_15
mkdir -p "middleware"
cat > 'middleware/csrf.js' <<'MG_EOF_16'
'use strict';
const crypto = require('crypto');
const { HttpError } = require('../utils/helpers');

/**
 * Pwoteksyon CSRF "double-submit cookie":
 *  1. GET /api/csrf bay yon jeton nan cookie mg_csrf (li pa HTTP-only pou JS ka li l)
 *  2. Chak demann POST/PATCH/PUT/DELETE dwe voye menm jeton an nan header X-CSRF-Token
 * Yon sit etranje pa ka li cookie nou an, kidonk li pa ka fòje header la.
 * (Anplis, cookie otantifikasyon an se SameSite=Strict.)
 */
module.exports = function createCsrf(config) {
  const name = config.jwt.csrfCookieName;
  const opts = { httpOnly: false, secure: config.cookieSecure, sameSite: 'strict', path: '/' };
  const SAFE = new Set(['GET', 'HEAD', 'OPTIONS']);

  function issue(req, res) {
    let token = req.cookies && req.cookies[name];
    if (!token || !/^[a-f0-9]{64}$/.test(token)) {
      token = crypto.randomBytes(32).toString('hex');
      res.cookie(name, token, opts);
    }
    return token;
  }

  function protect(req, _res, next) {
    if (SAFE.has(req.method)) return next();
    if (req.headers.authorization) return next(); // Bearer token: pa vilnerab a CSRF
    const cookie = req.cookies && req.cookies[name];
    const header = req.get('x-csrf-token');
    if (
      cookie &&
      header &&
      cookie.length === header.length &&
      crypto.timingSafeEqual(Buffer.from(cookie), Buffer.from(header))
    ) {
      return next();
    }
    return next(new HttpError(403, 'Jeton sekirite (CSRF) manke oswa pa valid. Rechaje paj la epi eseye ankò.'));
  }

  const route = (req, res) => res.json({ success: true, csrfToken: issue(req, res) });

  return { issue, protect, route };
};
MG_EOF_16
mkdir -p "middleware"
cat > 'middleware/errorHandler.js' <<'MG_EOF_17'
'use strict';

/** 404: JSON pou /api, paj 404 bèl pou rès la. */
function createNotFound(renderer) {
  return (req, res) => {
    if (req.path.startsWith('/api/')) {
      return res.status(404).json({ success: false, message: 'Wout sa a pa egziste.' });
    }
    res.status(404).type('html').send(renderer.render('404'));
    return undefined;
  };
}

/**
 * Jesyonè erè santralize. Pa janm voye stack trace bay kliyan an (sèlman nan log yo).
 * Erè 4xx nou voye nou-menm (HttpError) gen yon mesaj ki san danje pou montre.
 */
function createErrorHandler({ logger, config }) {
  // eslint-disable-next-line no-unused-vars
  return (err, req, res, _next) => {
    let status = err.status || err.statusCode || 500;
    let message;
    let errors;

    if (err.type === 'entity.parse.failed') {
      status = 400;
      message = 'JSON la pa valid.';
    } else if (err.type === 'entity.too.large') {
      status = 413;
      message = 'Demann lan twò gwo.';
    } else if (err.expose && status < 500) {
      message = err.message;
      errors = Array.isArray(err.details) ? err.details : undefined;
    } else if (status >= 400 && status < 500) {
      message = 'Demann lan pa valid.';
    } else {
      status = 500;
      message = 'Gen yon erè sou sèvè a. Eseye ankò nan yon ti moman.';
    }

    if (status >= 500) {
      logger.error(`${req.method} ${req.originalUrl} -> ${status}: ${err.message}`, { stack: err.stack });
    } else {
      logger.debug(`${req.method} ${req.originalUrl} -> ${status}: ${message}`);
    }

    if (res.headersSent) return res.end();
    const body = { success: false, message };
    if (errors) body.errors = errors;
    if (err.details && err.details.needsPhone) body.needsPhone = true;
    if (!config.isProd && status >= 500) body.debug = err.message; // sèlman an devlopman, san stack
    return res.status(status).json(body);
  };
}

module.exports = { createNotFound, createErrorHandler };
MG_EOF_17
mkdir -p "middleware"
cat > 'middleware/rateLimit.js' <<'MG_EOF_18'
'use strict';
const rateLimit = require('express-rate-limit');

/** Limit pa IP. Valè yo nan config.js (rateLimit). Tout reponn an JSON ak yon mesaj kreyòl. */
module.exports = function createLimiters(config) {
  const make = (opts, message) =>
    rateLimit({
      windowMs: opts.windowMs,
      limit: opts.max,
      standardHeaders: 'draft-7',
      legacyHeaders: false,
      handler: (_req, res) => res.status(429).json({ success: false, message }),
    });

  const rl = config.rateLimit;
  return {
    api: make(rl.api, 'Twò anpil demann. Tann yon ti moman epi eseye ankò.'),
    login: make(rl.login, 'Twò anpil tantativ. Eseye ankò nan 15 minit.'),
    orders: make(rl.orders, 'Ou fè twò anpil kòmand nan yon ti tan. Rele nou si w bezwen èd.'),
    reviews: make(rl.reviews, 'Ou voye twò anpil avis. Eseye ankò pita.'),
    reservations: make(rl.reservations, 'Ou fè twò anpil rezèvasyon nan yon ti tan. Rele nou si w bezwen èd.'),
    track: make(rl.track, 'Twò anpil rechèch. Eseye ankò nan kèk minit.'),
  };
};
MG_EOF_18
mkdir -p "middleware"
cat > 'middleware/schemas.js' <<'MG_EOF_19'
'use strict';
const Joi = require('joi');
const { sanitizeText, isValidDateStr } = require('../utils/helpers');

const STATUSES = ['nouvo', 'preparasyon', 'an_wout', 'livre', 'anile'];

const clean = (v) => sanitizeText(v);
const text = (label, min, max) => Joi.string().trim().custom(clean).min(min).max(max).label(label);
const optText = (label, max) => Joi.string().trim().custom(clean).max(max).allow('').label(label);
const phone = Joi.string().trim().pattern(/^\+?[\d\s().-]{7,20}$/).label('Telefòn');
const dateStr = (label) =>
  Joi.string()
    .pattern(/^\d{4}-\d{2}-\d{2}$/)
    .custom((v, h) => (isValidDateStr(v) ? v : h.error('any.invalid')))
    .label(label);
const honeypot = Joi.string().allow('').max(200).default('').label('website');
const id = Joi.number().integer().positive().required().label('Id');

module.exports = function buildSchemas(config) {
  const ord = config.ordering;
  const resv = config.reservations;

  const items = Joi.array()
    .items(
      Joi.object({
        id: Joi.number().integer().positive().required().label('Atik'),
        quantity: Joi.number().integer().min(1).max(ord.maxItemQty).required().label('Kantite'),
      })
    )
    .min(1)
    .max(ord.maxItemsPerOrder)
    .required()
    .label('Atik yo');

  const imageUrl = Joi.string()
    .trim()
    .pattern(/^(?!.*\.\.)(\/img\/[\w\-./]+|https:\/\/[^\s"'<>]+)$/)
    .allow('')
    .label('Imaj');

  const menuBase = {
    name: text('Non', 2, 80),
    description: optText('Deskripsyon', 300),
    price: Joi.number().integer().min(0).max(1000000).label('Pri'),
    image_url: imageUrl,
    category: text('Kategori', 2, 40),
    available: Joi.boolean().label('Disponib'),
    sort_order: Joi.number().integer().min(0).max(9999).label('Lòd'),
  };

  return {
    idParams: Joi.object({ id }),
    codeParams: Joi.object({ code: Joi.string().trim().min(2).max(40).required() }),

    login: Joi.object({
      email: Joi.string().trim().lowercase().email({ tlds: { allow: false } }).max(120).required().label('Imèl'),
      password: Joi.string().min(1).max(72).required().label('Modpas'),
    }),
    register: Joi.object({
      email: Joi.string().trim().lowercase().email({ tlds: { allow: false } }).max(120).required().label('Imèl'),
      password: Joi.string().min(8).max(72).required().label('Modpas'),
      name: text('Non', 2, 80).required(),
      phone: phone.allow('', null),
    }),

    quote: Joi.object({
      items,
      fulfillment: Joi.string().valid('delivery', 'pickup').default('delivery').label('Mòd livrezon'),
      coupon: Joi.string().trim().uppercase().max(30).allow('', null).label('Kupon'),
    }),

    orderCreate: Joi.object({
      name: text('Non', 2, 80).required(),
      phone: phone.required(),
      fulfillment: Joi.string().valid('delivery', 'pickup').default('delivery').label('Mòd livrezon'),
      address: Joi.when('fulfillment', {
        is: 'delivery',
        then: text('Adrès', 5, 300).required(),
        otherwise: optText('Adrès', 300).default(''),
      }),
      notes: optText('Nòt', 300).default(''),
      coupon: Joi.string().trim().uppercase().max(30).allow('', null).label('Kupon'),
      items,
      website: honeypot,
    }),

    trackQuery: Joi.object({
      code: Joi.string().trim().min(4).max(30).required().label('Kòd'),
      phone: Joi.string().trim().max(30).allow('').label('Telefòn'),
    }),

    reviewCreate: Joi.object({
      name: text('Non', 2, 50).required(),
      rating: Joi.number().integer().min(1).max(5).required().label('Nòt'),
      comment: text('Kòmantè', 5, 600).required(),
      website: honeypot,
    }),
    replyCreate: Joi.object({
      name: text('Non', 2, 50).required(),
      comment: text('Repons', 2, 400).required(),
      website: honeypot,
    }),
    reviewsQuery: Joi.object({
      rating: Joi.number().integer().min(1).max(5),
      sort: Joi.string().valid('recent', 'oldest', 'top'),
      page: Joi.number().integer().min(1),
      pageSize: Joi.number().integer().min(1).max(50),
    }),

    reservationCreate: Joi.object({
      name: text('Non', 2, 80).required(),
      phone: phone.required(),
      date: dateStr('Dat').required(),
      time: Joi.string().pattern(/^([01]\d|2[0-3]):[0-5]\d$/).required().label('Lè'),
      party_size: Joi.number().integer().min(1).max(resv.maxParty).required().label('Kantite moun'),
      notes: optText('Nòt', 300).default(''),
      website: honeypot,
    }),
    availabilityQuery: Joi.object({ date: dateStr('Dat').required() }),

    searchQuery: Joi.object({ q: Joi.string().trim().min(2).max(60).required().label('Rechèch') }),

    // ---- Admin ----
    ordersQuery: Joi.object({
      q: Joi.string().trim().max(60).allow(''),
      status: Joi.string().valid(...STATUSES, ''),
      from: dateStr('Dat').allow(''),
      to: dateStr('Dat').allow(''),
      page: Joi.number().integer().min(1),
      pageSize: Joi.number().integer().min(1).max(100),
    }),
    orderPatch: Joi.object({
      status: Joi.string().valid(...STATUSES).required().label('Estati'),
      note: optText('Nòt', 200),
      eta_minutes: Joi.number().integer().min(0).max(600).label('ETA'),
    }),
    reservationsQuery: Joi.object({
      status: Joi.string().valid('annatant', 'konfime', 'anile', ''),
      date: dateStr('Dat').allow(''),
      upcoming: Joi.boolean(),
      page: Joi.number().integer().min(1),
      pageSize: Joi.number().integer().min(1).max(100),
    }),
    reservationPatch: Joi.object({ status: Joi.string().valid('konfime', 'anile').required().label('Estati') }),
    calendarQuery: Joi.object({ month: Joi.string().pattern(/^\d{4}-(0[1-9]|1[0-2])$/).required().label('Mwa') }),
    blockedCreate: Joi.object({ date: dateStr('Dat').required(), reason: optText('Rezon', 120) }),
    dateParams: Joi.object({ date: dateStr('Dat').required() }),

    adminReviewsQuery: Joi.object({
      status: Joi.string().valid('pending', 'approved', 'all', ''),
      page: Joi.number().integer().min(1),
      pageSize: Joi.number().integer().min(1).max(100),
    }),
    reviewPatch: Joi.object({ approved: Joi.boolean().required().label('Apwobasyon') }),
    staffReply: Joi.object({ comment: text('Repons', 2, 500).required() }),

    menuCreate: Joi.object(menuBase).fork(['name', 'price'], (s) => s.required()),
    menuUpdate: Joi.object(menuBase).min(1),

    couponCreate: Joi.object({
      code: Joi.string().trim().uppercase().pattern(/^[A-Z0-9_-]{3,20}$/).required().label('Kòd kupon'),
      percent: Joi.number().integer().min(1).max(100).required().label('Pousantaj'),
      min_subtotal: Joi.number().integer().min(0).max(1000000).label('Minimòm'),
      max_uses: Joi.number().integer().min(1).allow(null).label('Maks itilizasyon'),
      expires_at: Joi.string().isoDate().allow(null, '').label('Ekspirasyon'),
    }),
    couponPatch: Joi.object({
      percent: Joi.number().integer().min(1).max(100),
      min_subtotal: Joi.number().integer().min(0).max(1000000),
      active: Joi.boolean(),
      max_uses: Joi.number().integer().min(1).allow(null),
      expires_at: Joi.string().isoDate().allow(null, ''),
    }).min(1),
  };
};

module.exports.STATUSES = STATUSES;
MG_EOF_19
mkdir -p "middleware"
cat > 'middleware/validate.js' <<'MG_EOF_20'
'use strict';
const { HttpError } = require('../utils/helpers');

// Mesaj validasyon an kreyòl ({{#label}} = non chan an, ki defini ak .label() nan schemas.js)
const MESSAGES = {
  'any.required': '{{#label}} obligatwa.',
  'any.invalid': '{{#label}} pa valid.',
  'any.only': '{{#label}} pa aksepte.',
  'string.base': '{{#label}} dwe se tèks.',
  'string.empty': '{{#label}} pa ka vid.',
  'string.min': '{{#label}} twò kout (omwen {{#limit}} karaktè).',
  'string.max': '{{#label}} twò long (maksimòm {{#limit}} karaktè).',
  'string.email': 'Imèl la pa valid.',
  'string.pattern.base': '{{#label}} pa valid.',
  'string.isoDate': '{{#label}} pa valid.',
  'number.base': '{{#label}} dwe se yon nimewo.',
  'number.integer': '{{#label}} dwe se yon nimewo antye.',
  'number.min': '{{#label}} dwe omwen {{#limit}}.',
  'number.max': '{{#label}} dwe pa depase {{#limit}}.',
  'boolean.base': '{{#label}} dwe se wi oswa non.',
  'array.base': '{{#label}} pa valid.',
  'array.min': 'Ou dwe chwazi omwen yon atik.',
  'array.max': 'Twò anpil atik.',
  'object.min': 'Pa gen anyen pou mete ajou.',
};

/** Middleware validasyon Joi. Netwaye done yo (stripUnknown) epi ranplase req[source] ak valè pwòp la. */
function validate(schema, source = 'body') {
  return (req, _res, next) => {
    const { value, error } = schema.validate(req[source] || {}, {
      abortEarly: false,
      stripUnknown: true,
      convert: true,
      messages: MESSAGES,
      errors: { wrap: { label: false } },
    });
    if (error) {
      const errors = error.details.map((d) => ({ field: d.path.join('.'), message: d.message }));
      return next(new HttpError(400, errors[0].message, errors));
    }
    req[source] = value;
    return next();
  };
}

module.exports = { validate, MESSAGES };
MG_EOF_20
mkdir -p "public"
cat > 'public/manifest.webmanifest' <<'MG_EOF_21'
{
  "name": "Marabou's Garden Bar & Grill",
  "short_name": "Marabou's",
  "description": "Kòmande, swiv kòmand ou ak rezève yon tab nan Marabou's Garden.",
  "lang": "ht",
  "start_url": "/?source=pwa",
  "scope": "/",
  "display": "standalone",
  "background_color": "#0d1511",
  "theme_color": "#c1121f",
  "icons": [
    { "src": "/img/icon-192.png", "sizes": "192x192", "type": "image/png", "purpose": "any" },
    { "src": "/img/icon-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any" },
    { "src": "/img/icon-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ],
  "shortcuts": [
    { "name": "Meni", "url": "/menu" },
    { "name": "Swiv kòmand", "url": "/track" },
    { "name": "Rezèvasyon", "url": "/rezervasyon" }
  ]
}
MG_EOF_21
mkdir -p "public"
cat > 'public/offline.html' <<'MG_EOF_22'
<!DOCTYPE html>
<html lang="ht"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Pa gen koneksyon · Marabou's Garden</title><meta name="robots" content="noindex">
<style>body{margin:0;min-height:100vh;display:grid;place-items:center;background:#0d1511;color:#f6efe3;font-family:system-ui,sans-serif;text-align:center;padding:1.5rem}
main{max-width:420px}img{width:84px;height:84px}h1{font-family:Georgia,serif;margin:.5rem 0}p{color:#b9b09f;line-height:1.6}
button{background:#c1121f;color:#fff;border:0;border-radius:999px;padding:.8rem 1.6rem;font-size:1rem;font-weight:600;cursor:pointer;min-height:46px}button:focus-visible{outline:3px solid #fca311;outline-offset:3px}</style></head>
<body><main><img src="/img/logo-marabou.jpg" alt=""><h1>Ou pa konekte</h1><p>Pa gen entènèt pou kounye a. Verifye koneksyon ou epi eseye ankò — kòmand ou yo ak panye ou an san danje.</p><button type="button" onclick="location.reload()">Eseye ankò</button></main></body></html>
MG_EOF_22
mkdir -p "public"
cat > 'public/sw.js' <<'MG_EOF_23'
/* Service worker: paj yo sèvi "rezo dabò" (kontni ki fre), ak paj offline si pa gen rezo.
   Fichye estatik yo (css/js/img) sèvi "cache dabò, epi mete ajou". PA JANM kache /api/* (done prive, kòmand). */
const VERSION = 'mg-v2';
const STATIC = ['/css/style.css', '/css/admin.css', '/js/app.js', '/js/theme.js', '/img/logo.svg', '/img/favicon.svg', '/img/placeholder.svg', '/offline.html'];

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(VERSION).then((c) => c.addAll(STATIC)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', (e) => {
  e.waitUntil(caches.keys().then((keys) => Promise.all(keys.filter((k) => k !== VERSION).map((k) => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', (e) => {
  const req = e.request;
  const url = new URL(req.url);
  if (req.method !== 'GET' || url.origin !== location.origin) return;
  if (url.pathname.startsWith('/api/') || url.pathname.startsWith('/admin-marabou') || url.pathname === '/kont' || url.pathname === '/sw.js') return;

  if (req.mode === 'navigate') {
    e.respondWith(fetch(req).catch(() => caches.match('/offline.html')));
    return;
  }
  if (/\.(css|js|svg|png|jpe?g|webp|woff2?)$/.test(url.pathname)) {
    e.respondWith(
      caches.open(VERSION).then(async (cache) => {
        const hit = await cache.match(req);
        const net = fetch(req).then((res) => { if (res.ok) cache.put(req, res.clone()); return res; }).catch(() => hit);
        return hit || net;
      })
    );
  }
});
MG_EOF_23
mkdir -p "public/css"
cat > 'public/css/admin.css' <<'MG_EOF_24'
/* Panèl admin — konplete style.css (menm tokens koulè, mòd sonb/klè). */
body.admin-page { background: var(--bg); }
.login-screen { min-height: 100vh; display: grid; place-items: center; padding: 1rem; background: linear-gradient(135deg, #2a0a0d, #0d1511); }
.login-box { width: min(420px, 100%); text-align: center; }
.login-box .form-group { text-align: left; }
.login-box h1 { font-size: 1.8rem; margin-top: .5rem; }

.admin-shell { display: grid; min-height: 100vh; grid-template-columns: 1fr; }
@media (min-width: 1024px) { .admin-shell { grid-template-columns: 250px 1fr; } }
.admin-side { background: #0b120e; color: #e8e0d2; padding: 1rem; display: flex; flex-direction: column; gap: 1rem; }
@media (max-width: 1023px) { .admin-side { display: none; } .admin-side.open { display: flex; } }
@media (min-width: 1024px) { .admin-side { position: sticky; top: 0; height: 100vh; overflow: auto; } .side-toggle { display: none; } }
.admin-brand { display: flex; align-items: center; gap: .6rem; font-family: var(--font-head); font-size: 1.25rem; padding: .25rem .5rem; }
.admin-side nav { display: flex; flex-direction: column; gap: .2rem; }
.admin-side nav a { display: flex; justify-content: space-between; align-items: center; padding: .7rem .9rem; border-radius: var(--radius-sm); color: #e8e0d2; text-decoration: none; font-weight: 500; }
.admin-side nav a:hover { background: #ffffff14; }
.admin-side nav a[aria-current="page"] { background: var(--red); color: #fff; }
.admin-side-foot { margin-top: auto; display: flex; flex-direction: column; gap: .5rem; }
.admin-side-foot .muted { color: #a8a090; font-size: .85rem; word-break: break-all; }
.admin-side .btn-outline { color: #e8e0d2; }
.admin-side .btn-outline:hover { background: #e8e0d2; color: #0b120e; }
.nbadge { background: var(--amber); color: #000; border-radius: 999px; font-size: .75rem; font-weight: 800; padding: .05rem .5rem; }
.nbadge.pulse { animation: pulse 1.2s 3; }

.admin-main { padding: 1rem; min-width: 0; }
@media (min-width: 768px) { .admin-main { padding: 1.5rem 2rem; } }
.admin-top { display: flex; align-items: center; gap: 1rem; flex-wrap: wrap; margin-bottom: 1.25rem; }
.admin-top h1 { font-size: 1.7rem; margin: 0; flex: 1; }
.live { font-size: .85rem; color: var(--muted); }

.stat-grid { display: grid; gap: 1rem; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); margin-bottom: 1.25rem; }
.stat { border-left: 5px solid var(--red); }
.stat.amber { border-color: var(--amber); } .stat.green { border-color: var(--leaf); }
.stat h2 { font-family: var(--font-body); font-size: .85rem; color: var(--muted); font-weight: 600; margin: 0 0 .3rem; text-transform: uppercase; letter-spacing: .06em; }
.stat .num { font-family: var(--font-head); font-size: 1.9rem; font-weight: 700; }
.chart-grid { display: grid; gap: 1rem; margin-bottom: 1.25rem; }
@media (min-width: 1100px) { .chart-grid { grid-template-columns: 2fr 1fr; } }
.chart-box { position: relative; height: 300px; }
.chart-box canvas { max-height: 100%; }

.toolbar { display: flex; flex-wrap: wrap; gap: .6rem; align-items: end; margin-bottom: 1rem; }
.toolbar .form-group { margin: 0; min-width: 140px; flex: 1; }
.toolbar .form-group.grow { flex: 2; min-width: 200px; }
.toolbar .btn { flex: 0 0 auto; }
.table-wrap { overflow-x: auto; border: 1px solid var(--border); border-radius: var(--radius); background: var(--surface); }
.data-table { width: 100%; border-collapse: collapse; min-width: 680px; font-size: .93rem; }
.data-table th { text-align: left; padding: .75rem; background: var(--surface-2); font-size: .78rem; text-transform: uppercase; letter-spacing: .06em; color: var(--muted); white-space: nowrap; }
.data-table td { padding: .75rem; border-top: 1px solid var(--border); vertical-align: top; }
.data-table tr.clickable { cursor: pointer; }
.data-table tr.clickable:hover td, .data-table tr.clickable:focus-visible td { background: var(--surface-2); }
.data-table tr.is-new td { animation: flashRow 2.4s; }
@keyframes flashRow { from { background: color-mix(in srgb, var(--amber) 45%, transparent); } }
.pill { display: inline-block; padding: .15rem .7rem; border-radius: 999px; font-size: .78rem; font-weight: 700; background: var(--surface-2); white-space: nowrap; }
.pill.nouvo, .pill.annatant { background: var(--amber); color: #1b1200; }
.pill.preparasyon { background: #3b82c4; color: #fff; }
.pill.an_wout { background: #7c4dbd; color: #fff; }
.pill.livre, .pill.konfime { background: var(--ok); color: #fff; }
.pill.anile { background: var(--err); color: #fff; }
.pill.pending { background: var(--amber); color: #1b1200; }
.row-actions { display: flex; gap: .4rem; flex-wrap: wrap; }
.muted-s { color: var(--muted); font-size: .82rem; }

dialog.wide { max-width: min(760px, 100% - 1.5rem); max-height: 92vh; overflow: auto; }
.status-actions { display: flex; flex-wrap: wrap; gap: .5rem; margin: .75rem 0; }
.cal { display: grid; grid-template-columns: repeat(7, 1fr); gap: 4px; }
.cal .dow { text-align: center; font-size: .75rem; font-weight: 700; color: var(--muted); padding: .3rem 0; }
.cal button { min-height: 62px; border: 1px solid var(--border); border-radius: var(--radius-sm); background: var(--surface); color: var(--text); cursor: pointer; padding: .3rem; text-align: left; font: inherit; font-size: .8rem; display: flex; flex-direction: column; gap: 2px; }
.cal button:hover { border-color: var(--amber); }
.cal button.today { box-shadow: inset 0 0 0 2px var(--amber); }
.cal button.blocked { background: repeating-linear-gradient(45deg, var(--surface-2), var(--surface-2) 6px, var(--surface) 6px, var(--surface) 12px); color: var(--muted); }
.cal button.selected { background: var(--red); color: #fff; border-color: var(--red); }
.cal .count { font-weight: 700; color: var(--accent-text); } .cal button.selected .count { color: #fff; }
.cal .empty { visibility: hidden; }
.split-2 { display: grid; gap: 1.25rem; align-items: start; }
@media (min-width: 1100px) { .split-2 { grid-template-columns: 1.2fr 1fr; } }
.inline-form { display: flex; gap: .5rem; flex-wrap: wrap; align-items: end; }
.inline-form .form-group { margin: 0; flex: 1; min-width: 150px; }
.pager { display: flex; gap: .75rem; align-items: center; justify-content: center; margin-top: 1rem; flex-wrap: wrap; }

/* ---------- Enprime (Export PDF = enprime paj la, chwazi "Sove an PDF") ---------- */
@media print {
  body.admin-page.printing .admin-side, body.admin-page.printing .admin-top, body.admin-page.printing .toolbar, body.admin-page.printing .pager,
  body.admin-page.printing .toast-region, body.admin-page.printing .stat-grid { display: none !important; }
  body.admin-page.printing .admin-shell { display: block; }
  body.admin-page.printing .table-wrap { border: 0; overflow: visible; }
  body.admin-page.printing .data-table { min-width: 0; font-size: 10pt; color: #000; }
  body.admin-page.printing { background: #fff; color: #000; }
  body.admin-page.printing .print-title { display: block !important; }
}
.print-title { display: none; font-family: var(--font-head); font-size: 1.4rem; margin-bottom: .5rem; }
MG_EOF_24
mkdir -p "public/css"
cat > 'public/css/style.css' <<'MG_EOF_25'
/* ============================================================
   Marabou's Garden — sistèm design
   Mobil-premye. Breakpoints: 480 · 768 · 1024 · 1440
   ============================================================ */
:root {
  --red: #c1121f;
  --red-dark: #9b0e19;
  --amber: #fca311;
  --leaf: #4f9d69;

  --bg: #faf6ef;
  --surface: #ffffff;
  --surface-2: #f3ece0;
  --text: #1d1a16;
  --muted: #5e564b;
  --border: #e4d9c7;
  --accent-text: #b10f1c;      /* tèks aksan sou fon klè (kontras AA) */
  --on-red: #ffffff;
  --shadow: 0 8px 28px rgba(60, 35, 10, .12);
  --hero-overlay: linear-gradient(180deg, rgba(10, 14, 11, .35), rgba(10, 14, 11, .78));
  --ok: #1f7a3d;
  --warn: #9a5b00;
  --err: #b3261e;

  --radius: 14px;
  --radius-sm: 8px;
  --font-head: 'Playfair Display', Georgia, 'Times New Roman', serif;
  --font-body: 'Inter', system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif;
  --header-h: 68px;
  color-scheme: light;
}
:root[data-theme="dark"] {
  --bg: #0d1511;
  --surface: #15201a;
  --surface-2: #1b2922;
  --text: #f6efe3;
  --muted: #b9b09f;
  --border: #2b3a31;
  --accent-text: #fca311;
  --shadow: 0 10px 32px rgba(0, 0, 0, .45);
  --ok: #6fd08c;
  --warn: #fca311;
  --err: #ff8a80;
  color-scheme: dark;
}

*, *::before, *::after { box-sizing: border-box; }
html { scroll-behavior: smooth; -webkit-text-size-adjust: 100%; }
body {
  margin: 0; background: var(--bg); color: var(--text);
  font-family: var(--font-body); font-size: 1rem; line-height: 1.6;
  transition: background .25s, color .25s;
}
img, svg, iframe { max-width: 100%; }
img { display: block; height: auto; }
a { color: var(--accent-text); }
h1, h2, h3, h4 { font-family: var(--font-head); line-height: 1.2; margin: 0 0 .5em; }
h1 { font-size: clamp(2rem, 5vw, 3.4rem); }
h2 { font-size: clamp(1.5rem, 3.4vw, 2.2rem); }
h3 { font-size: 1.2rem; }
p { margin: 0 0 1em; }
ul { padding: 0; margin: 0; list-style: none; }
address { font-style: normal; }
.muted { color: var(--muted); }
.center { text-align: center; }
.sr-only { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); white-space: nowrap; }
.container { width: min(1180px, 100% - 2rem); margin-inline: auto; }
.section { padding: clamp(2.5rem, 6vw, 5rem) 0; }
.section-title { text-align: center; margin-bottom: 1.5rem; }
.section-title::after { content: ''; display: block; width: 64px; height: 4px; margin: .6rem auto 0; border-radius: 4px; background: linear-gradient(90deg, var(--red), var(--amber)); }
.lead { font-size: 1.1rem; color: var(--muted); max-width: 640px; margin-inline: auto; }
[hidden] { display: none !important; }

:focus-visible { outline: 3px solid var(--amber); outline-offset: 3px; border-radius: 4px; }
.skip-link { position: absolute; left: 1rem; top: -4rem; background: var(--amber); color: #000; padding: .6rem 1rem; border-radius: 8px; z-index: 200; font-weight: 700; }
.skip-link:focus { top: 1rem; }

/* ---------- Bouton ---------- */
.btn {
  display: inline-flex; align-items: center; justify-content: center; gap: .5rem;
  padding: .75rem 1.4rem; border-radius: 999px; border: 2px solid transparent;
  background: var(--red); color: var(--on-red); font: 600 1rem var(--font-body);
  text-decoration: none; cursor: pointer; min-height: 46px;
  transition: transform .15s, box-shadow .2s, background .2s;
}
.btn:hover { background: var(--red-dark); transform: translateY(-2px); box-shadow: 0 8px 20px rgba(193, 18, 31, .35); }
.btn:active { transform: translateY(0); }
.btn[disabled] { opacity: .6; cursor: not-allowed; transform: none; box-shadow: none; }
.btn-amber { background: var(--amber); color: #1b1200; }
.btn-amber:hover { background: #e59200; box-shadow: 0 8px 20px rgba(252, 163, 17, .35); }
.btn-outline { background: transparent; color: var(--text); border-color: currentColor; }
.btn-outline:hover { background: var(--text); color: var(--bg); box-shadow: none; }
.btn-light { background: rgba(255,255,255,.12); color: #fff; border-color: rgba(255,255,255,.7); backdrop-filter: blur(4px); }
.btn-light:hover { background: #fff; color: #111; }
.btn-danger { background: #b3261e; color: #fff; }
.btn-danger:hover { background: #8e1d17; }
.btn-sm { padding: .4rem .9rem; min-height: 36px; font-size: .88rem; }
.btn-block { width: 100%; }
.btn-group { display: flex; flex-wrap: wrap; gap: .75rem; }
.link-btn { background: none; border: 0; padding: 0; font: inherit; color: var(--accent-text); text-decoration: underline; cursor: pointer; }

/* ---------- Header ---------- */
.site-header {
  position: sticky; top: 0; z-index: 100; height: var(--header-h);
  background: color-mix(in srgb, var(--bg) 88%, transparent); backdrop-filter: blur(12px);
  border-bottom: 1px solid var(--border);
}
.header-inner { display: flex; align-items: center; justify-content: space-between; height: 100%; gap: 1rem; }
.brand { display: inline-flex; align-items: center; gap: .6rem; text-decoration: none; color: var(--text); }
.brand-text { display: flex; flex-direction: column; line-height: 1.05; font-family: var(--font-head); }
.brand-text strong { font-size: 1.15rem; }
.brand-text em { font-size: .9rem; color: var(--accent-text); letter-spacing: .12em; text-transform: uppercase; font-style: normal; font-weight: 700; }
.main-nav { display: none; }
.main-nav a { color: var(--text); text-decoration: none; font-weight: 500; padding: .5rem .8rem; border-radius: 999px; transition: background .2s, color .2s; }
.main-nav a:hover { background: var(--surface-2); }
.main-nav a[aria-current="page"] { background: var(--red); color: #fff; }
.nav-track { border: 1.5px solid var(--amber); }
.header-actions { display: flex; align-items: center; gap: .25rem; }
.icon-btn, .cart-btn {
  position: relative; display: inline-flex; align-items: center; justify-content: center;
  width: 44px; height: 44px; border-radius: 50%; border: 0; background: transparent;
  color: var(--text); cursor: pointer; transition: background .2s;
}
.icon-btn:hover, .cart-btn:hover { background: var(--surface-2); }
.icon-btn svg, .cart-btn svg { width: 22px; height: 22px; fill: none; stroke: currentColor; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; }
.cart-count {
  position: absolute; top: 2px; right: 0; min-width: 20px; height: 20px; padding: 0 5px;
  border-radius: 999px; background: var(--red); color: #fff; font-size: .72rem; font-weight: 700;
  display: grid; place-items: center; transition: transform .25s;
}
.cart-count.bump { transform: scale(1.4); }
.i-sun { display: none; }
:root[data-theme="dark"] .i-sun { display: block; }
:root[data-theme="dark"] .i-moon { display: none; }

/* Meni mobil */
@media (max-width: 1023px) {
  .main-nav {
    display: flex; flex-direction: column; position: fixed; inset: var(--header-h) 0 auto 0;
    background: var(--bg); border-bottom: 1px solid var(--border); padding: 1rem; gap: .25rem;
    transform: translateY(-120%); visibility: hidden; transition: transform .3s, visibility .3s; box-shadow: var(--shadow);
  }
  .main-nav.open { transform: none; visibility: visible; }
  .main-nav a { padding: .85rem 1rem; }
}
@media (min-width: 1024px) {
  .main-nav { display: flex; gap: .1rem; align-items: center; font-size: .94rem; }
  .nav-toggle { display: none; }
}
@media (max-width: 479px) { .brand-text em { display: none; } #accountBtn { display: none; } }

/* ---------- Hero / slider ---------- */
.hero { position: relative; min-height: min(78vh, 640px); overflow: hidden; background: #0d1511; color: #fff; }
.slide { position: absolute; inset: 0; opacity: 0; transition: opacity 1s ease; display: grid; align-items: center; }
.slide.active { opacity: 1; z-index: 1; }
.slide > img { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; }
.slide::before { content: ''; position: absolute; inset: 0; background: var(--hero-overlay); z-index: 1; }
.slide-body { position: relative; z-index: 2; padding: 2rem 0; max-width: 680px; }
.slide-body h1 { color: #fff; text-shadow: 0 2px 18px rgba(0,0,0,.45); }
.slide-body p { font-size: clamp(1rem, 2.4vw, 1.25rem); color: #f1e9db; margin-bottom: 1.5rem; }
.slide.active .slide-body > * { animation: rise .7s both; }
.slide.active .slide-body > *:nth-child(2) { animation-delay: .12s; }
.slide.active .slide-body > *:nth-child(3) { animation-delay: .24s; }
.hero-controls { position: absolute; z-index: 3; bottom: 1rem; left: 0; right: 0; display: flex; justify-content: center; align-items: center; gap: .6rem; }
.hero-dot { width: 12px; height: 12px; border-radius: 50%; border: 2px solid #fff; background: transparent; padding: 0; cursor: pointer; }
.hero-dot[aria-current="true"] { background: var(--amber); border-color: var(--amber); width: 28px; border-radius: 8px; }
.hero-pause { background: rgba(0,0,0,.4); color: #fff; border: 1px solid #fff6; border-radius: 999px; padding: .2rem .8rem; font-size: .8rem; cursor: pointer; }
.hero-mini { min-height: 260px; display: grid; align-items: end; padding: 2.5rem 0 2rem; background: linear-gradient(135deg, var(--red-dark), #2a1010 60%, #0d1511); color: #fff; }
.hero-mini h1 { color: #fff; margin: 0 0 .3rem; }
.hero-mini p { color: #f1e1d0; margin: 0; max-width: 560px; }

/* ---------- Breadcrumbs ---------- */
.breadcrumbs { font-size: .88rem; padding: 1rem 0 0; color: var(--muted); }
.breadcrumbs ol { display: flex; flex-wrap: wrap; gap: .4rem; padding: 0; margin: 0; list-style: none; }
.breadcrumbs li + li::before { content: '›'; margin-right: .4rem; }
.hero-mini .breadcrumbs, .hero-mini .breadcrumbs a { color: #f1e1d0; }

/* ---------- Kat ak grid ---------- */
.card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); padding: 1.25rem; box-shadow: var(--shadow); }
.grid { display: grid; gap: 1.25rem; }
.grid-3 { grid-template-columns: 1fr; }
.grid-2 { grid-template-columns: 1fr; }
@media (min-width: 640px) { .grid-3 { grid-template-columns: repeat(2, 1fr); } }
@media (min-width: 768px) { .grid-2 { grid-template-columns: repeat(2, 1fr); } }
@media (min-width: 1024px) { .grid-3 { grid-template-columns: repeat(3, 1fr); } }

.feature { text-align: center; padding: 1.75rem 1.25rem; transition: transform .25s; }
.feature:hover { transform: translateY(-6px); }
.feature-icon { width: 64px; height: 64px; margin: 0 auto 1rem; border-radius: 50%; display: grid; place-items: center; background: linear-gradient(135deg, var(--red), var(--amber)); }
.feature-icon svg { width: 30px; height: 30px; fill: none; stroke: #fff; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; }

/* ---------- Meni ---------- */
.menu-tools { display: flex; flex-wrap: wrap; gap: .75rem; align-items: center; justify-content: space-between; margin-bottom: 1.5rem; }
.chips { display: flex; flex-wrap: wrap; gap: .5rem; }
.chip { padding: .45rem 1rem; border-radius: 999px; border: 1.5px solid var(--border); background: var(--surface); color: var(--text); cursor: pointer; font: 500 .92rem var(--font-body); min-height: 40px; }
.chip[aria-pressed="true"], .chip.active { background: var(--red); border-color: var(--red); color: #fff; }
.menu-card { overflow: hidden; padding: 0; display: flex; flex-direction: column; transition: transform .25s, box-shadow .25s; }
.menu-card:hover { transform: translateY(-5px); }
.menu-card:target, .menu-card.flash { outline: 3px solid var(--amber); }
.menu-card .thumb { aspect-ratio: 4 / 3; overflow: hidden; background: var(--surface-2); }
.menu-card .thumb img { width: 100%; height: 100%; object-fit: cover; transition: transform .5s; }
.menu-card:hover .thumb img { transform: scale(1.06); }
.menu-card .body { padding: 1.1rem 1.25rem 1.25rem; display: flex; flex-direction: column; gap: .4rem; flex: 1; }
.menu-card .body p { color: var(--muted); font-size: .95rem; flex: 1; margin: 0; }
.cat-tag { font-size: .72rem; text-transform: uppercase; letter-spacing: .1em; font-weight: 700; color: var(--accent-text); }
.price { font-family: var(--font-head); font-size: 1.4rem; font-weight: 700; color: var(--accent-text); }
.menu-card .row { display: flex; align-items: center; justify-content: space-between; gap: .75rem; margin-top: .5rem; }

/* ---------- Marquee ---------- */
.marquee { overflow: hidden; background: var(--surface-2); padding: 1.25rem 0; }
.marquee-track { display: flex; gap: 1rem; width: max-content; animation: scroll 40s linear infinite; }
.marquee:hover .marquee-track { animation-play-state: paused; }
.marquee img { width: 240px; height: 160px; object-fit: cover; border-radius: var(--radius-sm); }
@keyframes scroll { to { transform: translateX(-50%); } }

/* ---------- Videyo ---------- */
.video-wrap { position: relative; aspect-ratio: 16 / 9; max-width: 860px; margin: 1.5rem auto 0; border-radius: var(--radius); overflow: hidden; box-shadow: var(--shadow); }
.video-wrap iframe { position: absolute; inset: 0; width: 100%; height: 100%; border: 0; }

/* ---------- Fòm ---------- */
.form-group { display: flex; flex-direction: column; gap: .35rem; margin-bottom: 1rem; }
label, .label { font-weight: 600; font-size: .92rem; }
input, textarea, select {
  width: 100%; padding: .75rem .9rem; border-radius: var(--radius-sm); border: 1.5px solid var(--border);
  background: var(--surface); color: var(--text); font: 1rem var(--font-body); min-height: 46px;
  transition: border-color .2s, box-shadow .2s;
}
input:focus, textarea:focus, select:focus { outline: none; border-color: var(--amber); box-shadow: 0 0 0 3px rgba(252, 163, 17, .3); }
input[aria-invalid="true"], textarea[aria-invalid="true"] { border-color: var(--err); }
textarea { resize: vertical; min-height: 96px; }
.field-error { color: var(--err); font-size: .85rem; min-height: 1.1em; }
.hint { color: var(--muted); font-size: .85rem; }
.hp { position: absolute; left: -9999px; width: 1px; height: 1px; overflow: hidden; }
.form-msg { margin-top: 1rem; font-weight: 600; text-align: center; }
.form-msg.ok { color: var(--ok); }
.form-msg.err { color: var(--err); }
.form-row { display: grid; gap: 1rem; }
@media (min-width: 640px) { .form-row.two { grid-template-columns: 1fr 1fr; } }
.seg { display: grid; grid-template-columns: 1fr 1fr; gap: .5rem; }
.seg label { display: flex; align-items: center; justify-content: center; gap: .5rem; padding: .8rem; border: 1.5px solid var(--border); border-radius: var(--radius-sm); cursor: pointer; background: var(--surface); }
.seg input { width: auto; min-height: 0; accent-color: var(--red); }
.seg label:has(input:checked) { border-color: var(--red); background: color-mix(in srgb, var(--red) 10%, var(--surface)); }
.seg label:has(input:focus-visible) { outline: 3px solid var(--amber); }

/* ---------- Panye / checkout ---------- */
.checkout-layout { display: grid; gap: 1.5rem; align-items: start; padding-bottom: 3rem; }
@media (min-width: 900px) { .checkout-layout { grid-template-columns: 1.15fr .85fr; } .summary { position: sticky; top: calc(var(--header-h) + 1rem); } }
.cart-item { display: grid; grid-template-columns: 64px 1fr auto; gap: .9rem; align-items: center; padding: .8rem 0; border-bottom: 1px solid var(--border); }
.cart-item img { width: 64px; height: 64px; border-radius: var(--radius-sm); object-fit: cover; }
.cart-item h4 { margin: 0; font-size: 1rem; font-family: var(--font-body); }
.qty { display: inline-flex; align-items: center; border: 1.5px solid var(--border); border-radius: 999px; overflow: hidden; }
.qty button { width: 38px; height: 38px; border: 0; background: var(--surface-2); color: var(--text); font-size: 1.2rem; cursor: pointer; }
.qty button:hover { background: var(--amber); color: #000; }
.qty span { min-width: 34px; text-align: center; font-weight: 700; }
.sum-row { display: flex; justify-content: space-between; padding: .35rem 0; }
.sum-row.total { border-top: 2px dashed var(--border); margin-top: .5rem; padding-top: .8rem; font-size: 1.25rem; font-weight: 800; font-family: var(--font-head); }
.sum-row.discount { color: var(--ok); }
.progress { height: 8px; border-radius: 8px; background: var(--surface-2); overflow: hidden; margin: .4rem 0 1rem; }
.progress > i { display: block; height: 100%; background: linear-gradient(90deg, var(--red), var(--amber)); transition: width .4s; }
.coupon-row { display: flex; gap: .5rem; }
.coupon-row input { text-transform: uppercase; }
.quick-notes { display: flex; flex-wrap: wrap; gap: .4rem; margin-bottom: .5rem; }
.success-card { text-align: center; padding: 2rem 1.25rem; }
.big-code { font-family: ui-monospace, 'SFMono-Regular', Menlo, monospace; font-size: clamp(1.6rem, 6vw, 2.4rem); letter-spacing: .25em; font-weight: 800; color: var(--accent-text); background: var(--surface-2); border: 2px dashed var(--amber); display: inline-block; padding: .4rem 1rem; border-radius: var(--radius-sm); margin: .4rem 0; }
.check-anim { width: 76px; height: 76px; margin: 0 auto 1rem; }
.check-anim circle { fill: var(--ok); }
.check-anim path { fill: none; stroke: #fff; stroke-width: 5; stroke-linecap: round; stroke-linejoin: round; stroke-dasharray: 60; stroke-dashoffset: 60; animation: draw .6s .2s forwards; }

/* ---------- Swivi kòmand ---------- */
.track-box { max-width: 640px; margin: 0 auto 2rem; }
.status-hero { text-align: center; }
.status-pill { display: inline-block; padding: .35rem 1rem; border-radius: 999px; font-weight: 700; background: var(--amber); color: #1b1200; }
.status-pill.livre { background: var(--ok); color: #fff; }
.status-pill.anile { background: var(--err); color: #fff; }
.stepper { display: flex; justify-content: space-between; position: relative; margin: 2rem 0 1rem; padding: 0; list-style: none; }
.stepper::before { content: ''; position: absolute; top: 24px; left: 8%; right: 8%; height: 4px; background: var(--border); z-index: 0; }
.step { position: relative; z-index: 1; flex: 1; text-align: center; font-size: .82rem; font-weight: 600; color: var(--muted); }
.step .dot { width: 50px; height: 50px; margin: 0 auto .4rem; border-radius: 50%; display: grid; place-items: center; background: var(--surface); border: 3px solid var(--border); transition: all .3s; }
.step .dot svg { width: 22px; height: 22px; fill: none; stroke: currentColor; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }
.step.done .dot { background: var(--ok); border-color: var(--ok); color: #fff; }
.step.current .dot { background: var(--amber); border-color: var(--amber); color: #1b1200; animation: pulse 1.8s infinite; }
.step.done, .step.current { color: var(--text); }
.stepper.canceled .step.pending .dot { opacity: .4; }
.cancel-note { background: color-mix(in srgb, var(--err) 12%, var(--surface)); border: 1px solid var(--err); color: var(--err); border-radius: var(--radius-sm); padding: .75rem 1rem; font-weight: 600; margin-bottom: 1rem; text-align: center; }
.timeline { border-left: 3px solid var(--border); margin: 0 0 0 .6rem; padding: 0 0 0 1.25rem; }
.timeline li { position: relative; padding-bottom: 1.1rem; }
.timeline li::before { content: ''; position: absolute; left: -1.75rem; top: .35rem; width: 14px; height: 14px; border-radius: 50%; background: var(--amber); border: 3px solid var(--bg); }
.timeline time { font-size: .8rem; color: var(--muted); }
.eta { font-size: 1.15rem; font-weight: 700; }
.live-dot { display: inline-block; width: 9px; height: 9px; border-radius: 50%; background: var(--ok); margin-right: .4rem; animation: pulse 1.8s infinite; }
.live-dot.off { background: var(--muted); animation: none; }
.table-plain { width: 100%; border-collapse: collapse; }
.table-plain td, .table-plain th { padding: .5rem .25rem; border-bottom: 1px solid var(--border); text-align: left; }
.table-plain td:last-child, .table-plain th:last-child { text-align: right; }
.recent-list li { display: flex; justify-content: space-between; gap: 1rem; padding: .5rem 0; border-bottom: 1px solid var(--border); }

/* ---------- Avis ---------- */
.reviews-layout { display: grid; gap: 1.5rem; align-items: start; padding-bottom: 3rem; }
@media (min-width: 900px) { .reviews-layout { grid-template-columns: 360px 1fr; } .reviews-side { position: sticky; top: calc(var(--header-h) + 1rem); } }
.stars { color: var(--amber); letter-spacing: 2px; white-space: nowrap; }
.stars .off { color: var(--border); }
.rating-big { display: flex; align-items: center; gap: 1rem; margin-bottom: 1rem; }
.rating-big strong { font-family: var(--font-head); font-size: 3rem; line-height: 1; }
.dist-row { display: grid; grid-template-columns: 2.2rem 1fr 2rem; gap: .5rem; align-items: center; font-size: .85rem; }
.dist-bar { height: 8px; background: var(--surface-2); border-radius: 8px; overflow: hidden; }
.dist-bar i { display: block; height: 100%; background: var(--amber); }
.star-input { display: inline-flex; flex-direction: row-reverse; gap: .1rem; }
.star-input input { position: absolute; opacity: 0; width: 1px; height: 1px; }
.star-input label { font-size: 2.1rem; line-height: 1; color: var(--border); cursor: pointer; transition: color .15s, transform .15s; }
.star-input label:hover, .star-input label:hover ~ label, .star-input input:checked ~ label { color: var(--amber); }
.star-input label:hover { transform: scale(1.15); }
.star-input input:focus-visible + label { outline: 3px solid var(--amber); border-radius: 4px; }
.review-card { margin-bottom: 1rem; }
.review-head { display: flex; justify-content: space-between; gap: 1rem; align-items: baseline; flex-wrap: wrap; }
.review-head h3 { margin: 0; font-size: 1.1rem; font-family: var(--font-body); font-weight: 700; }
.review-head time { color: var(--muted); font-size: .85rem; }
.review-card blockquote { margin: .5rem 0; font-style: italic; }
.reply { margin: .75rem 0 0 1rem; padding: .6rem .9rem; border-left: 3px solid var(--amber); background: var(--surface-2); border-radius: 0 var(--radius-sm) var(--radius-sm) 0; font-size: .93rem; }
.reply.staff { border-color: var(--red); }
.badge { display: inline-block; padding: .1rem .55rem; border-radius: 999px; font-size: .72rem; font-weight: 700; background: var(--red); color: #fff; margin-left: .4rem; }
.pagination { display: flex; justify-content: center; align-items: center; gap: .75rem; margin-top: 1.5rem; flex-wrap: wrap; }
.filters { display: flex; flex-wrap: wrap; gap: .75rem; align-items: center; margin-bottom: 1rem; }
.filters select { width: auto; }

/* ---------- Rezèvasyon ---------- */
.slots { display: grid; grid-template-columns: repeat(auto-fill, minmax(86px, 1fr)); gap: .5rem; }
.slot { padding: .6rem .2rem; border-radius: var(--radius-sm); border: 1.5px solid var(--border); background: var(--surface); color: var(--text); font: 600 .95rem var(--font-body); cursor: pointer; text-align: center; }
.slot small { display: block; font-weight: 400; font-size: .7rem; color: var(--muted); }
.slot[aria-pressed="true"] { background: var(--red); border-color: var(--red); color: #fff; }
.slot[aria-pressed="true"] small { color: #fff; }
.slot:disabled { opacity: .45; cursor: not-allowed; text-decoration: line-through; }

/* ---------- Konsèp paj enfo ---------- */
.split { display: grid; gap: 2rem; align-items: center; }
@media (min-width: 860px) { .split { grid-template-columns: 1fr 1fr; } .split.reverse > :first-child { order: 2; } }
.split img { border-radius: var(--radius); box-shadow: var(--shadow); width: 100%; aspect-ratio: 4 / 3; object-fit: cover; }
.map-frame { width: 100%; height: 340px; border: 0; border-radius: var(--radius); }
.info-list li { display: flex; gap: .75rem; padding: .7rem 0; border-bottom: 1px solid var(--border); }
.info-list strong { min-width: 90px; }
.stat-band { display: grid; grid-template-columns: repeat(2, 1fr); gap: 1rem; text-align: center; }
@media (min-width: 768px) { .stat-band { grid-template-columns: repeat(4, 1fr); } }
.stat-band strong { display: block; font-family: var(--font-head); font-size: 2.2rem; color: var(--accent-text); }

/* ---------- Tabs kont ---------- */
.tabs { display: flex; gap: .5rem; margin-bottom: 1.25rem; }
.tabs button { flex: 1; padding: .7rem; border: 0; border-bottom: 3px solid var(--border); background: none; color: var(--muted); font: 600 1rem var(--font-body); cursor: pointer; }
.tabs button[aria-selected="true"] { color: var(--text); border-color: var(--red); }
.narrow { max-width: 520px; margin-inline: auto; }

/* ---------- Toast ---------- */
.toast-region { position: fixed; z-index: 400; left: 50%; bottom: 1rem; transform: translateX(-50%); display: flex; flex-direction: column; gap: .5rem; width: min(420px, 100% - 2rem); pointer-events: none; }
.toast { pointer-events: auto; display: flex; align-items: flex-start; gap: .7rem; padding: .85rem 1rem; border-radius: var(--radius-sm); background: #1d1a16; color: #fff; border-left: 5px solid var(--amber); box-shadow: var(--shadow); animation: toastIn .3s both; }
.toast.success { border-color: #4ade80; }
.toast.error { border-color: #ff6b6b; }
.toast.out { animation: toastOut .25s both; }
.toast button { margin-left: auto; background: none; border: 0; color: inherit; font-size: 1.2rem; cursor: pointer; padding: 0 .25rem; }

/* ---------- Modal / dialog ---------- */
dialog { border: 0; padding: 0; border-radius: var(--radius); background: var(--surface); color: var(--text); box-shadow: var(--shadow); max-width: min(520px, 100% - 2rem); width: 100%; }
dialog::backdrop { background: rgba(5, 8, 6, .65); backdrop-filter: blur(3px); }
dialog[open] { animation: rise .25s both; }
.modal-body { padding: 1.5rem; }
.modal-actions { display: flex; justify-content: flex-end; gap: .6rem; margin-top: 1.25rem; flex-wrap: wrap; }
.search-dialog { max-width: 640px; margin-top: 8vh; }
.search-form { display: flex; align-items: center; gap: .5rem; padding: .6rem .75rem; border-bottom: 1px solid var(--border); }
.search-form input { border: 0; box-shadow: none !important; font-size: 1.1rem; }
.search-results { max-height: 60vh; overflow: auto; padding: .75rem 1rem 1rem; }
.search-results h3 { font-family: var(--font-body); font-size: .8rem; text-transform: uppercase; letter-spacing: .1em; color: var(--muted); margin: 1rem 0 .4rem; }
.search-results a { display: block; padding: .55rem .6rem; border-radius: var(--radius-sm); color: var(--text); text-decoration: none; }
.search-results a:hover, .search-results a:focus-visible { background: var(--surface-2); }

/* ---------- Skeleton / vid / erè ---------- */
.skeleton { position: relative; overflow: hidden; background: var(--surface-2); border-radius: var(--radius-sm); min-height: 1em; }
.skeleton::after { content: ''; position: absolute; inset: 0; transform: translateX(-100%); background: linear-gradient(90deg, transparent, color-mix(in srgb, var(--text) 10%, transparent), transparent); animation: shimmer 1.3s infinite; }
.sk-card { height: 340px; border-radius: var(--radius); }
.sk-line { height: 14px; margin: .5rem 0; }
.state { text-align: center; padding: 2.5rem 1rem; border: 2px dashed var(--border); border-radius: var(--radius); color: var(--muted); }
.state svg { width: 56px; height: 56px; fill: none; stroke: currentColor; stroke-width: 1.4; stroke-linecap: round; stroke-linejoin: round; margin: 0 auto .6rem; }
.state h3 { color: var(--text); font-family: var(--font-body); }
.state.error { border-color: var(--err); color: var(--err); }

/* ---------- Footer ---------- */
.promo-bar { background: var(--red); color: #fff; text-align: center; padding: .7rem 1rem; font-weight: 600; font-size: .9rem; letter-spacing: .04em; display: flex; justify-content: center; gap: 1rem; flex-wrap: wrap; }
.promo-bar a { color: var(--amber); font-weight: 800; }
.site-footer { background: #0b120e; color: #e8e0d2; padding-top: 3rem; }
.site-footer a { color: #f6c35e; }
.site-footer .brand { color: #fff; }
.site-footer .muted { color: #a8a090; }
.footer-grid { display: grid; gap: 2rem; grid-template-columns: 1fr; padding-bottom: 2rem; }
@media (min-width: 640px) { .footer-grid { grid-template-columns: repeat(2, 1fr); } }
@media (min-width: 1024px) { .footer-grid { grid-template-columns: 1.4fr 1fr 1fr 1.2fr; } }
.footer-title { font-family: var(--font-body); font-size: .85rem; text-transform: uppercase; letter-spacing: .12em; color: var(--amber); margin-bottom: .8rem; }
.site-footer li { padding: .2rem 0; }
.social { display: flex; flex-wrap: wrap; gap: .5rem; margin-top: .75rem; }
.social a { padding: .35rem .8rem; border: 1px solid #ffffff33; border-radius: 999px; text-decoration: none; font-size: .85rem; }
.social a:hover { background: var(--amber); color: #000; }
.footer-bottom { display: flex; justify-content: space-between; gap: 1rem; flex-wrap: wrap; border-top: 1px solid #ffffff1f; padding: 1.2rem 0 1.5rem; font-size: .88rem; color: #a8a090; }

/* ---------- Animasyon ---------- */
.reveal { opacity: 0; transform: translateY(22px); transition: opacity .7s, transform .7s; }
.reveal.in { opacity: 1; transform: none; }
@keyframes rise { from { opacity: 0; transform: translateY(16px); } to { opacity: 1; transform: none; } }
@keyframes toastIn { from { opacity: 0; transform: translateY(14px); } to { opacity: 1; transform: none; } }
@keyframes toastOut { to { opacity: 0; transform: translateY(10px); } }
@keyframes shimmer { to { transform: translateX(100%); } }
@keyframes pulse { 0%, 100% { box-shadow: 0 0 0 0 rgba(252, 163, 17, .55); } 50% { box-shadow: 0 0 0 10px rgba(252, 163, 17, 0); } }
@keyframes draw { to { stroke-dashoffset: 0; } }
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation-duration: .001ms !important; animation-iteration-count: 1 !important; transition-duration: .001ms !important; scroll-behavior: auto !important; }
  .reveal { opacity: 1; transform: none; }
}

/* ---------- Gwo ekran ---------- */
@media (min-width: 1440px) { .container { width: min(1320px, 100% - 4rem); } html { font-size: 17px; } }
@media print { .site-header, .promo-bar, .site-footer, .toast-region { display: none !important; } }
MG_EOF_25
mkdir -p "public/img"
cat > 'public/img/favicon.svg' <<'MG_EOF_26'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><circle cx="32" cy="32" r="31" fill="#c1121f"/><path d="M16 46V20l16 16 16-16v26" fill="none" stroke="#fff7e6" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><path d="M32 17c0-5 4-8 10-8-.3 5.500-4 9-10 8Z" fill="#fca311"/></svg>
MG_EOF_26
mkdir -p "public/img"
base64 -d > 'public/img/icon-192.png' <<'MG_EOF_27'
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
