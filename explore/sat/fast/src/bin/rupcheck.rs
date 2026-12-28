//! rupcheck CNF PROOF: forward checker for DRAT proofs in text form. Every added clause must
//! follow by unit propagation (RUP) or have the RAT property on its first literal; deletions of
//! unit clauses are ignored, as drat-trim does. Prints VERIFIED if the empty clause is reached.
use std::collections::HashMap;
struct C { cl: Vec<Vec<i32>>, w: Vec<Vec<u32>>, val: Vec<i8>, trail: Vec<i32>, head: usize, idx: HashMap<Vec<i32>, Vec<u32>> }
fn ix(l: i32) -> usize { (l.unsigned_abs() as usize) * 2 + (l < 0) as usize }
impl C {
    fn v(&self, l: i32) -> i8 { let x = self.val[l.unsigned_abs() as usize]; if l < 0 { -x } else { x } }
    fn set(&mut self, l: i32) { self.val[l.unsigned_abs() as usize] = if l > 0 { 1 } else { -1 }; self.trail.push(l); }
    /// Propagates; true on conflict.
    fn prop(&mut self) -> bool {
        while self.head < self.trail.len() {
            let f = -self.trail[self.head]; self.head += 1;
            let mut ws = std::mem::take(&mut self.w[ix(f)]);
            let (mut i, mut conflict) = (0, false);
            while i < ws.len() {
                let c = ws[i] as usize;
                if self.cl[c].is_empty() { ws.swap_remove(i); continue; }
                if self.cl[c][0] == f { self.cl[c].swap(0, 1); }
                let a = self.cl[c][0];
                if self.v(a) == 1 { i += 1; continue; }
                let n = self.cl[c].len();
                if let Some(j) = (2..n).find(|&j| self.v(self.cl[c][j]) != -1) {
                    self.cl[c].swap(1, j);
                    let b = self.cl[c][1];
                    self.w[ix(b)].push(c as u32);
                    ws.swap_remove(i);
                    continue;
                }
                if self.v(a) == -1 { conflict = true; break; }
                self.set(a);
                i += 1;
            }
            self.w[ix(f)] = ws;
            if conflict { return true; }
        }
        false
    }
    fn undo(&mut self, n: usize) { while self.trail.len() > n { let l = self.trail.pop().unwrap(); self.val[l.unsigned_abs() as usize] = 0; } self.head = n; }
    /// Is the negation of `c` refuted by propagation?
    fn rup(&mut self, c: &[i32]) -> bool {
        let n = self.trail.len();
        for &l in c { match self.v(l) { 1 => { self.undo(n); return true; } 0 => self.set(-l), _ => {} } }
        let r = self.prop(); self.undo(n); r
    }
    /// Adds a clause; true when the formula is refuted at the top level.
    fn add(&mut self, mut c: Vec<i32>) -> bool {
        c.sort(); c.dedup();
        let key = c.clone();
        c.sort_by_key(|&l| self.v(l) == -1);
        if c.is_empty() || self.v(c[0]) == -1 { return true; }
        let unit = c.len() == 1 || self.v(c[1]) == -1;
        let first = c[0];
        if c.len() > 1 {
            let id = self.cl.len() as u32;
            self.w[ix(c[0])].push(id); self.w[ix(c[1])].push(id);
            self.idx.entry(key).or_default().push(id);
            self.cl.push(c);
        }
        if unit && self.v(first) == 0 { self.set(first); return self.prop(); }
        false
    }
}
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let cnf = std::fs::read_to_string(&a[1]).unwrap();
    let mut it = cnf.lines().filter(|l| !l.starts_with('c'));
    let nv: usize = it.next().unwrap().split_whitespace().nth(2).unwrap().parse().unwrap();
    let mut s = C { cl: vec![], w: vec![vec![]; 2 * nv + 2], val: vec![0; nv + 1], trail: vec![], head: 0, idx: HashMap::new() };
    let nums = |l: &str| -> Vec<i32> { l.split_whitespace().filter_map(|x| x.parse().ok()).filter(|&x: &i32| x != 0).collect() };
    let mut done = false;
    for l in it { if s.add(nums(l)) { done = true; break; } }
    let (mut steps, mut rat) = (0, 0);
    if !done { for l in std::fs::read_to_string(&a[2]).unwrap().lines() {
        if let Some(d) = l.strip_prefix("d ") {
            let mut c = nums(d); c.sort(); c.dedup();
            if let Some(v) = s.idx.get_mut(&c) { if let Some(&id) = v.last() {
                // keep a clause that is the reason for a top level literal
                let cl = &s.cl[id as usize];
                let reason = cl.iter().filter(|&&x| s.v(x) != -1).count() == 1;
                if !reason { s.idx.get_mut(&c).unwrap().pop(); s.cl[id as usize] = vec![]; }
            } }
            continue;
        }
        let c = nums(l);
        steps += 1;
        if !s.rup(&c) {
            let Some(&p) = c.first() else { println!("NOT VERIFIED: empty clause is not RUP"); std::process::exit(1) };
            for i in 0..s.cl.len() { if s.cl[i].contains(&-p) {
                let mut r = c.clone(); r.extend(s.cl[i].iter().filter(|&&x| x != -p));
                if !r.iter().any(|x| r.contains(&-x)) && !s.rup(&r) { println!("NOT VERIFIED at step {steps}: {l}"); std::process::exit(1); }
            } }
            rat += 1;
        }
        if s.add(c) { done = true; break; }
    } }
    println!("{} ({} steps, {} RAT)", if done { "VERIFIED" } else { "NOT VERIFIED: no empty clause" }, steps, rat);
    std::process::exit(!done as i32);
}
