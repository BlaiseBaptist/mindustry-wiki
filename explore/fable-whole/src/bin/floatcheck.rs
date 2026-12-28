//! floatcheck <print files...>: rule P8 check of exact-form prints. Each print must be wired, run
//! at full speed under Nominal timing, and under Float timing with a rich supply (every inlet
//! offered MULT = n/d times what its smelter uses, default 5/4) reach an exactly repeating state in which every smelter
//! crafts at full Float speed. Prints one line per file; exit code 1 if any print fails.
use fable_whole::layout::Layout;
use fable_whole::{power, sim};
fn main() {
    let mut bad = 0;
    let mult: (u32, u32) = std::env::var("MULT").ok().map(|s| { let (a, b) = s.split_once('/').unwrap(); (a.parse().unwrap(), b.parse().unwrap()) }).unwrap_or((5, 4));
    let files: Vec<String> = std::env::args().skip(1).collect();
    let results: Vec<String> = std::thread::scope(|s| {
        let hs: Vec<_> = (0..4).map(|t| { let files = &files; s.spawn(move || {
            let mut out = vec![];
            for (i, f) in files.iter().enumerate() { if i % 4 != t { continue; }
                let l = Layout::from_text(&std::fs::read_to_string(f).unwrap());
                let wired = power::powered(&l).map(|p| l.tiles.iter().zip(p).all(|(t, p)| !matches!(t.block, fable_whole::layout::Block::Smelter) || p)).unwrap_or(false);
                let nom = matches!(sim::judge(&l, 3_000_000), Ok(Some(v)) if v.full);
                let (w, h) = l.dims();
                let fl = sim::judge_float_x(&l, mult, 600_000_000);
                let ok = wired && nom && matches!(&fl, Ok(Some(v)) if v.full);
                out.push((i, format!("{} {f}: {w}x{h} k={} area {} cost {} wired {wired} nominal {nom} float {}", if ok { "OK  " } else { "FAIL" }, l.smelters(), l.area(), l.cost(),
                    match fl { Ok(Some(v)) => format!("repeats from {} every {} silicon {} full {}", v.start, v.period, v.silicon, v.full), Ok(None) => "no repeat".into(), Err(e) => format!("{e:?}") })));
            }
            out }) }).collect();
        let mut all: Vec<(usize, String)> = hs.into_iter().flat_map(|h| h.join().unwrap()).collect();
        all.sort(); all.into_iter().map(|x| x.1).collect()
    });
    for r in results { if r.starts_with("FAIL") { bad += 1; } println!("{r}"); }
    std::process::exit(if bad > 0 { 1 } else { 0 });
}
