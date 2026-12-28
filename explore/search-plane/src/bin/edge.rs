//! How many smelters can a box of w x h serve at most, counted from its ports and its tiles? Exact integers.
//! edge            the summary over every box, for each reading of the port rules
//! edge W H        one box
//! Ports: ceil(k/20) coal and ceil(k/10) sand inlets (P10) and ceil(1.5 k / c) outlet tiles, c = what an outlet tile
//! hands over. "apart": each port has an edge tile of its own. "shared" (R2): a tile may be several ports, and a phase
//! end hands out at most 60 items a second (one a tick, measured by `lines`), so 6k items/s need ceil(k/10) tiles.
//! Tiles: area >= 4.6722 k - 1.2724 (claude/bend-window2, argued there, not proved in Bend), floor(w/2) floor(h/2)
//! smelters, and at least one node.
fn ports(k: i64, c100: i64) -> i64 {
    (k + 19) / 20 + (k + 9) / 10 + (150 * k + c100 - 1) / c100
}
fn by(f: impl Fn(i64) -> bool) -> i64 {
    let (mut lo, mut hi) = (0, 20000);
    while lo < hi { let m = (lo + hi + 1) / 2; if f(m) { lo = m } else { hi = m - 1 } }
    lo
}
fn limits(w: i64, h: i64, c100: i64, shared: bool) -> (i64, i64, i64) {
    let edge = if w == 1 || h == 1 { w * h } else { 2 * (w + h) - 4 };
    let p = by(|k| if shared { (k + 9) / 10 <= edge } else { ports(k, c100) <= edge });
    let t = by(|k| 46722 * k - 12724 <= 10000 * w * h);
    (p, t, (w / 2) * (h / 2))
}
fn main() {
    let v: Vec<i64> = std::env::args().skip(1).map(|x| x.parse().unwrap()).collect();
    let readings = [("apart, outlet 30/s (phase conveyor outside)", 3000, false), ("apart, outlet 20/s (plastanium outside)", 2000, false),
        ("apart, outlet 11.25/s (titanium belt outside)", 1125, false), ("apart, outlet 60/s (corner, or two takers)", 6000, false), ("shared (R2), 60/s a tile", 0, true)];
    for (name, c, shared) in readings {
        println!("{name}");
        if v.len() == 2 {
            let (p, t, s) = limits(v[0], v[1], c.max(1), shared);
            println!("  ports {p}, tiles {t}, room {s}: at most {}", p.min(t).min(s));
            continue;
        }
        let (mut edge, mut all, mut first) = (0, 0, None);
        for w in 4..=128 { for h in 2..=w {
            let (p, t, s) = limits(w, h, c.max(1), shared);
            all += 1;
            if p < t.min(s) { edge += 1; if first.is_none_or(|(a, _, _)| w * h < a) { first = Some((w * h, w, h)); } }
        } }
        println!("  the ports are the limit in {edge} of {all} boxes{}", first.map_or(String::new(), |(a, w, h)| format!(", the smallest {w}x{h} = {a}")));
        for (w, h) in [(26, 26), (40, 40), (64, 64), (96, 96), (128, 26), (128, 40), (128, 64), (128, 96), (128, 128)] {
            let (p, t, s) = limits(w, h, c.max(1), shared);
            // Above which number of tiles a smelter the ports stop mattering.
            println!("  {w:>3}x{h:<3} ports {p:>5}  tiles {t:>5}  at most {:>5}   ports matter only below {:.2} tiles a smelter", p.min(t).min(s), (w * h) as f64 / p as f64);
        }
    }
}
