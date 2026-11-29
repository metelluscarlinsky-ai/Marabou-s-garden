const express = require('express');
const bodyParser = require('body-parser');
const path = require('path');

const app = express();
const PORT = 3000;

// Sa pèmèt sèvè a li done ki soti nan fòm lan
app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());

// Sa pèmèt sèvè a sèvi fichye HTML ak foto w yo
app.use(express.static(__dirname));

// Wout (Route) pou resevwa rezèvasyon yo
app.post('/api/rezèvasyon', (req, res) => {
    const { non, telefon, dat, moun } = req.body;
    
    // Isit la, nan yon vrè sit, ou ta sove enfòmasyon sa yo nan yon baz done (Database)
    console.log("--- NOUVO REZÈVASYON ---");
    console.log(`Non: ${non}`);
    console.log(`Telefòn: ${telefon}`);
    console.log(`Dat: ${dat}`);
    console.log(`Kantite moun: ${moun}`);
    console.log("------------------------");

    // Voye yon repons tounen bay kliyan an
    res.json({ 
        siksè: true, 
        mesaj: `Mèsi ${non} ! Rezèvasyon w pou ${moun} moun nan dat ${dat} a byen resevwa. N ap kontakte w sou ${telefon}.` 
    });
});

// Kòmanse sèvè a
app.listen(PORT, () => {
    console.log(`Sèvè Marabou's Garden ap kouri sou: http://localhost:${PORT}`);
});
