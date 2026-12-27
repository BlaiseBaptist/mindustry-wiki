//! Static server for a generated wiki, safe to expose through Tailscale Funnel.
//! CANONICAL COPY: mindustry-wiki/packages/wiki-serve (scripts/sync-shared.sh copies it to every wiki).
//!
//! Static files: GET/HEAD only; no directory listings; no dotfiles; never follows paths outside the
//! site root; custom 404 page; conservative security headers. A wiki can add its own routes (an
//! [`Api`]); everything else is answered here.
//!
//! Usage: `<server> [port] [site root=build/site] [bind host=127.0.0.1] [--dev|--prod] [--print-config]`.
//! The default port comes from the wiki's `hosting/serve.conf`. Dev mode (any other port, any other
//! host, `--dev` or `WIKI_DEV=1`) injects `hosting/dev-theme.css` into every page so a dev server is
//! never mistaken for the live site; `--prod` / `WIKI_DEV=0` turns it off.
//!
//! No dependencies: HTTP/1.1 over `std::net`, one thread per connection.

use std::fs::{self, File};
use std::io::{self, BufRead, BufReader, BufWriter, Read, Write};
use std::net::{IpAddr, TcpListener, TcpStream, ToSocketAddrs};
use std::os::unix::ffi::OsStrExt;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::Arc;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

/// Seconds a client may take to send a request head (and between reads of its body).
pub const REQUEST_TIMEOUT: Duration = Duration::from_secs(30);
const WRITE_TIMEOUT: Duration = Duration::from_secs(60);
const MAX_HEAD_BYTES: usize = 64 << 10;
const MAX_HEADERS: usize = 100;
const MAX_CONNECTIONS: usize = 512;

// 'wasm-unsafe-eval' lets the blueprint worker compile its WebAssembly; eval() stays blocked.
pub const SECURITY_HEADERS: [(&str, &str); 5] = [
    ("X-Content-Type-Options", "nosniff"),
    ("X-Frame-Options", "DENY"),
    ("Referrer-Policy", "no-referrer"),
    ("Content-Security-Policy", "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; script-src 'self' 'wasm-unsafe-eval'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'"),
    ("Permissions-Policy", "interest-cohort=()"),
];

// ---------------------------------------------------------------------------------------------
// Per-wiki settings and command-line configuration

/// What differs between wikis, compiled in from the wiki's `hosting/` directory by [`site!`].
pub struct Site {
    pub default_port: u16,
    pub dev_css: &'static str,
    /// The wiki's repository root (default site root is `<repo>/build/site`).
    pub repo: &'static str,
}

impl Site {
    /// `conf` is `hosting/serve.conf`: `key = value` lines, `#` comments; it must set `port`.
    pub fn new(conf: &str, dev_css: &'static str, repo: &'static str) -> Site {
        let port = conf
            .lines()
            .map(|l| l.split('#').next().unwrap_or("").trim())
            .filter_map(|l| l.split_once('='))
            .find(|(k, _)| k.trim() == "port")
            .and_then(|(_, v)| v.trim().parse().ok())
            .expect("hosting/serve.conf must set port = <number>");
        Site { default_port: port, dev_css: dev_css.trim(), repo }
    }
}

/// The calling wiki's [`Site`]: `hosting/serve.conf` and `hosting/dev-theme.css`, two directories
/// above the crate that expands it (`packages/<crate>`).
#[macro_export]
macro_rules! site {
    () => {
        $crate::Site::new(
            include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/../../hosting/serve.conf")),
            include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/../../hosting/dev-theme.css")),
            concat!(env!("CARGO_MANIFEST_DIR"), "/../.."),
        )
    };
}

#[derive(Debug, Clone)]
pub struct Config {
    pub root: PathBuf,
    pub port: u16,
    pub host: String,
    pub dev: bool,
    /// The repository root, resolved.
    pub repo: PathBuf,
    pub print_config: bool,
    dev_tag: Vec<u8>,
}

impl Config {
    pub fn dev_style_tag(&self) -> &[u8] {
        &self.dev_tag
    }
}

/// Parse CLI args and env for port, site root, bind host, and dev-server mode.
pub fn parse_config(site: &Site, args: &[String], env: &dyn Fn(&str) -> Option<String>) -> Result<Config, String> {
    let is_flag = |a: &String| matches!(a.as_str(), "--dev" | "--prod" | "--print-config");
    let has = |f: &str| args.iter().any(|a| a == f);
    let pos: Vec<&String> = args.iter().filter(|a| !is_flag(a)).collect();
    let port = match pos.first() {
        Some(p) => p.parse::<u16>().map_err(|_| format!("bad port: {p}"))?,
        None => site.default_port,
    };
    let repo = resolve(Path::new(site.repo));
    let root = resolve(&pos.get(1).map(PathBuf::from).unwrap_or_else(|| repo.join("build").join("site")));
    let host = match pos.get(2) {
        Some(h) => h.to_string(),
        None => env("BIND_HOST").unwrap_or_else(|| "127.0.0.1".into()),
    };
    // Like Python's os.environ.get("WIKI_DEV", os.environ.get("DEV", "")): a set-but-empty WIKI_DEV wins.
    let mode = env("WIKI_DEV").or_else(|| env("DEV")).unwrap_or_default().trim().to_lowercase();
    let dev = if has("--prod") || matches!(mode.as_str(), "0" | "false" | "no" | "off") {
        false
    } else if has("--dev") || matches!(mode.as_str(), "1" | "true" | "yes" | "on") {
        true
    } else {
        port != site.default_port || host != "127.0.0.1"
    };
    let mut dev_tag = b"<style id=\"dev-theme\">".to_vec();
    dev_tag.extend_from_slice(site.dev_css.as_bytes());
    dev_tag.extend_from_slice(b"</style>");
    Ok(Config { root, port, host, dev, repo, print_config: has("--print-config"), dev_tag })
}

/// Absolute, symlink-free form of `p` when it exists (like `Path.resolve()`), else just absolute.
fn resolve(p: &Path) -> PathBuf {
    fs::canonicalize(p).unwrap_or_else(|_| std::env::current_dir().map(|d| d.join(p)).unwrap_or_else(|_| p.to_path_buf()))
}

// ---------------------------------------------------------------------------------------------
// Requests and responses

pub struct Request<'a> {
    pub method: String,
    /// The raw request target, e.g. `/assets/app.js?v=1`.
    pub target: String,
    /// `target` before any `?`.
    pub path: String,
    pub peer: IpAddr,
    headers: Vec<(String, String)>,
    body: &'a mut dyn Read,
    remaining: u64,
}

impl Request<'_> {
    /// The first value of a header (case-insensitive name), trimmed.
    pub fn header(&self, name: &str) -> Option<&str> {
        self.headers.iter().find(|(k, _)| k.eq_ignore_ascii_case(name)).map(|(_, v)| v.as_str())
    }

    /// The declared body length (0 when there is no Content-Length).
    pub fn content_length(&self) -> u64 {
        self.remaining
    }

    /// Read the whole body. Fails if it would be longer than `max` bytes or the client stalls.
    pub fn read_body(&mut self, max: u64) -> io::Result<Vec<u8>> {
        if self.remaining > max {
            return Err(io::Error::new(io::ErrorKind::InvalidData, "body too large"));
        }
        let mut buf = Vec::with_capacity(self.remaining as usize);
        let n = (&mut self.body).take(self.remaining).read_to_end(&mut buf)?;
        self.remaining -= n as u64;
        if self.remaining > 0 {
            return Err(io::Error::new(io::ErrorKind::UnexpectedEof, "body cut short"));
        }
        Ok(buf)
    }
}

pub enum Body {
    Empty,
    Bytes(Vec<u8>),
    File(File, u64),
}

impl Body {
    fn len(&self) -> u64 {
        match self {
            Body::Empty => 0,
            Body::Bytes(b) => b.len() as u64,
            Body::File(_, n) => *n,
        }
    }
}

pub struct Response {
    pub status: u16,
    pub headers: Vec<(String, String)>,
    pub body: Body,
    /// Close the connection after this response.
    pub close: bool,
}

impl Response {
    pub fn new(status: u16) -> Response {
        Response { status, headers: Vec::new(), body: Body::Empty, close: false }
    }

    pub fn header(mut self, name: &str, value: impl Into<String>) -> Response {
        self.headers.push((name.to_string(), value.into()));
        self
    }

    pub fn bytes(mut self, content_type: &str, body: Vec<u8>) -> Response {
        self.headers.push(("Content-Type".into(), content_type.into()));
        self.body = Body::Bytes(body);
        self
    }

    /// A JSON response; `body` must already be serialized.
    pub fn json(status: u16, body: impl Into<String>) -> Response {
        Response::new(status).bytes("application/json", body.into().into_bytes())
    }

    /// 405 for anything but GET/HEAD.
    pub fn refuse() -> Response {
        Response::new(405).header("Allow", "GET, HEAD")
    }
}

/// Extra routes a wiki serves before its static files.
pub trait Api: Send + Sync + 'static {
    /// `Some` answers the request; `None` falls through to static files (GET/HEAD) or 405.
    fn handle(&self, cfg: &Config, req: &mut Request) -> Option<Response>;
}

/// No extra routes: a purely static wiki.
pub struct NoApi;

impl Api for NoApi {
    fn handle(&self, _: &Config, _: &mut Request) -> Option<Response> {
        None
    }
}

/// Whether the peer is this machine (127.0.0.1, ::1 or ::ffff:127.0.0.1).
pub fn is_loopback(ip: IpAddr) -> bool {
    match ip {
        IpAddr::V4(v4) => v4.octets() == [127, 0, 0, 1],
        IpAddr::V6(v6) => v6.is_loopback() || v6.to_ipv4_mapped().is_some_and(|v4| v4.octets() == [127, 0, 0, 1]),
    }
}

// ---------------------------------------------------------------------------------------------
// The server

struct Ctx {
    cfg: Config,
    api: Box<dyn Api>,
    active: AtomicUsize,
}

/// Parse the command line, then serve forever (or print the config with `--print-config`).
pub fn run(site: Site, api: impl Api) -> ! {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let cfg = match parse_config(&site, &args, &|k| std::env::var(k).ok()) {
        Ok(c) => c,
        Err(e) => {
            eprintln!("{e}");
            std::process::exit(2);
        }
    };
    if cfg.print_config {
        println!(
            "{{\"port\":{},\"host\":{},\"dev\":{},\"root\":{}}}",
            cfg.port,
            json_str(&cfg.host),
            cfg.dev,
            json_str(&cfg.root.to_string_lossy())
        );
        std::process::exit(0);
    }
    let listener = match (cfg.host.as_str(), cfg.port).to_socket_addrs().and_then(|mut a| {
        a.next().ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "no address")).and_then(TcpListener::bind)
    }) {
        Ok(l) => l,
        Err(e) => {
            eprintln!("cannot listen on {}:{}: {e}", cfg.host, cfg.port);
            std::process::exit(1);
        }
    };
    let ctx = Arc::new(Ctx { cfg, api: Box::new(api), active: AtomicUsize::new(0) });
    for stream in listener.incoming() {
        let Ok(stream) = stream else { continue };
        if ctx.active.fetch_add(1, Ordering::AcqRel) >= MAX_CONNECTIONS {
            ctx.active.fetch_sub(1, Ordering::AcqRel);
            continue; // dropping the stream closes it
        }
        let spawned = std::thread::Builder::new().stack_size(256 << 10).spawn({
            let ctx = Arc::clone(&ctx);
            move || {
                connection(stream, &ctx);
                ctx.active.fetch_sub(1, Ordering::AcqRel);
            }
        });
        if spawned.is_err() {
            ctx.active.fetch_sub(1, Ordering::AcqRel);
        }
    }
    std::process::exit(1)
}

struct Head {
    method: String,
    target: String,
    keep_alive: bool,
    headers: Vec<(String, String)>,
}

enum HeadError {
    /// Clean EOF or a stalled/broken connection: close quietly.
    Gone,
    /// A malformed request: answer with this status, then close.
    Bad(u16),
}

fn read_head(r: &mut impl BufRead) -> Result<Head, HeadError> {
    let start = Instant::now();
    let mut total = 0usize;
    let mut line = Vec::new();
    let mut read_line = |line: &mut Vec<u8>, first: bool| -> Result<(), HeadError> {
        line.clear();
        let n = r.by_ref().take((MAX_HEAD_BYTES - total + 1) as u64).read_until(b'\n', line).map_err(|_| HeadError::Gone)?;
        if n == 0 {
            return Err(if first { HeadError::Gone } else { HeadError::Bad(400) });
        }
        total += n;
        if total > MAX_HEAD_BYTES {
            return Err(HeadError::Bad(431));
        }
        if start.elapsed() > REQUEST_TIMEOUT {
            return Err(HeadError::Gone);
        }
        if line.last() != Some(&b'\n') {
            return Err(HeadError::Gone);
        }
        line.pop();
        if line.last() == Some(&b'\r') {
            line.pop();
        }
        Ok(())
    };
    // Tolerate blank lines before the request line (RFC 9112 2.2).
    read_line(&mut line, true)?;
    while line.is_empty() {
        read_line(&mut line, true)?;
    }
    let text = std::str::from_utf8(&line).map_err(|_| HeadError::Bad(400))?;
    let mut parts = text.split(' ');
    let (Some(method), Some(target), Some(version), None) = (parts.next(), parts.next(), parts.next(), parts.next()) else {
        return Err(HeadError::Bad(400));
    };
    if method.is_empty() || !method.bytes().all(|b| b.is_ascii_uppercase()) || !target.starts_with('/') {
        return Err(HeadError::Bad(400));
    }
    let http11 = match version {
        "HTTP/1.1" => true,
        "HTTP/1.0" => false,
        v if v.starts_with("HTTP/") => return Err(HeadError::Bad(505)),
        _ => return Err(HeadError::Bad(400)),
    };
    let (method, target) = (method.to_string(), target.to_string());
    let mut headers = Vec::new();
    loop {
        read_line(&mut line, false)?;
        if line.is_empty() {
            break;
        }
        if headers.len() >= MAX_HEADERS {
            return Err(HeadError::Bad(431));
        }
        let text = String::from_utf8_lossy(&line);
        let Some((name, value)) = text.split_once(':') else { return Err(HeadError::Bad(400)) };
        if name.is_empty() || name.bytes().any(|b| b <= b' ' || b == 0x7f) {
            return Err(HeadError::Bad(400)); // includes obsolete line folding
        }
        headers.push((name.to_string(), value.trim().to_string()));
    }
    let conn = headers.iter().find(|(k, _)| k.eq_ignore_ascii_case("connection")).map(|(_, v)| v.to_ascii_lowercase());
    let keep_alive = http11 && !conn.is_some_and(|c| c.split(',').any(|t| t.trim() == "close"));
    Ok(Head { method, target, keep_alive, headers })
}

fn connection(stream: TcpStream, ctx: &Ctx) {
    let Ok(peer) = stream.peer_addr().map(|a| a.ip()) else { return };
    let _ = stream.set_read_timeout(Some(REQUEST_TIMEOUT));
    let _ = stream.set_write_timeout(Some(WRITE_TIMEOUT));
    let _ = stream.set_nodelay(true);
    let Ok(read_half) = stream.try_clone() else { return };
    let mut reader = BufReader::with_capacity(16 << 10, read_half);
    let mut writer = stream;
    loop {
        let head = match read_head(&mut reader) {
            Ok(h) => h,
            Err(HeadError::Gone) => return,
            Err(HeadError::Bad(code)) => {
                let mut resp = error_page(ctx, code);
                resp.close = true;
                let _ = write_response(&mut writer, ctx, "/", false, false, resp);
                return;
            }
        };
        let header = |name: &str| head.headers.iter().find(|(k, _)| k.eq_ignore_ascii_case(name)).map(|(_, v)| v.as_str());
        // Only Content-Length bodies; one consistent length.
        let lengths: Vec<&str> = head.headers.iter().filter(|(k, _)| k.eq_ignore_ascii_case("content-length")).map(|(_, v)| v.as_str()).collect();
        let length = match lengths.first() {
            None => Some(0),
            Some(first) if lengths.iter().all(|l| l == first) && !first.is_empty() && first.bytes().all(|b| b.is_ascii_digit()) => first.parse::<u64>().ok(),
            Some(_) => None,
        };
        let bad = if header("transfer-encoding").is_some() {
            Some(501)
        } else if length.is_none() {
            Some(400)
        } else {
            None
        };
        if let Some(code) = bad {
            let mut resp = error_page(ctx, code);
            resp.close = true;
            let _ = write_response(&mut writer, ctx, &head.target, head.method == "HEAD", false, resp);
            return;
        }
        let length = length.unwrap_or(0);
        if length > 0
            && header("expect").is_some_and(|e| e.eq_ignore_ascii_case("100-continue"))
            && writer.write_all(b"HTTP/1.1 100 Continue\r\n\r\n").is_err()
        {
            return;
        }
        let path = head.target.split('?').next().unwrap_or("").to_string();
        let mut req = Request {
            method: head.method.clone(),
            target: head.target.clone(),
            path,
            peer,
            headers: head.headers,
            body: &mut reader,
            remaining: length,
        };
        let resp = dispatch(ctx, &mut req);
        let unread = req.remaining > 0;
        drop(req);
        let keep = head.keep_alive && !unread && !resp.close;
        if write_response(&mut writer, ctx, &head.target, head.method == "HEAD", keep, resp).is_err() || !keep {
            return;
        }
    }
}

fn dispatch(ctx: &Ctx, req: &mut Request) -> Response {
    if let Some(resp) = ctx.api.handle(&ctx.cfg, req) {
        return resp;
    }
    match req.method.as_str() {
        "GET" | "HEAD" => serve_static(ctx, req),
        _ => Response::refuse(),
    }
}

fn reason(code: u16) -> &'static str {
    match code {
        100 => "Continue",
        200 => "OK",
        201 => "Created",
        204 => "No Content",
        301 => "Moved Permanently",
        304 => "Not Modified",
        400 => "Bad Request",
        403 => "Forbidden",
        404 => "Not Found",
        405 => "Method Not Allowed",
        409 => "Conflict",
        411 => "Length Required",
        413 => "Content Too Large",
        429 => "Too Many Requests",
        431 => "Request Header Fields Too Large",
        500 => "Internal Server Error",
        501 => "Not Implemented",
        503 => "Service Unavailable",
        505 => "HTTP Version Not Supported",
        507 => "Insufficient Storage",
        _ => "Unknown",
    }
}

fn cache_control(dev: bool, target: &str) -> &'static str {
    // Versioned assets (?v=hash) can be cached for good in prod; dev revalidates cleanly.
    if target.starts_with("/api/") || dev {
        "no-store"
    } else if target.starts_with("/assets/") && target.contains("?v=") {
        "public, max-age=31536000, immutable"
    } else if target.starts_with("/icons/") {
        "public, max-age=3600"
    } else {
        "no-cache"
    }
}

fn write_response(w: &mut TcpStream, ctx: &Ctx, target: &str, head_only: bool, keep: bool, resp: Response) -> io::Result<()> {
    let mut out = BufWriter::with_capacity(64 << 10, w);
    let mut head = format!("HTTP/1.1 {} {}\r\nServer: wiki\r\nDate: {}\r\n", resp.status, reason(resp.status), http_date(now_secs()));
    for (k, v) in &resp.headers {
        if !v.contains(['\r', '\n']) {
            head.push_str(&format!("{k}: {v}\r\n"));
        }
    }
    for (k, v) in SECURITY_HEADERS {
        head.push_str(&format!("{k}: {v}\r\n"));
    }
    head.push_str(&format!("Cache-Control: {}\r\n", cache_control(ctx.cfg.dev, target)));
    let bodiless = resp.status == 304 || resp.status == 204 || resp.status < 200;
    if !bodiless {
        head.push_str(&format!("Content-Length: {}\r\n", resp.body.len()));
    }
    if !keep {
        head.push_str("Connection: close\r\n");
    }
    head.push_str("\r\n");
    out.write_all(head.as_bytes())?;
    if !head_only && !bodiless {
        match resp.body {
            Body::Empty => {}
            Body::Bytes(b) => out.write_all(&b)?,
            Body::File(f, n) => {
                let sent = io::copy(&mut f.take(n), &mut out)?;
                if sent != n {
                    return Err(io::Error::new(io::ErrorKind::UnexpectedEof, "file shrank"));
                }
            }
        }
    }
    out.flush()
}

// ---------------------------------------------------------------------------------------------
// Static files

/// Inject the dev-theme stylesheet into an HTML payload: before `</head>`, else before `<body`,
/// else at the start.
pub fn inject_dev_theme(body: &[u8], tag: &[u8]) -> Vec<u8> {
    if find(body, b"id=\"dev-theme\"", false).is_some() {
        return body.to_vec();
    }
    let at = find(body, b"</head>", true).or_else(|| {
        let mut from = 0;
        while let Some(i) = find(&body[from..], b"<body", true) {
            let end = from + i + 5;
            if body.get(end).is_none_or(|c| !(c.is_ascii_alphanumeric() || *c == b'_')) {
                return Some(from + i);
            }
            from = end;
        }
        None
    });
    let at = at.unwrap_or(0);
    let mut out = Vec::with_capacity(body.len() + tag.len());
    out.extend_from_slice(&body[..at]);
    out.extend_from_slice(tag);
    out.extend_from_slice(&body[at..]);
    out
}

fn find(hay: &[u8], needle: &[u8], ignore_case: bool) -> Option<usize> {
    if needle.len() > hay.len() {
        return None;
    }
    (0..=hay.len() - needle.len()).find(|&i| {
        let w = &hay[i..i + needle.len()];
        if ignore_case { w.eq_ignore_ascii_case(needle) } else { w == needle }
    })
}

/// Decode `%XX` escapes; anything else (including a stray `%`) stays as is.
pub fn percent_decode(s: &str) -> Vec<u8> {
    let b = s.as_bytes();
    let mut out = Vec::with_capacity(b.len());
    let mut i = 0;
    while i < b.len() {
        if b[i] == b'%' && i + 2 < b.len() {
            if let (Some(h), Some(l)) = (hex(b[i + 1]), hex(b[i + 2])) {
                out.push(h << 4 | l);
                i += 3;
                continue;
            }
        }
        out.push(b[i]);
        i += 1;
    }
    out
}

fn hex(c: u8) -> Option<u8> {
    (c as char).to_digit(16).map(|d| d as u8)
}

/// Map a URL path to a file under `root`, the way SimpleHTTPRequestHandler does: decode, drop
/// empty/`.` segments, let `..` climb no higher than the root, then resolve symlinks. `None` if
/// the result escapes the root, does not exist, has a NUL byte or has a dotfile anywhere in it.
pub fn translate_path(root: &Path, url_path: &str) -> Option<PathBuf> {
    let decoded = percent_decode(url_path);
    let mut segs: Vec<&[u8]> = Vec::new();
    for seg in decoded.split(|&c| c == b'/') {
        match seg {
            b"" | b"." => {}
            b".." => {
                segs.pop();
            }
            s => segs.push(s),
        }
    }
    if segs.iter().any(|s| s.contains(&0)) {
        return None;
    }
    let mut p = root.to_path_buf();
    for s in &segs {
        p.push(std::ffi::OsStr::from_bytes(s));
    }
    let p = fs::canonicalize(p).ok()?;
    inside(root, &p).then_some(p)
}

/// `p` (resolved) is the root or below it, with no dot-named part below the root.
fn inside(root: &Path, p: &Path) -> bool {
    match p.strip_prefix(root) {
        Ok(rel) => !rel.components().any(|c| c.as_os_str().as_bytes().first() == Some(&b'.')),
        Err(_) => false,
    }
}

fn serve_static(ctx: &Ctx, req: &Request) -> Response {
    let cfg = &ctx.cfg;
    let raw = req.target.split('?').next().unwrap_or("").split('#').next().unwrap_or("");
    let Some(p) = translate_path(&cfg.root, raw) else { return not_found(ctx) };
    let Ok(meta) = fs::metadata(&p) else { return not_found(ctx) };
    if meta.is_dir() {
        if !raw.ends_with('/') {
            let query = req.target.split_once('?').map(|(_, q)| q.split('#').next().unwrap_or(""));
            let loc = match query {
                Some(q) if !q.is_empty() => format!("{raw}/?{q}"),
                _ => format!("{raw}/"),
            };
            return Response::new(301).header("Location", loc);
        }
        for index in ["index.html", "index.htm"] {
            if let Ok(f) = fs::canonicalize(p.join(index)) {
                if inside(&cfg.root, &f) && f.is_file() {
                    return serve_file(ctx, req, &f);
                }
            }
        }
        return not_found(ctx); // no directory listings
    }
    if !meta.is_file() || raw.trim_end().ends_with('/') {
        return not_found(ctx);
    }
    serve_file(ctx, req, &p)
}

fn serve_file(ctx: &Ctx, req: &Request, p: &Path) -> Response {
    let ext = p.extension().map(|e| e.to_string_lossy().to_ascii_lowercase()).unwrap_or_default();
    if ctx.cfg.dev && (ext == "html" || ext == "htm") {
        return match fs::read(p) {
            Ok(b) => Response::new(200).bytes("text/html; charset=utf-8", inject_dev_theme(&b, ctx.cfg.dev_style_tag())),
            Err(_) => not_found(ctx),
        };
    }
    let Ok(file) = File::open(p) else { return not_found(ctx) };
    let Ok(meta) = file.metadata() else { return not_found(ctx) };
    let mtime = meta.modified().ok().and_then(|t| t.duration_since(UNIX_EPOCH).ok()).map(|d| d.as_secs());
    if let (Some(mtime), Some(ims), None) = (mtime, req.header("If-Modified-Since"), req.header("If-None-Match")) {
        if parse_http_date(ims).is_some_and(|since| mtime <= since) {
            return Response::new(304);
        }
    }
    let mut resp = Response::new(200).header("Content-Type", mime(&ext));
    if let Some(m) = mtime {
        resp = resp.header("Last-Modified", http_date(m));
    }
    resp.body = Body::File(file, meta.len());
    resp
}

fn not_found(ctx: &Ctx) -> Response {
    error_page(ctx, 404)
}

/// The site's 404.html for 404s (dev-themed in dev), otherwise a minimal error page.
fn error_page(ctx: &Ctx, code: u16) -> Response {
    if code == 404 {
        if let Ok(b) = fs::read(ctx.cfg.root.join("404.html")) {
            let b = if ctx.cfg.dev { inject_dev_theme(&b, ctx.cfg.dev_style_tag()) } else { b };
            return Response::new(404).bytes("text/html; charset=utf-8", b);
        }
    }
    let body = format!(
        "<!DOCTYPE html><html lang=\"en\"><head><meta charset=\"utf-8\"><title>Error response</title></head><body><h1>Error response</h1><p>Error code: {code}</p><p>Message: {}.</p></body></html>\n",
        reason(code)
    );
    Response::new(code).bytes("text/html;charset=utf-8", body.into_bytes())
}

pub fn mime(ext: &str) -> &'static str {
    match ext {
        "html" | "htm" => "text/html",
        "css" => "text/css",
        "js" | "mjs" => "text/javascript",
        "json" | "map" => "application/json",
        "svg" => "image/svg+xml",
        "png" => "image/png",
        "jpg" | "jpeg" => "image/jpeg",
        "gif" => "image/gif",
        "webp" => "image/webp",
        "avif" => "image/avif",
        "ico" => "image/vnd.microsoft.icon",
        "wasm" => "application/wasm",
        "txt" => "text/plain",
        "md" => "text/markdown",
        "csv" => "text/csv",
        "xml" => "text/xml",
        "webmanifest" => "application/manifest+json",
        "woff" => "font/woff",
        "woff2" => "font/woff2",
        "ttf" => "font/ttf",
        "otf" => "font/otf",
        "pdf" => "application/pdf",
        "mp4" => "video/mp4",
        "webm" => "video/webm",
        _ => "application/octet-stream",
    }
}

// ---------------------------------------------------------------------------------------------
// Small helpers

pub fn now_secs() -> u64 {
    SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_secs()).unwrap_or(0)
}

/// Quote a string as JSON.
pub fn json_str(s: &str) -> String {
    let mut out = String::with_capacity(s.len() + 2);
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

const DAYS: [&str; 7] = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
const MONTHS: [&str; 12] = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

/// RFC 9110 IMF-fixdate, e.g. `Sun, 06 Nov 1994 08:49:37 GMT`.
pub fn http_date(secs: u64) -> String {
    let days = (secs / 86400) as i64;
    let rem = secs % 86400;
    let (y, m, d) = civil_from_days(days);
    format!(
        "{}, {:02} {} {} {:02}:{:02}:{:02} GMT",
        DAYS[((days + 4) % 7) as usize],
        d,
        MONTHS[(m - 1) as usize],
        y,
        rem / 3600,
        rem / 60 % 60,
        rem % 60
    )
}

/// Parse an IMF-fixdate; other formats give `None`.
pub fn parse_http_date(s: &str) -> Option<u64> {
    let f: Vec<&str> = s.split_whitespace().collect();
    let [_, d, mon, y, hms, "GMT"] = f.as_slice() else { return None };
    let d: u32 = d.parse().ok()?;
    let m = MONTHS.iter().position(|x| x == mon)? as u32 + 1;
    let y: i64 = y.parse().ok()?;
    let t: Vec<u64> = hms.split(':').map(|x| x.parse().ok()).collect::<Option<_>>()?;
    let [h, mi, se] = t.as_slice() else { return None };
    if !(1..=31).contains(&d) || *h > 23 || *mi > 59 || *se > 60 {
        return None;
    }
    let days = days_from_civil(y, m, d);
    (days >= 0).then(|| days as u64 * 86400 + h * 3600 + mi * 60 + se)
}

fn civil_from_days(z: i64) -> (i64, u32, u32) {
    let z = z + 719468;
    let era = if z >= 0 { z } else { z - 146096 } / 146097;
    let doe = (z - era * 146097) as u64;
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = (doy - (153 * mp + 2) / 5 + 1) as u32;
    let m = if mp < 10 { mp + 3 } else { mp - 9 } as u32;
    let y = yoe as i64 + era * 400;
    (if m <= 2 { y + 1 } else { y }, m, d)
}

fn days_from_civil(y: i64, m: u32, d: u32) -> i64 {
    let y = if m <= 2 { y - 1 } else { y };
    let era = if y >= 0 { y } else { y - 399 } / 400;
    let yoe = (y - era * 400) as u64;
    let mp = if m > 2 { m - 3 } else { m + 9 } as u64;
    let doy = (153 * mp + 2) / 5 + d as u64 - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146097 + doe as i64 - 719468
}

#[cfg(test)]
mod tests {
    use super::*;

    fn site() -> Site {
        Site::new("# c\nport = 8750\n", "a{}", ".")
    }

    fn cfg(args: &[&str], env: &[(&str, &str)]) -> Config {
        let args: Vec<String> = args.iter().map(|s| s.to_string()).collect();
        let env: Vec<(String, String)> = env.iter().map(|(k, v)| (k.to_string(), v.to_string())).collect();
        parse_config(&site(), &args, &|k| env.iter().find(|(n, _)| n == k).map(|(_, v)| v.clone())).unwrap()
    }

    #[test]
    fn config_modes() {
        let c = cfg(&[], &[]);
        assert_eq!((c.port, c.host.as_str(), c.dev), (8750, "127.0.0.1", false));
        assert!(c.root.ends_with("build/site"));
        assert!(cfg(&["8757"], &[]).dev);
        assert!(cfg(&["8750", "x", "0.0.0.0"], &[]).dev);
        assert!(cfg(&["--dev"], &[]).dev);
        assert!(!cfg(&["--prod", "8757"], &[]).dev);
        assert!(cfg(&[], &[("WIKI_DEV", "1")]).dev);
        assert!(cfg(&[], &[("DEV", "yes")]).dev);
        assert!(!cfg(&[], &[("WIKI_DEV", ""), ("DEV", "1")]).dev, "set-but-empty WIKI_DEV wins");
        assert!(!cfg(&["8757"], &[("WIKI_DEV", "off")]).dev);
        assert_eq!(cfg(&[], &[("BIND_HOST", "::1")]).host, "::1");
    }

    #[test]
    fn dev_theme_goes_before_head_end_or_body() {
        let tag = b"<style id=\"dev-theme\">x</style>";
        assert_eq!(inject_dev_theme(b"<HEAD></HEAD><body>", tag), b"<HEAD><style id=\"dev-theme\">x</style></HEAD><body>".to_vec());
        assert_eq!(inject_dev_theme(b"<bodyx><body class=a>", tag), b"<bodyx><style id=\"dev-theme\">x</style><body class=a>".to_vec());
        assert_eq!(inject_dev_theme(b"<body", tag), b"<style id=\"dev-theme\">x</style><body".to_vec());
        assert_eq!(inject_dev_theme(b"hi", tag), b"<style id=\"dev-theme\">x</style>hi".to_vec());
        let done = b"<style id=\"dev-theme\"></style></head>";
        assert_eq!(inject_dev_theme(done, tag), done.to_vec());
    }

    #[test]
    fn percent_decoding() {
        assert_eq!(percent_decode("/a%20b%2F%zz%4"), b"/a b/%zz%4".to_vec());
        assert_eq!(percent_decode("%41"), b"A".to_vec());
        assert_eq!(percent_decode("%"), b"%".to_vec());
    }

    #[test]
    fn paths_stay_inside_the_root() {
        let dir = std::env::temp_dir().join(format!("wiki-serve-test-{}", std::process::id()));
        let root = dir.join("site");
        fs::create_dir_all(root.join("sub")).unwrap();
        fs::create_dir_all(root.join(".git")).unwrap();
        fs::write(root.join("sub/a.html"), "a").unwrap();
        fs::write(root.join(".git/config"), "x").unwrap();
        fs::write(dir.join("secret"), "x").unwrap();
        std::os::unix::fs::symlink(dir.join("secret"), root.join("link")).unwrap();
        let root = fs::canonicalize(&root).unwrap();
        assert_eq!(translate_path(&root, "/sub/a.html"), Some(root.join("sub/a.html")));
        assert_eq!(translate_path(&root, "/sub/../sub/./a.html"), Some(root.join("sub/a.html")));
        assert_eq!(translate_path(&root, "/../../secret"), None);
        assert_eq!(translate_path(&root, "/..%2f..%2fsecret"), None);
        assert_eq!(translate_path(&root, "/%2e%2e/%2e%2e/etc/passwd"), None);
        assert_eq!(translate_path(&root, "/.git/config"), None);
        assert_eq!(translate_path(&root, "/%00"), None);
        assert_eq!(translate_path(&root, "/link"), None, "symlinks out of the root");
        assert_eq!(translate_path(&root, "/"), Some(root.clone()));
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn dates_round_trip() {
        assert_eq!(http_date(784111777), "Sun, 06 Nov 1994 08:49:37 GMT");
        assert_eq!(parse_http_date("Sun, 06 Nov 1994 08:49:37 GMT"), Some(784111777));
        assert_eq!(parse_http_date("Wed, 21 Oct 2099 07:28:00 GMT"), Some(4096250880));
        assert_eq!(parse_http_date("Sunday, 06-Nov-94 08:49:37 GMT"), None);
        assert_eq!(http_date(0), "Thu, 01 Jan 1970 00:00:00 GMT");
    }

    #[test]
    fn loopback() {
        assert!(is_loopback("127.0.0.1".parse().unwrap()));
        assert!(is_loopback("::1".parse().unwrap()));
        assert!(is_loopback("::ffff:127.0.0.1".parse().unwrap()));
        assert!(!is_loopback("127.0.0.2".parse().unwrap()));
        assert!(!is_loopback("100.64.0.2".parse().unwrap()));
    }
}
