//! What lines of each block really carry in sim2 (Float timing): items a second that arrive, over 200 s after 100 s.
use sim2::*;

struct Rig { site: Site }
impl Rig {
    fn new() -> Rig { Rig { site: Site::default() } }
    fn put(&mut self, b: Block, x: i32, y: i32, rot: usize, to: Option<(i32, i32)>) -> usize {
        let mut p = Place::new(b, x, y, rot);
        p.to = to;
        self.site.places.push(p);
        self.site.places.len() - 1
    }
    fn feed(&mut self, entry: usize, item: u8, rate: f64, (x, y): (i32, i32), rot: usize) {
        let back = self.put(Block::Conveyor, x, y, rot, None);
        self.site.feeds.push(Feed { entry, back, item, rate });
    }
    fn measure(mut self, name: &str) {
        self.site.grid = (0..self.site.places.len()).filter(|&i| self.site.places[i].block.uses_power()).collect();
        let node = self.put(Block::Node, -90, -90, 0, None);
        self.site.grid.push(node);
        let mut w = World::new(&self.site, &Options::default()).unwrap();
        for _ in 0..6000 { w.tick(); }
        let a: Vec<u64> = w.voids().iter().map(|v| v.iter().sum()).collect();
        for _ in 0..12000 { w.tick(); }
        let b: Vec<u64> = w.voids().iter().map(|v| v.iter().sum()).collect();
        let r: Vec<String> = b.iter().zip(&a).map(|(b, a)| format!("{:.3}", (b - a) as f64 / 200.0)).collect();
        println!("{name}: {:.3}/s ({})", b.iter().zip(&a).map(|(b, a)| b - a).sum::<u64>() as f64 / 200.0, r.join(" "));
    }
}

fn main() {
    for (name, block, hop) in [("phase conveyors, 12 apart", Block::Phase, 12), ("bridges, 4 apart", Block::Bridge, 4)] {
        for hops in [1, 2, 5, 10] {
            let mut r = Rig::new();
            let first = r.put(block, 0, 0, 0, Some((hop, 0)));
            for i in 1..hops { r.put(block, i * hop, 0, 0, Some(((i + 1) * hop, 0))); }
            r.put(block, hops * hop, 0, 0, None);
            r.put(Block::Void, hops * hop + 1, 0, 0, None);
            r.feed(first, SAND, 60.0, (-1, 0), 0);
            r.measure(&format!("{name}, {hops} hops, fed 60/s"));
        }
    }
    for (name, block) in [("plastanium", Block::Plastanium), ("titanium belt", Block::Titanium), ("plain belt", Block::Conveyor), ("junctions", Block::Junction)] {
        for len in [4, 40] {
            let mut r = Rig::new();
            let first = r.put(block, 0, 0, 0, None);
            for x in 1..len { r.put(block, x, 0, 0, None); }
            r.put(Block::Void, len, 0, 0, None);
            r.feed(first, SAND, 60.0, (-1, 0), 0);
            r.measure(&format!("{name}, {len} tiles, fed 60/s"));
        }
    }
    // One phase end that n outside phase conveyors link to, and what takes its items.
    for links in [1, 2, 3] {
        for (what, sinks) in [("a void on one side", 1), ("voids on two sides", 2)] {
            let mut r = Rig::new();
            r.put(Block::Phase, 0, 0, 0, None);
            for i in 1..=links { let e = r.put(Block::Phase, 0, -3 * i, 1, Some((0, 0))); r.feed(e, SAND, 60.0, (-1, -3 * i), 0); }
            r.put(Block::Void, 0, 1, 0, None);
            if sinks > 1 { r.put(Block::Void, 1, 0, 0, None); }
            r.measure(&format!("phase end, {links} links in from one side, {what}"));
        }
    }
    for (name, block) in [("titanium belt", Block::Titanium), ("plain belt", Block::Conveyor), ("phase conveyor", Block::Phase), ("plastanium", Block::Plastanium), ("bridge", Block::Bridge)] {
        let mut r = Rig::new();
        r.put(Block::Phase, 0, 0, 0, None);
        for i in 1..=2 { let e = r.put(Block::Phase, 0, -3 * i, 1, Some((0, 0))); r.feed(e, SAND, 60.0, (-1, -3 * i), 0); }
        let to = match block { Block::Phase => Some((0, 13)), Block::Bridge => Some((0, 5)), _ => None };
        r.put(block, 0, 1, 1, to);
        match to {
            Some((x, y)) => { r.put(block, x, y, 0, None); r.put(Block::Void, x, y + 1, 0, None); }
            None => { for y in 2..5 { r.put(block, 0, y, 1, None); } r.put(Block::Void, 0, 5, 0, None); }
        }
        r.measure(&format!("phase end with 60/s hands out to one {name}"));
    }
    // Splitting 30/s at a phase end over n starts beside it.
    for n in [2usize, 3] {
        let mut r = Rig::new();
        r.put(Block::Phase, 0, 0, 0, None);
        let e = r.put(Block::Phase, 0, -5, 1, Some((0, 0)));
        r.feed(e, COAL, 60.0, (-1, -5), 0);
        for (i, (x, y)) in [(1, 0), (-1, 0), (0, 1)].into_iter().take(n).enumerate() {
            let to = [(1, 8), (-1, 8), (0, 9)][i];
            r.put(Block::Phase, x, y, 0, Some(to));
            r.put(Block::Phase, to.0, to.1, 0, None);
            r.put(Block::Void, to.0, to.1 + 1, 0, None);
        }
        r.measure(&format!("one phase end into {n} phase starts beside it"));
    }
    // Several starts into one relay (silicon collects like this).
    for n in [2, 4] {
        let mut r = Rig::new();
        r.put(Block::Phase, 0, 0, 0, Some((12, 0)));
        r.put(Block::Phase, 12, 0, 0, None);
        r.put(Block::Void, 13, 0, 0, None);
        for i in 1..=n { let e = r.put(Block::Phase, 0, -2 * i, 0, Some((0, 0))); r.feed(e, SAND, 28.0 / n as f64, (-1, -2 * i), 0); }
        r.measure(&format!("{n} starts with 28/s in all link to one relay"));
    }
}
