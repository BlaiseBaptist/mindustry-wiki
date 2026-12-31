
// Short runs in which the cost-126 print stops or falls behind.
use crate::sim::*; use crate::sim::B::*;
pub fn world(gate: B, coal_at_gate: bool) -> World {
    let t = |b, x, y, rot| Tile { b, x, y, rot, set: 3 };
    let tiles = [t(Smelter, 0, 0, 0), t(Smelter, 1, 2, 0), t(Conveyor, 2, 0, 1), t(gate, 2, 1, 0), t(Conveyor, 0, 2, 2), t(Node, 0, 3, 0)];
    let (behind, at) = if coal_at_gate { (SAND, COAL) } else { (COAL, SAND) };
    World::new(&tiles, &[In { x: 2, y: 0, from: 3, item: behind }, In { x: 2, y: 1, from: 0, item: at }], &[Out { x: 0, y: 2, dir: 2 }], false).unwrap()
}
fn key(w: &World) -> String { format!("{:?} {:?} {:?} {}", w.cells, w.order, w.levels, w.clock) }
/// Ticks until the state repeats when both inlets bring in every tick, and the silicon sold in one round.
fn flood(w: &mut World) -> (usize, usize, u32) {
    let mut seen = std::collections::HashMap::new(); let mut n = 0;
    loop { if let Some(&(k, s)) = seen.get(&key(w)) { return (k, n - k, w.sold - s); } seen.insert(key(w), (n, w.sold)); w.tick(&[true, true]); n += 1; }
}

/// What comes in each tick: feed 0 behind the gate, feed 1 at it.
type Arr = Vec<[bool; 2]>;
struct Rng(u64);
impl Rng { fn n(&mut self, n: u64) -> u64 { let r = &mut self.0; *r ^= *r << 13; *r ^= *r >> 7; *r ^= *r << 17; (*r >> 20) % n } }
/// num[f] / den a tick is guaranteed at feed f. Random arrivals, then both in every tick: the arrivals and the round if no silicon is sold any more.
fn attempt(gate: B, cg: bool, num: [u32; 2], den: u32, seed: u64, lim: usize) -> Option<(Arr, usize)> {
    let mut r = Rng(seed.wrapping_mul(0x9E3779B97F4A7C15) | 1);
    let mut w = world(gate, cg); let mut owed = [0u32; 2]; let mut arr = vec![]; let mut wait = [0u64; 2];
    let start = r.n(400) as usize; let end = if cg { lim } else { 100 + r.n(1000) as usize };
    let mode = [r.n(4), r.n(4)]; let flood0 = r.n(2) == 0;
    for t in 0..end {
        let mut b = [false; 2];
        for f in 0..2 { if wait[f] > 0 { wait[f] -= 1; }
            let must = owed[f] + num[f] >= den;
            b[f] = must || (f == 0 && flood0 && t < start && cg) || wait[f] == 0 && match (f, cg, mode[f]) { (1, true, 0) => true, (1, true, m) => { wait[f] = 5 * m; true } (0, true, _) => r.n(5) == 0,
                (0, false, _) => true, _ => { wait[f] = 10; true } };
            if b[f] && f == 0 { wait[f] = if cg { 8 + r.n(12) } else { 17 + r.n(4) }; }
        }
        w.tick(&b); arr.push(b);
        for f in 0..2 { owed[f] = if w.levels[f] == 5 { 0 } else if b[f] { (owed[f] + num[f]).saturating_sub(den) } else { owed[f] + num[f] }; assert!(owed[f] < den); }
        if cg { if let Cell::Belt { n, it, .. } = w.cells[2] { if (0..n as usize).any(|j| it[j] == SIL) { break; } } if t + 1 == end { return None; } }
    }
    if !cg { let mut u = w.clone(); for _ in 0..200 { u.tick(&[true, true]); } let c = u.sold; for _ in 0..60 { u.tick(&[true, true]); } if u.sold > c { return None; } }
    let (k, p, s) = flood(&mut w); if s > 0 || arr.len() + k >= lim { return None; }
    for _ in 0..k { arr.push([true, true]); } Some((arr, p))
}
fn item(i: u8) -> &'static str { ["M.Sand{}", "M.Coal{}", "M.Silicon{}"][i as usize] }
fn state(w: &World, owed: [u32; 2]) -> String {
    let b = |x: bool| if x { "True{}" } else { "False{}" };
    let cells: Vec<String> = w.cells.iter().map(|c| match c {
        Cell::Belt { n, it, p, low, nap } => { let q = |j: usize| format!("{}, {}", item(it[j]), p[j]);
            let i = match n { 0 => "M.Empty{}".into(), 1 => format!("M.One{{{}}}", q(0)), 2 => format!("M.Two{{{}, {}}}", q(0), q(1)), _ => format!("M.Three{{{}, {}, {}}}", q(0), q(1), q(2)) };
            format!("B.Belt{{{i}, {low}, {nap}n}}") }
        Cell::Smelt { coal, sand, made, prog, turn } => format!("B.Smelt{{{coal}n, {sand}n, {made}n, {prog}, {turn}n}}"),
        Cell::Flips(f) => format!("B.Flips{{{}, {}, {}, {}}}", b(f[0]), b(f[1]), b(f[2]), b(f[3])),
        _ => "B.Still{}".into() }).collect();
    let ns = |v: &[u8]| v.iter().map(|x| format!("{x}n")).collect::<Vec<_>>().join(", ");
    format!("Any.Track{{B.State{{[{}], [{}], [{}], {}n, {}, {}}}, [{}n, {}n]}}", cells.join(", "), ns(&w.order), ns(&w.levels), w.clock, b(w.warm), b(w.fault), owed[0], owed[1])
}
pub fn main(a: &[String]) {
    let gate = if a[0] == "over" { Overflow } else { Underflow }; let cg = a[1] == "coal";
    let num = [a[2].parse().unwrap(), a[3].parse().unwrap()]; let den: u32 = a[4].parse().unwrap(); let tries: u64 = a[5].parse().unwrap();
    let best = std::sync::Mutex::new((2000usize, 0u64)); let best = &best;
    std::thread::scope(|sc| for th in 0..4u64 { sc.spawn(move || for i in 0..tries { let seed = i * 4 + th + 1; let lim = best.lock().unwrap().0;
        if let Some((v, _)) = attempt(gate, cg, num, den, seed, lim) { let mut b = best.lock().unwrap(); if v.len() < b.0 { *b = (v.len(), seed); } } }); });
    let (len, seed) = *best.lock().unwrap(); eprintln!("{} {}: stops after {len} ticks, seed {seed}", a[0], a[1]); if len == 2000 { return; }
    let (v, p) = attempt(gate, cg, num, den, seed, 2000).unwrap();
    // The states every 40 ticks, and what comes between: 0 nothing, 1 behind, 2 at the gate, 3 both.
    let mut w = world(gate, cg); let mut owed = [0u32; 2];
    println!("round {p}\nstate {}", state(&w, owed));
    for part in v.chunks(40) { let mut code = String::new();
        for b in part { w.tick(b); code.push((b'0' + b[0] as u8 + 2 * b[1] as u8) as char);
            for f in 0..2 { owed[f] = if w.levels[f] == 5 { 0 } else if b[f] { (owed[f] + num[f]).saturating_sub(den) } else { owed[f] + num[f] }; assert!(owed[f] < den); } }
        println!("part {code}\nstate {}", state(&w, owed)); }
}
