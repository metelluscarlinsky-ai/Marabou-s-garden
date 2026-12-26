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
app.get('/avis', (req, res) => res.sendFile(path.join(__dirname, 'avis.html')));
app.get('/admin-marabou', (req, res) => res.sendFile(path.join(__dirname, 'admin.html')));

// Baz done tanporè
let ordersList = [];
let reservationsList = [];
let reviewsList = [
    { id: 1, name: "Jean-Marc D.", rating: 5, comment: "Pi bon burger mwen te manje nan anpil tan! Vyann nan te byen kuit epi sòs la te gou.", date: new Date().toISOString() },
    { id: 2, name: "Sarah L.", rating: 5, comment: "Ambians lan trè bèl epi mizik lan byen chwazi. Mwen te pase yon bèl moman ak fanmi mwen.", date: new Date().toISOString() }
];

// --- API POU KLIYAN YO ---
app.post('/api/orders', (req, res) => { /* Menm kòd la */ });
app.post('/api/reservations', (req, res) => { /* Menm kòd la */ });

// API pou jwenn tout avis yo
app.get('/api/reviews', (req, res) => {
    res.json(reviewsList);
});

// API pou voye yon nouvo avis
app.post('/api/reviews', (req, res) => {
    try {
        const { name, rating, comment } = req.body;
        if (!name || !rating || !comment) {
            return res.status(400).json({ success: false, message: "Tanpri ranpli tout chan yo." });
        }
        
        const newReview = {
            id: Date.now(),
            name,
            rating: parseInt(rating),
            comment,
            date: new Date().toISOString()
        };
        
        reviewsList.unshift(newReview); // Mete l anlè a
        res.json({ success: true, message: "Mèsi anpil pou avis ou a!" });
    } catch (error) {
        res.status(500).json({ success: false, message: "Erè sèvè." });
    }
});


// --- API POU ADMIN LAN ---
app.get('/api/admin/orders', (req, res) => res.json(ordersList));
app.get('/api/admin/reservations', (req, res) => res.json(reservationsList));
app.patch('/api/admin/orders/:id', (req, res) => { /* Menm kòd la */ });
app.patch('/api/admin/reservations/:id', (req, res) => { /* Menm kòd la */ });

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Sèvè ap kouri sou pò ${PORT}`);
});
