//! thin compare W H K SEED SECONDS: random drawings, automaton against brute.rs
//! thin accept H K FILE: do real prints (columns of S s I M U E B O) pass?
//! thin exact H KMAX [--range N] [--no-laser] [--cfg small|mid|big|two] [--witness DIR]
mod brute;
mod few;
mod model;
use model::*;
use std::collections::HashMap;
use std::hash::{BuildHasherDefault, Hasher};

#[derive(Default, Clone)]
struct Fx(u64);
impl Hasher for Fx {
    fn finish(&self) -> u64 { self.0 ^ self.0 >> 29 }
    fn write(&mut self, b: &[u8]) { for c in b.chunks(8) { let mut x = [0; 8]; x[..c.len()].copy_from_slice(c); self.0 = (self.0.rotate_left(5) ^ u64::from_le_bytes(x)).wrapping_mul(0x517cc1b727220a95); } }
}
type Map = HashMap<Box<[u8]>, i32, BuildHasherDefault<Fx>>;
const SHARDS: usize = 64;
fn shard(k: &[u8]) -> usize { let mut f = Fx::default(); f.write(k); (f.finish().wrapping_mul(0x9E3779B97F4A7C15) >> 58) as usize }

/// All states after one more cell, with the most smelters for each.
fn cell(layer: &[Map], at: At, c: &Cfg, threads: usize, least: &[i32], gain: i32) -> Vec<Map> {
    let next = std::sync::atomic::AtomicUsize::new(0);
    let floor = *least.iter().min().unwrap();
    let clock = std::time::Instant::now();
    let parts: Vec<Vec<Map>> = std::thread::scope(|sc| {
        let hs: Vec<_> = (0..threads).map(|_| sc.spawn(|| {
            let mut out: Vec<Map> = vec![Map::default(); SHARDS];
            loop {
                let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                if i >= layer.len() { return out; }
                for (k, &v) in &layer[i] {
                    let s = State::read(k, c.h);
                    place(&s, at, c, v < floor && v + (gain * ((c.h - at.r) / 2) as i32) >= floor, &mut |mut n, d, _| {
                        let ok = if at.r + 1 == c.h { finish(&mut n, c, at.last) } else { n.tidy() };
                        if ok && v + gain * d as i32 >= least[n.class(c)] { if at.r + 1 == c.h { n.upright(); } let k = n.key(); let e = out[shard(&n.group())].entry(k).or_insert(0); *e = (*e).max(v + gain * d as i32); }
                    });
                }
            }
        })).collect();
        hs.into_iter().map(|h| h.join().unwrap()).collect()
    });
    let (raw, t1) = (parts.iter().map(|p| size(p)).sum::<usize>(), clock.elapsed().as_secs_f64());
    let parts: Vec<std::sync::Mutex<Vec<Map>>> = (0..SHARDS).map(|_| std::sync::Mutex::new(vec![])).zip(0..).map(|(m, _): (_, usize)| m).collect::<Vec<_>>().into_iter().zip(transpose(parts)).map(|(m, v)| { *m.lock().unwrap() = v; m }).collect();
    let next = std::sync::atomic::AtomicUsize::new(0);
    let mut done: Vec<(usize, Map)> = std::thread::scope(|sc| {
        let hs: Vec<_> = (0..threads).map(|_| sc.spawn(|| {
            let mut mine = vec![];
            loop {
                let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                if i >= SHARDS { return mine; }
                let mut v = std::mem::take(&mut *parts[i].lock().unwrap());
                v.sort_by_key(|m| m.len());
                let mut a = v.pop().unwrap();
                for m in v { for (k, n) in m { let e = a.entry(k).or_insert(0); *e = (*e).max(n); } }
                mine.push((i, thin_out(a, c)));
            }
        })).collect();
        hs.into_iter().flat_map(|h| h.join().unwrap()).collect()
    });
    done.sort_by_key(|x| x.0);
    let done: Vec<Map> = done.into_iter().map(|x| x.1).collect();
    if std::env::var("LOUD").is_ok_and(|x| x == "2") { eprintln!("    row {}: {} -> {raw} in {t1:.2}s -> {} in {:.2}s", at.r, size(layer), size(&done), clock.elapsed().as_secs_f64()); }
    done
}
/// Keeps the states that no other state of the layer beats.
fn thin_out(m: Map, c: &Cfg) -> Map {
    let mut g: HashMap<Box<[u8]>, Vec<(View, Box<[u8]>)>, BuildHasherDefault<Fx>> = HashMap::default();
    for (k, v) in m { let s = State::read(&k, c.h); g.entry(s.group()).or_default().push((s.view(v), k)); }
    let mut out = Map::default();
    for (_, mut v) in g {
        v.sort_by(|a, b| b.0.weight.cmp(&a.0.weight).then_with(|| a.1.cmp(&b.1)));
        let mut keep: Vec<(View, Box<[u8]>)> = vec![];
        for x in v { // comparing with the best 1000 only is as sound, and quicker
            if !keep.iter().take(1000).any(|y| y.0.beats(&x.0)) { keep.push(x); } }
        for (w, k) in keep { out.insert(k, w.v); }
    }
    out
}
fn transpose(p: Vec<Vec<Map>>) -> Vec<Vec<Map>> {
    let mut out: Vec<Vec<Map>> = (0..SHARDS).map(|_| vec![]).collect();
    for v in p { for (i, m) in v.into_iter().enumerate() { out[i].push(m); } }
    out
}
/// Keeps only the most promising states. A search with it finds prints; it can't exclude any.
fn cut(m: &mut [Map], beam: usize, c: &Cfg) {
    let mut w: Vec<i32> = m.iter().flat_map(|x| x.iter()).map(|(k, v)| State::read(k, c.h).view(*v).weight).collect();
    w.sort_by(|a, b| b.cmp(a));
    let least = w[beam];
    for x in m.iter_mut() { x.retain(|k, v| State::read(k, c.h).view(*v).weight > least); }
}
fn size(m: &[Map]) -> usize { m.iter().map(|x| x.len()).sum() }

fn column(layer: &[Map], first: bool, last: bool, c: &Cfg, t: usize, least: &[i32], beam: usize, gain: i32) -> Vec<Map> {
    let mut l: Option<Vec<Map>> = None;
    for r in 0..c.h { l = Some(cell(l.as_deref().unwrap_or(layer), At { r, first, last }, c, t, &low(least, c, (c.h - 1 - r) / 2 * gain as usize, c.h - 1 - r), gain));
        let m = l.as_mut().unwrap();
        if r + 1 < c.h && size(m) > beam.saturating_mul(4) { cut(m, beam * 4, c); } }
    l.unwrap()
}

/// With `more` cells of the column to come: `s` more smelters may begin there, and what is left to place may be placed.
fn low(least: &[i32], c: &Cfg, s: usize, more: usize) -> Vec<i32> {
    if more == 0 { return least.to_vec(); }
    let sts = State::classes(c);
    sts.iter().map(|a| sts.iter().enumerate().filter(|(_, b)| b.left[0] <= a.left[0] && b.left[1] <= a.left[1] && b.nodes <= a.nodes && b.exit >= a.exit).map(|x| least[x.0]).min().unwrap() - s as i32).collect()
}

/// All ways to fill one column from `s`, with the cells.
fn trace(s: &State, first: bool, last: bool, c: &Cfg, f: &mut dyn FnMut(&State, i32, &[Step])) {
    fn go(s: &State, r: usize, first: bool, last: bool, c: &Cfg, n: i32, cells: &mut Vec<Step>, f: &mut dyn FnMut(&State, i32, &[Step])) {
        if r == c.h { let mut s = s.clone(); if finish(&mut s, c, last) { f(&s, n, cells); } return; }
        place(s, At { r, first, last }, c, false, &mut |mut m, d, st| { if r + 1 == c.h || m.tidy() { cells.push(st); go(&m, r + 1, first, last, c, n + d as i32, cells, f); cells.pop(); } });
    }
    go(s, 0, first, last, c, 0, &mut vec![], f);
}

fn draw(cols: &[Vec<Step>], h: usize) -> String {
    let mut s = String::new();
    for r in (0..h).rev() {
        for c in cols {
            let t = c[r];
            let g = match t.cell { Cell::Inert => "n".into(), Cell::Smelter => "S".into(), Cell::Part => "s".into(), Cell::Mover => "M".into(), Cell::Unloader => "U".into(), Cell::End => "E".into(),
                Cell::Start(d) => ["B>", "B^", "B<", "Bv"][d as usize].to_string(), Cell::Out(d, a, b, q) => format!("O{}{a}{b}{q}", ["e", "n", "w", "s"][d as usize]), Cell::OutU(d) => format!("Ou{d}"), Cell::OutE(d) => format!("Oe{d}") };
            s += &format!("{:<7}", g + if t.coal { "+c" } else { "" } + if t.sand { "+s" } else { "" });
        }
        s += "\n";
    }
    s
}

/// Does the automaton take this drawing? No pruning. `loose`: a file drawing, only the kinds of blocks count.
fn takes(cells: &[Vec<Step>], c: &Cfg, loose: bool) -> bool {
    let kind = |x: Cell| match x { Cell::Out(..) | Cell::OutU(_) | Cell::OutE(_) => 9u8, Cell::Start(_) => 8, Cell::Inert => 0, Cell::Smelter => 1, Cell::Part => 2, Cell::Mover => 3, Cell::Unloader => 4, Cell::End => 5 };
    let mut l: std::collections::HashSet<Box<[u8]>> = [State::start(c).key()].into();
    for (x, col) in cells.iter().enumerate() { for r in 0..c.h {
        let mut n = std::collections::HashSet::new();
        let at = At { r, first: x == 0, last: x + 1 == cells.len() };
        for k in &l { place(&State::read(k, c.h), at, c, false, &mut |mut s, _, st| {
            if if loose { kind(st.cell) == kind(col[r].cell) || c.open && kind(col[r].cell) == 9 && matches!(st.cell, Cell::Mover | Cell::Unloader | Cell::End) } else { st == col[r] } && if r + 1 == c.h { finish(&mut s, c, at.last) } else { s.tidy() } { n.insert(s.key()); }
        }); }
        l = n;
    } }
    l.iter().any(|k| whole(&State::read(k, c.h), c))
}

/// The automaton leaves out drawings with a link that carries nothing of use, since a node in place of its tiles is
/// as good. So a drawing that passes must be taken as it is or after some link tiles became nodes.
fn takes_or_less(cells: &[Vec<Step>], c: &Cfg) -> bool {
    let (w, h) = (cells.len(), c.h);
    let l: Vec<(usize, usize)> = (0..w * h).map(|i| (i / h, i % h)).filter(|&(x, y)| matches!(cells[x][y].cell, Cell::Start(_) | Cell::End | Cell::OutE(_))).collect();
    let mut sets: Vec<u32> = (0..1 << l.len()).collect();
    sets.sort_by_key(|s| s.count_ones());
    sets.iter().any(|s| {
        let mut v = cells.to_vec();
        for (i, &(x, y)) in l.iter().enumerate() { if s >> i & 1 == 1 { v[x][y] = Step { cell: Cell::Inert, coal: false, sand: false }; } }
        brute::works(&brute::Box_ { w, h, cells: &v }, c) && takes(&v, c, false)
    })
}

/// The same for the drawing of a real print.
fn less(cells: &[Vec<Step>], c: &Cfg) -> bool {
    let l: Vec<(usize, usize)> = (0..cells.len() * c.h).map(|i| (i / c.h, i % c.h)).filter(|&(x, y)| matches!(cells[x][y].cell, Cell::Start(_) | Cell::End | Cell::Out(..))).collect();
    (1u32..1 << l.len()).any(|s| { let mut v = cells.to_vec(); for (i, &(x, y)) in l.iter().enumerate() { if s >> i & 1 == 1 { v[x][y].cell = Cell::Inert; } } takes(&v, c, true) })
}

struct Rng(u64);
impl Rng { fn n(&mut self, n: usize) -> usize { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; (self.0 % n as u64) as usize } }

/// Random drawings, changed step by step so that many of them pass; both readings must agree on each.
fn compare(w: usize, h: usize, k: usize, seed: u64, secs: u64, spare: bool) {
    let mut g = Rng(seed * 7919 + 1);
    let t = std::time::Instant::now();
    let (mut n, mut yes, mut near, mut less) = (0u64, 0u64, 0u64, 0u64);
    let mut idle = [0u64; 9];
    brute::keep(spare);
    while t.elapsed().as_secs() < secs {
        // a tiling
        let mut own = vec![vec![false; h]; w];
        let mut base = vec![vec![Step { cell: Cell::Inert, coal: false, sand: false }; h]; w];
        let mut left = k;
        for _ in 0..2000 { if left == 0 { break; } let (x, y) = (g.n(w - 1), g.n(h - 1)); if [(0, 0), (1, 0), (0, 1), (1, 1)].iter().any(|&(i, j)| own[x + i][y + j]) { continue; }
            for (i, j) in [(0, 0), (1, 0), (0, 1), (1, 1)] { own[x + i][y + j] = true; base[x + i][y + j].cell = if i + j == 0 { Cell::Smelter } else { Cell::Part }; } left -= 1; }
        if left > 0 { continue; }
        let free: Vec<(usize, usize)> = (0..w).flat_map(|x| (0..h).map(move |y| (x, y))).filter(|&(x, y)| !own[x][y]).collect();
        let c = Cfg { h, inlets: [1, 1 + (g.n(4) == 0) as u8], big: [g.n(4) == 0, g.n(2) == 0], nodes: 1 + (g.n(5) == 0) as u8, range: [12, 12, 3][g.n(3)], items: [true; 3], laser: g.n(3) > 0, endless: false, open: std::env::var("OPEN").is_ok() };
        let roll = |g: &mut Rng| -> Step { let cell = match g.n(14) { 0 | 1 => Cell::Inert, 2..=4 => Cell::Mover, 5 | 6 => Cell::Unloader, 7 | 8 => Cell::End, 9 | 10 => Cell::Start(g.n(4) as u8), 11 | 12 => { let (a, b, q) = [(0, 0, 2), (0, 1, 0), (0, 1, 1), (1, 0, 0), (1, 0, 1), (1, 1, 2)][g.n(6)]; Cell::Out(g.n(4) as u8, a, b, q) } _ => if g.n(2) == 0 { Cell::OutU(g.n(4) as u8) } else { Cell::OutE(g.n(4) as u8) } };
            Step { cell, coal: g.n(4) == 0, sand: g.n(4) == 0 } };
        let mut now = 0;
        for _ in 0..6000 {
            let old = base.clone();
            for _ in 0..1 + g.n(3) { let &(x, y) = &free[g.n(free.len())]; base[x][y] = roll(&mut g); }
            let s = brute::score(&brute::Box_ { w, h, cells: &base }, &c).map_or(0, |x| x.0 + 1);
            if s >= now || g.n(60) == 0 { now = s; } else { base = old; }
            if now > 3 * k { break; }
        }
        for _ in 0..60 {
            let old = base.clone();
            for _ in 0..1 + g.n(2) { let &(x, y) = &free[g.n(free.len())]; base[x][y] = roll(&mut g); }
            if c.open { for v in &mut base { for s in v.iter_mut() { s.cell = match s.cell { Cell::Out(..) => Cell::Mover, Cell::OutU(_) => Cell::Unloader, Cell::OutE(_) => Cell::End, x => x }; } } }
            // a bridge end hands out on every side; the automaton names the first one that is outside
            for x in 0..w { for y in 0..h { if let Cell::OutE(d) = &mut base[x][y].cell { if let Some(e) = [x + 1 == w, y + 1 == h, x == 0, y == 0].iter().position(|&o| o) { *d = e as u8; } } } }
            if spare {
                // k is what is served; a smelter that isn't becomes four movers, and all conditions must hold for the rest
                let c = Cfg { laser: false, ..c.clone() };
                let Some(on) = brute::served(&brute::Box_ { w, h, cells: &base }, &c) else { base = old; continue; };
                let s = on.iter().filter(|x| **x).count();
                n += 1;
                if s == 0 || s == k { if g.n(4) > 0 { base = old; } continue; }
                let mut v = base.clone();
                let mut i = 0;
                for x in 0..w { for y in 0..h { if base[x][y].cell == Cell::Smelter { if !on[i] { for (p, q) in [(0, 0), (1, 0), (0, 1), (1, 1)] { v[x + p][y + q].cell = Cell::Mover; } } i += 1; } } }
                idle[k - s] += 1;
                if !brute::works(&brute::Box_ { w, h, cells: &v }, &c) || !takes(&v, &c, false) && !takes_or_less(&v, &c) { println!("NOT COVERED {c:?}\n{}\n{}", draw(&base, h), draw(&v, h)); std::process::exit(1); }
                continue;
            }
            let b = brute::works(&brute::Box_ { w, h, cells: &base }, &c);
            let a = takes(&base, &c, false);
            n += 1;
            if !a && b { less += 1; }
            if a && !b || b && !a && !takes_or_less(&base, &c) { println!("DISAGREE automaton {a} brute {b} {c:?}\n{}", draw(&base, h)); std::process::exit(1); }
            if b { yes += 1; } else { near += 1; if g.n(20) > 0 { base = old; } }
        }
    }
    if spare { println!("{w}x{h}: {n} drawings of {k} smelters; with 1, 2, ... of them not served: {:?}; all still taken with movers in their place", &idle[1..]); return; }
    println!("{w}x{h} k={k}: {n} drawings, {yes} pass ({less} only after a useless link tile became a node), {near} fail in both readings, no disagreement");
}

/// `thin brute W H K [phase]`: every drawing of the box by brute.rs alone, no automaton.
fn brute_box(w: usize, h: usize, k: usize, c: &Cfg, threads: usize) {
    // tilings
    fn tile(w: usize, h: usize, k: usize, from: usize, own: &mut Vec<bool>, at: &mut Vec<usize>, out: &mut Vec<Vec<usize>>) {
        if k == 0 { out.push(at.clone()); return; }
        for i in from..w * h { let (x, y) = (i / h, i % h); if x + 1 >= w || y + 1 >= h { continue; } let b = [i, i + 1, i + h, i + h + 1]; if b.iter().any(|&j| own[j]) { continue; }
            for j in b { own[j] = true; } at.push(i); tile(w, h, k - 1, i + 1, own, at, out); at.pop(); for j in b { own[j] = false; } }
    }
    let mut ts = vec![];
    tile(w, h, k, 0, &mut vec![false; w * h], &mut vec![], &mut ts);
    // jobs: tiling and the first free cell's filling
    let step = |cell| Step { cell, coal: false, sand: false };
    let types = |x: usize, y: usize| -> Vec<Step> {
        let mut v = vec![step(Cell::Inert), step(Cell::Unloader)];
        let open = [x + 1 == w, y + 1 == h, x == 0, y == 0];
        let edge = open.iter().any(|&o| o);
        let mut kinds = vec![Cell::Mover, Cell::End, Cell::Start(0), Cell::Start(1), Cell::Start(2), Cell::Start(3)];
        for d in 0..4 { if open[d] && !c.open { v.push(step(Cell::OutU(d as u8))); for (a, b, q) in [(0, 0, 2), (0, 1, 0), (0, 1, 1), (1, 0, 0), (1, 0, 1), (1, 1, 2)] { kinds.push(Cell::Out(d as u8, a, b, q)); } } }
        if let Some(d) = open.iter().position(|&o| o).filter(|_| !c.open) { v.push(step(Cell::OutE(d as u8))); }
        for k in kinds { for (coal, sand) in [(false, false), (true, false), (false, true), (true, true)] { if edge || !coal && !sand { v.push(Step { cell: k, coal, sand }); } } }
        v
    };
    let next = std::sync::atomic::AtomicUsize::new(0);
    let (all, good) = (std::sync::atomic::AtomicU64::new(0), std::sync::atomic::AtomicU64::new(0));
    let o = std::sync::atomic::Ordering::Relaxed;
    let first = std::sync::Mutex::new(None);
    std::thread::scope(|sc| { for _ in 0..threads { sc.spawn(|| loop {
        let j = next.fetch_add(1, o);
        if j >= ts.len() { break; }
        let mut g = vec![vec![step(Cell::Inert); h]; w];
        let mut own = vec![false; w * h];
        for &i in &ts[j] { for q in [i, i + 1, i + h, i + h + 1] { own[q] = true; g[q / h][q % h].cell = Cell::Part; } g[i / h][i % h].cell = Cell::Smelter; }
        let free: Vec<(usize, usize)> = (0..w * h).filter(|&i| !own[i]).map(|i| (i / h, i % h)).collect();
        let tys: Vec<Vec<Step>> = free.iter().map(|&(x, y)| types(x, y)).collect();
        fn go(i: usize, free: &[(usize, usize)], tys: &[Vec<Step>], g: &mut Vec<Vec<Step>>, left: (bool, bool), out: bool, node: bool, f: &mut dyn FnMut(&Vec<Vec<Step>>)) {
            if i == free.len() { if !left.0 && !left.1 && out && node { f(g); } return; }
            for &t in &tys[i] { if t.coal && !left.0 || t.sand && !left.1 { continue; }
                g[free[i].0][free[i].1] = t;
                go(i + 1, free, tys, g, (left.0 && !t.coal, left.1 && !t.sand), out || matches!(t.cell, Cell::Out(..) | Cell::OutU(_) | Cell::OutE(_)), node || t.cell == Cell::Inert, f); }
        }
        go(0, &free, &tys, &mut g, (true, true), c.open, false, &mut |g| { all.fetch_add(1, o); if brute::works(&brute::Box_ { w, h, cells: g }, c) { good.fetch_add(1, o); first.lock().unwrap().get_or_insert_with(|| g.clone()); } });
    }); } });
    println!("brute {w}x{h} k={k}: {} tilings, {} drawings, {} pass", ts.len(), all.load(o), good.load(o));
    let seen = first.into_inner().unwrap();
    if let Some(g) = seen { print!("{}", draw(&g, h)); }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    if a[0] == "compare" { let n = |i: usize| a[i].parse::<usize>().unwrap(); return compare(n(1), n(2), n(3), n(4) as u64, n(5) as u64, a.get(6).is_some()); }
    if a[0] == "brute" {
        let n = |i: usize| a[i].parse::<usize>().unwrap();
        let k = n(3);
        return brute_box(n(1), n(2), k, &Cfg { h: n(2), inlets: [1, 1], big: [k > 8, k > 4], nodes: 1, range: 12, items: [true; 3], laser: true, endless: false, open: std::env::var("OPEN").is_ok() }, n(4));
    }
    if a[0] == "accept" {
        let (h, k): (usize, u8) = (a[1].parse().unwrap(), a[2].parse().unwrap());
        let cells: Vec<Vec<Step>> = std::fs::read_to_string(&a[3]).unwrap().lines().map(|l| l.chars().map(|x| Step { cell: match x { 'S' => Cell::Smelter, 's' => Cell::Part, 'I' => Cell::Inert, 'M' => Cell::Mover, 'U' => Cell::Unloader, 'E' => Cell::End, 'B' => Cell::Start(0), 'O' => Cell::Out(0, 0, 0, 0), x => panic!("{x}") }, coal: false, sand: false }).collect()).collect();
        for (n, c) in [("one inlet each", Cfg { h, inlets: [1, 1], big: [k > 8, k > 4], nodes: 1, range: 12, items: [true; 3], laser: std::env::var("NOPOWER").is_err(), endless: false, open: std::env::var("OPEN").is_ok() })] { println!("{} {n}: {}", a[3], if takes(&cells, &c, true) { "passes" } else if less(&cells, &c) { "passes with nodes for useless link tiles" } else { "REFUSED" }); }
        return;
    }
    let opt = |n: &str| a.iter().position(|x| x == n).map(|i| a[i + 1].clone());
    let h: usize = a[1].parse().unwrap();
    let kmax: i32 = a[2].parse().unwrap();
    let threads = opt("--threads").map_or(4, |x| x.parse().unwrap());
    let name = opt("--cfg").unwrap_or("mid".into());
    let mut c = Cfg { h, inlets: [1, 1], big: [false, false], nodes: 1, range: opt("--range").map_or(12, |x| x.parse().unwrap()), items: [true; 3], laser: !a.contains(&"--no-laser".to_string()), endless: false, open: std::env::var("OPEN").is_ok() };
    match name.as_str() { "small" => {} "mid" => c.big = [false, true], "big" => c.big = [true, true], "two" => { c.big = [true, false]; c.inlets = [1, 2]; } _ => panic!() }
    if let Some(n) = opt("--nodes") { c.nodes = n.parse().unwrap(); }
    if a[0] == "rate" {
        c.endless = true;
        let it = opt("--items").unwrap_or("csi".into());
        c.items = [it.contains('c'), it.contains('s'), it.contains('i')];
        c.big = [false, false];
        return rate(&c, a[2].parse().unwrap(), a[3].parse().unwrap(), threads, opt("--limit").map_or(3_000_000, |x| x.parse().unwrap()), opt("--out"));
    }
    if a[0] == "find" {
        // least length found by beam search for exactly the inlets, ports and nodes of k; the certificate gives the floor
        let k = kmax;
        c.inlets = [1, if k > 10 { 2 } else { 1 }];
        c.big = [k > 8, k > 4 && k <= 10];
        c.nodes = if k > 13 { 2 } else { 1 };
        if let Some(n) = opt("--nodes") { c.nodes = n.parse().unwrap(); }
        // one pass with a beam: at each length the most smelters among the prints it meets
        let beam: usize = opt("--beam").map_or(2000, |x| x.parse().unwrap());
        let none = vec![0; State::classes(&c).len()];
        let mut l0 = vec![Map::default(); SHARDS];
        let s = State::start(&c);
        l0[shard(&s.group())].insert(s.key(), 0);
        let mut layers = vec![l0];
        let mut best = 0;
        for len in 1..=maxlen_of(h, k) {
            let end = column(layers.last().unwrap(), len == 1, true, &c, threads, &none, beam, 1);
            let top = end.iter().flat_map(|m| m.iter()).filter(|(x, _)| whole(&State::read(x, h), &c)).max_by_key(|x| *x.1).map(|(x, v)| (x.clone(), *v));
            if let Some((x, v)) = top { if v > best {
                best = v;
                println!("height {h} smelters {v} length {len} area {}\n{}", len * h, draw(&back(&layers, x, v, true, &c), h));
                if best >= k { return; }
            } }
            let mut next = column(layers.last().unwrap(), len == 1, false, &c, threads, &none, beam, 1);
            if size(&next) > beam { cut(&mut next, beam, &c); }
            layers.push(next);
        }
        return;
    }
    if a[0] == "list" {
        // `thin list H K --len N --cert P,Q,W`: every drawing of the box with K served smelters that the automaton takes
        let len: usize = opt("--len").unwrap().parse().unwrap();
        let z: Vec<i32> = opt("--cert").unwrap().split(',').map(|n| n.parse().unwrap()).collect();
        let cap = |r: usize| if r == 0 { 0 } else { (z[0] * (r as i32 - 1) + z[2]).div_euclid(z[1]) };
        struct L<'a> { c: &'a Cfg, len: usize, k: i32, cap: &'a dyn Fn(usize) -> i32, dead: HashMap<(usize, Box<[u8]>), Vec<View>>, cols: Vec<Vec<Step>>, found: std::collections::BTreeSet<String> }
        impl L<'_> { fn go(&mut self, s: &State, x: usize, v: i32) -> bool {
            if x == self.len { if v == self.k && whole(s, self.c) { self.found.insert(draw(&self.cols, self.c.h)); return true; } return false; }
            // what a state that can't be finished beats can't be finished either
            let (key, view) = ((x, s.group()), s.view(v));
            if self.dead.get(&key).is_some_and(|l| l.iter().any(|o| o.beats(&view))) { return false; }
            let mut next = vec![];
            trace(s, x == 0, x + 1 == self.len, self.c, &mut |t, d, cells| if v + d + (self.cap)(self.len - x - 1) >= self.k && v + d <= self.k { next.push((t.clone(), v + d, cells.to_vec())); });
            let mut any = false;
            for (t, w, cells) in next { self.cols.push(cells); any |= self.go(&t, x + 1, w); self.cols.pop(); }
            if !any { let l = self.dead.entry(key).or_default(); l.retain(|o| !view.beats(o)); l.push(view); }
            any
        } }
        let mut l = L { c: &c, len, k: kmax, cap: &cap, dead: Default::default(), cols: vec![], found: Default::default() };
        l.go(&State::start(&c), 0, 0);
        for x in &l.found { println!("{x}"); }
        eprintln!("{} drawings, {} dead states", l.found.len(), l.dead.values().map(|v| v.len()).sum::<usize>());
        return;
    }
    println!("height {h} {c:?}");
    let t0 = std::time::Instant::now();
    let show = !a.contains(&"--no-witness".to_string());
    let maxlen: usize = opt("--len").map_or(60, |x| x.parse().unwrap());
    // Bounds from easier automata: fewer items, links of any length. Each is a relaxation of the real one.
    let relax: Vec<Cfg> = opt("--relax").unwrap_or("ci".into()).split(',').map(|x| {
        let items = [x.contains('c'), x.contains('s'), x.contains('i')];
        Cfg { items, inlets: std::array::from_fn(|i| if items[i] { c.inlets[i] } else { 0 }), range: if x.contains('r') { c.range } else { 0 }, laser: c.laser && x.contains('l'), ..c.clone() }
    }).collect();
    let mut caps: Vec<Caps> = relax.iter().map(Caps::new).collect();
    let mut best = 0;
    // the bound of a checked certificate, Q k <= P (L - 1) + W, holds behind any cut
    let cert: Option<Vec<i32>> = opt("--cert").map(|x| x.split(',').map(|n| n.parse().unwrap()).collect());
    // --from N --have K: K is known to be the most at length N - 1
    let from: usize = opt("--from").map_or(1, |x| x.parse().unwrap());
    if let Some(x) = opt("--have") { best = x.parse().unwrap(); }
    for len in 1..=maxlen {
        let mut p1 = 0;
        for x in &mut caps { x.more(threads, &mut p1); }
        let t1 = t0.elapsed().as_secs_f64();
        if len < from { continue; }
        let mut wit = None;
        let mut peak = 0;
        let cp = |s: &State, r: usize| caps.iter().map(|x| x.cap[s.class(&x.c)][r]).chain(cert.iter().filter(|_| r > 0).map(|c| (c[0] * (r as i32 - 1) + c[2]).div_euclid(c[1]))).min().unwrap();
        let beams: &[usize] = &[300, 3000, 30000, usize::MAX];
        while let Some(w) = beams.iter().find_map(|&b| solve(&State::start(&c), true, len, best + 1, &cp, &c, threads, &mut peak, show, b)) { best += 1; wit = Some(w); }
        println!("length {len} area {} most smelters {best} cap {:?} states {p1} {peak} {:.1}s {:.1}s", len * h, caps.iter().map(|x| x.cap[0][len]).collect::<Vec<_>>(), t1, t0.elapsed().as_secs_f64());
        if let Some(w) = wit { if show { println!("{}", draw(&w, h)); } }
        if best >= kmax as i32 { break; }
    }
}

/// `thin rate H P Q`: is Q * smelters <= P * columns + W for every print of height H? Follows every column from the perfect cut
/// with the excess Q * n - P * columns; what falls to 0 or less is beaten by the perfect cut at 0, and
/// what a seen state beats is dropped. If nothing is left, W is the largest excess met. --out FILE writes the states.
fn rate(c: &Cfg, p: i32, q: i32, threads: usize, limit: usize, out: Option<String>) {
    let start = State::perfect(c, [0, 0], 0, true);
    let mut seen: HashMap<Box<[u8]>, Vec<(View, Box<[u8]>)>, BuildHasherDefault<Fx>> = HashMap::default();
    let mut l0 = vec![Map::default(); SHARDS];
    l0[shard(&start.group())].insert(start.key(), 0);
    seen.entry(start.group()).or_default().push((start.view(0), start.key()));
    let (mut layer, mut w, mut total) = (l0, 0, 1);
    let t = std::time::Instant::now();
    for x in 1.. {
        let least = vec![p + 1; State::classes(c).len()];
        let next = column(&layer, false, false, c, threads, &least, usize::MAX, q);
        let mut fresh = vec![Map::default(); SHARDS];
        for (i, m) in next.into_iter().enumerate() { for (k, v) in m {
            let s = State::read(&k, c.h);
            let (e, g) = (v - p, s.group());
            let view = s.view(e);
            let old = seen.entry(g).or_default();
            if old.iter().any(|o| o.0.beats(&view)) { continue; }
            old.retain(|o| !view.beats(&o.0));
            old.push((view, k.clone()));
            w = w.max(e);
            fresh[i].insert(k, e);
        } }
        layer = fresh;
        total = seen.values().map(|v| v.len()).sum();
        println!("column {x}: {} new, {total} kept, most excess {w}, {:.0}s", size(&layer), t.elapsed().as_secs_f64());
        if size(&layer) == 0 { break; }
        if total > limit { println!("gave up"); return; }
    }
    let (h, pf, qf) = (c.h as f64, p as f64, q as f64);
    println!("HOLDS height {} items {:?} laser {}: {q} k <= {p} (L - 1) + {w}, area >= {:.4} k - {:.4}; {total} states", c.h, c.items, c.laser, h * qf / pf, h * (w - p) as f64 / pf);
    if let Some(f) = out {
        let mut l: Vec<String> = seen.values().flatten().map(|(v, k)| format!("{}|{}", v.v, State::read(k, c.h).text())).collect();
        l.sort();
        std::fs::write(f, format!("thin-certificate h {} p {p} q {q} w {w} range {} laser {} open {} items {}\n{}\n", c.h, c.range, c.laser, c.open, (0..3).filter(|&i| c.items[i]).map(|i| ["c", "s", "i"][i]).collect::<String>(), l.join("\n"))).unwrap();
    }
}

fn whole(s: &State, c: &Cfg) -> bool { s.nodes == 0 && (s.exit || !c.items[2]) && (0..2).all(|i| !c.items[i] || s.left[i] < c.inlets[i]) }

/// cap[class][r]: the most smelters that r more columns can add, whatever is west of them; -99: no way
struct Caps { c: Cfg, starts: Vec<State>, cap: Vec<Vec<i32>> }
impl Caps {
    fn new(c: &Cfg) -> Caps { let starts = State::classes(c); let cap = starts.iter().map(|s| vec![if whole(s, c) { 0 } else { -99 }]).collect(); Caps { c: c.clone(), starts, cap } }
    fn more(&mut self, threads: usize, peak: &mut usize) {
        let len = self.cap[0].len();
        let mut new = vec![];
        for (i, s) in self.starts.iter().enumerate() {
            let mut j = self.cap[i][len - 1];
            if s.nodes > self.c.nodes { new.push(-99); continue; }
            loop {
                let t = (j + 1).max(0);
                let cp = |s: &State, r: usize| self.cap[s.class(&self.c)].get(r).copied().unwrap_or(99);
                if [300, usize::MAX].iter().find_map(|&b| solve(s, false, len, t, &cp, &self.c, threads, peak, false, b)).is_none() { break; }
                j = t;
            }
            new.push(j);
        }
        for (v, j) in self.cap.iter_mut().zip(new) { v.push(j); }
    }
}

/// Is there a way to fill `len` columns with at least j smelters?
fn solve(start: &State, first: bool, len: usize, j: i32, cap: &dyn Fn(&State, usize) -> i32, c: &Cfg, threads: usize, peak: &mut usize, show: bool, beam: usize) -> Option<Vec<Vec<Step>>> {
    let mut l0 = vec![Map::default(); SHARDS];
    let k0 = start.key();
    l0[shard(&start.group())].insert(k0, 0);
    let mut layers = vec![l0];
    for l in 1..=len {
        // the open right half of a smelter is counted already; `cap` of what is left must do
        let least: Vec<i32> = State::classes(c).iter().map(|s| if l == len { if whole(s, c) { j } else { 999 } } else { j - cap(s, len - l) }).collect();
        let next = column(layers.last().unwrap(), first && l == 1, l == len, c, threads, &least, beam, 1);
        let mut next = next;
        if size(&next) > beam { cut(&mut next, beam, c); }
        let n = size(&next);
        *peak = (*peak).max(n);
        if std::env::var("LOUD").is_ok() { eprintln!("  len {len} j {j} first {first} column {l}: {n} states"); }
        if n == 0 { return None; }
        if !show { layers.clear(); }
        layers.push(next);
    }
    if !show { return Some(vec![]); }
    let (k, v) = layers[len].iter().flat_map(|m| m.iter()).next().map(|(k, v)| (k.clone(), *v)).unwrap();
    layers.pop();
    Some(back(&layers, k, v, first, c))
}

fn maxlen_of(h: usize, k: i32) -> usize { (k as usize * 7 + 12) / h + 4 }

/// The print that ends in state k with v smelters: walks back through the layers before it.
fn back(layers: &[Vec<Map>], k: Box<[u8]>, v: i32, first: bool, c: &Cfg) -> Vec<Vec<Step>> {
    let len = layers.len();
    let mut cols: Vec<Vec<Step>> = vec![];
    let mut turned = vec![];
    let mut goal: Option<(Box<[u8]>, i32)> = Some((k, v));
    for l in (0..len).rev() {
        let (gk, gv) = goal.take().unwrap();
        'found: for m in &layers[l] { for (sk, &v) in m {
            if v > gv || v + (c.h as i32) / 2 < gv { continue; }
            trace(&State::read(sk, c.h), first && l == 0, l + 1 == len, c, &mut |s, d, cells| if goal.is_none() && v + d == gv { let mut s = s.clone(); let f = s.upright(); if s.key() != gk { return; } turned.push(f); cols.push(cells.to_vec()); goal = Some((sk.clone(), v)); });
            if goal.is_some() { break 'found; }
        } }
        assert!(goal.is_some());
    }
    cols.reverse();
    turned.reverse();
    // a state that was turned over turns over everything after it
    let mut over = false;
    for (x, f) in cols.iter_mut().zip(turned) {
        if over {
            x.reverse();
            for s in x.iter_mut() { s.cell = match s.cell { Cell::Start(d) if d % 2 == 1 => Cell::Start(4 - d), Cell::Out(d, a, b, q) if d % 2 == 1 => Cell::Out(4 - d, a, b, q), Cell::OutU(d) if d % 2 == 1 => Cell::OutU(4 - d), Cell::OutE(d) if d % 2 == 1 => Cell::OutE(4 - d), o => o }; }
            for r in 1..x.len() { if x[r].cell == Cell::Smelter { x.swap(r - 1, r); } }
        }
        over ^= f;
    }
    if !takes(&cols, c, false) { println!("the walk back went wrong"); }
    cols
}
