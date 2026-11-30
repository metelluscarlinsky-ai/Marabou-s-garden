const express = require('express');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(__dirname));

// Wout pou paj yo (san ekstansyon .html)
app.get('/', (req, res) => res.sendFile(path.join(__dirname, 'index.html')));
app.get('/menu', (req, res) => res.sendFile(path.join(__dirname, 'menu.html')));
app.get('/ambians', (req, res) => res.sendFile(path.join(__dirname, 'ambians.html')));
app.get('/rezèvasyon', (req, res) => res.sendFile(path.join(__dirname, 'rezèvasyon.html')));

// Wout pou API rezèvasyon an
let rezèvasyonLis = [];
app.post('/api/rezèvasyon', (req, res) => {
    try {
        const { non, telefon, dat, moun } = req.body;
        if (!non || !telefon || !dat || !moun) {
            return res.status(400).json({ siksè: false, mesaj: "Tanpri ranpli tout chan yo." });
        }
        const nouvoRezèvasyon = { id: Date.now(), non, telefon, dat, moun, datKreye: new Date().toISOString() };
        rezèvasyonLis.push(nouvoRezèvasyon);
        
        console.log("--- NOUVO REZÈVASYON ---");
        console.log(nouvoRezèvasyon);
        
        res.json({ siksè: true, mesaj: `Mèsi ${non} ! Rezèvasyon w pou ${moun} moun nan dat ${dat} a byen resevwa.` });
    } catch (erè) {
        res.status(500).json({ siksè: false, mesaj: "Erè sèvè." });
    }
});

// Wout pou manadjè a wè rezèvasyon yo
app.get('/api/rezèvasyon', (req, res) => res.json({ total: rezèvasyonLis.length, rezèvasyon: rezèvasyonLis }));

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Sèvè Marabou's Garden ap kouri sou pò ${PORT}`);
});
