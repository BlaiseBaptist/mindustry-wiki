//! The candidate invariant as margins: all of them at least 0.
use crate::machine::*;
use crate::{see, Seen};
pub const NAMES: [&str; 7] = ["fill", "bal17", "bal71", "queue", "four", "nine", "over"];
#[derive(Clone, Copy, Debug)]
pub struct K { pub a: f64, pub k: f64, pub cap: f64, pub b: f64, pub h5: f64, pub g: f64, pub u: f64, pub k4: f64, pub k9: f64, pub o: f64 }
pub fn param() -> K { let g = |n: &str, d: f64| std::env::var(n).ok().map(|x| x.parse().unwrap()).unwrap_or(d); K { a: g("a", 3.0), k: g("k", 17.0), cap: g("cap", 10.0), b: g("b", 6.0), h5: g("h5", 10.0), g: g("g", 0.12), u: g("u", 1.0), k4: g("k4", 9.0), k9: g("k9", 6.0), o: g("o", 4.5) } }
pub const TURN: f64 = 60.0 / 11.0; pub const R: f64 = 11.0 / 60.0;
fn lift(m: &Plant, x: &Live, i: usize) -> (f64, usize) { if let (Cell::Lift { timer, last, .. }, Part::Lifter { unit, full, .. }) = (x.cells[i], &m.parts[i]) { ((*full as f64 - timer as f64) / *unit as f64, last as usize) } else { panic!() } }
pub fn silicon(x: &Live, i: usize) -> f64 { if let Cell::Smelt { have, .. } = x.cells[i] { have[2] as f64 } else { 0.0 } }
/// Ticks until the unloader has surely moved a coal that can be moved.
pub fn waits(m: &Plant, x: &Live) -> [f64; 2] {
    let (a, la) = lift(m, x, 8); let (b, lb) = lift(m, x, 2);
    [a + TURN * (la != SAND) as u8 as f64, b + TURN * ((lb != SAND) as u8 as f64 + silicon(x, 1) + silicon(x, 6))]
}
/// Backlog of coal in items; ticks since the last item came onto the belt if nothing stood still; items on it; ticks until the first is through.
pub fn door(m: &Plant, x: &Live) -> (f64, f64, usize, f64) {
    let j = m.feeds.iter().position(|f| f.item == COAL).unwrap(); let v = x.levels[j] as f64 / m.feeds[j].den as f64;
    if let Cell::Belt { n, y, .. } = x.cells[13] { (v, if n == 0 { 13.0 } else { (y[n as usize - 1] as f64 / 43003360.0).ceil() }, n as usize, if n == 0 { 13.0 } else { ((ONE - y[0]) as f64 / 43003360.0).ceil() }) } else { panic!() }
}
/// Nothing stood still: the backlog is what came since the last item went onto the belt.
pub fn flows(m: &Plant, x: &Live) -> bool { let (v, _, n, _) = door(m, x); if n == 0 { return v < 1.0; } if let Cell::Belt { y, .. } = x.cells[13] { let age = y[n as usize - 1] as f64 / 43003360.0; (age >= 5.0 && v < 1.0) || (age < 5.5 && v <= R * age + 0.30001 && y[n as usize - 1] % 43003360 == 0) } else { false } }
/// Before the tick: 0 smelter 6 leads 1 and 7 by two or more, 1 it leads by one, 2 a tie, 3 it is behind.
pub fn kind(m: &Plant, x: &Live) -> usize { let e = see(m, x, false); let l = e.c[2] as i32 - e.c[0].max(e.c[3]) as i32; if l >= 2 { 0 } else if l == 1 { 1 } else if l == 0 { 2 } else { 3 } }
/// Turns of coal at the unloaders in this tick that took nothing from smelter 6 for 1, 4 or 7.
pub fn wasted(m: &Plant, x: &Live, z: &Live) -> i32 {
    let (a, b) = (see(m, x, false), see(m, z, false)); let mut turns = 0;
    for i in [2, 8] { if let (Cell::Lift { timer: t, .. }, Cell::Lift { timer: u, last, .. }) = (x.cells[i], z.cells[i]) { if u < t && last as usize == COAL { turns += 1; } } }
    let mut gone = 0; for (k, i) in [(0, 1), (1, 4), (3, 7)] { gone += b.c[k] as i32 - a.c[k] as i32; if let (Cell::Smelt { p: t, .. }, Cell::Smelt { p: u, .. }) = (x.cells[i], z.cells[i]) { if u < t { gone += 1; } } }
    turns - gone
}
/// Things to measure: minus the figure, so that the least margin is the most of it.
pub fn gauge(m: &Plant, x: &Live, float: bool, w: usize) -> f64 {
    let e: Seen = see(m, x, float); let c = |i: usize| e.c[i] as f64; let (c1, c4, c6, c7, c9) = (c(0), c(1), c(2), c(3), c(4));
    let (v, _, n, _) = door(m, x); let o = n as f64 + v; let holes = 30.0 - c1 - c4 - c7; let part = e.p[0] / 40.0 + e.p[1] / 40.0 + e.p[3] / 40.0; let calm = flows(m, x);
    let h = holes + part + 10.0 - c6 + e.p[2] / 40.0; let full = 3.0 * (o + c6 - 14.0) + holes + part; let no = f64::MAX;
    -match w {
        0 => if calm { -no } else { h },
        1 => if calm { -no } else { h + (o - 4.0) },
        2 => if calm { -no } else { h + 2.0 * (o - 4.0) },
        3 => if calm { -no } else { h + 3.0 * (o - 4.0) },
        4 => if calm { -no } else { 10.0 - c6 },
        5 => if calm { -no } else { 10.0 - c9 + e.p[4] / 40.0 + 0.3 * h },
        6 => if c6 <= c1 { full } else { -no },
        7 => if c6 <= c7 { full } else { -no },
        8 => if calm { o } else { -no },
        9 => if c6 <= c1.max(c7) && !calm { full } else { -no },
        10 => if calm { -no } else { 10.0 - c4 },
        _ => -no,
    }
}
pub fn margins(m: &Plant, x: &Live, float: bool, k: &K) -> [f64; 7] {
    let e: Seen = see(m, x, float); let [t8, t2] = waits(m, x); let c = |i: usize| e.c[i] as f64; let (c1, c4, c6, c7, c9) = (c(0), c(1), c(2), c(3), c(4));
    let (v, _, n, first) = door(m, x); let o = n as f64 + v; let w = (k.a + 1.0) / (2.0 * TURN); let holes = 30.0 - c1 - c4 - c7;
    let crafts = (e.p[0] + e.p[1] + e.p[3]) / 40.0 + w * TURN * e.p[0] / 40.0;
    let race = k.a * (o + c6 - 14.0) + holes + w * (t8 + t2) + crafts; let near = holes + (t8 + t2) / (2.0 * TURN) + crafts;
    let calm = flows(m, x); 
    let part = (e.p[0] + e.p[1] + e.p[3]) / 40.0; let h = holes + part + 10.0 - c6 + e.p[2] / 40.0;
    let full = c6 >= 10.0; let next = if !full { first.min(5.0) } else { (if c7 < 10.0 || c1 < 10.0 { t8 } else { 99.0 }).min(if c4 < 10.0 || c1 < 10.0 { t2 } else { 99.0 }).min(40.0 - e.p[2]) };
    let q = if calm { 1.0 } else { k.h5 - h - k.g * next };
    // each turn of u2 may lift 1, or take from it; u8 evens 1 and 7
    let g8 = t8 / (2.0 * TURN); let g2 = 1.0 - (t2 / (2.0 * TURN)).min(1.0);
    let b17 = k.b - (c1 - c7 + g8 + g2 + (e.p[3] - e.p[0]) / 40.0); let b71 = k.b - (c7 - c1 + g8 + g2 + (e.p[0] - e.p[3]) / 40.0);
    let four = k.k4 - (o + c6 - 1.5 * c4 + 2.5 * t2 / (3.0 * TURN) + 1.5 * e.p[1] / 40.0);
    let nine = if calm { 1.0 } else { k.k9 - (10.0 - c9 + e.p[4] / 40.0 + 0.3 * h) };
    let over = k.o - (c1.max(c7) - c6 + g2 + 0.5 * e.p[2] / 40.0);
    [(k.k - race).max(k.cap - near), b17, b71, q, four, nine, over]
}
