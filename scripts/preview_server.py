"""Tiny local server: open http://localhost:8000/preview?nb=<notebook> to see a notebook as HTML."""
import subprocess
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

ADMIN_TOKEN = "cookbook-admin-2026"


class Preview(BaseHTTPRequestHandler):
    def do_GET(self):
        q = parse_qs(urlparse(self.path).query)
        nb = q.get("nb", [""])[0]
        if self.path.startswith("/admin") and q.get("token", [""])[0] != ADMIN_TOKEN:
            return self.send_error(403)
        out = subprocess.run(f"jupyter nbconvert --to html --stdout {nb}", shell=True, capture_output=True)
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        self.end_headers()
        self.wfile.write(out.stdout)


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8000), Preview).serve_forever()
