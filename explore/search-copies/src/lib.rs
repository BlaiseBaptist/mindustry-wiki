//! Exact comparison of deployments. c equal prints of a tiles score
//! c * a * 1.2^(c-1); fewer copies win a tie, then the lower total cost. No floating point.
pub mod limit;
pub mod table;
pub mod decide;

use std::cmp::Ordering;

/// A natural number, 32 bits a word, lowest first, no zero words on top.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Big(Vec<u32>);

impl Big {
    pub fn new(n: u64) -> Big {
        let mut b = Big(vec![n as u32, (n >> 32) as u32]);
        b.trim();
        b
    }
    fn trim(&mut self) {
        while self.0.last() == Some(&0) {
            self.0.pop();
        }
    }
    pub fn times(&self, m: u64) -> Big {
        let mut out = Vec::with_capacity(self.0.len() + 2);
        let mut carry: u128 = 0;
        for &w in &self.0 {
            carry += w as u128 * m as u128;
            out.push(carry as u32);
            carry >>= 32;
        }
        while carry > 0 {
            out.push(carry as u32);
            carry >>= 32;
        }
        let mut b = Big(out);
        b.trim();
        b
    }
    /// Quotient and remainder.
    pub fn over(&self, d: u32) -> (Big, u32) {
        let (mut out, mut rest) = (vec![0; self.0.len()], 0u64);
        for i in (0..self.0.len()).rev() {
            let n = rest << 32 | self.0[i] as u64;
            out[i] = (n / d as u64) as u32;
            rest = n % d as u64;
        }
        let mut b = Big(out);
        b.trim();
        (b, rest as u32)
    }
    pub fn order(&self, other: &Big) -> Ordering {
        self.0.len().cmp(&other.0.len()).then_with(|| self.0.iter().rev().cmp(other.0.iter().rev()))
    }
    pub fn text(&self) -> String {
        let (mut parts, mut b) = (vec![], self.clone());
        while !b.0.is_empty() {
            let (q, r) = b.over(1_000_000_000);
            parts.push(r);
            b = q;
        }
        let Some(top) = parts.pop() else { return "0".into() };
        parts.iter().rev().fold(top.to_string(), |s, p| s + &format!("{p:09}"))
    }
}

/// The powers of 5 and 6 as far as needed.
pub struct Powers {
    five: Vec<Big>,
    six: Vec<Big>,
}

impl Powers {
    pub fn up_to(n: usize) -> Powers {
        let row = |b: u64| {
            let mut v = vec![Big::new(1)];
            for i in 0..n {
                v.push(v[i].times(b));
            }
            v
        };
        Powers { five: row(5), six: row(6) }
    }

    /// Copies from 0 to len() - 1 can be compared.
    #[allow(clippy::len_without_is_empty)]
    pub fn len(&self) -> usize {
        self.five.len()
    }

    /// Compares tiles * 1.2^(copies-1) for two deployments, `tiles` being the TOTAL of all copies.
    pub fn order(&self, (c, t): (usize, u64), (d, u): (usize, u64)) -> Ordering {
        // With d = c + n: t * 5^n against u * 6^n.
        if d >= c {
            self.five[d - c].times(t).order(&self.six[d - c].times(u))
        } else {
            self.six[c - d].times(t).order(&self.five[c - d].times(u))
        }
    }

    /// The most total tiles with which d copies still beat (c, t), ties going to fewer copies.
    pub fn threshold(&self, best: (usize, u64), d: usize) -> u64 {
        let wins = |u: u64| match self.order((d, u), best) {
            Ordering::Less => true,
            Ordering::Equal => d < best.0,
            Ordering::Greater => false,
        };
        let (mut low, mut high) = (0u64, 1u64); // wins(low) for d copies of nothing
        while high < 1 << 40 && wins(high) {
            low = high;
            high *= 2;
        }
        while high - low > 1 {
            let mid = (low + high) / 2;
            if wins(mid) { low = mid } else { high = mid }
        }
        low
    }

    /// tiles * 1.2^(copies-1): exact when it has at most 4 decimals, else cut after 4 with "..".
    pub fn show(&self, (c, t): (usize, u64)) -> String {
        let mut n = self.six[c - 1].times(t).times(10_000);
        let mut exact = true;
        for _ in 1..c {
            let (q, r) = n.over(5);
            exact &= r == 0;
            n = q; // floor of a floor is the floor of the whole quotient
        }
        let s = format!("{:0>5}", n.text());
        let (whole, part) = s.split_at(s.len() - 4);
        if exact {
            let part = part.trim_end_matches('0');
            if part.is_empty() { whole.into() } else { format!("{whole}.{part}") }
        } else {
            format!("{whole}.{part}..")
        }
    }
}
