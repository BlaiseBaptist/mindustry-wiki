//! The Mindustry wiki's server: the shared static server (packages/wiki-serve) plus the two
//! writable parts, the blueprint and map libraries.
//!
//! The shared blueprint library, /api/blueprints, is kept in data/blueprints.json (outside build/,
//! so rebuilds never touch it; `BLUEPRINT_LIB` moves it):
//!   GET    /api/blueprints              -> [{id, str, name, w, h, n, added}]
//!   POST   /api/blueprints  {"str": s}  -> {id, token} (token lets that browser delete it later)
//!   PATCH  /api/blueprints/<id>  {"name": ..., "description": ..., "labels": [...]} with the same permissions as DELETE
//!   DELETE /api/blueprints/<id>  with header X-Delete-Token: <token>, or from an admin
//!   GET    /api/session             -> {admin, login, local}
//! Admins can edit or remove any entry. They are:
//!   - tailnet members who come in over the tailnet rather than Funnel: Tailscale adds
//!     Tailscale-User-Login for them and strips any copy a client sends; Funnel (public) traffic
//!     never carries it and is marked with Tailscale-Funnel-Request.
//!   - the local site: requests made on this machine straight to the server
//!     (http://localhost:<port>). Everything Tailscale proxies carries X-Forwarded-For/-Host, so a
//!     loopback request without them did not come through Tailscale. The Host must be localhost
//!     too, so a web page can't reach it by rebinding its own domain to 127.0.0.1.
//!
//! Public uploads are rate limited, and the library has a total size cap. Every upload is decoded
//! here to check it is a real schematic; name/size come from the data itself.
//!
//! The map library, /api/maps, works the same way for maps (.msav files), kept in data/maps/
//! (`MAP_LIB` moves it):
//!   GET    /api/maps                    -> [{id, name, author, description, w, h, planet, ores, ...}]
//!   GET    /api/maps/<id>               -> that entry
//!   GET    /api/maps/<id>/map.{json,tiles,png,msav}  what the interactive map draws, and the file
//!   POST   /api/maps  (body: the .msav)  -> {id, token}
//!   DELETE /api/maps/<id>  with header X-Delete-Token: <token>, or from an admin
//! Each upload is loaded with the game itself (dumper/MapImport.java, compiled by build.sh), in a
//! separate JVM with a memory cap and a time limit, a couple at a time. `MAP_IMPORTER` (a program
//! taking <msav> <out dir> <base>) replaces the JVM, and `JAVA` picks the java binary.

mod schematic;

use base64::Engine as _;
use serde_json::{json, Map, Value};
use sha2::{Digest, Sha256};
use std::collections::HashMap;
use std::fs;
use std::io::Read;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::{Condvar, Mutex};
use std::time::{Duration, Instant};
use wiki_serve::{is_loopback, Api, Config, Request, Response};

const MAX_STR: usize = 400_000; // base64 chars per schematic
const MAX_ENTRIES: usize = 5000;
const MAX_LIB_BYTES: usize = 64 << 20; // whole library on disk
const RATE_WINDOW: f64 = 3600.0; // seconds
const RATE_PER_CLIENT: usize = 30; // public uploads per client per window
const RATE_GLOBAL: usize = 300; // public uploads from everyone per window
const MAX_MAP_BYTES: u64 = 8 << 20; // one uploaded .msav
const MAX_MAPS: usize = 2000;
const MAX_MAP_LIB_BYTES: u64 = 1 << 30; // whole map library on disk, every file
const MAP_RATE_PER_CLIENT: usize = 10; // public map uploads per client per window
const MAP_RATE_GLOBAL: usize = 60; // public map uploads from everyone per window
const IMPORT_TIMEOUT: Duration = Duration::from_secs(120); // the game may take this long to load one map
const IMPORT_SLOTS: usize = 2;
const MAP_FILES: [(&str, &str); 4] = [
    ("map.json", "application/json"),
    ("map.tiles", "application/octet-stream"),
    ("map.png", "image/png"),
    ("map.msav", "application/octet-stream"),
];

fn main() {
    wiki_serve::run(wiki_serve::site!(), Libraries::new())
}

// ---- who is asking ----

/// The signed-in tailnet user behind this request, or None for Funnel/public traffic.
fn tailnet_login(req: &Request) -> Option<String> {
    if req.header("Tailscale-Funnel-Request").is_some() {
        return None;
    }
    req.header("Tailscale-User-Login").map(str::trim).filter(|s| !s.is_empty()).map(String::from)
}

const LOCAL_HOSTS: [&str; 3] = ["localhost", "127.0.0.1", "[::1]"];
const PROXY_HEADERS: [&str; 6] = [
    "X-Forwarded-For",
    "X-Forwarded-Host",
    "X-Forwarded-Proto",
    "Forwarded",
    "Tailscale-Funnel-Request",
    "Tailscale-User-Login",
];

fn request_host(req: &Request) -> String {
    let h = req.header("Host").unwrap_or("").trim().to_lowercase();
    if h.starts_with('[') {
        return match h.find(']') {
            Some(i) => h[..=i].to_string(),
            None => String::new(),
        };
    }
    h.split(':').next().unwrap_or("").to_string()
}

/// A request made on this machine straight to the server, not proxied by Tailscale.
fn is_local(req: &Request) -> bool {
    is_loopback(req.peer)
        && !PROXY_HEADERS.iter().any(|h| req.header(h).is_some())
        && LOCAL_HOSTS.contains(&request_host(req).as_str())
}

/// Who may edit or remove any entry: a tailnet login, "local", or None.
fn admin(req: &Request) -> Option<String> {
    tailnet_login(req).or_else(|| is_local(req).then(|| "local".to_string()))
}

fn client(req: &Request) -> String {
    // Tailscale overwrites X-Forwarded-For with the real source address, and nothing else can
    // reach this loopback-only server, so the header identifies the client.
    req.header("X-Forwarded-For").map(|s| s.trim().to_string()).unwrap_or_else(|| req.peer.to_string())
}

// ---- rate limits and import slots ----

type Hits = HashMap<String, Vec<Instant>>;

/// Sliding-window upload counter, per client and overall.
struct RateLimit {
    per_client: usize,
    total: usize,
    /// Recent uploads per client, and from everyone.
    state: Mutex<(Hits, Vec<Instant>)>,
}

impl RateLimit {
    fn new(per_client: usize, total: usize) -> RateLimit {
        RateLimit { per_client, total, state: Mutex::new((HashMap::new(), Vec::new())) }
    }

    fn allow(&self, client: &str) -> bool {
        let now = Instant::now();
        let fresh = |t: &Instant| now.duration_since(*t).as_secs_f64() < RATE_WINDOW;
        let mut st = self.state.lock().unwrap_or_else(|e| e.into_inner());
        let (hits, all) = &mut *st;
        all.retain(fresh);
        let mut mine: Vec<Instant> = hits.get(client).map(|v| v.iter().copied().filter(fresh).collect()).unwrap_or_default();
        if all.len() >= self.total || mine.len() >= self.per_client {
            hits.insert(client.to_string(), mine);
            return false;
        }
        mine.push(now);
        all.push(now);
        hits.insert(client.to_string(), mine);
        if hits.len() > 10_000 {
            hits.retain(|_, v| v.last().is_some_and(fresh));
        }
        true
    }
}

/// A counting semaphore with a timeout on acquire.
struct Slots {
    free: Mutex<usize>,
    cv: Condvar,
}

impl Slots {
    fn acquire(&self, timeout: Duration) -> Option<SlotGuard<'_>> {
        let deadline = Instant::now() + timeout;
        let mut free = self.free.lock().unwrap_or_else(|e| e.into_inner());
        while *free == 0 {
            let left = deadline.checked_duration_since(Instant::now())?;
            free = self.cv.wait_timeout(free, left).unwrap_or_else(|e| e.into_inner()).0;
        }
        *free -= 1;
        Some(SlotGuard(self))
    }
}

struct SlotGuard<'a>(&'a Slots);

impl Drop for SlotGuard<'_> {
    fn drop(&mut self) {
        *self.0.free.lock().unwrap_or_else(|e| e.into_inner()) += 1;
        self.0.cv.notify_one();
    }
}

// ---- small helpers ----

fn random_bytes(n: usize) -> Vec<u8> {
    let mut buf = vec![0u8; n];
    fs::File::open("/dev/urandom").and_then(|mut f| f.read_exact(&mut buf)).expect("read /dev/urandom");
    buf
}

fn token() -> String {
    base64::engine::general_purpose::URL_SAFE_NO_PAD.encode(random_bytes(18))
}

fn new_id() -> String {
    random_bytes(6).iter().map(|b| format!("{b:02x}")).collect()
}

fn sha256_hex(data: &[u8]) -> String {
    Sha256::digest(data).iter().map(|b| format!("{b:02x}")).collect()
}

fn token_hash(t: &str) -> String {
    sha256_hex(t.as_bytes())
}

/// Compare without leaking where the strings differ.
fn same(a: &str, b: &str) -> bool {
    a.len() == b.len() && a.bytes().zip(b.bytes()).fold(0u8, |acc, (x, y)| acc | (x ^ y)) == 0
}

fn owns(entry: &Map<String, Value>, tok: &str) -> bool {
    !tok.is_empty() && entry.get("tok").and_then(Value::as_str).is_some_and(|h| same(h, &token_hash(tok)))
}

fn now_ms() -> u64 {
    std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_millis() as u64).unwrap_or(0)
}

fn json(code: u16, v: Value) -> Response {
    Response::json(code, v.to_string())
}

fn err(code: u16, msg: impl Into<String>) -> Response {
    json(code, json!({ "error": msg.into() }))
}

fn truncate(s: &str, n: usize) -> String {
    s.chars().take(n).collect()
}

fn is_map_id(s: &str) -> bool {
    s.len() == 12 && s.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

fn read_list(path: &Path) -> Vec<Map<String, Value>> {
    match fs::read(path) {
        Ok(b) => serde_json::from_slice::<Vec<Map<String, Value>>>(&b).expect("library file is not a JSON list of objects"),
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => Vec::new(),
        Err(e) => panic!("cannot read {}: {e}", path.display()),
    }
}

fn write_list(path: &Path, tmp: &Path, entries: &[Map<String, Value>]) -> std::io::Result<()> {
    if let Some(dir) = path.parent() {
        fs::create_dir_all(dir)?;
    }
    fs::write(tmp, serde_json::to_vec(entries).expect("serialize"))?;
    fs::rename(tmp, path)
}

fn str_field<'a>(e: &'a Map<String, Value>, k: &str) -> &'a str {
    e.get(k).and_then(Value::as_str).unwrap_or("")
}

// ---- the libraries ----

struct Libraries {
    repo: PathBuf,
    lib: PathBuf,
    maps: PathBuf,
    lib_lock: Mutex<()>,
    map_lock: Mutex<()>,
    uploads: RateLimit,
    map_uploads: RateLimit,
    import_slots: Slots,
}

impl Libraries {
    fn new() -> Libraries {
        let repo = fs::canonicalize(wiki_serve::site!().repo).unwrap_or_else(|_| PathBuf::from(wiki_serve::site!().repo));
        let env_path = |k: &str, d: PathBuf| std::env::var_os(k).map(PathBuf::from).unwrap_or(d);
        Libraries {
            lib: env_path("BLUEPRINT_LIB", repo.join("data/blueprints.json")),
            maps: env_path("MAP_LIB", repo.join("data/maps")),
            repo,
            lib_lock: Mutex::new(()),
            map_lock: Mutex::new(()),
            uploads: RateLimit::new(RATE_PER_CLIENT, RATE_GLOBAL),
            map_uploads: RateLimit::new(MAP_RATE_PER_CLIENT, MAP_RATE_GLOBAL),
            import_slots: Slots { free: Mutex::new(IMPORT_SLOTS), cv: Condvar::new() },
        }
    }

    fn read_lib(&self) -> Vec<Map<String, Value>> {
        read_list(&self.lib)
    }

    fn write_lib(&self, entries: &[Map<String, Value>]) -> std::io::Result<()> {
        write_list(&self.lib, &self.lib.with_extension("tmp"), entries)
    }

    fn read_maps(&self) -> Vec<Map<String, Value>> {
        read_list(&self.maps.join("index.json"))
    }

    fn write_maps(&self, entries: &[Map<String, Value>]) -> std::io::Result<()> {
        write_list(&self.maps.join("index.json"), &self.maps.join("index.tmp"), entries)
    }
}

impl Api for Libraries {
    fn handle(&self, _cfg: &Config, req: &mut Request) -> Option<Response> {
        let get = req.method == "GET" || req.method == "HEAD";
        let path = req.path.clone();
        let target = req.target.clone();
        Some(match req.method.as_str() {
            _ if get && path == "/api/blueprints" => self.list_blueprints(),
            _ if get && (path == "/api/maps" || path.starts_with("/api/maps/")) => self.get_map(path["/api/maps".len()..].trim_matches('/')),
            _ if get && path == "/api/session" => {
                let login = tailnet_login(req);
                let local = login.is_none() && is_local(req);
                json(200, json!({ "admin": login.is_some() || local, "login": login, "local": local }))
            }
            "POST" if target == "/api/maps" => self.post_map(req),
            "POST" if target == "/api/blueprints" => self.post_blueprint(req),
            "PATCH" if target.starts_with("/api/blueprints/") => self.patch_blueprint(req),
            "DELETE" if target.starts_with("/api/maps/") => self.delete_map(req, &target["/api/maps/".len()..]),
            "DELETE" if target.starts_with("/api/blueprints/") => self.change_blueprint(req, None),
            _ => return None,
        })
    }
}

// ---- blueprints ----

impl Libraries {
    fn list_blueprints(&self) -> Response {
        let _g = self.lib_lock.lock().unwrap_or_else(|e| e.into_inner());
        let entries: Vec<Map<String, Value>> = self
            .read_lib()
            .into_iter()
            .map(|mut e| {
                e.remove("tok");
                e
            })
            .collect();
        json(200, Value::from(entries.into_iter().map(Value::Object).collect::<Vec<_>>()))
    }

    fn post_blueprint(&self, req: &mut Request) -> Response {
        let n = req.content_length();
        if !(n > 0 && n <= (MAX_STR + 1000) as u64) {
            return err(413, "too large");
        }
        if admin(req).is_none() && !self.uploads.allow(&client(req)) {
            return err(429, "too many uploads, try again later");
        }
        let Ok(body) = req.read_body(n) else {
            return Response { close: true, ..Response::new(400) };
        };
        let parsed = (|| -> Result<(String, schematic::Info), String> {
            let v: Value = serde_json::from_slice(&body).map_err(|e| e.to_string())?;
            let s = v.get("str").and_then(Value::as_str).ok_or("'str'")?;
            let s: String = s.split_whitespace().collect();
            if s.len() > MAX_STR {
                return Err("too large".into());
            }
            let info = schematic::info(&s)?;
            Ok((s, info))
        })();
        let (s, info) = match parsed {
            Ok(x) => x,
            Err(e) => return err(400, format!("not a valid schematic ({e})")),
        };
        let _g = self.lib_lock.lock().unwrap_or_else(|e| e.into_inner());
        let mut entries = self.read_lib();
        if let Some(e) = entries.iter().find(|e| str_field(e, "str") == s) {
            return json(200, json!({ "id": e.get("id"), "dup": true }));
        }
        let total: usize = entries.iter().map(|x| str_field(x, "str").len()).sum();
        if entries.len() >= MAX_ENTRIES || total + s.len() > MAX_LIB_BYTES {
            return err(507, "library full");
        }
        let tok = token();
        let id = new_id();
        let Value::Object(e) = json!({
            "id": id, "str": s, "name": info.name, "w": info.w, "h": info.h, "n": info.n,
            "added": now_ms(), "tok": token_hash(&tok),
        }) else { unreachable!() };
        entries.insert(0, e);
        if self.write_lib(&entries).is_err() {
            return err(500, "could not save the library");
        }
        json(201, json!({ "id": id, "token": tok }))
    }

    fn patch_blueprint(&self, req: &mut Request) -> Response {
        let size = req.content_length();
        if !(size > 0 && size <= 65536) {
            return err(413, "too large");
        }
        let invalid = || err(400, "invalid name or description");
        let Ok(raw) = req.read_body(size) else { return invalid() };
        let Ok(Value::Object(body)) = serde_json::from_slice::<Value>(&raw) else { return invalid() };
        let (Some(Value::String(name)), Some(Value::String(desc))) = (body.get("name"), body.get("description")) else {
            return invalid();
        };
        if name.trim().is_empty() || name.chars().count() > 200 || desc.chars().count() > 5000 {
            return invalid();
        }
        let mut edits = vec![("name".to_string(), name.trim().to_string()), ("description".to_string(), desc.clone())];
        if let Some(labels) = body.get("labels") {
            let ok = labels.as_array().filter(|l| l.len() <= 64).and_then(|l| {
                l.iter()
                    .map(|t| t.as_str().filter(|t| !t.trim().is_empty() && t.chars().count() <= 100).map(|t| t.trim().to_string()))
                    .collect::<Option<Vec<String>>>()
            });
            let Some(tags) = ok else { return err(400, "use up to 64 tags of 1–100 characters each") };
            let mut seen = Vec::new();
            for t in tags {
                if !seen.contains(&t) {
                    seen.push(t);
                }
            }
            edits.push(("labels".to_string(), schematic::python_json_list(&seen)));
        }
        self.change_blueprint(req, Some(edits))
    }

    /// Edit (PATCH) or remove (DELETE) one blueprint.
    fn change_blueprint(&self, req: &Request, edits: Option<Vec<(String, String)>>) -> Response {
        let bid = &req.target["/api/blueprints/".len()..];
        let tok = req.header("X-Delete-Token").unwrap_or("");
        let _g = self.lib_lock.lock().unwrap_or_else(|e| e.into_inner());
        let mut entries = self.read_lib();
        let Some(i) = entries.iter().position(|e| str_field(e, "id") == bid) else {
            return err(404, "no such blueprint");
        };
        let is_admin = admin(req).is_some();
        if !owns(&entries[i], tok) && !is_admin {
            return err(403, "only the browser that shared it can change it");
        }
        let reply = match edits {
            Some(edits) => {
                if !is_admin && !self.uploads.allow(&client(req)) {
                    return err(429, "too many uploads, try again later");
                }
                let Ok(updated) = schematic::with_tags(str_field(&entries[i], "str"), &edits) else {
                    return err(400, "cannot encode schematic metadata");
                };
                let others: Vec<&str> = entries.iter().enumerate().filter(|(j, _)| *j != i).map(|(_, e)| str_field(e, "str")).collect();
                if others.contains(&updated.as_str()) {
                    return err(409, "that blueprint already exists");
                }
                if updated.len() > MAX_STR || others.iter().map(|s| s.len()).sum::<usize>() + updated.len() > MAX_LIB_BYTES {
                    return err(413, "too large");
                }
                let name = edits[0].1.clone();
                entries[i].insert("str".into(), Value::from(updated.clone()));
                entries[i].insert("name".into(), Value::from(name.clone()));
                json!({ "str": updated, "name": name })
            }
            None => {
                entries.remove(i);
                json!({ "ok": true })
            }
        };
        if self.write_lib(&entries).is_err() {
            return err(500, "could not save the library");
        }
        json(200, reply)
    }
}

// ---- maps ----

fn public_map(e: &Map<String, Value>) -> Value {
    Value::Object(e.iter().filter(|(k, _)| *k != "tok" && *k != "sha").map(|(k, v)| (k.clone(), v.clone())).collect())
}

/// A map file is a zlib stream that starts with MSAV.
fn looks_like_msav(data: &[u8]) -> bool {
    let mut d = flate2::Decompress::new(true);
    let mut out = [0u8; 4];
    let mut got = 0;
    let input = &data[..data.len().min(4096)];
    while got < 4 {
        let before_in = d.total_in() as usize;
        match d.decompress(&input[before_in..], &mut out[got..], flate2::FlushDecompress::None) {
            Ok(status) => {
                let now = d.total_out() as usize;
                let progressed = now > got || d.total_in() as usize > before_in;
                got = now;
                if status == flate2::Status::StreamEnd || !progressed {
                    break;
                }
            }
            Err(_) => return false,
        }
    }
    got == 4 && &out == b"MSAV"
}

/// Cleaned map info and the files the map page draws.
type Imported = (Map<String, Value>, Vec<(&'static str, Vec<u8>)>);

enum ImportError {
    /// The map's fault: 400 with this reason.
    Bad(String),
    /// Ours (no importer, missing output): 503.
    Setup(String),
}

impl Libraries {
    fn map_dir_bytes(&self) -> u64 {
        let Ok(dirs) = fs::read_dir(&self.maps) else { return 0 };
        dirs.flatten()
            .filter(|d| !d.file_name().as_encoded_bytes().starts_with(b"."))
            .filter_map(|d| fs::read_dir(d.path()).ok())
            .flat_map(|files| files.flatten())
            .filter(|f| !f.file_name().as_encoded_bytes().starts_with(b"."))
            .filter_map(|f| fs::metadata(f.path()).ok())
            .filter(|m| m.is_file())
            .map(|m| m.len())
            .sum()
    }

    fn get_map(&self, rest: &str) -> Response {
        if rest.is_empty() {
            let _g = self.map_lock.lock().unwrap_or_else(|e| e.into_inner());
            return json(200, Value::from(self.read_maps().iter().map(public_map).collect::<Vec<_>>()));
        }
        let (mid, name) = rest.split_once('/').unwrap_or((rest, ""));
        let kind = MAP_FILES.iter().find(|(f, _)| *f == name);
        if !is_map_id(mid) || (!name.is_empty() && kind.is_none()) {
            return err(404, "no such map");
        }
        let _g = self.map_lock.lock().unwrap_or_else(|e| e.into_inner());
        let Some(hit) = self.read_maps().into_iter().find(|e| str_field(e, "id") == mid) else {
            return err(404, "no such map");
        };
        let Some((file, ctype)) = kind else { return json(200, public_map(&hit)) };
        let Ok(body) = fs::read(self.maps.join(mid).join(file)) else { return err(404, "no such map") };
        let mut resp = Response::new(200).bytes(ctype, body);
        if *file == "map.msav" {
            let safe: String = str_field(&hit, "name").chars().filter(|c| c.is_ascii_alphanumeric() || " ._-".contains(*c)).collect();
            let safe = safe.trim();
            let safe = if safe.is_empty() { "map" } else { safe };
            resp = resp.header("Content-Disposition", format!("attachment; filename=\"{}.msav\"", truncate(safe, 80)));
        }
        resp
    }

    fn post_map(&self, req: &mut Request) -> Response {
        let n = req.content_length();
        if !(n > 0 && n <= MAX_MAP_BYTES) {
            return err(413, format!("maps can be up to {} MB", MAX_MAP_BYTES >> 20));
        }
        if admin(req).is_none() && !self.map_uploads.allow(&client(req)) {
            return err(429, "too many uploads, try again later");
        }
        let Ok(data) = req.read_body(n) else { return Response { close: true, ..Response::new(400) } };
        if !looks_like_msav(&data) {
            return err(400, "not a Mindustry map (.msav) file");
        }
        let sha = sha256_hex(&data);
        let full = |entries: &[Map<String, Value>], extra: u64| entries.len() >= MAX_MAPS || self.map_dir_bytes() + extra > MAX_MAP_LIB_BYTES;
        {
            let _g = self.map_lock.lock().unwrap_or_else(|e| e.into_inner());
            let entries = self.read_maps();
            if let Some(dup) = entries.iter().find(|e| str_field(e, "sha") == sha) {
                return json(200, json!({ "id": dup.get("id"), "dup": true }));
            }
            if full(&entries, n) {
                return err(507, "map library full");
            }
        }
        let imported = {
            let Some(_slot) = self.import_slots.acquire(Duration::from_secs(30)) else {
                return err(503, "busy loading other maps, try again in a minute");
            };
            self.import_map(&data)
        };
        let (info, mut files) = match imported {
            Ok(x) => x,
            Err(ImportError::Bad(why)) => return err(400, format!("could not load that map ({why})")),
            Err(ImportError::Setup(why)) => {
                eprintln!("map import: {why}");
                return err(503, "map import is unavailable right now");
            }
        };
        files.push(("map.msav", data));
        let size: u64 = files.iter().map(|(_, b)| b.len() as u64).sum();
        let _g = self.map_lock.lock().unwrap_or_else(|e| e.into_inner());
        let mut entries = self.read_maps();
        if let Some(dup) = entries.iter().find(|e| str_field(e, "sha") == sha) {
            return json(200, json!({ "id": dup.get("id"), "dup": true }));
        }
        if full(&entries, size) {
            return err(507, "map library full");
        }
        let tok = token();
        let id = new_id();
        let mut e = Map::new();
        e.insert("id".into(), Value::from(id.clone()));
        e.extend(info);
        e.insert("added".into(), Value::from(now_ms()));
        e.insert("sha".into(), Value::from(sha));
        e.insert("tok".into(), Value::from(token_hash(&tok)));
        let dir = self.maps.join(&id);
        let saved = fs::create_dir_all(&self.maps)
            .and_then(|_| fs::create_dir(&dir))
            .and_then(|_| files.iter().try_for_each(|(name, body)| fs::write(dir.join(name), body)));
        if saved.is_err() {
            let _ = fs::remove_dir_all(&dir);
            return err(500, "could not save the map");
        }
        entries.insert(0, e);
        if self.write_maps(&entries).is_err() {
            return err(500, "could not save the map library");
        }
        json(201, json!({ "id": id, "token": tok }))
    }

    fn delete_map(&self, req: &Request, mid: &str) -> Response {
        let tok = req.header("X-Delete-Token").unwrap_or("");
        let _g = self.map_lock.lock().unwrap_or_else(|e| e.into_inner());
        let mut entries = self.read_maps();
        let found = if is_map_id(mid) { entries.iter().position(|e| str_field(e, "id") == mid) } else { None };
        let Some(i) = found else { return err(404, "no such map") };
        if !owns(&entries[i], tok) && admin(req).is_none() {
            return err(403, "only the browser that shared it can remove it");
        }
        entries.remove(i);
        if self.write_maps(&entries).is_err() {
            return err(500, "could not save the map library");
        }
        let _ = fs::remove_dir_all(self.maps.join(mid));
        json(200, json!({ "ok": true }))
    }

    /// How to run dumper/MapImport: MAP_IMPORTER (a program taking <msav> <out dir> <base>) or the JVM.
    fn importer_command(&self, msav: &Path, out: &Path) -> Option<Command> {
        if let Some(custom) = std::env::var_os("MAP_IMPORTER").filter(|s| !s.is_empty()) {
            let mut c = Command::new(custom);
            c.arg(msav).arg(out).arg("map");
            return Some(c);
        }
        let here = &self.repo;
        if !here.join("build/classes/MapImport.class").is_file() {
            return None;
        }
        let brew = Path::new("/opt/homebrew/opt/openjdk@25/bin/java");
        let java = std::env::var_os("JAVA").filter(|s| !s.is_empty()).map(PathBuf::from).or_else(|| brew.is_file().then(|| brew.to_path_buf())).or_else(|| {
            std::env::var_os("PATH").and_then(|p| std::env::split_paths(&p).map(|d| d.join("java")).find(|j| j.is_file()))
        })?;
        let cp = ["build/classes", "vendor/server-release.jar", "vendor/assets"].map(|p| here.join(p).to_string_lossy().into_owned()).join(":");
        let mut c = Command::new(java);
        c.args(["-Xmx1g", "-XX:+UseSerialGC", "--enable-native-access=ALL-UNNAMED", "-Djava.awt.headless=true"])
            .arg(format!("-Dconfig={}", out.join("config").display()))
            .arg(format!("-Dbundle={}", here.join("vendor/assets/bundles/bundle").display()))
            .args(["-cp", &cp, "MapImport"])
            .arg(msav)
            .arg(out)
            .arg("map");
        Some(c)
    }

    /// Load an uploaded map with the game: its cleaned info and the files the map page draws.
    fn import_map(&self, data: &[u8]) -> Result<Imported, ImportError> {
        let tmp = std::env::temp_dir().join(format!("wiki-map-{}", new_id()));
        fs::create_dir(&tmp).map_err(|e| ImportError::Setup(e.to_string()))?;
        struct Cleanup(PathBuf);
        impl Drop for Cleanup {
            fn drop(&mut self) {
                let _ = fs::remove_dir_all(&self.0);
            }
        }
        let _cleanup = Cleanup(tmp.clone());
        let msav = tmp.join("upload.msav");
        fs::write(&msav, data).map_err(|e| ImportError::Setup(e.to_string()))?;
        let mut cmd = self.importer_command(&msav, &tmp).ok_or_else(|| ImportError::Setup("map import is not set up on this server".into()))?;
        let mut child = cmd
            .current_dir(&self.repo)
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::piped())
            .spawn()
            .map_err(|e| ImportError::Setup(format!("cannot start the importer: {e}")))?;
        let mut stderr = child.stderr.take().expect("piped stderr");
        let reader = std::thread::spawn(move || {
            let mut s = Vec::new();
            let _ = stderr.read_to_end(&mut s);
            s
        });
        let deadline = Instant::now() + IMPORT_TIMEOUT;
        let status = loop {
            match child.try_wait() {
                Ok(Some(s)) => break s,
                Ok(None) if Instant::now() < deadline => std::thread::sleep(Duration::from_millis(50)),
                Ok(None) => {
                    let _ = child.kill();
                    let _ = child.wait();
                    return Err(ImportError::Bad("the map took too long to load".into()));
                }
                Err(e) => return Err(ImportError::Setup(e.to_string())),
            }
        };
        let stderr = String::from_utf8_lossy(&reader.join().unwrap_or_default()).into_owned();
        if !status.success() {
            let why = stderr.lines().find_map(|l| l.strip_prefix("map import failed:")).map(|w| truncate(w.trim(), 200)).unwrap_or_default();
            return Err(ImportError::Bad(if why.is_empty() { "the game could not load it".into() } else { why }));
        }
        let info_raw = fs::read(tmp.join("map.info.json")).map_err(|e| ImportError::Setup(format!("map.info.json: {e}")))?;
        let info: Value = serde_json::from_slice(&info_raw).map_err(|e| ImportError::Bad(e.to_string()))?;
        let mut files = Vec::new();
        for (name, _) in MAP_FILES.iter().filter(|(n, _)| *n != "map.msav") {
            files.push((*name, fs::read(tmp.join(name)).map_err(|e| ImportError::Setup(format!("{name}: {e}")))?));
        }
        Ok((clean_info(&info).map_err(ImportError::Bad)?, files))
    }
}

/// Keep only the fields the map library shows, with sane types and lengths.
fn clean_info(info: &Value) -> Result<Map<String, Value>, String> {
    let get = |k: &str| info.get(k).unwrap_or(&Value::Null);
    let int = |k: &str| get(k).as_i64();
    let (Some(w), Some(h)) = (int("w"), int("h")) else { return Err("bad map size".into()) };
    if !(1..=2000).contains(&w) || !(1..=2000).contains(&h) {
        return Err("bad map size".into());
    }
    let text = |k: &str, default: &str, max: usize| -> Value {
        let s = match get(k) {
            Value::String(s) if !s.is_empty() => s.clone(),
            Value::Null | Value::Bool(false) | Value::String(_) => default.to_string(),
            Value::Array(a) if a.is_empty() => default.to_string(),
            Value::Object(o) if o.is_empty() => default.to_string(),
            Value::Number(n) if n.as_f64() == Some(0.0) => default.to_string(),
            other => other.to_string(),
        };
        Value::from(truncate(&s, max))
    };
    let mut clean = Map::new();
    clean.insert("name".into(), text("name", "Unnamed map", 200));
    clean.insert("author".into(), text("author", "", 200));
    clean.insert("description".into(), text("description", "", 2000));
    clean.insert("w".into(), Value::from(w));
    clean.insert("h".into(), Value::from(h));
    let planet = get("planet").as_str().filter(|p| *p == "serpulo" || *p == "erekir").unwrap_or("serpulo");
    clean.insert("planet".into(), Value::from(planet));
    for k in ["waves", "attack", "pvp"] {
        clean.insert(k.into(), Value::from(get(k) == &Value::Bool(true)));
    }
    for k in ["groundSpawns", "flyerSpawns"] {
        clean.insert(k.into(), Value::from(int(k).unwrap_or(0)));
    }
    for k in ["ores", "wallOres", "liquids"] {
        let counts: Map<String, Value> = match get(k) {
            Value::Object(o) => o.iter().filter(|(_, n)| n.is_i64() || n.is_u64()).map(|(r, n)| (truncate(r, 64), n.clone())).collect(),
            _ => Map::new(),
        };
        clean.insert(k.into(), Value::Object(counts));
    }
    Ok(clean)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn msav_sniffing() {
        use flate2::{write::ZlibEncoder, Compression};
        use std::io::Write;
        let z = |b: &[u8]| {
            let mut e = ZlibEncoder::new(Vec::new(), Compression::default());
            e.write_all(b).unwrap();
            e.finish().unwrap()
        };
        assert!(looks_like_msav(&z(b"MSAVrest of the map")));
        assert!(looks_like_msav(&z(b"MSAV")));
        assert!(!looks_like_msav(&z(b"MSA")));
        assert!(!looks_like_msav(&z(b"nope")));
        assert!(!looks_like_msav(b"MSAV not compressed"));
        assert!(!looks_like_msav(b""));
    }

    #[test]
    fn map_info_is_cleaned() {
        let info = json!({"name": "", "author": 5, "w": 2, "h": 1, "planet": "mars", "waves": 1, "pvp": true,
            "groundSpawns": 3, "flyerSpawns": "x", "ores": {"copper": 4, "lead": 1.5, "x": "y"}, "liquids": [1], "extra": 1});
        let c = clean_info(&info).unwrap();
        assert_eq!(Value::Object(c), json!({"name": "Unnamed map", "author": "5", "description": "", "w": 2, "h": 1,
            "planet": "serpulo", "waves": false, "attack": false, "pvp": true, "groundSpawns": 3, "flyerSpawns": 0,
            "ores": {"copper": 4}, "wallOres": {}, "liquids": {}}));
        assert!(clean_info(&json!({"w": 0, "h": 1})).is_err());
        assert!(clean_info(&json!({"w": 2001, "h": 1})).is_err());
    }

    #[test]
    fn ids_and_tokens() {
        assert!(is_map_id(&new_id()));
        assert!(!is_map_id("ABCDEF012345"));
        assert_eq!(token().len(), 24);
        assert!(same("abc", "abc") && !same("abc", "abd") && !same("abc", "ab"));
    }
}
