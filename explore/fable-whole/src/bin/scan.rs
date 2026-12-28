//! scan <k_from> <k_to> [max_extra]: for each k, the smallest box area (w >= h) in which the clean
//! SAT model has a print that the simulator accepts. Areas start at the counting bound
//! 6k + ceil(k/8) + 1. Env: OUT7=1 asks for ceil(k/7) outlets (default ceil(k/8), the robust
//! bound; the simulator rejects overloaded outlets anyway), SECS, TRIES, DIRTY, CORNER2.
use fable_whole::sat::{self, Outcome};
use std::sync::{Arc, Mutex};

fn main() {
    let a: Vec<usize> = std::env::args().skip(1).map(|s| s.parse().unwrap()).collect();
    let (k0, k1) = (a[0], a[1]);
    let extra = a.get(2).copied().unwrap_or(12);
    let tries: usize = std::env::var("TRIES").ok().and_then(|s| s.parse().ok()).unwrap_or(40);
    let secs: u64 = std::env::var("SECS").ok().and_then(|s| s.parse().ok()).unwrap_or(600);
    let dirty = std::env::var("DIRTY").is_ok();
    let corner2 = std::env::var("CORNER2").is_ok();
    let per = if std::env::var("OUT7").is_ok() { 7 } else { 8 };
    for k in k0..=k1 {
        let lb = 6 * k + (k + 7) / 8 + 1;
        'area: for area in lb..=lb + extra {
            let mut boxes = vec![];
            for h in 2..=area { if area % h == 0 && area / h >= h && area / h <= 128 { boxes.push((area / h, h)); } }
            let results = Arc::new(Mutex::new(vec![]));
            let queue = Arc::new(Mutex::new(boxes.clone()));
            let mut hs = vec![];
            for th in 0..4 {
                let (queue, results) = (queue.clone(), results.clone());
                hs.push(std::thread::spawn(move || loop {
                    let b = queue.lock().unwrap().pop();
                    let Some((w, h)) = b else { break };
                    let spec = sat::Spec { w: w as i32, h: h as i32, k, outlets: (k + per - 1) / per, links: 9, chain: 2 * (w + h), corner2, dirty, wrap: false, mixed: sat::env_flag("MIXED") };
                    let r = sat::find(spec, tries, secs, &format!("scan{}_{}_{}x{}_{}", std::process::id(), k, w, h, th));
                    results.lock().unwrap().push((w, h, r));
                }));
            }
            for t in hs { t.join().unwrap(); }
            let mut rs = results.lock().unwrap();
            rs.sort_by_key(|r| r.1);
            let mut found = false;
            for (w, h, r) in rs.iter() {
                match r {
                    Outcome::Found(l, t) => {
                        println!("k={k} area {area}: {w}x{h} FOUND (after {t} rejected), cost {}", l.cost());
                        for row in l.render() { println!("    {row}"); }
                        if let Ok(dir) = std::env::var("SAVE") { std::fs::write(format!("{dir}/k{k}-{w}x{h}.txt"), l.to_text()).unwrap(); }
                        found = true;
                    }
                    Outcome::Unsat(t) => println!("k={k} area {area}: {w}x{h} none{}", if *t > 0 { format!(" ({t} candidates failed the simulator)") } else { String::new() }),
                    Outcome::Unknown => println!("k={k} area {area}: {w}x{h} UNKNOWN (time limit)"),
                    Outcome::GaveUp => println!("k={k} area {area}: {w}x{h} GAVE UP ({tries} candidates failed the simulator)"),
                }
            }
            if found { break 'area; }
        }
    }
}
