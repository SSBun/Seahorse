import json
import sys
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

fixture = Path(sys.argv[1]).read_bytes()
port = int(sys.argv[2])

class Handler(BaseHTTPRequestHandler):
    def send_body(self, status, mime, content):
        self.send_response(status)
        self.send_header('Content-Type', mime)
        self.send_header('Content-Length', str(len(content)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(content)

    def do_GET(self):
        path = urlsplit(self.path).path
        if path == '/tophub':
            # 固定传输等待，用于比较不同实现下的总耗时。
            time.sleep(0.08)
            self.send_body(200, 'text/html; charset=utf-8', fixture)
        elif path == '/favicon.ico':
            self.send_body(200, 'image/x-icon', b'')
        else:
            self.send_body(404, 'text/plain', b'not found')

    def do_POST(self):
        if self.path != '/agent/parse':
            self.send_body(404, 'text/plain', b'not found')
            return
        request = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        if not request['message'] or not request['configuration']['model']:
            self.send_body(400, 'text/plain', b'bad fixture request')
            return
        # 本地替身模拟服务等待，没有模型推理或外部请求。
        time.sleep(0.25)
        reply = {'text': json.dumps({'title': '今日热榜', 'summary': '热榜聚合', 'tags': []}, ensure_ascii=False)}
        self.send_body(200, 'application/json', json.dumps(reply).encode())

ThreadingHTTPServer(('127.0.0.1', port), Handler).serve_forever()
