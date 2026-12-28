//! Solves a formula once more with a DRAT proof and checks the proof with a checker that shares no code with
//! the solver.
use cadical_sys::{CaDiCal, Status};
use dratify::{Checker, Lit};

fn lit(l: i32) -> Lit {
    (2 * (l.unsigned_abs() - 1) + (l < 0) as u32) as Lit
}
pub fn check(path: &str) -> String {
    let text = std::fs::read_to_string(path).unwrap();
    let vars: usize = text.split_whitespace().nth(2).unwrap().parse().unwrap();
    let clauses: Vec<Vec<i32>> = text.lines().skip(1).map(|l| l.split_whitespace().map(|x| x.parse().unwrap()).filter(|&x| x != 0).collect()).collect();
    let out = format!("{path}.drat");
    let mut s = CaDiCal::new();
    s.set("binary", 0);
    assert!(s.trace_proof2(&out));
    for c in &clauses {
        c.iter().for_each(|&l| s.add(l));
        s.add(0);
    }
    let status = s.solve();
    s.close_proof_trace(false);
    drop(s);
    if status != Status::UNSATISFIABLE {
        return "NOT UNSATISFIABLE".into();
    }
    let formula: Vec<Vec<Lit>> = clauses.iter().map(|c| c.iter().map(|&l| lit(l)).collect()).collect();
    let steps: Vec<(bool, Vec<Lit>)> = std::fs::read_to_string(&out).unwrap().lines().map(|l| {
        let (d, l) = match l.strip_prefix("d ") { Some(r) => (true, r), None => (false, l) };
        (d, l.split_whitespace().map(|x| x.parse::<i32>().unwrap()).filter(|&x| x != 0).map(lit).collect())
    }).collect();
    std::fs::remove_file(&out).ok();
    let r = Checker::new(vars as _, &formula, true, true).check(&steps);
    format!("{} clauses, {} proof steps, {}", clauses.len(), steps.len(), if r.ok && r.reached_empty { "proof verified" } else { "PROOF REJECTED" })
}
