//! Tests model/NoLeak.bend on random prints: smelter i has an unset unloader k on an outlet as its
//! only neighbour but for smelters and nodes. With the outlet's belt ahead in k's order, is the
//! first thing k moves a raw item into that belt, and does a raw item then reach the sink?
//! trial [prints] [most other blocks beside a smelter that k touches] [plastanium beside k: 0 or 1]
use sim2::print::{Inlet, Outlet, Print};
use sim2::Block::*;
use sim2::*;

struct Dice(u64);
impl Dice {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        z ^ (z >> 31)
    }
    fn below(&mut self, n: i32) -> i32 {
        (self.next() % n as u64) as i32
    }
    fn chance(&mut self, p: i32) -> bool {
        self.below(100) < p
    }
    fn pick<T: Copy>(&mut self, v: &[T]) -> T {
        v[self.below(v.len() as i32) as usize]
    }
}

fn touch(p: &Place, q: &Place) -> bool {
    let (s, t) = (p.block.size(), q.block.size());
    let (ox, oy) = (p.x < q.x + t && q.x < p.x + s, p.y < q.y + t && q.y < p.y + s);
    (oy && (q.x == p.x + s || q.x + t == p.x)) || (ox && (q.y == p.y + s || q.y + t == p.y))
}
fn plain(b: Block) -> bool {
    b == Smelter || b == Node
}

fn draw(d: &mut Dice, most: usize, plast: bool) -> Option<(Print, usize, usize)> {
    let (w, h) = (4 + d.below(4), 3 + d.below(4));
    let mut p = Print::default();
    let mut used = std::collections::HashSet::new();
    let mut place = |p: &mut Print, t: Place| {
        let s = t.block.size();
        let cells: Vec<_> = (0..s * s).map(|i| (t.x + i % s, t.y + i / s)).collect();
        let ok = cells.iter().all(|c| !used.contains(c) && c.0 < w && c.1 < h && c.0 >= 0 && c.1 >= 0);
        if ok {
            used.extend(cells);
            p.tiles.push(t);
        }
        ok
    };
    // k on the lower edge, i beside or above it.
    let kx = d.below(w);
    place(&mut p, Place::new(Unloader, kx, 0, 0));
    let (ix, iy) = d.pick(&[(kx - 2, 0), (kx + 1, 0), (kx, 1), (kx - 1, 1)]);
    if !place(&mut p, Place::new(Smelter, ix, iy, 0)) {
        return None;
    }
    if d.chance(90) {
        let (jx, jy) = d.pick(&[(kx - 2, 0), (kx + 1, 0), (kx, 1), (kx - 1, 1)]);
        place(&mut p, Place::new(Smelter, jx, jy, 0));
    }
    for _ in 0..d.below(4) {
        let t = Place::new(Smelter, d.below(w - 1), d.below(h - 1), 0);
        place(&mut p, t);
    }
    let kinds = [Conveyor, Conveyor, Titanium, Titanium, Armored, Junction, Bridge, Phase, Sorter, InvertedSorter, Router, Distributor, Overflow, Underflow, Unloader, Unloader, Unloader, Plastanium, Node];
    let few: Vec<Block> = (0..2 + d.below(4)).map(|_| d.pick(&kinds)).collect();
    for _ in 0..w * h * 2 {
        let b = d.pick(&few);
        let mut t = Place::new(b, d.below(w), d.below(h), if b.rotates() { d.below(4) as usize } else { 0 });
        // Nothing but smelters and nodes beside i.
        if touch(&t, &p.tiles[1]) && !plain(b) {
            t.block = Node;
            t.rot = 0;
        }
        if matches!(b, Sorter | InvertedSorter | Unloader) && t.block == b && d.chance(60) {
            t.item = Some(d.pick(&[SAND, COAL, SILICON, SAND, COAL]));
        }
        place(&mut p, t);
    }
    if !p.tiles.iter().any(|t| t.block == Node) {
        return None;
    }
    let (left, low) = (p.tiles.iter().map(|t| t.x).min()?, p.tiles.iter().map(|t| t.y).min()?);
    let (bw, bh) = p.size();
    let ovens: Vec<(i32, i32)> = p.tiles.iter().filter(|t| t.block.uses_power()).map(|t| (t.x, t.y)).collect();
    let mut first = true;
    let spans: Vec<Place> = p.tiles.iter().filter(|t| matches!(t.block, Bridge | Phase)).cloned().collect();
    for t in p.tiles.iter_mut() {
        if t.block == Node {
            t.links = Some(if first { ovens.clone() } else { vec![] });
            first = false;
        }
        if matches!(t.block, Bridge | Phase) {
            let to: Vec<_> = spans.iter().filter(|q| q.block == t.block && (q.x, q.y) != (t.x, t.y) && (q.x == t.x || q.y == t.y) && (q.x - t.x).abs() + (q.y - t.y).abs() <= 3).map(|q| (q.x, q.y)).collect();
            if !to.is_empty() && d.chance(70) {
                t.to = Some(d.pick(&to));
            }
        }
    }
    // The hypotheses.
    let k = p.tiles[0].clone();
    if low != 0 { return None; }
    for (n, t) in p.tiles.iter().enumerate() {
        if n > 1 && touch(t, &p.tiles[1]) && !plain(t.block) {
            return None;
        }
        if n > 1 && touch(t, &k) {
            if t.block == Plastanium && !plast {
                return None;
            }
            if t.block == Smelter && p.tiles.iter().enumerate().filter(|(m, q)| *m > 0 && touch(q, t) && !plain(q.block)).count() > most {
                return None;
            }
        }
    }
    p.outlets.push(Outlet { x: k.x, y: 0, side: 3 });
    // The supply, wherever the edge takes it.
    let mut edge: Vec<(i32, i32, usize)> = vec![];
    for x in left..left + bw {
        edge.extend([(x, 0, 3), (x, bh - 1, 1)]);
    }
    for y in 0..bh {
        edge.extend([(left, y, 2), (left + bw - 1, y, 0)]);
    }
    let mut n = 0;
    for _ in 0..40 {
        let (x, y, s) = d.pick(&edge);
        let Some(t) = p.tiles.iter().find(|t| (t.x..t.x + t.block.size()).contains(&x) && (t.y..t.y + t.block.size()).contains(&y)) else { continue };
        if plain(t.block) || (t.block.rotates() && t.rot == s) || (x, y) == (k.x, k.y) || p.inlets.iter().any(|i| (i.x, i.y) == (x, y)) {
            continue;
        }
        p.inlets.push(Inlet { item: (n % 2) as u8, x, y, from: s, rate: d.pick(&[1.5, 3.0, 5.0, 8.0]) });
        n += 1;
        if n >= 2 + d.below(3) {
            break;
        }
    }
    if n < 2 { None } else { Some((p, 0, 1)) }
}

fn main() {
    let a: Vec<u64> = std::env::args().skip(1).map(|s| s.parse().unwrap()).collect();
    let (count, most, plast) = (a[0], a[1] as usize, a.get(2) == Some(&1));
    let (mut tried, mut moved, mut leaked, mut quiet, mut odd, mut silicon) = (0, 0, 0, 0, 0, 0);
    for seed in 0..count {
        let mut d = Dice(seed.wrapping_mul(0x9E3779B97F4A7C15) ^ 77);
        let Some((p, k, i)) = draw(&mut d, most, plast) else { continue };
        let o = Options { timing: Timing::Nominal, neighbors: Neighbors::Shuffled(seed), ..Options::default() };
        let Ok((site, _)) = p.site(&o) else { continue };
        let Ok(mut w) = World::new(&site, &o) else { continue };
        let out = (p.tiles.len()..site.places.len()).find(|&b| touch(&site.places[b], &site.places[k]) && site.places[b].x == p.tiles[k].x && site.places[b].y == -1).unwrap();
        let near: Vec<usize> = w.partners(k).iter().map(|x| x.0).collect();
        for (n, t) in site.places.iter().enumerate() {
            if t.block == Unloader {
                let len = w.partners(n).len();
                let used: Vec<u32> = (0..len).map(|q| (n == k && near[q] == out) as u32).collect();
                w.set_used(n, &used);
            }
        }
        tried += 1;
        let mut first = None;
        let mut bad = None;
        for t in 0..6000 {
            w.tick();
            let raws: u64 = w.delivered(SAND) + w.delivered(COAL);
            let (hi, ho) = (w.holds(i), w.holds(out));
            if first.is_none() && (hi.iter().any(|&n| n > 0) || ho.iter().any(|&n| n > 0)) {
                first = Some(t);
                moved += 1;
                if ho[0] + ho[1] == 0 || hi.iter().any(|&n| n > 0) {
                    bad = Some(t);
                    if ho[2] > 0 { silicon += 1; } else { odd += 1; }
                }
            }
            if let Some(f) = first {
                let mine = w.voids()[site.places.iter().filter(|q| q.block == Void).position(|q| q.x == site.places[out].x && q.y == -2).unwrap()];
                if mine[0] + mine[1] > 0 {
                    leaked += 1;
                    break;
                }
                let _ = raws;
                if t > f + 60 && bad.is_none() {
                    println!("seed {seed}: no leak 60 ticks after the first move");
                    odd += 1;
                    break;
                }
            }
        }
        if first.is_none() {
            quiet += 1;
        }
        if let Some(t) = bad {
            println!("seed {seed}: first move at tick {t} isn't a raw item into the outlet; raw items that way later: {}\n{}", w.voids().iter().map(|v| v[0] + v[1]).sum::<u64>(), if silicon + odd <= 2 { p.json() } else { String::new() });
        }
    }
    println!("{tried} prints: never moved {quiet}, moved {moved}, leaked {leaked}, silicon first {silicon}, otherwise odd {odd}");
}
