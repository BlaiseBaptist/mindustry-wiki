//! Looks for prints in a given box: simulated annealing over the whole layout. A cheap count of what
//! can reach what comes first; only a layout where everything can is run in the simulator.
use crate::cases::Rng;
use crate::defs::{Kind::*, *};
use crate::print::*;
use crate::world::*;

#[derive(Clone, Copy, Debug, PartialEq)]
struct Tok { def: usize, rot: usize, item: Option<usize>, link: Option<(usize, i32)> }

#[derive(Clone, Debug)]
pub struct Spec {
    pub name: String,
    /// Blocks larger than one tile, or machines: placed freely.
    pub big: Vec<(usize, usize)>,
    /// Item or liquid inlets with their rates.
    pub inlets: Vec<(usize, bool, f64)>,
    pub out: Option<(usize, f64)>,
    pub outlets: usize,
    pub power: f64,
    pub movers: Vec<String>,
}

#[derive(Clone, Debug)]
struct Gene { big: Vec<(usize, i32, i32)>, cells: Vec<Option<Tok>>, ins: Vec<(i32, i32, usize)>, outs: Vec<(i32, i32, usize)> }

pub struct Search { spec: Spec, w: i32, h: i32, toks: Vec<Tok>, rim: Vec<(i32, i32, usize)>, node: usize }

fn covered(b: &(usize, i32, i32), x: i32, y: i32) -> bool { let s = def(b.0).size; (b.1..b.1 + s).contains(&x) && (b.2..b.2 + s).contains(&y) }

impl Search {
    pub fn new(spec: Spec, w: i32, h: i32) -> Search {
        let mut toks = vec![];
        let mut items: Vec<usize> = spec.inlets.iter().filter(|i| !i.1).map(|i| i.0).chain(spec.out.map(|o| o.0)).collect();
        items.dedup();
        for m in &spec.movers {
            let d = block(m);
            match def(d).kind {
                Belt | Conduit => (0..4).for_each(|rot| toks.push(Tok { def: d, rot, item: None, link: None })),
                Sorter | Inverted | Unloader => items.iter().for_each(|&i| toks.push(Tok { def: d, rot: 0, item: Some(i), link: None })),
                Bridge => {
                    toks.push(Tok { def: d, rot: 0, item: None, link: None });
                    for k in 0..4 { for n in 2..=3 { toks.push(Tok { def: d, rot: 0, item: None, link: Some((k, n)) }) } }
                }
                _ => toks.push(Tok { def: d, rot: 0, item: None, link: None }),
            }
        }
        let rim = (0..h).flat_map(|y| [(0, y, 2), (w - 1, y, 0)]).chain((0..w).flat_map(|x| [(x, 0, 3), (x, h - 1, 1)])).collect();
        Search { spec, w, h, toks, rim, node: block("power-node") }
    }

    fn random(&self, d: &mut Rng) -> Option<Gene> {
        let mut big: Vec<(usize, i32, i32)> = vec![];
        let mut kinds: Vec<usize> = self.spec.big.iter().flat_map(|&(k, n)| vec![k; n]).collect();
        for i in (1..kinds.len()).rev() { let j = d.below(i + 1); kinds.swap(i, j) }
        kinds.sort_by_key(|&k| -def(k).size);
        for k in kinds {
            let s = def(k).size;
            let spots: Vec<(i32, i32)> = (0..=self.w - s).flat_map(|x| (0..=self.h - s).map(move |y| (x, y))).filter(|&(x, y)| self.free(&big, usize::MAX, k, x, y)).collect();
            if spots.is_empty() { return None }
            let (x, y) = d.pick(&spots);
            big.push((k, x, y));
        }
        let cells = (0..self.w * self.h).map(|_| if d.chance(70) { Some(d.pick(&self.toks)) } else { None }).collect();
        let mut g = Gene { big, cells, ins: (0..self.spec.inlets.len()).map(|_| d.pick(&self.rim)).collect(), outs: (0..self.spec.outlets.min(1)).map(|_| d.pick(&self.rim)).collect() };
        let c = d.below(g.cells.len());
        g.cells[c] = Some(Tok { def: self.node, rot: 0, item: None, link: None });
        Some(g)
    }
    fn free(&self, big: &[(usize, i32, i32)], skip: usize, k: usize, x: i32, y: i32) -> bool {
        let s = def(k).size;
        x >= 0 && y >= 0 && x + s <= self.w && y + s <= self.h
            && big.iter().enumerate().all(|(i, b)| { let t = def(b.0).size; i == skip || x + s <= b.1 || b.1 + t <= x || y + s <= b.2 || b.2 + t <= y })
    }

    fn change(&self, g: &Gene, d: &mut Rng) -> Gene {
        let mut g = g.clone();
        for _ in 0..1 + d.below(3) {
            match d.below(12) {
                0 => {
                    let i = d.below(g.big.len());
                    let (k, x, y) = g.big[i];
                    let (u, v) = if d.chance(60) { let s = d.pick(&D4); (x + s.0, y + s.1) } else { (d.below(self.w as usize) as i32, d.below(self.h as usize) as i32) };
                    if self.free(&g.big, i, k, u, v) { (g.big[i].1, g.big[i].2) = (u, v) }
                }
                1 => {
                    let (i, j) = (d.below(g.big.len()), d.below(g.big.len()));
                    if def(g.big[i].0).size == def(g.big[j].0).size { let k = g.big[i].0; g.big[i].0 = g.big[j].0; g.big[j].0 = k }
                }
                2 if d.chance(12) && self.spec.outlets > 1 => if g.outs.len() < self.spec.outlets { g.outs.push(d.pick(&self.rim)) } else { let i = d.below(g.outs.len()); g.outs.remove(i); },
                2 if !g.ins.is_empty() => { let i = d.below(g.ins.len()); g.ins[i] = d.pick(&self.rim) }
                3 if !g.outs.is_empty() => { let i = d.below(g.outs.len()); g.outs[i] = d.pick(&self.rim) }
                4 => { let (i, j) = (d.below(g.cells.len()), d.below(g.cells.len())); g.cells.swap(i, j) }
                5 => { let c = d.below(g.cells.len()); g.cells[c] = Some(Tok { def: self.node, rot: 0, item: None, link: None }) }
                6 => { let c = d.below(g.cells.len()); g.cells[c] = None }
                _ => { let c = d.below(g.cells.len()); g.cells[c] = Some(d.pick(&self.toks)) }
            }
        }
        g
    }

    fn decode(&self, g: &Gene) -> Option<Print> {
        let mut p = Print { name: self.spec.name.clone(), w: self.w, h: self.h, power: self.spec.power, ..Print::default() };
        for &(k, x, y) in &g.big { p.tiles.push(Place { def: k, x, y, ..Place::default() }) }
        for y in 0..self.h { for x in 0..self.w {
            if g.big.iter().any(|b| covered(b, x, y)) { continue }
            let Some(t) = g.cells[(y * self.w + x) as usize] else { continue };
            let to = t.link.map(|(k, n)| (x + D4[k].0 * n, y + D4[k].1 * n));
            p.tiles.push(Place { def: t.def, x, y, rot: t.rot, item: t.item, to, ..Place::default() });
        } }
        for i in 0..p.tiles.len() { if let Some((x, y)) = p.tiles[i].to { if !p.tiles.iter().any(|q| q.def == p.tiles[i].def && (q.x, q.y) == (x, y)) { p.tiles[i].to = None } } }
        for (&(what, liquid, rate), &(x, y, side)) in self.spec.inlets.iter().zip(&g.ins) { p.inlets.push(Port { what, liquid, x, y, side, rate }) }
        if let Some((what, rate)) = self.spec.out { for &(x, y, side) in &g.outs { p.outlets.push(Port { what, liquid: false, x, y, side, rate: rate / g.outs.len() as f64 }) } }
        // The first node stays, linked to whatever isn't joined to it yet.
        let first = p.tiles.iter().position(|t| t.def == self.node)?;
        let mut seen = false;
        p.tiles.retain(|t| t.def != self.node || !std::mem::replace(&mut seen, true));
        link(&mut p, first).then_some(p)
    }

    /// 0 to 1: how much of what has to come together can.
    fn reach(&self, p: &Print) -> f64 {
        let (mut ok, mut all) = (0.0, 0.0);
        let mut test = |x: bool, weight: f64| { all += weight; if x { ok += weight } };
        let Ok(near) = neighbors(&p.tiles) else { return 0.0 };
        let mut outs_ok = true;
        for (k, o) in p.outlets.iter().enumerate() {
            let t = p.tiles.iter().position(|t| t.covers(o.x, o.y));
            let good = t.is_some_and(|t| { let d = def(p.tiles[t].def); d.carries() && (!d.is_belt() || p.tiles[t].rot == o.side) && d.kind != Conduit && d.kind != Unloader || t < p.tiles.len() && d.kind == Unloader })
                && !p.outlets[..k].iter().chain(&p.inlets).any(|q| { let a = |q: &Port| (q.x + D4[q.side].0, q.y + D4[q.side].1); a(q) == a(o) });
            outs_ok &= good;
            test(good, 2.0);
        }
        for (k, i) in p.inlets.iter().enumerate() {
            let a = |q: &Port| (q.x + D4[q.side].0, q.y + D4[q.side].1);
            let clash = p.inlets[..k].iter().any(|q| a(q) == a(i));
            let start = p.tiles.iter().position(|t| t.covers(i.x, i.y)).filter(|&t| {
                let d = def(p.tiles[t].def);
                d.carries() && !clash && (!d.rotates() || p.tiles[t].rot != i.side) && ((d.kind == Conduit || d.kind == LiquidRouter) == i.liquid) && d.kind != Unloader
                    && (i.liquid || i.rate <= 11.0 || d.kind == Phase)
            });
            test(start.is_some(), 2.0);
            let hit = start.map_or(vec![false; p.tiles.len()], |s| flow(p, &near, vec![(s, i.side)], i.what, i.liquid, true));
            for (t, q) in p.tiles.iter().enumerate() {
                let d = def(q.def);
                let needs = if i.liquid { d.liquid.is_some_and(|l| l.0 == i.what) } else { d.takes[i.what] && !d.carries() };
                if needs { test(hit[t], 1.0) }
            }
        }
        if let Some((what, _)) = self.spec.out {
            for (t, q) in p.tiles.iter().enumerate().filter(|(_, q)| def(q.def).out.is_some_and(|o| o.0 == what)) {
                let _ = q;
                let hit = flow(p, &near, near[t].iter().map(|&n| (n, side_of(&p.tiles[n], &p.tiles[t]))).collect(), what, false, true);
                test(outs_ok && p.outlets.iter().any(|o| p.tiles.iter().position(|t| t.covers(o.x, o.y)).is_some_and(|t| hit[t])), 1.0);
            }
        }
        ok / all
    }

    pub fn score(&self, p: &Print) -> f64 {
        let r = self.reach(p);
        if r < 1.0 { return r - 1.0 }
        let t = Test { ticks: 1500, ..Test::default() };
        let Ok(a) = p.run(&t) else { return -0.5 };
        let mark = |a: &Result_, t: &Test| {
            if a.burst { return 0.0 }
            let out = if p.power > 0.0 { a.cover } else { 1.0 } * self.spec.out.map_or(1.0, |(_, want)| (a.out / want).min(1.0));
            let least = self.spec.out.map_or(1.0, |_| { let c: Vec<f64> = a.crafts.iter().filter(|c| def(c.0).kind == Crafter).map(|c| c.1 * def(c.0).craft as f64 / 60.0).collect(); c.iter().map(|x| x.min(1.0)).sum::<f64>() / c.len() as f64 });
            let on = if a.first < 0 { 0.0 } else { 1.0 - (a.short as f64 / t.ticks as f64) - (a.first as f64 / t.ticks as f64) * 0.1 };
            (0.6 * out + 0.2 * least + 0.2 * on) / (1.0 + (a.foreign as f64).min(20.0) * 0.05)
        };
        let m = mark(&a, &t);
        if m < 0.9 { return 0.9 * m }
        let t = Test { ticks: 9000, ..Test::default() };
        p.run(&t).map_or(0.0, |a| if self.good(&a, &t) { 1.0 + tough(p, 24_000, 12, 1, false) } else { mark(&a, &t).min(0.99) })
    }

    fn good(&self, a: &Result_, _: &Test) -> bool {
        // Generators at full load are never ahead, so with them a second's gap is no fault.
        if self.spec.power >= 0.0 { return !a.burst && a.foreign == 0 && (self.spec.power == 0.0 || a.cover > 0.985) && self.spec.out.map_or(true, |(_, want)| a.out >= want * 0.985) }
        !a.burst && a.foreign == 0 && a.first >= 0 && a.first < 1200 && self.spec.out.map_or(true, |(_, want)| a.out >= want * 0.999 - 0.03) && a.short == 0
    }

    /// Anneals until a print passes every test, or the time is up.
    /// The start print somewhere in the box, turned or mirrored, with the other large blocks in the room left.
    fn from(&self, p: &Print, d: &mut Rng) -> Option<Gene> {
        let how = d.below(8);
        let (w, h) = if how % 2 == 1 { (p.h, p.w) } else { (p.w, p.h) };
        if w > self.w || h > self.h { return None }
        let (dx, dy) = (d.below((self.w - w + 1) as usize) as i32, d.below((self.h - h + 1) as usize) as i32);
        // Mirror first, then a quarter turn (x, y) -> (h - 1 - y, x), then a half turn.
        let turn = |x: i32, y: i32, s: i32| {
            let x = if how & 4 > 0 { p.w - s - x } else { x };
            let (x, y) = if how & 1 > 0 { (p.h - s - y, x) } else { (x, y) };
            if how & 2 > 0 { (w - s - x + dx, h - s - y + dy) } else { (x + dx, y + dy) }
        };
        let rot = |r: usize| ((if how & 4 > 0 { (6 - r) % 4 } else { r }) + (how & 1) + (how & 2)) % 4;
        let mut big = vec![];
        let mut cells = vec![None; (self.w * self.h) as usize];
        for t in &p.tiles {
            let e = def(t.def);
            let (x, y) = turn(t.x, t.y, e.size);
            if self.spec.big.iter().any(|b| b.0 == t.def) { big.push((t.def, x, y)); continue }
            let link = t.to.map(|(a, b)| { let (a, b) = turn(a, b, 1); let k = if a > x { 0 } else if b > y { 1 } else if a < x { 2 } else { 3 }; (k, (a - x).abs() + (b - y).abs()) });
            cells[(y * self.w + x) as usize] = Some(Tok { def: t.def, rot: if e.rotates() { rot(t.rot) } else { 0 }, item: t.item, link });
        }
        for &(k, n) in &self.spec.big {
            for _ in big.iter().filter(|b| b.0 == k).count()..n {
                let s = def(k).size;
                let spots: Vec<(i32, i32)> = (0..=self.w - s).flat_map(|x| (0..=self.h - s).map(move |y| (x, y))).filter(|&(x, y)| self.free(&big, usize::MAX, k, x, y)).collect();
                let used = |x: i32, y: i32| (0..s).flat_map(|a| (0..s).map(move |b| (x + a, y + b))).filter(|&(a, b)| cells[(b * self.w + a) as usize].is_some()).count();
                let least = spots.iter().map(|&(x, y)| used(x, y)).min()?;
                let spots: Vec<_> = spots.into_iter().filter(|&(x, y)| used(x, y) == least).collect();
                let (x, y) = d.pick(&spots);
                big.push((k, x, y));
            }
        }
        let port = |q: &Port| { let (x, y) = turn(q.x, q.y, 1); (x, y, rot(q.side)) };
        let mut left: Vec<&Port> = p.inlets.iter().collect();
        let ins = self.spec.inlets.iter().map(|i| left.iter().position(|q| (q.what, q.liquid) == (i.0, i.1)).map_or_else(|| d.pick(&self.rim), |k| port(left.remove(k)))).collect();
        Some(Gene { big, cells, ins, outs: p.outlets.iter().map(port).collect() })
    }

    pub fn run(&self, seed: u64, seconds: u64, from: Option<&Print>) -> (f64, Option<Print>) {
        let mut d = Rng(seed.wrapping_mul(0x2545F4914F6CDD1D) + 99);
        let mut best = (-9.0, None);
        let start = std::time::Instant::now();
        while start.elapsed().as_secs() < seconds {
            let Some(mut g) = (0..3000).find_map(|_| if let Some(p) = from { self.from(p, &mut d) } else { self.random(&mut d) }) else { return best };
            let mut s = self.decode(&g).map_or(-2.0, |p| self.score(&p));
            let round = 40_000;
            for k in 0..round {
                let heat = 0.06 * (1.0 - k as f64 / round as f64) + 0.004;
                let n = self.change(&g, &mut d);
                let p = self.decode(&n);
                let v = p.as_ref().map_or(-2.0, |p| self.score(p));
                if v >= s || (d.below(1 << 20) as f64 / (1u64 << 20) as f64) < ((v - s) / heat).exp() { g = n; s = v }
                if v > best.0 { best = (v, p); if v >= 2.0 { return best } }
                if k % 256 == 0 && start.elapsed().as_secs() >= seconds { break }
            }
        }
        best
    }
}

/// The k-th hard test.
pub fn hard(k: u64, ticks: u64, seed: u64) -> Test {
    Test { ticks, supply: [1.0, 1.0, 1.0, 1.03, 1.3, 3.0][k as usize % 6], uneven: (k % 6 != 0).then_some((seed * 1000 + k, [0, 1, 4, 12][k as usize % 4])),
            order: seed * 1000 + k, built: k % 2 == 1, charge: (k * 13 % 60) as f32, belts: 1 + k as i32 % 3 }
}

/// The share of `n` hard tests that a print passes: uneven and too much supply, other neighbor and build
/// orders, boosters that start at another time. The second half may be short by a dozen items at most.
pub fn tough(p: &Print, ticks: u64, n: u64, seed: u64, verbose: bool) -> f64 {
    let want: f64 = p.outlets.iter().map(|o| o.rate).sum();
    let mut ok = 0;
    for k in 0..n {
        let t = hard(k, ticks, seed);
        match p.run(&t) {
            // At full load: at most a dozen items' worth of energy behind, and with 3% more fuel nothing missing in the end.
            Ok(a) if p.power >= 0.0 && !a.burst && a.foreign == 0 && (want - a.out) * ticks as f64 / 120.0 <= 12.0 && (p.power == 0.0 || (1.0 - a.cover) * p.power * ticks as f64 / 120.0 <= 12.0 * fire(p)) => ok += 1,
            Ok(a) if p.power < 0.0 && !a.burst && a.foreign == 0 && a.first >= 0 && a.short == 0 && (want - a.out) * ticks as f64 / 120.0 <= 12.0 => ok += 1,
            Ok(a) => { if verbose { println!("test {k}: least {:.3} cover {:.4} out {:.3} of {want:.3}, foreign {}, first {}, short {}, burst {}, supply {}, uneven {:?}", a.least, a.cover, a.out, a.foreign, a.first, a.short, a.burst, t.supply, t.uneven) } else { return ok as f64 / n as f64 } }
            Err(e) => { if verbose { println!("{e}") } return 0.0 }
        }
    }
    ok as f64 / n as f64
}

/// The energy of one item in the print's generators.
fn fire(p: &Print) -> f64 {
    p.tiles.iter().map(|t| def(t.def)).filter(|d| d.kind == Burner).map(|d| d.make as f64 * d.burns(p.inlets.first().map_or(5, |i| i.what)) as f64).fold(1.0, f64::max)
        // A reactor gives a thirtieth less while one of its thirty items is missing.
        + p.tiles.iter().filter(|t| def(t.def).kind == Reactor).count() as f64 * 15.0 * 60.0
}

/// Links the node to everything powered that isn't joined to it yet. Generators and what touches them are joined already.
pub fn link(p: &mut Print, _: usize) -> bool {
    let n = p.tiles.iter().position(|t| def(t.def).kind == Node).unwrap();
    p.tiles[n].links.clear();
    let Ok(near) = neighbors(&p.tiles) else { return false };
    for i in 0..p.tiles.len() {
        let d = def(p.tiles[i].def);
        if !(d.gives || d.usage.is_some()) || d.kind == Phase && p.tiles[i].to.is_none() { continue }
        let s = Site { places: p.tiles.clone(), ..Site::default() };
        if graphs(&s, &near).iter().any(|g| g.contains(&n) && g.contains(&i)) { continue }
        if !laser(&p.tiles[n], &p.tiles[i]) || p.tiles[n].links.len() >= if def(p.tiles[n].def).size == 1 { 9 } else { 14 } { return false }
        let at = (p.tiles[i].x, p.tiles[i].y);
        p.tiles[n].links.push(at);
    }
    true
}

fn side_of(me: &Place, src: &Place) -> usize {
    let (s, t) = (def(me.def).size, def(src.def).size);
    if src.x >= me.x + s { 0 } else if src.y >= me.y + s { 1 } else if src.x + t <= me.x { 2 } else { 3 }
}

/// Every tile the item can come to from the given tiles, entered from the given side.
fn flow(p: &Print, near: &[Vec<usize>], start: Vec<(usize, usize)>, item: usize, liquid: bool, deep: bool) -> Vec<bool> {
    let mut hit = vec![false; p.tiles.len()];
    let mut seen = vec![[false; 4]; p.tiles.len()];
    let mut todo = start;
    let at = |t: usize, side: usize| near[t].iter().copied().find(|&n| side_of(&p.tiles[t], &p.tiles[n]) == side);
    while let Some((t, from)) = todo.pop() {
        if std::mem::replace(&mut seen[t][from], true) { continue }
        let (d, q) = (def(p.tiles[t].def), &p.tiles[t]);
        let mut go = |to: Option<usize>| if let Some(n) = to { todo.push((n, side_of(&p.tiles[n], &p.tiles[t]))) };
        match d.kind {
            Belt if !liquid => { if from == q.rot { continue } hit[t] = true; go(at(t, q.rot)) }
            Conduit if liquid => { if from == q.rot { continue } hit[t] = true; go(at(t, q.rot)) }
            LiquidRouter if liquid => { hit[t] = true; near[t].iter().for_each(|&n| go(Some(n))) }
            Router if !liquid => { hit[t] = true; near[t].iter().for_each(|&n| go(Some(n))) }
            Bridge | Phase if !liquid => {
                hit[t] = true;
                if let Some((x, y)) = q.to { if let Some(n) = p.tiles.iter().position(|r| (r.x, r.y) == (x, y)) { hit[n] = true; near[n].iter().for_each(|&m| todo.push((m, side_of(&p.tiles[m], &p.tiles[n])))) } }
                else { near[t].iter().for_each(|&n| go(Some(n))) }
            }
            Sorter | Inverted if !liquid => {
                hit[t] = true;
                if (q.item == Some(item)) != (d.kind == Inverted) { go(at(t, (from + 2) % 4)) } else { go(at(t, (from + 1) % 4)); go(at(t, (from + 3) % 4)) }
            }
            Overflow | Underflow if !liquid => { hit[t] = true; (1..4).for_each(|k| go(at(t, (from + k) % 4))) }
            Junction if !liquid => { hit[t] = true; go(at(t, (from + 2) % 4)) }
            Unloader | Node => {}
            _ if d.carries() => {}
            _ => {
                let takes = if liquid { d.liquid.is_some_and(|l| l.0 == item) } else { d.takes[item] };
                if !takes { continue }
                hit[t] = true;
                if liquid { continue }
                for &u in &near[t] {
                    if def(p.tiles[u].def).kind == Unloader && p.tiles[u].item.map_or(true, |i| i == item) { hit[u] = true; near[u].iter().filter(|&&n| n != t).for_each(|&n| todo.push((n, side_of(&p.tiles[n], &p.tiles[u])))) }
                }
            }
        }
    }
    // What a machine makes may also leave through an unloader beside it.
    if !liquid && deep {
        for t in 0..p.tiles.len() {
            if def(p.tiles[t].def).kind == Unloader && !hit[t] && seen[t].iter().any(|&s| s) && p.tiles[t].item.map_or(true, |i| i == item) {
                hit[t] = true;
                let more: Vec<_> = near[t].iter().filter(|&&n| def(p.tiles[n].def).carries()).map(|&n| (n, side_of(&p.tiles[n], &p.tiles[t]))).collect();
                if !more.is_empty() { let h = flow(p, near, more, item, false, false); (0..h.len()).for_each(|i| hit[i] |= h[i]) }
            }
        }
    }
    hit
}

/// Named tasks: `silicon:K` with `+p` a projector, `+pp` a projector with phase fabric, `+d` a dome.
/// `gen:NAME:N:FUEL` generators for the grid; `own:K:GENERATOR:N` a silicon print with generators of its own, that burn its coal.
pub fn spec(name: &str) -> Spec {
    let g: Vec<&str> = name.split(':').collect();
    let item = |n: &str| defs().items.iter().position(|i| *i == n).unwrap();
    let movers = ["titanium-conveyor", "sorter", "inverted-sorter", "overflow-gate", "underflow-gate", "router", "unloader", "phase-conveyor", "junction", "bridge-conveyor"].map(String::from).to_vec();
    let wet = |s: &mut Spec, d: &Def, n: f64| if let Some((l, a)) = d.liquid { s.inlets.push((l, true, a as f64 * 60.0 * n)); s.movers.extend(["conduit".into(), "liquid-router".into()]) };
    if g[0] == "gen" {
        let (d, n, fuel) = (def(block(g[1])), g[2].parse::<usize>().unwrap(), item(g[3]));
        let worth = d.worth(fuel) as f64;
        let mut s = Spec { name: name.into(), big: vec![(block(g[1]), n)], inlets: vec![(fuel, false, n as f64 * 60.0 / d.burns(fuel) as f64)], out: None, outlets: 0, power: n as f64 * d.make as f64 * worth * 60.0, movers };
        wet(&mut s, d, n as f64);
        return s;
    }
    if g[0] == "own" {
        let (k, d, n) = (g[1].parse::<usize>().unwrap(), def(block(g[2])), g[3].parse::<usize>().unwrap());
        let mut s = Spec { name: name.into(), big: vec![(block("silicon-smelter"), k), (block(g[2]), n)], inlets: vec![(5, false, k as f64 * 1.5 + n as f64 * 60.0 / d.burns(5) as f64), (4, false, k as f64 * 3.0)],
            out: Some((9, k as f64 * 1.5)), outlets: 2, power: 0.0, movers };
        wet(&mut s, d, n as f64);
        return s;
    }
    let f: Vec<&str> = name.split([':', '+', '=']).collect();
    let n: usize = f[1].parse().unwrap();
    let boost = *f.get(2).unwrap_or(&"");
    let mult = match boost { "p" => (1.5 * 60.0 + 1.0) / 61.0, "pp" => (2.25 * 60.0 + 1.0) / 61.0, "d" => (2.5 * 60.0 + 1.0) / 61.0, _ => 1.0 };
    let recipe = match f[0] { "silicon" => "silicon-smelter", "graphite" => "graphite-press", "metaglass" => "kiln", "pyratite" => "pyratite-mixer", "phase" => "phase-weaver", x => x };
    let d = def(block(recipe));
    let crafts = n as f64 * 60.0 / d.craft as f64 * mult;
    let mut s = Spec { name: name.into(), big: vec![(block(recipe), n)], inlets: vec![], out: d.out.map(|(i, k)| (i, k as f64 * crafts)), outlets: 3, power: -1.0,
        movers: ["titanium-conveyor", "sorter", "inverted-sorter", "overflow-gate", "underflow-gate", "router", "unloader", "phase-conveyor", "junction", "bridge-conveyor"].map(String::from).to_vec() };
    // One titanium belt carries 11/s; more comes in by phase conveyor, or with a last part `2` by two inlets.
    let halves = f.last() == Some(&"2") && f.len() > 3;
    for &(i, k) in &d.input { let r = k as f64 * crafts; if halves && r > 11.0 { s.inlets.push((i, false, r / 2.0)); s.inlets.push((i, false, r / 2.0)) } else { s.inlets.push((i, false, r)) } }
    if let Some((l, a)) = d.liquid { s.inlets.push((l, true, a as f64 * 60.0 * n as f64 * mult)); s.movers.extend(["conduit".into(), "liquid-router".into()]) }
    match boost {
        "p" => s.big.push((block("overdrive-projector"), 1)),
        "pp" => { s.big.push((block("overdrive-projector"), 1)); s.inlets.push((11, false, 0.15)) }
        "d" => { s.big.push((block("overdrive-dome"), 1)); s.inlets.push((11, false, 0.2)); if s.out.unwrap().0 != 9 { s.inlets.push((9, false, 0.2)) } else { s.out.as_mut().unwrap().1 -= 0.2 } }
        _ => {}
    }
    s
}
