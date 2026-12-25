//! Shrink a finished Serpulo layout without changing what flows where.
//!
//! The layout is read as a flow graph. Machines, gates, routers, ports and every belt or bridge
//! that merges or splits are *elements*; the plain belt, bridge and conduit runs between them are
//! *nets*. One step removes a row or a column along a jagged seam (a minimum cut over touching
//! tiles), routes the nets that the seam tore, and places the power nodes again in the gaps.
//!
//! A step is kept only if the flow graph read back from the new tiles is exactly the old one: no
//! edge lost and none gained (a belt that starts to feed a neighbour, a machine that dumps into a
//! passing bridge). See [`Model::flows`].

mod power;
mod route;
mod seam;

use std::collections::{HashMap, HashSet};

use crate::consts::{DIRS, SIDES};
use crate::js;
use crate::types::{Config, Fed, Lay, Overdrive, Pt, Stage, Tile};

/// Item bits and liquid bits of [`Bits`] sets.
type Bits = u64;
type Pos = (i32, i32);

const NONE: usize = usize::MAX;
const LINK_SIDE: u8 = 14;
const ANY_SIDE: u8 = 15;

/// How a block takes and hands on items and liquids.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Cls {
    Belt,
    Armored,
    Bridge,
    Phase,
    Conduit,
    LBridge,
    /// Phase conduits: kept as they are, never laid by the router.
    LPhase,
    /// Sorters and overflow gates: what comes in on one side decides where it leaves.
    Gate,
    Junction,
    Router,
    LRouter,
    LJunction,
    Unloader,
    Store,
    Machine,
    Solid,
    /// Whatever stands outside an outlet: takes from any side.
    Sink,
    LSink,
}

impl Cls {
    fn of(block: &str) -> Option<Cls> {
        Some(match block {
            "conveyor" | "titanium-conveyor" => Cls::Belt,
            "armored-conveyor" => Cls::Armored,
            "bridge-conveyor" => Cls::Bridge,
            "phase-conveyor" => Cls::Phase,
            "conduit" | "pulse-conduit" => Cls::Conduit,
            "bridge-conduit" => Cls::LBridge,
            "phase-conduit" => Cls::LPhase,
            "sorter" | "inverted-sorter" | "overflow-gate" | "underflow-gate" => Cls::Gate,
            "junction" => Cls::Junction,
            "router" | "distributor" => Cls::Router,
            "liquid-router" | "liquid-container" | "liquid-tank" => Cls::LRouter,
            "liquid-junction" => Cls::LJunction,
            "unloader" => Cls::Unloader,
            "vault" | "container" => Cls::Store,
            "overdrive-dome" | "overdrive-projector" => Cls::Machine,
            "payload-conveyor" | "payload-router" => Cls::Solid,
            _ => return None,
        })
    }
    fn bridge(self) -> bool {
        matches!(self, Cls::Bridge | Cls::Phase | Cls::LBridge | Cls::LPhase)
    }
    fn wire(self) -> bool {
        self != Cls::LPhase && self.bridge() || matches!(self, Cls::Belt | Cls::Armored | Cls::Conduit)
    }
    fn liquid(self) -> bool {
        matches!(
            self,
            Cls::Conduit | Cls::LBridge | Cls::LPhase | Cls::LRouter | Cls::LJunction | Cls::LSink
        )
    }
    /// Which side something enters or leaves matters.
    fn sided(self) -> bool {
        matches!(self, Cls::Gate | Cls::Junction | Cls::LJunction)
    }
    fn range(self) -> i32 {
        if matches!(self, Cls::Phase | Cls::LPhase) {
            12
        } else {
            4
        }
    }
}

/// One placed thing, as far as flow is concerned.
#[derive(Clone, Copy, Debug)]
struct Part {
    cls: Cls,
    x: i32,
    y: i32,
    size: i32,
    rot: u8,
    /// Direction of the outgoing bridge link, or -1.
    link: i8,
    /// Directions incoming bridge links come from (bit mask).
    inc: u8,
    /// What a machine takes.
    acc: Bits,
    /// What it hands on.
    out: Bits,
}

impl Part {
    fn new(cls: Cls, x: i32, y: i32, size: i32, rot: u8) -> Part {
        Part {
            cls,
            x,
            y,
            size,
            rot,
            link: -1,
            inc: 0,
            acc: 0,
            out: 0,
        }
    }
}

fn opp(d: u8) -> u8 {
    (d + 2) % 4
}

/// The item and liquid halves of the resource bits.
#[derive(Clone, Copy)]
struct Masks {
    items: Bits,
    liquids: Bits,
}

/// Can `a` hand something to `b`, its neighbour in direction `d`? `typed` drops hand-overs to
/// machines that take nothing `a` carries.
fn can(a: &Part, b: &Part, d: u8, m: Masks, typed: bool) -> bool {
    if b.cls == Cls::Unloader {
        return a.cls == Cls::Store || a.cls == Cls::Machine && (a.out | a.acc) & m.items != 0;
    }
    let out = match a.cls {
        Cls::Belt | Cls::Armored | Cls::Conduit => a.rot == d,
        Cls::Bridge | Cls::Phase | Cls::LBridge | Cls::LPhase => a.link < 0 && a.inc >> d & 1 == 0,
        Cls::Gate | Cls::Junction | Cls::Router | Cls::LRouter | Cls::LJunction | Cls::Unloader => true,
        Cls::Machine => a.out != 0,
        Cls::Store | Cls::Solid | Cls::Sink | Cls::LSink => false,
    };
    if !out {
        return false;
    }
    let s = opp(d);
    let accepts = match b.cls {
        Cls::Belt | Cls::Conduit => b.rot != s,
        Cls::Armored => b.rot == d || b.rot != s && matches!(a.cls, Cls::Belt | Cls::Armored),
        Cls::Bridge | Cls::Phase | Cls::LBridge | Cls::LPhase => b.link >= 0 && b.link as u8 != s,
        Cls::Solid | Cls::Unloader => false,
        _ => true,
    };
    if !accepts {
        return false;
    }
    let medium = |c: Cls| if c.liquid() { m.liquids } else { m.items };
    match (a.cls == Cls::Machine, b.cls == Cls::Machine) {
        (true, true) => a.out & b.acc != 0,
        (true, false) => a.out & medium(b.cls) != 0,
        (false, true) => b.acc & medium(a.cls) & if typed { a.out } else { !0 } != 0,
        (false, false) => a.cls.liquid() == b.cls.liquid(),
    }
}

/// `(from, to, side)`: `side` is the flow direction where a gate or junction is involved.
type Edge = (u32, u32, u8);

/// Cells of the layout plus a one-cell margin; each holds `index + 1` of a part, or 0.
#[derive(Clone)]
struct Grid {
    w: i32,
    h: i32,
    cells: Vec<u32>,
}

impl Grid {
    fn new(w: i32, h: i32) -> Grid {
        Grid {
            w,
            h,
            cells: vec![0; ((w + 2) * (h + 2)) as usize],
        }
    }
    fn at(&self, x: i32, y: i32) -> usize {
        ((y + 1) * (self.w + 2) + x + 1) as usize
    }
    fn inside(&self, x: i32, y: i32) -> bool {
        x >= 0 && y >= 0 && x < self.w && y < self.h
    }
    fn get(&self, x: i32, y: i32) -> u32 {
        if x < -1 || y < -1 || x > self.w || y > self.h {
            0
        } else {
            self.cells[self.at(x, y)]
        }
    }
    /// Mark a footprint; false if a cell is taken or (unless `margin`) out of bounds.
    fn put(&mut self, p: &Part, v: u32, margin: bool) -> bool {
        let lo = js::lo(p.size);
        for y in p.y - lo..p.y - lo + p.size {
            for x in p.x - lo..p.x - lo + p.size {
                if !self.inside(x, y) && !(margin && x >= -1 && y >= -1 && x <= self.w && y <= self.h) {
                    return false;
                }
                let c = self.at(x, y);
                if self.cells[c] != 0 {
                    return false;
                }
                self.cells[c] = v;
            }
        }
        true
    }
}

/// The cells just outside a footprint: `(x, y, direction)`.
fn around(x: i32, y: i32, size: i32) -> impl Iterator<Item = (i32, i32, u8)> {
    let lo = js::lo(size);
    let (x0, y0) = (x - lo, y - lo);
    (0..size).flat_map(move |i| {
        [
            (x0 + size, y0 + i, 0),
            (x0 + i, y0 + size, 1),
            (x0 - 1, y0 + i, 2),
            (x0 + i, y0 - 1, 3),
        ]
    })
}

/// An element: a block that stays itself through every step.
#[derive(Clone)]
struct Elem {
    tile: Tile,
    part: Part,
    powered: bool,
    /// Units and payload conveyors hand over only when exactly lined up.
    payload: bool,
}

/// A run of plain transport between two elements (empty when they touch).
#[derive(Clone)]
struct Net {
    from: usize,
    to: usize,
    /// The run starts (ends) with a bridge link out of (into) the element itself.
    link_from: bool,
    link_to: bool,
    side_from: u8,
    side_to: u8,
    liquid: bool,
    /// 0 basic belt, 1 titanium belt or bridge, 2 phase only.
    cap: u8,
    carry: Bits,
    belt: &'static str,
    rate: Option<f64>,
    tag: Option<String>,
}

#[derive(Clone, Copy, Debug, PartialEq)]
struct Wire {
    x: i32,
    y: i32,
    cls: Cls,
    /// Where it hands on to (link direction for a linked bridge).
    rot: u8,
    link: bool,
}

#[derive(Clone, Debug)]
struct Node {
    x: i32,
    y: i32,
    large: bool,
    links: Vec<Pos>,
}

/// One arrangement of a [`Model`].
#[derive(Clone)]
struct Plan {
    w: i32,
    h: i32,
    at: Vec<Pos>,
    /// Quarter turns of each port block (and the side it faces).
    turn: Vec<u8>,
    runs: Vec<Vec<Wire>>,
    nodes: Vec<Node>,
}

/// The way in or out of a port, in the direction it faces.
struct Exit {
    owner: usize,
    dir: u8,
    /// Free cells to the edge of the layout, when nothing is in the way.
    inset: Option<i32>,
    /// Cells to keep free: steps away from the block, and sideways.
    cells: Vec<Pos>,
    /// From this step on, neighbours may already hand things into the lane: just keep it free.
    loose: i32,
    /// `Solid` for a unit exit.
    kind: Cls,
    out: Bits,
}

/// Unit exits need this many clear cells when they don't open onto the edge.
const CLEAR: i32 = 4;

/// The cell in front of side `dir` of a block, and how many cells lie between it and the edge.
fn front(x: i32, y: i32, size: i32, dir: u8, w: i32, h: i32) -> (i32, i32, i32) {
    let lo = js::lo(size);
    match dir {
        0 => (x - lo + size, y, w - (x - lo + size)),
        1 => (x, y - lo + size, h - (y - lo + size)),
        2 => (x - lo - 1, y, x - lo),
        _ => (x, y - lo - 1, y - lo),
    }
}

/// Everything about a layout that a step must preserve.
struct Model {
    elems: Vec<Elem>,
    nets: Vec<Net>,
    exits: Vec<Exit>,
    /// Edges to and from the outside cells.
    fixed: Vec<Edge>,
    /// Touching payload blocks.
    rigid: Vec<(usize, usize, i32, i32)>,
    /// (projector, target, greatest squared distance), doubled coordinates.
    boosts: Vec<(usize, usize, i32)>,
    masks: Masks,
    phase: bool,
    /// Generator layouts can't afford more powered links than they were sized for.
    max_phases: usize,
    has_nodes: bool,
}

struct Placed {
    parts: Vec<Part>,
    grid: Grid,
}

impl Model {
    /// Index of the first outside port, and of the first wire, in part numbering.
    fn port0(&self) -> u32 {
        self.elems.len() as u32
    }
    fn wire0(&self) -> u32 {
        (self.elems.len() + self.exits.len()) as u32
    }

    /// The element parts at their places, with the links their nets give them.
    fn elem_parts(&self, plan: &Plan) -> Vec<Part> {
        let mut parts: Vec<Part> = self
            .elems
            .iter()
            .zip(plan.at.iter().zip(&plan.turn))
            .map(|(e, (&(x, y), &t))| Part {
                x,
                y,
                rot: (e.part.rot + t) % 4,
                ..e.part
            })
            .collect();
        for (n, run) in self.nets.iter().zip(&plan.runs) {
            if n.link_from {
                let to = run.first().map_or(plan.at[n.to], |w| (w.x, w.y));
                parts[n.from].link = dir_to(plan.at[n.from], to).map_or(-1, |d| d as i8);
            }
            if n.link_to {
                let from = run.last().map_or(plan.at[n.from], |w| (w.x, w.y));
                if let Some(d) = dir_to(plan.at[n.to], from) {
                    parts[n.to].inc |= 1 << d;
                }
            }
        }
        parts
    }

    /// The cells exit `e` keeps free when its owner sits at `at`. `None` if the port would be
    /// further inside than it was.
    fn exit_cells(&self, e: &Exit, at: Pos, turn: u8, plan: &Plan) -> Option<Vec<Part>> {
        let dir = (e.dir + turn) % 4;
        let (cx, cy, inset) = front(at.0, at.1, self.elems[e.owner].part.size, dir, plan.w, plan.h);
        if inset < 0 || e.inset.is_some_and(|i| inset > i) {
            return None;
        }
        let [dx, dy] = DIRS[dir as usize];
        let mut cells = Vec::new();
        for &(i, s) in &e.cells {
            let (px, py) = (cx + dx * i + dy.abs() * s, cy + dy * i + dx.abs() * s);
            let inside = px >= 0 && py >= 0 && px < plan.w && py < plan.h;
            if !inside && (e.kind == Cls::Solid || i != inset) {
                continue;
            }
            let mut p = Part::new(if i < e.loose { e.kind } else { Cls::Solid }, px, py, 1, dir);
            p.out = e.out;
            if e.out != 0 {
                p.rot = opp(dir); // an inlet: flows in
            }
            cells.push(p);
        }
        Some(cells)
    }

    /// Outside cells of every exit, with the exit's number.
    fn outside(&self, plan: &Plan) -> Option<Vec<(usize, Part)>> {
        let mut cells = Vec::new();
        for (k, e) in self.exits.iter().enumerate() {
            cells.extend(
                self.exit_cells(e, plan.at[e.owner], plan.turn[e.owner], plan)?
                    .into_iter()
                    .map(|p| (k, p)),
            );
        }
        Some(cells)
    }

    /// Put elements and outside cells on a grid. `None` on overlap.
    fn place(&self, plan: &Plan) -> Option<Placed> {
        let mut grid = Grid::new(plan.w, plan.h);
        let mut parts = self.elem_parts(plan);
        for (i, p) in parts.iter().enumerate() {
            if !grid.put(p, i as u32 + 1, false) {
                return None;
            }
        }
        for (_, p) in self.outside(plan)? {
            if !grid.put(&p, parts.len() as u32 + 1, true) {
                return None;
            }
            parts.push(p);
        }
        Some(Placed { parts, grid })
    }

    /// The flow graph of an arrangement, sorted. Wires are numbered net by net from
    /// [`Model::wire0`]. `None` if tiles overlap.
    fn flows(&self, plan: &Plan) -> Option<Vec<Edge>> {
        let Placed { mut parts, mut grid } = self.place(plan)?;
        let mut ids: Vec<u32> = (0..self.port0()).collect();
        for (k, _) in self.outside(plan)? {
            ids.push(self.port0() + k as u32);
        }
        let mut id = self.wire0();
        let mut edges: Vec<Edge> = Vec::new();
        for (n, run) in self.nets.iter().zip(&plan.runs) {
            for (k, w) in run.iter().enumerate() {
                let p = self.wire_part(plan, n, run, k);
                if !grid.put(&p, parts.len() as u32 + 1, false) {
                    return None;
                }
                parts.push(p);
                ids.push(id + k as u32);
                if w.link {
                    let (to, tid, cls) = match run.get(k + 1) {
                        Some(t) => ((t.x, t.y), id + k as u32 + 1, t.cls),
                        None => (plan.at[n.to], n.to as u32, self.elems[n.to].part.cls),
                    };
                    if cls == w.cls && linkable((w.x, w.y), to, w.cls) {
                        edges.push((id + k as u32, tid, LINK_SIDE));
                    }
                }
            }
            if n.link_from {
                let (to, tid, cls) = match run.first() {
                    Some(t) => ((t.x, t.y), id, t.cls),
                    None => (plan.at[n.to], n.to as u32, self.elems[n.to].part.cls),
                };
                let c = self.elems[n.from].part.cls;
                if cls == c && linkable(plan.at[n.from], to, c) {
                    edges.push((n.from as u32, tid, LINK_SIDE));
                }
            }
            id += run.len() as u32;
        }
        touching(&parts, &ids, &grid, self.masks, true, &mut edges);
        edges.sort_unstable();
        edges.dedup();
        Some(edges)
    }

    fn wire_part(&self, plan: &Plan, n: &Net, run: &[Wire], k: usize) -> Part {
        let w = run[k];
        let mut p = Part::new(w.cls, w.x, w.y, 1, w.rot);
        p.out = n.carry;
        if w.link {
            p.link = w.rot as i8;
        }
        let prev = if k > 0 {
            run[k - 1].link.then(|| (run[k - 1].x, run[k - 1].y))
        } else {
            n.link_from.then(|| plan.at[n.from])
        };
        if let Some(d) = prev.and_then(|q| dir_to((w.x, w.y), q)) {
            p.inc = 1 << d;
        }
        p
    }

    /// The flow graph the arrangement must have.
    fn expected(&self, plan: &Plan) -> Vec<Edge> {
        let mut edges = self.fixed.clone();
        let mut id = self.wire0();
        for (n, run) in self.nets.iter().zip(&plan.runs) {
            let mut prev = n.from as u32;
            let mut linked = n.link_from;
            for (k, w) in run.iter().enumerate() {
                let side = if linked {
                    LINK_SIDE
                } else if k == 0 {
                    n.side_from
                } else {
                    ANY_SIDE
                };
                edges.push((prev, id + k as u32, side));
                prev = id + k as u32;
                linked = w.link;
            }
            let side = if linked {
                LINK_SIDE
            } else if run.is_empty() && n.side_to == ANY_SIDE {
                n.side_from
            } else {
                n.side_to
            };
            edges.push((prev, n.to as u32, side));
            id += run.len() as u32;
        }
        edges.sort_unstable();
        edges.dedup();
        edges
    }

    /// Payload hand-overs, projector range.
    fn aligned(&self, plan: &Plan) -> bool {
        self.rigid
            .iter()
            .all(|&(a, b, dx, dy)| plan.at[b].0 - plan.at[a].0 == dx && plan.at[b].1 - plan.at[a].1 == dy)
            && self
                .boosts
                .iter()
                .all(|&(a, b, max)| self.spread(&plan.at, a, b) <= max)
    }

    /// Squared centre distance in half tiles.
    fn spread(&self, at: &[Pos], a: usize, b: usize) -> i32 {
        let c = |i: usize| {
            let s = self.elems[i].part.size;
            let o = s - 1 - 2 * js::lo(s);
            (2 * at[i].0 + o, 2 * at[i].1 + o)
        };
        let (p, q) = (c(a), c(b));
        (p.0 - q.0).pow(2) + (p.1 - q.1).pow(2)
    }

    /// May this block turn? Only one-cell ports with a single way in or out.
    fn turns(&self, i: usize) -> bool {
        let e = &self.elems[i];
        e.part.size == 1
            && !e.part.cls.sided()
            && !matches!(e.part.cls, Cls::Machine | Cls::Solid | Cls::Unloader)
            && self.exits.iter().filter(|x| x.owner == i).count() == 1
    }

    fn payload_touch(&self, plan: &Plan, grid: &Grid) -> usize {
        let mut pairs = HashSet::new();
        for (i, e) in self.elems.iter().enumerate().filter(|(_, e)| e.payload) {
            for (x, y, _) in around(plan.at[i].0, plan.at[i].1, e.part.size) {
                let q = grid.get(x, y) as usize;
                if q > 0 && q <= self.elems.len() && self.elems[q - 1].payload {
                    pairs.insert((i.min(q - 1), i.max(q - 1)));
                }
            }
        }
        pairs.len()
    }

    fn valid(&self, plan: &Plan) -> bool {
        let phases = |ws: &Vec<Wire>| ws.iter().filter(|w| w.cls == Cls::Phase).count();
        let fixed = self.elems.iter().filter(|e| e.part.cls == Cls::Phase).count();
        fixed + plan.runs.iter().map(phases).sum::<usize>() <= self.max_phases
            && self.aligned(plan)
            && self
                .place(plan)
                .is_some_and(|p| self.payload_touch(plan, &p.grid) == self.rigid.len())
            && self.flows(plan).is_some_and(|f| f == self.expected(plan))
    }
}

/// Edges between touching parts.
fn touching(parts: &[Part], ids: &[u32], grid: &Grid, m: Masks, typed: bool, edges: &mut Vec<Edge>) {
    for (i, p) in parts.iter().enumerate() {
        if p.cls != Cls::Solid {
            for (x, y, d) in around(p.x, p.y, p.size) {
                let q = grid.get(x, y) as usize;
                if q == 0 || ids[q - 1] == ids[i] {
                    continue;
                }
                let b = &parts[q - 1];
                if can(p, b, d, m, typed) {
                    let side = if p.cls.sided() || b.cls.sided() { d } else { ANY_SIDE };
                    edges.push((ids[i], ids[q - 1], side));
                }
            }
        }
    }
}

/// Direction from `a` to `b` when they share a row or column.
fn dir_to(a: Pos, b: Pos) -> Option<u8> {
    match ((b.0 - a.0).signum(), (b.1 - a.1).signum()) {
        (1, 0) => Some(0),
        (0, 1) => Some(1),
        (-1, 0) => Some(2),
        (0, -1) => Some(3),
        _ => None,
    }
}

fn linkable(a: Pos, b: Pos, cls: Cls) -> bool {
    let (dx, dy) = ((a.0 - b.0).abs(), (a.1 - b.1).abs());
    (dx == 0) != (dy == 0) && dx + dy <= cls.range()
}

/// Resource bits by name.
#[derive(Default)]
struct Names {
    bits: HashMap<String, Bits>,
    items: Bits,
    liquids: Bits,
}

impl Names {
    fn bit(&mut self, name: &str, liquid: bool) -> Bits {
        let n = self.bits.len();
        let b = *self.bits.entry(name.to_string()).or_insert(1 << n.min(63));
        if liquid {
            self.liquids |= b;
        } else {
            self.items |= b;
        }
        b
    }
}

fn is_node(block: &str) -> bool {
    block == "power-node" || block == "power-node-large"
}

/// Read a layout. `None` when it holds something this pass doesn't understand.
fn read(lay: &Lay, fed: &Fed, overdrive: Option<&Overdrive>) -> Result<(Model, Plan), u32> {
    if lay.ports.erekir() || lay.tiles.is_empty() {
        return Err(line!());
    }
    // --- blocks ---
    let mut names = Names::default();
    let mut stages: Vec<&Stage> = Vec::new();
    for s in &fed.stages {
        stages.push(s);
        stages.extend(s.lane.iter().flatten());
    }
    // (takes, makes, unit, burns anything)
    let mut makes: HashMap<&str, (Bits, Bits, bool, bool)> = HashMap::new();
    for s in &stages {
        let e = makes.entry(s.block.as_str()).or_default();
        for (names_of, liquid, out) in [
            (&s.inputs, false, false),
            (&s.liquid_inputs, true, false),
            (&s.item_outputs, false, true),
            (&s.liquid_outputs, true, true),
        ] {
            for k in names_of.keys() {
                let b = names.bit(k, liquid);
                if out {
                    e.1 |= b;
                } else {
                    e.0 |= b;
                }
            }
        }
        e.2 |= s.unit;
        e.3 |= s.generation.is_some();
        if s.needs_erekir {
            return Err(line!());
        }
    }
    for (res, ports) in &lay.ports.items {
        if !ports.is_empty() {
            names.bit(res, false);
        }
    }
    for (res, ports) in &lay.ports.liquids {
        if !ports.is_empty() {
            names.bit(res, true);
        }
    }
    for t in &lay.tiles {
        if let Some(item) = t.item() {
            names.bit(item, false);
        }
    }
    for item in lay.ports.input_vaults.iter().flatten().flat_map(|v| v.items.keys()) {
        names.bit(item, false);
    }
    if names.bits.len() > 63 || names.items & names.liquids != 0 {
        return Err(line!());
    }
    let tiles: Vec<&Tile> = lay.tiles.iter().filter(|t| !is_node(&t.block)).collect();
    let mut parts: Vec<Part> = Vec::with_capacity(tiles.len());
    for t in &tiles {
        let stage = makes.get(t.block.as_str());
        let cls = if stage.is_some() {
            Cls::Machine
        } else {
            Cls::of(&t.block).ok_or(line!())?
        };
        let mut p = Part::new(cls, t.x, t.y, t.size, t.rot.rem_euclid(4) as u8);
        if let Some(&(acc, out, _, burns)) = stage {
            p.acc = acc | if burns { names.items } else { 0 };
            p.out = out;
        } else if cls == Cls::Machine {
            p.acc = names.items;
        } else if cls == Cls::Unloader {
            p.out = t.item().map_or(names.items, |i| names.bits[i]);
        }
        parts.push(p);
    }
    let masks = Masks {
        items: names.items,
        liquids: names.liquids,
    };
    let origin: HashMap<Pt, usize> = tiles.iter().enumerate().map(|(i, t)| ([t.x, t.y], i)).collect();
    let mut links: Vec<(usize, usize)> = Vec::new();
    for (i, t) in tiles.iter().enumerate() {
        let Some([dx, dy]) = t.point() else { continue };
        let Some(&j) = origin.get(&[t.x + dx, t.y + dy]) else {
            continue;
        };
        if parts[i].cls.bridge()
            && parts[i].cls == parts[j].cls
            && linkable((t.x, t.y), (tiles[j].x, tiles[j].y), parts[i].cls)
        {
            let d = dir_to((t.x, t.y), (tiles[j].x, tiles[j].y)).ok_or(line!())?;
            parts[i].link = d as i8;
            parts[j].inc |= 1 << opp(d);
            links.push((i, j));
        }
    }
    // --- ports ---
    let n = tiles.len();
    let mut pinned = vec![false; n];
    let mut exits: Vec<Exit> = Vec::new();
    let mut grid = Grid::new(lay.width, lay.height);
    for (i, p) in parts.iter().enumerate() {
        if !grid.put(p, i as u32 + 1, false) {
            return Err(line!());
        }
    }
    let side = |s: &str| SIDES.iter().position(|n| *n == s).map(|d| d as u8);
    let mut exit = |at: Pt, dir: u8, kind: Cls, out: Bits| -> Result<(), u32> {
        let &owner = origin.get(&at).ok_or(line!())?;
        pinned[owner] = true;
        let t = tiles[owner];
        let (cx, cy, inset) = front(t.x, t.y, t.size, dir, lay.width, lay.height);
        let [dx, dy] = DIRS[dir as usize];
        let free = |i: i32, s: i32| {
            let (x, y) = (cx + dx * i + dy.abs() * s, cy + dy * i + dx.abs() * s);
            grid.inside(x, y) && grid.get(x, y) == 0
        };
        let half = if kind == Cls::Solid { t.size / 2 } else { 0 };
        let clear = (0..inset).take_while(|&i| free(i, 0)).count() as i32;
        let mut cells: Vec<Pos> = Vec::new();
        if clear == inset {
            cells.extend((0..inset).flat_map(|i| (-half..=half).filter(move |&s| free(i, s)).map(move |s| (i, s))));
            if kind != Cls::Solid {
                cells.push((inset, 0));
            }
        } else if kind == Cls::Solid {
            cells.extend((0..CLEAR).flat_map(|i| (-half..=half).filter(move |&s| free(i, s)).map(move |s| (i, s))));
        } else if clear == 0 {
            return Err(line!());
        } else {
            cells.extend((0..clear.min(5)).map(|i| (i, 0)));
        }
        // The cell at the port must stay as it is. Further along, what touches the lane today says
        // nothing about the port, so don't count it as part of the flow graph.
        let loose = if kind == Cls::Solid {
            i32::MAX
        } else {
            cells
                .iter()
                .map(|&(i, _)| i)
                .find(|&i| {
                    let (x, y) = (cx + dx * i, cy + dy * i);
                    let mut lane = Part::new(kind, x, y, 1, if out != 0 { opp(dir) } else { dir });
                    lane.out = out;
                    i > 0
                        && around(x, y, 1).any(|(ax, ay, d)| {
                            let q = grid.get(ax, ay) as usize;
                            q > 0
                                && (can(&lane, &parts[q - 1], d, masks, false)
                                    || can(&parts[q - 1], &lane, opp(d), masks, false))
                        })
                })
                .unwrap_or(i32::MAX)
        };
        exits.push(Exit {
            loose,
            owner,
            dir,
            inset: (clear == inset).then_some(inset),
            cells,
            kind,
            out,
        });
        Ok(())
    };
    for (res, ports) in &lay.ports.items {
        for p in ports {
            exit(p.at, side(&p.from).ok_or(line!())?, Cls::Belt, names.bits[res])?;
        }
    }
    for (res, ports) in &lay.ports.liquids {
        for p in ports {
            exit(p.at, side(&p.from).ok_or(line!())?, Cls::Conduit, names.bits[res])?;
        }
    }
    for p in lay.ports.products.values().flat_map(|p| p.outlets_or_self()) {
        let kind = match p.kind.as_str() {
            "unit" => Cls::Solid,
            "liquid" => Cls::LSink,
            _ => Cls::Sink,
        };
        exit(p.at, side(&p.side).ok_or(line!())?, kind, 0)?;
    }
    let rot_at = |at: Pt| origin.get(&at).map(|&i| parts[i].rot);
    if let Some(at) = lay.ports.excess {
        let d = lay
            .ports
            .excess_side
            .as_deref()
            .and_then(side)
            .or_else(|| rot_at(at))
            .ok_or(line!())?;
        exit(at, d, Cls::Sink, 0)?;
    }
    if lay.ports.excesses.is_some() || lay.ports.power_feed.is_some() {
        return Err(line!());
    }
    for b in &lay.ports.byproducts {
        exit(
            b.at,
            rot_at(b.at).ok_or(line!())?,
            if b.liquid { Cls::LSink } else { Cls::Sink },
            0,
        )?;
    }
    let mut pin = |at: Pt| -> Result<usize, u32> {
        let &i = origin.get(&at).ok_or(line!())?;
        pinned[i] = true;
        Ok(i)
    };
    for s in &lay.ports.seeds {
        pin(s.at)?;
        pin(s.craft_at)?;
    }
    for v in lay.ports.input_vaults.iter().flatten() {
        pin(v.at)?;
    }
    let mut boosts = Vec::new();
    if let Some(od) = &lay.ports.overdrive {
        for &at in od.feeds.iter().flatten() {
            pin(at)?;
        }
        let range = overdrive.map_or(od.range, |o| o.range).min(od.range.max(0.0)) - 0.25;
        let limit = (4.0 * range * range).floor() as i32;
        let centre = |i: usize| {
            let s = tiles[i].size;
            let o = s - 1 - 2 * js::lo(s);
            (2 * tiles[i].x + o, 2 * tiles[i].y + o)
        };
        for &at in &od.targets {
            let t = pin(at)?;
            let mut best: Option<(i32, usize)> = None;
            for &b in &od.at {
                let b = pin(b)?;
                let (p, q) = (centre(b), centre(t));
                let d = (p.0 - q.0).pow(2) + (p.1 - q.1).pow(2);
                if best.is_none_or(|(e, _)| d < e) {
                    best = Some((d, b));
                }
            }
            let (d, b) = best.ok_or(line!())?;
            boosts.push((b, t, limit.max(d)));
        }
    }
    // Lanes of different ports may cross. Each keeps the cell at its port; further cells go to
    // whichever port comes first.
    let mut lanes: HashSet<Pos> = HashSet::new();
    for near in [true, false] {
        for e in &mut exits {
            let t = tiles[e.owner];
            let (cx, cy, inset) = front(t.x, t.y, t.size, e.dir, lay.width, lay.height);
            let [dx, dy] = DIRS[e.dir as usize];
            let before = e.cells.len();
            e.cells.retain(|&(i, s)| {
                (i == 0) != near || lanes.insert((cx + dx * i + dy.abs() * s, cy + dy * i + dx.abs() * s)) || i > inset
            });
            if e.cells.len() < before {
                e.inset = None;
            }
        }
    }
    // --- power ---
    let mut powered = vec![false; n];
    for &at in &lay.ports.powered {
        powered[*origin.get(&at).ok_or(line!())?] = true;
    }
    let mut nodes = Vec::new();
    for t in lay.tiles.iter().filter(|t| is_node(&t.block)) {
        for &[dx, dy] in t.links().into_iter().flatten() {
            if let Some(&i) = origin.get(&[t.x + dx, t.y + dy]) {
                powered[i] = true;
            }
        }
        nodes.push(Node {
            x: t.x,
            y: t.y,
            large: t.block == "power-node-large",
            links: t.links().into_iter().flatten().map(|&[x, y]| (x, y)).collect(),
        });
    }
    let has_nodes = !nodes.is_empty();
    if !has_nodes && powered.iter().any(|&p| p) {
        return Err(line!());
    }
    // --- the raw flow graph ---
    let whole = Model {
        elems: tiles
            .iter()
            .zip(&parts)
            .zip(&powered)
            .map(|((t, p), &powered)| Elem {
                tile: (*t).clone(),
                part: *p,
                powered,
                payload: p.cls == Cls::Solid || makes.get(t.block.as_str()).is_some_and(|m| m.2),
            })
            .collect(),
        nets: vec![],
        exits,
        fixed: vec![],
        rigid: vec![],
        boosts,
        masks,
        phase: lay.phase,
        max_phases: usize::MAX,
        has_nodes,
    };
    let mut plan = Plan {
        w: lay.width,
        h: lay.height,
        at: tiles.iter().map(|t| (t.x, t.y)).collect(),
        turn: vec![0; n],
        runs: vec![],
        nodes,
    };
    let outside = whole.outside(&plan).ok_or(line!())?;
    let mut all = parts.clone();
    let mut ids: Vec<u32> = (0..n as u32).collect();
    for (k, p) in outside {
        if !grid.put(&p, all.len() as u32 + 1, true) {
            return Err(line!());
        }
        all.push(p);
        ids.push((n + k) as u32);
    }
    let of: Vec<Vec<usize>> = {
        let mut v = vec![Vec::new(); n + whole.exits.len()];
        for (i, &id) in ids.iter().enumerate() {
            v[id as usize].push(i);
        }
        v
    };
    let link_edges: Vec<Edge> = links.iter().map(|&(a, b)| (a as u32, b as u32, LINK_SIDE)).collect();
    // What each piece of transport may carry.
    let mut loose = link_edges.clone();
    touching(&all, &ids, &grid, masks, false, &mut loose);
    loop {
        let mut changed = false;
        for &(a, b, _) in &loose {
            let (a, b) = (of[a as usize][0], b as usize);
            if matches!(all[of[b][0]].cls, Cls::Machine | Cls::Unloader) {
                continue;
            }
            let medium = if all[of[b][0]].cls.liquid() {
                masks.liquids
            } else {
                masks.items
            };
            let from = all[a].out;
            let add = from & medium;
            for &i in &of[b] {
                if all[i].out | add != all[i].out {
                    all[i].out |= add;
                    changed = true;
                }
            }
        }
        if !changed {
            break;
        }
    }
    // Nothing seems to reach it: assume it may carry anything.
    for p in &mut all {
        if p.out == 0 && p.cls != Cls::Machine {
            p.out = if p.cls.liquid() { masks.liquids } else { masks.items };
        }
    }
    let mut edges = link_edges;
    touching(&all, &ids, &grid, masks, true, &mut edges);
    edges.sort_unstable();
    edges.dedup();
    // --- elements and nets ---
    let mut ins: Vec<Vec<Edge>> = vec![Vec::new(); n + whole.exits.len()];
    let mut outs: Vec<Vec<Edge>> = vec![Vec::new(); n + whole.exits.len()];
    for &e in &edges {
        outs[e.0 as usize].push(e);
        ins[e.1 as usize].push(e);
    }
    let wire: Vec<bool> = (0..n)
        .map(|i| {
            all[i].cls.wire()
                && !pinned[i]
                && ins[i].len() == 1
                && outs[i].len() == 1
                && ins[i][0].0 != outs[i][0].1
                && (ins[i][0].0 as usize) < n
                && (outs[i][0].1 as usize) < n
        })
        .collect();
    let mut index = vec![NONE; n];
    let mut elems = Vec::new();
    let mut at = Vec::new();
    for i in 0..n {
        if !wire[i] {
            index[i] = elems.len();
            let mut e = whole.elems[i].clone();
            e.part.out = all[i].out;
            e.part.link = -1;
            e.part.inc = 0;
            elems.push(e);
            at.push(plan.at[i]);
        }
    }
    let mut nets = Vec::new();
    let mut runs = Vec::new();
    let mut fixed = Vec::new();
    let mut used = 0;
    let port0 = elems.len() as u32;
    let new_id = |i: u32| {
        if (i as usize) < n {
            index[i as usize] as u32
        } else {
            i - n as u32 + port0
        }
    };
    let cap = |i: usize| match tiles[i].block.as_str() {
        "conveyor" => 0,
        "phase-conveyor" => 2,
        _ if all[i].cls.wire() => 1,
        _ => 3,
    };
    for &(a, b, s) in &edges {
        if a as usize >= n || b as usize >= n {
            fixed.push((new_id(a), new_id(b), s));
            continue;
        }
        if wire[a as usize] {
            continue;
        }
        let mut run = Vec::new();
        let mut chain = Vec::new();
        let (mut cur, mut side, mut linked) = (b as usize, s, s == LINK_SIDE);
        while wire[cur] {
            let e = outs[cur][0];
            let link = e.2 == LINK_SIDE;
            let rot = if all[cur].link >= 0 {
                all[cur].link as u8
            } else {
                // Whichever side the next part is on.
                let next = &all[e.1 as usize];
                around(all[cur].x, all[cur].y, 1)
                    .find_map(|(x, y, d)| {
                        let q = grid.get(x, y) as usize;
                        (q > 0 && q - 1 == e.1 as usize && can(&all[cur], next, d, masks, true)).then_some(d)
                    })
                    .ok_or(line!())?
            };
            run.push(Wire {
                x: all[cur].x,
                y: all[cur].y,
                cls: all[cur].cls,
                rot,
                link,
            });
            chain.push(cur);
            (cur, side, linked) = (e.1 as usize, e.2, link);
            if chain.len() > n {
                return Err(line!());
            }
        }
        used += chain.len();
        let least = chain
            .iter()
            .chain([&(a as usize), &cur])
            .map(|&i| cap(i))
            .min()
            .unwrap_or(3);
        // Between two machines or gates: whatever carries most.
        let least = if least > 2 {
            if lay.phase {
                2
            } else {
                1
            }
        } else {
            least
        };
        let rated = chain
            .iter()
            .chain([&(a as usize), &cur])
            .filter_map(|&i| tiles[i].rate)
            .fold(None, |m: Option<f64>, r| Some(m.map_or(r, |m| m.max(r))));
        let liquid = all[a as usize].cls.liquid()
            || all[b as usize].cls.liquid()
            || all[a as usize].cls == Cls::Machine
                && all[b as usize].cls == Cls::Machine
                && all[a as usize].out & all[b as usize].acc & masks.items == 0;
        nets.push(Net {
            from: index[a as usize],
            to: index[cur],
            link_from: s == LINK_SIDE,
            link_to: linked,
            side_from: if s == LINK_SIDE { ANY_SIDE } else { s },
            side_to: if linked { ANY_SIDE } else { side },
            liquid,
            cap: least,
            carry: all[a as usize].out & if liquid { masks.liquids } else { masks.items },
            belt: if liquid {
                "pulse-conduit"
            } else if least == 0 {
                "conveyor"
            } else {
                "titanium-conveyor"
            },
            rate: rated,
            tag: chain.iter().find_map(|&i| tiles[i].item_tag.clone()),
        });
        runs.push(run);
    }
    if used != wire.iter().filter(|&&w| w).count() {
        return Err(line!()); // a loop of plain belts
    }
    fixed.sort_unstable();
    let map = |i: usize| (index[i] != NONE).then(|| index[i]);
    let mut exits = whole.exits;
    for e in &mut exits {
        e.owner = map(e.owner).ok_or(line!())?;
    }
    let boosts = whole
        .boosts
        .iter()
        .map(|&(a, b, d)| Some((map(a)?, map(b)?, d)))
        .collect::<Option<Vec<_>>>()
        .ok_or(line!())?;
    let mut rigid = Vec::new();
    for i in 0..n {
        if !whole.elems[i].payload {
            continue;
        }
        let mut seen = HashSet::new();
        for (x, y, _) in around(all[i].x, all[i].y, all[i].size) {
            let q = grid.get(x, y) as usize;
            if q > 0 && q - 1 > i && q <= n && whole.elems[q - 1].payload && seen.insert(q) {
                let (p, q) = (plan.at[i], plan.at[q - 1]);
                rigid.push((index[i], index[origin[&[q.0, q.1]]], q.0 - p.0, q.1 - p.1));
            }
        }
    }
    plan.turn = vec![0; at.len()];
    plan.at = at;
    plan.runs = runs;
    Ok((
        Model {
            elems,
            nets,
            exits,
            fixed,
            rigid,
            boosts,
            masks,
            phase: lay.phase,
            max_phases: if fed.stages.iter().any(|s| s.generation.is_some()) {
                lay.tiles.iter().filter(|t| t.block == "phase-conveyor").count()
            } else {
                usize::MAX
            },
            has_nodes,
        },
        plan,
    ))
}

/// Write an arrangement back as a layout.
fn write(lay: &Lay, model: &Model, plan: &Plan) -> Option<Lay> {
    let mut out = lay.clone();
    out.width = plan.w;
    out.height = plan.h;
    if out.area.is_some() {
        out.area = Some(plan.w * plan.h);
    }
    let moved: HashMap<Pt, (Pos, u8)> = model
        .elems
        .iter()
        .zip(&plan.at)
        .zip(&plan.turn)
        .map(|((e, &p), &t)| ([e.tile.x, e.tile.y], (p, t)))
        .collect();
    let to = |p: Pt| moved.get(&p).map(|&((x, y), _)| [x, y]);
    // A side's name after its port turned.
    let faces = |at: Pt, side: &str| -> String {
        let t = moved.get(&at).map_or(0, |m| m.1) as usize;
        let d = SIDES.iter().position(|n| *n == side);
        d.map_or(side, |d| SIDES[(d + t) % 4]).to_string()
    };
    out.tiles.clear();
    for ((e, &(x, y)), &turn) in model.elems.iter().zip(&plan.at).zip(&plan.turn) {
        let mut t = e.tile.clone();
        (t.x, t.y) = (x, y);
        if turn > 0 {
            t.rot = (t.rot + turn as i32) % 4;
        }
        if let Some(c) = &mut t.config {
            c.point = None;
            if *c == Config::default() {
                t.config = None;
            }
        }
        out.tiles.push(t);
    }
    let point = |a: Pos, b: Pos| Config {
        point: Some([b.0 - a.0, b.1 - a.1]),
        ..Default::default()
    };
    for (n, run) in model.nets.iter().zip(&plan.runs) {
        let next = |k: usize| run.get(k).map_or(plan.at[n.to], |w| (w.x, w.y));
        if n.link_from {
            out.tiles[n.from].config = Some(point(plan.at[n.from], next(0)));
        }
        for (k, w) in run.iter().enumerate() {
            let block = match w.cls {
                Cls::Bridge => "bridge-conveyor",
                Cls::Phase => "phase-conveyor",
                Cls::LBridge => "bridge-conduit",
                Cls::Armored => "armored-conveyor",
                _ => n.belt,
            };
            let mut t = Tile::new(block, w.x, w.y, w.rot as i32, 1);
            t.rate = n.rate;
            t.item_tag = n.tag.clone();
            if w.link {
                t.config = Some(point((w.x, w.y), next(k + 1)));
            }
            out.tiles.push(t);
        }
    }
    let ports = &mut out.ports;
    ports.powered = model
        .elems
        .iter()
        .zip(&plan.at)
        .filter(|(e, _)| e.powered)
        .map(|(_, &(x, y))| [x, y])
        .chain(
            plan.runs
                .iter()
                .flatten()
                .filter(|w| w.cls == Cls::Phase)
                .map(|w| [w.x, w.y]),
        )
        .collect();
    for p in ports
        .items
        .values_mut()
        .flatten()
        .chain(ports.liquids.values_mut().flatten())
    {
        p.from = faces(p.at, &p.from);
        p.at = to(p.at)?;
    }
    for p in ports.products.values_mut() {
        for q in p.outlets.iter_mut().flatten() {
            let at = to(q.at)?;
            q.side = faces(q.at, &q.side);
            q.mark = [q.mark[0] + at[0] - q.at[0], q.mark[1] + at[1] - q.at[1]];
            q.at = at;
        }
        let at = to(p.at)?;
        p.side = faces(p.at, &p.side);
        p.mark = [p.mark[0] + at[0] - p.at[0], p.mark[1] + at[1] - p.at[1]];
        p.at = at;
    }
    if let Some(p) = ports.excess {
        ports.excess_side = ports.excess_side.as_deref().map(|s| faces(p, s));
        ports.excess = Some(to(p)?);
    }
    for b in &mut ports.byproducts {
        b.at = to(b.at)?;
    }
    for s in &mut ports.seeds {
        s.at = to(s.at)?;
        s.craft_at = to(s.craft_at)?;
    }
    for v in ports.input_vaults.iter_mut().flatten() {
        v.at = to(v.at)?;
    }
    if let Some(od) = &mut ports.overdrive {
        for p in od
            .at
            .iter_mut()
            .chain(od.feeds.iter_mut().flatten())
            .chain(&mut od.targets)
        {
            *p = to(*p)?;
        }
    }
    for n in &plan.nodes {
        let (block, size) = if n.large {
            ("power-node-large", 2)
        } else {
            ("power-node", 1)
        };
        let mut t = Tile::new(block, n.x, n.y, 0, size);
        t.config = Some(Config {
            links: Some(n.links.iter().map(|&(x, y)| [x, y]).collect()),
            ..Default::default()
        });
        out.tiles.push(t);
    }
    out.ports.node = grid_node(&out, &plan.nodes);
    out.phase = out.tiles.iter().any(|t| t.block == "phase-conveyor");
    Some(out)
}

/// The node to mark for the outside grid. Whoever connects it puts a source or node on the nearest
/// free tile, so that tile must not be where a finished unit leaves.
fn grid_node(lay: &Lay, nodes: &[Node]) -> Option<Pt> {
    let mut taken: HashSet<Pos> = HashSet::new();
    for t in &lay.tiles {
        let lo = js::lo(t.size);
        taken.extend((0..t.size * t.size).map(|i| (t.x - lo + i % t.size, t.y - lo + i / t.size)));
    }
    let mut exits: HashSet<Pos> = HashSet::new();
    for p in lay.ports.products.values().flat_map(|p| p.outlets_or_self()) {
        let size = lay.tiles.iter().find(|t| [t.x, t.y] == p.at).map_or(1, |t| t.size);
        if let Some(d) = SIDES.iter().position(|n| *n == p.side).filter(|_| p.kind == "unit") {
            let (x, y, _) = front(p.at[0], p.at[1], size, d as u8, lay.width, lay.height);
            let [dx, dy] = DIRS[d];
            for i in 0..=size {
                exits.extend((-size..=size).map(|s| (x + dx * i + dy.abs() * s, y + dy * i + dx.abs() * s)));
            }
        }
    }
    let clear = |n: &&Node| {
        let near = (1..6).find_map(|r| {
            (0..(2 * r + 1) * (2 * r + 1))
                .map(|i| (n.x - r + i / (2 * r + 1), n.y - r + i % (2 * r + 1)))
                .find(|c| !taken.contains(c))
        });
        n.links.len() < if n.large { 15 } else { 10 } && near.is_none_or(|c| !exits.contains(&c))
    };
    nodes.iter().find(clear).or(nodes.first()).map(|n| [n.x, n.y])
}

/// A smaller layout with the same flow graph, or `None` if no step works. `effort` bounds the
/// work (roughly, cells visited while routing).
pub fn shrink(lay: &Lay, fed: &Fed, overdrive: Option<&Overdrive>, effort: u64) -> Option<Lay> {
    let (model, mut plan) = read(lay, fed, overdrive).ok()?;
    if !model.valid(&plan) {
        return None;
    }
    // Boosted machines on a routed, mixed bus drain their buffers in moments, and long bridge runs
    // are part of that buffer: in the simulator these starve when squeezed hard.
    let routed = model.elems.iter().any(|e| e.part.cls == Cls::Router);
    let effort = if routed && fed.stages.iter().any(|s| s.boost > 1.0) {
        effort.min(200_000)
    } else {
        effort
    };
    let before = plan.w * plan.h;
    seam::reduce(&model, &mut plan, effort);
    if plan.w * plan.h >= before {
        return None;
    }
    write(lay, &model, &plan)
}

/// Why a layout can't be read (for the corpus tool).
pub fn diagnose(lay: &Lay, fed: &Fed, overdrive: Option<&Overdrive>) -> String {
    let (model, plan) = match read(lay, fed, overdrive) {
        Ok(r) => r,
        Err(l) => return format!("unreadable at line {l}"),
    };
    if !model.aligned(&plan) {
        return "misaligned".into();
    }
    match model.flows(&plan) {
        None => "overlap".into(),
        Some(f) => {
            let e = model.expected(&plan);
            if f == e {
                format!("ok elems={} nets={}", model.elems.len(), model.nets.len())
            } else {
                let miss: Vec<_> = e.iter().filter(|x| !f.contains(x)).take(4).collect();
                let extra: Vec<_> = f.iter().filter(|x| !e.contains(x)).take(4).collect();
                format!("missing {miss:?} extra {extra:?}")
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::{Port, ProductPort};

    fn press_line() -> (Lay, Fed) {
        let mut press = Stage {
            block: "graphite-press".into(),
            size: 2,
            count: 1.0,
            ..Default::default()
        };
        press.inputs.insert("coal".into(), 1.33);
        press.item_outputs.insert("graphite".into(), 0.66);
        let fed = Fed {
            stages: vec![press],
            ..Default::default()
        };
        let mut lay = Lay {
            width: 9,
            height: 4,
            ..Default::default()
        };
        lay.tiles.extend((0..5).map(|x| Tile::new("conveyor", x, 1, 0, 1)));
        lay.tiles.push(Tile::new("graphite-press", 5, 1, 0, 2));
        lay.tiles.extend((7..9).map(|x| Tile::new("conveyor", x, 2, 0, 1)));
        lay.ports.items.insert(
            "coal".into(),
            vec![Port {
                at: [0, 1],
                rate: 1.33,
                from: "west".into(),
                block: "conveyor".into(),
            }],
        );
        lay.ports.products.insert(
            "graphite".into(),
            ProductPort {
                at: [8, 2],
                mark: [8, 2],
                side: "east".into(),
                kind: "item".into(),
                rate: 0.66,
                ..Default::default()
            },
        );
        (lay, fed)
    }

    #[test]
    fn slack_belts_and_empty_rows_go() {
        let (lay, fed) = press_line();
        let small = shrink(&lay, &fed, None, 100_000).unwrap();
        // Press, inlet and outlet: both ports end up on one side of the press.
        assert_eq!(small.width * small.height, 6);
        // Labels follow their belts, and each still faces the way its belt runs.
        let belt = |at: Pt| small.tiles.iter().find(|t| [t.x, t.y] == at).unwrap();
        let inlet = &small.ports.items["coal"][0];
        assert_eq!(SIDES[(belt(inlet.at).rot as usize + 2) % 4], inlet.from);
        let out = &small.ports.products["graphite"];
        assert_eq!(out.at, out.mark);
        assert_eq!(SIDES[belt(out.at).rot as usize], out.side);
        // The result reads back as the same graph.
        assert!(diagnose(&small, &fed, None).starts_with("ok"));
    }

    #[test]
    fn a_gained_feed_is_noticed() {
        let (lay, fed) = press_line();
        let (model, plan) = read(&lay, &fed, None).unwrap();
        assert!(model.valid(&plan));
        // Turn the last plain belt down: the press loses its coal.
        let mut torn = plan.clone();
        torn.runs[0].last_mut().unwrap().rot = 3;
        assert!(!model.valid(&torn));
        // An inlet belt sliding beside the press's far side would collect graphite.
        let mut beside = plan;
        beside.at[0] = (4, 2);
        assert!(!model.valid(&beside));
    }

    #[test]
    fn the_marked_node_keeps_unit_exits_clear() {
        let mut lay = Lay {
            width: 7,
            height: 3,
            ..Default::default()
        };
        lay.tiles.push(Tile::new("ground-factory", 1, 1, 3, 3));
        lay.tiles.push(Tile::new("ground-factory", 5, 1, 1, 3));
        lay.tiles.extend((0..3).map(|y| Tile::new("power-node", 3, y, 0, 1)));
        let exit = ProductPort {
            at: [1, 1],
            mark: [1, 0],
            side: "south".into(),
            kind: "unit".into(),
            ..Default::default()
        };
        lay.ports.products.insert("nova".into(), exit);
        let node = |y| Node {
            x: 3,
            y,
            large: false,
            links: vec![],
        };
        // Beside the lower node the nearest free tile is in front of the factory.
        assert_eq!(grid_node(&lay, &[node(0), node(2)]), Some([3, 2]));
        assert_eq!(grid_node(&lay, &[node(0)]), Some([3, 0]));
    }

    #[test]
    fn unknown_blocks_are_left_alone() {
        let (mut lay, fed) = press_line();
        lay.tiles.push(Tile::new("mass-driver", 7, 0, 0, 1));
        assert!(shrink(&lay, &fed, None, 100_000).is_none());
    }
}
