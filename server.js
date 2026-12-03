const express = require('express');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(__dirname));

// Wout pou paj yo
app.get('/', (req, res) => res.sendFile(path.join(__dirname, 'index.html')));
app.get('/menu', (req, res) => res.sendFile(path.join(__dirname, 'menu.html')));
app.get('/ambians', (req, res) => res.sendFile(path.join(__dirname, 'ambians.html')));
app.get('/checkout', (req, res) => res.sendFile(path.join(__dirname, 'checkout.html')));
app.get('/reservation', (req, res) => res.sendFile(path.join(__dirname, 'rezèvasyon.html'))); // Nou kenbe non fichye a men URL la pi senp

// Baz done tanporè pou kòmand yo
let ordersList = [];

// Wout pou resevwa kòmand lan
app.post('/api/orders', (req, res) => {
    try {
        const { customer, items } = req.body;
        if (!customer || !items || items.length === 0) {
            return res.status(400).json({ success: false, message: "Enfòmasyon kòmand lan pa konplè." });
        }
        let total = 0;
        items.forEach(item => { total += item.price * item.quantity; });

        const newOrder = {
            id: "CMD-" + Date.now(),
            customer, items, total,
            status: "Nouvo",
            createdAt: new Date().toISOString()
        };
        ordersList.push(newOrder);

        console.log("--- NOUVO KÒMAND RESEVWA ---");
        console.log(`Kliyan: ${customer.non} (${customer.telefon})`);
        console.log(`Total: ${total} HTG`);
        console.log("-------------------------------");

        res.json({ 
            success: true, 
            message: `Mèsi ${customer.non} ! Kòmand w (${newOrder.id}) pou total ${total} HTG byen resevwa. N ap kontakte w talè.`
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: "Erè entèn sou sèvè a." });
    }
});

// Wout pou manadjè a wè tout kòmand yo
app.get('/api/orders', (req, res) => {
    res.json({ totalOrders: ordersList.length, orders: ordersList });
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Sèvè Marabou's Garden ap kouri sou pò ${PORT}`);
});
