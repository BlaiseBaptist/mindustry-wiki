#!/usr/bin/env python3
"""Static server for the generated wiki (safe to expose through Tailscale Funnel).

Static files: GET/HEAD only; no directory listings; no dotfiles; never follows paths outside the
site root; custom 404 page; conservative security headers.

The one writable thing is the shared blueprint library, /api/blueprints, kept in
data/blueprints.json next to this script (outside build/, so rebuilds never touch it):
  GET    /api/blueprints              -> [{id, str, name, w, h, n, added}]
  POST   /api/blueprints  {"str": s}  -> {id, token} (token lets that browser delete it later)
  DELETE /api/blueprints/<id>  with header X-Delete-Token: <token>, or from a tailnet admin
  GET    /api/session             -> {admin, login}
Admins are visitors on the tailnet-only URL: Tailscale Serve adds Tailscale-User-Login for signed-in
tailnet users and strips any copy a client sends; Funnel (public) traffic never carries it and is
marked with Tailscale-Funnel-Request. The server only listens on 127.0.0.1, so nothing else can
reach it to forge the header.
Every upload is decoded here to check it is a real schematic; name/size come from the data itself.
"""
import base64, hashlib, hmac, http.server, json, os, secrets, struct, sys, threading, time, zlib
from pathlib import Path

ROOT = Path(sys.argv[2] if len(sys.argv) > 2 else Path(__file__).parent / "build" / "site").resolve()
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8747
HOST = sys.argv[3] if len(sys.argv) > 3 else os.environ.get("BIND_HOST", "127.0.0.1")
LIB = Path(os.environ.get("BLUEPRINT_LIB", Path(__file__).resolve().parent / "data" / "blueprints.json"))
MAX_STR = 400_000      # base64 chars per schematic
MAX_ENTRIES = 5000
MAX_TILES = 100_000
lib_lock = threading.Lock()


def read_lib():
    try:
        return json.loads(LIB.read_text())
    except FileNotFoundError:
        return []


def write_lib(entries):
    LIB.parent.mkdir(parents=True, exist_ok=True)
    tmp = LIB.with_suffix(".tmp")
    tmp.write_text(json.dumps(entries, separators=(",", ":")))
    os.replace(tmp, LIB)


def schematic_info(s):
    """Decode just enough of a schematic string (mindustry.game.Schematics) to validate it."""
    raw = base64.b64decode(s, validate=True)
    if raw[:4] != b"msch":
        raise ValueError("not a schematic")
    d = zlib.decompressobj()
    data = d.decompress(raw[5:], 8 << 20)
    if d.unconsumed_tail:
        raise ValueError("too large")
    p = 0

    def take(n):
        nonlocal p
        if p + n > len(data):
            raise ValueError("truncated")
        p += n
        return data[p - n:p]

    def utf():
        return take(struct.unpack(">H", take(2))[0]).decode("utf-8", "replace")

    w, h = struct.unpack(">hh", take(4))
    tags = {}
    for _ in range(take(1)[0]):
        k = utf()
        tags[k] = utf()
    for _ in range(take(1)[0]):
        utf()
    (n,) = struct.unpack(">i", take(4))
    if not (0 < w <= 4096 and 0 < h <= 4096 and 0 <= n <= MAX_TILES):
        raise ValueError("bad size")
    return {"name": (tags.get("name") or "unnamed")[:200], "w": w, "h": h, "n": n}


def tailnet_login(headers):
    """The signed-in tailnet user behind this request, or None for Funnel/public traffic."""
    if headers.get("Tailscale-Funnel-Request") is not None:
        return None
    return (headers.get("Tailscale-User-Login") or "").strip() or None


def token_hash(t):
    return hashlib.sha256(t.encode()).hexdigest()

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
        if self.path.startswith("/api/"):
            self.send_header("Cache-Control", "no-store")
        elif self.path.startswith("/assets/") and "?v=" in self.path:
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

    # ---- shared blueprint library ----
    def _json(self, code, obj):
        body = json.dumps(obj, separators=(",", ":")).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def do_GET(self):
        if self.path.split("?")[0] == "/api/blueprints":
            with lib_lock:
                entries = read_lib()
            return self._json(200, [{k: v for k, v in e.items() if k != "tok"} for e in entries])
        if self.path.split("?")[0] == "/api/session":
            login = tailnet_login(self.headers)
            return self._json(200, {"admin": bool(login), "login": login})
        return super().do_GET()

    def do_POST(self):
        if self.path != "/api/blueprints":
            return self._refuse()
        try:
            n = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            n = -1
        if not 0 < n <= MAX_STR + 1000:
            return self._json(413, {"error": "too large"})
        try:
            s = "".join(str(json.loads(self.rfile.read(n))["str"]).split())
            if len(s) > MAX_STR:
                raise ValueError("too large")
            info = schematic_info(s)
        except Exception as e:  # noqa: BLE001 - any bad input is the client's fault
            return self._json(400, {"error": f"not a valid schematic ({e})"})
        with lib_lock:
            entries = read_lib()
            for e in entries:
                if e["str"] == s:
                    return self._json(200, {"id": e["id"], "dup": True})
            if len(entries) >= MAX_ENTRIES:
                return self._json(507, {"error": "library full"})
            tok = secrets.token_urlsafe(18)
            e = {"id": secrets.token_hex(6), "str": s, **info, "added": int(time.time() * 1000), "tok": token_hash(tok)}
            entries.insert(0, e)
            write_lib(entries)
        return self._json(201, {"id": e["id"], "token": tok})

    def do_DELETE(self):
        pre = "/api/blueprints/"
        if not self.path.startswith(pre):
            return self._refuse()
        bid, tok = self.path[len(pre):], self.headers.get("X-Delete-Token", "")
        with lib_lock:
            entries = read_lib()
            hit = next((e for e in entries if e["id"] == bid), None)
            if not hit:
                return self._json(404, {"error": "no such blueprint"})
            owner = tok and hmac.compare_digest(hit["tok"], token_hash(tok))
            if not owner and not tailnet_login(self.headers):
                return self._json(403, {"error": "only the browser that shared it can remove it"})
            entries.remove(hit)
            write_lib(entries)
        return self._json(200, {"ok": True})

    def _refuse(self):
        self.send_response(405)
        self.send_header("Allow", "GET, HEAD")
        self.send_header("Content-Length", "0")
        self.end_headers()

    do_PUT = do_PATCH = do_OPTIONS = do_CONNECT = do_TRACE = _refuse

    def log_message(self, fmt, *args):
        pass  # no access logs

if __name__ == "__main__":
    http.server.ThreadingHTTPServer.daemon_threads = True
    with http.server.ThreadingHTTPServer((HOST, PORT), Handler) as srv:
        srv.serve_forever()
