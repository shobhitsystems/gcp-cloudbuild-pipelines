import os
import time
import platform
from http.server import HTTPServer, BaseHTTPRequestHandler
import json

PORT     = int(os.environ.get("PORT", 8080))
ENV      = os.environ.get("ENV", "unknown")
REVISION = os.environ.get("K_REVISION", "local")
START    = time.time()


class Handler(BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass  # suppress default access logs

    def do_GET(self):
        if self.path == "/health":
            self._json(200, {"status": "ok"})
        elif self.path == "/info":
            self._json(200, {
                "runtime":    f"Python {platform.python_version()}",
                "env":        ENV,
                "revision":   REVISION,
                "uptime_sec": int(time.time() - START),
            })
        else:
            self._html()

    def _json(self, code, data):
        body = json.dumps(data).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _html(self):
        body = f"""<!DOCTYPE html>
<html><head><meta charset="UTF-8"><title>Python Pipeline Demo</title>
<style>body{{font-family:system-ui,sans-serif;max-width:600px;margin:60px auto;padding:0 20px}}
h1{{font-size:1.4rem}}.badge{{background:#d1fae5;color:#065f46;font-size:.75rem;font-weight:600;padding:2px 10px;border-radius:99px}}
.card{{background:#f8f8f8;border:1px solid #e5e5e5;border-radius:8px;padding:1rem;margin:1rem 0}}
.label{{font-size:.75rem;color:#888;font-weight:600;text-transform:uppercase}}
.val{{font-family:monospace;margin-top:2px}}a{{color:#2563eb}}</style></head>
<body>
<h1>Python Pipeline Demo</h1>
<span class="badge">live on Cloud Run</span>
<div class="card"><div class="label">Runtime</div>
  <div class="val">Python {platform.python_version()}</div></div>
<div class="card"><div class="label">Cloud Run revision</div>
  <div class="val">{REVISION}</div></div>
<div class="card"><div class="label">Pipeline</div>
  <div class="val">pytest → flake8 → docker build → trivy scan → Artifact Registry → Cloud Run</div></div>
<p><a href="/info">JSON info</a> · <a href="/health">Health</a></p>
<hr style="border:none;border-top:1px solid #e5e5e5;margin:2rem 0">
<p style="font-size:.85rem;color:#888">Built by <a href="https://shobhitsystems.com">Shobhit Systems</a></p>
</body></html>""".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    server = HTTPServer(("", PORT), Handler)
    print(f"Python demo on :{PORT} | env={ENV} | revision={REVISION}")
    server.serve_forever()
