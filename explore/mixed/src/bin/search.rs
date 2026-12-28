//! search <k> <w> <h> <any|sep|mix> [orders] [all]
//! Enumerates every print of k smelters in a w x h box (sound filters, then
//! simulation of each labelling under a few orders and belt types).
use mixed::model::render;
use mixed::search::*;

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let k: usize = a[1].parse().unwrap();
    let w: i32 = a[2].parse().unwrap();
    let h: i32 = a[3].parse().unwrap();
    let want_mixed = match a[4].as_str() { "sep" => Some(false), "mix" => Some(true), _ => None };
    let orders: usize = a.get(5).map(|s| s.parse().unwrap()).unwrap_or(2);
    let all = a.get(6).map(|s| s == "all").unwrap_or(false);
    let want_clean = std::env::var("CLEAN").is_ok();
    let cfg = Config { k, w, h, want_mixed, orders, limit: 400_000, stop_at_first: !all, keep_all: false, want_clean, extra_inlets: std::env::var("EXTRA").is_ok() };
    let mut found = vec![];
    let t = std::time::Instant::now();
    let st = search(&cfg, &mut found);
    println!("k={k} {w}x{h} {:?}: grids {} before-power {} structural {} labellings {} clean {} running {} ({:.1}s)",
        a[4], st.grids, st.prepower, st.structural, st.labellings, st.clean, st.runs, t.elapsed().as_secs_f64());
    for f in found.iter().take(if all { 20 } else { 1 }) {
        println!("--- clean={} mixed={} order={} belts={} cost={} cycle from {} period {} silicon {}", f.clean, f.mixed, f.order, f.belts, f.design.cost(), f.verdict.start, f.verdict.period, f.verdict.silicon);
        for r in render(&f.design.tiles) { println!("  {r}"); }
        let ins: Vec<String> = f.design.inlets.iter().map(|i| { let t = &f.design.tiles[i.tile]; format!("{:?}@({},{}){}", i.item, t.x, t.y, if i.side {"side"} else {"behind"}) }).collect();
        println!("  inlets {}  outlets {:?}", ins.join(" "), f.design.outlets.iter().map(|&o| (f.design.tiles[o].x, f.design.tiles[o].y)).collect::<Vec<_>>());
    }
}
