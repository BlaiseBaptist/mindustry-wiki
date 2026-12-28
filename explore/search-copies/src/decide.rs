//! Who wins for a request of K smelters, and whether open areas could change it.
//!
//! B(k), the true least area for k running smelters, is only known to lie in L(k)..=A(k). c copies need
//! k >= ceil(K/c) = m(c), so their best total is c * min { B(k) : k >= m(c) }.
use crate::{table::Table, Powers};
use std::cmp::Ordering::*;

#[derive(Clone, Debug, PartialEq)]
pub struct Rival {
    pub copies: usize,
    /// These k can decide it: the rival wins once B(k) <= tiles for one of them.
    pub sizes: Vec<usize>,
    /// Tiles for one print.
    pub tiles: u64,
}

#[derive(Clone, Debug)]
pub struct Verdict {
    pub copies: usize,
    pub k: usize,
    pub area: u64,
    pub cost: u64,
    /// No value of any open area gives another number of copies.
    pub certain: bool,
    /// The score can't be improved either: nothing at all is open for this K.
    pub settled: bool,
    pub rivals: Vec<Rival>,
}

pub struct Decider<'a> {
    table: &'a Table,
    pub powers: Powers,
    /// Index m: the known print with k >= m that has the least area, then cost, then k.
    best: Vec<Option<usize>>,
    exact: bool,
}

impl<'a> Decider<'a> {
    /// `exact`: every smelter must be asked for, c * k = K, instead of c * k >= K.
    pub fn new(table: &'a Table, largest: usize, exact: bool) -> Self {
        let n = table.most();
        let mut best = vec![None; n + 2];
        for k in (1..=n).rev() {
            let key = |k: usize| table.known[k].as_ref().map(|p| (p.area, p.cost, k));
            best[k] = [Some(k).filter(|&k| key(k).is_some()), best[k + 1].filter(|_| !exact)].into_iter().flatten().min_by_key(|&k| key(k));
        }
        Decider { table, powers: Powers::up_to(largest), best, exact }
    }

    fn size(&self, want: usize, c: usize) -> Option<usize> {
        if self.exact && want % c != 0 {
            return None;
        }
        Some(want.div_ceil(c)).filter(|&m| m <= self.table.most())
    }

    fn area(&self, k: usize) -> u64 {
        self.table.known[k].as_ref().unwrap().area
    }

    /// Total tiles of c copies of the best known print.
    pub fn known(&self, want: usize, c: usize) -> Option<(usize, u64)> {
        let k = self.best[self.size(want, c)?]?;
        Some((k, c as u64 * self.area(k)))
    }

    /// The best of the known prints: (copies, k).
    pub fn winner(&self, want: usize) -> Option<(usize, usize)> {
        let mut win: Option<(usize, usize, u64)> = None;
        for c in 1..=want {
            if let Some((best, _, t)) = win {
                // No c copies have fewer than 4K tiles, so once 1.2^(c-1) 4K is no better nothing later is.
                if self.powers.order((c, 4 * want as u64), (best, t)) != Less {
                    break;
                }
            }
            if let Some((k, total)) = self.known(want, c) {
                if win.is_none_or(|(d, _, t)| self.powers.order((c, total), (d, t)) == Less) {
                    win = Some((c, k, total));
                }
            }
        }
        win.map(|(c, k, _)| (c, k))
    }

    pub fn verdict(&self, want: usize) -> Option<Verdict> {
        let (c, k) = self.winner(want)?;
        let p = self.table.known[k].as_ref().unwrap();
        let best = (c, c as u64 * p.area);
        let own = self.size(want, c).unwrap();
        let last = |m: usize| if self.exact { m } else { self.table.most() };
        let low = |k: usize| self.table.low[k].unwrap_or(u64::MAX);
        let mut rivals = vec![];
        for d in 1..=want {
            if d > c && self.powers.order((d, 4 * want as u64), best) != Less {
                break;
            }
            let Some(m) = self.size(want, d) else { continue };
            if d == c {
                continue;
            }
            // More copies than the winner only gain from prints too small for the winner's copies: a
            // print with k >= m(c) would serve the winner as well, with fewer copies.
            let sizes: Vec<usize> = if d < c { (m..=last(m)).collect() } else { (m..=last(m)).filter(|&k| k < own || self.exact).collect() };
            if sizes.is_empty() {
                continue;
            }
            let tiles = self.powers.threshold(best, d) / d as u64;
            let open: Vec<usize> = sizes.iter().copied().filter(|&k| low(k) <= tiles).collect();
            if !open.is_empty() {
                rivals.push(Rival { copies: d, sizes: open, tiles });
            }
        }
        let least = (own..=last(own)).map(low).min().unwrap();
        let certain = rivals.is_empty();
        Some(Verdict { copies: c, k, area: p.area, cost: c as u64 * p.cost, certain, settled: certain && least == p.area, rivals })
    }

    /// The most tiles with which ONE print for K still beats every known deployment of several.
    pub fn single(&self, want: usize) -> Option<u64> {
        let mut most: Option<u64> = None;
        for c in 2..=want {
            if let Some(m) = most {
                if self.powers.order((c, 4 * want as u64), (1, m + 1)) != Less {
                    break;
                }
            }
            if let Some((_, t)) = self.known(want, c) {
                let u = self.powers.threshold((c, t), 1);
                most = Some(most.map_or(u, |m| m.min(u)));
            }
        }
        most
    }

    /// The most tiles with which ONE print for K beats several copies whatever the open areas are, from the
    /// limits L(k) alone.
    pub fn sure(&self, want: usize) -> u64 {
        let mut most: Option<u64> = None;
        for c in 2..=want {
            if let Some(m) = most {
                if self.powers.order((c, 4 * want as u64), (1, m + 1)) != Less {
                    break;
                }
            }
            // A size of K or more would serve as one print.
            let least = (want.div_ceil(c)..want.min(self.table.most() + 1)).filter_map(|k| self.table.low[k]).min();
            if let Some(l) = least {
                let u = self.powers.threshold((c, c as u64 * l), 1);
                most = Some(most.map_or(u, |m| m.min(u)));
            }
        }
        most.unwrap_or(u64::MAX)
    }

    /// Prints of different sizes: the least total area of c known prints with at least K smelters
    /// between them, scored on that total. Entry K holds (copies, total), the best over c.
    pub fn mixed(&self, largest: usize) -> Vec<Option<(usize, u64, Vec<usize>)>> {
        let n = self.table.most().min(largest);
        let mut win: Vec<Option<(usize, u64, Vec<usize>)>> = vec![None; largest + 1];
        // row[j]: least tiles of c prints for j smelters, with the size of the last one.
        let mut row: Vec<Option<u64>> = vec![None; largest + 1];
        row[0] = Some(0);
        let mut back: Vec<Vec<usize>> = vec![];
        for c in 1..=largest {
            let (mut next, mut from) = (vec![None; largest + 1], vec![0; largest + 1]);
            for j in 1..=largest {
                for m in 1..=n.min(j) {
                    let (Some(k), Some(t)) = (self.best[m], row[j - m]) else { continue };
                    let t: u64 = t + self.area(k);
                    if next[j].is_none_or(|u| t < u) {
                        next[j] = Some(t);
                        from[j] = m;
                    }
                }
            }
            back.push(from);
            let mut useful = false;
            for j in 1..=largest {
                let done = win[j].as_ref().is_some_and(|w| self.powers.order((c, 4 * j as u64), (w.0, w.1)) != Less);
                useful |= !done && c <= j;
                let Some(t) = next[j] else { continue };
                if done || win[j].as_ref().is_some_and(|w| self.powers.order((c, t), (w.0, w.1)) != Less) {
                    continue;
                }
                let (mut parts, mut left) = (vec![], j);
                for step in back.iter().rev() {
                    parts.push(self.best[step[left]].unwrap());
                    left -= step[left];
                }
                parts.sort();
                win[j] = Some((c, t, parts));
            }
            if !useful {
                break;
            }
            row = next;
        }
        win
    }
}
