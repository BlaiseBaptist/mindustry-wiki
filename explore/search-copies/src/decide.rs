//! Who wins for a request of w silicon a second, and whether open areas could change it.
//!
//! B(r), the least area of a print that serves the rate r, is known only within limits. Each of c copies has to serve w/c,
//! so c copies have c B(w/c) tiles in all. Everything here is constant on spans (lo, hi] of w that end where a
//! known print is used up (c times its rate) or a limit begins (c times that rate).
use crate::{table::*, Powers};
use std::cmp::Ordering::*;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Span {
    pub lo: u64,
    pub hi: u64,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Rival {
    pub copies: usize,
    /// It wins once a print for the rate w / copies has at most this many tiles.
    pub tiles: u64,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Verdict {
    pub copies: usize,
    pub print: Known,
    /// No value of any open area gives another number of copies.
    pub certain: bool,
    /// The score can't be improved either: nothing at all is open.
    pub settled: bool,
    pub rivals: Vec<Rival>,
}

pub struct Decider<'a> {
    pub table: &'a Table,
    pub powers: Powers,
    /// No print has fewer tiles.
    floor: u64,
}

impl<'a> Decider<'a> {
    pub fn new(table: &'a Table, copies: usize) -> Self {
        Decider { table, powers: Powers::up_to(copies), floor: table.low[0].area.unwrap() }
    }

    /// The spans that cover the requests up to `upto`, with every number of copies up to `copies`.
    pub fn spans(&self, upto: u64, copies: u64) -> Vec<Span> {
        let ends = self.table.known.iter().flat_map(|p| [p.from, p.rate]).filter(|&r| r > 0).chain(self.table.low.iter().map(|l| l.above).filter(|&r| r > 0));
        let mut cut: Vec<u64> = ends.flat_map(|r| (1..=copies).map(move |c| c * r).take_while(|&r| r < upto)).collect();
        cut.push(upto);
        cut.sort();
        cut.dedup();
        let mut lo = 0;
        cut.into_iter().map(|hi| Span { lo: std::mem::replace(&mut lo, hi), hi }).collect()
    }

    /// The best known print for each of c copies.
    pub fn known(&self, s: Span, c: usize) -> Option<&Known> {
        // The ends of the span aren't inside anyone's range, so its top speaks for all of it.
        let c = c as u64;
        self.table.known.iter().filter(|p| c * p.from <= s.lo && s.hi <= c * p.rate).min_by_key(|p| (p.area, p.cost))
    }

    /// The least area each of c copies can have.
    pub fn least(&self, s: Span, c: usize) -> Option<u64> {
        self.table.least(s.lo / c as u64)
    }

    /// The numbers of copies that could still beat `best`, by the least area any print has.
    fn copies(&self, best: Option<(usize, u64)>, c: usize) -> bool {
        c < self.powers.len() && best.is_none_or(|b| self.powers.order((c, c as u64 * self.floor), b) == Less)
    }

    pub fn winner(&self, s: Span) -> Option<(usize, &Known)> {
        let mut win: Option<(usize, &Known)> = None;
        let mut c = 1;
        while self.copies(win.map(|(d, p)| (d, d as u64 * p.area)), c) {
            if let Some(p) = self.known(s, c) {
                if win.is_none_or(|(d, q)| self.powers.order((c, c as u64 * p.area), (d, d as u64 * q.area)) == Less) {
                    win = Some((c, p));
                }
            }
            c += 1;
        }
        win
    }

    pub fn verdict(&self, s: Span) -> Option<Verdict> {
        let (c, p) = self.winner(s)?;
        let best = (c, c as u64 * p.area);
        let mut rivals = vec![];
        let mut d = 1;
        while d <= c || self.copies(Some(best), d) {
            let tiles = self.powers.threshold(best, d) / d as u64;
            if d != c && self.least(s, d).is_some_and(|l| l <= tiles) {
                rivals.push(Rival { copies: d, tiles });
            }
            d += 1;
        }
        let certain = rivals.is_empty();
        Some(Verdict { copies: c, print: p.clone(), certain, settled: certain && self.least(s, c) == Some(p.area), rivals })
    }

    /// The most tiles with which ONE print still beats several, for sizes given by `area`.
    fn most(&self, area: impl Fn(usize) -> Option<u64>) -> u64 {
        let mut most = u64::MAX;
        let mut c = 2;
        while most == u64::MAX && c < self.powers.len() || most < u64::MAX && self.copies(Some((1, most + 1)), c) {
            if let Some(a) = area(c) {
                most = most.min(self.powers.threshold((c, c as u64 * a), 1));
            }
            c += 1;
        }
        most
    }

    /// Against every known deployment of several.
    pub fn single(&self, s: Span) -> u64 {
        self.most(|c| self.known(s, c).map(|p| p.area))
    }

    /// Whatever the open areas are, from the limits alone.
    pub fn sure(&self, s: Span) -> u64 {
        self.most(|c| self.least(s, c))
    }

    /// Prints of different sizes: the least total area of c known prints whose rates add up to w, scored on that total.
    /// Takes every print to serve lower rates too. `grid` divides every known rate; entry j is for requests in ((j-1) grid, j grid]. (copies, total, the prints' areas)
    pub fn mixed(&self, upto: u64, grid: u64) -> Vec<Option<(usize, u64, Vec<u64>)>> {
        let n = (upto / grid) as usize;
        let mut win: Vec<Option<(usize, u64, Vec<u64>)>> = vec![None; n + 1];
        let mut row: Vec<Option<(u64, Vec<u64>)>> = vec![None; n + 1];
        row[0] = Some((0, vec![]));
        for c in 1..self.powers.len() {
            let mut next: Vec<Option<(u64, Vec<u64>)>> = vec![None; n + 1];
            for (j, to) in next.iter_mut().enumerate() {
                for p in &self.table.known {
                    if let Some((t, v)) = &row[j.saturating_sub((p.rate / grid) as usize)] {
                        if to.as_ref().is_none_or(|b| t + p.area < b.0) {
                            let mut v = v.clone();
                            v.push(p.area);
                            v.sort();
                            *to = Some((t + p.area, v));
                        }
                    }
                }
            }
            let mut useful = false;
            for j in 1..=n {
                useful |= self.copies(win[j].as_ref().map(|w| (w.0, w.1)), c);
                if let Some((t, v)) = &next[j] {
                    if win[j].as_ref().is_none_or(|w| self.powers.order((c, *t), (w.0, w.1)) == Less) {
                        win[j] = Some((c, *t, v.clone()));
                    }
                }
            }
            if !useful {
                break;
            }
            row = next;
        }
        win
    }
}
