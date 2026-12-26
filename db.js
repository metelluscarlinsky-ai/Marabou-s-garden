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
