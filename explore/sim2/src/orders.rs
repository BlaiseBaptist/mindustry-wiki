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
//! Plastanium conveyors that touch another also choose their role by neighbor order, so all their orders
//! count. One by itself has no role and moves nothing.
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
    /// Buildings that hand liquids round.
    base_pours: Vec<usize>,
}

impl Orders {
    pub fn new(site: &Site, options: &Options) -> Result<Orders, String> {
        let base = World::new(site, &Options { neighbors: Neighbors::Placed, counters: Counters::Zero, ..options.clone() })?;
        let near = base.neighbors().to_vec();
        let mut choices = vec![];
        for (b, all) in near.iter().enumerate() {
            let block = base.block(b);
            let who: Vec<usize> = all.iter().copied().filter(|&n| match block {
                Block::Plastanium => !base.block(n).is_node() && all.iter().any(|&m| base.block(m) == Block::Plastanium),
                _ if base.pours(b) => base.may_drink(n, b),
                crafter!() | Block::Router | Block::Distributor | Block::MassDriver => base.may_take(n, b),
                Block::Bridge | Block::Phase => !base.sends(b) && base.may_take(n, b),
                Block::Unloader => matches!(base.block(n), crafter!() | Block::Plastanium | Block::MassDriver | Block::Container | Block::Vault) || base.may_take(n, b),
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
        Ok(Orders { site: site.clone(), options: options.clone(), choices, base_pours: (0..near.len()).filter(|&b| base.pours(b)).collect(), near })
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
            let (order, values) = self.way(c, pick);
            near[c.building] = order;
            values.into_iter().for_each(|v| used.push((c.building, v)));
        }
        let mut w = World::with_neighbors(&self.site, &self.options, near).unwrap();
        used.iter().for_each(|(b, u)| w.set_used(*b, u));
        w
    }

    /// The neighbors and, for an unloader, the counters of one way.
    fn way(&self, c: &Choice, mut pick: u128) -> (Vec<usize>, Option<Vec<u32>>) {
        let (mut left, mut order) = (c.who.clone(), vec![]);
        while !left.is_empty() {
            let n = left.len() as u128;
            order.push(left.remove((pick % n) as usize));
            pick /= n;
        }
        let values = c.unloader.then(|| {
            // From the longest unused down; each may equal the one before.
            let mut value = order.len() as u32;
            let mut values = vec![value];
            for i in 1..order.len() {
                value -= (pick >> (i - 1) & 1) as u32;
                values.push(value);
            }
            values.resize(self.near[c.building].len(), 0);
            values
        });
        order.extend(self.near[c.building].iter().filter(|n| !c.who.contains(n)));
        (order, values)
    }

    /// All of them, as one part.
    pub fn whole(&self) -> Result<Part, String> {
        if self.choices.iter().any(|c| self.site.places[c.building].block == Block::Plastanium) {
            return Err("plastanium conveyors choose their role by neighbor order: go through the orders one by one".into());
        }
        if self.choices.iter().any(|c| self.base_pours.contains(&c.building)) {
            return Err("liquids go to all neighbors, in an order that matters: go through the orders one by one".into());
        }
        Ok(Part(self.choices.iter().map(|c| (0..c.ways as usize).collect()).collect()))
    }

    /// The first world of a part, which follows all others of it. After any run, `covered` says which went
    /// exactly the same way: same items at the same ticks everywhere.
    pub fn first(&self, part: &Part) -> World {
        let mut w = self.build(&part.0.iter().map(|ways| ways[0] as u128).collect::<Vec<_>>());
        for (c, ways) in self.choices.iter().zip(&part.0) {
            w.follow(c.building, ways[1..].iter().map(|&k| {
                let (order, used) = self.way(c, k as u128);
                (k, order, used)
            }).collect());
        }
        w
    }
    pub fn covered(&self, part: &Part, w: &World) -> Part {
        Part(self.choices.iter().zip(&part.0).map(|(c, ways)| {
            let mut v = w.followed(c.building);
            v.push(ways[0]);
            v.sort();
            v
        }).collect())
    }
}

/// A set of orders: every combination of the listed ways of each choice.
#[derive(Clone, Debug)]
pub struct Part(pub Vec<Vec<usize>>);
impl Part {
    pub fn count(&self) -> u128 {
        self.0.iter().map(|w| w.len() as u128).product()
    }
    /// What is left without `covered`, a part of this one, in separate parts.
    pub fn without(&self, covered: &Part) -> Vec<Part> {
        let mut rest = vec![];
        let mut head = self.clone();
        for i in 0..self.0.len() {
            let other: Vec<usize> = self.0[i].iter().copied().filter(|k| !covered.0[i].contains(k)).collect();
            if !other.is_empty() {
                let mut p = head.clone();
                p.0[i] = other;
                rest.push(p);
            }
            head.0[i] = covered.0[i].clone();
        }
        rest
    }
}
