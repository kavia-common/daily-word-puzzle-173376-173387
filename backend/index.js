// Minimal Express app (CommonJS). Load dotenv if .env present.
const fs = require('fs');
if (fs.existsSync('.env')) { try { require('dotenv').config(); } catch (e) { /* ignore if dotenv missing */ } }
const express = require('express');
const path = require('path');
const STORE_FILE = path.resolve(__dirname, 'data.json');
function readStore(){ try { return JSON.parse(fs.readFileSync(STORE_FILE,'utf8')||'{}'); } catch (e) { return {}; } }
function writeStore(obj){ const tmp = STORE_FILE + '.tmp'; fs.writeFileSync(tmp, JSON.stringify(obj, null, 2)); fs.renameSync(tmp, STORE_FILE); }
const app = express();
app.use(express.json());
app.get('/health', (req, res) => res.json({ status: 'ok' }));
app.get('/', (req, res) => res.send('hello'));
app.post('/save', (req, res) => { const s = readStore(); s.last = { body: req.body, ts: Date.now() }; writeStore(s); res.json({ saved: true }); });
const PORT = process.env.PORT || 3000;
const server = app.listen(PORT, '0.0.0.0', () => console.log(`listening ${PORT}`));
module.exports = server;
