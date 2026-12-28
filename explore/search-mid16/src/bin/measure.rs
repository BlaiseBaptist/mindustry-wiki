//! What single blocks and short chains carry, in sim2 (Float timing, 200 s of warm-up, 200 s measured, the lowest and
//! highest of 24 random neighbor orders and counter starts).
//! Drawing: four characters a tile, top row first. Pc> Ps> phase conveyor of the supply, always full (it links to the next
//! phase tile that way); Tc> the same on a titanium belt; p> b> linked phase, bridge; p* b* ends; VV sink; AA.. smelter;
//! u0 us uc ui unloader; og ug gates; +s sorter; !s inverted; > ^ < v with = titanium, # armored, T plastanium; rr router;
//! DD distributor; jj junction. Every smelter and phase conveyor has power.
use sim2::orders::Orders;
use sim2::*;

fn build(text: &str) -> Site {
    let rows: Vec<Vec<char>> = text.lines().filter(|l| !l.trim().is_empty()).map(|l| format!("{l:<400}").chars().collect()).collect();
    let (h, w) = (rows.len() as i32, 100);
    let tok = |x: i32, y: i32| if x < 0 || y < 0 || x >= w || y >= h { [' '; 3] } else { let r = &rows[(h - 1 - y) as usize]; [r[x as usize * 4], r[x as usize * 4 + 1], r[x as usize * 4 + 2]] };
    let arrow = |c: char| ['>', '^', '<', 'v'].iter().position(|&a| a == c);
    let item = |c: char| match c { 's' => Some(SAND), 'c' => Some(COAL), 'i' => Some(SILICON), _ => None };
    let mut s = Site::default();
    let mut feeds = vec![];
    for y in 0..h {
        for x in 0..w {
            let [a, b, c] = tok(x, y);
            let kind = match (a, b) {
                (' ', _) | ('.', _) => continue,
                ('V', 'V') => Block::Void,
                ('D', 'D') => Block::Distributor,
                ('P' | 'p', _) => Block::Phase,
                ('T', _) => Block::Titanium,
                ('b', _) => Block::Bridge,
                ('u', 'g') => Block::Underflow,
                ('u', _) => Block::Unloader,
                ('o', _) => Block::Overflow,
                ('+', _) => Block::Sorter,
                ('!', _) => Block::InvertedSorter,
                ('r', _) => Block::Router,
                ('j', _) => Block::Junction,
                (_, '=') => Block::Titanium,
                (_, '#') => Block::Armored,
                (_, 'T') => Block::Plastanium,
                _ => Block::Smelter,
            };
            if kind.size() == 2 && (tok(x - 1, y) == [a, b, c] || tok(x, y - 1) == [a, b, c]) { continue; }
            let mut p = Place::new(kind, x, y, 0);
            let way = if "PT".contains(a) { arrow(c) } else if kind.rotates() { arrow(a) } else { arrow(b) };
            if kind.rotates() { p.rot = way.unwrap(); }
            if matches!(kind, Block::Phase | Block::Bridge) {
                if let Some(d) = way {
                    let same = |q: [char; 3]| if kind == Block::Phase { q[0] == 'p' } else { q[0] == 'b' };
                    let n = (1..=12).find(|n| same(tok(x + D4[d].0 * n, y + D4[d].1 * n))).unwrap();
                    p.to = Some((x + D4[d].0 * n, y + D4[d].1 * n));
                }
            }
            if matches!(kind, Block::Unloader | Block::Sorter | Block::InvertedSorter) { p.item = item(b); }
            s.places.push(p);
            if "PT".contains(a) { feeds.push((s.places.len() - 1, item(b).unwrap(), way.unwrap())); }
            if kind.uses_power() { s.grid.push(s.places.len() - 1); }
        }
    }
    for (n, (entry, item, d)) in feeds.into_iter().enumerate() {
        let (x, y) = (s.places[entry].x - D4[d].0, s.places[entry].y - D4[d].1);
        assert_eq!(tok(x, y)[0], ' ', "feed {n} needs room behind it");
        s.places.push(Place::new(Block::Conveyor, x, y, d));
        s.feeds.push(Feed { entry, back: s.places.len() - 1, item, rate: 60.0 });
    }
    s
}

fn main() {
    let text = std::fs::read_to_string(std::env::args().nth(1).expect("a file of drawings")).unwrap();
    for case in text.split("\n# ").filter(|c| !c.trim().is_empty()) {
        let (name, body) = case.trim_start_matches("# ").split_once('\n').unwrap();
        let site = build(body);
        let o = Options::default();
        let all = Orders::new(&site, &o).unwrap();
        let mut seen: Vec<(Vec<f64>, Vec<f64>, Vec<f64>)> = vec![];
        for n in 0..24 {
            let mut w = all.sample(n);
            for _ in 0..12000 { w.tick(); }
            let (v, f, c) = (w.voids().to_vec(), w.fed(), w.crafts());
            for _ in 0..12000 { w.tick(); }
            seen.push((
                w.fed().iter().zip(&f).map(|(a, b)| (a - b) as f64 / 200.0).collect(),
                w.voids().iter().zip(&v).map(|(a, b)| (0..3).map(|i| (a[i] - b[i]) as f64).sum::<f64>() / 200.0).collect(),
                w.crafts().iter().zip(&c).map(|(a, b)| (a - b) as f64 / 200.0 / 1.5 * 100.0).collect()));
        }
        let span = |g: &dyn Fn(&(Vec<f64>, Vec<f64>, Vec<f64>)) -> Vec<f64>| -> String {
            let l: Vec<Vec<f64>> = seen.iter().map(g).collect();
            (0..l[0].len()).map(|i| { let (a, b) = l.iter().fold((1e9f64, 0f64), |m, v| (m.0.min(v[i]), m.1.max(v[i]))); if b - a < 0.05 { format!("{a:.1}") } else { format!("{a:.1}-{b:.1}") } }).collect::<Vec<_>>().join(" ")
        };
        println!("## {name}\n{body}\n   taken/s {} | sinks/s {} | smelters % {}\n", span(&|s| s.0.clone()), span(&|s| s.1.clone()), span(&|s| s.2.clone()));
    }
}
