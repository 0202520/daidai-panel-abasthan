#!/bin/bash
export QL_DIR=/ql
export QlPort=5700
cd /ql
./docker/docker-entrypoint.sh &
echo "[proxy] qinglong entrypoint started, proxy 3000 -> 5700"
exec python3 - <<'PY'
import http.client
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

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
            msg = b'<html><body><h3>Qinglong is starting, please refresh in a minute...</h3></body></html>'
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
