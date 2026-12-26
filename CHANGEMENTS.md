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
