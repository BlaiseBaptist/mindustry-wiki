//! Goes through every print of one box: n machines of a one or two item recipe, and a block of
//! the list below on each other tile. `press RECIPE W H N NODE [SECONDS]`; NODE 1 keeps a tile for a node.
//! A print is kept if it makes the full rate in every order and supply tried ("tested", not proved).
//! Left out: plastanium, mass drivers, distributors, plain and armored conveyors where titanium would do.
use sim2::*;
use sim2::print::*;
use std::sync::atomic::{AtomicU64, AtomicUsize, Ordering::Relaxed};
use std::sync::Mutex;
use std::time::Instant;

#[derive(Clone, Copy, Debug, PartialEq)]
struct Opt { block: Block, rot: usize, item: Option<u8>, to: Option<usize> }
const NONE: Opt = Opt { block: Block::Void, rot: 0, item: None, to: None };

struct Draw { w: i32, h: i32, ovens: Vec<(i32, i32)>, cells: Vec<(i32, i32)>, node: Option<usize> }

fn nxt((x, y): (i32, i32), d: usize) -> (i32, i32) { (x + D4[d].0, y + D4[d].1) }

/// What a tile holds: machine, free cell, outside.
#[derive(Clone, Copy, PartialEq)]
enum At { Oven(usize), Cell(usize), Out, Node }

struct Ctx<'a> { d: &'a Draw, near: Vec<[At; 4]> }

/// Where an item that enters cell c moving in direction dir may go: directions, optimistically.
fn outs(o: Opt, dir: usize, item: u8) -> [bool; 4] {
    let mut r = [false; 4];
    let back = (dir + 2) % 4;
    match o.block {
        Block::Titanium => if o.rot != back { r[o.rot] = true },
        Block::Armored => if o.rot != back { r[o.rot] = true },
        Block::Junction => r[dir] = true,
        Block::Sorter | Block::InvertedSorter => {
            if (o.item == Some(item)) == (o.block == Block::Sorter) { r[dir] = true } else { r[(dir + 1) % 4] = true; r[(dir + 3) % 4] = true }
        }
        Block::Overflow | Block::Underflow => { r = [true; 4]; r[back] = false }
        Block::Router => r = [true; 4],
        _ => {}
    }
    r
}

/// Flood of one item from (cell, dir) starts. Fills machines reached; returns outer sides reached.
fn flood(c: &Ctx, os: &[Opt], item: u8, starts: &[(usize, usize)], ovens0: u32, feeds_ovens: bool) -> (u32, [u8; 8]) {
    let mut seen = [0u8; 8];
    let mut exits = [0u8; 8];
    let mut ovens = ovens0;
    let mut todo: Vec<(usize, usize)> = starts.to_vec();
    let mut lifted = 0u32;
    loop {
        while let Some((k, dir)) = todo.pop() {
            if seen[k] >> dir & 1 == 1 { continue }
            seen[k] |= 1 << dir;
            let o = os[k];
            if matches!(o.block, Block::Bridge | Block::Phase) {
                // dir 4 + from: arrives over a link; handled below
                match o.to {
                    Some(t) => bridge(c, os, k, t, &mut todo, &mut seen, &mut exits, &mut ovens, feeds_ovens),
                    None => {}
                }
                continue;
            }
            let r = outs(o, dir, item);
            for d in 0..4 { if r[d] { go(c, os, k, d, &mut todo, &mut exits, &mut ovens, feeds_ovens) } }
        }
        // Unloaders take the item from machines that hold it.
        let mut more = false;
        for (k, o) in os.iter().enumerate() {
            if o.block == Block::Unloader && lifted >> k & 1 == 0 && o.item.is_none_or(|i| i == item)
                && (0..4).any(|d| matches!(c.near[k][d], At::Oven(i) if ovens >> i & 1 == 1)) {
                lifted |= 1 << k;
                more = true;
                for d in 0..4 { go(c, os, k, d, &mut todo, &mut exits, &mut ovens, feeds_ovens) }
            }
        }
        if !more { return (ovens, exits) }
    }
}
fn go(c: &Ctx, os: &[Opt], k: usize, d: usize, todo: &mut Vec<(usize, usize)>, exits: &mut [u8; 8], ovens: &mut u32, feed: bool) {
    match c.near[k][d] {
        At::Out => exits[k] |= 1 << d,
        At::Oven(i) => if feed { *ovens |= 1 << i },
        At::Cell(j) => if enters(os[j], d, os[k].block) { todo.push((j, d)) },
        At::Node => {}
    }
}
fn enters(o: Opt, d: usize, from: Block) -> bool {
    match o.block {
        Block::Titanium => o.rot != (d + 2) % 4,
        Block::Armored => o.rot == d || o.rot != (d + 2) % 4 && from == Block::Titanium,
        Block::Bridge | Block::Phase => o.to.is_some(),
        Block::Unloader | Block::Void => false,
        _ => true,
    }
}
#[allow(clippy::too_many_arguments)]
fn bridge(c: &Ctx, os: &[Opt], k: usize, t: usize, todo: &mut Vec<(usize, usize)>, seen: &mut [u8; 8], exits: &mut [u8; 8], ovens: &mut u32, feed: bool) {
    let (a, b) = (c.d.cells[k], c.d.cells[t]);
    let dir = if b.0 > a.0 { 0 } else if b.1 > a.1 { 1 } else if b.0 < a.0 { 2 } else { 3 };
    match os[t].to {
        Some(u) => if seen[t] == 0 { seen[t] = 15; bridge(c, os, t, u, todo, seen, exits, ovens, feed) },
        None => for d in 0..4 { if d != (dir + 2) % 4 { go(c, os, t, d, todo, exits, ovens, feed) } },
    }
}

fn options(d: &Draw, k: usize, items: &[u8], power: bool) -> Vec<Opt> {
    if d.node == Some(k) { return vec![Opt { block: Block::Node, ..NONE }] }
    let mut v = vec![NONE, Opt { block: Block::Junction, ..NONE }, Opt { block: Block::Router, ..NONE },
        Opt { block: Block::Overflow, ..NONE }, Opt { block: Block::Underflow, ..NONE }, Opt { block: Block::Unloader, ..NONE },
        Opt { block: Block::Bridge, ..NONE }];
    if power { v.push(Opt { block: Block::Phase, ..NONE }) }
    for rot in 0..4 { v.push(Opt { block: Block::Titanium, rot, ..NONE }); v.push(Opt { block: Block::Armored, rot, ..NONE }) }
    for &i in items { for block in [Block::Sorter, Block::InvertedSorter, Block::Unloader] { v.push(Opt { block, item: Some(i), ..NONE }) } }
    let a = d.cells[k];
    for (j, b) in d.cells.iter().enumerate() {
        if j != k && (a.0 == b.0 || a.1 == b.1) {
            let far = (a.0 - b.0).abs() + (a.1 - b.1).abs();
            if far <= 3 { v.push(Opt { block: Block::Bridge, to: Some(j), ..NONE }) } // range 4: up to 3 tiles between ends' far sides
            if far == 4 { v.push(Opt { block: Block::Bridge, to: Some(j), ..NONE }) }
            if power && far <= 12 { v.push(Opt { block: Block::Phase, to: Some(j), ..NONE }) }
        }
    }
    v
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let (rec, items): (Recipe, Vec<u8>) = match a[1].as_str() {
        "graphite" => (Recipe { need: [0, 2], ticks: 90, power: false }, vec![COAL]),
        // lead, metaglass, sand go round as sand, lead ("coal"), metaglass ("silicon")
        "metaglass" => (Recipe { need: [1, 1], ticks: 30, power: true }, vec![SAND, COAL]),
        "silicon" => (Recipe { need: [2, 1], ticks: 40, power: true }, vec![SAND, COAL]),
        _ => panic!("graphite, metaglass or silicon"),
    };
    RECIPE.set(rec).unwrap();
    let num = |i: usize| a[i].parse::<i32>().unwrap();
    let (w, h, n, node) = (num(2), num(3), num(4) as usize, num(5) == 1);
    let limit = a.get(6).map_or(50.0, |s| s.parse::<f64>().unwrap());
    let draws = drawings(w, h, n, node);
    let start = Instant::now();
    let (next, stat, ran, cut) = (AtomicUsize::new(0), AtomicU64::new(0), AtomicU64::new(0), AtomicU64::new(0));
    let best: Mutex<Vec<(u32, String)>> = Mutex::new(vec![]);
    // Work: a drawing and the block of its first free cell.
    let all: Vec<u8> = items.iter().copied().chain([SILICON]).collect();
    let mut jobs = vec![];
    for (i, d) in draws.iter().enumerate() { for o in options(d, 0, &all, node) { jobs.push((i, o)) } }
    std::thread::scope(|s| for _ in 0..4 { s.spawn(|| loop {
        let j = next.fetch_add(1, Relaxed);
        if j >= jobs.len() { break }
        let (i, first) = jobs[j];
        let d = &draws[i];
        let at = |p: (i32, i32)| {
            if p.0 < 0 || p.1 < 0 || p.0 >= w || p.1 >= h { return At::Out }
            if let Some(k) = d.cells.iter().position(|&c| c == p) { return if d.node == Some(k) { At::Node } else { At::Cell(k) } }
            At::Oven(d.ovens.iter().position(|&(x, y)| (x..x + 2).contains(&p.0) && (y..y + 2).contains(&p.1)).unwrap())
        };
        let near: Vec<[At; 4]> = d.cells.iter().map(|&c| [0, 1, 2, 3].map(|q| at(nxt(c, q)))).collect();
        let c = Ctx { d, near };
        let opts: Vec<Vec<Opt>> = (0..d.cells.len()).map(|k| if k == 0 { vec![first] } else { options(d, k, &all, node) }).collect();
        let mut pick = vec![0; opts.len()];
        'outer: loop {
            if start.elapsed().as_secs_f64() > limit { cut.fetch_add(1, Relaxed); break }
            let os: Vec<Opt> = pick.iter().zip(&opts).map(|(&p, o)| o[p]).collect();
            let linked = os.iter().all(|o| o.to.is_none_or(|t| os[t].block == o.block && os[t].to != Some(os.iter().position(|q| std::ptr::eq(q, o)).unwrap())));
            if linked { stat.fetch_add(1, Relaxed); ports(&c, &os, &items, n, rec, &ran, &best) }
            let mut k = 0;
            loop {
                if k == pick.len() { break 'outer }
                pick[k] += 1;
                if pick[k] < opts[k].len() { break }
                pick[k] = 0;
                k += 1;
            }
        }
    }); });
    let mut b = best.into_inner().unwrap();
    b.sort();
    println!("{} {w}x{h} n={n} node={}: {} drawings, {} fillings, {} simulated, {} kept{}, {:.0}s", a[1], node as u8, draws.len(), stat.load(Relaxed), ran.load(Relaxed), b.len(),
        if cut.load(Relaxed) > 0 { format!(", NOT FINISHED ({} of {} parts cut)", cut.load(Relaxed), jobs.len()) } else { String::new() }, start.elapsed().as_secs_f64());
    if let Some((cost, p)) = b.first() { println!("least cost {cost}\n{p}") }
}

/// Every way to stand the machines and the node, up to mirror images, in which each machine touches a free cell.
fn drawings(w: i32, h: i32, n: usize, node: bool) -> Vec<Draw> {
    let spots: Vec<(i32, i32)> = (0..h - 1).flat_map(|y| (0..w - 1).map(move |x| (x, y))).collect();
    let mut out: Vec<Draw> = vec![];
    let mut sets: Vec<Vec<(i32, i32)>> = vec![vec![]];
    for &s in &spots {
        let more: Vec<_> = sets.iter().filter(|v| v.len() < n && v.iter().all(|q| (q.0 - s.0).abs() > 1 || (q.1 - s.1).abs() > 1)).map(|v| { let mut v = v.clone(); v.push(s); v }).collect();
        sets.extend(more);
    }
    for ovens in sets.into_iter().filter(|v| v.len() == n) {
        let cells: Vec<_> = (0..h).flat_map(|y| (0..w).map(move |x| (x, y))).filter(|p| !ovens.iter().any(|o| (o.0..o.0 + 2).contains(&p.0) && (o.1..o.1 + 2).contains(&p.1))).collect();
        for v in 0..if node { cells.len() } else { 1 } {
            let node = node.then_some(v);
            let touched = ovens.iter().all(|o| cells.iter().enumerate().any(|(k, c)| node != Some(k) && (0..4).any(|q| { let p = nxt(*c, q); (o.0..o.0 + 2).contains(&p.0) && (o.1..o.1 + 2).contains(&p.1) })));
            if !touched { continue }
            let key = |fx: bool, fy: bool| { let mut o: Vec<_> = ovens.iter().map(|&(x, y)| (if fx { w - 2 - x } else { x }, if fy { h - 2 - y } else { y })).collect(); o.sort();
                (o, node.map(|k| { let (x, y) = cells[k]; (if fx { w - 1 - x } else { x }, if fy { h - 1 - y } else { y }) })) };
            let me = key(false, false);
            if [key(true, false), key(false, true), key(true, true)].iter().any(|k| *k < me) { continue }
            out.push(Draw { w, h, ovens: ovens.clone(), cells: cells.clone(), node });
        }
    }
    out
}

fn ports(c: &Ctx, os: &[Opt], items: &[u8], n: usize, rec: Recipe, ran: &AtomicU64, best: &Mutex<Vec<(u32, String)>>) {
    let full = (1u32 << n) - 1;
    // The product: every machine's must be able to leave; which sides can it leave by?
    let mut sold = [0u8; 8];
    for i in 0..n {
        let mut starts = vec![];
        for (k, o) in os.iter().enumerate() {
            for d in 0..4 { if c.near[k][(d + 2) % 4] == At::Oven(i) && enters(*o, d, Block::Smelter) { starts.push((k, d)) } }
        }
        let (_, ex) = flood(c, os, SILICON, &starts, 1 << i, false);
        if ex.iter().all(|&e| e == 0) { return }
        for k in 0..8 { sold[k] |= ex[k] }
    }
    let mut ins: Vec<Vec<(usize, usize)>> = vec![];
    for &item in items {
        let mut v = vec![];
        for (k, o) in os.iter().enumerate() {
            for from in 0..4 {
                if c.near[k][from] != At::Out { continue }
                let dir = (from + 2) % 4;
                let starts: Vec<(usize, usize)>;
                let mut fed = 0;
                if matches!(o.block, Block::Bridge | Block::Phase) && o.to.is_none() {
                    // From an outside end of its own kind: gives to the three other sides.
                    let mut todo = vec![];
                    let mut ex = [0; 8];
                    for d in 0..4 { if d != from { go(c, os, k, d, &mut todo, &mut ex, &mut fed, true) } }
                    starts = todo;
                } else {
                    if !enters(*o, dir, Block::Titanium) { continue }
                    if matches!(o.block, Block::Bridge | Block::Phase) && { let (a, b) = (c.d.cells[k], c.d.cells[o.to.unwrap()]); (b.0 - a.0).signum() == D4[from].0 && (b.1 - a.1).signum() == D4[from].1 } { continue }
                    starts = vec![(k, dir)];
                }
                if flood(c, os, item, &starts, fed, true).0 == full { v.push((k, from)) }
            }
        }
        if v.is_empty() { return }
        ins.push(v);
    }
    let exits: Vec<(usize, usize)> = (0..os.len()).flat_map(|k| (0..4).map(move |d| (k, d))).filter(|&(k, d)| sold[k] >> d & 1 == 1).collect();
    let picks: Vec<Vec<(usize, usize)>> = if items.len() == 1 { ins[0].iter().map(|&a| vec![a]).collect() }
        else { ins[0].iter().flat_map(|&a| ins[1].iter().filter(move |&&b| a != b).map(move |&b| vec![a, b])).collect() };
    for inl in picks {
        let ex: Vec<_> = exits.iter().filter(|e| !inl.contains(e)).collect();
        for set in 1u32..1 << ex.len() {
            if set.count_ones() > 2 { continue }
            let outl: Vec<(usize, usize)> = ex.iter().enumerate().filter(|(i, _)| set >> i & 1 == 1).map(|(_, e)| **e).collect();
            ran.fetch_add(1, Relaxed);
            let p = build(c, os, items, &inl, &outl, n, rec);
            if accept(&p, n, rec) { best.lock().unwrap().push((p.cost() - 55 * n as u32, p.json())) }
        }
    }
}

fn build(c: &Ctx, os: &[Opt], items: &[u8], inl: &[(usize, usize)], outl: &[(usize, usize)], n: usize, rec: Recipe) -> Print {
    let mut p = Print { name: format!("{}x{}", c.d.w, c.d.h), want: n as f64 * 60.0 / rec.ticks as f64, ..Print::default() };
    for &(x, y) in &c.d.ovens { p.tiles.push(Place::new(Block::Smelter, x, y, 0)) }
    for (k, o) in os.iter().enumerate() {
        if o.block == Block::Void { continue }
        let (x, y) = c.d.cells[k];
        let mut t = Place::new(o.block, x, y, o.rot);
        t.item = o.item;
        t.to = o.to.map(|t| c.d.cells[t]);
        if o.block == Block::Node {
            let touch = |bx: i32, by: i32, s: i32| (0..4).any(|d| { let q = nxt((x, y), d); (bx..bx + s).contains(&q.0) && (by..by + s).contains(&q.1) });
            let mut l: Vec<(i32, i32)> = c.d.ovens.iter().filter(|o| !touch(o.0, o.1, 2)).map(|&o| o).collect();
            l.extend(os.iter().enumerate().filter(|(j, o)| o.block == Block::Phase && !touch(c.d.cells[*j].0, c.d.cells[*j].1, 1)).map(|(j, _)| c.d.cells[j]));
            t.links = Some(l);
            p.nodes = vec![(x, y)];
        }
        p.tiles.push(t);
    }
    for (i, &(k, from)) in inl.iter().enumerate() {
        let (x, y) = c.d.cells[k];
        p.inlets.push(Inlet { item: items[i], x, y, from, rate: n as f64 * 60.0 / rec.ticks as f64 * rec.need[items[i] as usize] as f64 });
    }
    for &(k, side) in outl { let (x, y) = c.d.cells[k]; p.outlets.push(Outlet { x, y, side }) }
    p
}

/// The full rate in 3 supplies per item and several orders, and nothing but the product leaves.
fn accept(p: &Print, n: usize, rec: Recipe) -> bool {
    let extra: &[[f64; 2]] = &[[1.0, 1.0], [9.0, 9.0], [1.0, 9.0], [9.0, 1.0], [1.3, 1.1]];
    let base = Options { exact_clock: true, feed: FeedCount::Exact, timing: Timing::Nominal, power_first: true, ..Options::default() };
    // One quick look first.
    for (long, seeds) in [(false, 1u64), (true, 6)] {
        for e in extra {
            for seed in 0..seeds {
                let mut e = *e;
                for i in &p.inlets { e[i.item as usize] = e[i.item as usize].min(10.9 / i.rate) }
                let o = Options { extra: e, neighbors: if seed == 0 { Neighbors::Placed } else { Neighbors::Shuffled(seed) }, counters: if seed == 0 { Counters::Zero } else { Counters::Random(seed) }, ..base.clone() };
                let Ok((site, _)) = p.site(&o) else { return false };
                let Ok(mut w) = World::new(&site, &o) else { return false };
                let mut lag = |w: &mut World, to: i64| -> Option<f64> {
                    while (w.now as i64) < to {
                        w.tick();
                        if w.delivered(SAND) + w.delivered(COAL) > 0 { return None }
                    }
                    Some(to as f64 * n as f64 / rec.ticks as f64 - w.delivered(SILICON) as f64)
                };
                let (t1, t2) = if long { (9000, 36000) } else { (900, 1800) };
                let Some(a) = lag(&mut w, t1) else { return false };
                let Some(b) = lag(&mut w, t2) else { return false };
                if b > a + if long { 3.0 } else { 2.0 + 0.1 * (t2 - t1) as f64 * n as f64 / rec.ticks as f64 } { return false }
            }
        }
    }
    true
}
