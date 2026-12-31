// Supply that stops for a while and comes back: outside the guarantee, so outside the proof.
// Each inlet by itself, and both. Tiles as written, reversed and in random order; neighbor orders at random.
#![allow(dead_code)]
include!("../sim.rs");
struct Rng(u64);
impl Rng { fn n(&mut self, n: u64) -> u64 { let r = &mut self.0; *r ^= *r << 13; *r ^= *r >> 7; *r ^= *r << 17; (*r >> 20) % n } }
fn world(print: usize, float: bool, r: &mut Rng, order: u64) -> World {
    let t = |b, x, y, rot| Tile { b, x, y, rot, set: 3 };
    let (mut tiles, ins, outs) = if print < 2 {
        let gate = [Underflow, Overflow][print];
        (vec![t(Smelter, 0, 0, 0), t(Smelter, 1, 2, 0), t(Conveyor, 2, 0, 1), t(gate, 2, 1, 0), t(Conveyor, 0, 2, 2), t(Node, 0, 3, 0)],
         vec![In { x: 2, y: 1, from: 0, item: COAL }, In { x: 2, y: 0, from: 3, item: SAND }], vec![Out { x: 0, y: 2, dir: 2 }])
    } else { other() };
    if order == 1 { tiles.reverse(); } else if order > 1 { for i in (1..tiles.len()).rev() { tiles.swap(i, r.n(i as u64 + 1) as usize); } }
    let mut w = World::new(&tiles, &ins, &outs, float).unwrap(); if order > 1 { w.shuffle(&mut |n| r.n(n)); } w
}
fn other() -> (Vec<Tile>, Vec<In>, Vec<Out>) {
    let t = |b, x, y, set| Tile { b, x, y, rot: 0, set };
    (vec![t(Smelter, 0, 0, 3), t(Smelter, 0, 4, 3), t(Sorter, 0, 2, SAND), t(Conveyor, 1, 2, 3), t(Inverted, 0, 3, SAND), t(Node, 1, 3, 3)],
     vec![In { x: 0, y: 2, from: 2, item: COAL }, In { x: 0, y: 3, from: 2, item: SAND }], vec![Out { x: 1, y: 2, dir: 0 }])
}
fn main() {
    let names = ["4x3 underflow", "4x3 overflow", "2x6 of cost 127"];
    println!("runs that make less than 98 percent of the request for good after a pause, of 2 timings x 12 orders x 3 lengths before it");
    std::thread::scope(|s| { for print in 0..3 { s.spawn(move || for (rn, rd) in [(30u64, 19u64), (9, 5), (2, 1)] { for who in 1..4usize { for flood in [false, true] {
        let mut line = String::new();
        for pause in [20usize, 60, 200, 600, 3000, 20000] { let mut bad = 0; let mut dead = 0; let mut n = 0;
            for float in [false, true] { for order in 0..12u64 { for lead in [1000usize, 1007, 2513] {
                let mut r = Rng((order * 977 + lead as u64).wrapping_mul(0x9E3779B97F4A7C15) | 1); let mut w = world(print, float, &mut r, order);
                let mut acc = [0u64; 2]; let num = [rn, 2 * rn]; let den = 60 * rd;
                let (back, long) = (lead + pause, 4000); let mut from = 0;
                for t in 0..back + 2 * long {
                    let mut b = [false; 2];
                    for f in 0..2 { let off = t >= lead && t < back && who >> f & 1 == 1; if off { continue; }
                        acc[f] += num[f]; if acc[f] >= den { acc[f] -= den; b[f] = true; } if flood && t >= back { b[f] = true; } }
                    w.tick(&b); if t == back + long { from = w.sold as u64; } }
                let got = w.sold as u64 - from; let want = long as u64 * rn / den; n += 1; bad += (got * 100 < want * 98) as u32; dead += (got == 0) as u32;
            } } }
            line += &format!("  {pause}: {bad} ({dead} dead) of {n}"); }
        println!("{} at {rn}/{rd}, {} stops, then {}:{line}", names[print], ["", "coal", "sand", "all"][who], if flood { "flood " } else { "steady" });
    } } }); } });
}
