//! Runs drawn layouts with side belts in the tick simulator, Float timing.
use crate::game::layout::*;
use crate::game::sim::*;

/// How an inlet is fed from outside.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Outside {
    /// as in model/Ports.bend: up to three items a tick from a backlog of five
    Burst,
    /// one more belt outside the box, as in tests/model-banks.mjs
    Belt,
}

/// `V A { }` are feed belts (every one without an input is an inlet),
/// `> ^ < v` silicon belts, `#` smelters, `.` a node.
pub fn parse(rows: &[String]) -> Layout {
    let h = rows.len() as i32;
    let g: Vec<Vec<char>> = rows.iter().rev().map(|r| r.chars().collect()).collect();
    let w = g[0].len() as i32;
    let mut l = Layout::new(w, h);
    let belt = |c: char| "}A{V>^<v".chars().position(|x| x == c).map(|i| (i % 4) as u8);
    for x in 0..w {
        for y in 0..h {
            let c = g[y as usize][x as usize];
            if let Some(rot) = belt(c) {
                l.set(x, y, T::Belt { rot, ti: false });
            } else if c == '.' {
                l.set(x, y, T::Node);
            } else if c == '#' && l.at(x, y) == T::Empty {
                l.add_smelter(x, y);
            }
        }
    }
    l
}

/// The two inlets of each smelter, or None if some smelter has another number.
pub fn inlets(l: &Layout) -> Option<Vec<[(i32, i32); 2]>> {
    let class = l.classify();
    let mut v = vec![vec![]; l.smelters.len()];
    for y in 0..l.h {
        for x in 0..l.w {
            if let Class::Feed(k) = class[(y * l.w + x) as usize] {
                let fed = (0..4).any(|d| {
                    l.belt(x - DX[d], y - DY[d]).map_or(false, |b| b.0 as usize == d)
                });
                if !fed {
                    l.feed_side(x, y)?;
                    v[k].push((x, y));
                }
            }
        }
    }
    v.into_iter().map(|a| a.try_into().ok()).collect()
}

/// Outcome of a run: the tick of the first fault, or silicon in the second half.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Run {
    Fault(u64),
    Made(u64),
}

pub fn run(l: &Layout, rates: (u64, u64), den: u64, out: Outside, order_seed: u64, timing: Timing, ticks: u64) -> Run {
    let (mut m, mut order) = l.compile(timing, order_seed);
    for f in m.feeds.iter_mut() {
        f.num = if f.item == Item::Coal { rates.0 } else { rates.1 };
        f.den = den;
    }
    if out == Outside::Belt {
        for j in 0..m.feeds.len() {
            let f = m.feeds[j].clone();
            let Part::Track { speed, .. } = m.parts[f.port] else { unreachable!() };
            m.parts.push(Part::Track { speed, exit: Exit::Into { cell: f.port, side: f.side }, aligned: !f.side });
            order.push(m.parts.len() - 1);
            m.feeds[j].port = m.parts.len() - 1;
            m.feeds[j].side = false;
        }
    }
    let mut s = m.start(order);
    let mut made = 0;
    for t in 1..=ticks {
        let r = m.step(&mut s);
        if s.fault {
            return Run::Fault(t);
        }
        // silicon on any feeding belt jams it for good: a smelter never takes it
        if t > ticks / 2 {
            made += r.silicon;
        }
    }
    Run::Made(made)
}

/// Full speed under Float: one craft in 40.0000143 ticks for each smelter.
pub fn full(l: &Layout, r: Run, ticks: u64) -> bool {
    let k = l.smelters.len() as u64;
    matches!(r, Run::Made(n) if n + k >= k * (ticks - ticks / 2) / 40)
}

/// Try every choice of which inlet is coal, both feeders and several rates.
pub fn study(name: &str, rows: &[String], ticks: u64) {
    let mut l = parse(rows);
    println!("== {} ({}x{}, {} smelters, {:.3} each)", name, l.w, l.h, l.smelters.len(), (l.w * l.h) as f64 / l.smelters.len() as f64);
    for r in rows {
        println!("   {}", r);
    }
    let Some(ins) = inlets(&l) else {
        println!("   not two inlets for each smelter");
        return;
    };
    let ok = l.auto_power();
    println!("   one grid node powers everything: {}", ok && l.power().0.iter().all(|&p| p));
    let k = l.smelters.len();
    // rates in items per 1200 ticks: 30 coal and 60 sand are what a smelter uses, 100 is 5/s
    for out in [Outside::Burst, Outside::Belt] {
        for (c, s) in [(30, 60), (33, 66), (60, 80), (100, 100)] {
            let masks: Vec<u32> = (0..1u32 << k.min(8)).collect();
            let good: Vec<u32> = std::thread::scope(|sc| {
                let hs: Vec<_> = masks
                    .chunks(masks.len().div_ceil(4))
                    .map(|ch| {
                        let (l, ins) = (&l, &ins);
                        sc.spawn(move || {
                            let mut v = vec![];
                            for &m in ch {
                                let mut l = l.clone();
                                l.inlets.clear();
                                for (i, p) in ins.iter().enumerate() {
                                    let b = (m >> (i % 8) & 1) as usize;
                                    l.inlets.push((p[b].0, p[b].1, Item::Coal));
                                    l.inlets.push((p[1 - b].0, p[1 - b].1, Item::Sand));
                                }
                                let r = run(&l, (c, s), 1200, out, 0, Timing::Float, ticks);
                                if full(&l, r, ticks) {
                                    v.push(m);
                                }
                            }
                            v
                        })
                    })
                    .collect();
                hs.into_iter().flat_map(|h| h.join().unwrap()).collect()
            });
            println!(
                "   {:?} coal {:.2}/s sand {:.2}/s: {} of {} item choices run at full speed{}",
                out, c as f64 / 20.0, s as f64 / 20.0, good.len(), masks.len(),
                good.first().map_or(String::new(), |m| format!(", first {:b}", m))
            );
        }
    }
}

/// Rate of one inlet in items per tick.
pub type Rate = (u64, u64);

/// A design: which inlet of each smelter is coal, every belt's kind, rates.
#[derive(Clone, Debug)]
pub struct Design {
    pub l: Layout,
    pub rates: Vec<Rate>,
    pub out: Outside,
    pub order: u64,
}

pub struct Live {
    m: Machine,
    s: State,
    /// feed belts (part index, x, y)
    watch: Vec<(usize, i32, i32)>,
}

impl Live {
    pub fn parts(self) -> (Machine, State) {
        (self.m, self.s)
    }
}

impl Design {
    pub fn start(&self) -> Live {
        let (mut m, mut order) = self.l.compile(Timing::Float, self.order);
        for (f, r) in m.feeds.iter_mut().zip(&self.rates) {
            (f.num, f.den) = *r;
        }
        // compile numbers the parts smelters first, then belts row by row, when unshuffled
        let mut watch = vec![];
        let class = self.l.classify();
        if self.order == 0 {
            let mut i = self.l.smelters.len();
            for y in 0..self.l.h {
                for x in 0..self.l.w {
                    if self.l.belt(x, y).is_some() {
                        if let Class::Feed(_) = class[(y * self.l.w + x) as usize] {
                            watch.push((i, x, y));
                        }
                        i += 1;
                    }
                }
            }
        }
        if self.out == Outside::Belt {
            for j in 0..m.feeds.len() {
                let f = m.feeds[j].clone();
                let Part::Track { speed, .. } = m.parts[f.port] else { unreachable!() };
                m.parts.push(Part::Track { speed, exit: Exit::Into { cell: f.port, side: f.side }, aligned: !f.side });
                order.push(m.parts.len() - 1);
                m.feeds[j].port = m.parts.len() - 1;
                m.feeds[j].side = false;
            }
        }
        let s = m.start(order);
        Live { m, s, watch }
    }
    /// First tick at which a feed belt holds silicon, and that belt.
    pub fn leak(&self, ticks: u64) -> Option<(u64, i32, i32)> {
        let mut v = self.start();
        for t in 1..=ticks {
            v.m.step(&mut v.s);
            for &(i, x, y) in &v.watch {
                if let Cell::Belt { items, len, .. } = v.s.cells[i] {
                    if items[..len as usize].iter().any(|a| a.0 == Item::Silicon) {
                        return Some((t, x, y));
                    }
                }
            }
        }
        None
    }
    /// Silicon made in the last half of the run, or None after a leak or fault.
    pub fn made(&self, ticks: u64) -> Option<u64> {
        let mut v = self.start();
        let mut n = 0;
        for t in 1..=ticks {
            let r = v.m.step(&mut v.s);
            if v.s.fault {
                return None;
            }
            if t > ticks / 2 {
                n += r.silicon;
            }
        }
        Some(n)
    }
    pub fn works(&self, ticks: u64) -> bool {
        let k = self.l.smelters.len() as u64;
        self.leak(ticks.min(4000)).is_none() && self.made(ticks).map_or(false, |n| n + k >= k * (ticks - ticks / 2) / 40)
    }
}

pub struct Rng(pub u64);
impl Rng {
    pub fn below(&mut self, n: usize) -> usize {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        ((self.0 >> 20) % n as u64) as usize
    }
}

/// Random designs over one drawn layout. Prints the working ones found and,
/// for the others, which belt took silicon first and when.
pub fn search(rows: &[String], out: Outside, secs: f64, seed: u64) {
    let mut base = parse(rows);
    let ins = inlets(&base).expect("two inlets each");
    assert!(base.auto_power() && base.power().0.iter().all(|&p| p));
    let start = std::time::Instant::now();
    let results: Vec<_> = std::thread::scope(|sc| {
        let hs: Vec<_> = (0..4u64)
            .map(|t| {
                let (base, ins) = (&base, &ins);
                sc.spawn(move || {
                    let mut g = Rng(seed * 1000 + t + 1);
                    let (mut tried, mut good, mut first) = (0u64, vec![], std::collections::BTreeMap::new());
                    let mut latest = (0u64, 0, 0);
                    while start.elapsed().as_secs_f64() < secs {
                        let mut l = base.clone();
                        let mut rates = vec![];
                        l.inlets.clear();
                        for p in ins {
                            let b = g.below(2);
                            for (q, item) in [(p[b], Item::Coal), (p[1 - b], Item::Sand)] {
                                let ti = g.below(2) == 1;
                                let (rot, _) = l.belt(q.0, q.1).unwrap();
                                l.set(q.0, q.1, T::Belt { rot, ti });
                                l.inlets.push((q.0, q.1, item));
                                // one item each d ticks: d >= 12 plain, 6 titanium; need 40 coal, 20 sand
                                let lo = if ti { 6 } else { 12 };
                                let hi = if item == Item::Coal { 40 } else { 20 };
                                let d = lo + g.below(hi - lo + 1);
                                rates.push(if g.below(4) == 0 { (1, lo as u64) } else { (1, d as u64) });
                            }
                        }
                        let d = Design { l, rates, out, order: 0 };
                        tried += 1;
                        match d.leak(3000) {
                            Some(x) => {
                                *first.entry((x.1, x.2)).or_insert(0u64) += 1;
                                latest = latest.max(x);
                            }
                            None => {
                                if d.works(40000) {
                                    good.push(d);
                                }
                            }
                        }
                    }
                    (tried, good, first, latest)
                })
            })
            .collect();
        hs.into_iter().map(|h| h.join().unwrap()).collect()
    });
    let tried: u64 = results.iter().map(|r| r.0).sum();
    let mut first = std::collections::BTreeMap::new();
    for r in &results {
        for (k, v) in &r.2 {
            *first.entry(*k).or_insert(0u64) += v;
        }
    }
    let good: Vec<&Design> = results.iter().flat_map(|r| &r.1).collect();
    println!("{:?}: tried {}, working {}, first leak at (x,y): {:?}, latest {:?}", out, tried, good.len(), first, results.iter().map(|r| r.3).max().unwrap());
    if let Some(d) = good.first() {
        for (i, r) in d.l.inlets.iter().zip(&d.rates) {
            println!("   inlet {},{} {:?} titanium={} {}/{} per tick", i.0, i.1, i.2, d.l.belt(i.0, i.1).unwrap().1, r.0, r.1);
        }
        println!("   links {:?}", d.l.links);
    }
}

/// The 3-wide pattern: n periods of 9 columns, 4 smelters each, after a first
/// column holding the left inlet of the first smelter.
pub fn pattern(n: usize) -> Vec<String> {
    let mut r = vec!["}".to_string(), ".".to_string(), ".".to_string()];
    for i in 0..n {
        let last = i + 1 == n;
        r[0] += if last { "##^V##^V." } else { "##^V##^V}" };
        r[1] += "########.";
        r[2] += "A}##AA##{";
    }
    r
}

/// Per inlet of a period: coal?, titanium?, ticks per item. Offsets in the
/// period, the left inlet of a period being the one drawn at its column 0.
pub const PLACES: [(i32, i32); 8] = [(0, 2), (1, 0), (2, 0), (4, 2), (5, 0), (6, 0), (8, 2), (9, 0)];

pub fn periodic(n: usize, c: &[(bool, bool, u64); 8], out: Outside, order: u64) -> Option<Design> {
    let mut l = parse(&pattern(n));
    let mut rates = vec![];
    for i in 0..n as i32 {
        for (p, &(coal, ti, d)) in PLACES.iter().zip(c) {
            let q = (p.0 + 9 * i, p.1);
            let (rot, _) = l.belt(q.0, q.1)?;
            l.set(q.0, q.1, T::Belt { rot, ti });
            l.inlets.push((q.0, q.1, if coal { Item::Coal } else { Item::Sand }));
            rates.push((1, d));
        }
    }
    if !l.auto_power() || !l.power().0.iter().all(|&p| p) || l.power().1 > 0 {
        return None;
    }
    Some(Design { l, rates, out, order })
}

/// Look for a period design that works for one period and every tile order
/// tried, then for more periods; prefer little coal and sand.
pub fn hunt_periodic(secs: f64, seed: u64) {
    let start = std::time::Instant::now();
    let found: Vec<([(bool, bool, u64); 8], f64)> = std::thread::scope(|sc| {
        let hs: Vec<_> = (0..4u64)
            .map(|t| {
                sc.spawn(move || {
                    let mut g = Rng(seed * 77 + t + 1);
                    let mut v = vec![];
                    // smelters own places (0,1) (2,3) (4,5) (6,7)
                    let own = [(0, 1), (2, 3), (4, 5), (6, 7)];
                    while start.elapsed().as_secs_f64() < secs {
                        let mut c = [(false, false, 12u64); 8];
                        for (a, b) in own {
                            let coal_a = g.below(2) == 0;
                            for (i, coal) in [(a, coal_a), (b, !coal_a)] {
                                let ti = g.below(2) == 1;
                                let lo = if ti { 6 } else { 12 };
                                let hi = if coal { 38 } else { 19 };
                                c[i] = (coal, ti, (lo + g.below(hi - lo + 1)) as u64);
                            }
                        }
                        let ok = [Outside::Burst, Outside::Belt].iter().all(|&o| {
                            periodic(1, &c, o, 0).map_or(false, |d| d.leak(2000).is_none() && d.works(20000))
                                && (1..=6).all(|s| periodic(1, &c, o, s * 7919).map_or(false, |d| d.works(8000)))
                        });
                        if ok {
                            let use_: f64 = c.iter().map(|x| 1.0 / x.2 as f64 / if x.0 { 0.025 } else { 0.05 }).sum::<f64>() / 8.0;
                            v.push((c, use_));
                        }
                    }
                    v
                })
            })
            .collect();
        hs.into_iter().flat_map(|h| h.join().unwrap()).collect()
    });
    let mut found = found;
    found.sort_by(|a, b| a.1.partial_cmp(&b.1).unwrap());
    println!("{} period designs work with both feeders and 7 tile orders", found.len());
    let mut shown = 0;
    for (c, u) in &found {
        let long = [Outside::Burst, Outside::Belt].iter().all(|&o| periodic(14, c, o, 0).map_or(false, |d| d.works(40000)));
        if long {
            for o in [Outside::Burst, Outside::Belt] {
                let v: Vec<_> = [1usize, 2, 14].iter().map(|&n| crate::forever::forever(&periodic(n, c, o, 0).unwrap(), 3_000_000)).collect();
                println!("    for ever, {:?}, 1/2/14 periods: {:?}", o, v);
            }
            println!("  supply/use {:.3}, 14 periods ok: {:?}", u, c);
            shown += 1;
            if shown == 5 {
                break;
            }
        }
    }
}
