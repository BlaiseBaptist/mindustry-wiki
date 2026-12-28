//! plane K [OUT.json]: the smallest print of the family for K smelters.
//! plane stack AB.json A.json: the stack of B on A, and A alone, for the checks.
//! plane all: exact area and cost for every k, and whether each builds without a fault at its seams.
use search_plane::{family::*, plane::seams, print::outside};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let ps = Pieces::load(&std::env::var("PIECES").unwrap_or("modules".into()));
    let best = |k: usize| ps.plans(k).into_iter().map(|p| { let q = ps.build(k, &p); (p.w * p.h, q.cost() as i64, p, q) }).min_by_key(|t| (t.0, t.1));
    let row = |k: usize| best(k).map(|(area, cost, p, q)| {
        let bad = seams(&q, |x, y| ps.owner(k, &p, x, y));
        (format!("{k}\t{}x{}\t{area}\t{:.3}\t{cost}\t{}\t{}\t{}", p.w, p.h, area as f64 / k as f64, q.inlets.len(), q.outlets.len(), bad.len()), q, bad)
    });
    println!("k\tbox\ttiles\tper smelter\tcost\tinlets\toutlets\tseam faults");
    if a[0] == "all" { for k in 1..=2800 { if let Some((s, _, _)) = row(k) { println!("{s}"); } } return; }
    if a[0] == "stack" {
        // The piece A with a B on it, and A alone.
        let w = ps.a.as_ref().unwrap().size.0;
        for (k, put, f) in [(40, vec![(What::A, 0, 0, false, false), (What::B, 0, H, false, false)], &a[1]), (20, vec![(What::A, 0, 0, false, false)], &a[2])] {
            let p = Plan { w, h: 2 * H + 1, put, deep: true };
            let mut q = ps.build(k, &p);
            q.name = format!("A {k}");
            std::fs::write(f, outside(&q).json()).unwrap();
        }
        return;
    }
    let k = a[0].parse().unwrap();
    let (s, mut q, bad) = row(k).expect("no print for this k");
    println!("{s}");
    bad.iter().for_each(|b| println!("{b}"));
    q.name = format!("k{k}");
    if let Some(f) = a.get(1) { std::fs::write(f, outside(&q).json()).unwrap(); }
}
