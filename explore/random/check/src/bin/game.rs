//! Writes cases for the real game: random-game [--ticks N] [--cases N] FILE... > cases.txt
//!   sh explore/sim2/game/run.sh cases.txt
//! Each print with several neighbour orders, clocks, counters and draws; scrap comes even, as a flood and in random lumps.
//! The game has to be in the same state as the simulator after every tick.
#[path = "../../../../sim2/src/cases.rs"]
#[allow(dead_code)]
mod cases;
use sim2::print::Print;
use sim2::*;

fn next(x: &mut u64) -> u64 {
    *x = x.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
    *x >> 33
}

fn main() {
    let (mut ticks, mut count, mut files) = (20000, 6, vec![]);
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--ticks" => ticks = args.next().unwrap().parse().unwrap(),
            "--cases" => count = args.next().unwrap().parse().unwrap(),
            _ => files.push(a),
        }
    }
    for f in files {
        for line in std::fs::read_to_string(&f).unwrap().lines().filter(|l| l.starts_with('{')) {
            let p = Print::parse(line).unwrap();
            let scrap = p.inlets.iter().any(|i| i.item == SCRAP);
            for k in 0..count {
                let tiles = [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(k)][(k as usize).min(2)];
                let near = [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(k + 7)][(k % 3) as usize];
                let o = Options { feed: if scrap { FeedCount::Pattern } else { FeedCount::Exact }, neighbors: near, luck: k + 1, clock: (k % 5) as _,
                    counters: if k % 2 == 0 { Counters::Zero } else { Counters::Random(k) }, power_first: k % 2 == 1, ..Options::default() };
                let (site, _) = p.reordered(tiles).site(&o).unwrap();
                let mut x = k + 99;
                let arrivals: Vec<Vec<u64>> = if !scrap { vec![] } else {
                    site.feeds.iter().map(|_| {
                        let (mut left, mut on) = (0, true);
                        (1..=ticks).filter(|_| {
                            if left == 0 {
                                left = 1 + next(&mut x) % [5, 60, 600][(next(&mut x) % 3) as usize];
                                on = k % 3 == 0 || next(&mut x) % 2 == 0;
                            }
                            left -= 1;
                            on
                        }).collect()
                    }).collect()
                };
                let w = World::new(&site, &o).unwrap();
                print!("{}", cases::write_fed(&format!("{}#{k}", p.name), &site, w, &o, ticks, &arrivals));
            }
        }
    }
}
