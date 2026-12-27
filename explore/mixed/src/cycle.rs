//! Deciding a machine by finding the repeat of its full state.
use crate::model::*;
use std::collections::HashMap;

#[derive(Clone, Debug)]
pub struct Verdict {
    /// first tick whose state was seen before, and the period
    pub start: u64,
    pub period: u64,
    /// totals over one period of the cycle
    pub silicon: u64,
    pub fed: Vec<u64>,
    pub fault: bool,
    /// first tick with a fault, if any
    pub fault_at: Option<u64>,
    /// silicon delivered up to `start`
    pub before: u64,
}

impl Verdict {
    /// Every one of k smelters crafts once per 40 ticks (Nominal), for ever.
    pub fn full(&self, k: u64) -> bool {
        !self.fault && self.silicon * 40 == k * self.period
    }
}

/// Steps until a state repeats (states are stored by their tick). Gives up
/// after `limit` ticks.
pub fn decide(m: &Machine, s0: &State, limit: u64) -> Option<Verdict> {
    let mut seen: HashMap<State, u64> = HashMap::new();
    let mut s = s0.clone();
    let mut sold: Vec<u64> = vec![0]; // cumulative silicon after t ticks
    let mut fed: Vec<Vec<u64>> = vec![vec![0; m.feeds.len()]];
    let mut fault_at = None;
    seen.insert(s.clone(), 0);
    for t in 1..=limit {
        let r = m.tick(&mut s);
        if s.fault && fault_at.is_none() {
            fault_at = Some(t);
        }
        sold.push(sold.last().unwrap() + r.silicon);
        let mut f = fed.last().unwrap().clone();
        for (a, b) in f.iter_mut().zip(&r.fed) {
            *a += b;
        }
        fed.push(f);
        if s.fault {
            // a fault never clears: nothing is delivered again
            return Some(Verdict { start: t, period: 1, silicon: 0, fed: vec![0; m.feeds.len()], fault: true, fault_at, before: sold[t as usize] });
        }
        if let Some(&t0) = seen.get(&s) {
            let p = t - t0;
            let fd = fed[t as usize].iter().zip(&fed[t0 as usize]).map(|(a, b)| a - b).collect();
            return Some(Verdict {
                start: t0,
                period: p,
                silicon: sold[t as usize] - sold[t0 as usize],
                fed: fd,
                fault: false,
                fault_at,
                before: sold[t0 as usize],
            });
        }
        seen.insert(s.clone(), t);
    }
    None
}
