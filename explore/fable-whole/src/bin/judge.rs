//! judge <file>: each block of picture lines (rows from the top, one tile of border all round,
//! `c`/`a` in the border marking coal/sand feeds) is wired greedily, run with Nominal timing
//! until its state repeats, and reported. `# name` lines name the blocks.
use fable_whole::layout::*;
use fable_whole::{power, sim};

fn main() {
    let text = std::fs::read_to_string(std::env::args().nth(1).expect("file")).unwrap();
    let mut name = String::new();
    let mut rows: Vec<String> = vec![];
    let mut fails = 0;
    let mut flush = |name: &str, rows: &mut Vec<String>| {
        if rows.is_empty() { return; }
        let r: Vec<&str> = rows.iter().map(|s| s.as_str()).collect();
        let mut l = Layout::parse(&r, true);
        let wired = power::wire(&mut l);
        let (w, h) = l.dims();
        let mode = std::env::var("FLOAT").ok();
        let verdict = match mode.as_deref() { Some("rich") => sim::judge_float(&l, true, 400_000_000), Some(_) => sim::judge_float(&l, false, 1_000_000_000), None => sim::judge(&l, 2_000_000) };
        match verdict {
            Ok(Some(v)) => {
                if !v.full { fails += 1; }
                println!("{} {name}: {w}x{h} area {} cost {} smelters {} wired {wired} | repeats from tick {} every {} : silicon {} coal {} sand {} fault {}",
                    if v.full { "RUNS " } else { "FAILS" }, l.area(), l.cost(), v.smelters, v.start, v.period, v.silicon, v.coal, v.sand, v.fault);
            }
            Ok(None) => { fails += 1; println!("FAILS {name}: no repeat found"); }
            Err(e) => { fails += 1; println!("FAILS {name}: {e:?}"); }
        }
        rows.clear();
    };
    for line in text.lines() {
        if let Some(n) = line.strip_prefix('#') { flush(&name, &mut rows); name = n.trim().to_string(); }
        else if line.trim().is_empty() { flush(&name, &mut rows); }
        else { rows.push(line.to_string()); }
    }
    flush(&name, &mut rows);
    if fails > 0 { std::process::exit(1); }
}
