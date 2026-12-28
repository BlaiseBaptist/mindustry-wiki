//! study <k> <w> <h> [sample]: every merged (coal and sand share a belt) print
//! of k smelters in a w x h box, decided under every tile order (or a
//! sample of orders when there are too many) and three belt choices.
use mixed::model::*;
use mixed::search::*;
use std::collections::BTreeMap;

fn perms(n: usize) -> Vec<Vec<usize>> {
    fn rec(cur: &mut Vec<usize>, used: &mut Vec<bool>, out: &mut Vec<Vec<usize>>) {
        if cur.len() == used.len() { out.push(cur.clone()); return; }
        for i in 0..used.len() { if !used[i] { used[i] = true; cur.push(i); rec(cur, used, out); cur.pop(); used[i] = false; } }
    }
    let mut out = vec![];
    rec(&mut vec![], &mut vec![false; n], &mut out);
    out
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let k: usize = a[1].parse().unwrap();
    let w: i32 = a[2].parse().unwrap();
    let h: i32 = a[3].parse().unwrap();
    let sample: usize = a.get(4).map(|s| s.parse().unwrap()).unwrap_or(720);
    let cfg = Config { k, w, h, want_mixed: Some(true), orders: 0, limit: 400_000, stop_at_first: false, keep_all: true, want_clean: false, extra_inlets: false };
    let mut designs = vec![];
    search(&cfg, &mut designs);
    let mut total: BTreeMap<String, u64> = BTreeMap::new();
    let mut any_full = 0;
    let mut any_jam = 0;
    let mut both = 0;
    for f in &designs {
        let n = f.design.tiles.len();
        let ps: Vec<Vec<usize>> = if n <= 6 { perms(n) } else { orders(n, sample).into_iter().map(|x| x.1).collect() };
        let mut tally: BTreeMap<String, u64> = BTreeMap::new();
        for kind in ["conveyor", "titanium", "titanium outlets"] {
            let d = with_belts(&f.design, kind);
            for p in &ps {
                let dp = d.permuted(p);
                let v = dp.decide(400_000).expect("no repeat");
                let fed_ok = v.fed.iter().zip(&dp.inlets).all(|(x, i)| *x * i.den == i.num * v.period);
                let key = if v.fault {
                    "fault".to_string()
                } else if v.full(k as u64) && fed_ok {
                    "full".to_string()
                } else if v.silicon == 0 {
                    // where the jam stands: the smelter's buffers
                    let mut s = dp.machine(Timing::Nominal).unwrap().1;
                    let m = dp.machine(Timing::Nominal).unwrap().0;
                    for _ in 0..v.start { m.tick(&mut s); }
                    let b: Vec<String> = s.cells.iter().filter_map(|c| if let Cell::Smelt { coal, sand, .. } = c { Some(format!("c{coal}a{sand}")) } else { None }).collect();
                    format!("jam {}", b.join(","))
                } else {
                    format!("partial {}/{}", v.silicon, v.period)
                };
                *tally.entry(key.clone()).or_default() += 1;
                *total.entry(key).or_default() += 1;
            }
        }
        let full = tally.get("full").copied().unwrap_or(0);
        let jam: u64 = tally.iter().filter(|(k, _)| k.starts_with("jam")).map(|x| x.1).sum();
        if full > 0 { any_full += 1; }
        if jam > 0 { any_jam += 1; }
        if full > 0 && jam > 0 { both += 1; }
        let ins: Vec<String> = f.design.inlets.iter().map(|i| { let t = &f.design.tiles[i.tile]; format!("{:?}@({},{}){}", i.item, t.x, t.y, if i.side { "s" } else { "b" }) }).collect();
        println!("{} | {} | clean={} | {:?}", render(&f.design.tiles).join("/"), ins.join(" "), f.clean, tally);
    }
    println!("TOTAL {w}x{h}: {} merged labelled prints; {any_full} run at full rate in some order/belts, {any_jam} jam in some, {both} both; outcomes {:?}", designs.len(), total);
}
