//! The searches for hostile supply and the skipping of `drift` with other crafters than smelters: known silicon prints with
//! another crafter of the same size, its items on the belts of coal and sand, at its own rates.
use sim2::drift::drift;
use sim2::orders::Orders;
use sim2::print::Print;
use sim2::*;

fn swapped(f: &str, block: Block) -> Print {
    let dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/fixtures/banks");
    let mut p = Print::parse(&std::fs::read_to_string(dir.join(f)).unwrap()).unwrap();
    let r = block.recipe().unwrap();
    let to = |i: u8| match i {
        COAL => r.takes[0].0,
        SAND => r.takes.get(1).map_or(NO_ITEM, |t| t.0),
        _ => r.makes[0].0,
    };
    for t in &mut p.tiles {
        if t.block == Block::Smelter {
            t.block = block;
        }
        t.item = t.item.map(to);
    }
    p.inlets.retain(|i| to(i.item) != NO_ITEM);
    for i in &mut p.inlets {
        let crafters = i.rate / if i.item == SAND { 3.0 } else { 1.5 };
        i.item = to(i.item);
        i.rate = crafters * r.needs(i.item) as f64 * r.speed();
    }
    p.want *= r.gives(r.makes[0].0) as f64 * r.speed() / 1.5;
    p
}
/// One crafter with a conveyor straight into it for each item, and one out of it.
fn star(block: Block) -> Print {
    let (r, n) = (block.recipe().unwrap(), block.size());
    let text = |x: i32, y: i32, rot: usize, kind: &str| format!(r#"{{"block":"{kind}","x":{x},"y":{y},"rot":{rot}}}"#);
    // Places around it, and which way is in.
    let around = (0..n).map(|k| (-1, k, 0)).chain((0..n).map(|k| (n, k, 2))).chain((0..n).map(|k| (k, n, 3))).chain([(0, -1, 1)]);
    let sides = ["west", "south", "east", "north"];
    let (mut tiles, mut inlets) = (vec![text(0, 0, 0, block.name())], vec![]);
    let mut rest = around.collect::<Vec<_>>();
    for &(item, count) in r.takes {
        let (x, y, rot) = rest.remove(0);
        tiles.push(text(x, y, rot, "titanium-conveyor"));
        inlets.push(format!(r#"{{"item":"{}","x":{x},"y":{y},"from":"{}","rate":{}}}"#, NAMES[item as usize], sides[[0, 1, 2, 3][rot]], count as f64 * r.speed()));
    }
    if let Some((liquid, _)) = r.drinks {
        // A fifth more than it uses: its tank never runs low then.
        let (x, y, rot) = rest.remove(0);
        tiles.push(text(x, y, rot, "conduit"));
        inlets.push(format!(r#"{{"item":"{}","x":{x},"y":{y},"from":"{}","rate":{}}}"#, NAMES[liquid as usize], sides[rot], 1.2 * r.takes_in(liquid)));
    }
    let (x, y, rot) = rest.pop().unwrap();
    tiles.push(text(x, y, (rot + 2) % 4, if r.pours.is_some() { "conduit" } else { "titanium-conveyor" }));
    if r.power > 0.0 {
        let (x, y, _) = rest.remove(0);
        tiles.push(format!(r#"{{"block":"power-node","x":{x},"y":{y},"rot":0,"links":[[0,0]]}}"#));
    }
    let want = if r.draws.is_empty() { r.gives_out(r.makes.first().map_or_else(|| r.pours.unwrap().0, |m| m.0)) } else { r.speed() };
    Print::parse(&format!(r#"{{"name":"star","tiles":[{}],"inlets":[{}],"outlets":[{{"x":{x},"y":{y},"side":"south"}}],"want":{want}}}"#, tiles.join(","), inlets.join(","))).unwrap()
}
const ALL: [Block; 15] = [Block::MultiPress, Block::Compressor, Block::CryofluidMixer, Block::Melter, Block::SporePress, Block::Centrifuge, Block::Cultivator,
    Block::Press, Block::Kiln, Block::PyratiteMixer, Block::BlastMixer, Block::Pulverizer, Block::Weaver, Block::SurgeSmelter, Block::Crucible];

fn options(timing: Timing, supply: f64) -> Options {
    Options { timing, feed: FeedCount::Pattern, exact_clock: true, supply, ..Options::default() }
}
const TWO: [Block; 4] = [Block::Press, Block::Kiln, Block::BlastMixer, Block::Weaver];

/// What happens is among what `split` follows, for each item.
#[test]
fn exact_check_allows_all_that_happens() {
    std::thread::scope(|s| for block in TWO {
        s.spawn(move || for f in ["4x2.json", "tricks/k2-6x2.json", "tricks/k2-2x6-cost127.json", "tricks/k3-9x2.json"] {
            if (f.contains("2x6") || f.contains("chain")) && block == Block::Press {
                continue; // its sorters stand on sand
            }
            let p = swapped(f, block);
            let o = options(Timing::Nominal, 1.0);
            let w = p.world(&o).unwrap();
            let pull = w.pull(&w.apart().unwrap()).unwrap();
            assert_eq!(pull.is_some(), f.contains("9x2"));
            for &(item, _) in block.recipe().unwrap().takes {
                let (mut site, _) = p.site(&o).unwrap();
                let all = Orders::new(&site, &o).unwrap();
                site.feeds.retain(|x| x.item == item);
                // Much on one line has too many states.
                let Ok(line) = split::Line::new(&World::new(&site, &o).unwrap(), item, 100_000) else { continue };
                for seed in 0..4 {
                    let mut w = all.sample(seed);
                    w.shuffle(seed);
                    split::check(&line, pull, w, 40_000, seed).unwrap_or_else(|t| panic!("{f} {} {} seed {seed}: tick {t}", block.name(), NAMES[item as usize]));
                }
            }
        });
    });
}

/// Enough supply is found enough and too little too little, and what is made never waits long.
#[test]
fn exact_check_tells_good_from_bad() {
    for block in ALL {
        for (supply, good) in [(1.0, true), (0.96, false)] {
            let (p, o) = (star(block), options(Timing::Nominal, supply));
            let (mut site, _) = p.site(&o).unwrap();
            let w = World::new(&site, &o).unwrap();
            let flows = w.apart().unwrap();
            let v = split::vent(&w, &flows, None, 1_000_000).unwrap();
            assert!(v.iter().all(|v| v.most < v.full), "{} {v:?}", block.name());
            // Of the liquids nothing is asked here: they are there.
            let Some(&(item, _)) = block.recipe().unwrap().takes.last() else { continue };
            site.feeds.retain(|x| x.item == item);
            let line = split::Line::new(&World::new(&site, &o).unwrap(), item, 200_000).unwrap();
            assert_eq!(split::decide(&line, None).unwrap().rounds.is_some(), good, "{} {supply}", block.name());
        }
    }
}

/// Every recipe runs at full speed for ever, and the search by beams finds nothing at the full rate but does below it.
#[test]
fn searches_know_every_recipe() {
    std::thread::scope(|s| for block in ALL {
        s.spawn(move || {
            let p = star(block);
            let f = p.forever(&Options::default(), 1_000_000).unwrap();
            assert!(f.full(), "{} {f:?}", block.name());
            assert_eq!(p.measure(&Options::default(), 600).unwrap().status, "ok", "{}", block.name());
            let few = adversary::Effort { beams: 20, ..adversary::Effort::default() };
            for (supply, good) in [(1.0, true), (0.9, false)] {
                if !good && block.recipe().unwrap().takes.is_empty() {
                    continue;
                }
                let w = p.world(&options(Timing::Nominal, supply)).unwrap();
                assert_eq!(adversary::search(|_| w.clone(), few, 1).failure.is_none(), good, "{} {supply}", block.name());
            }
        });
    });
}

/// Skipping ends in the very state that simulating every tick gives, through the long and short crafts of each.
#[test]
fn skipping_changes_nothing() {
    let mut all = vec![];
    for block in TWO {
        all.push((swapped("tricks/k3-9x2.json", block), 1.0, Neighbors::Reversed));
        if block != Block::Press {
            all.push((swapped("unloader/chain2.json", block), 1.0, Neighbors::Shuffled(3))); // its unloader takes sand
        }
    }
    ALL.iter().for_each(|&b| all.push((star(b), 1.2, Neighbors::Placed)));
    std::thread::scope(|s| for (p, supply, neighbors) in all {
        s.spawn(move || {
            let name = format!("{} {}", p.name, p.tiles[0].block.name());
            let o = Options { supply, neighbors, exact_clock: true, ..Options::default() };
            let d = drift(p.world(&o).unwrap(), 9_000_000, u64::MAX, false);
            let mut w = p.world(&o).unwrap();
            (0..d.ticks).for_each(|_| w.tick());
            let (mut a, mut b) = (vec![], vec![]);
            w.key(&mut a);
            d.end.as_ref().unwrap().key(&mut b);
            assert_eq!(a, b, "{name}");
            assert_eq!(w.idle(), d.idle, "{name}");
            println!("{name}: {} ticks, {} simulated, idle {:?}, {:?}", d.ticks, d.simulated, d.idle, d.repeat);
        });
    });
}

/// The draws of arc's Rand, and a separator that never stops: it makes one item a craft, in the shares of its results.
#[test]
fn separators() {
    for (block, products) in [(Block::Separator, vec![COPPER, LEAD, GRAPHITE, TITANIUM]), (Block::Disassembler, vec![SAND, GRAPHITE, TITANIUM, THORIUM])] {
        let p = star(block);
        let mut all = p.products();
        all.sort();
        let mut want = products.clone();
        want.sort();
        assert_eq!(all, want);
        for luck in 0..3 {
            let o = Options { luck, ..Options::default() };
            let r = p.measure(&o, 1200).unwrap();
            assert_eq!(r.status, "ok", "{r:?}");
            let mut w = p.world(&o).unwrap();
            (0..600_000).for_each(|_| w.tick());
            for &i in &products {
                let (got, share) = (w.delivered(i) as f64 / w.made() as f64, block.recipe().unwrap().share(i));
                assert!((got - share).abs() < 0.015, "{} {got} {share}", NAMES[i as usize]);
            }
        }
        // What it makes can't be foreseen: the exact check says so.
        assert!(p.world(&options(Timing::Nominal, 1.0)).unwrap().apart().is_err());
        let few = adversary::Effort { beams: 20, ..adversary::Effort::default() };
        if block == Block::Disassembler {
            assert!(adversary::search(|_| p.world(&options(Timing::Nominal, 0.9)).unwrap(), few, 1).failure.is_some());
        }
        assert!(adversary::search(|_| p.world(&options(Timing::Nominal, 1.0)).unwrap(), few, 1).failure.is_none());
    }
}
