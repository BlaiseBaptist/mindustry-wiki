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
import base64, hashlib, hmac, http.server, io, json, os, re, secrets, struct, sys, threading, time, urllib.parse, zlib
from pathlib import Path

def parse_config(argv=None):
    """Parse CLI args and env for port, site root, bind host, and dev-server mode."""
    argv = list(sys.argv[1:] if argv is None else argv)
    flags = {a for a in argv if a in ("--dev", "--prod")}
    pos = [a for a in argv if a not in ("--dev", "--prod")]
    port = int(pos[0]) if len(pos) > 0 else 8747
    root = Path(pos[1] if len(pos) > 1 else Path(__file__).parent / "build" / "site").resolve()
    host = pos[2] if len(pos) > 2 else os.environ.get("BIND_HOST", "127.0.0.1")
    env = os.environ.get("WIKI_DEV", os.environ.get("DEV", "")).strip().lower()
    if "--prod" in flags or env in ("0", "false", "no", "off"):
        dev = False
    elif "--dev" in flags or env in ("1", "true", "yes", "on"):
        dev = True
    else:
        dev = port != 8747 or host != "127.0.0.1"
    return root, port, host, dev


ROOT, PORT, HOST, DEV = parse_config()
LIB = Path(os.environ.get("BLUEPRINT_LIB", Path(__file__).resolve().parent / "data" / "blueprints.json"))

DEV_CSS = """
:root{--bg:#171124;--panel:#221836;--panel2:#2d2047;--line:#4b3770;--fg:#efe9fa;--muted:#b3a3ce;--accent:#ffd37f;--accent2:#cc9eff;--link:#e8cf9a;--focus:#cc9eff;--header-bg:#150d26ee;--code-bg:#120c1f;--code-inline:#2f224a;--inset:#130d21;--row-hover:#2f224a;--btn-bg:#31214f;--btn-hover:#432c6b;--btn-line:#7c52c9;--on-bg:#3f2666;--dev-glow:#8c52ff38}
body{background:radial-gradient(circle at top center,#271847 0%,var(--bg) 520px)}
header.top{background:#150d26ee;box-shadow:0 2px 18px var(--dev-glow)}
header.top{border-bottom:2px solid #a070ff}
.brand::after{content:"DEV";font-size:.66rem;line-height:1;letter-spacing:.08em;padding:.22em .5em;border-radius:99px;background:#552b96;border:1px solid #d4b2ff;color:#f7f0ff;font-weight:700}
footer{background:#130d20}
pre{background:#120c1f}:not(pre)>code,.tag{background:#2f224a}
.bigicon,.sres img{background:#120d1f}.sline{border-bottom-color:#382957}
.btn:hover{background:#3a275e}
.calc select,.calc input,.calc button,.tpick,.rate-box,.seg,.flow-wrap,.bp textarea,.bpv-in textarea,.pop-search input{background:#130d21}
.tpick:hover,.tpick:focus-visible{background:#1e1533}.tpick .tpic{background:#0f0a1a}
.rate-box .step,ul.ctree .bstep button{background:#1f1636;border-color:var(--line)}
.rate-box .step:hover,ul.ctree .bstep button:hover:not(:disabled){background:#322452}
.setup{background:linear-gradient(180deg,#271b40,#1c132e)}.setup-opts{border-top-color:#3d2c60}
.seg button.on,.pop-item.cur,.da.on,.sortable-res.on{background:#3f2666;border-color:#9361e8;box-shadow:inset 0 0 0 1px #9361e8}
.pop-item.first{box-shadow:inset 0 0 0 1px #9361e8}
.pop{background:#1e1533;border-color:#573f85}.pop-item{background:#2b1f45}
.switch .track{background:#3f2e61}.switch input:checked+.track{background:#8b5cf6}.switch input:checked+.track::after{background:#f5ecff}
.calcbtn,.calcchip,.bp-btn,.bp-actions button,.bp-actions a,.bpv-file,.bpv-cact button{background:#31214f;border-color:#7c52c9}
.calcbtn:hover,.calcchip:hover,.bp-btn:hover,.bp-actions button:hover,.bp-actions a:hover{background:#432c6b}
.bp-prev{background-color:#110b1f;background-image:repeating-linear-gradient(0deg,#251940 0 1px,transparent 1px 14px),repeating-linear-gradient(90deg,#251940 0 1px,transparent 1px 14px)}
.bpv-thumb{background:#110b1f}.fcard.leaf{background:#1b132b}.fcard.root{box-shadow:0 0 0 1px #9361e8}
.scard.req{box-shadow:0 0 0 2px #ad70ff55}.stree .xlinks path{stroke:#9f78d6}.also,.uextra{color:#c9a8f5}
table.cmptable tbody tr:hover td,.sortable-res:hover{background:#2f224a}table.cmptable tr.cur td{background:#382359}
""".strip().encode()
DEV_STYLE_TAG = b'<style id="dev-theme">' + DEV_CSS + b"</style>"
_HEAD_END_RE = re.compile(rb"</head>", re.IGNORECASE)
_BODY_START_RE = re.compile(rb"<body\b", re.IGNORECASE)


def inject_dev_theme(body):
    """Inject the purplish dev-theme stylesheet into an HTML payload."""
    if b'id="dev-theme"' in body:
        return body
    if _HEAD_END_RE.search(body):
        return _HEAD_END_RE.sub(DEV_STYLE_TAG + b"</head>", body, count=1)
    if _BODY_START_RE.search(body):
        return _BODY_START_RE.sub(DEV_STYLE_TAG + b"<body", body, count=1)
    return DEV_STYLE_TAG + body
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
        # versioned assets (?v=hash) can be cached for good in prod; dev revalidates cleanly
        if self.path.startswith("/api/") or DEV:
            self.send_header("Cache-Control", "no-store")
        elif self.path.startswith("/assets/") and "?v=" in self.path:
            self.send_header("Cache-Control", "public, max-age=31536000, immutable")
        elif self.path.startswith("/icons/"):
            self.send_header("Cache-Control", "public, max-age=3600")
        else:
            self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    def _dev_html_path(self):
        raw_path = urllib.parse.unquote(self.path.split("?", 1)[0].split("#", 1)[0])
        target = Path(self.translate_path(self.path))
        if target.is_dir():
            if not raw_path.endswith("/"):
                return None
            for index in ("index.html", "index.htm"):
                candidate = (target / index).resolve()
                if candidate.is_file() and ROOT in candidate.parents:
                    return candidate
            return None
        if target.is_file() and target.suffix.lower() in (".html", ".htm"):
            return target
        return None

    def send_head(self):
        if DEV:
            html_file = self._dev_html_path()
            if html_file is not None:
                try:
                    body = inject_dev_theme(html_file.read_bytes())
                except OSError:
                    self.send_error(404)
                    return None
                self.send_response(200)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                return io.BytesIO(body)
        return super().send_head()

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
            if DEV:
                body = inject_dev_theme(body)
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
    class Server(http.server.ThreadingHTTPServer):
        daemon_threads = True
        def server_bind(self):
            # Skip HTTPServer's reverse-DNS getfqdn() lookup; it can stall startup for a long time.
            http.server.socketserver.TCPServer.server_bind(self)
            self.server_name, self.server_port = self.server_address[:2]
    with Server((HOST, PORT), Handler) as srv:
        srv.serve_forever()
