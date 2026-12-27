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
