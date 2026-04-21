const http = require('http');
const os   = require('os');

const PORT     = process.env.PORT     || 8080;
const ENV      = process.env.ENV      || 'unknown';
const REVISION = process.env.K_REVISION || 'local';
const start    = Date.now();

http.createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify({ status: 'ok' }));
  }
  if (req.url === '/info') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify({
      runtime: 'Node.js ' + process.version,
      env: ENV, revision: REVISION,
      hostname: os.hostname(),
      uptime_sec: Math.floor((Date.now() - start) / 1000),
    }));
  }
  res.writeHead(200, { 'Content-Type': 'text/html' });
  res.end(`<!DOCTYPE html><html><head><meta charset="UTF-8">
    <title>Node.js Pipeline Demo</title>
    <style>body{font-family:system-ui,sans-serif;max-width:600px;margin:60px auto;padding:0 20px}
    h1{font-size:1.4rem}.badge{background:#d1fae5;color:#065f46;font-size:.75rem;font-weight:600;padding:2px 10px;border-radius:99px}
    .card{background:#f8f8f8;border:1px solid #e5e5e5;border-radius:8px;padding:1rem;margin:1rem 0}
    .label{font-size:.75rem;color:#888;font-weight:600;text-transform:uppercase}
    .val{font-family:monospace;margin-top:2px}a{color:#2563eb}</style>
    </head><body>
    <h1>Node.js Pipeline Demo</h1>
    <span class="badge">live on Cloud Run</span>
    <div class="card"><div class="label">Runtime</div><div class="val">Node.js ${process.version}</div></div>
    <div class="card"><div class="label">Cloud Run revision</div><div class="val">${REVISION}</div></div>
    <div class="card"><div class="label">Pipeline</div>
      <div class="val">npm test → lint → docker build → trivy scan → Artifact Registry → Cloud Run</div></div>
    <p><a href="/info">JSON info</a> · <a href="/health">Health</a></p>
    <hr style="border:none;border-top:1px solid #e5e5e5;margin:2rem 0">
    <p style="font-size:.85rem;color:#888">Built by <a href="https://shobhitsystems.com">Shobhit Systems</a></p>
    </body></html>`);
}).listen(PORT, () => console.log(`Node.js demo on :${PORT}`));
