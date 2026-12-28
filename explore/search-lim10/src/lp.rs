//! A linear program max theta with integer rows, solved by HiGHS and bounded again exactly.
use highs_sys::*;
use std::os::raw::c_void;

#[derive(Clone)]
pub struct Row { pub terms: Vec<(usize, i64)>, pub rhs: i64, pub eq: bool }

#[derive(Default, Clone)]
pub struct Lp { pub names: Vec<String>, pub ub: Vec<i64>, pub rows: Vec<Row> }

impl Lp {
    pub fn col(&mut self, ub: i64, name: String) -> usize { self.ub.push(ub); self.names.push(name); self.ub.len() - 1 }
    fn row(&mut self, terms: Vec<(usize, i64)>, rhs: i64, eq: bool) {
        let mut t: Vec<(usize, i64)> = vec![];
        let mut s = terms;
        s.sort();
        for (c, a) in s { match t.last_mut() { Some(l) if l.0 == c => l.1 += a, _ => t.push((c, a)) } }
        t.retain(|x| x.1 != 0);
        if t.is_empty() { assert!(rhs == 0 || !eq && rhs >= 0); return; }
        self.rows.push(Row { terms: t, rhs, eq });
    }
    /// sum of terms <= rhs
    pub fn le(&mut self, terms: Vec<(usize, i64)>, rhs: i64) { self.row(terms, rhs, false) }
    pub fn eq(&mut self, terms: Vec<(usize, i64)>, rhs: i64) { self.row(terms, rhs, true) }
}

/// Fixed point for multipliers: units of 2^-40.
pub const ONE: i128 = 1 << 40;

/// An upper bound on column 0 that holds for every x with 0 <= x <= ub and all rows, given any multipliers.
/// In units of 1/ONE. Integers only.
pub fn bound(lp: &Lp, ub: &[i64], y: &[(u32, i64)]) -> i128 {
    let mut d: Vec<i128> = vec![0; ub.len()];
    d[0] = ONE;
    let mut total: i128 = 0;
    for &(r, m) in y {
        let row = &lp.rows[r as usize];
        if m < 0 && !row.eq { continue; }
        total += m as i128 * row.rhs as i128;
        for &(c, a) in &row.terms { d[c] -= m as i128 * a as i128; }
    }
    total + d.iter().zip(ub).filter(|(d, _)| **d > 0).map(|(d, u)| d * *u as i128).sum::<i128>()
}

pub struct Solver { h: *mut c_void, /// HiGHS works in whole items a second: factor for each column and row
    col: Vec<f64>, row: Vec<f64>, pub x: Vec<f64>, dual: Vec<f64>, pub solves: u64, pub stuck: u64, pub steps: u64, pub cut: u64 }
unsafe impl Send for Solver {}

impl Solver {
    pub fn new(lp: &Lp) -> Solver {
        unsafe {
            let h = Highs_create();
            Highs_setBoolOptionValue(h, c"output_flag".as_ptr(), std::env::var("LOG").is_ok_and(|l| l == "2") as HighsInt);
            Highs_setIntOptionValue(h, c"threads".as_ptr(), 1);
            Highs_setStringOptionValue(h, c"presolve".as_ptr(), if std::env::var("PRE").is_ok() { c"on" } else { c"off" }.as_ptr());
            Highs_setStringOptionValue(h, c"solver".as_ptr(), c"simplex".as_ptr());
            if let Ok(o) = std::env::var("OPTS") { for kv in o.split(',') {
                let (k, v) = kv.split_once('=').unwrap();
                let (k, v) = (std::ffi::CString::new(k).unwrap(), v.parse::<f64>().unwrap());
                if Highs_setIntOptionValue(h, k.as_ptr(), v as HighsInt) == -1 { assert!(Highs_setDoubleOptionValue(h, k.as_ptr(), v) != -1); }
            } }
            let (n, m) = (lp.ub.len(), lp.rows.len());
            let mut cost = vec![0.0; n];
            cost[0] = -1.0;
            let on = std::env::var("SCALE").map_or(true, |s| s != "0");
            let col: Vec<f64> = lp.ub.iter().map(|&u| if u > 100 && on { 1000.0 } else { 1.0 }).collect();
            let row: Vec<f64> = lp.rows.iter().map(|r| if on && r.terms.iter().any(|t| lp.ub[t.0] > 100) { 1e-3 } else { 1.0 }).collect();
            let up: Vec<f64> = lp.ub.iter().zip(&col).map(|(&u, c)| u as f64 / c).collect();
            let inf = Highs_getInfinity(h);
            let lo: Vec<f64> = lp.rows.iter().zip(&row).map(|(r, f)| if r.eq { r.rhs as f64 * f } else { -inf }).collect();
            let hi: Vec<f64> = lp.rows.iter().zip(&row).map(|(r, f)| r.rhs as f64 * f).collect();
            let (mut start, mut index, mut value) = (vec![], vec![], vec![]);
            for (r, f) in lp.rows.iter().zip(&row) {
                start.push(index.len() as HighsInt);
                for &(c, a) in &r.terms { index.push(c as HighsInt); value.push(a as f64 * f * col[c]); }
            }
            let s = Highs_passLp(h, n as HighsInt, m as HighsInt, index.len() as HighsInt, 2, 1, 0.0, cost.as_ptr(), vec![0.0; n].as_ptr(), up.as_ptr(),
                lo.as_ptr(), hi.as_ptr(), start.as_ptr(), index.as_ptr(), value.as_ptr());
            assert!(s != -1, "passLp");
            Solver { h, col, row, x: vec![0.0; n], dual: vec![0.0; m], solves: 0, stuck: 0, steps: 0, cut: 0 }
        }
    }
    pub fn set(&mut self, cols: &[usize], ub: &[i64]) {
        let set: Vec<HighsInt> = cols.iter().map(|&c| c as HighsInt).collect();
        let up: Vec<f64> = cols.iter().map(|&c| ub[c] as f64 / self.col[c]).collect();
        if !set.is_empty() { unsafe { Highs_changeColsBoundsBySet(self.h, set.len() as HighsInt, set.as_ptr(), vec![0.0; up.len()].as_ptr(), up.as_ptr()); } }
    }
    /// Adds the last row of lp.
    pub fn add(&mut self, r: &Row) {
        assert!(!r.eq && r.terms.iter().all(|t| self.col[t.0] == 1.0));
        let (i, v): (Vec<HighsInt>, Vec<f64>) = r.terms.iter().map(|t| (t.0 as HighsInt, t.1 as f64)).unzip();
        unsafe { Highs_addRow(self.h, -Highs_getInfinity(self.h), r.rhs as f64, i.len() as HighsInt, i.as_ptr(), v.as_ptr()); }
        self.row.push(1.0);
        self.dual.push(0.0);
    }
    /// Solves with a cap on iterations and tells theta, or None. For choosing a split.
    pub fn probe(&mut self, iterations: i32) -> Option<f64> {
        unsafe {
            Highs_setIntOptionValue(self.h, c"simplex_iteration_limit".as_ptr(), iterations);
            Highs_run(self.h);
            Highs_setIntOptionValue(self.h, c"simplex_iteration_limit".as_ptr(), 3000);
            let s = Highs_getModelStatus(self.h);
            // stopped early, the dual simplex has a bound from above
            if s != 7 && s != 14 { return None; }
            Some(-Highs_getObjectiveValue(self.h))
        }
    }
    pub fn basis(&self) -> (Vec<HighsInt>, Vec<HighsInt>) {
        let (mut c, mut r) = (vec![0; self.x.len()], vec![0; self.dual.len()]);
        unsafe { Highs_getBasis(self.h, c.as_mut_ptr(), r.as_mut_ptr()); }
        (c, r)
    }
    pub fn restore(&mut self, b: &(Vec<HighsInt>, Vec<HighsInt>)) {
        // rows added since then are basic
        let mut r = b.1.clone();
        r.resize(self.dual.len(), 1);
        unsafe { Highs_setBasis(self.h, b.0.as_ptr(), r.as_ptr()); }
    }
    /// The multipliers of a solution, and whether it is optimal. HiGHS sometimes goes round in circles, so it gets a
    /// limited number of steps and then a fresh start. Any multipliers give a true bound.
    pub fn solve(&mut self) -> (Vec<(u32, i64)>, bool) {
        let mut good = false;
        unsafe {
            self.solves += 1;
            for (limit, strategy, scale) in [(3000, 1, 2), (10000, 1, 2), (10000, 4, 4), (20000, 1, 0)] {
                Highs_setIntOptionValue(self.h, c"simplex_iteration_limit".as_ptr(), limit);
                Highs_setIntOptionValue(self.h, c"simplex_strategy".as_ptr(), strategy);
                Highs_setIntOptionValue(self.h, c"simplex_scale_strategy".as_ptr(), scale);
                Highs_run(self.h);
                let mut it = 0;
                Highs_getIntInfoValue(self.h, c"simplex_iteration_count".as_ptr(), &mut it);
                self.steps += it as u64;
                if std::env::var("LOG").is_ok() { eprintln!("steps {it} status {} objective {}", Highs_getModelStatus(self.h), Highs_getObjectiveValue(self.h)); }
                let status = Highs_getModelStatus(self.h);
                good = status == 7;
                // stopped as soon as theta was known to stay below 1: the multipliers are good enough
                if status == 11 { good = true; self.cut += 1; }
                if good { break; }
                self.stuck += 1;
                Highs_clearSolver(self.h);
            }
            Highs_getSolution(self.h, self.x.as_mut_ptr(), std::ptr::null_mut(), std::ptr::null_mut(), self.dual.as_mut_ptr());
            for (x, c) in self.x.iter_mut().zip(&self.col) { *x *= c; }
            for (y, r) in self.dual.iter_mut().zip(&self.row) { *y *= r; }
            for (o, v) in [(c"simplex_iteration_limit", 3000), (c"simplex_strategy", 1), (c"simplex_scale_strategy", 2)] { Highs_setIntOptionValue(self.h, o.as_ptr(), v); }
        }
        let y = self.dual.iter().enumerate().filter(|v| v.1.is_finite() && v.1.abs() < 1e3).map(|(r, v)| (r as u32, (-v * ONE as f64).round() as i64)).filter(|v| v.1 != 0).collect();
        (y, good)
    }
}
impl Drop for Solver { fn drop(&mut self) { unsafe { Highs_destroy(self.h) } } }
