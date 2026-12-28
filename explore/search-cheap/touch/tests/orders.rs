//! `Orders` leaves out neighbors that never take anything. Where they stand must not matter.
#[path = "../src/cases.rs"]
#[allow(dead_code)]
mod cases;
use touch::orders::Orders;
use touch::*;

#[test]
fn only_the_listed_neighbors_matter() {
    let o = Options::default();
    let mut dice = Rng(7);
    let mut tried = 0;
    for seed in 1..=1500 {
        let site = cases::random(seed, false);
        let Ok(all) = Orders::new(&site, &o) else { continue };
        let mut a = all.sample(seed);
        // The same orders with the other neighbors, and their counters, scattered anywhere.
        let mut near = a.neighbors().to_vec();
        let mut used = vec![];
        let mut moved = false;
        for (b, list) in near.iter_mut().enumerate() {
            let who = all.choices().into_iter().find(|c| c.0 == b).map_or(vec![], |c| c.1);
            let counters = if site.places[b].block == Block::Unloader { a.partners(b) } else { vec![] };
            let (mut keep, rest): (Vec<_>, Vec<_>) = list.iter().partition(|n| who.contains(n));
            // Without a choice at most one matters, but it isn't named; any place will do.
            for n in rest {
                keep.insert(dice.below(keep.len() + 1), n);
            }
            moved |= keep != *list;
            *list = keep;
            if !counters.is_empty() {
                let at = |n: &usize| counters.iter().find(|p| p.0 == *n).unwrap().1;
                used.push((b, list.iter().map(|n| if who.contains(n) { at(n) } else { dice.below(9) as u32 }).collect::<Vec<_>>()));
            }
        }
        let mut b = World::with_neighbors(&site, &o, near).unwrap();
        used.iter().for_each(|(u, v)| b.set_used(*u, v));
        for _ in 0..1500 {
            a.tick();
            b.tick();
            assert_eq!((a.voids(), a.fed(), a.crafts()), (b.voids(), b.fed(), b.crafts()), "seed {seed}, tick {}", a.now);
            let n = site.places.len();
            assert!((0..n).all(|i| a.holds(i) == b.holds(i)), "seed {seed}, tick {}", a.now);
        }
        tried += moved as u32;
    }
    assert!(tried > 1000, "{tried}");
}

struct Rng(u64);
impl Rng {
    fn below(&mut self, n: usize) -> usize {
        self.0 = self.0.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        (self.0 >> 33) as usize % n
    }
}
