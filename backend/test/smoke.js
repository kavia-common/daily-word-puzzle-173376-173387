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
