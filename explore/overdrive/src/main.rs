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
        // test FILE [N] [TICKS]: the hard tests on a print from plain.py
        Some("test") => {
            let p = print::Print::read(&std::fs::read_to_string(&a[2]).unwrap());
            let r = p.run(&print::Test::default());
            print!("{}{:?}\n", p.draw(), r);
            println!("passes {:.3}", search::tough(&p, num(4, 24_000), num(3, 24), 7, true));
        }
        _ => eprintln!("commands: fuzz, show"),
    }
}
