#!/bin/bash
export QL_DIR=/ql
export QlPort=5700
export NODE_OPTIONS=--max-old-space-size=256
cd /ql
./docker/docker-entrypoint.sh > /tmp/ql.log 2>&1 &
# 等入口完成配置检测并启动 pm2 后，杀掉 pm2 省内存，直接前台跑青龙 node
(
  for i in $(seq 1 60); do
    sleep 10
    if grep -q '容器启动成功' /tmp/ql.log 2>/dev/null; then
      echo "[slim] entrypoint done, killing pm2, starting node directly" >> /tmp/ql.log
      pm2 kill >> /tmp/ql.log 2>&1
      sleep 2
      cd /ql && node /ql/static/build/app.js >> /tmp/ql.log 2>&1 &
      break
    fi
  done
) &
echo "[proxy] proxy 3000 -> 5700"
exec python3 - <<'PY'
import http.client, subprocess, html
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

def diag():
    out = []
    for name, cmd in [('ps', 'ps aux | head -15'), ('listen', 'netstat -tlnp 2>/dev/null'),
                      ('ql.log', 'tail -40 /tmp/ql.log')]:
        try:
            r = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=10)
            out.append(f"== {name} ==\n{r.stdout}{r.stderr}")
        except Exception as e:
            out.append(f"== {name} == {e}")
    return html.escape("\n".join(out))

class H(BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def _proxy(self):
        length = int(self.headers.get('Content-Length') or 0)
        body = self.rfile.read(length) if length else None
        headers = {k: v for k, v in self.headers.items() if k.lower() not in ('host', 'connection', 'content-length')}
        try:
            conn = http.client.HTTPConnection('127.0.0.1', 5700, timeout=30)
            conn.request(self.command, self.path, body=body, headers=headers)
            resp = conn.getresponse()
            data = resp.read()
            self.send_response(resp.status, resp.reason)
            for k, v in resp.getheaders():
                if k.lower() not in ('connection', 'transfer-encoding', 'content-length'):
                    self.send_header(k, v)
            self.send_header('Content-Length', str(len(data)))
            self.end_headers()
            if self.command != 'HEAD':
                self.wfile.write(data)
        except Exception:
            msg = ('<html><body><h3>Qinglong is starting...</h3><pre>' + diag() + '</pre></body></html>').encode()
            self.send_response(503)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.send_header('Content-Length', str(len(msg)))
            self.end_headers()
            self.wfile.write(msg)
    do_GET = do_POST = do_PUT = do_DELETE = do_PATCH = do_HEAD = do_OPTIONS = _proxy
    def log_message(self, *a):
        pass

ThreadingHTTPServer(('0.0.0.0', 3000), H).serve_forever()
PY
