// Tests the facts behind model/GateRuns.bend on hostile and random arrivals: after every visit, not only every tick.
// sim.rs is the port of model/Blocks.bend from explore/cost of claude/bend2-cost ca560b8.
#![allow(dead_code)]
include!("sim.rs");
const S: i64 = 18790482; const F: i64 = 43003360;
struct Rng(u64);
impl Rng { fn n(&mut self, n: u64) -> u64 { let r = &mut self.0; *r ^= *r << 13; *r ^= *r >> 7; *r ^= *r << 17; (*r >> 20) % n } }
fn world(gate: B, float: bool) -> World {
    let t = |b, x, y, rot| Tile { b, x, y, rot, set: 3 };
    let tiles = [t(Smelter, 0, 0, 0), t(Smelter, 1, 2, 0), t(Conveyor, 2, 0, 1), t(gate, 2, 1, 0), t(Conveyor, 0, 2, 2), t(Node, 0, 3, 0)];
    World::new(&tiles, &[In { x: 2, y: 1, from: 0, item: COAL }, In { x: 2, y: 0, from: 3, item: SAND }], &[Out { x: 0, y: 2, dir: 2 }], float).unwrap()
}
fn belt(w: &World, i: usize) -> (usize, [u8; 3], [i64; 3], i64) { if let Cell::Belt { n, it, p, low, .. } = w.cells[i] { (n as usize, it, [p[0] as i64, p[1] as i64, p[2] as i64], low as i64) } else { panic!() } }
fn pot(w: &World, i: usize) -> (i64, i64, i64, u32) { if let Cell::Smelt { coal, sand, made, prog, .. } = w.cells[i] { (coal as i64, sand as i64, made as i64, prog) } else { panic!() } }
/// Steps left before the last of the craft.
fn left(float: bool, prog: u32) -> i64 { let (g, f) = if float { (13421773u32, ONE) } else { (1, 40) }; let mut p = prog; let mut n = 0; loop { p = rounded(p + g); if p >= f { return n; } n += 1; } }
struct Line { c: i64, j: i64, d: i64, v: i64, p: i64, full: i64, stall: i64, i: usize, e: Vec<i64>, r: i64, g: i64 }
#[derive(Default, Debug)]
struct Most { lag: i64, made: i64, low: i64, rc: i64, rs: i64, debt: i64 }
struct G { m: i64, owed: i64, float: bool, l: [Line; 2], o: Vec<i64>, v: bool, seen: [bool; 2], did: [i64; 2], back: i64, since: i64, fire: bool, most: Most, apart: bool }
fn add(e: &mut Vec<i64>, c: i64, j: i64) { let x = e.last().map_or(1 + j, |&r| (r + c).max(1 + j)); e.push(x); }
impl G {
    fn xs(&self, w: &World) -> [i64; 2] { let (a, b) = (pot(w, 0), pot(w, 1)); let l = left(self.float, a.3) + left(self.float, b.3);
        [40 * (a.0 + b.0 + belt(w, 6).0 as i64) + l, 20 * (a.1 + b.1 + belt(w, 2).0 as i64) + l] }
    fn safe(&self, k: usize, x: i64, r: i64, plus: i64) -> bool { let l = &self.l[k]; let q = self.m * l.p; l.g + r * self.owed <= 5 * q || l.full + plus + 2 * r <= x + 5 * l.p }
    fn check(&mut self, w: &World, whn: &str) {
        let xs = self.xs(w); let work: i64 = self.did.iter().sum();
        for k in 0..2 { let l = &self.l[k]; let (n, it, p, _) = belt(w, l.i); assert_eq!(n, l.e.len(), "{whn}");
            for a in 0..n { assert_eq!(it[a], [COAL, SAND][k]); assert!(p[a] + l.e[a] * l.v >= ONE as i64, "near {whn}"); if a > 0 { assert!(l.e[a - 1] + l.c <= l.e[a]); } }
            if n > 0 { assert!(l.e[n - 1] <= 1 + l.j + l.c * (n as i64 - 1), "tall {whn} {k} {:?}", l.e); }
            for r in 0..60 { if l.e.last().map_or(0, |&e| e) <= l.d + r + (whn == "feed") as i64 { assert!(self.safe(k, xs[k] + work, l.r.max(r), 1) || whn != "end", "safe {whn} {k} r{r} x{} g{} {:?}", xs[k], l.g, l.e); break; } } }
        let (a, b) = (pot(w, 0), pot(w, 1)); let (n, it, _, low) = belt(w, 4); let t = self.o.last().map_or(0, |&e| e);
        for a in 0..n { assert_eq!(it[a], SIL); }
        self.most.made = self.most.made.max(a.2).max(b.2);
        assert!(t >= 9 || low > SIDE as i64, "low {whn}");
        let sp = left(self.float, a.3) + self.seen[0] as i64 + 2 * (left(self.float, b.3) + self.seen[1] as i64);
        assert!(3 * t + 40 * a.2 + 80 * b.2 + 3 * self.v as i64 <= sp + 24, "pot {whn} t{t} made {} {} sp{sp}", a.2, b.2);
        for (k, q) in [a, b].iter().enumerate() { assert!(q.2 == 0 || if self.seen[k] && self.fire { t >= 8 } else { t + self.v as i64 + self.since >= 8 }, "wait {whn} {k} t{t}"); }
        let (n, _, _, low) = belt(w, 2); let dry = n == 0 || whn != "end" && low == ONE as i64;
        if low < ONE as i64 { self.most.low = self.most.low.max(low); }
        assert!(low <= SIDE as i64 || (dry && a.1 == 0 && a.2 == 0), "seal {whn}");
        let s: i64 = self.seen.iter().map(|&x| x as i64).sum();
        assert!(s <= work || xs[0] <= 598 || xs[1] <= 358 || !w.warm, "stall {whn} {xs:?}");
        self.most.rc = self.most.rc.max(a.0); self.most.rs = self.most.rs.max(a.1);
    }
}
fn run(gate: B, float: bool, rn: i64, rd: i64, seed: u64, ticks: usize) -> Most {
    let mut r = Rng(seed.wrapping_mul(0x9E3779B97F4A7C15) | 1); let mut w = world(gate, float);
    if seed > 8 { w.shuffle(&mut |n| r.n(n)); }
    let (m, owed) = (3 * rd, 2 * rn);
    let line = |i, c, j, d, v, p, full, stall| Line { c, j, d, v, p, full, stall, i, e: vec![], r: 0, g: 0 };
    let mut g = G { m, owed, float, l: [line(6, 5, 12, 7, F, 40, 798, 598), line(2, 12, 28, 17, S, 20, 458, 358)], o: vec![], v: false, seen: [false; 2], did: [0; 2], back: 0, since: 0, fire: false, most: Most::default(), apart: true };
    // Guaranteed: rn / rd / 60 coal and twice that of sand a tick.
    let num = [rn, 2 * rn]; let den = 60 * rd; let mut debt = [0i64; 2];
    let mut end = 0; let mut mode = [(0u64, 0u64, 0u64); 2]; let mut wait = [0u64; 2]; let long = [60, 200, 600, 2000][r.n(4) as usize];
    for t in 0..ticks {
        if t == end { end = t + 1 + r.n(long) as usize; for f in 0..2 { mode[f] = (r.n(5), 5 + r.n(40), 1 + r.n(6)); } }
        let mut b = [false; 2];
        for f in 0..2 { let (md, gp, j) = mode[f]; if wait[f] > 0 { wait[f] -= 1; } let want = match md { 0 => true, 1 | 4 => false, _ => wait[f] == 0 };
            b[f] = debt[f] + num[f] >= den || want; if b[f] { wait[f] = if md == 2 { gp } else if md == 3 { gp + r.n(j) } else { 0 }; } }
        w.clock = if w.clock >= 19 { 0 } else { w.clock + 1 }; let (fire, tock) = (w.clock % 5 == 0, w.clock % 2 == 0);
        g.fire = fire; g.v = false; g.seen = [false; 2]; g.did = [0; 2];
        for f in 0..2 {
            let Feed { entry, dir, back, item } = w.feeds[f]; assert_eq!(entry as usize, g.l[f].i);
            let (n0, _, pp, low) = belt(&w, g.l[f].i); let open = low >= GAP as i64;
            if f == 1 { for a in 1..n0 { if pp[a] >= GAP as i64 { assert!(pp[a - 1] + 64 >= 2 * GAP as i64, "apart"); } }
                if open && n0 > 0 { let z = [vec![18], vec![6, 18], vec![]][n0 - 1].clone(); assert!(n0 < 3); if *g.l[1].e.last().unwrap() > 18 { g.l[1].e = z; g.l[1].r = g.l[1].r.min(1); } } }
            let mut l = w.levels[f] + b[f] as u8; let mut k = 0;
            for _ in 0..6 { if l >= 1 && w.give(entry as i8, dir, From { idx: back, belt: true, inst: false, third: false, over: false }, item, tock) { l -= 1; k += 1; let (c, j) = (g.l[f].c, g.l[f].j); add(&mut g.l[f].e, c, j); } }
            w.levels[f] = l.min(5);
            debt[f] = if w.levels[f] == 5 { 0 } else if b[f] { (debt[f] + num[f] - den).max(0) } else { debt[f] + num[f] }; assert!(debt[f] < den);
            let q = m * g.l[f].p; let raw = g.l[f].g + owed - k * q; let h = raw.clamp(0, 5 * q);
            if raw > 5 * q { let x = g.xs(&w)[f]; assert!(x * m + 5 * q > m * g.l[f].full, "thrown away {f} x{x}"); assert!(k == 0 && !open || k > 0); }
            g.l[f].g = h; g.l[f].r = g.l[f].c * k + if k == 0 && raw <= 0 { 0 } else { g.l[f].r - 1 }.max(0);
            assert!(h * den <= (w.levels[f] as i64 * den + debt[f]) * q);
        }
        g.check(&w, "feed");
        let mut i = 0;
        while i < w.order.len() {
            let k = w.order[i] as usize; let before = w.clone();
            w.update(k, fire, tock);
            for (id, c, j) in [(6usize, 5i64, 12i64), (2, 12, 28), (4, 12, 28)] {
                let e = if id == 6 { &mut g.l[0].e } else if id == 2 { &mut g.l[1].e } else { &mut g.o };
                let (n0, _, _, _) = belt(&before, id); let (n1, _, p1, _) = belt(&w, id);
                if k == id { let gone = n0 - n1; e.drain(..gone); let mut c2 = e.clone(); for (a, x) in c2.iter_mut().enumerate() { *x = (*x - 1).max(0).min(j + c * a as i64); }
                    if n1 > 0 && p1[0] == ONE as i64 { c2 = (0..n1 as i64).map(|a| j + c * a).collect(); assert!(id != 4); g.l[(id == 2) as usize].r = j + c * (n1 as i64 - 1) - g.l[(id == 2) as usize].d; } *e = c2; if id == 4 { g.v = true; } }
                else if n1 > n0 { assert_eq!((id, n1), (4, n0 + 1)); if k == 0 { add(e, 12, 15) } else { add(e, 12, 28) } }
            }
            if k < 2 { g.seen[k] = true; let (a, b) = (pot(&before, k), pot(&w, k)); g.did[k] = (a.3 != b.3 || a.0 != b.0) as i64; }
            g.check(&w, "visit");
            if let Cell::Belt { nap: 60, .. } = w.cells[k] { w.order.swap_remove(i); } else { i += 1; }
        }
        let was = g.back; let wk: i64 = g.did.iter().sum(); g.back = (g.back + owed - m * wk).max(0);
        if g.back > was { let x = g.xs(&w); assert!(x[0] <= 598 || x[1] <= 358 || !w.warm || wk == 2); }
        g.since = if fire { 0 } else { g.since + 1 }; g.v = false; g.seen = [false; 2]; g.did = [0; 2]; g.check(&w, "end");
        g.most.debt = g.most.debt.max(g.back / m); w.warm = true;
    }
    g.most
}
fn main() {
    let a: Vec<String> = std::env::args().collect(); let runs: u64 = a[1].parse().unwrap(); let ticks: usize = a[2].parse().unwrap();
    std::thread::scope(|s| { for gate in [Overflow, Underflow] { for float in [false, true] { s.spawn(move || {
        for (rn, rd) in [(30, 19), (8, 5), (17, 10), (9, 5), (19, 10), (2, 1)] { let mut t = Most::default();
            for seed in 1..=runs { let m = std::panic::catch_unwind(|| run(gate, float, rn, rd, seed, ticks)).unwrap_or_else(|_| panic!("{gate:?} float {float} {rn}/{rd} seed {seed}"));
                t.made = t.made.max(m.made); t.low = t.low.max(m.low); t.debt = t.debt.max(m.debt); t.rc = t.rc.max(m.rc); t.rs = t.rs.max(m.rs); }
            println!("{gate:?} float {float} {rn}/{rd}: {t:?}"); } }); } } });
}
