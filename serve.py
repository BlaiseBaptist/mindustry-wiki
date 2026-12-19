#!/usr/bin/env python3
"""Static server for the generated wiki (safe to expose through Tailscale Funnel).

Static files: GET/HEAD only; no directory listings; no dotfiles; never follows paths outside the
site root; custom 404 page; conservative security headers.

The one writable thing is the shared blueprint library, /api/blueprints, kept in
data/blueprints.json next to this script (outside build/, so rebuilds never touch it):
  GET    /api/blueprints              -> [{id, str, name, w, h, n, added}]
  POST   /api/blueprints  {"str": s}  -> {id, token} (token lets that browser delete it later)
  PATCH  /api/blueprints/<id>  {"name": ..., "description": ..., "labels": [...]} with the same permissions as DELETE
  DELETE /api/blueprints/<id>  with header X-Delete-Token: <token>, or from an admin
  GET    /api/session             -> {admin, login, local}
Admins can edit or remove any blueprint. They are:
  - tailnet members who come in over the tailnet rather than Funnel: Tailscale adds
    Tailscale-User-Login for them and strips any copy a client sends; Funnel (public) traffic never
    carries it and is marked with Tailscale-Funnel-Request.
  - the local site: requests made on this machine straight to the server (http://localhost:<port>).
    Everything Tailscale proxies carries X-Forwarded-For/-Host (and the nginx front proxy adds
    X-Forwarded-Proto), so a loopback request without them did not come through Tailscale. The
    Host must be localhost too, so a web page can't reach it by rebinding its own domain to
    127.0.0.1.
Public uploads are rate limited, and the library has a total size cap.
Every upload is decoded here to check it is a real schematic; name/size come from the data itself.

The map library, /api/maps, works the same way for maps (.msav files), kept in data/maps/:
  GET    /api/maps                    -> [{id, name, author, description, w, h, planet, ores, ...}]
  GET    /api/maps/<id>               -> that entry
  GET    /api/maps/<id>/map.{json,tiles,png,msav}  what the interactive map draws, and the file
  POST   /api/maps  (body: the .msav)  -> {id, token}
  DELETE /api/maps/<id>  with header X-Delete-Token: <token>, or from an admin
Each upload is loaded with the game itself (dumper/MapImport.java, compiled by build.sh), in a
separate JVM with a memory cap and a time limit, a couple at a time.
"""
import base64, hashlib, hmac, http.server, io, json, os, re, secrets, shutil, struct, subprocess, sys, tempfile, threading, time, urllib.parse, zlib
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
HERE = Path(__file__).resolve().parent
LIB = Path(os.environ.get("BLUEPRINT_LIB", HERE / "data" / "blueprints.json"))
MAPS = Path(os.environ.get("MAP_LIB", HERE / "data" / "maps"))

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
MAX_LIB_BYTES = 64 << 20   # whole library on disk
RATE_WINDOW = 3600         # seconds
RATE_PER_CLIENT = 30       # public uploads per client per window
RATE_GLOBAL = 300          # public uploads from everyone per window
REQUEST_TIMEOUT = 30       # seconds a client may take to send its request
MAX_MAP_BYTES = 8 << 20    # one uploaded .msav
MAX_MAPS = 2000
MAX_MAP_LIB_BYTES = 1 << 30  # whole map library on disk, every file
MAP_RATE_PER_CLIENT = 10   # public map uploads per client per window
MAP_RATE_GLOBAL = 60       # public map uploads from everyone per window
IMPORT_TIMEOUT = 120       # seconds the game may take to load one map
IMPORT_SLOTS = threading.BoundedSemaphore(2)
MAP_ID = re.compile(r"[0-9a-f]{12}")
MAP_FILES = {"map.json": "application/json", "map.tiles": "application/octet-stream",
             "map.png": "image/png", "map.msav": "application/octet-stream"}
lib_lock = threading.Lock()
map_lock = threading.Lock()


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


def modified_utf(text):
    # DataOutput.writeUTF encodes UTF-16 code units separately, including surrogate pairs.
    units = struct.iter_unpack(">H", text.encode("utf-16-be"))
    data = "".join(chr(c) for c, in units).encode("utf-8", "surrogatepass").replace(b"\0", b"\xc0\x80")
    return struct.pack(">H", len(data)) + data


def schematic_info(s, edits=None):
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
        raw_text = take(struct.unpack(">H", take(2))[0]).replace(b"\xc0\x80", b"\0")
        text = raw_text.decode("utf-8", "surrogatepass")
        return text.encode("utf-16-be", "surrogatepass").decode("utf-16-be", "replace")

    w, h = struct.unpack(">hh", take(4))
    tags = {}
    keep = []
    for _ in range(take(1)[0]):
        start = p
        k = utf()
        tags[k] = utf()
        if edits and k not in edits:
            keep.append(data[start:p])
    if edits:
        # Preserve the original version, unknown tags and all block/config bytes verbatim.
        keep.extend(modified_utf(k) + modified_utf(v) for k, v in edits.items())
        payload = data[:4] + bytes([len(keep)]) + b"".join(keep) + data[p:]
        return base64.b64encode(raw[:5] + zlib.compress(payload)).decode("ascii")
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


LOOPBACK = {"127.0.0.1", "::1", "::ffff:127.0.0.1"}
LOCAL_HOSTS = {"localhost", "127.0.0.1", "[::1]"}
PROXY_HEADERS = ("X-Forwarded-For", "X-Forwarded-Host", "X-Forwarded-Proto", "Forwarded",
                 "Tailscale-Funnel-Request", "Tailscale-User-Login")


def request_host(headers):
    h = (headers.get("Host") or "").strip().lower()
    if h.startswith("["):
        return h[: h.find("]") + 1]
    return h.split(":", 1)[0]


def is_local(headers, peer):
    """A request made on this machine straight to the server, not proxied by Tailscale."""
    if peer not in LOOPBACK:
        return False
    if any(headers.get(h) is not None for h in PROXY_HEADERS):
        return False
    return request_host(headers) in LOCAL_HOSTS


class RateLimit:
    """Sliding-window upload counter, per client and overall."""

    def __init__(self, per_client=RATE_PER_CLIENT, total=RATE_GLOBAL):
        self.per_client, self.total = per_client, total
        self.lock = threading.Lock()
        self.hits = {}
        self.all = []

    def allow(self, client, now=None):
        now = time.monotonic() if now is None else now
        cut = now - RATE_WINDOW
        with self.lock:
            self.all = [t for t in self.all if t > cut]
            mine = [t for t in self.hits.get(client, ()) if t > cut]
            if len(self.all) >= self.total or len(mine) >= self.per_client:
                self.hits[client] = mine
                return False
            mine.append(now)
            self.all.append(now)
            self.hits[client] = mine
            if len(self.hits) > 10_000:
                self.hits = {k: v for k, v in self.hits.items() if v and v[-1] > cut}
            return True


uploads = RateLimit()
map_uploads = RateLimit(MAP_RATE_PER_CLIENT, MAP_RATE_GLOBAL)


# ---- map library storage: data/maps/index.json plus one directory of files per map ----
def read_maps():
    try:
        return json.loads((MAPS / "index.json").read_text())
    except FileNotFoundError:
        return []


def write_maps(entries):
    MAPS.mkdir(parents=True, exist_ok=True)
    tmp = MAPS / "index.tmp"
    tmp.write_text(json.dumps(entries, separators=(",", ":")))
    os.replace(tmp, MAPS / "index.json")


def public_map(e):
    return {k: v for k, v in e.items() if k not in ("tok", "sha")}


def looks_like_msav(data):
    """A map file is a zlib stream that starts with MSAV."""
    try:
        return zlib.decompressobj().decompress(data[:4096], 4) == b"MSAV"
    except zlib.error:
        return False


def importer_command(msav, out):
    """How to run dumper/MapImport: MAP_IMPORTER (a program taking <msav> <out dir> <base>) or the JVM."""
    custom = os.environ.get("MAP_IMPORTER")
    if custom:
        return [custom, str(msav), str(out), "map"]
    if not (HERE / "build" / "classes" / "MapImport.class").is_file():
        return None
    brew = Path("/opt/homebrew/opt/openjdk@25/bin/java")
    java = os.environ.get("JAVA") or (str(brew) if brew.is_file() else shutil.which("java"))
    if not java:
        return None
    cp = os.pathsep.join(str(HERE / p) for p in ("build/classes", "vendor/server-release.jar", "vendor/assets"))
    return [java, "-Xmx1g", "-XX:+UseSerialGC", "--enable-native-access=ALL-UNNAMED", "-Djava.awt.headless=true",
            f"-Dconfig={out / 'config'}", f"-Dbundle={HERE / 'vendor/assets/bundles/bundle'}",
            "-cp", cp, "MapImport", str(msav), str(out), "map"]


def import_map(data):
    """Load an uploaded map with the game. Returns (info, {file name: bytes}) or raises ValueError."""
    with tempfile.TemporaryDirectory(prefix="wiki-map-") as tmp:
        tmp = Path(tmp)
        msav = tmp / "upload.msav"
        msav.write_bytes(data)
        cmd = importer_command(msav, tmp)
        if cmd is None:
            raise RuntimeError("map import is not set up on this server")
        try:
            run = subprocess.run(cmd, cwd=HERE, stdin=subprocess.DEVNULL, capture_output=True, timeout=IMPORT_TIMEOUT)
        except subprocess.TimeoutExpired:
            raise ValueError("the map took too long to load")
        if run.returncode != 0:
            why = next((l for l in run.stderr.decode("utf-8", "replace").splitlines() if l.startswith("map import failed:")), "")
            raise ValueError(why.removeprefix("map import failed:").strip()[:200] or "the game could not load it")
        info = json.loads((tmp / "map.info.json").read_text())
        files = {name: (tmp / name).read_bytes() for name in MAP_FILES if name != "map.msav"}
    if not all(isinstance(info.get(k), int) and 0 < info[k] <= 2000 for k in ("w", "h")):
        raise ValueError("bad map size")
    clean = {"name": str(info.get("name") or "Unnamed map")[:200], "author": str(info.get("author") or "")[:200],
             "description": str(info.get("description") or "")[:2000], "w": info["w"], "h": info["h"],
             "planet": info.get("planet") if info.get("planet") in ("serpulo", "erekir") else "serpulo"}
    for k in ("waves", "attack", "pvp"):
        clean[k] = info.get(k) is True
    for k in ("groundSpawns", "flyerSpawns"):
        clean[k] = info.get(k) if isinstance(info.get(k), int) else 0
    for k in ("ores", "wallOres", "liquids"):
        v = info.get(k) or {}
        clean[k] = {str(r)[:64]: n for r, n in v.items() if isinstance(n, int)} if isinstance(v, dict) else {}
    files["map.msav"] = data
    return clean, files


def map_dir_bytes():
    return sum(f.stat().st_size for f in MAPS.glob("*/*") if f.is_file()) if MAPS.is_dir() else 0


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
    timeout = REQUEST_TIMEOUT  # drop clients that stall mid-request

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
        try:
            p = Path(super().translate_path(path)).resolve()
        except (ValueError, OSError):  # e.g. an encoded NUL byte
            return str(ROOT / "__forbidden__")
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
    def _admin(self):
        """Who may edit or remove any blueprint: a tailnet login, "local", or None."""
        login = tailnet_login(self.headers)
        if login:
            return login
        return "local" if is_local(self.headers, self.client_address[0]) else None

    def _client(self):
        # Tailscale overwrites X-Forwarded-For with the real source address, and nothing else can
        # reach this loopback-only server, so the header identifies the client.
        return (self.headers.get("X-Forwarded-For") or self.client_address[0]).strip()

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
        path = self.path.split("?")[0]
        if path == "/api/maps" or path.startswith("/api/maps/"):
            return self._get_map(path[len("/api/maps"):].strip("/"))
        if self.path.split("?")[0] == "/api/session":
            login = tailnet_login(self.headers)
            local = not login and is_local(self.headers, self.client_address[0])
            return self._json(200, {"admin": bool(login or local), "login": login, "local": local})
        return super().do_GET()

    def do_POST(self):
        if self.path == "/api/maps":
            return self._post_map()
        if self.path != "/api/blueprints":
            return self._refuse()
        try:
            n = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            n = -1
        if not 0 < n <= MAX_STR + 1000:
            return self._json(413, {"error": "too large"})
        if not self._admin() and not uploads.allow(self._client()):
            return self._json(429, {"error": "too many uploads, try again later"})
        try:
            body = self.rfile.read(n)
        except OSError:
            self.close_connection = True
            return None
        try:
            s = "".join(str(json.loads(body)["str"]).split())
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
            if len(entries) >= MAX_ENTRIES or sum(len(x["str"]) for x in entries) + len(s) > MAX_LIB_BYTES:
                return self._json(507, {"error": "library full"})
            tok = secrets.token_urlsafe(18)
            e = {"id": secrets.token_hex(6), "str": s, **info, "added": int(time.time() * 1000), "tok": token_hash(tok)}
            entries.insert(0, e)
            write_lib(entries)
        return self._json(201, {"id": e["id"], "token": tok})

    def do_PATCH(self):
        if not self.path.startswith("/api/blueprints/"):
            return self._refuse()
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if not 0 < size <= 65536:
                return self._json(413, {"error": "too large"})
            body = json.loads(self.rfile.read(size))
            name, desc = body["name"], body["description"]
            if not isinstance(name, str) or not name.strip() or len(name) > 200:
                raise ValueError
            if not isinstance(desc, str) or len(desc) > 5000:
                raise ValueError
        except (KeyError, TypeError, ValueError, RecursionError):
            return self._json(400, {"error": "invalid name or description"})
        edits = {"name": name.strip(), "description": desc}
        if "labels" in body:
            labels = body["labels"]
            if not isinstance(labels, list) or len(labels) > 64 or not all(
                isinstance(tag, str) and tag.strip() and len(tag) <= 100 for tag in labels
            ):
                return self._json(400, {"error": "use up to 64 tags of 1–100 characters each"})
            edits["labels"] = json.dumps(list(dict.fromkeys(tag.strip() for tag in labels)), ensure_ascii=False)
        return self._change(edits)

    def do_DELETE(self):
        if self.path.startswith("/api/maps/"):
            return self._delete_map(self.path[len("/api/maps/"):])
        return self._change()

    # ---- map library ----
    def _get_map(self, rest):
        if not rest:
            with map_lock:
                entries = read_maps()
            return self._json(200, [public_map(e) for e in entries])
        mid, _, name = rest.partition("/")
        if not MAP_ID.fullmatch(mid) or (name and name not in MAP_FILES):
            return self._json(404, {"error": "no such map"})
        with map_lock:
            hit = next((e for e in read_maps() if e["id"] == mid), None)
            body = (MAPS / mid / name).read_bytes() if hit and name and (MAPS / mid / name).is_file() else None
        if not hit or (name and body is None):
            return self._json(404, {"error": "no such map"})
        if not name:
            return self._json(200, public_map(hit))
        self.send_response(200)
        self.send_header("Content-Type", MAP_FILES[name])
        self.send_header("Content-Length", str(len(body)))
        if name == "map.msav":
            safe = re.sub(r"[^A-Za-z0-9 ._-]+", "", hit["name"]).strip() or "map"
            self.send_header("Content-Disposition", f'attachment; filename="{safe[:80]}.msav"')
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def _post_map(self):
        try:
            n = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            n = -1
        if not 0 < n <= MAX_MAP_BYTES:
            return self._json(413, {"error": f"maps can be up to {MAX_MAP_BYTES >> 20} MB"})
        if not self._admin() and not map_uploads.allow(self._client()):
            return self._json(429, {"error": "too many uploads, try again later"})
        try:
            data = self.rfile.read(n)
        except OSError:
            self.close_connection = True
            return None
        if len(data) != n or not looks_like_msav(data):
            return self._json(400, {"error": "not a Mindustry map (.msav) file"})
        sha = hashlib.sha256(data).hexdigest()
        with map_lock:
            entries = read_maps()
            dup = next((e for e in entries if e.get("sha") == sha), None)
            if dup:
                return self._json(200, {"id": dup["id"], "dup": True})
            if len(entries) >= MAX_MAPS or map_dir_bytes() + n > MAX_MAP_LIB_BYTES:
                return self._json(507, {"error": "map library full"})
        if not IMPORT_SLOTS.acquire(timeout=30):
            return self._json(503, {"error": "busy loading other maps, try again in a minute"})
        try:
            info, files = import_map(data)
        except ValueError as e:
            return self._json(400, {"error": f"could not load that map ({e})"})
        except Exception as e:  # noqa: BLE001 - setup problems on our side, not the client's
            print(f"map import: {e!r}", file=sys.stderr)
            return self._json(503, {"error": "map import is unavailable right now"})
        finally:
            IMPORT_SLOTS.release()
        size = sum(map(len, files.values()))
        with map_lock:
            entries = read_maps()
            dup = next((e for e in entries if e.get("sha") == sha), None)
            if dup:
                return self._json(200, {"id": dup["id"], "dup": True})
            if len(entries) >= MAX_MAPS or map_dir_bytes() + size > MAX_MAP_LIB_BYTES:
                return self._json(507, {"error": "map library full"})
            tok = secrets.token_urlsafe(18)
            e = {"id": secrets.token_hex(6), **info, "added": int(time.time() * 1000), "sha": sha, "tok": token_hash(tok)}
            d = MAPS / e["id"]
            d.mkdir(parents=True)
            for name, body in files.items():
                (d / name).write_bytes(body)
            entries.insert(0, e)
            write_maps(entries)
        return self._json(201, {"id": e["id"], "token": tok})

    def _delete_map(self, mid):
        tok = self.headers.get("X-Delete-Token", "")
        with map_lock:
            entries = read_maps()
            hit = next((e for e in entries if e["id"] == mid), None) if MAP_ID.fullmatch(mid) else None
            if not hit:
                return self._json(404, {"error": "no such map"})
            owner = tok and hmac.compare_digest(hit["tok"], token_hash(tok))
            if not owner and not self._admin():
                return self._json(403, {"error": "only the browser that shared it can remove it"})
            entries.remove(hit)
            write_maps(entries)
            shutil.rmtree(MAPS / mid, ignore_errors=True)
        return self._json(200, {"ok": True})

    def _change(self, edits=None):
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
            if not owner and not self._admin():
                return self._json(403, {"error": "only the browser that shared it can change it"})
            if edits:
                if not self._admin() and not uploads.allow(self._client()):
                    return self._json(429, {"error": "too many uploads, try again later"})
                try:
                    updated = schematic_info(hit["str"], edits)
                except (ValueError, struct.error, zlib.error):
                    return self._json(400, {"error": "cannot encode schematic metadata"})
                others = [e["str"] for e in entries if e is not hit]
                if updated in others:
                    return self._json(409, {"error": "that blueprint already exists"})
                if len(updated) > MAX_STR or sum(map(len, others)) + len(updated) > MAX_LIB_BYTES:
                    return self._json(413, {"error": "too large"})
                hit.update(str=updated, name=edits["name"])
            else:
                entries.remove(hit)
            write_lib(entries)
        return self._json(200, {"str": updated, "name": edits["name"]} if edits else {"ok": True})

    def _refuse(self):
        self.send_response(405)
        self.send_header("Allow", "GET, HEAD")
        self.send_header("Content-Length", "0")
        self.end_headers()

    do_PUT = do_OPTIONS = do_CONNECT = do_TRACE = _refuse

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
