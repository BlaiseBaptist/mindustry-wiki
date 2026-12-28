mod anneal;
mod families;
mod layout;
mod sim;
mod trace;

use layout::*;
use sim::Timing;

pub fn show(name: &str, l: &Layout) {
    let (x0, y0, x1, y1) = l.tight();
    let c = l.check();
    let (w, h) = (x1 - x0 + 1, y1 - y0 + 1);
    println!("== {name}: k={} box {}x{} area {} cost {} violations {:?}", l.smelters.len(), w, h, w * h, l.cost(), c);
    for (a, b) in l.render().iter().zip(l.render_ports()) {
        println!("  {a}   {b}");
    }
    let nodes = l.nodes();
    let mut s = format!("  grid -> node {:?};", nodes.get(l.grid_node));
    for (n, t) in &l.links {
        match t {
            Target::Node(m) => s += &format!(" N{:?}->N{:?}", nodes[*n], nodes[*m]),
            Target::Smelter(k) => s += &format!(" N{:?}->S{:?}", nodes[*n], l.smelters[*k]),
        }
    }
    println!("{s}");
}

pub fn run(name: &str, l: &Layout, shuffles: u64) -> bool {
    show(name, l);
    if l.check().violations() > 0 {
        println!("  STATIC CHECK FAILS");
        return false;
    }
    let mut all = true;
    for sh in 0..=shuffles {
        let v = verify(l, Timing::Nominal, sh, 5_000_000);
        println!(
            "  order {sh}: {} cycle from tick {} period {} : silicon {} coal {} sand {} per period (need {} {} {}){}",
            if v.ok { "RUNS" } else { "FAILS" },
            v.start,
            v.period,
            v.silicon,
            v.coal,
            v.sand,
            l.smelters.len() as u64 * v.period / 40,
            l.smelters.len() as u64 * v.period / 40,
            l.smelters.len() as u64 * v.period / 20,
            if v.fault { " FAULT" } else { "" }
        );
        all &= v.ok;
    }
    all
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    match args.get(1).map(|s| s.as_str()) {
        Some("validate") => {
            let path = args.get(2).map(|s| s.as_str()).unwrap_or("../../tests/fixtures/traces/silicon.json");
            let (ok, total, notes) = trace::validate(path, true);
            for n in notes {
                println!("{n}");
            }
            println!("VALIDATE {ok}/{total} traces match bit for bit");
        }
        Some("slabs") => {
            for r in 1..=9 {
                for odd in [false, true] {
                    let l = families::slabs(r, odd);
                    run(&format!("slabs r={r} odd={odd}"), &l, 2);
                }
            }
        }
        Some("column") => {
            let a: Vec<i32> = args[2..].iter().map(|s| s.parse().unwrap()).collect();
            for k in a[0]..=a[1] {
                let l = families::column(k);
                let ok = run(&format!("column k={k}"), &l, 2);
                println!("COLUMN k={k} area {} ok {ok}", l.w * l.h);
            }
        }
        Some("band3") | Some("band6") => {
            let a: Vec<i32> = args[2..].iter().map(|s| s.parse().unwrap()).collect();
            for k in a[0]..=a[1] {
                let l = if args[1] == "band3" { families::band3(k) } else { families::band6(k) };
                let ok = run(&format!("{} k={k}", args[1]), &l, a.get(2).copied().unwrap_or(2) as u64);
                println!("{} k={k} box {}x{} area {} cost {} ok {ok}", args[1].to_uppercase(), l.w, l.h, l.w * l.h, l.cost());
            }
        }
        Some("periodic") => {
            // periodic maxdensity*100 iters restarts: every (h, p, s) with h*p/s below the target.
            let a: Vec<u64> = args[2..].iter().map(|s| s.parse().unwrap()).collect();
            let mut jobs = vec![];
            for h in 3..=6i32 {
                for p in 2..=14i32 {
                    for s in 1..=12usize {
                        let d = (h * p) as f64 / s as f64;
                        if d * 100.0 < a[0] as f64 && d >= 6.9 && (s as i32) * 4 <= h * p && h * p <= 64 {
                            jobs.push((h, p, s));
                        }
                    }
                }
            }
            jobs.sort_by(|x, y| ((x.0 * x.1) as f64 / x.2 as f64).partial_cmp(&((y.0 * y.1) as f64 / y.2 as f64)).unwrap());
            println!("{} cells to try", jobs.len());
            let next = std::sync::atomic::AtomicUsize::new(0);
            std::thread::scope(|sc| {
                for t in 0..4u64 {
                    let (jobs, next) = (&jobs, &next);
                    let (it, rs) = (a[1], a[2]);
                    sc.spawn(move || loop {
                        let i = next.fetch_add(1, std::sync::atomic::Ordering::SeqCst);
                        if i >= jobs.len() {
                            return;
                        }
                        let (h, p, s) = jobs[i];
                        let found = anneal::search_periodic(h, p, s, 3, it, 7 + t * 1000 + i as u64, rs);
                        match found {
                            Some(cell) => {
                                let l = anneal::tile_cell(&cell, 5).to_layout();
                                let ok = verify(&l, Timing::Nominal, 0, 2_000_000).ok && verify(&l, Timing::Nominal, 2, 2_000_000).ok;
                                println!("PERIODIC h={h} p={p} s={s} density {:.3} FOUND (5 copies run: {ok})\n{}", (h * p) as f64 / s as f64,
                                    l.render().iter().map(|r| format!("  {r}")).collect::<Vec<_>>().join("\n"));
                            }
                            None => println!("PERIODIC h={h} p={p} s={s} density {:.3}: none", (h * p) as f64 / s as f64),
                        }
                    });
                }
            });
        }
        Some("edgeband") => {
            let a: Vec<i32> = args[2..].iter().map(|s| s.parse().unwrap()).collect();
            let l = families::edgeband(a[0], a[1]);
            let ok = run(&format!("edgeband len={} g={}", a[0], a[1]), &l, 1);
            println!("EDGEBAND len={} g={} k={} ok {ok}", a[0], a[1], l.smelters.len());
        }
        Some("frame") => {
            let a: Vec<i32> = args[2..].iter().map(|s| s.parse().unwrap()).collect();
            let l = families::frame(a[0], a[1], a[2]);
            let c = l.check();
            println!("FRAME {}x{} g={} k={} violations {:?}", a[0], a[1], a[2], l.smelters.len(), c);
            if a.len() > 3 {
                show("frame", &l);
            }
            for sh in 0..2 {
                let t = std::time::Instant::now();
                let v = verify(&l, Timing::Nominal, sh, 3_000_000);
                println!("  order {sh}: ok {} cycle from {} period {} silicon {} (need {}) fault {} in {:?}", v.ok, v.start, v.period, v.silicon,
                    l.smelters.len() as u64 * v.period / 40, v.fault, t.elapsed());
            }
        }
        Some("table") => {
            // table kmax: best design found per k among the families, each run to a repeated state.
            let kmax: i32 = args[2].parse().unwrap();
            // Frames: smallest W x H holding each k (smelters beyond k are dropped by trimming bands).
            let mut frame_best: std::collections::HashMap<i32, (i32, i32, i32)> = Default::default();
            for w in 10..=128 {
                for h in w..=128 {
                    let k = families::frame(w, h, 6).smelters.len() as i32;
                    let e = frame_best.entry(k).or_insert((w, h, w * h));
                    if w * h < e.2 {
                        *e = (w, h, w * h);
                    }
                }
            }
            for k in 1..=kmax {
                let mut cands: Vec<(String, Layout)> = vec![];
                if k <= 36 { cands.push(("column".into(), families::column(k))); }
                if k <= 13 { let r = (k + 1) / 2; cands.push(("slabs".into(), families::slabs(r, k % 2 == 1))); }
                if k <= 102 { cands.push(("band6".into(), families::band6(k))); }
                if k <= 51 { cands.push(("band3".into(), families::band3(k))); }
                if k > 102 {
                    let mut fs: Vec<(i32, i32, i32)> = frame_best.iter().filter(|(kk, _)| **kk >= k).map(|(_, v)| *v).collect();
                    fs.sort_by_key(|v| v.2);
                    for &(w, h, _) in fs.iter().take(6) {
                        cands.push((format!("frame{w}x{h}"), families::trim(families::frame(w, h, 6), k as usize)));
                    }
                }
                let mut best: Option<(i32, usize, String, bool, u64)> = None;
                for (name, l) in cands {
                    if l.smelters.len() != k as usize || l.check().violations() > 0 { continue; }
                    let (x0, y0, x1, y1) = l.tight();
                    let (w, h) = (x1 - x0 + 1, y1 - y0 + 1);
                    if w > 128 || h > 128 { continue; }
                    let key = (w * h, l.cost());
                    if best.as_ref().map_or(true, |b| key < (b.0, b.1)) {
                        let v0 = verify(&l, Timing::Nominal, 0, 3_000_000);
                        let v1 = verify(&l, Timing::Nominal, 1, 3_000_000);
                        if v0.ok && v1.ok {
                            best = Some((w * h, l.cost(), format!("{name} {w}x{h}"), true, v0.period));
                        }
                    }
                }
                match best {
                    Some((a, c, n, _, p)) => println!("TABLE k={k} area {a} per-smelter {:.2} cost {c} {n} (cycle period {p}, 2 orders run)", a as f64 / k as f64),
                    None => println!("TABLE k={k} none"),
                }
            }
        }
        Some("long") => {
            // long ticks: plain runs of the main patterns under 6 tile orders.
            let n: u64 = args[2].parse().unwrap();
            let pats: Vec<(&str, Layout)> = vec![
                ("column k=36", families::column(36)),
                ("column k=35", families::column(35)),
                ("slabs k=12", families::slabs(6, false)),
                ("band6 k=102", families::band6(102)),
                ("band3 k=51", families::band3(51)),
                ("frame 128x128 k=226", families::frame(128, 128, 6)),
            ];
            for (name, l) in pats {
                let k = l.smelters.len() as u64;
                for sh in 0..6 {
                    let (m, order) = l.compile(Timing::Nominal, sh);
                    let mut st = m.start(order);
                    let (mut si, mut last) = (0u64, 0u64);
                    for t in 1..=n {
                        si += m.step(&mut st).silicon;
                        if t == n - 40_000 { last = si; }
                    }
                    let need = k * n / 40;
                    println!("LONG {name} order {sh}: {n} ticks, silicon {si}, nominal {need}, behind {}, last 40000 ticks {} (nominal {}), fault {}",
                        need as i64 - si as i64, si - last, k * 1000, st.fault);
                }
            }
        }
        Some("patterns") => {
            println!("Legend, left: > ^ < v conveyor, r u l d titanium, S/s smelter, N node. Right: C coal inlet, A sand inlet, O outlet, - other belt, # smelter.");
            println!("Inlets are fed from outside across the edge they sit on: from behind where the belt's back faces out, else from the side.\n");
            for (name, l) in [
                ("column k=4 (2 x 7k/2; one period = 7 rows, 2 smelters)", families::column(4)),
                ("column k=5 (odd tail)", families::column(5)),
                ("slabs k=6 (7 x k)", families::slabs(3, false)),
                ("band3 k=4 (3 x 2.5k)", families::band3(4)),
                ("band6 k=8 (6 x 1.25k)", families::band6(8)),
                ("edge band, 6 smelters per outlet", families::edgeband(27, 6)),
                ("frame 24x24 (same construction as 128x128)", families::frame(24, 24, 6)),
            ] {
                show(name, &l);
                println!();
            }
        }
        Some("anneal") => {
            // anneal k w h iters restarts seed
            let a: Vec<u64> = args[2..].iter().map(|s| s.parse().unwrap()).collect();
            let (k, w, h) = (a[0] as usize, a[1] as i32, a[2] as i32);
            let t = std::time::Instant::now();
            match anneal::search(w, h, k, a[3], a.get(5).copied().unwrap_or(1), a[4]) {
                Some(l) => {
                    run(&format!("anneal k={k} {w}x{h}"), &l, 3);
                }
                None => println!("anneal k={k} {w}x{h}: nothing found in {:?}", t.elapsed()),
            }
        }
        Some("scan") => {
            // scan k amin amax iters restarts: every box shape by increasing area, 4 threads.
            let a: Vec<u64> = args[2..].iter().map(|s| s.parse().unwrap()).collect();
            let k = a[0] as usize;
            for area in a[1]..=a[2] {
                let shapes: Vec<(i32, i32)> = (2..=area as i32)
                    .filter(|w| area as i32 % w == 0)
                    .map(|w| (w, area as i32 / w))
                    .filter(|&(w, h)| h >= 2 && w <= 128 && h <= 128 && (w - 1) * (h - 1) >= k as i32)
                    .collect();
                let found = std::sync::Mutex::new(None);
                std::thread::scope(|sc| {
                    for t in 0..4u64 {
                        let shapes = &shapes; let (it, rs) = (a[3], a[4]);
                        let found = &found;
                        sc.spawn(move || {
                            for (i, &(w, h)) in shapes.iter().enumerate() {
                                if found.lock().unwrap().is_some() {
                                    return;
                                }
                                if let Some(l) = anneal::search(w, h, k, it, 1000 * t + 17 * i as u64 + area, rs) {
                                    *found.lock().unwrap() = Some(l);
                                    return;
                                }
                            }
                        });
                    }
                });
                match found.into_inner().unwrap() {
                    Some(l) => {
                        let ok = run(&format!("scan k={k} area {area}"), &l, 3);
                        println!("SCAN k={k} best area {area} (all orders run: {ok})");
                        return;
                    }
                    None => println!("SCAN k={k} area {area}: none found in shapes {shapes:?}"),
                }
            }
        }
        _ => eprintln!("usage: pattern validate [fixture] | slabs"),
    }
}
