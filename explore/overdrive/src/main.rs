mod cases;
mod defs;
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
        _ => eprintln!("commands: fuzz, show"),
    }
}
