//! plane OUT.json N ROWS full.json [last.json]: N full pieces in ROWS (1, 2) layers, and one more for the rest.
use search_plane::{plane::*, print::outside};
use sim2::print::Print;
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let load = |f: &String| { let print = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
        // The piece's box, which can be wider than its tiles: from its name.
        let size = print.name.split_whitespace().find_map(|w| { let (a, b) = w.trim_end_matches(',').split_once('x')?; Some((a.parse().ok()?, b.parse().ok()?)) }).unwrap_or(print.size());
        Piece { size, print } };
    let (n, rows) = (a[1].parse().unwrap(), a[2].parse().unwrap());
    let full = load(&a[3]);
    let last = a.get(4).map(load);
    let k = n * full.print.smelters() + last.as_ref().map_or(0, |l| l.print.smelters());
    let p = plane(&format!("k{k}"), &full, last.as_ref(), n, rows);
    let (w, h) = p.size();
    let fw = full.size.0;
    let bad = seams(&p, |x, y| (x / fw, y / full.size.1));
    println!("k {k}: {w}x{h} = {}, {:.3} tiles a smelter, cost {}, {} inlets, {} outlets; faults at seams: {bad:?}", w * h, (w * h) as f64 / k as f64, p.cost(), p.inlets.len(), p.outlets.len());
    let mut q = outside(&p);
    q.name = format!("k{k} {w}x{h}");
    std::fs::write(&a[0], q.json()).unwrap();
}
