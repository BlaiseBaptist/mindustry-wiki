//! What each block can do with an item in the long run, as a graph, and the reasons why a layout can't work.
//! Everything is stated for *sets* of blocks per cell and sets of uses per outward face: a reason that
//! holds for the sets holds for every layout picked from them. So one failure rules out many layouts.
use crate::lp::Lp;
use crate::tiling::{At, Tiling};

pub const D4: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
/// Items as in sim2: sand, coal, silicon.
pub const SAND: usize = 0;
pub const COAL: usize = 1;
pub const SI: usize = 2;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Type {
    /// Empty or a power node.
    Inert,
    /// Speed 0 plain, 1 titanium, 2 armored; the side it faces.
    Belt(u8, usize),
    Plast(usize),
    Junction,
    /// Unlinked end; true is phase.
    End(bool),
    /// Linked: phase?, target cell, direction.
    Link(bool, usize, usize),
    /// On the edge, linked to an end outside: phase?, direction. Only with `link_out`.
    LinkOut(bool, usize),
    /// inverted?, item (3: none)
    Sorter(bool, usize),
    Router,
    /// Quarter of a distributor: which one, and its lower left cell.
    Quarter(usize, usize),
    Gate(bool),
    /// item (3: none)
    Unloader(usize),
}
use Type::*;

/// Uses of an outward face. Push: an outside titanium conveyor faces it. Link: an outside bridge or phase
/// conveyor straight out from it links to the block.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Face {
    None,
    Out,
    Push(usize),
    Link(usize),
    LinkBoth,
    /// This item pushed, the other by link.
    PushLink(usize),
}
impl Face {
    pub const ALL: [Face; 9] = [Face::None, Face::Out, Face::Push(COAL), Face::Push(SAND), Face::Link(COAL), Face::Link(SAND), Face::LinkBoth, Face::PushLink(COAL), Face::PushLink(SAND)];
    pub fn push(self) -> Option<usize> {
        match self {
            Face::Push(i) | Face::PushLink(i) => Some(i),
            _ => None,
        }
    }
    pub fn link(self, item: usize) -> bool {
        match self {
            Face::Link(i) => i == item,
            Face::LinkBoth => true,
            Face::PushLink(i) => i != item,
            _ => false,
        }
    }
    pub fn brings(self, item: usize) -> bool {
        self.push() == Some(item) || self.link(item)
    }
}

// Where an item on its way from one block to the next comes from.
const OTH: usize = 0;
const BELT: usize = 1;
/// From a sorter or gate that had it from another kind, and from one that had it from a sorter or gate.
const I1: usize = 2;
const I2: usize = 3;
const STACK: usize = 4;
const SIB: usize = 5;
/// Not handed over, but there for an unloader to take.
const PULL: usize = 6;
const BRIDGE: usize = 7;
const PHASE: usize = 8;
const NC: usize = 9;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum To {
    Cell(usize, usize),
    Smelter(usize),
    Outside(usize),
}

pub struct Model {
    pub t: Tiling,
    /// Smelters in the box, and how many of them the request needs at full speed.
    pub k: usize,
    pub need: usize,
    pub types: Vec<Vec<Type>>,
    /// (cell, side)
    pub faces: Vec<(usize, usize)>,
    pub uses: Vec<Vec<Face>>,
    /// By crossing: where it leads.
    to: Vec<To>,
    /// By cell and side: the crossing that comes in there.
    /// By cell: states that lead into it, and out of it.
    ins: Vec<Vec<usize>>,
    outs: Vec<Vec<usize>>,
    /// By state: number in `ins`.
    local: Vec<usize>,
    /// By cell, local in, type * 3 + item: outs, and those of these that get their share of every item that
    /// comes by (a gate's last choice doesn't, and what a plastanium conveyor does depends on the one ahead).
    table: Vec<Vec<Vec<(u64, u64)>>>,
    /// By cell: where links into it may come from: cell, type, side.
    linked: Vec<Vec<(usize, usize, usize)>>,
    /// By cell and side: its outs there.
    beside: Vec<[u64; 4]>,
    /// By smelter: the crossings from it.
    from: Vec<Vec<usize>>,
    /// By face: the crossing in from outside.
    outer: Vec<usize>,
    /// Faces by cell.
    of: Vec<Vec<usize>>,
    /// Which link kinds may bring an item: bridge, phase; and whether pushing may.
    allowed: [[bool; 3]; 2],
    crossings: usize,
    /// By link crossing: the cell it starts at.
    origin: Vec<usize>,
    pub rules: Rules,
}

pub const ALL_RULES: Rules = Rules { leak: true, last: true, idle: true, useless: false, flow: true };
/// Which reasons beyond "can't get there at all" count.
#[derive(Clone, Copy, Debug)]
pub struct Rules {
    /// Coal and sand at full supply get out wherever an outlet is among a block's targets.
    pub leak: bool,
    /// The same for a gate's last choice behind fast flow. Not with more smelters than needed: what the needed
    /// ones leave may all go into the others.
    pub last: bool,
    /// Layouts with a block that nothing ever enters, or an outlet that no silicon gets to, are left to the layout
    /// without it.
    pub idle: bool,
    /// So are blocks that only hold what gets nowhere. Not always right: such a block can matter for the timing.
    pub useless: bool,
    /// Average flows must fit through.
    pub flow: bool,
}

/// A set of layouts: types per cell and uses per face, as bits.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub struct Sets {
    pub cells: Vec<u128>,
    pub faces: Vec<u16>,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Reason {
    /// Item can't get to the smelter.
    Starved(usize, usize),
    /// The smelter's silicon can't get out.
    Stuck(usize),
    /// The block in this cell can't carry anything that arrives.
    Idle(usize),
    /// The outlet can't get silicon.
    Dry(usize),
    /// The unloader in this cell takes coal or sand out of this smelter for good.
    Drain(usize, usize),
    /// Not enough gets through.
    Flow,
}

/// Where fast flow goes on fast, where it goes on slow, and where slow flow goes.
#[derive(Clone, Copy, Default)]
struct Ways {
    fast: u64,
    slowed: u64,
    slow: u64,
}

struct Reach {
    seen: Vec<bool>,
    list: Vec<usize>,
    smelters: u32,
    out: u32,
}

pub fn bits(mut m: u128) -> impl Iterator<Item = usize> {
    std::iter::from_fn(move || (m != 0).then(|| {
        let i = m.trailing_zeros() as usize;
        m &= m - 1;
        i
    }))
}

impl Model {
    /// `rates`: sand and coal a second. Above 11 only a phase link may bring it.
    pub fn new(t: Tiling, rates: [f64; 2], link_out: bool, mut rules: Rules) -> Model {
        let need = crate::trial::need(rates[1]);
        rules.last &= t.smelters.len() == need;
        let (n, k) = (t.cells.len(), t.smelters.len());
        let step = |c: usize, d: usize, m: i32| t.at(t.cells[c].0 + D4[d].0 * m, t.cells[c].1 + D4[d].1 * m);
        let (mut types, mut faces, mut of) = (vec![], vec![], vec![vec![]; n]);
        for c in 0..n {
            let mut v = vec![Inert, Junction, End(false), End(true), Router, Gate(false), Gate(true)];
            for d in 0..4 {
                (0..3).for_each(|s| v.push(Belt(s, d)));
                v.push(Plast(d));
                for m in 1..=12 {
                    if let At::Cell(e) = step(c, d, m) {
                        if m <= 4 { v.push(Link(false, e, d)); }
                        v.push(Link(true, e, d));
                    }
                }
                if step(c, d, 1) == At::Outside {
                    of[c].push(faces.len());
                    if link_out { v.extend([LinkOut(false, d), LinkOut(true, d)]) }
                    faces.push((c, d));
                }
            }
            for i in 0..4 {
                v.extend([Sorter(false, i), Sorter(true, i), Unloader(i)]);
            }
            for q in 0..4 {
                let (x, y) = (t.cells[c].0 - q % 2, t.cells[c].1 - q / 2);
                let four = [(0, 0), (1, 0), (0, 1), (1, 1)].map(|(a, b)| t.at(x + a, y + b));
                if let [At::Cell(a), At::Cell(_), At::Cell(_), At::Cell(_)] = four {
                    v.push(Quarter(q as usize, a));
                }
            }
            assert!(v.len() <= 128);
            types.push(v);
        }
        let allowed = [SAND, COAL].map(|i| [rates[i] <= 11.0, rates[i] <= 11.0, true]);
        let ok = |f: Face| [SAND, COAL].iter().all(|&i| f.push() != Some(i) || allowed[i][0]);
        let uses: Vec<Vec<Face>> = faces.iter().map(|_| Face::ALL.into_iter().filter(|&f| ok(f)).collect()).collect();
        // Crossings: out of each cell's sides, in from smelters and outside, along links.
        let mut to = vec![To::Outside(usize::MAX); 8 * n];
        let mut from = vec![vec![]; k];
        let mut outer = vec![0; faces.len()];
        let mut into = vec![[0; 4]; n];
        for c in 0..n {
            for d in 0..4 {
                let ext = 4 * n + 4 * c + d;
                into[c][d] = ext;
                to[ext] = To::Cell(c, d);
                match step(c, d, 1) {
                    At::Cell(e) => {
                        to[4 * c + d] = To::Cell(e, (d + 2) % 4);
                        into[c][d] = 4 * e + (d + 2) % 4;
                    }
                    At::Smelter(s) => {
                        to[4 * c + d] = To::Smelter(s);
                        from[s].push(ext);
                    }
                    At::Outside => {
                        let f = faces.iter().position(|&f| f == (c, d)).unwrap();
                        to[4 * c + d] = To::Outside(f);
                        outer[f] = ext;
                    }
                }
            }
        }
        let mut links = vec![];
        let mut along: Vec<Vec<(usize, usize)>> = vec![vec![]; n];
        for c in 0..n {
            for (i, ty) in types[c].iter().enumerate() {
                if let Link(p, e, d) = *ty {
                    let x = to.len();
                    to.push(To::Cell(e, (d + 2) % 4));
                    links.push((c, i, x, p));
                    along[e].push((x, (d + 2) % 4));
                }
            }
        }
        let crossings = to.len();
        let origin = links.iter().map(|l| l.0).collect();
        let kind = |p: bool| if p { PHASE } else { BRIDGE };
        let mut ins = vec![vec![]; n];
        let mut outs = vec![vec![]; n];
        let mut local = vec![usize::MAX; crossings * NC];
        let mut side = vec![vec![]; n];
        for c in 0..n {
            for d in 0..4 {
                for cl in 0..NC {
                    ins[c].push(into[c][d] * NC + cl);
                    side[c].push((d, cl));
                    if cl < BRIDGE {
                        outs[c].push((4 * c + d) * NC + cl);
                    }
                }
            }
            for &(x, d) in &along[c] {
                let p = links.iter().find(|l| l.2 == x).unwrap().3;
                ins[c].push(x * NC + kind(p));
                side[c].push((d, kind(p)));
            }
            links.iter().filter(|l| l.0 == c).for_each(|l| outs[c].push(l.2 * NC + kind(l.3)));
            assert!(outs[c].len() <= 64);
            ins[c].iter().enumerate().for_each(|(i, &s)| local[s] = i);
        }
        let mut table = vec![];
        for c in 0..n {
            let slot = |state: usize| 1u64 << outs[c].iter().position(|&s| s == state).unwrap();
            table.push((0..ins[c].len()).map(|l| {
                let (s, cl) = side[c][l];
                let mut row = vec![];
                for (ti, ty) in types[c].iter().enumerate() {
                    for item in 0..3 {
                        let mut m = 0u64;
                        let mut ahead_too = 0u64;
                        let mut send = |d: usize, cl: usize| {
                            m |= slot((4 * c + d) * NC + cl);
                            if d == (s + 2) % 4 { ahead_too |= slot((4 * c + d) * NC + cl) }
                        };
                        let pushed = cl <= I2;
                        let ahead = (s + 2) % 4;
                        match *ty {
                            Inert => {}
                            Belt(v, d) => {
                                if pushed && s != d && (v < 2 || cl == BELT || ahead == d) { send(d, BELT) }
                            }
                            Plast(d) => {
                                if pushed && s != d { send(d, STACK) }
                                if cl == STACK && s != d {
                                    send(d, STACK);
                                    for e in 0..4 {
                                        send(e, PULL);
                                        if e != (d + 2) % 4 { send(e, OTH) }
                                    }
                                }
                            }
                            Junction => if pushed { send(ahead, OTH) },
                            End(p) => if cl == kind(p) { (0..4).filter(|&d| d != s).for_each(|d| send(d, OTH)) },
                            Link(p, _, d) => if pushed && s != d || cl == kind(p) {
                                let x = links.iter().find(|l| l.0 == c && l.1 == ti).unwrap().2;
                                m |= slot(x * NC + kind(p));
                            },
                            LinkOut(p, d) => if pushed && s != d || cl == kind(p) { send(d, OTH) },
                            Sorter(_, _) | Gate(_) => if cl <= I1 {
                                let next = if cl == I1 { I2 } else { I1 };
                                let straight = match *ty {
                                    Sorter(inv, i) => (i == item) != inv,
                                    _ => true,
                                };
                                let turn = !straight || matches!(ty, Gate(_));
                                if straight { send(ahead, next) }
                                if turn { [(s + 1) % 4, (s + 3) % 4].iter().for_each(|&d| send(d, next)) }
                            },
                            Router => if pushed { (0..4).for_each(|d| send(d, OTH)) },
                            Quarter(q, _) => if pushed || cl == SIB {
                                let inner = [[0, 1], [2, 1], [0, 3], [2, 3]][q];
                                (0..4).for_each(|d| send(d, if inner.contains(&d) { SIB } else { OTH }));
                            },
                            Unloader(i) => if cl == PULL && (i == 3 || i == item) {
                                (0..4).filter(|&d| d != s).for_each(|d| send(d, OTH));
                            },
                        }
                        // A gate only turns to some sides when the others refuse. All other blocks hand out in turn.
                        let sure = match *ty {
                            Gate(false) => ahead_too,
                            Gate(true) => m & !ahead_too,
                            Plast(_) => 0,
                            _ => m,
                        };
                        row.push((m, sure));
                    }
                }
                row
            }).collect());
        }
        let linked = (0..n).map(|c| (0..n).flat_map(|e| types[e].iter().enumerate().filter_map(move |(i, t)| match *t {
            Link(_, to, d) if to == c => Some((e, i, (d + 2) % 4)),
            _ => None,
        }).collect::<Vec<_>>()).collect()).collect();
        let beside = (0..n).map(|c| [0, 1, 2, 3].map(|d| outs[c].iter().enumerate().filter(|(_, &s)| s / NC == 4 * c + d).map(|(i, _)| 1u64 << i).sum())).collect();
        Model { linked, beside, t, k, need, types, faces, uses, to, ins, outs, local, table, from, outer, of, allowed, crossings, origin, rules }
    }

    /// Whether full supply is more than all smelters take, so that fast flow is sure to back up.
    fn excess(&self, item: usize) -> bool {
        self.rules.last && item != SI && (if self.allowed[item][0] { 10.9 } else { 29.9 }) > [3.0, 1.5][item] * self.k as f64
    }

    /// Whether a bridge is enough to bring this item.
    pub fn link_ok(&self, item: usize) -> bool {
        self.allowed[item][1]
    }

    /// Each outward face's uses once "exactly one inlet per item" is applied.
    fn trimmed(&self, s: &Sets) -> Vec<u16> {
        let mut v = s.faces.clone();
        for item in [SAND, COAL] {
            let has = |f: usize, m: u16| bits(m as u128).all(|u| self.uses[f][u].brings(item));
            if let Some(f) = (0..v.len()).find(|&f| has(f, v[f])) {
                for g in (0..v.len()).filter(|&g| g != f) {
                    let m: u16 = bits(v[g] as u128).filter(|&u| !self.uses[g][u].brings(item)).map(|u| 1 << u).sum();
                    v[g] = m;
                }
            }
        }
        v
    }

    /// Outs of each cell that coal or sand can't take without getting out of the print in the end, whichever
    /// layout is picked: an outlet, or a sorter or gate that gives a doomed way its share of all that comes by. With
    /// `last` a gate's last choice counts too: ways that never refuse, as in the end they lead out.
    fn doomed(&self, s: &Sets, faces: &[u16], last: bool) -> Vec<[u64; 2]> {
        let n = self.types.len();
        let mut doom = vec![[0u64; 2]; n];
        if !self.rules.leak { return doom }
        for (f, &(c, d)) in self.faces.iter().enumerate() {
            if bits(faces[f] as u128).all(|u| self.uses[f][u] == Face::Out) {
                doom[c].iter_mut().for_each(|m| *m |= self.beside[c][d]);
            }
        }
        // Ends don't hand out on sides where a link comes in.
        let open: Vec<u64> = (0..n).map(|c| !self.linked[c].iter().filter(|l| s.cells[l.0] >> l.1 & 1 == 1).fold(0, |m, l| m | self.beside[c][l.2])).collect();
        loop {
            let mut more = false;
            for c in 0..n {
                if doom[c] == [0; 2] { continue }
                for (l, row) in self.table[c].iter().enumerate() {
                    let state = self.ins[c][l];
                    // Only what comes from another cell matters here.
                    let from = state / NC;
                    if from >= 4 * n && from < 8 * n { continue }
                    for item in [SAND, COAL] {
                        // Only on through blocks that hold nothing: what another item keeps full may never take this one.
                        let all = bits(s.cells[c]).all(|t| matches!(self.types[c][t], Sorter(..) | Gate(_))) && bits(s.cells[c]).all(|t| {
                            let (m, sure) = row[3 * t + item];
                            let sure = if last && matches!(self.types[c][t], Gate(_)) { m } else { sure } & if matches!(self.types[c][t], End(_)) { open[c] } else { !0 };
                            sure & doom[c][item] != 0
                        });
                        if all {
                            let e = if from < 4 * n { from / 4 } else { self.origin[from - 8 * n] };
                            // None: nothing ever leaves that way.
                            let Some(o) = self.outs[e].iter().position(|&x| x == state).map(|i| 1u64 << i) else { continue };
                            if doom[e][item] & o == 0 {
                                doom[e][item] |= o;
                                more = true;
                            }
                        }
                    }
                }
            }
            if !more { return doom }
        }
    }

    /// A cell whose unloader, whichever it is, takes coal or sand out of a smelter for good.
    fn drains(&self, s: &Sets, doom: &[[u64; 2]], c: usize, m: usize) -> bool {
        self.ins[c].iter().enumerate().any(|(l, &state)| {
            let from = state / NC;
            state % NC == PULL && self.from[m].contains(&from) && [SAND, COAL].iter().any(|&i| {
                bits(s.cells[c]).all(|t| self.table[c][l][3 * t + i].1 & doom[c][i] != 0)
            })
        })
    }

    /// By cell and local in: where an item may go. Coal and sand that come at full supply never go into a block
    /// that would also hand them to a doomed way: with supply above need they would get out. Slow flow neither, if
    /// that way has its turn anyway; but a gate may never need its last choice behind a block that
    /// can hold the flow back (a belt, link, junction, router, plastanium, or an end that brings both items):
    /// a plain belt filled from the side takes just 3 items a second. Such flow is "slow".
    fn ways(&self, s: &Sets, faces: &[u16], doom: &[[u64; 2]], escape: &[[u64; 2]], c: usize, item: usize) -> Vec<Ways> {
        let bad = if item == SI { 0 } else { doom[c][item] };
        let open = !self.linked[c].iter().filter(|l| s.cells[l.0] >> l.1 & 1 == 1).fold(0, |m, l| m | self.beside[c][l.2]);
        // An end that brings both holds neither back if both can always leave it.
        let both = [SAND, COAL].iter().any(|&i| escape[c][i] & open == 0) && self.of[c].iter().any(|&f| bits(faces[f] as u128).any(|u| matches!(self.uses[f][u], Face::LinkBoth | Face::PushLink(_))));
        self.table[c].iter().map(|row| {
            let mut w = Ways::default();
            for t in bits(s.cells[c]) {
                let (m, mut sure) = row[3 * t + item];
                let ty = self.types[c][t];
                if matches!(ty, End(_)) { sure &= open }
                if sure & bad != 0 { continue }
                w.slow |= m;
                // Fast flow also reaches a gate's last choice.
                if !matches!(ty, Gate(_)) || m & bad == 0 || !self.excess(item) {
                    let holds = match ty {
                        Sorter(..) | Gate(_) | Unloader(_) | Inert => false,
                        End(_) => both,
                        _ => true,
                    };
                    *(if holds { &mut w.slowed } else { &mut w.fast }) |= m;
                }
            }
            w
        }).collect()
    }

    fn sources(&self, faces: &[u16], item: usize) -> Vec<usize> {
        let mut v = vec![];
        for (f, &m) in faces.iter().enumerate() {
            for u in bits(m as u128).map(|u| self.uses[f][u]) {
                if u.push() == Some(item) { v.push(self.outer[f] * NC + BELT) }
                if u.link(item) {
                    if self.allowed[item][1] { v.push(self.outer[f] * NC + BRIDGE) }
                    v.push(self.outer[f] * NC + PHASE);
                }
            }
        }
        v
    }

    fn walk(&self, ways: &[Vec<Ways>], faces: &[u16], item: usize, start: Vec<usize>) -> Reach {
        let mut r = Reach { seen: vec![false; 2 * self.crossings * NC], list: vec![], smelters: 0, out: 0 };
        let mut todo = start;
        while let Some(s) = todo.pop() {
            if std::mem::replace(&mut r.seen[s], true) {
                continue;
            }
            r.list.push(s);
            let half = self.crossings * NC;
            let (slow, s) = (s >= half, s % half);
            match self.to[s / NC] {
                To::Cell(c, _) => {
                    let w = ways[c][self.local[s]];
                    if !slow { todo.extend(bits(w.fast as u128).map(|o| self.outs[c][o])) }
                    todo.extend(bits(if slow { w.slow } else { w.slowed } as u128).map(|o| half + self.outs[c][o]));
                }
                To::Smelter(m) if item != SI && s % NC != PULL && s % NC != STACK => {
                    if r.smelters >> m & 1 == 0 {
                        r.smelters |= 1 << m;
                        todo.extend(self.from[m].iter().map(|x| x * NC + PULL));
                    }
                }
                To::Outside(f) if item == SI && s % NC != PULL && s % NC != STACK => {
                    if bits(faces[f] as u128).any(|u| self.uses[f][u] == Face::Out) {
                        r.out |= 1 << f;
                    }
                }
                _ => {}
            }
        }
        r
    }

    fn silicon(&self, s: usize) -> Vec<usize> {
        self.from[s].iter().flat_map(|x| [x * NC + OTH, x * NC + PULL]).collect()
    }

    /// By local in of each cell, the ways that end somewhere useful.
    fn useful(&self, ways: &[Vec<Ways>], r: &Reach) -> Vec<Vec<u64>> {
        let half = self.crossings * NC;
        let mut good = vec![false; 2 * half];
        let ends = |s: usize| match self.to[s / NC] {
            To::Smelter(m) => r.smelters >> m & 1 == 1 && s % NC != PULL && s % NC != STACK,
            To::Outside(f) => f < 32 && r.out >> f & 1 == 1 && s % NC != PULL && s % NC != STACK,
            _ => false,
        };
        // The ways on from a state that end somewhere useful.
        let on = |good: &[bool], s: usize| -> u64 {
            let To::Cell(c, _) = self.to[s % half / NC] else { return 0 };
            let w = ways[c][self.local[s % half]];
            let pick = |m: u64, add: usize| bits(m as u128).filter(|&o| good[add + self.outs[c][o]]).map(|o| 1u64 << o).sum::<u64>();
            if s >= half { pick(w.slow, half) } else { pick(w.fast, 0) | pick(w.slowed, half) }
        };
        r.list.iter().filter(|&&s| ends(s % half)).for_each(|&s| good[s] = true);
        loop {
            let mut more = false;
            for &s in r.list.iter().rev() {
                if !good[s] && on(&good, s) != 0 {
                    good[s] = true;
                    more = true;
                }
            }
            if !more { break }
        }
        (0..self.ins.len()).map(|c| self.ins[c].iter().map(|&s| {
            (if r.seen[s] { on(&good, s) } else { 0 }) | (if r.seen[half + s] { on(&good, half + s) } else { 0 })
        }).collect()).collect()
    }

    fn table_of(&self, s: &Sets, faces: &[u16], doom: &[[u64; 2]], escape: &[[u64; 2]], item: usize) -> Vec<Vec<Ways>> {
        (0..self.types.len()).map(|c| self.ways(s, faces, doom, escape, c, item)).collect()
    }

    /// Why no layout of `s` works if the smelters in `alive` are the ones that never stop, or `None`. With `want`,
    /// only whether that reason holds. `Starved`, `Stuck` and `Drain` speak of one smelter that has to be alive;
    /// the other reasons hold whichever ones are.
    pub fn fails(&self, s: &Sets, want: Option<Reason>, alive: u32) -> Option<Reason> {
        let faces = self.trimmed(s);
        if want.is_some() && faces.iter().any(|&m| m == 0) {
            return want;
        }
        let any = |r: Reason| (want.is_none() || want == Some(r)) && match r {
            Reason::Idle(_) | Reason::Dry(_) => self.rules.idle,
            Reason::Flow => self.rules.flow,
            Reason::Drain(..) => self.rules.leak,
            _ => true,
        };
        let of_item = |i: usize| match want {
            None => true,
            Some(Reason::Starved(j, _)) => i == j,
            Some(Reason::Stuck(_) | Reason::Dry(_)) => i == SI,
            _ => true,
        };
        let doom = self.doomed(s, &faces, false);
        let escape = self.doomed(s, &faces, true);
        for c in 0..self.types.len() {
            for m in bits(alive as u128) {
                if any(Reason::Drain(c, m)) && self.drains(s, &doom, c, m) { return Some(Reason::Drain(c, m)) }
            }
        }
        if matches!(want, Some(Reason::Drain(..))) { return None }
        let mut good: Vec<Vec<Vec<u64>>> = vec![vec![]; 3];
        for i in [COAL, SAND] {
            if !of_item(i) { continue }
            let ways = self.table_of(s, &faces, &doom, &escape, i);
            let r = self.walk(&ways, &faces, i, self.sources(&faces, i));
            for m in bits((alive & !r.smelters) as u128) {
                if any(Reason::Starved(i, m)) { return Some(Reason::Starved(i, m)) }
            }
            if matches!(want, None | Some(Reason::Idle(_)) | Some(Reason::Flow)) {
                good[i] = self.useful(&ways, &r);
            }
        }
        if of_item(SI) {
            let ways = self.table_of(s, &faces, &doom, &escape, SI);
            for m in bits(alive as u128) {
                if any(Reason::Stuck(m)) && self.walk(&ways, &faces, SI, self.silicon(m)).out == 0 {
                    return Some(Reason::Stuck(m));
                }
            }
            if !matches!(want, Some(Reason::Stuck(_))) {
                let r = self.walk(&ways, &faces, SI, (0..self.k).flat_map(|m| self.silicon(m)).collect());
                for f in 0..faces.len() {
                    let only = bits(faces[f] as u128).all(|u| self.uses[f][u] == Face::Out);
                    if only && r.out >> f & 1 == 0 && any(Reason::Dry(f)) { return Some(Reason::Dry(f)) }
                }
                if !matches!(want, Some(Reason::Dry(_))) {
                    good[SI] = self.useful(&ways, &r);
                }
            }
        }
        // Cells that anything gets to, by whatever way.
        let mut busy = vec![self.rules.useless; self.types.len()];
        if !self.rules.useless && self.rules.idle && matches!(want, None | Some(Reason::Idle(_))) {
            let none = vec![[0u64; 2]; self.types.len()];
            for i in 0..3 {
                let ways = self.table_of(s, &faces, &none, &none, i);
                let start = if i == SI { (0..self.k).flat_map(|m| self.silicon(m)).collect() } else { self.sources(&faces, i) };
                for x in self.walk(&ways, &faces, i, start).list {
                    let x = x % (self.crossings * NC);
                    if let To::Cell(c, _) = self.to[x / NC] {
                        let w = ways[c][self.local[x]];
                        busy[c] |= x % NC != PULL || w.fast | w.slow | w.slowed != 0;
                    }
                }
            }
        }
        for c in 0..self.types.len() {
            if !self.rules.useless && busy[c] { continue }
            if s.cells[c] & 1 == 0 && any(Reason::Idle(c)) && good.iter().all(|g| !g.is_empty() && g[c].iter().all(|&m| m == 0)) {
                return Some(Reason::Idle(c));
            }
        }
        if any(Reason::Flow) && self.program(s, &good).infeasible() {
            return Some(Reason::Flow);
        }
        None
    }

    /// Why no layout of `s` works whichever smelters are the needed ones.
    pub fn excludes(&self, s: &Sets) -> Option<Reason> {
        let mut last = None;
        for alive in (0..=self.all()).filter(|a| a.count_ones() as usize == self.need) {
            last = Some(self.fails(s, None, alive)?);
            // These two don't depend on the choice.
            if matches!(last, Some(Reason::Idle(_) | Reason::Dry(_))) { break }
        }
        last
    }

    pub fn all(&self) -> u32 { (1 << self.k) - 1 }

    /// Most items a second through a block.
    fn cap(t: Type) -> f64 {
        match t {
            Inert => 0.0,
            Belt(0, _) => 5.3,
            Belt(..) => 12.1,
            Plast(_) => 40.0,
            Unloader(_) => 11.01,
            Link(false, ..) | LinkOut(false, _) => 15.1,
            Link(true, ..) | LinkOut(true, _) => 30.1,
            _ => f64::INFINITY,
        }
    }

    /// Average flows: in units of 1.5 items a second each smelter takes 1 coal and 2 sand and gives 1 silicon. Each may
    /// fall short of that by a share, all together by less than one more than are spare.
    fn program(&self, s: &Sets, good: &[Vec<Vec<u64>>]) -> Lp {
        let mut lp = Lp { n: 0, rows: vec![] };
        // Balance of a crossing and item, in minus out.
        let mut nodes: Vec<Vec<(usize, f64)>> = vec![vec![]; self.crossings * 3];
        let free = |x: usize, item: usize| self.outer.contains(&x) || item == SI && matches!(self.to[x], To::Outside(_));
        for c in 0..self.types.len() {
            let cap = bits(s.cells[c]).map(|t| Self::cap(self.types[c][t])).fold(0.0, f64::max) / 1.5;
            let mut through = vec![];
            let hub = bits(s.cells[c]).any(|t| self.types[c][t] == Router);
            for item in 0..3 {
                let mut pairs: Vec<(usize, usize)> = vec![];
                for (l, &m) in good[item][c].iter().enumerate() {
                    pairs.extend(bits(m as u128).map(|o| (self.ins[c][l] / NC, self.outs[c][o] / NC)));
                }
                pairs.sort();
                pairs.dedup();
                if hub {
                    let mut row = vec![];
                    let (mut i, mut o): (Vec<_>, Vec<_>) = (pairs.iter().map(|p| p.0).collect(), pairs.iter().map(|p| p.1).collect());
                    i.dedup();
                    o.sort();
                    o.dedup();
                    for x in i {
                        nodes[3 * x + item].push((lp.n, -1.0));
                        row.push((lp.n, 1.0));
                        through.push((lp.n, 1.0));
                        lp.n += 1;
                    }
                    for x in o {
                        nodes[3 * x + item].push((lp.n, 1.0));
                        row.push((lp.n, -1.0));
                        lp.n += 1;
                    }
                    if !row.is_empty() { lp.rows.push((row, 0.0, false)) }
                } else {
                    for (i, o) in pairs {
                        nodes[3 * i + item].push((lp.n, -1.0));
                        nodes[3 * o + item].push((lp.n, 1.0));
                        through.push((lp.n, 1.0));
                        lp.n += 1;
                    }
                }
            }
            if cap.is_finite() && !through.is_empty() { lp.rows.push((through, cap, true)) }
        }
        // Smelters.
        let short = lp.n;
        lp.n += self.k;
        (0..self.k).for_each(|m| lp.rows.push((vec![(short + m, 1.0)], 1.0, true)));
        lp.rows.push(((0..self.k).map(|m| (short + m, 1.0)).collect(), (self.k - self.need + 1) as f64, true));
        for m in 0..self.k {
            for item in 0..3 {
                let mut row = vec![];
                for x in 0..self.crossings {
                    let sign = if self.to[x] == To::Smelter(m) { 1.0 } else if self.from[m].contains(&x) { -1.0 } else { continue };
                    // What enters the crossing from a cell, or leaves it into one.
                    for &(j, v) in &nodes[3 * x + item] {
                        row.push((j, if item == SI { -sign * v.abs() } else { sign * v.abs() }));
                    }
                }
                let full = [2.0, 1.0, 1.0][item];
                row.push((short + m, full));
                lp.rows.push((row, full, false));
            }
        }
        for x in 0..self.crossings {
            let smelter = matches!(self.to[x], To::Smelter(_)) || self.from.iter().any(|f| f.contains(&x));
            for item in 0..3 {
                if !smelter && !free(x, item) && !nodes[3 * x + item].is_empty() {
                    lp.rows.push((std::mem::take(&mut nodes[3 * x + item]), 0.0, false));
                }
            }
        }
        lp
    }

    pub fn full(&self) -> Sets {
        Sets { cells: self.types.iter().map(|t| if t.len() == 128 { !0 } else { (1 << t.len()) - 1 }).collect(), faces: self.uses.iter().map(|u| (1 << u.len()) - 1).collect() }
    }

    /// Grows the sets around a layout that fails as far as the same reason holds.
    pub fn widen(&self, one: &Sets, why: Reason, order: &[usize]) -> Sets {
        let (full, mut s) = (self.full(), one.clone());
        let n = self.types.len();
        let mut kept = vec![];
        for &e in order {
            let old = s.clone();
            if e < n {
                s.cells[e] = full.cells[e];
                if let Reason::Idle(c) = why {
                    // An empty cell isn't idle.
                    if c == e { s.cells[e] &= !1 }
                }
            } else {
                s.faces[e - n] = full.faces[e - n];
            }
            if self.fails(&s, Some(why), self.all()).is_none() {
                s = old;
                kept.push(e);
            }
        }
        for e in kept {
            let size = if e < n { self.types[e].len() } else { self.uses[e - n].len() };
            for i in 0..size {
                let old = s.clone();
                if e < n {
                    if s.cells[e] >> i & 1 == 1 || i == 0 && matches!(why, Reason::Idle(c) if c == e) { continue }
                    s.cells[e] |= 1 << i;
                } else {
                    if s.faces[e - n] >> i & 1 == 1 { continue }
                    s.faces[e - n] |= 1 << i;
                }
                if self.fails(&s, Some(why), self.all()).is_none() {
                    s = old;
                }
            }
        }
        s
    }
}
