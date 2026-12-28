//! Tick simulator for prints made of the Serpulo distribution blocks (rules P8-P11),
//! transcribed from the v160.9 source: Conveyor, ArmoredConveyor, Junction, ItemBridge,
//! BufferedItemBridge, Sorter, OverflowGate, Router, Unloader, GenericCrafter, Building.
//! Float timing only. Neighbour order (Building.proximity) is taken as tile order.
pub const SAND: u8 = 0;
pub const COAL: u8 = 1;
pub const SIL: u8 = 2;
pub const NONE: u16 = u16::MAX;
pub const DX: [i32; 4] = [1, 0, -1, 0];
pub const DY: [i32; 4] = [0, 1, 0, -1];

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum K {
    Smelter,
    Node,
    Belt { speed: u8, armored: bool }, // speed 0 plain, 1 titanium
    Unloader(u8),                      // item, 3 = unset
    Sorter { item: u8, inv: bool },
    Gate { under: bool },
    Router,
    Junction,
    Phase,
    Bridge,
    Sink,
}

/// One building of a print. x, y is the lower left tile. `to` is a bridge link.
#[derive(Clone, Copy, PartialEq, Debug)]
pub struct Tile {
    pub k: K,
    pub x: i32,
    pub y: i32,
    pub rot: u8,
    pub to: Option<(i32, i32)>,
}

/// An inlet at tile x, y: a phase inlet sits on a Phase tile, any other is an outside
/// titanium conveyor pushing into the block at x, y from side `from` (0 east .. 3 south).
#[derive(Clone, Copy, PartialEq, Debug)]
pub struct Inlet {
    pub item: u8,
    pub x: i32,
    pub y: i32,
    pub from: u8,
}
#[derive(Clone, Copy, PartialEq, Debug)]
pub struct Outlet {
    pub x: i32,
    pub y: i32,
    pub side: u8,
}

#[derive(Clone, Debug)]
struct B {
    k: K,
    x: i32,
    y: i32,
    rot: u8,
    nb: [u16; 4],
    prox: Vec<u16>,
    link: u16,
    incoming: u8, // bit d: a bridge links here from direction d
    powered: bool,
    // state
    ids: [u8; 3],
    ys: [f32; 3],
    len: u8,
    low: f32,
    nap: u8,
    items: [u8; 3],
    prog: f32,
    dump: u8,
    timer: f32,
    rots: u8,
    flip: u8,
    cyc: [u8; 3],
    last: u16,
    buf: std::collections::VecDeque<(u8, u32)>,
    jbuf: [std::collections::VecDeque<(u8, u32)>; 4],
    poss: Vec<Pb>,
}
#[derive(Clone, Copy, Debug)]
struct Pb {
    b: u16,
    lf: f32,
    load: bool,
    unload: bool,
    used: u32,
}

struct Feed {
    b: u16,
    item: u8,
    rate: f32,
    acc: f32,
    src: u16,
    back: bool,
}

pub struct Sim {
    b: Vec<B>,
    order: Vec<u16>,
    feeds: Vec<Feed>,
    pub t: u32,
    pub sold: u64,
    pub fed: [u64; 3],
    pub crafts: Vec<u32>,
    pub fault: bool,
    late: Vec<u16>,
}

const GAP: f32 = 0.4;
const USPEED: f32 = 60.0 / 11.0;
fn speed(s: u8) -> f32 {
    if s == 0 { 0.035 } else { 0.0801 }
}

pub fn size(k: K) -> i32 {
    if k == K::Smelter { 2 } else { 1 }
}

impl Sim {
    /// `power[i]` says whether tile i (a smelter or linked phase conveyor) has power.
    pub fn new(tiles: &[Tile], inlets: &[Inlet], outlets: &[Outlet], power: &[bool], rates: &[f64]) -> Sim {
        let mut all: Vec<Tile> = tiles.to_vec();
        let mut feeds = vec![];
        for (i, f) in inlets.iter().enumerate() {
            let at = tiles.iter().position(|t| f.x >= t.x && f.y >= t.y && f.x < t.x + size(t.k) && f.y < t.y + size(t.k)).unwrap();
            if tiles[at].k == K::Phase {
                feeds.push(Feed { b: at as u16, item: f.item, rate: rates[i] as f32 / 60.0, acc: 0.0, src: NONE, back: true });
            } else {
                feeds.push(Feed { b: all.len() as u16, item: f.item, rate: rates[i] as f32 / 60.0, acc: 0.0, src: NONE, back: false });
                all.push(Tile { k: K::Belt { speed: 1, armored: false }, x: f.x + DX[f.from as usize], y: f.y + DY[f.from as usize], rot: (f.from + 2) % 4, to: None });
            }
        }
        for o in outlets {
            let t = tiles.iter().find(|t| o.x >= t.x && o.y >= t.y && o.x < t.x + size(t.k) && o.y < t.y + size(t.k)).unwrap();
            let (x, y) = (o.x + DX[o.side as usize], o.y + DY[o.side as usize]);
            if matches!(t.k, K::Belt { .. }) {
                all.push(Tile { k: K::Sink, x, y, rot: 0, to: None });
            } else {
                all.push(Tile { k: K::Belt { speed: 1, armored: false }, x, y, rot: o.side, to: None });
                all.push(Tile { k: K::Sink, x: x + DX[o.side as usize], y: y + DY[o.side as usize], rot: 0, to: None });
            }
        }
        let (mut x0, mut y0, mut x1, mut y1) = (i32::MAX, i32::MAX, i32::MIN, i32::MIN);
        for t in &all {
            x0 = x0.min(t.x - 1);
            y0 = y0.min(t.y - 1);
            x1 = x1.max(t.x + 2);
            y1 = y1.max(t.y + 2);
        }
        let w = x1 - x0 + 1;
        let mut g = vec![NONE; (w * (y1 - y0 + 1)) as usize];
        let ix = |x: i32, y: i32| ((y - y0) * w + x - x0) as usize;
        for (i, t) in all.iter().enumerate() {
            for dy in 0..size(t.k) {
                for dx in 0..size(t.k) {
                    g[ix(t.x + dx, t.y + dy)] = i as u16;
                }
            }
        }
        let mut b: Vec<B> = Vec::with_capacity(all.len());
        for (i, t) in all.iter().enumerate() {
            let mut nb = [NONE; 4];
            let mut prox = vec![];
            if size(t.k) == 1 {
                for d in 0..4 {
                    nb[d] = g[ix(t.x + DX[d], t.y + DY[d])];
                    if nb[d] != NONE {
                        prox.push(nb[d]);
                    }
                }
            } else {
                for (dx, dy) in [(2, 0), (2, 1), (0, 2), (1, 2), (-1, 0), (-1, 1), (0, -1), (1, -1)] {
                    let q = g[ix(t.x + dx, t.y + dy)];
                    if q != NONE {
                        prox.push(q);
                    }
                }
            }
            prox.sort();
            prox.dedup();
            let link = t.to.map_or(NONE, |(x, y)| g[ix(x, y)]);
            let poss = if let K::Unloader(_) = t.k {
                prox.iter().filter(|&&q| all[q as usize].k != K::Node).map(|&q| Pb { b: q, lf: 0.0, load: false, unload: false, used: 0 }).collect()
            } else {
                vec![]
            };
            b.push(B {
                k: t.k, x: t.x, y: t.y, rot: t.rot, nb, prox, link, incoming: 0,
                powered: power.get(i).copied().unwrap_or(true),
                ids: [0; 3], ys: [0.0; 3], len: 0, low: 1.0, nap: 0, items: [0; 3], prog: 0.0, dump: 0, timer: 0.0,
                rots: 0, flip: 0, cyc: [0; 3], last: NONE, buf: Default::default(), jbuf: Default::default(), poss,
            });
        }
        for i in 0..all.len() {
            if b[i].link != NONE {
                let l = b[i].link as usize;
                let d = dir_of(all[l].x, all[l].y, all[i].x, all[i].y);
                b[l].incoming |= 1 << d;
            }
        }
        for (f, inl) in feeds.iter().zip(inlets) {
            if f.back {
                b[f.b as usize].incoming |= 1 << inl.from;
            }
        }
        let order = (0..b.len() as u16).filter(|&i| !matches!(b[i as usize].k, K::Node | K::Sink | K::Sorter { .. } | K::Gate { .. })).collect();
        let n = tiles.len();
        Sim { b, order, feeds, t: 0, sold: 0, fed: [0; 3], crafts: vec![0; n], fault: false, late: vec![] }
    }

    fn instant(&self, i: u16) -> bool {
        matches!(self.b[i as usize].k, K::Sorter { .. } | K::Gate { .. })
    }

    /// Direction of travel from building s into 1x1 building d.
    fn dir(&self, s: u16, d: u16) -> u8 {
        let (s, d) = (&self.b[s as usize], &self.b[d as usize]);
        let n = size(s.k);
        let (x, y) = (d.x.clamp(s.x, s.x + n - 1), d.y.clamp(s.y, s.y + n - 1));
        dir_of(x, y, d.x, d.y)
    }

    fn target(&mut self, s: u16, d: u16, it: u8, flip: bool) -> u16 {
        let dir = self.dir(s, d) as usize;
        let b = &self.b[d as usize];
        let nb = b.nb;
        let bits = b.flip;
        let sin = self.instant(s);
        let ok = |m: &mut Sim, q: u16| q != NONE && !(sin && m.instant(q)) && m.accept(d, q, it);
        match b.k {
            K::Sorter { item, inv } => {
                if (it == item) != inv {
                    let to = nb[dir];
                    if to != NONE && sin && self.instant(to) {
                        return NONE;
                    }
                    return to;
                }
                let (a, c) = (nb[(dir + 3) % 4], nb[(dir + 1) % 4]);
                let (ac, bc) = (ok(self, a), ok(self, c));
                self.pick(d, a, c, ac, bc, bits, dir, flip)
            }
            K::Gate { under } => {
                let from = (dir + 2) % 4;
                let to = nb[dir];
                let fwd = ok(self, to);
                if !fwd || under {
                    let (a, c) = (nb[(from + 3) % 4], nb[(from + 1) % 4]);
                    let (ac, bc) = (ok(self, a), ok(self, c));
                    if !ac && !bc {
                        return if under && fwd { to } else { NONE };
                    }
                    return self.pick(d, a, c, ac, bc, bits, from, flip);
                }
                to
            }
            _ => NONE,
        }
    }
    fn pick(&mut self, d: u16, a: u16, c: u16, ac: bool, bc: bool, bits: u8, dir: usize, flip: bool) -> u16 {
        match (ac, bc) {
            (true, false) => a,
            (false, true) => c,
            (false, false) => NONE,
            _ => {
                if flip {
                    self.b[d as usize].flip ^= 1 << dir;
                }
                if bits & (1 << dir) == 0 { a } else { c }
            }
        }
    }

    fn accept(&mut self, s: u16, d: u16, it: u8) -> bool {
        let b = &self.b[d as usize];
        match b.k {
            K::Smelter => it != SIL && b.items[it as usize] < 10,
            K::Node | K::Unloader(_) => false,
            K::Sink => true,
            K::Belt { armored, .. } => {
                if b.len >= 3 {
                    return false;
                }
                let dir = self.dir(s, d);
                let r = (dir as i32 - b.rot as i32).abs();
                ((r == 0 && b.low >= GAP) || (r % 2 == 1 && b.low > 0.7)) && (!armored || r == 0 || matches!(self.b[s as usize].k, K::Belt { .. }))
            }
            K::Sorter { .. } | K::Gate { .. } => {
                let t = self.target(s, d, it, false);
                t != NONE && self.accept(d, t, it)
            }
            K::Router => b.items == [0; 3],
            K::Junction => {
                let dir = self.dir(s, d) as usize;
                b.jbuf[dir].len() < 6 && b.nb[dir] != NONE
            }
            K::Phase | K::Bridge => {
                if b.items.iter().map(|&i| i as u32).sum::<u32>() >= 10 {
                    return false;
                }
                if self.b[s as usize].link == d {
                    return true;
                }
                b.link != NONE && {
                    let l = &self.b[b.link as usize];
                    dir_of(b.x, b.y, l.x, l.y) != (self.dir(s, d) + 2) % 4
                }
            }
        }
    }

    fn handle(&mut self, s: u16, d: u16, it: u8) {
        let t = self.t;
        match self.b[d as usize].k {
            K::Smelter | K::Phase | K::Bridge => self.b[d as usize].items[it as usize] += 1,
            K::Sink => {
                if it == SIL { self.sold += 1 } else { self.fault = true }
            }
            K::Belt { .. } => {
                let side = self.dir(s, d) != self.b[d as usize].rot;
                let b = &mut self.b[d as usize];
                let l = b.len as usize;
                b.ids[l] = it;
                b.ys[l] = if side { 0.5 } else { 0.0 };
                b.len += 1;
                if b.nap >= 60 {
                    self.late.push(d);
                }
                b.nap = 0;
            }
            K::Sorter { .. } | K::Gate { .. } => {
                let q = self.target(s, d, it, true);
                self.handle(d, q, it)
            }
            K::Router => {
                let b = &mut self.b[d as usize];
                b.items[it as usize] = 1;
                b.last = s;
                b.timer = 0.0;
            }
            K::Junction => {
                let dir = self.dir(s, d) as usize;
                self.b[d as usize].jbuf[dir].push_back((it, t));
            }
            _ => {}
        }
    }

    fn try_dump(&mut self, i: u16, it: u8) -> bool {
        let n = self.b[i as usize].prox.len();
        if n == 0 {
            return false;
        }
        let start = self.b[i as usize].dump as usize;
        for j in 0..n {
            let q = self.b[i as usize].prox[(j + start) % n];
            let ok = self.can_dump(i, q) && self.accept(i, q, it);
            self.b[i as usize].dump = ((start + j + 1) % n) as u8;
            if ok {
                self.handle(i, q, it);
                return true;
            }
        }
        false
    }
    fn can_dump(&self, i: u16, q: u16) -> bool {
        let b = &self.b[i as usize];
        if !matches!(b.k, K::Phase | K::Bridge) {
            return true;
        }
        let d = (self.dir(q, i) + 2) % 4;
        b.incoming & (1 << d) == 0
    }

    fn belt(&mut self, i: u16) {
        let b = &self.b[i as usize];
        let (len, front) = (b.len as usize, b.nb[b.rot as usize]);
        if len == 0 {
            let b = &mut self.b[i as usize];
            b.low = 1.0;
            b.nap = (b.nap + 1).min(60);
            return;
        }
        let K::Belt { speed: sp, .. } = b.k else { return };
        let v = speed(sp);
        let mut max = 1.0f32;
        if front != NONE {
            let f = &self.b[front as usize];
            if matches!(f.k, K::Belt { .. }) && f.rot == b.rot {
                max = 1.0 - (GAP - f.low).max(0.0);
            }
        }
        // ids[0] is the front item here.
        let mut low = 1.0f32;
        let mut ahead = 100.0f32;
        let mut gone = 0;
        for j in 0..len {
            let y0 = self.b[i as usize].ys[j];
            let mv = (ahead - GAP - y0).min(v).max(0.0);
            let mut y = y0 + mv;
            if y > max {
                y = max;
            }
            self.b[i as usize].ys[j] = y;
            ahead = y;
            let it = self.b[i as usize].ids[j];
            if y >= 1.0 && front != NONE && gone == j && self.accept(i, front, it) {
                self.handle(i, front, it);
                gone = j + 1;
                // the item behind was limited by this one's place in the same pass
                ahead = 100.0;
            } else if y < low {
                low = y;
            }
        }
        let b = &mut self.b[i as usize];
        for j in gone..len {
            b.ids[j - gone] = b.ids[j];
            b.ys[j - gone] = b.ys[j];
        }
        b.len -= gone as u8;
        b.low = low;
        b.nap = 0;
    }

    fn unloader(&mut self, i: u16, cfg: u8) {
        self.b[i as usize].timer += 1.0;
        if self.b[i as usize].timer < USPEED || self.b[i as usize].poss.len() < 2 {
            return;
        }
        let mut poss = std::mem::take(&mut self.b[i as usize].poss);
        let possible = |m: &mut Sim, poss: &mut Vec<Pb>, it: u8| {
            let (mut p, mut r, mut distinct) = (false, false, false);
            for q in poss.iter_mut() {
                q.load = m.accept(i, q.b, it);
                q.unload = m.b[q.b as usize].k == K::Smelter && m.b[q.b as usize].items[it as usize] > 0;
                distinct |= (p && q.load) || (r && q.unload);
                p |= q.unload;
                r |= q.load;
            }
            distinct
        };
        let mut item = 3;
        if cfg < 3 {
            if possible(self, &mut poss, cfg) {
                item = cfg
            }
        } else {
            // content order sand 4, coal 5, silicon 9, starting after the last one moved
            let r = self.b[i as usize].rots;
            for j in 0..3 {
                let it = (r + j) % 3;
                if possible(self, &mut poss, it) {
                    item = it;
                    break;
                }
            }
        }
        let mut any = false;
        if item < 3 {
            self.b[i as usize].rots = item + 1;
            for q in poss.iter_mut() {
                q.lf = self.load_factor(q.b, item);
                q.used += 1;
            }
            poss.sort_by(|x, y| {
                (x.unload && !x.load).cmp(&(y.unload && !y.load))
                    .then((x.unload || !x.load).cmp(&(y.unload || !y.load)))
                    .then(x.lf.partial_cmp(&y.lf).unwrap())
                    .then(y.used.cmp(&x.used))
            });
            while self.b[i as usize].timer >= USPEED {
                let to = (0..poss.len()).find(|&j| poss[j].load && self.accept(i, poss[j].b, item));
                let from = (0..poss.len()).rev().find(|&j| poss[j].unload && self.b[poss[j].b as usize].items[item as usize] > 0);
                let (Some(to), Some(from)) = (to, from) else { break };
                poss[from].lf = self.load_factor(poss[from].b, item);
                poss[to].lf = self.load_factor(poss[to].b, item);
                if poss[from].lf != poss[to].lf || !poss[from].load {
                    self.handle(i, poss[to].b, item);
                    self.b[poss[from].b as usize].items[item as usize] -= 1;
                    poss[to].used = 0;
                    poss[from].used = 0;
                    self.b[i as usize].timer -= USPEED;
                    any = true;
                } else {
                    break;
                }
            }
        }
        let b = &mut self.b[i as usize];
        b.poss = poss;
        if !any {
            b.timer = b.timer.min(USPEED);
        }
    }
    fn load_factor(&self, i: u16, it: u8) -> f32 {
        let b = &self.b[i as usize];
        match b.k {
            K::Smelter | K::Phase | K::Bridge => b.items[it as usize] as f32 / 10.0,
            K::Belt { .. } => (0..b.len as usize).filter(|&j| b.ids[j] == it).count() as f32 / 3.0,
            K::Router => b.items[it as usize] as f32,
            _ => 0.0,
        }
    }

    fn update(&mut self, i: u16) {
        match self.b[i as usize].k {
            K::Belt { .. } => self.belt(i),
            K::Smelter => {
                let b = &mut self.b[i as usize];
                if b.powered && b.items[SIL as usize] < 10 && b.items[COAL as usize] >= 1 && b.items[SAND as usize] >= 2 {
                    b.prog += 1.0 / 40.0;
                    if b.prog >= 1.0 {
                        b.items[COAL as usize] -= 1;
                        b.items[SAND as usize] -= 2;
                        b.prog %= 1.0;
                        self.crafts[i as usize] += 1;
                        if !self.try_dump(i, SIL) {
                            self.b[i as usize].items[SIL as usize] += 1;
                        }
                    }
                }
                if self.t % 5 == 0 && self.b[i as usize].items[SIL as usize] > 0 && self.try_dump(i, SIL) {
                    self.b[i as usize].items[SIL as usize] -= 1;
                }
            }
            K::Unloader(c) => self.unloader(i, c),
            K::Router => {
                if let Some(it) = (0..3u8).find(|&it| self.b[i as usize].items[it as usize] > 0) {
                    self.b[i as usize].timer += 0.125;
                    let n = self.b[i as usize].prox.len();
                    let c = self.b[i as usize].cyc[it as usize] as usize;
                    for j in 0..n {
                        let q = self.b[i as usize].prox[(j + c) % n];
                        if self.b[i as usize].last == q && self.b[q as usize].k == (K::Gate { under: false }) {
                            continue;
                        }
                        if self.accept(i, q, it) {
                            if self.b[i as usize].timer >= 1.0 || !(self.b[q as usize].k == K::Router || self.instant(q)) {
                                self.b[i as usize].cyc[it as usize] = ((c + j + 1) % n) as u8;
                                self.handle(i, q, it);
                                self.b[i as usize].items[it as usize] = 0;
                            }
                            break;
                        }
                    }
                }
            }
            K::Junction => {
                for d in 0..4 {
                    if let Some(&(it, t0)) = self.b[i as usize].jbuf[d].front() {
                        let q = self.b[i as usize].nb[d];
                        if self.t >= t0 + 26 && q != NONE && self.accept(i, q, it) {
                            self.handle(i, q, it);
                            self.b[i as usize].jbuf[d].pop_front();
                        }
                    }
                }
            }
            K::Phase | K::Bridge => {
                let l = self.b[i as usize].link;
                let phase = self.b[i as usize].k == K::Phase;
                if l == NONE {
                    if let Some(it) = (0..3u8).find(|&it| self.b[i as usize].items[it as usize] > 0) {
                        // dump(null) tries every held item at each neighbour in turn
                        for it in it..3 {
                            if self.b[i as usize].items[it as usize] > 0 && self.try_dump(i, it) {
                                self.b[i as usize].items[it as usize] -= 1;
                                break;
                            }
                        }
                    }
                } else if phase {
                    if self.b[i as usize].powered {
                        self.b[i as usize].timer += 1.0;
                    }
                    if self.b[i as usize].timer >= 2.0 {
                        self.b[i as usize].timer -= 2.0;
                        if let Some(it) = self.take(i) {
                            if self.accept(i, l, it) {
                                self.handle(i, l, it);
                                self.b[i as usize].items[it as usize] -= 1;
                            }
                        }
                    }
                } else {
                    if self.b[i as usize].buf.len() < 14 {
                        if let Some(it) = self.take(i) {
                            self.b[i as usize].items[it as usize] -= 1;
                            let t = self.t;
                            self.b[i as usize].buf.push_back((it, t));
                        }
                    }
                    if self.t % 4 == 0 {
                        if let Some(&(it, t0)) = self.b[i as usize].buf.front() {
                            if self.t >= t0 + 74 && self.accept(i, l, it) {
                                self.handle(i, l, it);
                                self.b[i as usize].buf.pop_front();
                            }
                        }
                    }
                }
            }
            _ => {}
        }
    }
    /// ItemModule.take: the next held item after the last one taken.
    fn take(&mut self, i: u16) -> Option<u8> {
        let b = &mut self.b[i as usize];
        for j in 0..3 {
            let it = (b.rots + j) % 3;
            if b.items[it as usize] > 0 {
                b.rots = it + 1;
                return Some(it);
            }
        }
        None
    }

    /// P12: neighbour orders come from hash codes and an unloader's counters may start stale.
    /// Puts every order, dump position and counter in a random state.
    pub fn shuffle(&mut self, mut seed: u64) {
        let mut n = |m: usize| {
            seed ^= seed << 13;
            seed ^= seed >> 7;
            seed ^= seed << 17;
            ((seed >> 20) % m.max(1) as u64) as usize
        };
        for b in &mut self.b {
            for i in (1..b.prox.len()).rev() {
                b.prox.swap(i, n(i + 1));
            }
            for i in (1..b.poss.len()).rev() {
                b.poss.swap(i, n(i + 1));
            }
            for p in &mut b.poss {
                p.used = n(1000) as u32;
            }
            b.flip = n(16) as u8;
            if b.prox.len() > 0 {
                b.dump = n(b.prox.len()) as u8;
            }
        }
    }

    /// For the trace check: buildings, neighbours and direct feeds exactly as recorded.
    pub fn recorded(all: &[Tile], prox: Vec<Vec<u16>>, power: &[bool], direct: &[(u16, u16, u8, f64)]) -> Sim {
        let mut s = Sim::new(all, &[], &[], power, &[]);
        for (i, p) in prox.into_iter().enumerate() {
            s.b[i].poss = if let K::Unloader(_) = all[i].k { p.iter().filter(|&&q| all[q as usize].k != K::Node).map(|&q| Pb { b: q, lf: 0.0, load: false, unload: false, used: 0 }).collect() } else { vec![] };
            s.b[i].prox = p;
        }
        for &(src, b, item, rate) in direct {
            s.feeds.push(Feed { b, item, rate: rate as f32 / 60.0, acc: 0.0, src, back: false });
        }
        s
    }
    pub fn put(&mut self, i: usize, items: [u8; 3]) {
        self.b[i].items = items;
    }
    /// Belt contents front first, or the item counts.
    pub fn look(&self, i: usize) -> (Vec<(u8, f32)>, [u8; 3]) {
        let b = &self.b[i];
        ((0..b.len as usize).map(|j| (b.ids[j], b.ys[j])).collect(), b.items)
    }

    pub fn step(&mut self) {
        self.t += 1;
        for f in 0..self.feeds.len() {
            if self.feeds[f].src != NONE {
                let (b, it, src) = (self.feeds[f].b, self.feeds[f].item, self.feeds[f].src);
                self.feeds[f].acc += self.feeds[f].rate;
                while self.feeds[f].acc >= 1.0 && self.accept(src, b, it) {
                    self.handle(src, b, it);
                    self.feeds[f].acc -= 1.0;
                    self.fed[it as usize] += 1;
                }
                self.feeds[f].acc = self.feeds[f].acc.min(5.0);
                continue;
            }
            let fd = &mut self.feeds[f];
            fd.acc += fd.rate;
            let (b, it, back) = (fd.b, fd.item, fd.back);
            while self.feeds[f].acc >= 1.0 {
                let c = &mut self.b[b as usize];
                if back {
                    // the outside phase conveyor hands over one item every two ticks
                    if self.t % 2 != 0 || c.items.iter().sum::<u8>() >= 10 {
                        break;
                    }
                    c.items[it as usize] += 1;
                    self.feeds[f].acc -= 1.0;
                    self.fed[it as usize] += 1;
                    break;
                }
                if c.len >= 3 || c.low < GAP {
                    break;
                }
                let l = c.len as usize;
                c.ids[l] = it;
                c.ys[l] = 0.0;
                c.len += 1;
                if c.nap >= 60 {
                    self.late.push(b);
                }
                self.b[b as usize].nap = 0;
                self.feeds[f].acc -= 1.0;
                self.fed[it as usize] += 1;
            }
            if self.feeds[f].acc > 5.0 {
                self.feeds[f].acc = 5.0;
            }
        }
        let mut order = std::mem::take(&mut self.order);
        order.append(&mut self.late);
        let mut j = 0;
        while j < order.len() {
            let i = order[j];
            self.update(i);
            order.append(&mut self.late);
            if self.b[i as usize].nap >= 60 {
                // a sleeping belt leaves; the last entry takes its place
                order.swap_remove(j);
            } else {
                j += 1;
            }
        }
        self.order = order;
    }
    pub fn run(&mut self, n: u32) {
        for _ in 0..n {
            self.step();
            if self.fault {
                return;
            }
        }
    }
    pub fn stock(&self, i: usize) -> [u8; 3] {
        self.b[i].items
    }
}

/// Direction from tile (x, y) towards (u, v) on the same row or column.
fn dir_of(x: i32, y: i32, u: i32, v: i32) -> u8 {
    if u > x { 0 } else if v > y { 1 } else if u < x { 2 } else { 3 }
}
