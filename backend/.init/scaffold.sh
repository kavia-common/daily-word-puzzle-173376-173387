#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/daily-word-puzzle-173376-173387/backend"
mkdir -p "$WORKSPACE" && cd "$WORKSPACE"
if [ ! -f package.json ]; then
  cat > package.json <<'JSON'
{
  "name": "backend",
  "version": "0.1.0",
  "private": true,
  "main": "index.js",
  "type": "commonjs",
  "engines": { "node": ">=18" },
  "scripts": {
    "start": "node ./index.js",
    "dev": "nodemon ./index.js",
    "test": "node test/smoke.js"
  },
  "dependencies": {
    "express": "4.18.2"
  },
  "devDependencies": {
    "nodemon": "2.0.22",
    "dotenv": "16.3.1"
  }
}
JSON
fi
# index.js: load dotenv if .env exists (ensures non-interactive runs pick it up after deps installed)
if [ ! -f index.js ]; then
  cat > index.js <<'NODE'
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
NODE
fi
# .env.example
if [ ! -f .env.example ]; then
  cat > .env.example <<'ENV'
PORT=3000
NODE_ENV=development
ENV
fi
# .gitignore
if [ ! -f .gitignore ]; then
  cat > .gitignore <<'G'
node_modules
.env
data.json
G
fi
# smoke test template
mkdir -p test
if [ ! -f test/smoke.js ]; then
  cat > test/smoke.js <<'TEST'
const assert = require('assert');
const http = require('http');
const child = require('child_process');
const fs = require('fs');
const path = require('path');
const tmpdir = require('os').tmpdir();
const out = path.join(tmpdir, `smoke_stdout_${process.pid}.log`);
const err = path.join(tmpdir, `smoke_stderr_${process.pid}.log`);
const PORT = process.env.PORT || 3002;
const env = Object.assign({ PORT }, process.env);
const server = child.spawn(process.execPath, ['index.js'], { env, stdio: ['ignore', fs.openSync(out,'a'), fs.openSync(err,'a')] });
let killed = false;
function cleanup(code){ if(!killed){ try{ process.kill(-server.pid, 'SIGTERM'); }catch(e){} killed=true; } if(code) process.exit(code); }
process.on('exit', () => cleanup()); process.on('SIGINT', () => cleanup(130)); process.on('uncaughtException', (e) => { console.error(e); cleanup(2); });
const MAX=20; let tries=0; (function probe(){
  const req = http.get({ hostname: '127.0.0.1', port: PORT, path: '/health', timeout: 2000 }, res => {
    let d=''; res.on('data', c => d+=c); res.on('end', ()=>{
      try{ const j=JSON.parse(d); assert.strictEqual(j.status, 'ok'); cleanup(); console.log('smoke ok'); } catch(e){ if(++tries<MAX) setTimeout(probe, 500); else { console.error('smoke failed', e); cleanup(2); } }
    });
  });
  req.on('error', ()=>{ if(++tries<MAX) setTimeout(probe, 500); else { console.error('smoke failed'); cleanup(2); } });
})();
TEST
fi
