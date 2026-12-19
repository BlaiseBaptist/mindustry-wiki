//! Core data types, geometry helpers, D4 transforms, and JSON serialization.

use std::collections::{BTreeMap, HashMap};
use crate::json::{JsonVal, fmt_f64, json_escape};

pub const SCHEM_MAX: i32 = 64;
pub const BUS_MAX: f64 = 11.0;
pub const BUS_MAX_PHASE: f64 = 30.0;
pub const SERPULO_BRIDGE: &str = "bridge-conveyor";
pub const PHASE: &str = "phase-conveyor";
pub const MAX_SMALL_LINKS: usize = 9;
pub const MAX_LARGE_LINKS: usize = 14;

pub const DIRS: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
pub const SIDES: [&str; 4] = ["east", "north", "west", "south"];

#[inline]
pub fn lo(size: i32) -> i32 {
    (size - 1) / 2
}

#[inline]
pub fn belt_for(rate: f64) -> &'static str {
    if rate > 4.2 { "titanium-conveyor" } else { "conveyor" }
}

#[inline]
pub fn side_to_dir(s: &str) -> Option<usize> {
    match s {
        "east" => Some(0),
        "north" => Some(1),
        "west" => Some(2),
        "south" => Some(3),
        _ => None,
    }
}

#[derive(Clone, Debug)]
pub struct Rng(pub u64);

impl Rng {
    pub fn new(seed: u64) -> Self {
        Self(seed.wrapping_add(0x9E3779B97F4A7C15))
    }
    #[inline]
    pub fn next_u64(&mut self) -> u64 {
        let mut x = self.0;
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        self.0 = x;
        x
    }
    #[inline]
    pub fn next_f64(&mut self) -> f64 {
        (self.next_u64() >> 11) as f64 / (1u64 << 53) as f64
    }
    #[inline]
    pub fn next_f32(&mut self) -> f32 {
        self.next_f64() as f32
    }
    #[inline]
    pub fn gen_range(&mut self, n: usize) -> usize {
        if n <= 1 { return 0; }
        // Truncate to 32 bits as `as usize` does on wasm32, so native builds (the blueprint
        // crate calls this natively) pick the same values as the browser's WASM build.
        (self.next_u64() as u32 as usize) % n
    }
}

#[derive(Clone, Debug)]
pub struct StageInput {
    pub block: String,
    pub size: i32,
    pub count: usize,
    pub run: f64,
    pub inputs: BTreeMap<String, f64>,
    pub item_outputs: BTreeMap<String, f64>,
    pub liquid_inputs: BTreeMap<String, f64>,
    pub liquid_outputs: BTreeMap<String, f64>,
    pub power: bool,
}

#[derive(Clone, Debug)]
pub struct ProductSpec {
    pub rate: f64,
    pub at_least: bool,
}

#[derive(Clone, Debug)]
pub struct FactoryInput {
    pub stages: Vec<StageInput>,
    pub raw: BTreeMap<String, f64>,
    pub products: BTreeMap<String, ProductSpec>,
    pub no_excess: bool,
}

impl FactoryInput {
    pub fn from_json_val(v: &JsonVal) -> Result<Self, String> {
        let stages_arr = v.get("stages").and_then(|x| x.as_arr()).ok_or("missing stages")?;
        let mut stages = Vec::with_capacity(stages_arr.len());
        for s in stages_arr {
            let block = s.get("block").and_then(|x| x.as_str()).ok_or("stage block")?.to_string();
            let size = s.get("size").and_then(|x| x.as_f64()).ok_or("stage size")? as i32;
            let count = s.get("count").and_then(|x| x.as_f64()).ok_or("stage count")? as usize;
            let run = s.get("run").and_then(|x| x.as_f64()).unwrap_or(count as f64);
            let power = s.get("power").and_then(|x| x.as_bool()).unwrap_or(true);
            let parse_map = |k: &str| -> BTreeMap<String, f64> {
                let mut m = BTreeMap::new();
                if let Some(obj) = s.get(k).and_then(|x| x.as_obj()) {
                    for (ik, iv) in obj {
                        if let Some(n) = iv.as_f64() {
                            if n > 0.0 { m.insert(ik.clone(), n); }
                        }
                    }
                }
                m
            };
            stages.push(StageInput {
                block, size, count, run, power,
                inputs: parse_map("inputs"),
                item_outputs: parse_map("itemOutputs"),
                liquid_inputs: parse_map("liquidInputs"),
                liquid_outputs: parse_map("liquidOutputs"),
            });
        }
        let mut raw = BTreeMap::new();
        if let Some(obj) = v.get("raw").and_then(|x| x.as_obj()) {
            for (k, val) in obj {
                if let Some(n) = val.as_f64() {
                    if n > 0.0 { raw.insert(k.clone(), n); }
                }
            }
        }
        let mut products = BTreeMap::new();
        if let Some(obj) = v.get("products").and_then(|x| x.as_obj()) {
            for (k, val) in obj {
                let rate = val.get("rate").and_then(|x| x.as_f64()).unwrap_or(0.0);
                let at_least = val.get("atLeast").and_then(|x| x.as_bool()).unwrap_or(false);
                products.insert(k.clone(), ProductSpec { rate, at_least });
            }
        }
        let no_excess = v.get("noExcess").and_then(|x| x.as_bool()).unwrap_or(false);
        Ok(Self { stages, raw, products, no_excess })
    }
}

#[derive(Clone, Debug)]
pub struct MachineSpec {
    pub id: usize,
    pub stage_idx: usize,
    pub block: String,
    pub size: i32,
    pub in_rate: f64,
    pub in_types: usize,
    pub item_out: String,
    pub out_rate: f64,
    pub is_interm: bool,
    pub is_final: bool,
    pub power: bool,
    /// Optional hub group assignment for multi-hub floorplans (usize::MAX = any hub)
    pub hub_group: usize,
}

#[derive(Clone, Debug)]
pub struct Placed {
    pub is_hub: bool,
    pub hub_idx: usize, // index among hubs if is_hub, or assigned hub_group if machine
    pub spec_idx: usize, // index into machines slice (0 for hubs)
    pub block: String,
    pub size: i32,
    pub stage_idx: usize,
    pub in_rate: f64,
    pub in_types: usize,
    pub out_rate: f64,
    pub item_out: String,
    pub is_interm: bool,
    pub is_final: bool,
    pub power: bool,
    pub x0: i32,
    pub y0: i32,
}

#[derive(Clone, Copy, Debug)]
pub struct BBox {
    pub x0: i32,
    pub y0: i32,
    pub x1: i32,
    pub y1: i32,
    pub w: i32,
    pub h: i32,
    pub area: i32,
}

#[inline]
pub fn bbox_of(placed: &[Placed]) -> BBox {
    let mut x0 = i32::MAX;
    let mut y0 = i32::MAX;
    let mut x1 = i32::MIN;
    let mut y1 = i32::MIN;
    for p in placed {
        if p.x0 < x0 { x0 = p.x0; }
        if p.y0 < y0 { y0 = p.y0; }
        if p.x0 + p.size > x1 { x1 = p.x0 + p.size; }
        if p.y0 + p.size > y1 { y1 = p.y0 + p.size; }
    }
    let w = (x1 - x0).max(0);
    let h = (y1 - y0).max(0);
    BBox { x0, y0, x1, y1, w, h, area: w * h }
}

#[inline]
pub fn edge_overlap_rect(ax: i32, ay: i32, asz: i32, bx: i32, by: i32, bsz: i32) -> Option<(i32, i32)> {
    let ox = (ax + asz).min(bx + bsz) - ax.max(bx);
    let oy = (ay + asz).min(by + bsz) - ay.max(by);
    if ox > 0 {
        let gap = (ay - (by + bsz)).max(by - (ay + asz));
        if gap >= 0 { return Some((gap, ox)); }
    }
    if oy > 0 {
        let gap = (ax - (bx + bsz)).max(bx - (ax + asz));
        if gap >= 0 { return Some((gap, oy)); }
    }
    None
}

#[inline]
pub fn overlaps_any(placed: &[Placed], x0: i32, y0: i32, s: i32, ignore: Option<usize>) -> bool {
    for (i, p) in placed.iter().enumerate() {
        if ignore == Some(i) { continue; }
        if x0 < p.x0 + p.size && x0 + s > p.x0 && y0 < p.y0 + p.size && y0 + s > p.y0 {
            return true;
        }
    }
    false
}

#[derive(Clone, Debug)]
pub enum TileConfig {
    None,
    Point(i32, i32),
    Links(Vec<(i32, i32)>),
}

#[derive(Clone, Debug)]
pub struct Tile {
    pub block: String,
    pub x: i32,
    pub y: i32,
    pub rot: usize,
    pub size: i32,
    pub config: TileConfig,
    pub item_tag: Option<String>,
}

#[derive(Clone, Debug)]
pub struct ItemPort {
    pub at: (i32, i32),
    pub rate: f64,
    pub from: String,
    pub block: String,
}

#[derive(Clone, Debug)]
pub struct OutletPort {
    pub at: (i32, i32),
    pub mark: (i32, i32),
    pub side: String,
    pub rate: f64,
    pub at_least: bool,
}

#[derive(Clone, Debug)]
pub struct ProductPort {
    pub outlets: Vec<OutletPort>,
    pub total_rate: f64,
    pub at_least: bool,
}

#[derive(Clone, Debug)]
pub struct Ports {
    pub items: BTreeMap<String, Vec<ItemPort>>,
    pub products: BTreeMap<String, ProductPort>,
    pub node: Option<(i32, i32)>,
    pub powered: Vec<(i32, i32)>,
}

#[derive(Clone, Debug)]
pub struct Layout {
    pub tiles: Vec<Tile>,
    pub width: i32,
    pub height: i32,
    pub phase_count: usize,
    pub ports: Ports,
}

impl Layout {
    #[inline]
    pub fn area(&self) -> i32 {
        self.width * self.height
    }

    pub fn better_than(&self, other: &Layout) -> bool {
        let a = self.area();
        let b = other.area();
        if a != b { return a < b; }
        if self.phase_count != other.phase_count { return self.phase_count < other.phase_count; }
        self.tiles.len() < other.tiles.len()
    }

    /// D4 symmetry transform (rot90 in 0..4, flip_x bool) with exact mixed-size link remapping.
    pub fn transform(&self, rot90: usize, flip_x: bool) -> Layout {
        let w = self.width;
        let h = self.height;
        let map_pt = |px_in: i32, py_in: i32, sz: i32| -> (i32, i32) {
            let mut px = if flip_x { w - sz - (px_in - lo(sz)) + lo(sz) } else { px_in };
            let mut py = py_in;
            let mut cw = w;
            let mut ch = h;
            for _ in 0..rot90 {
                let lx = px - lo(sz);
                let ly = py - lo(sz);
                let nx = ly + lo(sz);
                let ny = (cw - sz - lx) + lo(sz);
                px = nx;
                py = ny;
                std::mem::swap(&mut cw, &mut ch);
            }
            (px, py)
        };
        let map_vec = |dx_in: i32, dy_in: i32| -> (i32, i32) {
            let mut vx = if flip_x { -dx_in } else { dx_in };
            let mut vy = dy_in;
            for _ in 0..rot90 {
                let nx = vy;
                let ny = -vx;
                vx = nx;
                vy = ny;
            }
            (vx, vy)
        };
        let map_dir = |d: usize| -> usize {
            let (vx, vy) = map_vec(DIRS[d].0, DIRS[d].1);
            DIRS.iter().position(|&(dx, dy)| dx == vx && dy == vy).unwrap_or(0)
        };
        let map_side = |s: &str| -> String {
            let d = side_to_dir(s).unwrap_or(0);
            SIDES[map_dir(d)].to_string()
        };

        let nw = if rot90 % 2 == 1 { h } else { w };
        let nh = if rot90 % 2 == 1 { w } else { h };

        // Map every cell to tile index for exact mixed-size power-node target lookup
        let mut cell_to_tile: HashMap<(i32, i32), usize> = HashMap::new();
        for (ti, t) in self.tiles.iter().enumerate() {
            let off = lo(t.size);
            for dx in 0..t.size {
                for dy in 0..t.size {
                    cell_to_tile.insert((t.x + dx - off, t.y + dy - off), ti);
                }
            }
        }

        let mut new_tiles = Vec::with_capacity(self.tiles.len());
        for t in &self.tiles {
            let (nx, ny) = map_pt(t.x, t.y, t.size);
            let cfg = match &t.config {
                TileConfig::None => TileConfig::None,
                TileConfig::Point(dx, dy) => {
                    let (mvx, mvy) = map_vec(*dx, *dy);
                    TileConfig::Point(mvx, mvy)
                }
                TileConfig::Links(links) => {
                    let mut nlinks = Vec::with_capacity(links.len());
                    for &(dx, dy) in links {
                        let tx = t.x + dx;
                        let ty = t.y + dy;
                        let (tnx, tny) = if let Some(&ti) = cell_to_tile.get(&(tx, ty)) {
                            let tgt = &self.tiles[ti];
                            map_pt(tgt.x, tgt.y, tgt.size)
                        } else {
                            map_pt(tx, ty, 1)
                        };
                        nlinks.push((tnx - nx, tny - ny));
                    }
                    TileConfig::Links(nlinks)
                }
            };
            new_tiles.push(Tile {
                block: t.block.clone(),
                x: nx,
                y: ny,
                rot: map_dir(t.rot),
                size: t.size,
                config: cfg,
                item_tag: t.item_tag.clone(),
            });
        }

        let mut new_items = BTreeMap::new();
        for (k, ps) in &self.ports.items {
            let mapped = ps.iter().map(|p| ItemPort {
                at: map_pt(p.at.0, p.at.1, 1),
                rate: p.rate,
                from: map_side(&p.from),
                block: p.block.clone(),
            }).collect();
            new_items.insert(k.clone(), mapped);
        }
        let mut new_prods = BTreeMap::new();
        for (k, p) in &self.ports.products {
            let outlets = p.outlets.iter().map(|o| OutletPort {
                at: map_pt(o.at.0, o.at.1, 1),
                mark: map_pt(o.mark.0, o.mark.1, 1),
                side: map_side(&o.side),
                rate: o.rate,
                at_least: o.at_least,
            }).collect();
            new_prods.insert(k.clone(), ProductPort {
                outlets,
                total_rate: p.total_rate,
                at_least: p.at_least,
            });
        }
        let new_node = self.ports.node.map(|(nx, ny)| {
            let sz = self.tiles.iter().find(|t| t.x == nx && t.y == ny).map(|t| t.size).unwrap_or(1);
            map_pt(nx, ny, sz)
        });
        let new_powered = self.ports.powered.iter().map(|&(px, py)| {
            let sz = self.tiles.iter().find(|t| t.x == px && t.y == py).map(|t| t.size).unwrap_or(1);
            map_pt(px, py, sz)
        }).collect();

        Layout {
            tiles: new_tiles,
            width: nw,
            height: nh,
            phase_count: self.phase_count,
            ports: Ports {
                items: new_items,
                products: new_prods,
                node: new_node,
                powered: new_powered,
            },
        }
    }

    pub fn to_json(&self, elapsed_ms: Option<u64>) -> String {
        let mut s = String::with_capacity(self.tiles.len() * 64 + 512);
        s.push('{');
        s.push_str(&format!("\"width\":{},\"height\":{},\"phase\":{},\"phaseCount\":{},",
            self.width, self.height, self.phase_count > 0, self.phase_count));
        if let Some(ms) = elapsed_ms {
            s.push_str(&format!("\"ms\":{},", ms));
        }
        s.push_str("\"tiles\":[");
        for (i, t) in self.tiles.iter().enumerate() {
            if i > 0 { s.push(','); }
            s.push_str(&format!("{{\"block\":{},\"x\":{},\"y\":{},\"rot\":{},\"size\":{},\"config\":",
                json_escape(&t.block), t.x, t.y, t.rot, t.size));
            match &t.config {
                TileConfig::None => s.push_str("null"),
                TileConfig::Point(dx, dy) => s.push_str(&format!("{{\"point\":[{},{}]}}", dx, dy)),
                TileConfig::Links(links) => {
                    s.push_str("{\"links\":[");
                    for (li, &(dx, dy)) in links.iter().enumerate() {
                        if li > 0 { s.push(','); }
                        s.push_str(&format!("[{},{}]", dx, dy));
                    }
                    s.push_str("]}");
                }
            }
            s.push('}');
        }
        s.push_str("],\"ports\":{\"items\":{");
        for (i, (res, ps)) in self.ports.items.iter().enumerate() {
            if i > 0 { s.push(','); }
            s.push_str(&json_escape(res));
            s.push_str(":[");
            for (pi, p) in ps.iter().enumerate() {
                if pi > 0 { s.push(','); }
                s.push_str(&format!("{{\"at\":[{},{}],\"rate\":{},\"from\":{},\"block\":{}}}",
                    p.at.0, p.at.1, fmt_f64(p.rate), json_escape(&p.from), json_escape(&p.block)));
            }
            s.push(']');
        }
        s.push_str("},\"products\":{");
        for (i, (prod, p)) in self.ports.products.iter().enumerate() {
            if i > 0 { s.push(','); }
            s.push_str(&json_escape(prod));
            s.push(':');
            let o0 = &p.outlets[0];
            s.push_str(&format!("{{\"at\":[{},{}],\"mark\":[{},{}],\"side\":{},\"rate\":{},\"kind\":\"item\"",
                o0.at.0, o0.at.1, o0.mark.0, o0.mark.1, json_escape(&o0.side), fmt_f64(p.total_rate)));
            if p.at_least { s.push_str(",\"atLeast\":true"); }
            if p.outlets.len() > 1 {
                s.push_str(",\"outlets\":[");
                for (oi, o) in p.outlets.iter().enumerate() {
                    if oi > 0 { s.push(','); }
                    s.push_str(&format!("{{\"at\":[{},{}],\"mark\":[{},{}],\"side\":{},\"rate\":{},\"kind\":\"item\"{}}}",
                        o.at.0, o.at.1, o.mark.0, o.mark.1, json_escape(&o.side), fmt_f64(o.rate),
                        if o.at_least { ",\"atLeast\":true" } else { "" }));
                }
                s.push(']');
            }
            s.push('}');
        }
        s.push_str("},\"excess\":null,\"node\":");
        if let Some((nx, ny)) = self.ports.node {
            s.push_str(&format!("[{},{}]", nx, ny));
        } else {
            s.push_str("null");
        }
        s.push_str(",\"powered\":[");
        for (i, &(px, py)) in self.ports.powered.iter().enumerate() {
            if i > 0 { s.push(','); }
            s.push_str(&format!("[{},{}]", px, py));
        }
        s.push_str("],\"liquids\":{},\"byproducts\":[],\"seeds\":[]}}");
        s
    }
}
