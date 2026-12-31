//! Cases for game/Compare.java: the placed buildings, each building's neighbor order, and a running
//! hash of the state after every tick, which the game must match.
use sim2::*;
use std::fmt::Write;

fn fold(mut h: u32, state: &[u32]) -> u32 {
    for v in state {
        h = (h ^ v).wrapping_mul(0x01000193);
        h ^= h >> 15;
    }
    h
}

/// Ticks between two written hashes.
fn stride(ticks: u64) -> u64 {
    if ticks <= 5000 { 1 } else { ticks / 2000 }
}

pub fn write(name: &str, site: &Site, o: &Options, ticks: u64) -> String {
    match World::new(site, o) {
        Ok(w) => write_world(name, site, w, o, ticks),
        Err(e) => {
            eprintln!("{name}: skipped: {e}");
            String::new()
        }
    }
}

pub fn write_world(name: &str, site: &Site, w: World, o: &Options, ticks: u64) -> String {
    write_fed(name, site, w, o, ticks, &[])
}

/// With `FeedCount::Pattern`: `arrivals` are the ticks in which each feed brings an item.
pub fn write_fed(name: &str, site: &Site, mut w: World, o: &Options, ticks: u64, arrivals: &[Vec<u64>]) -> String {
    assert_eq!(o.timing, Timing::Float, "the game has float timing");
    let every = stride(ticks);
    let mut s = format!("CASE\t{name}\t{ticks}\t{every}\t{}\t{}\t{}\n",
        match o.feed { FeedCount::Float => "float", FeedCount::Exact => "exact", FeedCount::Pattern => "pattern" }, o.clock, if o.power_first { "first" } else { "last" });
    for p in &site.places {
        let point = |(x, y): (i32, i32)| format!("{x}:{y}");
        let links = match &p.links {
            None => "-".into(),
            Some(l) if l.is_empty() => "none".into(),
            Some(l) => l.iter().map(|&l| point(l)).collect::<Vec<_>>().join(";"),
        };
        let item = p.item.map_or("-", |i| sim2::print::item_name(i));
        writeln!(s, "B\t{}\t{}\t{}\t{}\t{item}\t{}\t{links}", p.block.name(), p.x, p.y, p.rot, p.to.map_or("-".into(), point)).unwrap();
    }
    // What `state` lists of each block that holds items.
    writeln!(s, "I\t{}", w.items().iter().map(|&i| NAMES[i as usize]).collect::<Vec<_>>().join(",")).unwrap();
    for near in w.neighbors() {
        writeln!(s, "N\t{}", near.iter().map(|n| n.to_string()).collect::<Vec<_>>().join(",")).unwrap();
    }
    for (b, p) in site.places.iter().enumerate() {
        if p.block == Block::Unloader && w.partners(b).iter().any(|p| p.1 > 0) {
            writeln!(s, "U\t{b}\t{}", w.partners(b).iter().map(|p| p.1.to_string()).collect::<Vec<_>>().join(",")).unwrap();
        }
    }
    for b in 0..site.places.len() {
        for (i, n) in w.holds(b).iter().enumerate().filter(|x| *x.1 > 0) {
            writeln!(s, "S\t{b}\t{}\t{n}", NAMES[i]).unwrap();
        }
    }
    for g in &site.grid {
        writeln!(s, "G\t{g}").unwrap();
    }
    for f in &site.feeds {
        writeln!(s, "F\t{}\t{}\t{}\t{}\t{}\t{}", f.entry, f.back, sim2::print::item_name(f.item), o.rate(f.item, f.rate), exact_feed(o.rate(f.item, f.rate)).0, exact_feed(o.rate(f.item, f.rate)).1).unwrap();
    }
    if site.places.iter().any(|p| p.block.tank().is_some()) {
        writeln!(s, "L").unwrap();
        for b in 0..site.places.len() {
            let (all, now) = (w.liquids(b), w.current(b));
            for l in (0..LIQUIDS).filter(|&l| l != now).chain([now]).filter(|&l| all[l] > 0.0) {
                writeln!(s, "Q\t{b}\t{}\t{}", NAMES[ITEMS + l], all[l].to_bits() as i32).unwrap();
            }
        }
    }
    if o.luck != 0 {
        for (b, seed) in w.seeds() {
            writeln!(s, "R\t{b}\t{seed}").unwrap();
        }
    }
    for (b, p) in site.places.iter().enumerate() {
        if let Some(progress) = w.progress(b) {
            writeln!(s, "V\t{b}\t{}\t{}\t{}", p.unit.map_or("-", |u| units::UNITS[u as usize]), progress.to_bits(), w.inside(b).map_or("-", |u| units::UNITS[u as usize])).unwrap();
        }
    }
    for (b, charge) in w.charges() {
        writeln!(s, "O\t{b}\t{}", charge.to_bits()).unwrap();
    }
    for (k, a) in arrivals.iter().enumerate() {
        writeln!(s, "P\t{k}\t{}", a.iter().map(|t| t.to_string()).collect::<Vec<_>>().join(",")).unwrap();
    }
    let mut due: Vec<_> = arrivals.iter().map(|a| a.iter().peekable()).collect();
    s += "H\t";
    let (mut h, mut state) = (0x811c9dc5, vec![]);
    for t in 1..=ticks {
        due.iter_mut().enumerate().for_each(|(k, a)| w.replay(k, a.next_if(|&&x| x == t).is_some()));
        w.tick();
        w.state(&mut state);
        h = fold(h, &state);
        if t % every == 0 || t == ticks {
            write!(s, "{h:08x}").unwrap();
        }
    }
    s + "\n"
}

/// The same with supply in lumps and long pauses (as in lumps.rs, but written whether or not it does harm).
pub fn write_lumpy(name: &str, site: &Site, o: &Options, ticks: u64, seed: u64) -> String {
    let o = Options { feed: FeedCount::Pattern, ..o.clone() };
    let start = match World::new(site, &o) {
        Ok(w) => w,
        Err(e) => {
            eprintln!("{name}: skipped: {e}");
            return String::new();
        }
    };
    let arrivals = lumps::arrivals(&start, ticks, seed);
    write_fed(name, site, start, &o, ticks, &arrivals)
}

/// The state of one case after tick `t`, in the format of Compare.java.
pub fn show(text: &str, name: &str, t: u64) -> String {
    let mut site = Site::default();
    let mut o = Options::default();
    let mut near: Vec<Vec<usize>> = vec![];
    let mut used = vec![];
    let mut stock = vec![];
    let mut seeds = vec![];
    let mut charges = vec![];
    let mut progress = vec![];
    let mut liquids = vec![];
    let mut arrivals: Vec<Vec<u64>> = vec![];
    let mut mine = false;
    for line in text.lines() {
        let f: Vec<&str> = line.split('\t').collect();
        if f[0] == "CASE" {
            mine = f[1] == name;
            if mine && f[4] == "float" {
                o.feed = FeedCount::Float;
            }
            if mine && f[4] == "pattern" {
                o.feed = FeedCount::Pattern;
            }
            if mine {
                (o.clock, o.power_first) = (f[5].parse().unwrap(), f[6] == "first");
            }
        }
        if !mine {
            continue;
        }
        let int = |s: &str| s.parse::<i32>().unwrap();
        let point = |s: &str| s.split_once(':').map(|(x, y)| (int(x), int(y)));
        match f[0] {
            "B" => {
                let mut p = Place::new(Block::parse(f[1]).unwrap(), int(f[2]), int(f[3]), int(f[4]) as usize);
                p.item = (f[5] != "-").then(|| sim2::print::item_id(f[5]));
                p.to = point(f[6]);
                p.links = (f[7] != "-").then(|| f[7].split(';').filter_map(point).collect());
                site.places.push(p);
            }
            "N" => near.push(f[1].split(',').filter_map(|n| n.parse().ok()).collect()),
            "U" => used.push((int(f[1]) as usize, f[2].split(',').filter_map(|n| n.parse().ok()).collect::<Vec<u32>>())),
            "Q" => liquids.push((int(f[1]) as usize, sim2::print::item_id(f[2]), f32::from_bits(int(f[3]) as u32))),
            "R" => seeds.push((int(f[1]) as usize, int(f[2]))),
            "V" => {
                site.places[int(f[1]) as usize].unit = units::unit_id(f[2]);
                progress.push((int(f[1]) as usize, f32::from_bits(int(f[3]) as u32), units::unit_id(f[4])));
            }
            "O" => charges.push((int(f[1]) as usize, f32::from_bits(int(f[2]) as u32))),
            "S" => stock.push((int(f[1]) as usize, sim2::print::item_id(f[2]), int(f[3]) as u32)),
            "P" => arrivals.push(f[2].split(',').filter_map(|n| n.parse().ok()).collect()),
            "G" => site.grid.push(int(f[1]) as usize),
            "F" => site.feeds.push(Feed {
                entry: int(f[1]) as usize,
                back: int(f[2]) as usize,
                item: sim2::print::item_id(f[3]),
                rate: f[4].parse().unwrap(),
            }),
            _ => {}
        }
    }
    let mut w = World::with_neighbors(&site, &o, near).unwrap();
    used.iter().for_each(|(b, u)| w.set_used(*b, u));
    stock.iter().for_each(|&(b, i, n)| w.put(b, i, n));
    for &(b, p, unit) in &progress {
        w.advance(b, p);
        if let Some(u) = unit {
            w.insert(b, u);
        }
    }
    charges.iter().for_each(|&(b, c)| w.recharge(b, c));
    seeds.iter().for_each(|&(b, seed)| w.reseed(b, seed));
    liquids.iter().for_each(|&(b, l, n)| w.fill(b, l, n));
    for t in 1..=t {
        arrivals.iter().enumerate().for_each(|(k, a)| w.replay(k, a.binary_search(&t).is_ok()));
        w.tick();
    }
    let mut out = format!("tick {t}\n");
    for (i, g) in w.state_groups().iter().enumerate() {
        let what = site.places.get(i).map_or("order and feeds".into(), |p| format!("{} {},{} r{}", p.block.name(), p.x, p.y, p.rot));
        writeln!(out, "  {i} {what}: {}", g.iter().map(|v| (*v as i32).to_string()).collect::<Vec<_>>().join(" ")).unwrap();
    }
    out
}

struct Dice(u64);
impl Dice {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        let x = self.0 ^ (self.0 >> 32);
        x.wrapping_mul(0x9E3779B97F4A7C15) >> 20
    }
    fn below(&mut self, n: i32) -> i32 {
        (self.next() % n as u64) as i32
    }
    fn chance(&mut self, percent: i32) -> bool {
        self.below(100) < percent
    }
    fn pick<T: Copy>(&mut self, from: &[T]) -> T {
        from[self.below(from.len() as i32) as usize]
    }
}

/// A crowded random print. Nothing about it is sensible: it is there to exercise the rules.
#[allow(dead_code)]
pub fn random(seed: u64, wide: bool) -> Site {
    random_of(seed, wide, &[Block::Smelter])
}

/// Puts some items into every other crafter and store, so that they get to work.
pub fn stocked(site: &Site, mut w: World, seed: u64) -> World {
    let mut d = Dice(seed.wrapping_mul(0x9E3779B97F4A7C15) ^ 0x5EED);
    let items = w.items().to_vec();
    let liquids: Vec<u8> = site.places.iter().flat_map(|p| [p.block.drinks(), p.block.recipe().and_then(|r| r.pours)]).flatten().map(|x| x.0).collect();
    for (b, p) in site.places.iter().enumerate() {
        let list: Vec<u8> = match p.block.recipe() {
            Some(r) => r.takes.iter().chain(r.makes).chain(r.draws).map(|x| x.0).collect(),
            None if p.block.stores() => items.clone(),
            None if p.block.booster().is_some() => p.block.booster().unwrap().takes.iter().map(|x| x.0).collect(),
            None if p.block.plant().is_some() => p.block.plant().unwrap().plan(p.unit).unwrap().takes.iter().map(|x| x.0).collect(),
            None => vec![],
        };
        if let Some(plan) = p.block.plant().and_then(|k| k.plan(p.unit)).filter(|_| d.chance(85)) {
            w.advance(b, plan.time - d.below(250) as f32);
        }
        if let Some(k) = p.block.plant().filter(|k| !k.factory()) {
            if d.chance(60) {
                w.insert(b, 5 * d.below(7) as u8 + k.step + d.chance(25) as u8);
            }
        }
        if let Some((cap, _)) = p.block.tank().filter(|_| p.block != Block::Drain && d.chance(60)) {
            let r = p.block.recipe();
            let l = match r.and_then(|r| r.drinks.or(r.pours)).or(p.block.drinks()) {
                Some((l, _)) => l,
                None if p.block == Block::WaterExtractor || liquids.is_empty() => WATER,
                None => d.pick(&liquids),
            };
            w.fill(b, l, cap * (1 + d.below(64)) as f32 / 64.0);
        }
        for i in list {
            if d.chance(if p.block.plant().is_some() { 97 } else { 60 }) {
                let most = p.block.plant().map_or(p.block.capacity(), |k| k.room(i) as u32) as i32;
                w.put(b, i, if d.chance(if p.block.plant().is_some() { 85 } else { 20 }) { most } else { d.below(most + 1) } as u32);
            }
        }
    }
    w
}

/// The same with these crafters, and with what they use and make.
pub fn random_of(seed: u64, wide: bool, crafters: &[Block]) -> Site {
    let plants: Vec<Block> = crafters.iter().copied().filter(|b| b.plant().is_some()).collect();
    // The size of these comes from the machines, so wide ones have to differ in the seed.
    let seed = if wide && !plants.is_empty() { seed + (1 << 40) } else { seed };
    let recipes = crafters.iter().filter_map(|b| b.recipe());
    let (mut ins, mut outs): (Vec<u8>, Vec<u8>) = (vec![], vec![]);
    for r in recipes {
        ins.extend(r.takes.iter().map(|t| t.0).filter(|i| !ins.contains(i)).collect::<Vec<_>>());
        outs.extend(r.makes.iter().chain(r.draws).map(|t| t.0));
    }
    let units = plants.iter().filter_map(|b| b.plant()).flat_map(|p| p.plans).flat_map(|p| p.takes);
    for i in crafters.iter().filter_map(|b| b.booster()).flat_map(|b| b.takes).chain(units).map(|t| t.0) {
        if !ins.contains(&i) {
            ins.push(i);
        }
    }
    outs.retain(|i| !ins.contains(i));
    let liquids: Vec<u8> = crafters.iter().flat_map(|b| [b.drinks(), b.recipe().and_then(|r| r.pours)]).flatten().map(|x| x.0).collect();
    if ins.is_empty() {
        ins.push(SAND); // something for the belts
    }
    let every: Vec<u8> = ins.iter().chain(&outs).copied().collect();
    let plain = crafters == [Block::Smelter];
    use Block::*;
    let mut d = Dice(seed.wrapping_mul(0x9E3779B97F4A7C15) ^ 0xD1B54A32D192ED03);
    let (w, h) = if wide { (7 + d.below(9), 3 + d.below(5)) } else { (3 + d.below(4), 3 + d.below(4)) };
    let crafters: Vec<Block> = crafters.iter().copied().filter(|b| b.plant().is_none()).chain((plants.len() == crafters.len()).then_some(Unloader)).collect();
    let crafters = &crafters[..];
    // Units go from machine to machine: room for a row of them.
    let long = plants.iter().filter(|b| !b.plant().unwrap().factory()).map(|b| b.size()).sum::<i32>() + 3;
    let (w, h) = if plants.is_empty() { (w, h) } else if d.chance(50) { (long + 1 + d.below(3), 5.max(long / 2) + d.below(4)) } else { (5.max(long / 2) + d.below(4), long + 1 + d.below(3)) };
    // Each print uses a few kinds, so that they meet often.
    let mut kinds = vec![crafters[0], Conveyor, Titanium];
    kinds.extend(&crafters[1..]);
    let mut all = vec![Armored, Plastanium, Junction, Bridge, Phase, Sorter, InvertedSorter, Router, Distributor, Overflow, Underflow, Unloader];
    if !plain {
        all.push(Container);
        all.push(Vault);
    }
    if !liquids.is_empty() {
        kinds.extend([Conduit, PulseConduit, Conduit]);
        all.extend([Conduit, PulseConduit, PlatedConduit, LiquidRouter, LiquidContainer, LiquidTank, LiquidJunction, LiquidJunction, BridgeConduit, PhaseConduit, WaterExtractor, LiquidRouter]);
    }
    // Every third print is about smelters that share through unloaders.
    let sharing = seed % 3 == 0;
    if sharing {
        kinds.extend((0..3).map(|i| crafters[i % crafters.len()]));
        kinds.extend([Unloader, Unloader, Unloader, Unloader, Unloader]);
    }
    for _ in 0..if sharing { d.below(2) } else { 2 + d.below(4) } {
        let k = d.pick(&all);
        kinds.extend([k, k]);
        if k == Plastanium {
            kinds.extend([k, k]);
        }
    }
    let mut site = Site::default();
    let mut used = std::collections::HashSet::new();
    let mut place = |site: &mut Site, p: Place| {
        let s = p.block.size();
        let cells: Vec<_> = (0..s * s).map(|i| (p.x + i % s, p.y + i / s)).collect();
        let ok = cells.iter().all(|c| !used.contains(c));
        if ok {
            used.extend(cells);
            site.places.push(p);
        }
        ok
    };
    let nodes = 1 + d.below(2);
    for _ in 0..nodes {
        let p = if plain || d.chance(70) { Place::new(Node, d.below(w), d.below(h), 0) } else { Place::new(LargeNode, d.below(w - 1), d.below(h - 1), 0) };
        place(&mut site, p);
    }
    let (first, next): (Vec<Block>, Vec<Block>) = plants.iter().partition(|b| b.plant().unwrap().factory());
    for _ in 0..if plants.is_empty() { 0 } else { 1 + d.below(2) } {
        let mut r = if d.chance(60) { if w > h { 0 } else { 1 } } else { d.below(4) as usize };
        let mut row = vec![if first.is_empty() { d.pick(&next) } else { d.pick(&first) }];
        row.extend(&next);
        let half = row[0].size() / 2;
        let along = |n: i32, d: i32| if d > 0 { half } else if d < 0 { n - 1 - half } else { n / 2 };
        let (mut x, mut y) = (along(w, D4[r].0) + d.below(2), along(h, D4[r].1) + d.below(2));
        for i in 0..row.len() {
            let half = row[i].size() / 2;
            let mut p = Place::new(row[i], x - half, y - half, r);
            if row[i].plant().unwrap().factory() {
                p.unit = Some(row[i].plant().unwrap().plans[d.below(row[i].plant().unwrap().plans.len() as i32) as usize].unit);
            }
            if !place(&mut site, p) {
                break;
            }
            if let Some(b) = row.get(i + 1) {
                let (step, side) = (half + b.size() / 2 + 1, if d.chance(30) { d.below(3) - 1 } else { 0 });
                (x, y) = (x + D4[r].0 * step + D4[r].1.abs() * side, y + D4[r].1 * step + D4[r].0.abs() * side);
                if d.chance(15) {
                    r = (r + 1 + 2 * d.below(2) as usize) % 4;
                }
            }
        }
    }
    // Lines of plastanium, or they rarely connect.
    if kinds.contains(&Plastanium) {
        for _ in 0..2 {
            let (x, y, r) = (d.below(w), d.below(h), d.below(4) as usize);
            for i in 0..2 + d.below(4) {
                let (x, y) = (x + D4[r].0 * i, y + D4[r].1 * i);
                if (0..w).contains(&x) && (0..h).contains(&y) {
                    place(&mut site, Place::new(Plastanium, x, y, r));
                }
            }
        }
    }
    let tries = w * h * (1 + d.below(3));
    for _ in 0..tries {
        let block = d.pick(&kinds);
        let s = block.size();
        if s > w || s > h {
            continue;
        }
        let mut p = Place::new(block, d.below(w - s + 1), d.below(h - s + 1), if block.rotates() || d.chance(20) { d.below(4) as usize } else { 0 });
        if matches!(block, Sorter | InvertedSorter | Unloader) && d.chance(90) {
            let other = if block == Unloader { ins[ins.len() - 1] } else { OTHER };
            p.item = Some(d.pick(&[&ins[..], &outs, &ins, &[other]].concat()));
        }
        place(&mut site, p);
    }
    if wide && seed % 4 == 0 {
        for _ in 0..2 + d.below(2) {
            let p = Place::new(MassDriver, d.below(w + 30) - 10, h + 4 + d.below(20), 0);
            place(&mut site, p.clone());
            // Something to fill or empty it.
            for x in [p.x - 1, p.x + 3] {
                let block = d.pick(&[Conveyor, Titanium, Router, Unloader, Void, Bridge]);
                place(&mut site, Place::new(block, x, p.y + d.below(3), 0));
            }
        }
    }
    let n = site.places.len();
    // Shuffle the placement order.
    for i in (1..n).rev() {
        let j = d.below(i as i32 + 1) as usize;
        site.places.swap(i, j);
    }
    for i in 0..n {
        let p = site.places[i].clone();
        let others: Vec<(i32, i32)> = site.places.iter().filter(|q| match p.block {
            Bridge => q.block == Bridge && (q.x == p.x || q.y == p.y) && (q.x - p.x).abs() + (q.y - p.y).abs() <= 5,
            Phase => q.block == Phase && (q.x == p.x || q.y == p.y),
            BridgeConduit => q.block == BridgeConduit && (q.x == p.x || q.y == p.y) && (q.x - p.x).abs() + (q.y - p.y).abs() <= 5,
            PhaseConduit => q.block == PhaseConduit && (q.x == p.x || q.y == p.y),
            MassDriver => q.block == MassDriver && (q.x, q.y) != (p.x, p.y),
            Node | LargeNode => q.block.uses_power() || q.block.is_node(),
            _ => false,
        }).map(|q| (q.x, q.y)).collect();
        if matches!(p.block, Bridge | Phase | MassDriver | BridgeConduit | PhaseConduit) && !others.is_empty() && d.chance(75) {
            site.places[i].to = Some(d.pick(&others));
        }
        if p.block.is_node() {
            site.grid.push(i);
            if d.chance(90) {
                site.places[i].links = Some(others.into_iter().filter(|_| d.chance(80)).collect());
            }
        }
    }
    // Supplies and sinks around it.
    let mut border: Vec<(i32, i32, usize)> = vec![];
    border.extend((0..h).flat_map(|y| [(-1, y, 0), (w, y, 2)]));
    border.extend((0..w).flat_map(|x| [(x, -1, 1), (x, h, 3)]));
    for i in (1..border.len()).rev() {
        border.swap(i, d.below(i as i32 + 1) as usize);
    }
    let (feeds, sinks) = ((2 + d.below(4) as usize).max(ins.len()), 2 + d.below(4) as usize);
    let mut open = border.into_iter();
    let mut backs = vec![];
    for (i, (x, y, r)) in open.by_ref().take(feeds).enumerate() {
        let entry = site.places.len();
        site.places.push(Place::new(d.pick(&[Conveyor, Titanium, Titanium, Armored]), x, y, r));
        let item = if d.chance(8) && !outs.is_empty() { outs[0] } else { ins[i % ins.len()] };
        backs.push((entry, item, Place::new(Conveyor, x - D4[r].0, y - D4[r].1, r)));
    }
    if !liquids.is_empty() {
        for (i, (x, y, r)) in open.by_ref().take(2 + d.below(4) as usize).enumerate() {
            let entry = site.places.len();
            site.places.push(Place::new(d.pick(&[Conduit, PulseConduit, PlatedConduit]), x, y, r));
            let liquid = if d.chance(4) { WATER + d.below(4) as u8 } else { liquids[i % liquids.len()] };
            backs.push((entry, liquid, Place::new(Conduit, x - D4[r].0, y - D4[r].1, r)));
        }
        for (x, y, r) in open.by_ref().take(1 + d.below(3) as usize) {
            site.places.push(Place::new(d.pick(&[Conduit, PulseConduit]), x, y, (r + 2) % 4));
            backs.push((usize::MAX, 0, Place::new(Drain, x - D4[r].0, y - D4[r].1, 0)));
        }
    }
    for (x, y, r) in open.take(sinks) {
        if d.chance(50) {
            site.places.push(Place::new(d.pick(&[Conveyor, Titanium]), x, y, (r + 2) % 4));
            backs.push((usize::MAX, 0, Place::new(Void, x - D4[r].0, y - D4[r].1, 0)));
        } else {
            site.places.push(Place::new(Void, x, y, 0));
        }
    }
    for i in 0..site.places.len() {
        if site.places[i].block == MassDriver {
            if d.chance(90) {
                site.grid.push(i);
            }
            let (x, y) = (site.places[i].x, site.places[i].y);
            if d.chance(60) {
                backs.push((i, d.pick(&every), Place::new(Conveyor, x + 1, y - 1, 1)));
            }
        }
    }
    for (entry, item, p) in backs {
        site.places.push(p);
        if entry != usize::MAX {
            let rate = if item >= ITEMS as u8 { d.pick(&[0.7, 3.0, 6.0, 12.0, 15.0, 30.0, 100.0]) } else { d.pick(&[0.5, 1.5, 1.5, 3.0, 3.0, 5.4, 6.0, 9.0, 15.0]) };
            site.feeds.push(Feed { entry, back: site.places.len() - 1, item, rate });
        }
    }
    site
}
