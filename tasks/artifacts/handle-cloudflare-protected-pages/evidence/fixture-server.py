#!/usr/bin/env python3
"""仅在127.0.0.1提供受控验证页，供手动流程诊断，不连接真实验证服务。"""
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from pathlib import Path
from collections import Counter
import json
import threading
import sys

ROOT = Path(__file__).resolve().parent
COUNTS = Counter()
LOCK = threading.Lock()
PAGE = '''<!doctype html><html><head><title>Verified fixture article</title>
<meta property="og:title" content="Verified fixture title">
<meta name="description" content="Verified fixture description">
<meta property="og:image" content="/poster.png"><meta property="og:site_name" content="Fixture Site">
<meta name="csrf-token" content="FIXTURE_META_SECRET"><link rel="icon" href="/favicon.png"></head>
<body><h1>Verified fixture article</h1><p>Readable protected article content after normal verification.</p>
<form><textarea>FIXTURE_FORM_SECRET</textarea><input type="password" value="FIXTURE_PASSWORD_SECRET"></form>
<div contenteditable="true">FIXTURE_EDIT_SECRET</div><p hidden>FIXTURE_HIDDEN_SECRET</p>
<a href="/other">Other article</a></body></html>'''
CHALLENGE = '''<!doctype html><html><head><title>Just a moment...</title>
<script>window._cf_chl_opt = {};</script></head><body><h1>Fixture verification</h1>
<p>This is a local diagnostic fixture, not a Cloudflare verification service.</p>
<form method="post" action="/complete"><button id="complete">Complete fixture verification</button></form></body></html>'''


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def record(self):
        with LOCK:
            COUNTS[f"{self.command} {self.path}"] += 1
            (ROOT / 'fixture-requests.json').write_text(json.dumps(COUNTS, indent=2) + '\n')

    def send(self, status, text, headers=None):
        self.send_response(status)
        self.send_header('Content-Type', 'text/html; charset=utf-8')
        self.send_header('Cache-Control', 'no-store')
        for key, value in (headers or {}).items():
            self.send_header(key, value)
        self.end_headers()
        self.wfile.write(text.encode())

    def do_GET(self):
        self.record()
        if self.path == '/protected':
            if 'fixture_access=1' in self.headers.get('Cookie', ''):
                self.send(200, PAGE)
            else:
                self.send(403, CHALLENGE, {'cf-mitigated': 'challenge'})
        elif self.path == '/challenge200':
            self.send(200, CHALLENGE)
        elif self.path == '/header-challenge200':
            self.send(200, CHALLENGE.replace('Just a moment...', 'Custom verification'), {'cf-mitigated': 'challenge'})
        elif self.path == '/forbidden':
            self.send(403, '<html><title>Forbidden</title><body>Access denied by fixture policy.</body></html>')
        elif self.path == '/normal':
            self.send(200, PAGE)
        elif self.path == '/turnstile-article':
            self.send(200, '<html><title>Cloudflare integration guide</title><script src="/cdn-cgi/challenge-platform/turnstile.js"></script><body>Normal article with an embedded widget.</body></html>')
        elif self.path == '/redirect':
            self.send(302, '', {'Location': '/protected'})
        elif self.path in ['/poster.png', '/favicon.png']:
            image = ROOT.parents[3] / 'Seahorse/Assets.xcassets/AppIcon.appiconset/icon_16x16@1x.png'
            self.send_response(200)
            self.send_header('Content-Type', 'image/png')
            self.end_headers()
            self.wfile.write(image.read_bytes())
        elif self.path == '/other':
            self.send(200, '<html><title>Other article</title><body>Must not replace the original bookmark.</body></html>')
        else:
            self.send(404, 'Not found')

    def do_POST(self):
        self.record()
        if self.path == '/complete':
            self.send(303, '', {'Location': '/protected', 'Set-Cookie': 'fixture_access=1; Path=/; SameSite=Lax'})
        else:
            self.send(404, 'Not found')


server = ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1]) if len(sys.argv) > 1 else 0), Handler)
(ROOT / 'fixture.json').write_text(json.dumps({'baseURL': f'http://127.0.0.1:{server.server_port}'}, indent=2) + '\n')
server.serve_forever()
