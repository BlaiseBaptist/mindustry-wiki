//! Looks through every print in a box for n machines with random output (separator: size 2, disassembler: size 3).
//!
//!   random-search sorted|mixed SIZE N W H [--cap COST] [--keep K] [--bridges] [--gates] [--pipes P]
//!
//! It asks which way each item can go, not when: a print is kept if no item can ever get to a wrong outlet or to a
//! block that has no way on for it, every machine gets rid of whatever it draws, slag (and scrap) reaches every machine, and a tile
//! is left for a power node. That is necessary for every print made of the blocks below; the speeds are tested by `check` afterwards.
//! sorted: every outlet carries only the goal or never the goal. mixed: outlets carry anything but scrap.
use std::collections::BTreeMap;

const D: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
const G: u8 = 1;
const R: u8 = 2;
const S: u8 = 4;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum K {
    Unknown,
    Empty,
    Pipe,
    Conv(u8),
    Sort(u8),
    Inv(u8),
    /// A sorter with nothing set: always to the sides. (An inverted one goes straight on: a junction does that too, for less.)
    Side,
    Router,
    /// Only with --gates. An underflow gate can go the same ways.
    Over,
    Junction,
    /// Set to the goal or to scrap.
    Unload(u8),
    Link(u8, u8),
    End,
}
use K::*;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum P {
    Cond(u8),
    Hub,
    BLink(u8, u8),
    BEnd,
}

fn cost(k: K) -> u32 {
    match k {
        Unknown | Empty | Pipe => 0,
        Conv(_) => 1,
        Sort(_) | Inv(_) | Side => 4,
        Router | Junction => 3,
        Over => 6,
        Unload(_) => 55,
        Link(..) | End => 12,
    }
}
fn pipe_cost(p: P) -> u32 {
    match p {
        P::Cond(_) => 1,
        P::Hub => 6,
        _ => 12,
    }
}
fn instant(k: K) -> bool {
    matches!(k, Sort(_) | Inv(_) | Side | Over)
}

struct Box {
    w: i32,
    h: i32,
    size: i32,
    sorted: bool,
    bridges: bool,
    gates: bool,
    /// Machine at each cell or -1.
    on: Vec<i8>,
    spots: Vec<(i32, i32)>,
}
/// What has to be settled next: a tile, a tile that a bridge goes to, or whether an outlet stands before a face.
#[derive(Clone, Copy)]
enum Ask {
    Tile(usize),
    Bridge(usize),
    Face(usize, usize),
}
enum Out {
    Ask(Ask),
    Bad,
    Fine,
}

impl Box {
    fn at(&self, c: usize, d: usize, n: i32) -> Option<usize> {
        let (x, y) = (c as i32 % self.w + D[d].0 * n, c as i32 / self.w + D[d].1 * n);
        (x >= 0 && y >= 0 && x < self.w && y < self.h).then(|| (y * self.w + x) as usize)
    }
    fn faces(&self, c: usize) -> u8 {
        (0..4).filter(|&d| self.at(c, d, 1).is_none()).map(|d| 1 << d).sum()
    }
}

/// Follows items through a print with some tiles still open.
struct Trace<'a> {
    b: &'a Box,
    k: &'a [K],
    /// Faces with an outlet: 0 not settled, 1 closed, 2 open.
    open: &'a [[u8; 4]],
    /// What moves into a cell, by direction of travel; the fifth: over a bridge.
    into: Vec<[u8; 5]>,
    out: Vec<[u8; 4]>,
    todo: Vec<(usize, usize, u8)>,
    ask: Option<Ask>,
    bad: bool,
    inlet: Option<(usize, usize)>,
    fed: u32,
    /// Where each item goes on to; nothing: out, or into a machine.
    goes: Vec<((usize, usize, u8), Option<(usize, usize, u8)>)>,
}
impl Trace<'_> {
    /// The ways by which `item` moving in direction `d` can go on from instant block c, or whether a tile takes it.
    fn takes(&mut self, from: usize, d: usize, item: u8, chain: u8) -> bool {
        let b = self.b;
        let Some(c) = b.at(from, d, 1) else {
            if self.inlet == Some((from, d)) {
                return false;
            }
            if let Conv(r) = self.k[from] {
                return r as usize == d;
            }
            if self.open[from][d] == 0 {
                self.ask.get_or_insert(Ask::Face(from, d));
            }
            return self.open[from][d] == 2;
        };
        if b.on[c] >= 0 {
            return item == S;
        }
        match self.k[c] {
            Unknown => {
                self.ask.get_or_insert(Ask::Tile(c));
                false
            }
            Empty | Pipe | Unload(_) | End => false,
            Conv(r) => (r as usize + 2) % 4 != d,
            Router => true,
            Link(l, _) => (l as usize + 2) % 4 != d,
            Junction => self.takes(c, d, item, 0),
            k => {
                debug_assert!(instant(k));
                chain < 2 && !self.ways(c, d, item, chain + 1).is_empty()
            }
        }
    }
    fn ways(&mut self, c: usize, d: usize, item: u8, chain: u8) -> Vec<usize> {
        let (l, r) = ((d + 1) % 4, (d + 3) % 4);
        let list: &[usize] = match self.k[c] {
            Sort(i) => if i == item { &[d] } else { &[l, r] },
            Inv(i) => if i == item { &[l, r] } else { &[d] },
            Side => &[l, r],
            Over => &[d, l, r],
            _ => unreachable!(),
        };
        let list = list.to_vec();
        list.into_iter().filter(|&e| self.takes(c, e, item, chain)).collect()
    }
    fn send(&mut self, from: usize, d: usize, item: u8) {
        match self.b.at(from, d, 1) {
            None => {
                self.out[from][d] |= item;
                if self.out[from][d] & S != 0 || self.b.sorted && self.out[from][d] == G | R {
                    self.bad = true;
                }
            }
            Some(c) if self.b.on[c] >= 0 => self.fed |= 1 << self.b.on[c],
            Some(c) => self.push(c, d, item),
        }
    }
    fn push(&mut self, c: usize, d: usize, item: u8) {
        if self.into[c][d] & item == 0 {
            self.into[c][d] |= item;
            self.todo.push((c, d, item));
        }
    }
    fn run(&mut self) -> Out {
        let b = self.b;
        let machines = b.spots.len();
        let mut touched = vec![];
        for (m, &(x, y)) in b.spots.iter().enumerate() {
            for i in 0..b.size {
                for (d, u, v) in [(0, x + b.size - 1, y + i), (1, x + i, y + b.size - 1), (2, x, y + i), (3, x + i, y)] {
                    let c = (v * b.w + u) as usize;
                    if let Some(t) = b.at(c, d, 1) {
                        if b.on[t] < 0 {
                            touched.push((m, c, d, t));
                        }
                    }
                }
            }
        }
        if let Some((c, d)) = self.inlet {
            // The supply stands outside this face and moves in.
            let e = (d + 2) % 4;
            let ok = match self.k[c] {
                Unknown => return Out::Ask(Ask::Tile(c)),
                Conv(r) => r as usize != d,
                Router => true,
                Link(l, _) => l as usize != d,
                k if instant(k) => !self.ways(c, e, S, 1).is_empty(),
                Junction => self.takes(c, e, S, 0),
                _ => false,
            };
            if let Some(a) = self.ask {
                return Out::Ask(a);
            }
            if !ok {
                return Out::Bad;
            }
            self.push(c, e, S);
        }
        let mut rid = vec![0u8; machines];
        for &(m, c, d, t) in &touched {
            for item in [G, R] {
                if self.takes(c, d, item, 0) {
                    rid[m] |= item;
                    self.push(t, d, item);
                }
                if let Some(a) = self.ask {
                    return Out::Ask(a);
                }
            }
        }
        // Unloaders move the goal out, or scrap from one machine to the next.
        for &(m, _, _, t) in &touched {
            if let Unload(i) = self.k[t] {
                if i == S {
                    continue;
                }
                for e in 0..4 {
                    if self.takes(t, e, i, 0) {
                        rid[m] |= i;
                        self.send(t, e, i);
                    }
                    if let Some(a) = self.ask {
                        return Out::Ask(a);
                    }
                }
            }
        }
        if self.bad {
            return Out::Bad;
        }
        loop {
            while let Some((c, d, item)) = self.todo.pop() {
                let ways: Vec<usize> = match self.k[c] {
                    Conv(r) => if self.takes(c, r as usize, item, 0) { vec![r as usize] } else { vec![] },
                    Router => (0..4).filter(|&e| self.takes(c, e, item, 0)).collect(),
                    Junction => if self.takes(c, d, item, 0) { vec![d] } else { vec![] },
                    End => (0..4).filter(|&e| self.takes(c, e, item, 0)).collect(),
                    Link(l, n) => {
                        let t = b.at(c, l as usize, n as i32).unwrap();
                        match self.k[t] {
                            Unknown => return Out::Ask(Ask::Bridge(t)),
                            End => {}
                            Link(l2, _) if (l2 + 2) % 4 != l => {}
                            _ => return Out::Bad,
                        }
                        // The end gives nothing towards where the link comes from.
                        self.push(t, 4, item);
                        self.goes.push(((c, d, item), Some((t, 4, item))));
                        vec![9]
                    }
                    k if instant(k) => self.ways(c, d, item, if self.chained(c, d) { 2 } else { 1 }),
                    _ => return Out::Bad,
                };
                if let Some(a) = self.ask {
                    return Out::Ask(a);
                }
                if ways.is_empty() {
                    return Out::Bad;
                }
                for e in ways {
                    if e < 4 {
                        self.send(c, e, item);
                        self.goes.push(((c, d, item), b.at(c, e, 1).filter(|&t| b.on[t] < 0).map(|t| (t, e, item))));
                    }
                }
                // Scrap that waits must not hold up what the machines made.
                let all = if self.k[c] == Junction { self.into[c][d] } else { self.into[c].iter().fold(0, |a, x| a | x) };
                if !instant(self.k[c]) && all & S != 0 && all & (G | R) != 0 || self.bad {
                    return Out::Bad;
                }
            }
            let mut more = false;
            for &(m, _, _, t) in &touched {
                if self.k[t] == Unload(S) && self.fed >> m & 1 == 1 {
                    for &(m2, _, _, t2) in &touched {
                        if t2 == t && self.fed >> m2 & 1 == 0 {
                            self.fed |= 1 << m2;
                            more = true;
                        }
                    }
                }
            }
            if !more {
                break;
            }
        }
        if rid.iter().any(|&r| r != G | R) || self.inlet.is_some() && self.fed != (1 << machines) - 1 {
            return Out::Bad;
        }
        // No going round in circles without a way out.
        let mut ends: std::collections::HashSet<(usize, usize, u8)> = self.goes.iter().filter(|g| g.1.is_none()).map(|g| g.0).collect();
        loop {
            let more: Vec<_> = self.goes.iter().filter(|g| !ends.contains(&g.0) && g.1.is_some_and(|t| ends.contains(&t))).map(|g| g.0).collect();
            if more.is_empty() {
                break;
            }
            ends.extend(more);
        }
        if self.goes.iter().all(|g| ends.contains(&g.0)) { Out::Fine } else { Out::Bad }
    }
    fn chained(&self, c: usize, d: usize) -> bool {
        d < 4 && self.b.at(c, (d + 2) % 4, 1).is_some_and(|p| self.b.on[p] < 0 && instant(self.k[p]))
    }
}

struct Found {
    nodes: Vec<usize>,
    cost: u32,
    k: Vec<K>,
    p: Vec<(usize, P)>,
    source: (usize, usize),
    inlet: Option<(usize, usize)>,
    out: Vec<[u8; 4]>,
    spots: Vec<(i32, i32)>,
}
struct Search {
    cap: u32,
    keep: usize,
    found: BTreeMap<u32, Vec<Found>>,
    count: u64,
}

fn fits(b: &Box, c: usize, only_bridge: bool, scrap: bool) -> Vec<K> {
    let mut v = vec![];
    if !only_bridge {
        v.push(Empty);
        v.extend((0..4).map(Conv));
        if b.sorted {
            v.extend([Sort(G), Inv(G), Unload(G)]);
        }
        if scrap {
            v.extend([Sort(S), Inv(S)]);
        }
        v.extend([Side, Router, Junction]);
        if b.gates {
            v.push(Over);
        }
        if scrap && b.spots.len() > 1 {
            v.push(Unload(S));
        }
    }
    if b.bridges || only_bridge {
        for d in 0..4 {
            for n in 1..=4 {
                if b.at(c, d, n).is_some_and(|t| b.on[t] < 0) {
                    v.push(Link(d as u8, n as u8));
                }
            }
        }
    }
    if only_bridge {
        v.push(End);
    }
    v
}

#[allow(clippy::too_many_arguments)]
fn items(b: &Box, s: &mut Search, k: &mut Vec<K>, open: &mut Vec<[u8; 4]>, p: &[(usize, P)], source: (usize, usize), inlet: Option<(usize, usize)>, spent: u32) {
    s.count += 1;
    let mut t = Trace { b, k, open, into: vec![[0; 5]; k.len()], out: vec![[0; 4]; k.len()], todo: vec![], ask: None, bad: false, inlet, fed: 0, goes: vec![] };
    let r = t.run();
    let out = std::mem::take(&mut t.out);
    match r {
        Out::Bad => {}
        Out::Fine => {
            // An outlet that nothing comes to says nothing new.
            if (0..k.len()).any(|c| (0..4).any(|d| open[c][d] == 2 && out[c][d] == 0)) {
                return;
            }
            let free: Vec<usize> = (0..k.len()).filter(|&c| b.on[c] < 0 && matches!(k[c], Empty | Unknown)).collect();
            let Some(nodes) = powered(b, &free) else { return };
            let spent = spent + 8 * (nodes.len() as u32 - 1);
            if spent > s.cap {
                return;
            }
            let list = s.found.entry(spent).or_default();
            if list.len() < s.keep {
                list.push(Found { cost: spent, k: k.clone(), p: p.to_vec(), source, inlet, out, spots: b.spots.clone(), nodes });
            }
            if s.found.len() > 4 {
                let last = *s.found.keys().next_back().unwrap();
                s.found.remove(&last);
                s.cap = *s.found.keys().next_back().unwrap();
            }
        }
        Out::Ask(Ask::Face(c, d)) => {
            for state in [2, 1] {
                open[c][d] = state;
                items(b, s, k, open, p, source, inlet, spent);
            }
            open[c][d] = 0;
        }
        Out::Ask(Ask::Tile(c)) | Out::Ask(Ask::Bridge(c)) => {
            let bridge = matches!(r, Out::Ask(Ask::Bridge(_)));
            let left = (0..k.len()).filter(|&c| b.on[c] < 0 && matches!(k[c], Empty | Unknown)).count();
            for kind in fits(b, c, bridge, inlet.is_some()) {
                if kind != Empty && left < 2 || spent + cost(kind) > s.cap {
                    continue;
                }
                k[c] = kind;
                items(b, s, k, open, p, source, inlet, spent + cost(kind));
            }
            k[c] = Unknown;
        }
    }
}

/// Whether a node in tile c reaches a square of this side: its edge is less than 6 tiles from the node's center (OverlapsLaserRange).
fn laser(b: &Box, c: usize, x: i32, y: i32, size: i32) -> bool {
    let (cx, cy) = (2 * (c as i32 % b.w) + 1, 2 * (c as i32 / b.w) + 1);
    let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + size)).max(0);
    let (dx, dy) = (gap(cx, x), gap(cy, y));
    dx * dx + dy * dy < 144
}

/// One node or two linked ones, in free tiles, that reach all machines.
fn powered(b: &Box, free: &[usize]) -> Option<Vec<usize>> {
    let all = |ns: &[usize]| b.spots.iter().all(|&(x, y)| ns.iter().any(|&n| laser(b, n, x, y, b.size)));
    if let Some(&c) = free.iter().find(|&&c| all(&[c])) {
        return Some(vec![c]);
    }
    free.iter().flat_map(|&c| free.iter().map(move |&e| (c, e))).find(|&(c, e)| c < e && laser(b, c, e as i32 % b.w, e as i32 / b.w, 1) && all(&[c, e])).map(|(c, e)| vec![c, e])
}

/// Every set of pipes in which each is needed and slag reaches all machines from one source.
fn pipes(b: &Box, most: usize) -> Vec<(Vec<(usize, P)>, (usize, usize))> {
    let n = b.on.len();
    let mut all = vec![];
    let full = (1u32 << b.spots.len()) - 1;
    fn takes(b: &Box, ps: &[(usize, P)], c: usize, d: usize) -> Option<bool> {
        // None: no pipe there.
        let _ = b;
        ps.iter().find(|p| p.0 == c).map(|p| match p.1 {
            P::Cond(r) => (r as usize + 2) % 4 != d,
            P::Hub => true,
            P::BLink(l, _) => (l as usize + 2) % 4 != d,
            P::BEnd => false,
        })
    }
    // Follows the slag; the first place it could go to and that has no pipe yet is where to go on.
    fn grow(b: &Box, ps: &mut Vec<(usize, P)>, src: (usize, usize), most: usize, closed: &mut Vec<usize>, full: u32, all: &mut Vec<(Vec<(usize, P)>, (usize, usize))>) {
        let mut wet = vec![false; b.on.len()];
        let mut fed = 0u32;
        let mut todo = vec![src.0];
        wet[src.0] = true;
        let mut open = None;
        while let Some(c) = todo.pop() {
            let p = ps.iter().find(|p| p.0 == c).unwrap().1;
            let mut go = |t: Option<usize>, d: usize, span: bool, open: &mut Option<(usize, bool)>| -> bool {
                let Some(t) = t else { return false };
                if b.on[t] >= 0 {
                    fed |= 1 << b.on[t];
                    return true;
                }
                match takes(b, ps, t, d) {
                    None => {
                        if !closed.contains(&t) || span {
                            open.get_or_insert((t, span));
                        }
                        true
                    }
                    Some(ok) => {
                        let ok = ok || span && ps.iter().any(|p| p.0 == t && matches!(p.1, P::BEnd | P::BLink(..)));
                        if ok && !wet[t] {
                            wet[t] = true;
                            todo.push(t);
                        }
                        true
                    }
                }
            };
            match p {
                P::Cond(r) => {
                    if !go(b.at(c, r as usize, 1), r as usize, false, &mut open) {
                        return; // pours out
                    }
                }
                P::Hub | P::BEnd => {
                    // The end of a bridge gives nothing to the side the bridge comes from.
                    let from = |d: usize| ps.iter().any(|q| matches!(q.1, P::BLink(l, n) if b.at(q.0, l as usize, n as i32) == Some(c) && (l as usize + 2) % 4 == d));
                    for d in (0..4).filter(|&d| p != P::BEnd || !from(d)) {
                        go(b.at(c, d, 1), d, false, &mut open);
                    }
                }
                P::BLink(l, n) => {
                    go(b.at(c, l as usize, n as i32), l as usize, true, &mut open);
                }
            }
        }
        if fed == full && ps.iter().all(|p| wet[p.0]) && !open.is_some_and(|o| o.1) {
            all.push((ps.clone(), src));
            return;
        }
        let Some((t, span)) = open else { return };
        if ps.len() < most {
            let mut kinds: Vec<P> = vec![];
            if !span {
                kinds.extend((0..4).map(P::Cond));
                kinds.push(P::Hub);
            } else {
                kinds.push(P::BEnd);
            }
            if b.bridges || span {
                for d in 0..4 {
                    for n in 1..=4 {
                        if b.at(t, d, n).is_some_and(|u| b.on[u] < 0) {
                            kinds.push(P::BLink(d as u8, n as u8));
                        }
                    }
                }
            }
            for k in kinds {
                ps.push((t, k));
                grow(b, ps, src, most, closed, full, all);
                ps.pop();
            }
        }
        if !span {
            closed.push(t);
            grow(b, ps, src, most, closed, full, all);
            closed.pop();
        }
    }
    for c in (0..n).filter(|&c| b.on[c] < 0) {
        for d in (0..4).filter(|&d| b.faces(c) >> d & 1 == 1) {
            let mut kinds: Vec<P> = (0..4).filter(|&r| r != d).map(|r| P::Cond(r as u8)).collect();
            kinds.push(P::Hub);
            if b.bridges {
                for e in (0..4).filter(|&e| e != d) {
                    for n in 1..=4 {
                        if b.at(c, e, n).is_some_and(|u| b.on[u] < 0) {
                            kinds.push(P::BLink(e as u8, n as u8));
                        }
                    }
                }
            }
            for k in kinds {
                grow(b, &mut vec![(c, k)], (c, d), most, &mut vec![], full, &mut all);
            }
        }
    }
    // Only the tiles matter to the items: of each set of tiles the cheapest pipes.
    all.sort_by_key(|(p, _)| p.iter().map(|x| pipe_cost(x.1)).sum::<u32>());
    let mut seen = std::collections::HashSet::new();
    all.retain(|(p, _)| seen.insert(p.iter().map(|x| 1u64 << x.0).sum::<u64>()));
    all
}

fn place(w: i32, h: i32, size: i32, n: usize, from: i32, spots: &mut Vec<(i32, i32)>, all: &mut Vec<Vec<(i32, i32)>>) {
    if spots.len() == n {
        // One of each set of mirror images and turns.
        let mut me = spots.clone();
        me.sort();
        let t = |f: &dyn Fn(i32, i32) -> (i32, i32)| {
            let mut v: Vec<_> = spots.iter().map(|&(x, y)| f(x, y)).collect();
            v.sort();
            v
        };
        let (a, b) = (w - size, h - size);
        let mut others = vec![t(&|x, y| (a - x, y)), t(&|x, y| (x, b - y)), t(&|x, y| (a - x, b - y))];
        if w == h {
            others.extend([t(&|x, y| (y, x)), t(&|x, y| (a - y, x)), t(&|x, y| (y, a - x)), t(&|x, y| (a - y, a - x))]);
        }
        if others.iter().all(|o| me <= *o) {
            all.push(me);
        }
        return;
    }
    for i in from..w * h {
        let (x, y) = (i % w, i / w);
        if x + size <= w && y + size <= h && spots.iter().all(|&(u, v)| (x - u).abs() >= size || (y - v).abs() >= size) {
            spots.push((x, y));
            place(w, h, size, n, i + 1, spots, all);
            spots.pop();
        }
    }
}

const SIDE: [&str; 4] = ["east", "north", "west", "south"];

fn json(b: &Box, f: &Found, name: &str) -> String {
    let disassembler = b.size == 3;
    let n = b.spots.len() as f64;
    let xy = |c: usize| (c as i32 % b.w, c as i32 / b.w);
    let mut tiles: Vec<String> = f.spots.iter().map(|(x, y)| format!("{{\"block\":\"{}\",\"x\":{x},\"y\":{y},\"rot\":0}}", if disassembler { "disassembler" } else { "separator" })).collect();
    let goal = if disassembler { "thorium" } else { "copper" };
    let class = |c: u8| if c == G { goal } else { "scrap" };
    let mut free = vec![];
    for c in 0..f.k.len() {
        let (x, y) = xy(c);
        let t = |s: &str, r: u8, more: String| format!("{{\"block\":\"{s}\",\"x\":{x},\"y\":{y},\"rot\":{r}{more}}}");
        let none = String::new;
        match f.k[c] {
            Pipe => {}
            Unknown | Empty => if b.on[c] < 0 { free.push(c) },
            Conv(r) => tiles.push(t("titanium-conveyor", r, none())),
            Sort(i) => tiles.push(t("sorter", 0, format!(",\"item\":\"{}\"", class(i)))),
            Inv(i) => tiles.push(t("inverted-sorter", 0, format!(",\"item\":\"{}\"", class(i)))),
            Side => tiles.push(t("sorter", 0, none())),
            Router => tiles.push(t("router", 0, none())),
            Over => tiles.push(t("overflow-gate", 0, none())),
            Junction => tiles.push(t("junction", 0, none())),
            Unload(i) => tiles.push(t("unloader", 0, format!(",\"item\":\"{}\"", class(i)))),
            Link(d, n) => tiles.push(t("bridge-conveyor", d, format!(",\"to\":[{},{}]", x + D[d as usize].0 * n as i32, y + D[d as usize].1 * n as i32))),
            End => tiles.push(t("bridge-conveyor", 0, none())),
        }
    }
    for &(c, p) in &f.p {
        let (x, y) = xy(c);
        tiles.push(match p {
            P::Cond(r) => format!("{{\"block\":\"conduit\",\"x\":{x},\"y\":{y},\"rot\":{r}}}"),
            P::Hub => format!("{{\"block\":\"liquid-router\",\"x\":{x},\"y\":{y},\"rot\":0}}"),
            P::BLink(d, n) => format!("{{\"block\":\"bridge-conduit\",\"x\":{x},\"y\":{y},\"rot\":{d},\"to\":[{},{}]}}", x + D[d as usize].0 * n as i32, y + D[d as usize].1 * n as i32),
            P::BEnd => format!("{{\"block\":\"bridge-conduit\",\"x\":{x},\"y\":{y},\"rot\":0}}"),
        });
    }
    let _ = free;
    let (x, y) = xy(f.nodes[0]);
    let mut left: Vec<(i32, i32)> = f.spots.clone();
    for (k, &c) in f.nodes.iter().enumerate() {
        let (mine, rest): (Vec<_>, Vec<_>) = left.into_iter().partition(|&(x, y)| laser(b, c, x, y, b.size));
        left = rest;
        let mut links: Vec<String> = mine.iter().map(|(x, y)| format!("[{x},{y}]")).collect();
        if k + 1 < f.nodes.len() {
            let (x, y) = xy(f.nodes[k + 1]);
            links.push(format!("[{x},{y}]"));
        }
        let (x, y) = xy(c);
        tiles.push(format!("{{\"block\":\"power-node\",\"x\":{x},\"y\":{y},\"rot\":0,\"links\":[{}]}}", links.join(",")));
    }
    let mut inlets = vec![];
    let slag = if disassembler { 7.2 } else { 4.0 } * n;
    let (sx, sy) = xy(f.source.0);
    inlets.push(format!("{{\"item\":\"slag\",\"x\":{sx},\"y\":{sy},\"from\":\"{}\",\"rate\":{:.4}}}", SIDE[f.source.1], slag * 1.01));
    if let Some((c, d)) = f.inlet {
        let (x, y) = xy(c);
        inlets.push(format!("{{\"item\":\"scrap\",\"x\":{x},\"y\":{y},\"from\":\"{}\",\"rate\":{}}}", SIDE[d], 4.0 * n));
    }
    let mut outlets = vec![];
    for c in 0..f.out.len() {
        for d in 0..4 {
            if f.out[c][d] != 0 {
                let (x, y) = xy(c);
                outlets.push(format!("{{\"x\":{x},\"y\":{y},\"side\":\"{}\",\"carries\":\"{}\"}}", SIDE[d], ["", "goal", "rest", "all"][f.out[c][d] as usize]));
            }
        }
    }
    let machine = if disassembler { 370 } else { 55 };
    format!(
        "{{\"name\":\"{name}\",\"goal\":\"{goal}\",\"cost\":{},\"tiles\":[{}],\"inlets\":[{}],\"outlets\":[{}],\"nodes\":[[{x},{y}]],\"want\":{:.4}}}",
        f.cost + 8 + machine * f.spots.len() as u32, tiles.join(","), inlets.join(","), outlets.join(","),
        if disassembler { 4.0 } else { 12.0 / 7.0 } * n
    )
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let num = |i: usize| args[i].parse::<i32>().unwrap();
    let opt = |name: &str, or: usize| args.iter().position(|a| a == name).map_or(or, |i| args[i + 1].parse().unwrap());
    let (sorted, size, n, w, h) = (args[0] == "sorted", num(1), num(2) as usize, num(3), num(4));
    let gates = args.iter().any(|a| a == "--gates");
    let bridges = args.iter().any(|a| a == "--bridges");
    let mut all = vec![];
    place(w, h, size, n, 0, &mut vec![], &mut all);
    let free = (w * h) as usize - n * (size * size) as usize;
    let most = opt("--pipes", free.saturating_sub(2)).min(free.saturating_sub(2));
    let last_cap = opt("--cap", 100_000) as u32;
    // Cheap prints first: a cost that nothing meets is soon looked through.
    for cap in [12, 18, 26, 72, 90, 130, 100_000].into_iter().filter(|&c| c < last_cap).chain([last_cap]) {
    let next = std::sync::atomic::AtomicUsize::new(0);
    let shared = std::sync::Mutex::new((cap, BTreeMap::<u32, Vec<String>>::new(), 0u64));
    let keep = opt("--keep", 3);
    let places = all.len();
    std::thread::scope(|scope| {
        for _ in 0..4 {
            scope.spawn(|| loop {
                let i = next.fetch_add(1, std::sync::atomic::Ordering::SeqCst);
                let Some(spots) = all.get(i) else { break };
                let mut on = vec![-1i8; (w * h) as usize];
                for (m, &(x, y)) in spots.iter().enumerate() {
                    for u in 0..size {
                        for v in 0..size {
                            on[((y + v) * w + x + u) as usize] = m as i8;
                        }
                    }
                }
                let b = Box { w, h, size, sorted, bridges, gates, on, spots: spots.clone() };
                let mut sets = pipes(&b, most);
                sets.sort_by_key(|s| s.0.iter().map(|p| pipe_cost(p.1)).sum::<u32>());
                let mut s = Search { cap: shared.lock().unwrap().0, keep, found: BTreeMap::new(), count: 0 };
                for (p, source) in &sets {
                    let mut k = vec![Unknown; b.on.len()];
                    let mut open = vec![[0u8; 4]; k.len()];
                    let base = p.iter().map(|p| pipe_cost(p.1)).sum();
                    p.iter().for_each(|x| k[x.0] = Pipe);
                    s.cap = s.cap.min(shared.lock().unwrap().0);
                    if base > s.cap {
                        continue;
                    }
                    if size == 3 {
                        for c in (0..k.len()).filter(|&c| b.on[c] < 0 && k[c] == Unknown).collect::<Vec<_>>() {
                            for d in (0..4).filter(|&d| b.faces(c) >> d & 1 == 1) {
                                items(&b, &mut s, &mut k, &mut open, p, *source, Some((c, d)), base);
                            }
                        }
                    } else {
                        items(&b, &mut s, &mut k, &mut open, p, *source, None, base);
                    }
                }
                let mut g = shared.lock().unwrap();
                g.2 += s.count;
                for (c, list) in &s.found {
                    let l = g.1.entry(*c).or_default();
                    for f in list {
                        if l.len() < keep * 4 {
                            l.push(json(&b, f, &format!("{}-{}-n{n}-{w}x{h}-c{c}-{}", args[0], size, l.len())));
                        }
                    }
                }
                while g.1.len() > 4 {
                    let last = *g.1.keys().next_back().unwrap();
                    g.1.remove(&last);
                }
                if g.1.len() == 4 {
                    g.0 = g.0.min(*g.1.keys().next_back().unwrap());
                }
            });
        }
    });
    let g = shared.into_inner().unwrap();
    eprintln!("cap {cap}: {} {size} n={n} {w}x{h}: {places} placements, {} states, costs {:?}", args[0], g.2, g.1.iter().map(|(c, l)| (c + 8 + if size == 3 { 370 } else { 55 } * n as u32, l.len())).collect::<Vec<_>>());
    g.1.values().flatten().for_each(|j| println!("{j}"));
    if !g.1.is_empty() {
        break;
    }
    }
}
