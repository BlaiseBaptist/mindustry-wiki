//! Shrink captured factories: `shrink-corpus <dir> <out dir> <effort> [name substring]`.
use blueprint::types::{Fed, Lay, Overdrive};
use std::sync::{atomic::{AtomicUsize, Ordering}, Mutex};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let effort: u64 = a[2].parse().unwrap();
    let mut files: Vec<_> = std::fs::read_dir(&a[0]).unwrap().map(|f| f.unwrap().path()).collect();
    files.retain(|f| a.get(3).is_none_or(|s| f.to_string_lossy().contains(s.as_str())));
    files.sort();
    std::fs::create_dir_all(&a[1]).unwrap();
    let next = AtomicUsize::new(0);
    let rows = Mutex::new(Vec::new());
    std::thread::scope(|sc| {
        for _ in 0..std::env::var("J").map_or(3, |j| j.parse().unwrap()) {
            sc.spawn(|| loop {
                let i = next.fetch_add(1, Ordering::Relaxed);
                let Some(f) = files.get(i) else { break };
                let mut v: serde_json::Value = serde_json::from_slice(&std::fs::read(f).unwrap()).unwrap();
                let lay: Lay = serde_json::from_value(v["lay"].clone()).unwrap();
                let fed: Fed = serde_json::from_value(v["fed"].clone()).unwrap();
                let od: Option<Overdrive> = serde_json::from_value(v["opts"]["overdrive"].clone()).unwrap_or(None);
                let copies = v["copies"].as_f64().unwrap();
                let name = f.file_stem().unwrap().to_string_lossy().to_string();
                let t = std::time::Instant::now();
                let why = blueprint::shrink::diagnose(&lay, &fed, od.as_ref());
                let out = blueprint::shrink::shrink(&lay, &fed, od.as_ref(), effort);
                let st = blueprint::shrink::STATS.with(|s| std::mem::take(&mut *s.borrow_mut()));
                let ms = t.elapsed().as_millis();
                let old = lay.width * lay.height;
                let new = out.as_ref().map_or(old, |l| l.width * l.height);
                let size = out.as_ref().map_or(String::new(), |l| format!("{}x{}", l.width, l.height));
                rows.lock().unwrap().push((name.clone(), old as f64 * copies, new as f64 * copies,
                    format!("{name:32} {}x{} -> {size} {:.1}% x{copies} {ms}ms {st:?} {why}", lay.width, lay.height, 100.0 * (1.0 - new as f64 / old as f64))));
                if let Some(l) = out { v["lay"] = serde_json::to_value(&l).unwrap(); }
                std::fs::write(format!("{}/{name}.json", a[1]), serde_json::to_vec(&v).unwrap()).unwrap();
            });
        }
    });
    let mut rows = rows.into_inner().unwrap();
    rows.sort_by(|a, b| a.0.cmp(&b.0));
    for r in &rows { println!("{}", r.3); }
    let (o, n): (f64, f64) = rows.iter().fold((0.0, 0.0), |s, r| (s.0 + r.1, s.1 + r.2));
    let mean = rows.iter().map(|r| 1.0 - r.2 / r.1).sum::<f64>() / rows.len() as f64;
    println!("total {o} -> {n}: {:.2}% smaller, mean {:.2}%", 100.0 * (1.0 - n / o), 100.0 * mean);
}
