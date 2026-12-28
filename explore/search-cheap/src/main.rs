//! cheap search K W H LOW HIGH [out.jsonl]   every print of K smelters in a W x H box that costs LOW..=HIGH
//! cheap lazy K W H HIGH [out.jsonl]         the cheapest prints up to HIGH, deciding a tile only when something asks it (lazy.rs)
//! cheap judge design.json...                every setting of rule R1, every order (drift)
//! Environment: PLAIN=1 plain conveyors may be inlets above 4/s; NOLEAKS=1 without the filter for outlets
//! that surely leak; ORDERS=n placement orders tried (default: all with up to 5 updating blocks, else 30);
//! BRUTE=1 no static filter; LIST=1 prints the static candidates and doesn't simulate; THREADS=n.
mod flood;
mod geo;
mod judge;
mod lazy;
pub use flood::*;
pub use geo::*;
pub use touch::{COAL, D4, SAND, SILICON};
use geo::T::*;
use judge::Verdict;
use touch::{print::{Inlet, Outlet, Print}, Block, Place};
use std::collections::BTreeMap;
use std::sync::{atomic::{AtomicU64, AtomicUsize, Ordering::Relaxed}, Mutex};

/// Which block may be the inlet of a rate, fed from side s.
fn port_ok(t: T, s: u8, rate: f64, plain: bool) -> bool {
    if rate > 11.0 { return matches!(t, Wild | Span(1, _)); }
    match t { Belt(0, r) => r != s && (rate <= 4.0 || plain), Belt(_, r) => r != s, Unloader(_) | Inert | Node => false, _ => true }
}

/// The optimistic check. Some(exits silicon can use) if every smelter can get both items and get rid of its silicon.
fn feasible(g: &Geo, t: &[T], ports: [(u8, u8); 2], cap: i32, use_leaks: bool) -> Option<u64> { possible(g, t, ports, cap, cap >= 55, 0, &[], false, use_leaks, g.smelters.len()) }
/// `lifts`: open tiles may be unloaders; `no`: sides that are no outlets.
fn possible(g: &Geo, t: &[T], ports: [(u8, u8); 2], cap: i32, lifts: bool, no: u64, refuses: &[u8], strict: bool, use_leaks: bool, need: usize) -> Option<u64> {
    if brute() {
        // Every edge side that isn't an inlet, for blocks that could hand something out there.
        return Some((0..t.len()).flat_map(|j| (0..4u8).map(move |d| (j as u8, d))).filter(|&(j, d)| g.side[j as usize][d as usize].is_none() && !ports.contains(&(j, d))
            && match t[j as usize] { Belt(0..=2, r) => r == d, Inert => false, _ => true }).fold(0, |a, (j, d)| a | 1 << (j * 4 + d))).filter(|e| *e != 0);
    }
    let all = (1u32 << g.smelters.len()) - 1;
    // smelters that may work; `need` of them must
    let mut ok = all;
    let (mut used, mut seen) = (0u32, [0u32; 3]);
    let mark = |f: &Flood, used: &mut u32| for (j, x) in f.seen.iter().enumerate() { if *x != 0 { *used |= 1 << j; } };
    for (item, p) in [(COAL, ports[0]), (SAND, ports[1])] {
        let mut f = Flood::new(g, t, item, ports, cap);
        f.lifts = lifts;
        f.no = refuses;
        if matches!(t[p.0 as usize], Span(..)) { f.push(p.0, 4, 0) } else { f.enter(p.0, (p.1 + 2) % 4, 0, true) }
        f.run();
        ok &= f.smelters;
        if (ok.count_ones() as usize) < need { return None; }
        mark(&f, &mut used);
        mark(&f, &mut seen[item as usize]);
    }
    let mut exits = 0;
    let mut each = vec![];
    for s in 0..g.smelters.len() {
        let mut f = Flood::new(g, t, SILICON, ports, cap);
        f.lifts = lifts;
        f.no = refuses;
        for i in 0..g.touch[s].len() { let (j, d) = g.touch[s][i]; f.enter(j, (d + 2) % 4, 0, false); }
        f.lift(s as u8);
        f.run();
        f.exits &= !no;
        if f.exits == 0 { ok &= !(1 << s); if (ok.count_ones() as usize) < need { return None; } }
        exits |= f.exits;
        each.push(f.exits);
        mark(&f, &mut used);
        mark(&f, &mut seen[SILICON as usize]);
    }
    if use_leaks {
        let l = (0..64u32).filter(|&b| exits >> b & 1 == 1 && leaks(g, t, ports, &seen, ((b / 4) as u8, (b % 4) as u8))).fold(0u64, |a, b| a | 1 << b);
        for (s, e) in each.iter().enumerate() { if e & !l == 0 { ok &= !(1 << s); } }
        if (ok.count_ones() as usize) < need { return None; }
        exits &= !l;
    }
    if strict && t.iter().enumerate().any(|(j, x)| match *x {
        // Of the sorters that send the same of the items that can come straight on, only the first is tried.
        Sorter(i, inv) => {
            let comes = (0..3).filter(|&i| seen[i] >> j & 1 == 1).fold(0u8, |a, i| a | 1 << i);
            let on = |i: u8, inv: bool| comes & (if inv { !(1u8 << i) } else { if i == 3 { 0 } else { 1 << i } });
            let me = i * 2 + inv as u8;
            (0..me).any(|o| on(o / 2, o % 2 == 1) == on(i, inv))
        }
        // A belt that nothing ever leaves: it fills up with three items, then it is an empty tile that costs money.
        Belt(0..=2, r) => match g.side[j][r as usize] {
            None => no >> (j * 4 + r as usize) & 1 == 1 || ports.contains(&(j as u8, r)),
            Some(Cell::Smelter(_)) => (seen[COAL as usize] | seen[SAND as usize]) >> j & 1 == 0,
            Some(Cell::Mover(m)) => match t[m as usize] { Inert | Node | Span(_, 99) | Unloader(_) => true, Belt(_, q) => q == (r + 2) % 4, _ => false },
            Some(Cell::Inert) => true,
        },
        _ => false,
    }) { return None; }
    // A block that no item can enter costs more than the empty tile it is equal to.
    if !dear() && t.iter().enumerate().any(|(j, x)| match *x {
        Wild | Inert | Node => false,
        _ if used >> j & 1 == 0 => true,
        // A sorter set to an item that never comes is a sorter set to nothing.
        Sorter(i, _) if i < 3 => seen[i as usize] >> j & 1 == 0,
        // An armored conveyor without a block at its sides that it would refuse is a titanium one.
        Belt(2, r) => [1, 3].iter().all(|e| match g.side[j][((r + e) % 4) as usize] {
            None | Some(Cell::Inert) => true,
            Some(Cell::Smelter(_)) => false,
            Some(Cell::Mover(m)) => matches!(t[m as usize], Belt(0..=2, _) | Inert | Node),
        }),
        _ => false,
    }) { return None; }
    Some(exits)
}

/// BRUTE=1: no static filter at all, to check it.
/// KEEPDEAR=1: keep prints with a block that a cheaper one (or nothing) could replace without a difference.
fn dear() -> bool {
    static B: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *B.get_or_init(|| std::env::var("KEEPDEAR").is_ok())
}
fn brute() -> bool {
    static B: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *B.get_or_init(|| std::env::var("BRUTE").is_ok())
}

struct Search<'a> { g: &'a Geo, ports: [(u8, u8); 2], low: i32, high: i32, leaks: bool }
impl Search<'_> {
    /// Fail first: before each choice drop the types that `feasible` or the budget refuses, then fill the tile with the fewest left.
    fn go(&self, mut dom: Vec<(usize, Vec<T>)>, t: &mut Vec<T>, spent: i32, f: &mut dyn FnMut(&[T], u64, i32)) {
        if dom.is_empty() {
            if spent >= self.low && t.contains(&Inert) { if let Some(e) = feasible(self.g, t, self.ports, 0, self.leaks) { f(t, e, spent); } }
            return;
        }
        loop {
            let mut fell = false;
            for i in 0..dom.len() {
                // An inert tile must be left for the node.
                let last = !t.contains(&Inert) && !dom.iter().enumerate().any(|(m, d)| m != i && d.1.contains(&Inert));
                let least: i32 = dom.iter().enumerate().filter(|(m, _)| *m != i).map(|(_, d)| d.1.iter().map(|x| x.cost()).min().unwrap()).sum();
                let top = dom.iter().enumerate().filter(|(m, _)| *m != i).map(|(_, d)| d.1.iter().map(|x| x.cost()).min().unwrap()).max().unwrap_or(0);
                let (j, mut v) = (dom[i].0, std::mem::take(&mut dom[i].1));
                let n = v.len();
                v.retain(|&x| {
                    let left = self.high - spent - least - x.cost();
                    if left < 0 || last && x != Inert { return false; }
                    t[j] = x;
                    links_ok(t) && feasible(self.g, t, self.ports, left + top, self.leaks).is_some()
                });
                t[j] = Wild;
                if v.is_empty() { return; }
                fell |= v.len() < n && v.len() == 1;
                dom[i].1 = v;
            }
            if !fell { break; }
        }
        let best = (0..dom.len()).min_by_key(|&i| dom[i].1.len()).unwrap();
        let (j, v) = dom.swap_remove(best);
        for x in v { t[j] = x; self.go(dom.clone(), t, spent + x.cost(), f); }
        t[j] = Wild;
    }
}

/// The nodes that reach every smelter and phase conveyor; `None` if the box would not be tight.
fn power(g: &Geo, t: &[T]) -> Option<Vec<((i32, i32), Vec<(i32, i32)>)>> {
    let which = if t.contains(&Node) { Node } else { Inert };
    let inert: Vec<(i32, i32)> = (0..t.len()).filter(|&j| t[j] == which).map(|j| g.movers[j]).collect();
    let full = |n: (i32, i32)| {
        let edge = |on: &dyn Fn(i32, i32) -> bool| g.smelters.iter().any(|&(x, y)| on(x, y) || on(x + 1, y + 1)) || (0..t.len()).any(|j| !matches!(t[j], Inert | Node) && on(g.movers[j].0, g.movers[j].1)) || on(n.0, n.1);
        edge(&|x, _| x == 0) && edge(&|_, y| y == 0) && edge(&|x, _| x == g.w - 1) && edge(&|_, y| y == g.h - 1)
    };
    let tight: Vec<(i32, i32)> = inert.iter().copied().filter(|&n| full(n)).collect();
    if tight.is_empty() { return None; }
    Some(tight.into_iter().map(|n| {
        let near = |x: i32, y: i32, s: i32| (n.0 >= x - 1 && n.0 <= x + s && n.1 >= y && n.1 < y + s) || (n.1 >= y - 1 && n.1 <= y + s && n.0 >= x && n.0 < x + s);
        let mut l: Vec<(i32, i32)> = g.smelters.iter().copied().filter(|&(x, y)| !near(x, y, 2)).collect();
        for (j, x) in t.iter().enumerate() { if let Span(1, to) = x { if *to != 99 && !near(g.movers[j].0, g.movers[j].1, 1) { l.push(g.movers[j]); } } }
        (n, l)
    }).collect())
}

/// The design as sim2 (and tests/fixtures/banks) writes it. An unlinked bridge as an inlet is fed by a bridge outside.
fn design(g: &Geo, t: &[T], ports: [(u8, u8); 2], exits: u64, node: &((i32, i32), Vec<(i32, i32)>), fast: bool, bridged: bool) -> Print {
    let k = g.smelters.len();
    let mut p = Print { want: 1.5 * k as f64, ..Print::default() };
    for &(x, y) in &g.smelters { p.tiles.push(Place::new(Block::Smelter, x, y, 0)); }
    for (j, &x) in t.iter().enumerate() {
        let (b, r, item, to) = match x {
            Belt(b, r) => ([Block::Conveyor, Block::Titanium, Block::Armored, Block::Plastanium][b as usize], r, 3, 99),
            Junction => (Block::Junction, 0, 3, 99),
            Span(k, to) => (if k == 0 { Block::Bridge } else { Block::Phase }, 0, 3, to),
            Sorter(i, inv) => (if inv { Block::InvertedSorter } else { Block::Sorter }, 0, i, 99),
            Router => (Block::Router, 0, 3, 99),
            Dist => if g.dist.iter().any(|d| d[0] == j as u8) { (Block::Distributor, 0, 3, 99) } else { continue },
            Gate(u) => (if u { Block::Underflow } else { Block::Overflow }, 0, 3, 99),
            Unloader(i) => (Block::Unloader, 0, i, 99),
            Inert | Node | Wild => continue,
        };
        let mut q = Place::new(b, g.movers[j].0, g.movers[j].1, r as usize);
        if item < 3 { q.item = Some(item); }
        if to != 99 { q.to = Some(g.movers[to as usize]); }
        p.tiles.push(q);
    }
    let mut n = Place::new(Block::Node, node.0.0, node.0.1, 0);
    n.links = Some(node.1.clone());
    p.tiles.push(n);
    p.nodes.push(node.0);
    for (i, &(j, d)) in ports.iter().enumerate() {
        let ((mut x, mut y), d) = (g.movers[j as usize], d as usize);
        if t[j as usize] == Span(0, 99) || bridged && matches!(t[j as usize], Span(0, _)) {
            let mut q = Place::new(Block::Bridge, x + 2 * D4[d].0, y + 2 * D4[d].1, (d + 2) % 4);
            q.to = Some((x, y));
            (x, y) = (q.x, q.y);
            p.outside.push(q);
        }
        p.inlets.push(Inlet { item: [COAL, SAND][i], x, y, from: d, rate: [1.5, 3.0][i] * k as f64 });
    }
    for j in 0..t.len() { for d in 0..4 { if exits >> (j * 4 + d) & 1 == 1 {
        let (x, y) = g.movers[j];
        if fast {
            let (x, y) = (x + D4[d].0, y + D4[d].1);
            p.outside.push(Place::new(Block::Titanium, x, y, d));
            p.outlets.push(Outlet { x, y, side: d });
        } else { p.outlets.push(Outlet { x, y, side: d }); }
    } } }
    p
}

/// Placement orders of the blocks that update; the others go last.
fn orders(p: &Print) -> Vec<Vec<usize>> {
    let (up, rest): (Vec<usize>, Vec<usize>) = (0..p.tiles.len()).partition(|&i| p.tiles[i].block.updates());
    let want = std::env::var("ORDERS").ok().map(|x| x.parse::<usize>().unwrap());
    let mut out = vec![up.clone()];
    if up.len() <= 5 && want.is_none() {
        out = vec![vec![]];
        for &i in &up { out = out.iter().flat_map(|o| (0..=o.len()).rev().map(move |j| { let mut v = o.clone(); v.insert(j, i); v })).collect(); }
    } else {
        let mut r = 88172645463325252u64;
        while out.len() < want.unwrap_or(30) {
            let mut v = up.clone();
            if out.len() == 1 { v.reverse(); } else { for i in (1..v.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; v.swap(i, (r % (i as u64 + 1)) as usize); } }
            out.push(v);
        }
    }
    out.iter_mut().for_each(|o| o.extend(&rest));
    out
}

fn text(t: &[T]) -> String { t.iter().map(|x| format!("{x:?}")).collect::<Vec<_>>().join(" ").replace(", ", ",") }

fn search(a: &[String]) {
    let n = |i: usize| a[i].parse::<i32>().unwrap();
    let (k, w, h, low, high) = (n(0) as usize, n(1), n(2), n(3), n(4));
    let on = |v: &str| std::env::var(v).is_ok();
    let (plain, use_leaks, list, timing) = (on("PLAIN"), !on("NOLEAKS"), on("LIST"), on("TIMING"));
    let threads = std::env::var("THREADS").map_or(4, |x| x.parse().unwrap());
    let out = a.get(5).map(|f| Mutex::new(std::fs::OpenOptions::new().create(true).append(true).open(f).unwrap()));
    let start = std::time::Instant::now();
    let fixed = 55 * k as i32 + 8;
    let rate = [1.5 * k as f64, 3.0 * k as f64];
    let gs: Vec<Geo> = geos(w, h, k, ((high - fixed).max(0) / 8) as usize);
    let mut jobs = vec![];
    for (i, g) in gs.iter().enumerate() {
        let ports: Vec<(u8, u8)> = (0..g.movers.len()).flat_map(|j| (0..4).filter(|&d| g.side[j][d].is_none()).map(|d| (j as u8, d as u8)).collect::<Vec<_>>()).collect();
        for &c in &ports { for &s in &ports { if c != s { jobs.push((i, [c, s])); } } }
    }
    let mut r = 88172645463325252u64;
    for i in (1..jobs.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; jobs.swap(i, (r % (i as u64 + 1)) as usize); }
    let (next, total) = (AtomicUsize::new(0), jobs.len());
    // per cost: static candidates, with outlets chosen, good, open
    let count = Mutex::new(BTreeMap::<i32, [u64; 4]>::new());
    let why = Mutex::new(BTreeMap::<String, u64>::new());
    let (loose, dark, stat) = (AtomicU64::new(0), AtomicU64::new(0), AtomicU64::new(0));
    // One static candidate: every choice of outlets, every placement order.
    let simulate = |gi: usize, ports: [(u8, u8); 2], t: &[T], exits: u64, spent: i32, mine: &mut BTreeMap<i32, [u64; 4]>, fails: &mut BTreeMap<String, u64>| {
        let g = &gs[gi];
        let cost = spent + fixed + 8 * g.dist.len() as i32;
        let c = mine.entry(cost).or_default();
        stat.fetch_add(1, Relaxed);
        c[0] += 1;
        if list { println!("{cost} ports {ports:?} smelters {:?} movers {:?} exits {exits:b}: {}", g.smelters, g.movers, text(t)); return; }
        let Some(nodes) = power(g, t) else { loose.fetch_add(1, Relaxed); return };
        let bits: Vec<u32> = (0..64).filter(|&b| exits >> b & 1 == 1).collect();
        // Per placement order: a refused choice of outlets (big), those of them that anything went through (small), and whether they were
        // titanium. A choice between the two runs the same way, since an outlet that takes nothing leaves no trace.
        let mut failed: Vec<Vec<(u64, u64, usize)>> = vec![];
        let mut sets: Vec<u64> = (1u64..1 << bits.len()).collect();
        sets.sort_by_key(|m| std::cmp::Reverse(m.count_ones()));
        let linked = ports.iter().any(|p| matches!(t[p.0 as usize], Span(0, to) if to != 99));
        for m in sets {
            let e: u64 = bits.iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|(_, &b)| 1u64 << b).sum();
            c[1] += 1;
            if !linked && !failed.is_empty() && failed.iter().all(|f| f.iter().any(|&(big, small, _)| small == 0 && m & !big == 0)) { continue; }
            // The nodes are alike but for power, so take the first that reaches everything.
            let Some(node) = nodes.iter().find(|n| { let p = design(g, t, ports, e, n, false, false); p.world(&touch::Options { via: touch::Via::Belt, ..Default::default() }).is_ok_and(|w| w.powered().iter().all(|&x| x)) }) else { dark.fetch_add(1, Relaxed); continue };
            'variant: for (vi, (fast, bridged)) in [(false, false), (true, false), (false, true), (true, true)].into_iter().enumerate() {
                // a linked bridge as an inlet may also be fed by a bridge outside
                if bridged && !ports.iter().any(|p| matches!(t[p.0 as usize], Span(0, to) if to != 99)) { continue; }
                if fast && rate[0] < 4.0 { continue; }
                let p = design(g, t, ports, e, node, fast, bridged);
                let mut hint = None;
                let all = orders(&p);
                failed.resize(all.len(), vec![]);
                for (oi, o) in all.iter().enumerate() {
                    if failed[oi].iter().any(|&(big, small, f)| m & !big == 0 && small & !m == 0 && (f == vi || small == 0 && f / 2 == vi / 2)) { continue; }
                    let mut q = p.clone();
                    q.tiles = o.iter().map(|&i| p.tiles[i].clone()).collect();
                    let t0 = std::time::Instant::now();
                    let mut used = u64::MAX;
                    let v = judge::judge(&q, 2000, &mut hint, &mut used);
                    if t0.elapsed().as_secs_f64() > 5.0 { eprintln!("slow {:.1}s {v:?} cost {cost} fast {fast} bridged {bridged} ports {ports:?} exits {e:b} smelters {:?} movers {:?}: {}", t0.elapsed().as_secs_f64(), g.smelters, g.movers, text(t)); }
                    if timing { if let Verdict::Bad(x) = &v { *fails.entry(format!("us {x}")).or_default() += t0.elapsed().as_micros() as u64; } }
                    match v {
                        Verdict::Bad(x) => {
                            *fails.entry(x).or_default() += 1;
                            // from outlets of this choice to bits of m
                            let small = if used == u64::MAX { m } else { (0..bits.len()).filter(|&i| m >> i & 1 == 1).enumerate().filter(|(n, _)| used >> n & 1 == 1).fold(0, |a, (_, i)| a | 1 << i) };
                            failed[oi].push((m, small, vi));
                        }
                        _ => {
                            let good = v == Verdict::Good;
                            c[if good { 2 } else { 3 }] += 1;
                            q.name = format!("k{k}-{w}x{h}-cost{cost}");
                            println!("{} {cost} {v:?} fast {fast} bridged {bridged} ports {ports:?} exits {:?} smelters {:?} movers {:?}: {}", if good { "GOOD" } else { "OPEN" }, (0..64).filter(|b| e >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>(), g.smelters, g.movers, text(t));
                            if let Some(f) = &out { use std::io::Write; writeln!(f.lock().unwrap(), "{}", q.json().replace("\n", " ")).unwrap(); }
                            if good { break 'variant; }
                        }
                    }
                }
            }
        }
    };
    // Threads without a job of their own take candidates from the others.
    let pool = Mutex::new(Vec::<(usize, [(u8, u8); 2], Vec<T>, u64, i32)>::new());
    let (idle, waiting) = (AtomicUsize::new(0), AtomicUsize::new(0));
    std::thread::scope(|sc| { for _ in 0..threads { sc.spawn(|| {
        let mut mine = BTreeMap::<i32, [u64; 4]>::new();
        let mut fails = BTreeMap::<String, u64>::new();
        loop {
            let q = next.fetch_add(1, Relaxed);
            if q >= total { break; }
            if q % 10 == 0 { eprintln!("{q}/{total} {} static {:.0}s", stat.load(Relaxed), start.elapsed().as_secs_f64()); }
            let (gi, ports) = jobs[q];
            let g = &gs[gi];
            let dom: Vec<(usize, Vec<T>)> = (0..g.movers.len()).map(|j| (j, types(g, j).into_iter().filter(|&t| (0..2).all(|i| ports[i].0 as usize != j || port_ok(t, ports[i].1, rate[i], plain))).collect::<Vec<_>>())).collect();
            if dom.iter().any(|d| d.1.is_empty()) { continue; }
            let extra = fixed + 8 * g.dist.len() as i32;
            let s = Search { g, ports, low: low - extra, high: high - extra, leaks: use_leaks };
            let mut t = vec![Wild; g.movers.len()];
            s.go(dom, &mut t, 0, &mut |t, exits, spent| {
                if !list && idle.load(Relaxed) > 0 && waiting.load(Relaxed) < 100_000 {
                    pool.lock().unwrap().push((gi, ports, t.to_vec(), exits, spent));
                    waiting.fetch_add(1, Relaxed);
                } else { simulate(gi, ports, t, exits, spent, &mut mine, &mut fails); }
            });
        }
        idle.fetch_add(1, Relaxed);
        loop {
            let over = idle.load(Relaxed) == threads;
            let c = pool.lock().unwrap().pop();
            match c {
                Some((gi, ports, t, exits, spent)) => { waiting.fetch_sub(1, Relaxed); simulate(gi, ports, &t, exits, spent, &mut mine, &mut fails); }
                None if over => break,
                None => std::thread::sleep(std::time::Duration::from_millis(1)),
            }
        }
        let mut cs = count.lock().unwrap();
        for (a, b) in mine { let c = cs.entry(a).or_default(); for i in 0..4 { c[i] += b[i]; } }
        let mut ws = why.lock().unwrap();
        for (a, b) in fails { *ws.entry(a).or_default() += b; }
    }); } });
    println!("k={k} {w}x{h} cost {low}..={high}: {} geometries, {total} port choices, {} static, {} not tight, {} not powered, {:.0}s", gs.len(), stat.load(Relaxed), loose.load(Relaxed), dark.load(Relaxed), start.elapsed().as_secs_f64());
    for (c, [s, o, g, u]) in count.into_inner().unwrap() { println!("  cost {c}: {s} static, {o} with outlets, {g} good, {u} open"); }
    println!("  fails {:?}", why.into_inner().unwrap());
}

/// A finished print as the search sees it.
fn read(p: &Print) -> Result<(Geo, Vec<T>, [(u8, u8); 2]), String> {
    let (x0, y0) = (p.tiles.iter().map(|t| t.x).min().unwrap(), p.tiles.iter().map(|t| t.y).min().unwrap());
    let (w, h) = (p.tiles.iter().map(|t| t.x + t.block.size()).max().unwrap() - x0, p.tiles.iter().map(|t| t.y + t.block.size()).max().unwrap() - y0);
    let s: Vec<_> = p.tiles.iter().filter(|t| t.block == Block::Smelter).map(|t| (t.x - x0, t.y - y0)).collect();
    let g = geo_of(w, h, &s, &[]);
    let at = |x: i32, y: i32| g.movers.iter().position(|&m| m == (x - x0, y - y0));
    let mut t = vec![T::Inert; g.movers.len()];
    for q in p.tiles.iter().filter(|q| q.block != Block::Smelter) {
        let (item, r) = (q.item.unwrap_or(3), q.rot as u8);
        let to = q.to.and_then(|(x, y)| at(x, y)).unwrap_or(99) as u8;
        t[at(q.x, q.y).unwrap()] = match q.block {
            Block::Conveyor => T::Belt(0, r), Block::Titanium => T::Belt(1, r), Block::Armored => T::Belt(2, r), Block::Plastanium => T::Belt(3, r),
            Block::Junction => T::Junction, Block::Router => T::Router, Block::Bridge => T::Span(0, to), Block::Phase => T::Span(1, to),
            Block::Sorter => T::Sorter(item, false), Block::InvertedSorter => T::Sorter(item, true), Block::Overflow => T::Gate(false), Block::Underflow => T::Gate(true),
            Block::Unloader => T::Unloader(item), Block::Node => T::Inert, _ => return Err("another block".into()),
        };
    }
    let mut ports = [(99u8, 0u8); 2];
    for i in &p.inlets {
        let (mut c, mut from, mut port) = ((i.x, i.y), i.from, None);
        // along the supply outside
        for _ in 0..50 {
            if let Some(j) = at(c.0, c.1) { port = Some((j as u8, from as u8)); break; }
            let Some(o) = p.outside.iter().find(|o| (o.x, o.y) == c) else { break };
            match o.to { Some(to) => { from = (0..4).find(|&d| (c.0 - to.0).signum() == D4[d].0 && (c.1 - to.1).signum() == D4[d].1).unwrap(); c = to; } None => { from = (o.rot + 2) % 4; c = (c.0 + D4[o.rot].0, c.1 + D4[o.rot].1); } }
        }
        if port.is_some() && ports[(i.item == SAND) as usize].0 != 99 && ports[(i.item == SAND) as usize] != port.unwrap() && !matches!(t[port.unwrap().0 as usize], T::Span(..)) { return Err("several inlets of one item".into()); }
        if let Some(q) = port { ports[(i.item == SAND) as usize] = q; }
    }
    if ports.iter().any(|q| q.0 == 99) { return Err("an inlet of another kind".into()); }
    Ok((g, t, ports))
}

/// The filter's own check: a print that works must pass it, and so must every version of it with some tiles still open.
fn sound(p: &Print) -> String {
    let (g, t, ports) = match read(p) { Ok(x) => x, Err(e) => return e };
    let (w, h) = (g.w, g.h);
    let total: i32 = t.iter().map(|x| x.cost()).sum();
    let need = (p.want / 1.5).ceil() as usize;
    let mut bad = vec![];
    let n = t.len().min(16);
    for m in 0u32..1 << n {
        let open: Vec<T> = t.iter().enumerate().map(|(j, &x)| if m >> j & 1 == 1 { T::Wild } else { x }).collect();
        let left = total - open.iter().map(|x| x.cost()).sum::<i32>();
        if possible(&g, &open, ports, left, left >= 55, 0, &[], false, true, need).is_none() {
            // Is it only one of the "costs more than its equal" rules?
            let reach = possible(&g, &open, ports, left, left >= 55, 0, &[], false, false, need).is_some();
            bad.push((m.count_ones(), reach, text(&open)));
        }
    }
    bad.sort();
    format!("{w}x{h} need {need}: {} of {} versions refused {}", bad.len(), 1u32 << n, bad.first().map(|b| format!("ports {ports:?} passes without the leak rule: {} {}", b.1, b.2)).unwrap_or_default())
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    match a.first().map(|s| s.as_str()) {
        Some("search") => search(&a[1..]),
        Some("lazy") => lazy::search(&a[1..]),
        Some("sound") => for f in &a[1..] { println!("{f}: {}", Print::parse(&std::fs::read_to_string(f).unwrap()).map_or_else(|e| format!("{e:?}"), |p| sound(&p))); },
        Some("bench") => {
            let p = Print::parse(&std::fs::read_to_string(&a[1]).unwrap()).unwrap();
            let o = touch::Options { exact_clock: true, ..Default::default() };
            let time = |what: &str, f: &mut dyn FnMut()| { let t = std::time::Instant::now(); for _ in 0..300 { f(); } println!("{what}: {:.1} us", t.elapsed().as_secs_f64() * 1e6 / 300.); };
            time("site", &mut || { p.site(&o).unwrap(); });
            let site = p.site(&o).unwrap().0;
            time("orders", &mut || { touch::orders::Orders::new(&site, &o).unwrap(); });
            let all = touch::orders::Orders::new(&site, &o).unwrap();
            time("world 0", &mut || { all.world(0); });
            let w = all.whole().unwrap();
            time("first", &mut || { all.first(&w); });
            for n in [1, 120, 1000, 5000] { time(&format!("drift {n}"), &mut || { touch::drift::drift(all.first(&w), n, n, false); }); }
        }
        Some("judge") => for f in &a[1..] {
            let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
            println!("{f}: {:?} cost {} {:?}", p.size(), p.cost(), judge::judge(&p, 20000, &mut None, &mut 0));
        },
        _ => eprintln!("{}", include_str!("main.rs").lines().take_while(|l| l.starts_with("//!")).map(|l| &l[4..]).collect::<Vec<_>>().join("\n")),
    }
}
