#!/usr/bin/env python3
"""Read-only static server for the generated wiki (safe to expose through Tailscale Funnel).

Only GET/HEAD; no directory listings; no dotfiles; never follows paths outside the site root;
custom 404 page; conservative security headers.
"""
import http.server, os, sys
from pathlib import Path

ROOT = Path(sys.argv[2] if len(sys.argv) > 2 else Path(__file__).parent / "build" / "site").resolve()
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8747

HEADERS = {
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
    "Content-Security-Policy": "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; script-src 'self'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
    "Permissions-Policy": "interest-cohort=()",
}

class Handler(http.server.SimpleHTTPRequestHandler):
    server_version = "wiki"
    sys_version = ""

    def __init__(self, *a, **kw):
        super().__init__(*a, directory=str(ROOT), **kw)

    def end_headers(self):
        for k, v in HEADERS.items():
            self.send_header(k, v)
        # versioned assets (?v=hash) can be cached for good; everything else revalidates
        if self.path.startswith("/assets/") and "?v=" in self.path:
            self.send_header("Cache-Control", "public, max-age=31536000, immutable")
        elif self.path.startswith("/icons/"):
            self.send_header("Cache-Control", "public, max-age=3600")
        else:
            self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    def translate_path(self, path):
        p = Path(super().translate_path(path)).resolve()
        # stay inside the site root, refuse dotfiles anywhere in the path
        if (p != ROOT and ROOT not in p.parents) or any(part.startswith(".") for part in p.relative_to(ROOT).parts if p != ROOT):
            return str(ROOT / "__forbidden__")
        return str(p)

    def list_directory(self, path):
        self.send_error(404)
        return None

    def send_error(self, code, message=None, explain=None):
        page = ROOT / "404.html"
        if code == 404 and page.is_file():
            body = page.read_bytes()
            self.send_response(404)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            if self.command != "HEAD":
                self.wfile.write(body)
            return
        super().send_error(code, message, explain)

    def _refuse(self):
        self.send_response(405)
        self.send_header("Allow", "GET, HEAD")
        self.send_header("Content-Length", "0")
        self.end_headers()

    do_POST = do_PUT = do_DELETE = do_PATCH = do_OPTIONS = do_CONNECT = do_TRACE = _refuse

    def log_message(self, fmt, *args):
        pass  # no access logs

if __name__ == "__main__":
    http.server.ThreadingHTTPServer.daemon_threads = True
    with http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler) as srv:
        srv.serve_forever()
