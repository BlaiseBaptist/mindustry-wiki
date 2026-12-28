//! grow <h> <p> <kp> <ends>: long strips of height h from a repeating middle.
//! 1. Solve the endless strip of period p with kp smelters (clean model, torus simulation).
//! 2. For each width w = 2*ends + p + j (j < p): fix the middle period to that pattern and let SAT
//!    fill the two ends with as many smelters as it can; simulate.
//! 3. Longer strips repeat the middle period. Every strip up to 128 wide is wired, simulated
//!    (Nominal, to a repeating state) and written to prints/strip-h<h>-w<w>.txt.
//! Output lines: `STRIP h w k area cost` for each strip that runs.
use fable_whole::layout::Layout;
use fable_whole::sat::{self, Kind, Outcome};
use fable_whole::{power, sim};

fn main() {
    let a: Vec<usize> = std::env::args().skip(1).map(|s| s.parse().unwrap()).collect();
    let (h, p, kp, ends) = (a[0] as i32, a[1] as i32, a[2], a[3] as i32);
    let secs: u64 = std::env::var("SECS").ok().and_then(|s| s.parse().ok()).unwrap_or(120);
    let tries: usize = std::env::var("TRIES").ok().and_then(|s| s.parse().ok()).unwrap_or(30);
    let pid = std::process::id();
    let spec = sat::Spec { w: p, h, k: kp, outlets: (kp + 6) / 7, links: 9, chain: 2 * (p + h) as usize, corner2: false, dirty: false, wrap: true, mixed: sat::env_flag("MIXED") };
    let (out, sol) = sat::find_in(sat::Model::build(spec), 200, 1800, &format!("grow{pid}_p"));
    let (pm, pbits) = match (out, sol) { (Outcome::Found(l, _), Some(s)) => { println!("period {p}x{h} with {kp} smelters:"); for r in l.render() { println!("    {r}"); } s } _ => { println!("no periodic pattern"); return; } };
    let pat: Vec<Vec<Kind>> = (0..p).map(|x| (0..h).map(|y| pm.kind(&pbits, x, y)).collect()).collect();
    let mut best: Vec<Option<(usize, Layout)>> = vec![];
    for j in 0..p {
        let w = 2 * ends + p + j;
        let mut k = (w as usize * kp + p as usize - 1) / p as usize + 3;
        let mut got = None;
        while k > 0 {
            let spec = sat::Spec { w, h, k, outlets: (k + 6) / 7, links: 9, chain: (2 * (ends + h)) as usize + 8, corner2: false, dirty: false, wrap: false, mixed: sat::env_flag("MIXED") };
            let mut m = sat::Model::build(spec);
            for x in 0..p { for y in 0..h { m.fix(ends + x, y, pat[x as usize][y as usize]); } }
            match sat::find_in(m, tries, secs, &format!("grow{pid}_{w}_{k}")).0 {
                Outcome::Found(l, _) => { got = Some((k, l)); break; }
                Outcome::Unsat(_) => {}
                Outcome::Unknown => println!("  w={w} k={k}: time limit"),
                Outcome::GaveUp => println!("  w={w} k={k}: candidates failed"),
            }
            k -= 1;
        }
        match &got { Some((k, _)) => println!("base w={w}: {k} smelters"), None => println!("base w={w}: nothing") }
        best.push(got);
    }
    std::fs::create_dir_all("prints").unwrap();
    let w0 = 2 * ends + p;
    for w in w0..=128 {
        let j = ((w - w0) % p) as usize; let r = (w - w0) / p;
        let Some((_, base)) = &best[j] else { continue };
        let mut l = base.stretch(ends, p, r);
        let wired = power::wire(&mut l);
        match sim::judge(&l, 3_000_000) {
            Ok(Some(v)) if v.full && wired => {
                println!("STRIP {h} {w} {} {} {}", v.smelters, l.area(), l.cost());
                std::fs::write(format!("prints/strip-h{h}-w{w}.txt"), l.to_text()).unwrap();
            }
            other => println!("  h={h} w={w}: stretched strip fails (wired {wired}): {:?}", other.map(|o| o.map(|v| (v.smelters, v.silicon, v.period)))),
        }
    }
}
