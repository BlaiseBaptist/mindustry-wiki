//! What pipes carry: a source that never runs dry, a line of blocks, a sink. Prints a table, or with `cases FILE` the
//! same lines as cases for explore/sim2/game/run.sh.
use sim2::*;
#[path = "../../../../sim2/src/cases.rs"]
#[allow(dead_code)]
mod cases;

/// The blocks from left to right at y 0; a bridge leads `gap` tiles on. Then the sinks around the last.
fn line(blocks: &[(Block, i32)], sinks: usize, rate: f64) -> Site {
    let mut s = Site { product: vec![WATER], ..Site::default() };
    let mut x = 0;
    for (i, &(b, gap)) in blocks.iter().enumerate() {
        let mut p = Place::new(b, x, 0, 0);
        if gap > 0 && i + 1 < blocks.len() {
            p.to = Some((x + gap, 0));
        }
        s.places.push(p);
        x += if gap > 0 { gap } else { b.size() };
    }
    let last = blocks.len() - 1;
    let (lx, sz) = (s.places[last].x, s.places[last].block.size());
    if blocks[last].0.is_conduit() || sinks == 1 {
        s.places.push(Place::new(Block::Drain, lx + sz, 0, 0));
    } else {
        for &(dx, dy) in [(sz, 0), (0, sz), (0, -1)].iter().take(sinks) {
            s.places.push(Place::new(Block::Drain, lx + dx, dy, 0));
        }
    }
    // A node above every phase conduit.
    let users: Vec<(i32, i32)> = s.places.iter().filter(|p| p.block.uses_power() && p.to.is_some()).map(|p| (p.x, p.y)).collect();
    for (x, y) in users {
        s.places.push(Place { links: Some(vec![(x, y)]), ..Place::new(Block::Node, x, y + 2, 0) });
        s.grid.push(s.places.len() - 1);
    }
    let back = s.places.len();
    s.places.push(Place::new(Block::Conduit, -1, 0, 0));
    s.feeds.push(Feed { entry: 0, back, item: WATER, rate });
    s
}
fn carries(s: &Site) -> f64 {
    let mut w = World::new(s, &Options::default()).unwrap();
    for _ in 0..20_000 { w.tick(); }
    let a: f64 = w.voids().iter().map(|v| v[WATER as usize] as f64).sum();
    for _ in 0..6_000 { w.tick(); }
    let b: f64 = w.voids().iter().map(|v| v[WATER as usize] as f64).sum();
    (b - a) / 100.0
}

fn main() {
    use Block::*;
    let lens = [1usize, 2, 3, 5, 10, 20, 40];
    let rows: Vec<(&str, Box<dyn Fn(usize) -> Vec<(Block, i32)>>)> = vec![
        ("conduit", Box::new(|n| vec![(Conduit, 0); n])),
        ("pulse conduit", Box::new(|n| vec![(PulseConduit, 0); n])),
        ("plated conduit", Box::new(|n| vec![(PlatedConduit, 0); n])),
        ("liquid router", Box::new(|n| vec![(LiquidRouter, 0); n])),
        ("liquid container", Box::new(|n| vec![(LiquidContainer, 0); n])),
        ("liquid tank", Box::new(|n| vec![(LiquidTank, 0); n])),
        ("bridge conduit, links of 4", Box::new(|n| vec![(BridgeConduit, 4); n + 1])),
        ("phase conduit, links of 12", Box::new(|n| vec![(PhaseConduit, 12); n + 1])),
        ("conduit and junction in turn", Box::new(|n| (0..2 * n).map(|i| (if i % 2 == 0 { Conduit } else { LiquidJunction }, 0)).collect())),
        ("conduit and router in turn", Box::new(|n| (0..2 * n).map(|i| (if i % 2 == 0 { Conduit } else { LiquidRouter }, 0)).collect())),
    ];
    let args: Vec<String> = std::env::args().collect();
    let sites: Vec<(String, Site)> = rows.iter().flat_map(|(name, f)| lens.iter().filter(|n| **n <= 10 || !name.contains("phase")).map(move |&n| (format!("{name} x{n}"), line(&f(n), 1, 1e5)))).collect();
    if args.get(1).is_some_and(|a| a == "cases") {
        let mut out = String::new();
        for (name, s) in sites.iter().filter(|s| s.1.places.iter().all(|p| p.x < 40)) {
            for rate in [1e5, 100.0, 7.3] {
                let mut s = s.clone();
                s.feeds[0].rate = rate;
                out += &cases::write(&format!("{}-{rate}", name.replace([' ', ','], "_")), &s, &Options::default(), 1500);
            }
        }
        return print!("{out}");
    }
    println!("| a line of | {} |", lens.map(|n| n.to_string()).join(" | "));
    for (name, f) in &rows {
        let v: Vec<String> = lens.iter().map(|&n| if n > 10 && name.contains("phase") { "".into() } else { format!("{:.0}", carries(&line(&f(n), 1, 1e5))) }).collect();
        println!("| {name} | {} |", v.join(" | "));
    }
}
