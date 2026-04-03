import os
import time
import threading
import urllib.request
from http.server import HTTPServer, BaseHTTPRequestHandler

PORT = int(os.environ.get("PORT", 8080))

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"OK")

    def log_message(self, format, *args):
        pass  # suppress access logs

def self_ping():
    url = os.environ["RENDER_EXTERNAL_URL"] + "/"
    while True:
        time.sleep(60)
        try:
            urllib.request.urlopen(url, timeout=10)
        except Exception:
            pass

threading.Thread(target=self_ping, daemon=True).start()
HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
