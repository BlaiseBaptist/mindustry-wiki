mod cases;
mod defs;
mod print;
mod search;
mod world;
use std::io::Write;

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let num = |i: usize, d: u64| a.get(i).and_then(|s| s.parse().ok()).unwrap_or(d);
    match a.get(1).map(|s| s.as_str()) {
        // fuzz FROM COUNT TICKS: random prints for game/Compare.java
        Some("fuzz") => {
            let mut out = std::io::stdout().lock();
            for seed in num(2, 0)..num(2, 0) + num(3, 100) {
                let (site, start) = cases::random(seed);
                match cases::write(&format!("random-{seed}"), &site, &start, num(4, 2000)) {
                    Ok(s) => out.write_all(s.as_bytes()).unwrap(),
                    Err(e) => eprintln!("{seed}: {e}"),
                }
            }
        }
        // show FILE CASE TICK
        Some("show") => print!("{}", cases::show(&std::fs::read_to_string(&a[2]).unwrap(), &a[3], num(4, 1))),
        // search SPEC WxH SEEDS SECONDS [SEED0 [START]]: one thread a seed
        Some("search") => {
            let (w, h) = a[3].split_once('x').unwrap();
            let s = search::Search::new(search::spec(&a[2]), w.parse().unwrap(), h.parse().unwrap());
            let (seeds, tries, from) = (num(4, 4), num(5, 20), num(6, 0));
            let begin = a.get(7).map(|f| print::Print::read(&std::fs::read_to_string(f).unwrap()));
            let begin = begin.as_ref();
            let found: Vec<_> = std::thread::scope(|t| {
                let hs: Vec<_> = (0..seeds).map(|k| { let s = &s; t.spawn(move || s.run(from + k, tries, begin)) }).collect();
                hs.into_iter().map(|h| h.join().unwrap()).collect()
            });
            let best = found.iter().max_by(|a, b| a.0.total_cmp(&b.0)).unwrap();
            println!("{} {}x{}: {} of {} seeds, best {:.3}", a[2], w, h, found.iter().filter(|f| f.0 >= 2.0).count(), seeds, best.0);
            if let Some(p) = &best.1 { print!("{}", p.draw()); if best.0 >= 2.0 { std::fs::create_dir_all("found").unwrap(); std::fs::write(format!("found/{}-{}x{}.json", a[2].replace([':', '+'], "-"), w, h), p.json()).unwrap() } }
            std::process::exit(if best.0 >= 2.0 { 0 } else { 1 });
        }
        // export N TICKS FILES: the first N hard tests of prints from plain.py as cases for game/run.sh
        Some("export") => for f in &a[4..] {
            let p = print::Print::read(&std::fs::read_to_string(f).unwrap());
            for k in 0..num(2, 6) {
                let (site, start) = p.site(&search::hard(k, num(3, 6000), 3)).unwrap();
                print!("{}", cases::write(&format!("{}-{}x{}-{k}", p.name, p.w, p.h), &site, &start, num(3, 6000)).unwrap());
            }
        },
        // lasting N TICKS FILES: runs model/Lasting.bend's rules beside every generator and power graph of N hard tests
        Some("lasting") => {
            let (mut taken, mut ticks, mut bad, mut dark, mut short) = (0u64, 0u64, 0u64, 0u64, 0u64);
            for f in &a[4..] {
                let p = print::Print::read(&std::fs::read_to_string(f).unwrap());
                for k in 0..num(2, 6) {
                    let (site, start) = p.site(&search::hard(k, num(3, 6000), 5)).unwrap();
                    let mut w = cases::world(&site, &start).unwrap();
                    // held, left of each generator
                    let mut model = vec![(0u32, 0u32); w.bs.len()];
                    let last = |b: &world::B| match defs::def(b.def).name.as_str() { "combustion-generator" => 120, "differential-generator" => 220, "steam-generator" => 89, _ => 839 };
                    let mut lit = vec![false; w.bs.len()];
                    for _ in 0..num(3, 6000) {
                        w.tick();
                        // never_short: full power for every user just when the fires of the tick before cover it
                        for g in &w.graphs {
                            let made: f64 = g.makers.iter().filter(|&&i| lit[i]).map(|&i| defs::def(w.bs[i].def).make as f64).sum();
                            if g.makers.iter().any(|&i| defs::def(w.bs[i].def).kind == defs::Kind::Mains) || g.needed == 0.0 { continue }
                            let full = made + 1e-4 >= g.needed as f64;
                            for &i in &g.users { let b = &w.bs[i]; if defs::def(b.def).kind == defs::Kind::Load && full != (b.status >= 0.9999) { bad += 1 } }
                            short += !full as u64;
                        }
                        for i in 0..w.bs.len() {
                            let b = &w.bs[i];
                            if defs::def(b.def).kind != defs::Kind::Burner { continue }
                            let (h, l) = model[i];
                            // Items an unloader took again are gone; all others are `comes`.
                            if b.seen.0 < h { taken += 1 }
                            let h = b.seen.0.max(h.min(b.seen.0));
                            let (h, l, on) = if l > 0 { (h, l - 1, true) } else if h > 0 { (h - 1, last(b), true) } else { (0, 0, false) };
                            model[i] = (h, l);
                            lit[i] = b.b > 0.0;
                            ticks += 1;
                            dark += !on as u64;
                            bad += (on != lit[i] || h != b.seen.1) as u64;
                        }
                    }
                }
            }
            println!("{ticks} generator ticks, {dark} dark, {short} short plant ticks, {taken} times an item was taken out again, {bad} differ");
        }
        // test FILE [N] [TICKS]: the hard tests on a print from plain.py
        Some("test") => {
            let p = print::Print::read(&std::fs::read_to_string(&a[2]).unwrap());
            let r = p.run(&print::Test::default());
            print!("{}{:?}\n", p.draw(), r);
            if a.last().map(|x| x == "each") == Some(true) { for k in 0..num(3, 24) { let a = p.run(&search::hard(k, num(4, 24_000), 7)).unwrap(); println!("{k}: out {:.3} first {} short {} least {:.3} cover {:.4} foreign {}", a.out, a.first, a.short, a.least, a.cover, a.foreign) } }
            println!("passes {:.3}", search::tough(&p, num(4, 24_000), num(3, 24), 7, true));
        }
        _ => eprintln!("commands: fuzz, show"),
    }
}
