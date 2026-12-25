use blueprint::*;
use std::sync::{Arc, Mutex, atomic::{AtomicUsize, Ordering}};
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let v: serde_json::Value = serde_json::from_slice(&std::fs::read(&a[1]).unwrap()).unwrap();
    let copies: Vec<f64> = a[2].split(',').map(|x| x.parse().unwrap()).collect();
    let wide = a.get(3).is_some();
    for c in copies {
        let plan: Plan = serde_json::from_value(v["plan"].clone()).unwrap();
        let opts: FactoryOpts = serde_json::from_value(v["opts"].clone()).unwrap();
        let mut fed = feed(&plan, c, &FeedOpts { generators: 0.0, ..Default::default() });
        fed.boosters = Some(1.0);
        fed.generators = Some(0.0);
        println!("== copies {c} fits {} why {:?} {} raw {:?} liq {:?}", fed.unit_fits, fed.why,
            fed.stages.iter().map(|s| format!("{}:{}", &s.block[..4], s.count)).collect::<Vec<_>>().join(" "),
            fed.raw.iter().map(|(k, r)| format!("{k}:{r:.1}")).collect::<Vec<_>>(), fed.liquid_output_rates);
        let mut ps = vec![];
        let folds: Vec<i32> = if wide { (21..=46).collect() } else { vec![21, 24, 28, 32, 34, 36, 38, 40, 42] };
        for f in folds { for turn in [1, 2] { for order in 0..4 { for split in [false, true] { for bay in [false, true] {
            if bay && (turn == 2 || order != 0) { continue; }
            ps.push((f, turn, order, split, bay));
        }}}}}
        let ps = Arc::new(ps);
        let n = Arc::new(AtomicUsize::new(0));
        let out = Arc::new(Mutex::new(vec![]));
        let hs: Vec<_> = (0..4).map(|_| {
            let (ps, n, out) = (ps.clone(), n.clone(), out.clone());
            let raw = serde_json::to_string(&fed).unwrap();
            let ov = opts.overdrive.clone();
            let credits = plan.credits.clone();
            std::thread::Builder::new().stack_size(64 << 20).spawn(move || {
                let fed: Fed = serde_json::from_str(&raw).unwrap();
                loop {
                    let i = n.fetch_add(1, Ordering::SeqCst);
                    if i >= ps.len() { break; }
                    let (f, turn, order, split, bay) = ps[i];
                    let mut la = LayoutArgs { optimize_grid: true, fed: fed.clone(), ..Default::default() };
                    la.overdrive = ov.clone();
                    la.banked_lanes = true; la.allow_shared_fuel = true; la.compact = true; la.compact_across = true;
                    la.fold = f; la.unit_turn = turn; la.fold_order = order; la.split_banks = split; la.bay_first = bay;
                    la.credits = Some(credits.clone());
                    let t = std::time::Instant::now();
                    let r = layout(&fed.stages, &la);
                    let ms = t.elapsed().as_millis();
                    let r = match r { Ok(Some(l)) => Ok((l.width * l.height, l.width, l.height, inlets_packed(&l), l.ports.overdrive.as_ref().map_or(0, |o| o.at.len()))), Ok(None) => Err("none".into()), Err(e) => Err(e) };
                    out.lock().unwrap().push((r, ps[i], ms));
                }
            }).unwrap()
        }).collect();
        for h in hs { h.join().unwrap(); }
        let out = out.lock().unwrap();
        let mut ok: Vec<_> = out.iter().filter_map(|(r, p, ms)| r.as_ref().ok().map(|x| (*x, *p, *ms))).collect();
        ok.sort();
        for o in ok.iter().take(6) { println!("  {:?} total {}", o, o.0 .0 as f64 * c); }
        let mut errs = std::collections::BTreeMap::new();
        for (r, _, _) in out.iter() { if let Err(e) = r { *errs.entry(e.split(" into ").next().unwrap().to_string()).or_insert(0) += 1; } }
        let mut errs: Vec<_> = errs.into_iter().collect(); errs.sort_by_key(|e| -e.1);
        println!("  ok {} avg ms {} errs {:?}", ok.len(), out.iter().map(|o| o.2).sum::<u128>() / out.len() as u128, &errs[..errs.len().min(6)]);
    }
}
