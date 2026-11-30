const express = require('express');
const path = require('path');

const app = express();
// Render ap bay pò a nan process.env.PORT. Si w sou lokal, l ap itilize 3000.
const PORT = process.env.PORT || 3000;

// Middleware pou li done JSON ak fòm
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Sèvi ak fichye estatik (HTML, foto, CSS) ki nan menm dosye a
app.use(express.static(__dirname));

// Yon ti "baz done" tanporè pou n ka teste (li ap efase si sèvè a restart)
let rezèvasyonLis = [];

// --- ROUTES (WOUT) ---

// 1. Wout pou afiche paj akèy la
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

// 2. Wout pou resevwa rezèvasyon yo (POST)
app.post('/api/rezèvasyon', (req, res) => {
    try {
        const { non, telefon, dat, moun } = req.body;
        
        // Verifikasyon debaz
        if (!non || !telefon || !dat || !moun) {
            return res.status(400).json({ 
                siksè: false, 
                mesaj: "Tanpri ranpli tout chan yo." 
            });
        }

        const nouvoRezèvasyon = {
            id: Date.now(),
            non,
            telefon,
            dat,
            moun,
            datKreye: new Date().toISOString()
        };

        // Sove l nan lis la
        rezèvasyonLis.push(nouvoRezèvasyon);

        console.log("--- NOUVO REZÈVASYON ---");
        console.log(nouvoRezèvasyon);
        console.log("------------------------");

        res.json({ 
            siksè: true, 
            mesaj: `Mèsi ${non} ! Rezèvasyon w pou ${moun} moun nan dat ${dat} a byen resevwa. N ap kontakte w sou ${telefon}.` 
        });
    } catch (erè) {
        console.error("Erè nan rezèvasyon:", erè);
        res.status(500).json({ 
            siksè: false, 
            mesaj: "Gen yon erè sou sèvè a. Tanpri eseye ankò pita." 
        });
    }
});

// 3. Wout pou wè tout rezèvasyon yo (Pou manadjè a wè)
app.get('/api/rezèvasyon', (req, res) => {
    res.json({ total: rezèvasyonLis.length, rezèvasyon: rezèvasyonLis });
});

// Kòmanse sèvè a
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Sèvè Marabou's Garden ap kouri sou pò ${PORT}`);
});
