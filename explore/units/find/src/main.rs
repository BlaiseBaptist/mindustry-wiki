//! Lists unit prints in a w x h box whose items can reach where they are needed, for UnitLab to try in the game.
//! unit-find UNIT RATE W H [key=value...]: fac=1 smelt=1 press=0 kiln=0 raw=0 max=200 each=6 (for one placement of the machines) seed=0 belts=1 sorters=0 hops=0
//! RATE is units a minute for the whole print. raw=1 takes silicon, graphite and metaglass from outside.
//! Every item comes in through one bridge end, which offers it to all its neighbours and takes nothing from them.
//! This is a filter only: it knows who can hand an item to whom, not timing.

const DIRS: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
const ITEMS: [&str; 7] = ["sand", "coal", "lead", "titanium", "silicon", "graphite", "metaglass"];
const SAND: usize = 0;
const COAL: usize = 1;
const LEAD: usize = 2;
const TITANIUM: usize = 3;
const SILICON: usize = 4;
const GRAPHITE: usize = 5;
const GLASS: usize = 6;

#[derive(Clone, Copy, PartialEq, Debug)]
enum Cell { Body(usize), Wild, Empty, In(usize), Unload(Option<usize>), Belt(usize), Sort(Option<usize>), Hop(usize, usize) }

#[derive(Clone, Copy, PartialEq, Debug)]
enum Kind { Factory, Upgrade, Smelter, Press, Kiln }

#[derive(Clone, Copy, Debug)]
struct Body { kind: Kind, x: i32, y: i32, size: i32, rot: usize }

struct Spec { unit: String, first: String, block: &'static str, plan: Vec<(usize, f64)>, tier2: bool, rate: f64, raw: bool, max: usize, each: usize, belts: bool, sorters: bool, hops: bool }

fn plan(unit: &str) -> Option<(&'static str, &'static str, Vec<(usize, f64)>, bool)> {
    // content/Blocks.java:6302-6334 and 6336-6354
    let t1 = |u: &str| -> Option<(&'static str, &'static str, Vec<(usize, f64)>)> { Some(match u {
        "dagger" => ("dagger", "ground-factory", vec![(SILICON, 10.), (LEAD, 10.)]),
        "crawler" => ("crawler", "ground-factory", vec![(SILICON, 8.), (COAL, 10.)]),
        "nova" => ("nova", "ground-factory", vec![(SILICON, 30.), (LEAD, 20.), (TITANIUM, 20.)]),
        "flare" => ("flare", "air-factory", vec![(SILICON, 15.)]),
        "mono" => ("mono", "air-factory", vec![(SILICON, 30.), (LEAD, 15.)]),
        "risso" => ("risso", "naval-factory", vec![(SILICON, 20.), (GLASS, 35.)]),
        "retusa" => ("retusa", "naval-factory", vec![(SILICON, 15.), (TITANIUM, 20.)]),
        _ => return None,
    }) };
    if let Some((f, b, p)) = t1(unit) { return Some((f, b, p, false)); }
    let from = match unit { "mace" => "dagger", "atrax" => "crawler", "pulsar" => "nova", "horizon" => "flare", "poly" => "mono", "minke" => "risso", "oxynoe" => "retusa", _ => return None };
    t1(from).map(|(f, b, p)| (f, b, p, true))
}

struct Flood { bodies: u32, done: [bool; 256], todo: Vec<(i32, i32)>, held: Vec<(usize, bool)> }
impl Flood { fn push(&mut self, i: usize, c: (i32, i32)) { if !self.done[i] { self.done[i] = true; self.todo.push(c); } } }

struct Search<'a> { s: &'a Spec, w: i32, h: i32, grid: Vec<Cell>, bodies: Vec<Body>, found: usize, need: Vec<usize>, local: usize, rng: u64 }

impl Search<'_> {
    fn i(&self, x: i32, y: i32) -> usize { (y * self.w + x) as usize }
    fn inside(&self, x: i32, y: i32) -> bool { x >= 0 && y >= 0 && x < self.w && y < self.h }
    fn at(&self, x: i32, y: i32) -> Option<Cell> { if self.inside(x, y) { Some(self.grid[self.i(x, y)]) } else { None } }
    fn next(&mut self) -> u64 { self.rng ^= self.rng << 13; self.rng ^= self.rng >> 7; self.rng ^= self.rng << 17; self.rng }

    /// What a body takes, with the amount a second at the asked rate.
    fn takes(&self, b: usize, item: usize) -> f64 {
        let per = self.s.rate / 60.;
        let n = self.bodies.iter().filter(|b| b.kind == Kind::Factory).count() as f64;
        match self.bodies[b].kind {
            Kind::Factory => self.s.plan.iter().find(|p| p.0 == item).map_or(0., |p| p.1 * per / n),
            Kind::Upgrade => if item == SILICON || item == GRAPHITE { 40. * per } else { 0. },
            Kind::Smelter => if item == COAL || item == SAND { 1. } else { 0. },
            Kind::Press => if item == COAL { 1. } else { 0. },
            Kind::Kiln => if item == LEAD || item == SAND { 1. } else { 0. },
        }
    }
    fn makes(&self, b: usize) -> Option<(usize, f64)> {
        // silicon smelter 1 in 40 ticks, press 1 in 90, kiln 1 in 30
        match self.bodies[b].kind { Kind::Smelter => Some((SILICON, 1.5)), Kind::Press => Some((GRAPHITE, 60. / 90.)), Kind::Kiln => Some((GLASS, 2.)), _ => None }
    }
    fn holds(&self, b: usize, item: usize) -> bool { self.takes(b, item) > 0. || self.makes(b).is_some_and(|m| m.0 == item) }

    fn place(&mut self, b: Body) -> bool {
        for x in b.x..b.x + b.size { for y in b.y..b.y + b.size { if self.at(x, y) != Some(Cell::Wild) { return false; } } }
        let k = self.bodies.len();
        for x in b.x..b.x + b.size { for y in b.y..b.y + b.size { let i = self.i(x, y); self.grid[i] = Cell::Body(k); } }
        self.bodies.push(b);
        true
    }
    fn lift(&mut self) {
        let b = self.bodies.pop().unwrap();
        for x in b.x..b.x + b.size { for y in b.y..b.y + b.size { let i = self.i(x, y); self.grid[i] = Cell::Wild; } }
    }
    /// The exit looks out of the box.
    fn open(&self, b: &Body) -> bool {
        let (dx, dy) = DIRS[b.rot];
        !self.inside(b.x + 1 + 2 * dx, b.y + 1 + 2 * dy)
    }

    /// Bodies that `item` can reach from a cell or a body.
    fn reach(&self, item: usize, from: Result<usize, usize>) -> u32 {
        let mut f = Flood { bodies: 0, done: [false; 256], todo: vec![], held: vec![] };
        match from {
            Err(b) => f.held.push((b, true)),
            Ok(c) => { f.done[c] = true; f.todo.push(((c as i32) % self.w, (c as i32) / self.w)); }
        }
        loop {
            if let Some((b, own)) = f.held.pop() {
                let q = self.bodies[b];
                for k in 0..q.size { for d in 0..4 {
                    let (x, y) = match d { 0 => (q.x + q.size - 1, q.y + k), 1 => (q.x + k, q.y + q.size - 1), 2 => (q.x, q.y + k), _ => (q.x + k, q.y) };
                    let n = (x + DIRS[d].0, y + DIRS[d].1);
                    match self.at(n.0, n.1) {
                        Some(Cell::Unload(u)) if u.is_none() || u == Some(item) => f.push(self.i(n.0, n.1), n),
                        Some(Cell::Wild) => f.push(self.i(n.0, n.1), n),
                        Some(Cell::Body(o)) if o == b => {}
                        // Only what a machine makes is offered to its neighbours.
                        _ => if own { self.give(&mut f, item, (x, y), d, 0, false) },
                    }
                } }
                continue;
            }
            let Some(c) = f.todo.pop() else { break };
            let me = self.grid[self.i(c.0, c.1)];
            for d in 0..4 {
                if let Cell::Belt(r) = me { if r != d { continue; } }
                self.give(&mut f, item, c, d, 0, me == Cell::Unload(None));
            }
        }
        f.bodies
    }
    /// The block at c offers the item in direction d. picky: an unset unloader, which must not fill a belt with everything.
    fn give(&self, f: &mut Flood, item: usize, c: (i32, i32), d: usize, sorters: usize, picky: bool) {
        let n = (c.0 + DIRS[d].0, c.1 + DIRS[d].1);
        match self.at(n.0, n.1) {
            Some(Cell::Body(o)) if self.takes(o, item) > 0. && f.bodies >> o & 1 == 0 => { f.bodies |= 1 << o; f.held.push((o, false)); }
            Some(Cell::Wild) => f.push(self.i(n.0, n.1), n),
            // A belt takes from any block it doesn't face.
            Some(Cell::Belt(r)) if !picky && r != (d + 2) % 4 => f.push(self.i(n.0, n.1), n),
            Some(Cell::Sort(set)) if sorters < 2 => {
                if set == Some(item) { self.give(f, item, n, d, sorters + 1, picky); } else { for t in [1, 3] { self.give(f, item, n, (d + t) % 4, sorters + 1, picky); } }
            }
            _ => {}
        }
    }

    fn made(&self, item: usize) -> bool { !self.s.raw && item >= SILICON }

    /// Everything arrives, if a wild cell may be anything.
    fn fine(&self) -> bool {
        let wild = self.grid.iter().filter(|c| **c == Cell::Wild).count();
        let missing = self.need.iter().filter(|i| !self.grid.contains(&Cell::In(**i))).count();
        if wild < missing + usize::from(!self.grid.contains(&Cell::Empty)) { return false; }
        for item in 0..7 {
            let users: Vec<usize> = (0..self.bodies.len()).filter(|b| self.takes(*b, item) > 0.).collect();
            if users.is_empty() { continue; }
            if !self.made(item) {
                if let Some(c) = self.grid.iter().position(|c| *c == Cell::In(item)) {
                    let r = self.reach(item, Ok(c));
                    if users.iter().any(|u| r >> u & 1 == 0) { return false; }
                } else {
                    // Some wild cell on the edge has to reach them all.
                    let ok = (0..self.grid.len()).any(|c| self.grid[c] == Cell::Wild && self.edge(c) && { let r = self.reach(item, Ok(c)); users.iter().all(|u| r >> u & 1 == 1) });
                    if !ok { return false; }
                }
            } else {
                let makers: Vec<(u32, f64)> = (0..self.bodies.len()).filter_map(|b| self.makes(b).filter(|m| m.0 == item).map(|m| (self.reach(item, Err(b)), m.1))).collect();
                for set in 1u32..1 << users.len() {
                    let mask: u32 = users.iter().enumerate().filter(|(i, _)| set >> i & 1 == 1).map(|(_, u)| 1 << u).sum();
                    let want: f64 = users.iter().filter(|u| mask >> **u & 1 == 1).map(|u| self.takes(*u, item)).sum();
                    let got: f64 = makers.iter().filter(|m| m.0 & mask != 0).map(|m| m.1).sum();
                    if got + 1e-9 < want { return false; }
                }
            }
        }
        true
    }
    fn edge(&self, c: usize) -> bool { let (x, y) = ((c as i32) % self.w, (c as i32) / self.w); x == 0 || y == 0 || x == self.w - 1 || y == self.h - 1 }

    /// No belt gets an item its end doesn't take, or two kinds.
    fn clean(&self) -> bool {
        for c in 0..self.grid.len() {
            let Cell::Belt(_) = self.grid[c] else { continue };
            // the end of the belt
            let mut at = c; let mut steps = 0;
            let end = loop {
                let Cell::Belt(r) = self.grid[at] else { break Some(at) };
                let (x, y) = ((at as i32) % self.w + DIRS[r].0, (at as i32) / self.w + DIRS[r].1);
                if !self.inside(x, y) || steps > 30 { break None; }
                at = self.i(x, y); steps += 1;
            };
            let Some(Cell::Body(o)) = end.map(|e| self.grid[e]) else { return false };
            let mut kinds = 0u32;
            for item in 0..7 {
                let mut hit = false;
                for s in 0..self.grid.len() { if self.grid[s] == Cell::In(item) && self.passes(item, Ok(s), c) { hit = true; } }
                for b in 0..self.bodies.len() { if self.makes(b).is_some_and(|m| m.0 == item) && self.passes(item, Err(b), c) { hit = true; } }
                for s in 0..self.grid.len() { if self.grid[s] == Cell::Unload(Some(item)) && self.passes(item, Ok(s), c) { hit = true; } }
                if hit { kinds |= 1 << item; if self.takes(o, item) == 0. { return false; } }
            }
            if kinds.count_ones() != 1 { return false; }
        }
        true
    }
    /// Whether item from this source enters belt c next to it, or through belts.
    fn passes(&self, item: usize, from: Result<usize, usize>, c: usize) -> bool {
        let _ = item;
        let mut starts: Vec<(i32, i32)> = vec![];
        match from {
            Ok(s) => starts.push(((s as i32) % self.w, (s as i32) / self.w)),
            Err(b) => { let q = self.bodies[b]; for x in q.x..q.x + q.size { for y in q.y..q.y + q.size { starts.push((x, y)); } } }
        }
        for s in starts { for d in DIRS {
            let mut n = (s.0 + d.0, s.1 + d.1); let mut from = s; let mut steps = 0;
            while let Some(Cell::Belt(r)) = self.at(n.0, n.1) {
                let front = (n.0 + DIRS[r].0, n.1 + DIRS[r].1);
                if front == from || steps > 30 { break; }
                if self.i(n.0, n.1) == c { return true; }
                from = n; n = front; steps += 1;
            }
        } }
        false
    }

    fn cells(&mut self) {
        if self.full() || !self.fine() { return; }
        // Inlets first, then the rest. An inlet is a bridge end on the edge, or a linked bridge there with its end further in.
        if let Some(item) = self.need.iter().copied().find(|i| !self.grid.contains(&Cell::In(*i))) {
            for c in 0..self.grid.len() {
                if self.grid[c] == Cell::Wild && self.edge(c) { self.grid[c] = Cell::In(item); self.cells(); self.grid[c] = Cell::Wild; }
                if self.s.hops && self.grid[c] == Cell::Wild && self.edge(c) {
                    let (x, y) = ((c as i32) % self.w, (c as i32) / self.w);
                    for d in DIRS { for far in 2..=4 {
                        let n = (x + d.0 * far, y + d.1 * far);
                        if self.at(n.0, n.1) != Some(Cell::Wild) { continue; }
                        // It takes items from outside only if it doesn't link that way.
                        let e = self.i(n.0, n.1);
                        self.grid[c] = Cell::Hop(item, e); self.grid[e] = Cell::In(item);
                        self.cells();
                        self.grid[c] = Cell::Wild; self.grid[e] = Cell::Wild;
                    } }
                }
            }
            return;
        }
        let Some(c) = self.grid.iter().position(|c| *c == Cell::Wild) else {
            if self.clean() { self.print(); }
            return;
        };
        let mut options = vec![Cell::Empty, Cell::Unload(None)];
        let items: Vec<usize> = (0..7).filter(|i| (0..self.bodies.len()).any(|b| self.takes(b, *i) > 0.)).collect();
        options.extend(items.iter().map(|i| Cell::Unload(Some(*i))));
        if self.s.sorters { options.push(Cell::Sort(None)); options.extend(items.iter().map(|i| Cell::Sort(Some(*i)))); }
        if self.s.belts { options.extend((0..4).map(Cell::Belt)); }
        for o in options {
            if let Cell::Unload(u) = o {
                // Only an unloader with something to move.
                let (x, y) = ((c as i32) % self.w, (c as i32) / self.w);
                let near: Vec<usize> = DIRS.iter().filter_map(|d| if let Some(Cell::Body(b)) = self.at(x + d.0, y + d.1) { Some(b) } else { None }).collect();
                let moves = items.iter().filter(|i| u.is_none_or(|u| u == **i)).any(|i| near.iter().any(|b| self.holds(*b, *i)));
                if !moves { continue; }
            }
            self.grid[c] = o;
            self.cells();
            self.grid[c] = Cell::Wild;
            if self.full() { return; }
        }
    }

    fn full(&self) -> bool { self.found >= self.s.max || self.local >= self.s.each }

    fn print(&mut self) {
        self.found += 1;
        self.local += 1;
        let mut out = String::new();
        let area = self.w * self.h;
        out += &format!("PRINT {}-{}x{}-{}-{} {} {} {} {}\n", self.s.unit, self.w, self.h, self.s.rate, self.found, self.w, self.h, self.s.unit, self.s.rate);
        let node = self.grid.iter().position(|c| *c == Cell::Empty).unwrap() as i32;
        let (nx, ny) = (node % self.w, node / self.w);
        let mut links = vec![];
        for b in &self.bodies {
            let name = match b.kind { Kind::Factory => self.s.block, Kind::Upgrade => "additive-reconstructor", Kind::Smelter => "silicon-smelter", Kind::Press => "graphite-press", Kind::Kiln => "kiln" };
            out += &format!("B {} {} {} {}{}\n", name, b.x, b.y, b.rot, if b.kind == Kind::Factory { format!(" unit:{}", self.s.first) } else { String::new() });
            let gap = |p: i32, a: i32| (a - p).max(p - (a + b.size - 1)).max(0);
            if b.kind != Kind::Press && gap(nx, b.x) + gap(ny, b.y) > 1 { let a = (b.size - 1) / 2; links.push(format!("{},{}", b.x + a - nx, b.y + a - ny)); }
        }
        let mut feeds = String::new();
        for c in 0..area as usize {
            let (x, y) = ((c as i32) % self.w, (c as i32) / self.w);
            match self.grid[c] {
                Cell::In(_) if self.grid.iter().any(|g| matches!(g, Cell::Hop(_, e) if *e == c)) => out += &format!("B bridge-conveyor {x} {y} 0\n"),
                Cell::In(item) | Cell::Hop(item, _) => {
                    let dir = if y == 0 { 1 } else if y == self.h - 1 { 3 } else if x == 0 { 0 } else { 2 };
                    let link = if let Cell::Hop(_, e) = self.grid[c] { format!(" link:{},{}", e as i32 % self.w - x, e as i32 / self.w - y) } else { String::new() };
                    out += &format!("B bridge-conveyor {x} {y} 0{link}\n");
                    feeds += &format!("I {} {x} {y} {dir} {}\n", ITEMS[item], self.each(item));
                }
                Cell::Unload(u) => out += &format!("B unloader {x} {y} 0{}\n", u.map_or(String::new(), |i| format!(" item:{}", ITEMS[i]))),
                Cell::Sort(i) => out += &format!("B sorter {x} {y} 0{}\n", i.map_or(String::new(), |i| format!(" item:{}", ITEMS[i]))),
                Cell::Belt(r) => out += &format!("B conveyor {x} {y} {r}\n"),
                _ => {}
            }
        }
        out += &format!("B power-node {nx} {ny} 0{}\n", if links.is_empty() { String::new() } else { format!(" node:{}", links.join(",")) });
        println!("{out}{feeds}G {nx} {ny}\nEND");
    }

    /// Of a raw item for one finished unit.
    fn each(&self, item: usize) -> f64 {
        let mut all = [0.; 7];
        for (i, n) in &self.s.plan { all[*i] += n; }
        if self.s.tier2 { all[SILICON] += 40.; all[GRAPHITE] += 40.; }
        if !self.s.raw {
            all[COAL] += all[SILICON] + 2. * all[GRAPHITE];
            all[SAND] += 2. * all[SILICON] + all[GLASS];
            all[LEAD] += all[GLASS];
        }
        all[item]
    }

    fn crafters(&mut self, todo: &[Kind], from: i32) {
        if self.found >= self.s.max { return; }
        let Some(kind) = todo.first().copied() else { self.local = 0; self.cells(); return };
        let area = self.w * self.h;
        let mut order: Vec<i32> = (from..area).collect();
        if self.s.max < 1000000 && self.rng != 1 { for i in (1..order.len()).rev() { let j = (self.next() % (i as u64 + 1)) as usize; order.swap(i, j); } }
        for c in order {
            let b = Body { kind, x: c % self.w, y: c / self.w, size: 2, rot: 0 };
            if !self.place(b) { continue; }
            let same = todo.get(1) == Some(&kind);
            self.crafters(&todo[1..], if same { c + 1 } else { 0 });
            self.lift();
            if self.found >= self.s.max { return; }
        }
    }
    fn machines(&mut self, fac: usize, from: usize, rest: &[Kind]) {
        if self.found >= self.s.max { return; }
        if fac == 0 { self.crafters(rest, 0); return; }
        let mut order: Vec<usize> = (from..(self.w * self.h * 4) as usize).collect();
        if self.rng != 1 { for i in (1..order.len()).rev() { let j = (self.next() % (i as u64 + 1)) as usize; order.swap(i, j); } }
        for k in order {
            let c = k as i32 / 4;
            let f = Body { kind: Kind::Factory, x: c % self.w, y: c / self.w, size: 3, rot: k % 4 };
            if !self.s.tier2 {
                if !self.open(&f) { continue; }
                // One exit for a place is enough.
                if (0..f.rot).any(|r| self.open(&Body { rot: r, ..f })) { continue; }
                if self.place(f) { self.machines(fac - 1, k + 1, rest); self.lift(); }
                continue;
            }
            if !self.place(f) { continue; }
            for shift in -1..=1 { for rot in 0..4 {
                if rot == (f.rot + 2) % 4 { continue; }
                let (dx, dy) = DIRS[f.rot];
                let r = Body { kind: Kind::Upgrade, x: f.x + 3 * dx + shift * dy.abs(), y: f.y + 3 * dy + shift * dx.abs(), size: 3, rot };
                if !self.open(&r) || !self.place(r) { continue; }
                self.machines(fac - 1, k + 1, rest);
                self.lift();
            } }
            self.lift();
        }
    }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let get = |k: &str, d: f64| a.iter().find_map(|s| s.strip_prefix(&format!("{k}="))).map_or(d, |v| v.parse().unwrap());
    let (first, block, p, tier2) = plan(&a[0]).expect("unit");
    let raw = get("raw", 0.) == 1.;
    let spec = Spec { unit: a[0].clone(), first: first.into(), block, plan: p, tier2, rate: a[1].parse().unwrap(), raw, max: get("max", 200.) as usize, each: get("each", 6.) as usize, belts: get("belts", 1.) == 1., sorters: get("sorters", 0.) == 1., hops: get("hops", 0.) == 1. };
    let (w, h) = (a[2].parse::<i32>().unwrap(), a[3].parse::<i32>().unwrap());
    let mut rest = vec![];
    if !raw {
        for (k, n, d) in [(Kind::Smelter, "smelt", 1.), (Kind::Press, "press", if tier2 { 1. } else { 0. }), (Kind::Kiln, "kiln", if spec.plan.iter().any(|p| p.0 == GLASS) { 1. } else { 0. })] {
            for _ in 0..get(n, d) as usize { rest.push(k); }
        }
    }
    let mut need: Vec<usize> = spec.plan.iter().map(|p| p.0).collect();
    if tier2 { need.extend([SILICON, GRAPHITE]); }
    if !raw {
        if need.contains(&GLASS) { need.extend([LEAD, SAND]); }
        need.extend([SAND, COAL]);
        need.retain(|i| *i < SILICON);
    }
    need.sort(); need.dedup();
    let seed = get("seed", 0.) as u64;
    let mut s = Search { s: &spec, w, h, grid: vec![Cell::Wild; (w * h) as usize], bodies: vec![], found: 0, need, local: 0, rng: if seed == 0 { 1 } else { seed.wrapping_mul(0x9E3779B97F4A7C15) | 2 } };
    s.machines(get("fac", 1.) as usize, 0, &rest);
    eprintln!("{} {}x{}: {} candidates{}", spec.unit, w, h, s.found, if s.found >= spec.max { " (stopped)" } else { "" });
}
