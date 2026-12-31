//! How long each machine of a print stands still, and the slag it has, for several rates of the slag source: random-flow FILE
use sim2::print::Print;
use sim2::*;
fn main() {
    let text = std::fs::read_to_string(std::env::args().nth(1).unwrap()).unwrap();
    for line in text.lines().filter(|l| l.starts_with('{')) {
        let base = Print::parse(line).unwrap();
        println!("{}", base.name);
        for k in [100, 101, 110, 150, 200, 300] {
            let l = line.to_string();
            let at = l.find("\"item\":\"slag\"").unwrap();
            let r = at + l[at..].find("\"rate\":").unwrap() + 7;
            let e = r + l[r..].find('}').unwrap();
            let rate: f64 = l[r..e].parse::<f64>().unwrap() / 1.01 * k as f64 / 100.0;
            let p = Print::parse(&format!("{}{:.4}{}", &l[..r], rate, &l[e..])).unwrap();
            let (site, _) = p.site(&Options::default()).unwrap();
            let mut w = World::new(&site, &Options::default()).unwrap();
            let ms: Vec<usize> = w.seeds().iter().map(|s| s.0).collect();
            for _ in 0..20000 { w.tick(); }
            println!("  slag {rate:.2}/s: idle {:?} crafts {:?} slag held {:?}", w.idle(), w.crafts(), ms.iter().map(|&m| w.liquids(m)[1]).collect::<Vec<_>>());
        }
    }
}
