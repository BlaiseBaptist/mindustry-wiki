mod cell;
mod forever;
mod game;
mod side;
mod model;
mod strip;
mod density;
mod brute;
mod table;

use model::*;
use std::collections::HashMap;

fn usage() -> ! {
    eprintln!(
        "usage:\n  window exact <w> <maxlen> [--noleak]    min length per smelter count, with a witness\n  \
         window density <w> [--noleak] [--cert FILE]  asymptotic area per smelter (min mean cycle)\n  \
         window check <FILE>                       recheck a density certificate"
    );
    std::process::exit(2)
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a.get(1).map_or(false, |s| s == "periodic") {
        // window periodic <seconds> [seed]
        side::hunt_periodic(a[2].parse().unwrap(), a.get(3).map_or(1, |v| v.parse().unwrap()));
        return;
    }
    if a.len() < 3 {
        usage()
    }
    let noleak = a.iter().any(|s| s == "--noleak");
    match a[1].as_str() {
        "exact" => {
            let w: usize = a[2].parse().unwrap();
            let maxlen: usize = a[3].parse().unwrap();
            exact(Opts { w, noleak }, maxlen);
        }
        "density" => {
            let w: usize = a[2].parse().unwrap();
            let cert = a.iter().position(|s| s == "--cert").map(|i| a[i + 1].clone());
            density::density(Opts { w, noleak }, cert);
        }
        "strip" => {
            let power = !a.iter().any(|s| s == "--nopower");
            strip::run(cell::Opt { noback: a.iter().any(|s| s == "--noback"), w: a[2].parse().unwrap(), noleak, power, flip: !a.iter().any(|s| s == "--draw") });
        }
        "lengths" => {
            let power = !a.iter().any(|s| s == "--nopower");
            strip::lengths(cell::Opt { noback: a.iter().any(|s| s == "--noback"), w: a[2].parse().unwrap(), noleak, power, flip: true }, a[3].parse().unwrap());
        }
        // window side <file> [ticks]: layouts separated by blank lines
        "side" => {
            let t = std::fs::read_to_string(&a[2]).unwrap();
            let ticks = a.get(3).map_or(20000, |v| v.parse().unwrap());
            for (i, b) in t.split("\n\n").enumerate() {
                let rows: Vec<String> = b.lines().filter(|r| !r.is_empty() && !r.starts_with("//")).map(|r| r.to_string()).collect();
                if !rows.is_empty() {
                    side::study(&format!("layout {}", i + 1), &rows, ticks);
                }
            }
        }
        // window hunt <file> <seconds>: random belts, items and rates
        "hunt" => {
            let t = std::fs::read_to_string(&a[2]).unwrap();
            let secs: f64 = a[3].parse().unwrap();
            for b in t.split("\n\n") {
                let rows: Vec<String> = b.lines().filter(|r| !r.is_empty() && !r.starts_with("//")).map(|r| r.to_string()).collect();
                if !rows.is_empty() {
                    println!("== {}", rows.join(" / "));
                    side::search(&rows, side::Outside::Burst, secs, 1);
                    side::search(&rows, side::Outside::Belt, secs, 2);
                }
            }
        }
        "check" => density::check(&a[2]),
        "table" => table::table(&a[2], a.get(3).map_or(40, |v| v.parse().unwrap())),
        "compare" => {
            // window compare <w> <len> <maxfree> [--noleak]
            let w: usize = a[2].parse().unwrap();
            let len: usize = a[3].parse().unwrap();
            let maxfree: usize = a[4].parse().unwrap();
            let o = Opts { w, noleak };
            let dp = dp_mask(o, len);
            let (bf, skipped) = brute::feasible(o, len, maxfree);
            println!(
                "w={} len={} noleak={} dp={:b} brute={:b} skipped={:b} {}",
                w, len, noleak, dp, bf, skipped,
                if dp & !skipped == bf & !skipped { "AGREE" } else { "DIFFER" }
            );
        }
        _ => usage(),
    }
}

/// Nodes needed for k smelters: each node touches at most 4 smelters and has
/// at most 10 links, one of which (on some node) is the grid's: k <= 14m - 1.
pub fn nodes_needed(k: usize) -> usize {
    (k + 1 + 13) / 14
}

const KMAX: usize = 64;
const ECAP: i8 = 15;
type Best = [i8; KMAX]; // best[k] = most empty cells with k smelters, -1 = none

fn empties(c: &[Cell]) -> i8 {
    c.iter().filter(|x| matches!(x, Cell::Emp)).count() as i8
}

fn merge(dst: &mut Best, src: &Best, dk: u32, de: i8) {
    for k in 0..KMAX {
        if src[k] >= 0 && k + (dk as usize) < KMAX {
            let v = (src[k] + de).min(ECAP);
            let t = &mut dst[k + dk as usize];
            if v > *t {
                *t = v;
            }
        }
    }
}

/// Smelter counts achievable at exactly this length (bitmask), by the DP.
fn dp_mask(o: Opts, len: usize) -> u64 {
    let mut cur: HashMap<State, Best> = HashMap::new();
    let mut b0 = [-1i8; KMAX];
    b0[0] = 0;
    cur.insert(State::start(o.w), b0);
    for l in 1..=len {
        let mut next: HashMap<State, Best> = HashMap::new();
        for (st, b) in cur.iter() {
            step(&o, st, l == 1, l == len, &mut |c, s, dk| {
                let e = next.entry(s).or_insert([-1i8; KMAX]);
                merge(e, b, dk, empties(c));
            });
        }
        cur = next;
    }
    let mut m = 0u64;
    for b in cur.values() {
        for k in 1..KMAX {
            if b[k] >= nodes_needed(k) as i8 {
                m |= 1 << k;
            }
        }
    }
    m
}

/// Exact minimum strip length for each smelter count k, by layers. A layout
/// counts only if it has at least nodes_needed(k) empty cells for nodes.
fn exact(o: Opts, maxlen: usize) {
    let w = o.w;
    println!("# exact w={} maxlen={} noleak={}", w, maxlen, o.noleak);
    let mut layers: Vec<HashMap<State, Best>> = vec![];
    let mut l0 = HashMap::new();
    let mut b0 = [-1i8; KMAX];
    b0[0] = 0;
    l0.insert(State::start(w), b0);
    layers.push(l0);
    let mut found: Vec<bool> = vec![false; KMAX];
    for len in 1..=maxlen {
        let prev = &layers[len - 1];
        let first = len == 1;
        let mut fin = [-1i8; KMAX];
        for (st, b) in prev.iter() {
            step(&o, st, first, true, &mut |c, _s, dk| merge(&mut fin, b, dk, empties(c)));
        }
        for k in 1..KMAX {
            if fin[k] >= nodes_needed(k) as i8 && !found[k] {
                found[k] = true;
                let cols = witness(&o, &layers, len, k);
                println!(
                    "w={} k={} min_len={} area={} area/k={:.3}\n{}",
                    w,
                    k,
                    len,
                    w * len,
                    (w * len) as f64 / k as f64,
                    render(&cols, w)
                );
            }
        }
        let mut next: HashMap<State, Best> = HashMap::new();
        for (st, b) in prev.iter() {
            step(&o, st, first, false, &mut |c, s, dk| {
                let e = next.entry(s).or_insert([-1i8; KMAX]);
                merge(e, b, dk, empties(c));
            });
        }
        eprintln!("len {} states {}", len, next.len());
        layers.push(next);
    }
}

/// Rebuild one layout of length len with k smelters and enough empty cells.
fn witness(o: &Opts, layers: &[HashMap<State, Best>], len: usize, k: usize) -> Vec<Vec<Cell>> {
    let mut cols: Vec<Vec<Cell>> = vec![];
    let mut need_k = k;
    let mut need_e = nodes_needed(k) as i8;
    let mut cur: Option<State> = None;
    for l in (1..=len).rev() {
        let prev = &layers[l - 1];
        let last = l == len;
        let mut hit: Option<(State, Vec<Cell>, u32, i8)> = None;
        for (st, b) in prev.iter() {
            if hit.is_some() {
                break;
            }
            step(o, st, l == 1, last, &mut |c, s, dk| {
                let de = empties(c);
                let dk = dk as usize;
                if hit.is_none()
                    && (last || Some(&s) == cur.as_ref())
                    && dk <= need_k
                    && b[need_k - dk] >= 0
                    && (b[need_k - dk] + de).min(ECAP) >= need_e
                {
                    hit = Some((st.clone(), c.to_vec(), dk as u32, de));
                }
            });
        }
        let (st, c, dk, de) = hit.unwrap();
        cols.push(c);
        need_k -= dk as usize;
        need_e = (need_e - de).max(0);
        cur = Some(st);
    }
    cols.reverse();
    cols
}
