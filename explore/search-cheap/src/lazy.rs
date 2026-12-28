//! Branch and bound by simulation. A print starts with every tile open. It is simulated until something asks an open
//! tile whether it takes an item (or, a junction, whether it is there); only then the tile's type is chosen, in every
//! way that the money and the static filter allow. If a run fails before that, no choice for the open tiles can
//! change it, so they are all excluded at once. Outlets are open in the same way.
//!
//! What acts without being asked is decided before any run: the port blocks, unloaders (they take from smelters by
//! themselves), the target of a bridge or phase conveyor and which open tiles link to an unlinked end (it doesn't hand out on
//! those sides), and everything beside a plastanium conveyor (its role comes from its surroundings).
use crate::{judge::{self, Verdict, STAGES}, *};
use std::sync::atomic::{AtomicBool, AtomicI32};
use touch::Block;

#[derive(Clone)]
struct Part {
    geo: usize,
    ports: [(u8, u8); 2],
    /// A linked bridge as an inlet is fed by a bridge outside.
    bridged: bool,
    /// Smelters without power.
    dark: u32,
    t: Vec<T>,
    dom: Vec<Vec<T>>,
    /// Whom an open tile refuses, whatever it will be (`touch::Place::refuses`).
    refuses: Vec<u8>,
    /// Items that a belt or router took for sure, when it was still empty.
    had: Vec<u8>,
    yes: u64,
    no: u64,
    /// Titanium outside, once the first outlet is chosen.
    fast: Option<bool>,
    stage: usize,
    setting: usize,
}

struct Env<'a> { gs: &'a [Geo], high: &'a AtomicI32, rate: [f64; 2], plain: bool, leaks: bool, fixed: i32, order: u64, prop: bool, strict: bool, plainout: bool, need: usize, stages: usize }

impl Env<'_> {
    fn spent(&self, p: &Part) -> i32 {
        let nodes = p.t.iter().filter(|x| **x == Node).count() as i32;
        self.fixed + 8 * self.gs[p.geo].dist.len() as i32 + p.t.iter().map(|x| x.cost()).sum::<i32>() + 8 * (nodes - 1).max(0)
    }
    fn alive(&self, p: &Part) -> bool {
        let left = self.high.load(Relaxed) - self.spent(p);
        let g = &self.gs[p.geo];
        if left < 0 || !p.t.iter().any(|x| matches!(x, Wild | Inert | Node)) || !links_ok(&p.t) { return false; }
        // A node matters only to a junction beside it.
        if p.t.iter().enumerate().any(|(j, x)| *x == Node && !g.side[j].iter().any(|c| matches!(c, Some(Cell::Mover(m)) if matches!(p.t[*m as usize], Wild | Junction)))) { return false; }
        let lifts = left >= 55 && p.dom.iter().zip(&p.t).any(|(d, x)| *x == Wild && d.iter().any(|y| matches!(y, Unloader(_))));
        if possible(g, &p.t, p.ports, left, lifts, p.no, &p.refuses, self.strict, self.leaks, self.need).is_none() { return false; }
        // A belt or router with an item that can't get from there to where it is used is blocked for ever: like an empty tile, but not for free.
        !self.strict || (0..p.t.len()).all(|j| (0..3u8).all(|i| p.had[j] >> i & 1 == 0 || {
            let mut f = Flood::new(g, &p.t, i, p.ports, left);
            f.lifts = lifts;
            f.no = &p.refuses;
            f.push(j as u8, 4, 0);
            f.run();
            if i == SILICON { f.exits & !p.no != 0 } else { f.smelters != 0 }
        }))
    }
    /// Does type x at tile j never take anything from side asks / 2 (asks odd: from a belt)?
    fn refuse(&self, geo: usize, j: usize, x: T, asks: usize) -> bool {
        let (d, belt) = ((asks / 2) as u8, asks % 2 == 1);
        match x {
            Inert | Node | Unloader(_) | Span(_, 99) => true,
            Belt(2, r) => r == d || !belt && r != (d + 2) % 4,
            Belt(_, r) => r == d,
            Span(_, to) => toward(&self.gs[geo], j, to as usize) == d,
            _ => false,
        }
    }
    /// Every type for tile j.
    fn split(&self, p: &Part, j: usize, only: &dyn Fn(T) -> bool, out: &mut Vec<Part>) { self.split_for(p, j, None, only, out) }
    /// `asked`: an item, and by whom, if that led to the choice.
    fn split_for(&self, p: &Part, j: usize, asked: Option<(usize, usize)>, only: &dyn Fn(T) -> bool, out: &mut Vec<Part>) {
        let left = self.high.load(Relaxed) - self.spent(p);
        for &x in &p.dom[j] {
            if x.cost() > left || !only(x) { continue; }
            let mut q = p.clone();
            q.t[j] = x;
            q.dom[j] = vec![];
            if let Some((asks, item)) = asked { if asks < 8 && matches!(x, Belt(0..=2, _) | Router) && !self.refuse(p.geo, j, x, asks) { q.had[j] |= 1 << item; } }
            if self.alive(&q) { out.push(q); }
        }
    }
    /// The choices that can't wait. True if there was one.
    fn first(&self, p: &Part, out: &mut Vec<Part>) -> bool {
        let g = &self.gs[p.geo];
        for i in 0..2 {
            let (j, s) = (p.ports[i].0 as usize, p.ports[i].1);
            if p.t[j] == Wild {
                self.split(p, j, &|x| (0..2).all(|m| p.ports[m].0 as usize != j || port_ok(x, p.ports[m].1, self.rate[m], self.plain)), out);
                let mut more = vec![];
                for q in out.iter() { if matches!(q.t[j], Span(0, to) if to != 99) && !q.bridged { let mut b = q.clone(); b.bridged = true; more.push(b); } }
                out.extend(more);
                return true;
            }
            // a distributor
            if !port_ok(p.t[j], s, self.rate[i], self.plain) { return true; }
        }
        for j in 0..p.t.len() {
            if p.t[j] != Wild { continue; }
            // the target of a link
            if let Some(k) = p.t.iter().find_map(|x| match x { Span(k, to) if *to as usize == j => Some(*k), _ => None }) {
                self.split(p, j, &|x| matches!(x, Span(q, _) if q == k), out);
                return true;
            }
        }
        for j in 0..p.t.len() {
            if p.t[j] != Wild { continue; }
            if g.side[j].iter().any(|c| matches!(c, Some(Cell::Mover(m)) if matches!(p.t[*m as usize], Belt(3, _)))) {
                self.split(p, j, &|_| true, out);
                return true;
            }
        }
        let left = self.high.load(Relaxed) - self.spent(p);
        for j in 0..p.t.len() {
            if p.t[j] != Wild { continue; }
            if p.dom[j].iter().any(|x| matches!(x, Unloader(_))) {
                if left >= 55 { self.split(p, j, &|x| matches!(x, Unloader(_)), out); }
                let mut q = p.clone();
                for d in q.dom.iter_mut().take(if left >= 55 { j + 1 } else { usize::MAX }) { d.retain(|x| !matches!(x, Unloader(_))); }
                if self.alive(&q) { out.push(q); }
                return true;
            }
        }
        // links to an unlinked end
        for e in 0..p.t.len() {
            let Span(k, 99) = p.t[e] else { continue };
            for j in 0..p.t.len() {
                let link = Span(k, e as u8);
                if p.t[j] == Wild && p.dom[j].contains(&link) {
                    self.split(p, j, &|x| x == link, out);
                    let mut q = p.clone();
                    q.dom[j].retain(|x| *x != link);
                    if self.alive(&q) { out.push(q); }
                    return true;
                }
            }
        }
        false
    }
    /// Drops the types that the filter refuses for each open tile. False if one has none left.
    fn propagate(&self, p: &mut Part) -> bool {
        let left = self.high.load(Relaxed) - self.spent(p);
        for j in 0..p.t.len() {
            if p.t[j] != Wild { continue; }
            let dom = std::mem::take(&mut p.dom[j]);
            let mut keep = vec![];
            for x in dom {
                if x.cost() > left { continue; }
                p.t[j] = x;
                if self.alive(p) { keep.push(x); }
            }
            p.t[j] = Wild;
            if keep.is_empty() { return false; }
            if keep.len() == 1 { p.t[j] = keep[0]; keep.clear(); if !self.alive(p) { return false; } }
            p.dom[j] = keep;
        }
        true
    }
    /// The unfinished print and what its open tiles are: a mover, or an outlet side + 100.
    fn build(&self, p: &Part) -> (Print, Vec<usize>) {
        let g = &self.gs[p.geo];
        let mut q = design(g, &p.t, p.ports, p.yes, &((-9, -9), vec![]), p.fast == Some(true), p.bridged);
        q.tiles.pop();
        q.want = 1.5 * self.need as f64;
        for i in &mut q.inlets { i.rate = self.rate[(i.item == SAND) as usize]; }
        q.nodes.clear();
        q.frame = Some((g.w, g.h));
        let place = |(x, y): (i32, i32), unknown: bool| { let mut n = Place::new(Block::Node, x, y, 0); n.unknown = unknown; n };
        let open = |j: usize| { let mut n = place(g.movers[j], true); n.refuses = p.refuses[j]; n };
        // The placement order: smelters and movers, shuffled by `order`; the same for every type of a tile.
        let mut tiles = vec![];
        let mut what = vec![];
        let mut key: Vec<usize> = (0..g.smelters.len() + p.t.len()).collect();
        if self.order == 1 { key.reverse(); } else if self.order > 1 {
            let mut r = self.order.wrapping_mul(0x9E3779B97F4A7C15) | 1;
            for i in (1..key.len()).rev() { for _ in 0..3 { r ^= r << 13; r ^= r >> 7; r ^= r << 17; } key.swap(i, (r % (i as u64 + 1)) as usize); }
        }
        for i in key {
            if i < g.smelters.len() { let mut s = q.tiles.iter().find(|t| (t.x, t.y) == g.smelters[i]).unwrap().clone(); s.refuses = (p.dark >> i & 1) as u8; tiles.push(s); what.push(usize::MAX); continue; }
            let j = i - g.smelters.len();
            match p.t[j] {
                Wild => { tiles.push(open(j)); what.push(j); }
                Node => { tiles.push(place(g.movers[j], false)); what.push(j); }
                Inert => {}
                _ => if let Some(t) = q.tiles.iter().find(|t| (t.x, t.y) == g.movers[j]) { tiles.push(t.clone()); what.push(j); },
            }
        }
        q.tiles = tiles;
        what.extend(vec![usize::MAX; q.outside.len()]);
        for j in 0..p.t.len() { for d in 0..4 {
            let bit = j * 4 + d;
            if g.side[j][d].is_some() || p.ports.contains(&(j as u8, d as u8)) || (p.yes | p.no) >> bit & 1 == 1 { continue; }
            if matches!(p.t[j], Wild | Inert | Node) || matches!(p.t[j], Belt(0..=2, r) if r as usize != d) { continue; }
            let (x, y) = g.movers[j];
            q.outside.push(place((x + D4[d].0, y + D4[d].1), true));
            what.push(100 + bit);
        } }
        (q, what)
    }
    /// Runs on from where `p` is. The parts it falls into, or a print that works.
    fn step(&self, p: &mut Part, out: &mut Vec<Part>) -> Verdict {
        let all = judge::settings();
        let (print, what) = self.build(p);
        while p.stage < self.stages {
            let (end, budget, orders) = STAGES[p.stage];
            while p.setting < all.len() {
                let v = judge::check(&print, &all[p.setting], end, budget, orders, &mut 0);
                match v {
                    Verdict::Good => {}
                    Verdict::Touch(b, asks) => {
                        let (w, asks, item) = (what[b], asks % 16, asks / 16);
                        if w < 100 {
                            // Types that never take anything from this side stay together.
                            let group: Vec<T> = if asks < 8 { p.dom[w].iter().copied().filter(|&x| self.refuse(p.geo, w, x, asks)).collect() } else { vec![] };
                            if group.len() > 1 {
                                self.split_for(p, w, Some((asks, item)), &|x| !group.contains(&x), out);
                                let mut q = p.clone();
                                q.refuses[w] |= 1 << asks;
                                q.dom[w] = group;
                                if self.alive(&q) { out.push(q); }
                            } else { self.split_for(p, w, Some((asks, item)), &|_| true, out); }
                        } else {
                            let bit = 1u64 << (w - 100);
                            let mut q = p.clone();
                            q.no |= bit;
                            if self.alive(&q) { out.push(q); }
                            for fast in [false, true] {
                                // coal or sand would leave there
                                if item != SILICON as usize { break; }
                                // Titanium outside from k = 3 on, unless PLAINOUT=1.
                                if fast != (self.rate[0] > 4.0 && !self.plainout) { continue; }
                                let mut q = p.clone();
                                q.yes |= bit;
                                q.fast = Some(fast);
                                out.push(q);
                            }
                        }
                        return Verdict::Touch(b, asks);
                    }
                    Verdict::Bad(e) if end == 5_000 && e == "pauses, no repeat" => {}
                    Verdict::Bad(e) => return Verdict::Bad(format!("{e} at coal {} sand {} {:?}{}", all[p.setting].coal, all[p.setting].sand, all[p.setting].via, if orders > 0 { " in some order" } else { "" })),
                    Verdict::Open(e) => if orders > 0 { return Verdict::Open(format!("{e} at {:?}", all[p.setting])); }
                }
                p.setting += 1;
            }
            p.setting = 0;
            p.stage += 1;
        }
        Verdict::Good
    }
}

pub fn search(a: &[String]) {
    let n = |i: usize| a[i].parse::<i32>().unwrap();
    let (k, w, h, high) = (n(0) as usize, n(1), n(2), AtomicI32::new(n(3)));
    let on = |v: &str| std::env::var(v).is_ok();
    let number = |v: &str, d: u64| std::env::var(v).map_or(d, |x| x.parse().unwrap());
    let threads = number("THREADS", 4) as usize;
    let show = number("SHOW", 0);
    let (all, limit) = (on("ALL"), number("SECONDS", u64::MAX));
    let mut out = a.get(4).map(|f| std::fs::OpenOptions::new().create(true).append(true).open(f).unwrap());
    let start = std::time::Instant::now();
    let fixed = 55 * k as i32 + 8;
    // NEAR=design.json, FREE=n: only prints that differ from that one in at most n tiles.
    let near = std::env::var("NEAR").ok().map(|f| read(&Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap()).unwrap());
    let free = number("FREE", 3) as u32;
    let gs = if let Some(n) = &near { vec![n.0.clone()] } else { geos(w, h, k, ((n(3) - fixed).max(0) / 8) as usize) };
    let need = number("NEED", k as u64) as usize;
    let env = Env { gs: &gs, high: &high, rate: [1.5 * need as f64, 3.0 * need as f64], plain: on("PLAIN"), leaks: !on("NOLEAKS"), fixed, order: number("ORDER", 0), prop: !on("NOPROP"), strict: !on("LOOSE"), plainout: on("PLAINOUT"), need, stages: number("STAGES", 5) as usize };
    let mut jobs = vec![];
    // Which smelters have no power: any set of spare ones.
    let darks: Vec<u32> = (0u32..1 << k).filter(|m| m.count_ones() as usize <= k - need).collect();
    for (geo, g) in gs.iter().enumerate() {
        let dom: Vec<Vec<T>> = (0..g.movers.len()).map(|j| { let mut v = types(g, j); if v[0] == Inert { v.push(Node); } v }).collect();
        let t: Vec<T> = dom.iter().map(|d| if d[0] == Dist { Dist } else { Wild }).collect();
        let sides: Vec<(u8, u8)> = (0..g.movers.len()).flat_map(|j| (0..4).filter(|&d| g.side[j][d].is_none()).map(|d| (j as u8, d as u8)).collect::<Vec<_>>()).collect();
        for &c in &sides { for &s in &sides { if c != s {
            for &dark in &darks {
            let p = Part { geo, ports: [c, s], bridged: false, dark, t: t.clone(), dom: dom.clone(), refuses: vec![0; g.movers.len()], had: vec![0; g.movers.len()], yes: 0, no: 0, fast: None, stage: 0, setting: 0 };
            if let Some((_, known, ports)) = &near {
                let n = p.t.len();
                for m in (0u32..1 << n).filter(|m| m.count_ones() == free.min(n as u32)) {
                    // a port may move only from and to an open tile
                    if (0..2).any(|i| p.ports[i] != ports[i] && (m >> p.ports[i].0 & 1 == 0 || m >> ports[i].0 & 1 == 0)) { continue; }
                    let mut q = p.clone();
                    for j in 0..n { if m >> j & 1 == 0 { q.t[j] = known[j]; q.dom[j].clear(); } }
                    if env.alive(&q) { jobs.push(q); }
                }
                continue;
            }
            if env.alive(&p) { jobs.push(p); }
            }
        } } }
    }
    let total = jobs.len();
    // RANDOM=seed: the order of the parts (a dive for a good print within SECONDS).
    let dive = number("RANDOM", 0);
    let mut r = 88172645463325252u64 ^ dive.wrapping_mul(0x9E3779B97F4A7C15);
    for i in (1..jobs.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; jobs.swap(i, (r % (i as u64 + 1)) as usize); }
    let pool = Mutex::new((jobs, Vec::<Part>::new()));
    let (idle, begun, cut) = (AtomicUsize::new(0), AtomicUsize::new(0), AtomicBool::new(false));
    let (runs, parts) = (AtomicU64::new(0), AtomicU64::new(0));
    let why = Mutex::new(BTreeMap::<String, u64>::new());
    let found = Mutex::new((BTreeMap::<i32, [u64; 2]>::new(), &mut out));
    std::thread::scope(|sc| { for me in 0..threads as u64 { let mut r = r.wrapping_add(me * 7919) | 1; let (env, gs, pool, idle, begun, cut, runs, parts, why, found, high, start) = (&env, &gs, &pool, &idle, &begun, &cut, &runs, &parts, &why, &found, &high, &start); sc.spawn(move || {
        let mut stack: Vec<Part> = vec![];
        let mut fails = BTreeMap::<String, u64>::new();
        let mut waits = false;
        let mut told = 0;
        loop {
            // Every half minute: where the search is.
            if stack.len() > 1 && start.elapsed().as_secs() / 30 > told { told = start.elapsed().as_secs() / 30; let p = stack.last().unwrap(); eprintln!("{}s {} runs {} parts, {} of {total} begun, up to {}, stage {} setting {} {:?} {:?} {:?}: {}", told * 30, runs.load(Relaxed), parts.load(Relaxed), begun.load(Relaxed), high.load(Relaxed), p.stage, p.setting, p.ports, gs[p.geo].smelters, gs[p.geo].movers, text(&p.t)); }
            if start.elapsed().as_secs() > limit { cut.store(true, Relaxed); break; }
            let Some(mut p) = stack.pop().or_else(|| { let mut l = pool.lock().unwrap(); l.1.pop().or_else(|| { let q = l.0.pop(); if q.is_some() { let n = begun.fetch_add(1, Relaxed); if n % 100 == 0 { eprintln!("{n}/{total} {} runs {} parts up to {} {:.0}s", runs.load(Relaxed), parts.load(Relaxed), high.load(Relaxed), start.elapsed().as_secs_f64()); } } q }) }) else {
                if !waits { idle.fetch_add(1, Relaxed); waits = true; }
                if idle.load(Relaxed) == threads { break; }
                std::thread::sleep(std::time::Duration::from_micros(200));
                continue;
            };
            if waits { idle.fetch_sub(1, Relaxed); waits = false; }
            parts.fetch_add(1, Relaxed);
            if env.spent(&p) > high.load(Relaxed) { continue; }
            let mut new = vec![];
            if !env.first(&p, &mut new) {
                if env.prop && p.stage == 0 && p.setting == 0 && !env.propagate(&mut p) { continue; }
                // propagation may have decided a tile
                if !env.first(&p, &mut new) {
                    runs.fetch_add(1, Relaxed);
                    let t0 = std::time::Instant::now();
                    let v = env.step(&mut p, &mut new);
                    let g = &gs[p.geo];
                    if t0.elapsed().as_secs_f64() > 4.0 { eprintln!("slow {:.1}s {v:?} {:?} {:?} {:?}: {}", t0.elapsed().as_secs_f64(), p.ports, g.smelters, g.movers, text(&p.t)); }
                    match v {
                        Verdict::Touch(..) => {}
                        Verdict::Bad(e) => {
                            if show > 0 && runs.load(Relaxed) % show == 0 { eprintln!("JAM {e} {:?} yes {:?} {:?} {:?}: {}", p.ports, (0..64).filter(|b| p.yes >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>(), g.smelters, g.movers, text(&p.t)); }
                            *fails.entry(e).or_default() += 1
                        }
                        v => {
                            let cost = env.spent(&p);
                            let t: Vec<T> = p.t.iter().map(|&x| if x == Wild { Inert } else { x }).collect();
                            let (order, _) = env.build(&p);
                            let mut good = false;
                            let mut last = v.clone();
                            for node in power(g, &t).unwrap_or_default() {
                                let mut q = design(g, &t, p.ports, p.yes, &node, p.fast == Some(true), p.bridged);
                                q.want = 1.5 * need as f64;
                                for i in &mut q.inlets { i.rate = env.rate[(i.item == SAND) as usize]; }
                                let dark: Vec<(i32, i32)> = (0..k).filter(|i| p.dark >> i & 1 == 1).map(|i| g.smelters[i]).collect();
                                for t in &mut q.tiles { if dark.contains(&(t.x, t.y)) { t.refuses = 1; } if let Some(l) = &mut t.links { l.retain(|x| !dark.contains(x)); } }
                                q.tiles.sort_by_key(|x| order.tiles.iter().position(|y| (x.x, x.y) == (y.x, y.y) && y.block != Block::Node).unwrap_or(99));
                                if v == Verdict::Good { last = judge::judge(&q, 0, &mut None, &mut 0); }
                                if last == Verdict::Bad("no power".into()) { continue; }
                                q.name = format!("k{need}-{w}x{h}-cost{cost}");
                                let mut f = found.lock().unwrap();
                                println!("{} {cost} {last:?} ports {:?} exits {:?} fast {:?} bridged {} smelters {:?} movers {:?}: {}", if last == Verdict::Good { "GOOD" } else { "OPEN" }, p.ports, (0..64).filter(|b| p.yes >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>(), p.fast, p.bridged, g.smelters, g.movers, text(&t));
                                if let Some(f) = f.1.as_mut() { use std::io::Write; writeln!(f, "{}", q.json().replace('\n', " ")).unwrap(); }
                                good = last == Verdict::Good;
                                break;
                            }
                            let mut f = found.lock().unwrap();
                            f.0.entry(cost).or_default()[!good as usize] += 1;
                            if good && !all { high.fetch_min(cost, Relaxed); }
                            if !good { *fails.entry(format!("end: {last:?}")).or_default() += 1; }
                        }
                    }
                }
            }
            if dive > 0 { for i in (1..new.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; new.swap(i, (r % (i as u64 + 1)) as usize); } }
            // Others without work take the biggest parts.
            if idle.load(Relaxed) > 0 && !new.is_empty() { let n = new.len().div_ceil(2); pool.lock().unwrap().1.extend(new.drain(..n)); }
            stack.append(&mut new);
        }
        let mut ws = why.lock().unwrap();
        for (a, b) in fails { *ws.entry(a).or_default() += b; }
    }); } });
    println!("lazy k={need} with {k} smelters {w}x{h} up to {}, order {}: {} geometries, {total} port choices, {} parts, {} runs, {} in {:.0}s", n(3), env.order, gs.len(), parts.load(Relaxed), runs.load(Relaxed), if cut.load(Relaxed) { "STOPPED EARLY" } else { "complete" }, start.elapsed().as_secs_f64());
    for (c, [g, o]) in &found.lock().unwrap().0 { println!("  cost {c}: {g} good, {o} open"); }
    println!("  fails {:?}", why.lock().unwrap());
}
