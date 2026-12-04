const express = require('express');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(__dirname));

// --- WOUT PIBLIK YO ---
app.get('/', (req, res) => res.sendFile(path.join(__dirname, 'index.html')));
app.get('/menu', (req, res) => res.sendFile(path.join(__dirname, 'menu.html')));
app.get('/ambians', (req, res) => res.sendFile(path.join(__dirname, 'ambians.html')));
app.get('/checkout', (req, res) => res.sendFile(path.join(__dirname, 'checkout.html')));

// --- WOUT SEKRE (ADMIN) ---
// Se sèlman ou menm ki konnen lyen sa a. Piga w mete l sou paj piblik yo.
app.get('/admin-marabou', (req, res) => {
    res.sendFile(path.join(__dirname, 'admin.html'));
});

// Baz done tanporè
let ordersList = [];
let reservationsList = [];

// --- API POU KLIYAN YO ---
app.post('/api/orders', (req, res) => {
    try {
        const { customer, items } = req.body;
        if (!customer || !items || items.length === 0) {
            return res.status(400).json({ success: false, message: "Enfòmasyon pa konplè." });
        }
        let total = 0;
        items.forEach(item => { total += item.price * item.quantity; });

        const newOrder = {
            id: "CMD-" + Date.now().toString().slice(-6), // Yon ID pi kout e pi fasil
            customer, items, total,
            status: "Nouvo",
            createdAt: new Date().toISOString()
        };
        ordersList.push(newOrder);
        res.json({ success: true, message: `Mèsi ${customer.non} ! Kòmand w (${newOrder.id}) pou total ${total} HTG byen resevwa.` });
    } catch (error) {
        res.status(500).json({ success: false, message: "Erè sèvè." });
    }
});

app.post('/api/reservations', (req, res) => {
    try {
        const { non, telefon, dat, moun } = req.body;
        const newRes = { id: "RES-" + Date.now().toString().slice(-6), non, telefon, dat, moun, status: "Nouvo" };
        reservationsList.push(newRes);
        res.json({ success: true, message: `Mèsi ${non} ! Rezèvasyon w pou ${moun} moun nan dat ${dat} a byen resevwa.` });
    } catch (error) {
        res.status(500).json({ success: false, message: "Erè sèvè." });
    }
});

// --- API POU ADMIN LAN ---
// Jwenn tout kòmand yo
app.get('/api/admin/orders', (req, res) => res.json(ordersList));
// Jwenn tout rezèvasyon yo
app.get('/api/admin/reservations', (req, res) => res.json(reservationsList));

// Chanje estati yon kòmand
app.patch('/api/admin/orders/:id', (req, res) => {
    const order = ordersList.find(o => o.id === req.params.id);
    if (order) {
        order.status = req.body.status;
        res.json({ success: true });
    } else {
        res.status(404).json({ success: false, message: "Kòmand pa jwenn." });
    }
});

// Chanje estati yon rezèvasyon
app.patch('/api/admin/reservations/:id', (req, res) => {
    const resItem = reservationsList.find(r => r.id === req.params.id);
    if (resItem) {
        resItem.status = req.body.status;
        res.json({ success: true });
    } else {
        res.status(404).json({ success: false, message: "Rezèvasyon pa jwenn." });
    }
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Sèvè ap kouri sou pò ${PORT}. Admin: /admin-marabou`);
});
