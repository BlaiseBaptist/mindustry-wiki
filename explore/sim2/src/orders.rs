//! Every neighbor order and every start of the unloaders' "last used" counters that could make a
//! difference to a print.
//!
//! The game orders a building's neighbors by identity hash, and unloaders may begin with stale
//! counters. Both only matter in two places:
//! - A block that hands items on tries its neighbors in turn, starting after the last that took
//!   one. Neighbors that never take anything are skipped without a trace, so only the order of the
//!   others counts.
//! - An unloader compares the counters of its partners, and keeps its last sorted order where they
//!   are equal. They all rise together until used, so their values don't matter, only which is
//!   larger and which are equal: n partners can start in n! 2^(n-1) ways.
//! Plastanium conveyors also choose their role by neighbor order, so all their orders count.
//!
//! Left out: a counter that starts so high that it wraps (at 2^31 - 1, after more than a year of use).
use crate::*;

struct Choice {
    building: usize,
    /// The neighbors whose order matters.
    who: Vec<usize>,
    unloader: bool,
    ways: u128,
}

pub struct Orders {
    site: Site,
    options: Options,
    near: Vec<Vec<usize>>,
    choices: Vec<Choice>,
}

impl Orders {
    pub fn new(site: &Site, options: &Options) -> Result<Orders, String> {
        let base = World::new(site, &Options { neighbors: Neighbors::Placed, counters: Counters::Zero, ..options.clone() })?;
        let near = base.neighbors().to_vec();
        let mut choices = vec![];
        for (b, all) in near.iter().enumerate() {
            let block = base.block(b);
            let who: Vec<usize> = all.iter().copied().filter(|&n| match block {
                Block::Plastanium => base.block(n) != Block::Node,
                Block::Smelter | Block::Router | Block::Distributor | Block::MassDriver => base.may_take(n, b),
                Block::Bridge | Block::Phase => !base.sends(b) && base.may_take(n, b),
                Block::Unloader => matches!(base.block(n), Block::Smelter | Block::Plastanium | Block::MassDriver) || base.may_take(n, b),
                _ => false,
            }).collect();
            let unloader = block == Block::Unloader;
            if who.len() > 1 {
                let mut ways = (1..=who.len() as u128).product();
                if unloader {
                    ways <<= who.len() - 1;
                }
                choices.push(Choice { building: b, who, unloader, ways });
            }
        }
        Ok(Orders { site: site.clone(), options: options.clone(), near, choices })
    }

    /// How many worlds there are; saturates.
    pub fn count(&self) -> u128 {
        self.choices.iter().fold(1, |n: u128, c| n.saturating_mul(c.ways))
    }

    /// The building, its neighbors that matter, and the number of ways, of each choice.
    pub fn choices(&self) -> Vec<(usize, Vec<usize>, u128)> {
        self.choices.iter().map(|c| (c.building, c.who.clone(), c.ways)).collect()
    }

    /// World `n` of `0..count()`.
    pub fn world(&self, mut n: u128) -> World {
        let picks: Vec<u128> = self.choices.iter().map(|c| {
            let k = n % c.ways;
            n /= c.ways;
            k
        }).collect();
        self.build(&picks)
    }

    /// A random one.
    pub fn sample(&self, seed: u64) -> World {
        let mut rng = Rng(seed);
        let picks: Vec<u128> = self.choices.iter().map(|c| rng.next() as u128 % c.ways).collect();
        self.build(&picks)
    }

    fn build(&self, picks: &[u128]) -> World {
        let mut near = self.near.clone();
        let mut used = vec![];
        for (c, &pick) in self.choices.iter().zip(picks) {
            let (mut pick, mut left, mut order) = (pick, c.who.clone(), vec![]);
            while !left.is_empty() {
                let n = left.len() as u128;
                order.push(left.remove((pick % n) as usize));
                pick /= n;
            }
            if c.unloader {
                // From the longest unused down; each may equal the one before.
                let mut value = order.len() as u32;
                let mut values = vec![value];
                for i in 1..order.len() {
                    value -= (pick >> (i - 1) & 1) as u32;
                    values.push(value);
                }
                used.push((c.building, values));
            }
            order.extend(self.near[c.building].iter().filter(|n| !c.who.contains(n)));
            near[c.building] = order;
        }
        let mut w = World::with_neighbors(&self.site, &self.options, near).unwrap();
        used.iter().for_each(|(b, u)| w.set_used(*b, u));
        w
    }
}
