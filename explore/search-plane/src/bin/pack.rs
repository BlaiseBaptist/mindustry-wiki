//! pack w h k seconds seed steps [sides]: anneal a closed box of k smelters whose ports are all below.
//! sides: "MMM" (default) mirror images east, north and west; "O" for the outside.
use search_plane::{mini::Rng, piece::*};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let v: Vec<u64> = a[..6].iter().map(|x| x.parse().unwrap()).collect();
    let mut sides = [Near::Mirror, Near::Mirror, Near::Mirror, Near::Outside];
    if let Some(t) = a.get(6) { for (i, c) in t.chars().enumerate() { if c == 'O' { sides[i] = Near::Outside; } } }
    static FOUND: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
    let outlets = std::env::var("OUTLETS").map_or(99, |x| x.parse().unwrap());
    // ABOVE=file.json: the piece that stands on this one, and whose supply passes through here.
    let (mut over, mut fixed, mut extra) = (vec![], vec![], vec![]);
    if let Ok(f) = std::env::var("ABOVE") {
        (over, fixed, extra) = search_plane::print::above(&sim2::print::Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap());
    }
    // BESIDE=file.json: this is the rest right of that piece, with another one of them on it.
    if let Ok(f) = std::env::var("BESIDE") { over = search_plane::print::beside(&sim2::print::Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap(), v[0] as i32); }
    let t = std::time::Instant::now();
    let best = std::sync::Mutex::new(-99.0);
    let threads = std::env::var("TH").map_or(4, |x| x.parse().unwrap());
    std::thread::scope(|sc| for th in 0..threads {
        let (v, best, over, fixed, extra) = (&v, &best, &over, &fixed, &extra);
        sc.spawn(move || {
            let mut rng = Rng(v[4] * 100 + th);
            while t.elapsed().as_secs() < v[3] {
                let (s, p, e) = pack(v[0] as i32, v[1] as i32, v[2] as usize, sides, over, fixed, extra, outlets, &mut rng, v[5] as usize, &|| t.elapsed().as_secs() >= v[3]);
                if e > 0.0 {
                    let q = search_plane::print::export(&s, &p, &format!("k{} {}x{}", v[2], v[0], v[1]));
                    // JUDGE=orders: only what passes a quick test in sim2 is kept.
                    if let Some(n) = std::env::var("JUDGE").ok().and_then(|x| x.parse().ok()) {
                        if let Ok(f) = std::env::var("BESIDE") {
                            let b = sim2::print::Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
                            let n = search_plane::plane::fits(&b, &q, (v[0] as i32, v[1] as i32));
                            if n != Ok(vec![]) { println!("no: seam {n:?}"); continue; }
                        }
                        let o = search_plane::print::outside(&q);
                        if let Some(why) = search_plane::judge::rates_for(q.smelters()).into_iter().rev().find_map(|w| search_plane::judge::serves(&o, w, n, 1800, 8.0)) {
                            println!("no: {why}");
                            // Perhaps it only settles slowly: MAYBE=dir keeps it for a longer look.
                            if let Ok(d) = std::env::var("MAYBE") { std::fs::write(format!("{d}/k{}-{}x{}-{}-{th}-{}.json", v[2], v[0], v[1], v[4], t.elapsed().as_millis()), q.json()).unwrap(); }
                            continue;
                        }
                        println!("passed, cost {}", q.cost());
                    }
                    let dir = std::env::var("OUT").unwrap_or("/tmp".into());
                    std::fs::write(format!("{dir}/k{}-{}x{}-{}-{th}-{}.json", v[2], v[0], v[1], v[4], t.elapsed().as_millis()), q.json()).unwrap();
                    // MAX: stop after so many.
                    if FOUND.fetch_add(1, std::sync::atomic::Ordering::Relaxed) + 1 >= std::env::var("MAX").map_or(4, |x| x.parse().unwrap()) { std::process::exit(0); }
                }
                let mut b = best.lock().unwrap();
                if e > 0.0 || e > *b {
                    *b = f64::max(*b, e);
                    println!("{}{e:.5} after {} s, faults {:.2}, missing {:.2}\n{}", if e > 0.0 { "FOUND " } else { "" }, t.elapsed().as_secs(), p.plan(&s).faults, p.missing(&s, 19), p.draw(&s));
                }
            }
        });
    });
}
