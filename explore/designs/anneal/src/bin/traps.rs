//! traps SEED SECONDS ASK|full PRINT.json...: how often ../traps.rs catches a print that stays slow for ever.
use sim2::print::Print;
#[path = "../traps.rs"]
mod traps;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    for f in &a[4..] {
        let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
        let ask: f64 = a[3].parse().unwrap_or(p.want);
        let mut rng = traps::Dice(a[1].parse().unwrap());
        let end = std::time::Instant::now() + std::time::Duration::from_secs_f64(a[2].parse().unwrap());
        let (mut runs, mut bad, mut first, mut worst) = ([0; 3], [0; 3], vec![], 0f64);
        while std::time::Instant::now() < end {
            let kind = rng.below(3);
            let (m, how) = traps::trap(&p, ask / p.want, ask / 1.5, kind, &mut rng).unwrap_or((99.0, "coal or sand got out, or no power".into()));
            runs[kind] += 1;
            worst = worst.max(m);
            if m > 0.0 { bad[kind] += 1; if first.len() < 3 { first.push(format!("{how}: {m:.2}")); } }
        }
        println!("{} at {ask}: slow for ever in {bad:?} of {runs:?} runs (placed, reversed, random tiles), at most {worst:.2} smelters {first:?}", f.rsplit('/').next().unwrap());
    }
}
