//! Irregular supply: the search finds the print that jams, and the exact check allows all that really happens.
use sim2::adversary::*;
use sim2::orders::Orders;
use sim2::print::Print;
use sim2::*;

fn load(path: &str) -> Print {
    let path = format!("{}/../../{path}", env!("CARGO_MANIFEST_DIR"));
    Print::parse(&std::fs::read_to_string(path).unwrap()).unwrap()
}
fn options(timing: Timing, supply: f64) -> Options {
    Options { timing, feed: FeedCount::Pattern, exact_clock: true, supply, ..Options::default() }
}
fn line(p: &Print, item: u8, supply: f64) -> split::Line {
    let o = options(Timing::Nominal, supply);
    let (mut site, _) = p.site(&o).unwrap();
    World::new(&site, &o).unwrap().apart().unwrap();
    site.feeds.retain(|f| f.item == item);
    split::Line::new(&World::new(&site, &o).unwrap(), item, 200_000).unwrap()
}

/// Every stretch in which the backlog isn't full brings at least floor(r t), and the least supply is a constant rate.
#[test]
fn supply_keeps_the_rule() {
    let o = options(Timing::Nominal, 1.0);
    let w = load("tests/fixtures/banks/4x2.json").world(&o).unwrap();
    for seed in 0..20 {
        let mut w = w.clone();
        let mut dice: u64 = seed * 2 + 1;
        let mut one_in = |n: u64| {
            dice = dice.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
            (dice >> 33) % n == 0
        };
        // By start of a stretch: how many items it brought.
        let mut open: Vec<Vec<(u64, u64)>> = vec![vec![]; 2];
        let mut total = [0u64; 2];
        for _ in 0..3000 {
            let brings = [one_in(30), one_in(15)];
            let free = w.free();
            let before = w.tabs();
            (0..2).for_each(|k| w.bring(k, brings[k]));
            w.tick();
            for (k, &(stock, _, num, den)) in w.tabs().iter().enumerate() {
                open[k].push((0, 0));
                let came = brings[k] || free >> k & 1 == 0;
                total[k] += came as u64;
                open[k].iter_mut().for_each(|s| *s = (s.0 + 1, s.1 + came as u64));
                if stock == 5 {
                    open[k].clear();
                }
                assert!(open[k].iter().all(|s| s.1 >= s.0 * num as u64 / den as u64), "{before:?}");
            }
        }
        assert!(total[0] >= 3000 / 40 && total[1] >= 3000 / 20);
    }
}

#[test]
fn search_finds_the_jam() {
    let p = load("explore/law/k2-cost126.json");
    for timing in [Timing::Nominal, Timing::Float] {
        let w = p.world(&options(timing, 1.0)).unwrap();
        let (_, f) = search(|_| w.clone(), Effort { beams: 40, ..Effort::default() }, 1).failure.expect("it jams");
        let f = shorten(&w, &f);
        assert!(f.exact && f.lost == 2.0 * f.ticks as f64 && f.silicon == 0, "{f}");
    }
}

#[test]
fn exact_check_tells_good_from_bad() {
    let p = load("tests/fixtures/banks/4x2.json");
    for item in [COAL, SAND] {
        assert!(split::decide(&line(&p, item, 1.0), None).unwrap().rounds.is_some());
        assert!(split::decide(&line(&p, item, 0.96), None).unwrap().rounds.is_none());
    }
    let o = options(Timing::Nominal, 1.0);
    let w = p.world(&o).unwrap();
    assert!(load("explore/law/k2-cost126.json").world(&o).unwrap().apart().is_err());
}

/// The exact check leaves out most of the print: what really happens must be among what it follows.
#[test]
fn exact_check_allows_all_that_happens() {
    for f in ["4x2.json", "tricks/k2-2x6-cost127.json", "tricks/k2-4x3.json", "tricks/k2-6x2.json", "tricks/k3-6x3.json", "tricks/k3-6x3-cost185.json",
        "tricks/k3-9x2.json", "tricks/k4-6x4-cost277.json"] {
        let p = load(&format!("tests/fixtures/banks/{f}"));
        let w = p.world(&options(Timing::Nominal, 1.0)).unwrap();
        let pull = w.pull(&w.apart().unwrap()).unwrap();
        assert_eq!(pull.is_some(), f.contains("9x2"));
        for item in [COAL, SAND] {
            let line = line(&p, item, 1.0);
            for seed in 0..12 {
                let timing = if seed % 2 == 0 { Timing::Nominal } else { Timing::Float };
                let o = options(timing, 1.0);
                // Another update order and other neighbor orders. The line was made with the file's blocks.
                let (site, _) = p.site(&o).unwrap();
                let mut w = Orders::new(&site, &o).unwrap().sample(seed);
                w.shuffle(seed);
                split::check(&line, pull, w, 60_000, seed).unwrap_or_else(|t| panic!("{f} item {item} seed {seed}: tick {t}"));
            }
        }
    }
}

/// No more silicon waits than the exact check says.
#[test]
fn silicon_never_waits_long() {
    for f in ["4x2.json", "tricks/k2-2x6-cost127.json"] {
        let p = load(&format!("tests/fixtures/banks/{f}"));
        let o = options(Timing::Float, 1.0);
        let (site, _) = p.site(&o).unwrap();
        let all = Orders::new(&site, &o).unwrap();
        let w = all.sample(0);
        let most = split::vent(&w, &w.apart().unwrap(), 1_000_000).unwrap().iter().map(|v| v.most).max().unwrap();
        assert!(most < 10);
        let smelters: Vec<usize> = (0..site.places.len()).filter(|&b| site.places[b].block == Block::Smelter).collect();
        for seed in 0..12 {
            let mut w = all.sample(seed);
            w.shuffle(seed);
            for t in 0..60_000u64 {
                (0..2).for_each(|k| w.bring(k, (t * (seed + 3) / 7) % (5 + 9 * k as u64) == 0));
                w.tick();
                assert!(smelters.iter().all(|&b| w.holds(b)[SILICON as usize] <= most), "{f} seed {seed} tick {t}");
            }
        }
    }
}

/// With less asked than all smelters can make, work left out is no loss, but too little silicon is.
#[test]
fn search_counts_only_what_is_asked() {
    let p = load("tests/fixtures/banks/4x2.json");
    let e = Effort { beams: 8, ..Effort::default() };
    // Supply for 0.9 of a smelter's work, and 0.9 or 0.95 of it asked.
    for (spare, bad) in [((1, 10), false), ((1, 20), true)] {
        let mut w = p.world(&options(Timing::Nominal, 0.9)).unwrap();
        w.spare = spare;
        assert_eq!(search(|_| w.clone(), e, 1).failure.is_some(), bad);
    }
}

/// A phase end without a link takes items from a linked end only, so it needs one outside at any rate, as in the law's site.
#[test]
fn slow_supply_gets_in() {
    let p = load("tests/fixtures/banks/tricks/k4-6x4-cost277.json");
    let mut w = p.world(&options(Timing::Nominal, 0.5)).unwrap();
    for _ in 0..60 * 600 {
        w.tick();
    }
    assert!(w.delivered(SILICON) > 1700, "{}", w.delivered(SILICON));
}
