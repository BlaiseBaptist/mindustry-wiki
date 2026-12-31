//! One net: the tiles that bring one item or liquid to all machines, or take it from all of them to the outside.
use sim2::{Block, D4};
use std::collections::HashSet;

/// Sides and directions: 0 east, 1 north, 2 west, 3 south.
#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash, PartialOrd, Ord)]
pub enum K {
    Belt(u8, bool),
    Router,
    Unloader,
    /// Where it leads to, if anywhere.
    Bridge(Option<u8>),
    Phase(Option<u8>),
    Pipe(u8),
    Hub,
    PipeBridge(Option<u8>),
    PhasePipe(Option<u8>),
    Cross,
}
impl K {
    pub fn block(self) -> Block {
        match self {
            K::Belt(_, false) => Block::Conveyor,
            K::Belt(_, true) => Block::Titanium,
            K::Router => Block::Router,
            K::Unloader => Block::Unloader,
            K::Bridge(_) => Block::Bridge,
            K::Phase(_) => Block::Phase,
            K::Pipe(_) => Block::Conduit,
            K::Hub => Block::LiquidRouter,
            K::PipeBridge(_) => Block::BridgeConduit,
            K::PhasePipe(_) => Block::PhaseConduit,
            K::Cross => Block::LiquidJunction,
        }
    }
    pub fn rot(self) -> usize {
        match self {
            K::Belt(r, _) | K::Pipe(r) => r as usize,
            _ => 0,
        }
    }
    pub fn to(self) -> Option<usize> {
        match self {
            K::Bridge(t) | K::Phase(t) | K::PipeBridge(t) | K::PhasePipe(t) => t.map(|t| t as usize),
            _ => None,
        }
    }
    /// Takes from outside its cell `c` what comes in direction `d`, `span`: over a link.
    fn lets_in(self, g: &Grid, c: usize, d: usize, span: bool) -> bool {
        match self {
            K::Belt(r, _) | K::Pipe(r) => !span && d != (r as usize + 2) % 4,
            K::Router | K::Hub | K::Cross => !span,
            K::Unloader => false,
            K::Bridge(t) | K::Phase(t) | K::PipeBridge(t) | K::PhasePipe(t) => span || t.is_some_and(|t| d != (g.way(c, t as usize) + 2) % 4),
        }
    }
}

pub struct Grid {
    pub w: i32,
    pub h: i32,
    pub at: Vec<(i32, i32)>,
    /// The machine on each cell, or 255.
    who: Vec<u8>,
    /// Around each machine: a cell, and the direction to it.
    pub rim: Vec<Vec<(usize, usize)>>,
    /// The machines that touch each cell, and the fewest cells that touch all of a set of machines.
    near: Vec<u8>,
    cover: Vec<u8>,
}
impl Grid {
    pub fn new(w: i32, h: i32, s: i32, at: &[(i32, i32)]) -> Grid {
        let mut who = vec![255; (w * h) as usize];
        for (m, &(x, y)) in at.iter().enumerate() {
            for a in 0..s { for b in 0..s { who[((y + b) * w + x + a) as usize] = m as u8; } }
        }
        let mut g = Grid { w, h, at: at.to_vec(), who, rim: vec![], near: vec![0; (w * h) as usize], cover: vec![0] };
        g.rim = (0..at.len()).map(|m| (0..(w * h) as usize).filter(|&c| g.who[c] == m as u8).flat_map(|c| (0..4).map(move |d| (c, d)))
            .filter_map(|(c, d)| g.next(c, d).filter(|&e| g.who[e] != m as u8).map(|e| (e, d))).collect()).collect();
        for (m, r) in g.rim.iter().enumerate() {
            for &(e, _) in r { if g.who[e] == 255 { g.near[e] |= 1 << m; } }
        }
        for set in 1..1usize << at.len() {
            let n = g.near.iter().filter(|&&c| c as usize & set != 0).map(|&c| g.cover[set & !(c as usize)]).min().unwrap_or(99);
            g.cover.push(n.saturating_add(1));
        }
        g
    }
    pub fn free_mask(&self) -> u64 {
        self.who.iter().enumerate().filter(|x| *x.1 == 255).map(|x| 1 << x.0).sum()
    }
    /// The fewest cells that touch all machines.
    pub fn least(&self) -> usize {
        *self.cover.last().unwrap() as usize
    }
    fn touched(&self, blocks: &[(usize, K)]) -> usize {
        blocks.iter().fold(0, |a, b| a | self.near[b.0] as usize)
    }
    fn step(&self, c: usize, d: usize, n: i32) -> Option<usize> {
        let (x, y) = (c as i32 % self.w + D4[d].0 * n, c as i32 / self.w + D4[d].1 * n);
        (x >= 0 && y >= 0 && x < self.w && y < self.h).then(|| (y * self.w + x) as usize)
    }
    fn next(&self, c: usize, d: usize) -> Option<usize> {
        self.step(c, d, 1)
    }
    fn way(&self, a: usize, b: usize) -> usize {
        let w = self.w as usize;
        if a / w == b / w { if b > a { 0 } else { 2 } } else if b > a { 1 } else { 3 }
    }
}

#[derive(Clone, Debug)]
pub struct Net {
    pub blocks: Vec<(usize, K)>,
    pub mask: u64,
    /// Its liquid junctions, which another net may cross.
    pub crossings: u64,
    pub cost: u32,
    /// Where it comes in or leaves: cell and side.
    pub ports: Vec<(usize, usize)>,
    pub liquid: bool,
    pub inward: bool,
}

#[derive(Clone, Copy)]
struct Task {
    cell: Option<usize>,
    dir: usize,
    from: i16,
    must: bool,
    span: bool,
    /// An unloader that takes from the machine.
    pull: bool,
}

#[derive(Clone)]
struct St {
    blocks: Vec<(usize, K)>,
    from: Vec<i16>,
    mask: u64,
    served: Vec<i16>,
    todo: Vec<Task>,
    ports: Vec<(usize, usize)>,
}

struct Go<'a> {
    g: &'a Grid,
    liquid: bool,
    rate: f64,
    most: usize,
    limit: usize,
    cross: bool,
    phase: bool,
    /// Phase conveyors and conduits too where a bridge would do or doesn't reach.
    far: bool,
    seen: HashSet<Vec<(usize, K)>>,
    out: Vec<Net>,
}

/// Bridges reach 4 tiles.
const SPAN: i32 = 4;

pub fn nets(g: &Grid, liquid: bool, inward: bool, rate: f64, most: usize, limit: usize, cross: bool) -> Vec<Net> {
    let phase = !liquid && rate * g.at.len() as f64 > 11.0;
    let mut go = Go { g, liquid, rate, most, limit, cross: cross && liquid, phase, far: std::env::var("FAR").is_ok(), seen: HashSet::new(), out: vec![] };
    let st = St { blocks: vec![], from: vec![], mask: 0, served: vec![-1; g.at.len()], todo: vec![], ports: vec![] };
    if inward {
        for c in 0..(g.w * g.h) as usize {
            for side in 0..4 {
                if g.who[c] != 255 || g.next(c, side).is_some() {
                    continue;
                }
                let d = (side + 2) % 4;
                let mut kinds = go.kinds(&st, c, d, None);
                if !liquid {
                    kinds.push(K::Bridge(None));
                    if phase {
                        kinds = go.links(&st, c, d, 12).into_iter().map(|t| K::Phase(Some(t))).collect();
                        kinds.push(K::Phase(None));
                    }
                }
                for k in kinds {
                    let mut s = st.clone();
                    s.ports.push((c, side));
                    go.place(&mut s, c, k, d, -1);
                    go.bring(s);
                }
            }
        }
    } else {
        go.take(st, None);
    }
    go.out
}

impl Go<'_> {
    fn links(&self, s: &St, c: usize, d: usize, far: i32) -> Vec<u8> {
        (0..4).filter(|&l| l != (d + 2) % 4).flat_map(|l| (if far > SPAN { 1 } else { 2 }..=far).filter_map(move |n| self.g.step(c, l, n)))
            .filter(|&t| self.g.who[t] == 255 && s.mask >> t & 1 == 0).map(|t| t as u8).collect()
    }
    /// What can stand on a free cell and take what comes in direction `d`; `by`: over a link of this block. Belts get
    /// faster at the end, if they must.
    fn kinds(&self, s: &St, c: usize, d: usize, by: Option<K>) -> Vec<K> {
        let near = |t| if self.liquid { K::PipeBridge(t) } else { K::Bridge(t) };
        let far = |t| if self.liquid { K::PhasePipe(t) } else { K::Phase(t) };
        let mut v = vec![];
        let long = matches!(by, Some(K::Phase(_) | K::PhasePipe(_)));
        if by.is_some() {
            v.push(if long { far(None) } else { near(None) });
        } else {
            for r in (0..4).filter(|r| *r != (d + 2) % 4) {
                v.push(if self.liquid { K::Pipe(r as u8) } else { K::Belt(r as u8, false) });
            }
            v.push(if self.liquid { K::Hub } else { K::Router });
            if self.cross {
                v.push(K::Cross);
            }
        }
        if !long {
            v.extend(self.links(s, c, d, SPAN).into_iter().map(|t| near(Some(t))));
        }
        if long || by.is_none() && (self.far || self.phase) {
            v.extend(self.links(s, c, d, 12).into_iter().map(|t| far(Some(t))));
        }
        v
    }

    fn done(&mut self, s: &St, inward: bool, flow: &[f64]) {
        let mut blocks = s.blocks.clone();
        for (i, b) in blocks.iter_mut().enumerate() {
            let f = flow[i] - 1e-9;
            match &mut b.1 {
                K::Belt(_, fast) if f > 4.0 => *fast = true,
                                _ => {}
            }
            if f > 11.0 && !self.liquid && !matches!(b.1, K::Phase(_)) {
                return;
            }
        }
        blocks.sort();
        if self.seen.insert(blocks.clone()) {
            let cost = blocks.iter().map(|b| b.1.block().cost()).sum();
            let crossings = blocks.iter().filter(|b| b.1 == K::Cross).map(|b| 1 << b.0).sum();
            self.out.push(Net { blocks, mask: s.mask, crossings, cost, ports: s.ports.clone(), liquid: self.liquid, inward });
        }
    }

    // ---- Bringing ----

    fn place(&self, s: &mut St, c: usize, k: K, d: usize, from: i16) {
        let me = s.blocks.len() as i16;
        s.blocks.push((c, k));
        s.from.push(from);
        s.mask |= 1 << c;
        let mut to = |cell, dir, must, span| s.todo.push(Task { cell, dir, from: me, must, span, pull: false });
        match k {
            K::Belt(r, _) | K::Pipe(r) => to(self.g.next(c, r as usize), r as usize, true, false),
            K::Cross => to(self.g.next(c, d), d, true, false),
            K::Bridge(Some(t)) | K::Phase(Some(t)) | K::PipeBridge(Some(t)) | K::PhasePipe(Some(t)) => to(Some(t as usize), self.g.way(c, t as usize), true, true),
            K::Unloader => (0..4).for_each(|e| to(self.g.next(c, e), e, false, false)),
            _ => (0..4).filter(|&e| e != (d + 2) % 4).for_each(|e| to(self.g.next(c, e), e, false, false)),
        }
    }

    fn bring(&mut self, mut s: St) {
        if self.out.len() >= self.limit {
            return;
        }
        // What no block touches yet needs more of them.
        let all = self.g.cover.len() - 1;
        if s.blocks.len() + self.g.cover[all & !self.g.touched(&s.blocks)] as usize > self.most {
            return;
        }
        let Some(t) = s.todo.pop() else {
            if s.served.iter().all(|&m| m >= 0) {
                let mut flow = vec![0.0; s.blocks.len()];
                for &m in &s.served {
                    let mut at = m;
                    let mut n = 0;
                    while at >= 0 && n < 99 {
                        flow[at as usize] += self.rate;
                        at = s.from[at as usize];
                        n += 1;
                    }
                }
                if flow.iter().all(|&f| f > 0.0) {
                    self.done(&s, true, &flow);
                }
            }
            return;
        };
        let Some(c) = t.cell else {
            if !t.must { self.bring(s); }
            return;
        };
        let m = self.g.who[c];
        if m != 255 {
            if s.served[m as usize] < 0 {
                s.served[m as usize] = t.from;
                if !self.liquid {
                    for &(e, dir) in &self.g.rim[m as usize] {
                        if self.g.who[e] == 255 {
                            s.todo.insert(0, Task { cell: Some(e), dir, from: t.from, must: false, span: false, pull: true });
                        }
                    }
                }
            }
            return self.bring(s);
        }
        if s.mask >> c & 1 > 0 {
            let k = s.blocks.iter().find(|b| b.0 == c).unwrap().1;
            if !t.must || k.lets_in(self.g, c, t.dir, t.span) {
                self.bring(s);
            }
            return;
        }
        if !t.must {
            self.bring(s.clone());
        }
        if s.blocks.len() >= self.most {
            return;
        }
        if !t.pull && !t.span && self.detour(&s, c, t) {
            return;
        }
        let kinds = if t.pull { vec![K::Unloader] } else { self.kinds(&s, c, t.dir, t.span.then(|| s.blocks[t.from as usize].1)) };
        for k in kinds {
            let mut s = s.clone();
            self.place(&mut s, c, k, t.dir, t.from);
            self.bring(s);
        }
    }

    /// Whether a line of belts that leads to `c` is longer than it has to be: it could start here, or a block further
    /// back on it touches `c`. The shorter net is found as well.
    fn detour(&self, s: &St, c: usize, t: Task) -> bool {
        let touches = |a: usize| (0..4).any(|d| self.g.next(a, d) == Some(c));
        let mut at = t.from;
        let first = |k: K| matches!(k, K::Belt(..) | K::Pipe(_));
        if !first(s.blocks[at as usize].1) {
            return false;
        }
        while at >= 0 && first(s.blocks[at as usize].1) {
            if at != t.from && touches(s.blocks[at as usize].0) {
                return true;
            }
            at = s.from[at as usize];
        }
        if at < 0 {
            return (0..4).any(|d| self.g.next(c, d).is_none());
        }
        // An unloader's or a router's own neighbors get it from there; a machine's don't.
        let (a, k) = s.blocks[at as usize];
        matches!(k, K::Router | K::Hub | K::Unloader | K::Bridge(None) | K::PipeBridge(None) | K::Phase(None) | K::PhasePipe(None)) && touches(a)
    }

    // ---- Taking ----

    /// `out`: where the last block gives to: cell, direction, over a link.
    fn take(&mut self, s: St, out: Option<(Option<usize>, usize, bool)>) {
        if self.out.len() >= self.limit {
            return;
        }
        let g = self.g;
        let all = g.cover.len() - 1;
        if s.blocks.len() + g.cover[all & !g.touched(&s.blocks)] as usize > self.most {
            return;
        }
        if let Some((cell, d, span)) = out {
            // The line that this is the end of, as long as it goes straight on: did it take a detour to get here?
            let mut at = s.blocks.len() - 1;
            while at > 0 && matches!(s.blocks[at].1, K::Pipe(_) | K::Belt(..)) && self.leads(&s, at - 1) == at as i16 {
                at -= 1;
                let a = s.blocks[at].0;
                let meets = match cell {
                    Some(c) => (0..4).any(|e| g.next(a, e) == Some(c)),
                    None => (0..4).any(|e| g.next(a, e).is_none()),
                };
                if meets && matches!(s.blocks[at].1, K::Pipe(_) | K::Belt(..)) {
                    let (rest, between) = (g.touched(&s.blocks[..=at]), g.touched(&s.blocks[at + 1..]));
                    if between & !rest == 0 {
                        return;
                    }
                }
            }
            let Some(c) = cell else {
                let last = s.blocks.last().unwrap().0;
                let mut s = s;
                if !self.liquid || s.ports.is_empty() {
                    s.ports.push((self.end_of(&s, last, d), d));
                    self.take(s, None);
                }
                return;
            };
            if g.who[c] != 255 {
                return;
            }
            if s.mask >> c & 1 > 0 {
                let k = s.blocks.iter().find(|b| b.0 == c).unwrap().1;
                if k.lets_in(g, c, d, span) && k != K::Cross {
                    self.take(s, None);
                }
                return;
            }
            return self.put(&s, c, d, span);
        }
        let near = |m: usize| s.blocks.iter().enumerate().filter(|(_, b)| g.rim[m].iter().any(|&(e, d)| e == b.0 && b.1 != K::Cross && b.1.lets_in(g, e, d, false))).map(|x| x.0).collect::<Vec<_>>();
        let Some(m) = (0..g.at.len()).find(|&m| near(m).is_empty() && s.served[m] < 0) else {
            // Every block has to lead out, and to carry something.
            let mut flow = vec![0.0; s.blocks.len()];
            for m in 0..g.at.len() {
                let by = if s.served[m] >= 0 { vec![s.served[m] as usize] } else { near(m) };
                for &b in &by {
                    let (mut at, mut n) = (b as i16, 0);
                    while at >= 0 {
                        flow[at as usize] += self.rate / by.len() as f64;
                        n += 1;
                        if n > 64 {
                            return;
                        }
                        let (c, k) = s.blocks[at as usize];
                        let _ = c;
                        let _ = k;
                        at = self.leads(&s, at as usize);
                    }
                }
            }
            if flow.iter().all(|&f| f > 0.0) {
                self.done(&s, false, &flow);
            }
            return;
        };
        for &(e, d) in &g.rim[m] {
            if g.who[e] == 255 && s.mask >> e & 1 == 0 {
                let mut s = s.clone();
                // A junction beside the machine takes its liquid across.
                s.served[m] = s.blocks.len() as i16;
                self.put(&s, e, d, false);
            }
        }
    }
    fn end_of(&self, _: &St, last: usize, _: usize) -> usize {
        last
    }
    /// The block that this one gives to; -1: the outside. `from` holds the direction it gives in.
    fn leads(&self, s: &St, b: usize) -> i16 {
        let (c, k) = s.blocks[b];
        let next = match k.to() {
            Some(t) => Some(t),
            None => self.g.next(c, s.from[b] as usize),
        };
        next.map_or(-1, |n| s.blocks.iter().position(|x| x.0 == n).map_or(-1, |i| i as i16))
    }
    fn put(&mut self, s: &St, c: usize, d: usize, span: bool) {
        if s.blocks.len() >= self.most {
            return;
        }
        for k in self.kinds(s, c, d, span.then(|| s.blocks.last().unwrap().1)) {
            // In a net that takes, a router does nothing that a belt doesn't.
            if matches!(k, K::Router | K::Hub) {
                continue;
            }
            let exits: Vec<(Option<usize>, usize, bool)> = match k {
                K::Belt(r, _) | K::Pipe(r) => vec![(self.g.next(c, r as usize), r as usize, false)],
                K::Cross => vec![(self.g.next(c, d), d, false)],
                K::Bridge(Some(t)) | K::PipeBridge(Some(t)) | K::Phase(Some(t)) | K::PhasePipe(Some(t)) => vec![(Some(t as usize), self.g.way(c, t as usize), true)],
                _ => (0..4).filter(|&e| e != (d + 2) % 4).map(|e| (self.g.next(c, e), e, false)).collect(),
            };
            let edge = !self.liquid && matches!(k, K::Belt(..)) && (0..4).any(|e| e != (d + 2) % 4 && self.g.next(c, e).is_none());
            for x in exits {
                // An item belt at the edge can as well lead out there.
                if edge && x.0.is_some() {
                    continue;
                }
                let mut s = s.clone();
                s.blocks.push((c, k));
                s.from.push(x.1 as i16);
                s.mask |= 1 << c;
                self.take(s, Some(x));
            }
        }
    }
}

// ---- Two liquids ----

/// The law for a print with a liquid in and one out (model/GenPour.bend): no pipe but a junction takes both, nothing
/// spills, and every machine gets the one and gets rid of the other.
pub fn apart(g: &Grid, parts: &[&Net]) -> bool {
    let mut pipes: Vec<(usize, K)> = parts.iter().filter(|p| p.liquid).flat_map(|p| p.blocks.iter().copied()).collect();
    pipes.sort();
    pipes.dedup();
    let solid: u64 = parts.iter().map(|p| p.mask).fold(!g.free_mask(), |a, b| a | b);
    let (inn, out) = (parts.iter().find(|p| p.liquid && p.inward).unwrap(), parts.iter().find(|p| p.liquid && !p.inward).unwrap());
    let drain = out.ports[0];
    let pour = |start: Vec<(Option<usize>, usize, bool)>| -> Option<(u64, u64, bool)> {
        let (mut full, mut met, mut drained, mut open, mut seen) = (0u64, 0u64, false, start, HashSet::new());
        while let Some((cell, d, span)) = open.pop() {
            if !seen.insert((cell, d, span)) {
                continue;
            }
            let Some(c) = cell else { continue };
            if g.who[c] != 255 {
                met |= if span { 0 } else { 1 << g.who[c] };
                continue;
            }
            let Some(&(_, k)) = pipes.iter().find(|p| p.0 == c) else { continue };
            if !k.lets_in(g, c, d, span) {
                continue;
            }
            if k == K::Cross {
                open.push((g.next(c, d), d, false));
                continue;
            }
            if full >> c & 1 > 0 {
                continue;
            }
            full |= 1 << c;
            match k {
                K::Pipe(r) => {
                    let to = g.next(c, r as usize);
                    drained |= to.is_none() && (c, r as usize) == drain;
                    if to.map_or((c, r as usize) != drain, |t| solid >> t & 1 == 0) {
                        return None;
                    }
                    open.push((to, r as usize, false));
                }
                K::PipeBridge(Some(t)) | K::PhasePipe(Some(t)) => open.push((Some(t as usize), g.way(c, t as usize), true)),
                _ => {
                    drained |= c == drain.0;
                    (0..4).for_each(|e| open.push((g.next(c, e), e, false)));
                }
            }
        }
        Some((full, met, drained))
    };
    let (c, side) = inn.ports[0];
    let Some((wet, met, _)) = pour(vec![(Some(c), (side + 2) % 4, false)]) else { return false };
    if met.count_ones() as usize != g.at.len() {
        return false;
    }
    g.rim.iter().all(|r| pour(r.iter().map(|&(e, d)| (Some(e), d, false)).collect()).is_some_and(|(full, _, drained)| drained && full & wet == 0))
}
