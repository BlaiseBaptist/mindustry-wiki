//! Asymptotic area per smelter for strips of width w, with a potential
//! certificate (see README.md for the format).

use crate::model::*;
use std::collections::{HashMap, HashSet};
use std::io::{BufRead, Write};

pub struct Graph {
    pub o: Opts,
    pub states: Vec<State>,
    pub index: HashMap<State, usize>,
    /// middle-column edges: (target, dk, empty cells)
    pub edges: Vec<Vec<(u32, u8, u8)>>,
    /// first-column edges from the start state
    pub first: Vec<(u32, u8, u8)>,
    /// best last column from each state: list of (dk, empties)
    pub fin: Vec<Vec<(u8, u8)>>,
    pub live: Vec<bool>,
}

fn empties(c: &[Cell]) -> u8 {
    c.iter().filter(|x| matches!(x, Cell::Emp)).count() as u8
}

pub fn build(o: Opts) -> Graph {
    let mut g = Graph {
        o,
        states: vec![],
        index: HashMap::new(),
        edges: vec![],
        first: vec![],
        fin: vec![],
        live: vec![],
    };
    let start = State::start(o.w);
    let mut firsts: HashSet<(State, u8, u8)> = HashSet::new();
    step(&o, &start, true, false, &mut |c, s, dk| {
        firsts.insert((s, dk as u8, empties(c)));
    });
    let mut queue: Vec<usize> = vec![];
    let mut intern = |g: &mut Graph, s: State, queue: &mut Vec<usize>| -> usize {
        if let Some(&i) = g.index.get(&s) {
            return i;
        }
        let i = g.states.len();
        g.states.push(s.clone());
        g.index.insert(s, i);
        g.edges.push(vec![]);
        g.fin.push(vec![]);
        queue.push(i);
        i
    };
    let mut fl: Vec<(u32, u8, u8)> = vec![];
    for (s, dk, de) in firsts {
        let i = intern(&mut g, s, &mut queue);
        fl.push((i as u32, dk, de));
    }
    fl.sort();
    g.first = fl;
    while let Some(i) = queue.pop() {
        let st = g.states[i].clone();
        let mut es: HashSet<(State, u8, u8)> = HashSet::new();
        step(&o, &st, false, false, &mut |c, s, dk| {
            es.insert((s, dk as u8, empties(c)));
        });
        let mut v = vec![];
        for (s, dk, de) in es {
            let j = intern(&mut g, s, &mut queue);
            v.push((j as u32, dk, de));
        }
        v.sort();
        g.edges[i] = v;
        let mut fs: HashSet<(u8, u8)> = HashSet::new();
        step(&o, &st, false, true, &mut |c, _s, dk| {
            fs.insert((dk as u8, empties(c)));
        });
        let mut fv: Vec<_> = fs.into_iter().collect();
        fv.sort();
        g.fin[i] = fv;
    }
    // live = can reach a last column
    let n = g.states.len();
    let mut rev: Vec<Vec<u32>> = vec![vec![]; n];
    for i in 0..n {
        for &(j, _, _) in &g.edges[i] {
            rev[j as usize].push(i as u32);
        }
    }
    let mut live = vec![false; n];
    let mut st: Vec<usize> = (0..n).filter(|&i| !g.fin[i].is_empty()).collect();
    for &i in &st {
        live[i] = true;
    }
    while let Some(i) = st.pop() {
        for &p in &rev[i] {
            if !live[p as usize] {
                live[p as usize] = true;
                st.push(p as usize);
            }
        }
    }
    g.live = live;
    g
}

/// Integer costs: c = m*w - lam*de - rho*dk. Returns shortest-path
/// potentials over live states if there is no negative cycle.
fn potentials(g: &Graph, m: i64, lam: i64, rho: i64) -> Option<Vec<i64>> {
    let n = g.states.len();
    let w = g.o.w as i64;
    let mut d = vec![0i64; n];
    let mut par = vec![usize::MAX; n];
    let mut inq = vec![true; n];
    let mut q: std::collections::VecDeque<usize> = (0..n).filter(|&i| g.live[i]).collect();
    let mut work = 0usize;
    let mut mark = vec![0u32; n];
    let mut epoch = 0u32;
    while let Some(i) = q.pop_front() {
        inq[i] = false;
        for &(j, dk, de) in &g.edges[i] {
            let j = j as usize;
            if !g.live[j] {
                continue;
            }
            let c = m * w - lam * de as i64 - rho * dk as i64;
            if d[i] + c < d[j] {
                d[j] = d[i] + c;
                par[j] = i;
                if !inq[j] {
                    inq[j] = true;
                    q.push_back(j);
                }
            }
        }
        work += 1;
        if work % n == 0 {
            // a cycle in the parent graph is a negative cycle
            for s in 0..n {
                if mark[s] != 0 {
                    continue;
                }
                epoch += 1;
                let mut x = s;
                while x != usize::MAX && mark[x] == 0 {
                    mark[x] = epoch;
                    x = par[x];
                }
                if x != usize::MAX && mark[x] == epoch {
                    return None;
                }
            }
            for v in mark.iter_mut() {
                *v = 0;
            }
        }
    }
    Some(d)
}

fn gcd(a: i64, b: i64) -> i64 {
    if b == 0 {
        a.abs()
    } else {
        gcd(b, a % b)
    }
}

pub fn density(o: Opts, cert: Option<String>) {
    let g = build(o);
    let nlive = g.live.iter().filter(|&&x| x).count();
    let nedge: usize = g.edges.iter().map(|e| e.len()).sum();
    eprintln!("w={} states={} live={} edges={}", o.w, g.states.len(), nlive, nedge);
    // try lam in {0, 1/4, ..., 1} (as a/4), and the largest rho = p/q, q <= 12
    let mut best: Option<(f64, i64, i64, i64, Vec<i64>)> = None;
    let amax: i64 = std::env::var("WINDOW_LAM_MAX").ok().map_or(4, |v| v.parse().unwrap());
    let qmax: i64 = std::env::var("WINDOW_Q_MAX").ok().map_or(6, |v| v.parse().unwrap());
    for a in 0..=amax {
        for q in 1..=qmax {
            // per-q, binary search the largest p with no negative cycle
            let m = 4 * q;
            let lam = a * q;
            let (mut lo, mut hi) = (0i64, 4 * q * 20 * o.w as i64);
            // p is in units of 1/(4q) per smelter
            while lo < hi {
                let mid = (lo + hi + 1) / 2;
                if potentials(&g, m, lam, mid).is_some() {
                    lo = mid;
                } else {
                    hi = mid - 1;
                }
            }
            let val = (lo as f64 + lam as f64 / 14.0) / m as f64;
            if best.as_ref().map_or(true, |b| val > b.0 + 1e-12) {
                let pot = potentials(&g, m, lam, lo).unwrap();
                best = Some((val, m, lam, lo, pot));
            }
        }
    }
    let (val, m, lam, rho, pot) = best.unwrap();
    let gg = gcd(gcd(m, lam), rho);
    eprintln!(
        "w={} density >= {:.5}  (m={} lam={} rho={}; per smelter (rho + lam/14)/m)",
        o.w,
        val,
        m / gg,
        lam / gg,
        rho / gg
    );
    // additive constant: alpha + beta
    let w = o.w as i64;
    let cst = |dk: u8, de: u8| m * w - lam * de as i64 - rho * dk as i64;
    let alpha = g
        .first
        .iter()
        .filter(|e| g.live[e.0 as usize])
        .map(|&(j, dk, de)| cst(dk, de) - pot[j as usize])
        .min()
        .unwrap();
    let beta = (0..g.states.len())
        .filter(|&i| g.live[i])
        .flat_map(|i| g.fin[i].iter().map(move |&(dk, de)| (i, dk, de)))
        .map(|(i, dk, de)| pot[i] + cst(dk, de))
        .min()
        .unwrap();
    println!(
        "w={} noleak={} density_per_smelter>={:.5} = ({} + {}/14)/{}  const={}  [m*area >= (rho+lam/14)*k + lam/14 + const]",
        o.w, o.noleak, val, rho, lam, m, alpha + beta
    );
    if let Some(f) = cert {
        write_cert(&g, &f, m, lam, rho, &pot);
    }
}

fn enc(s: &State) -> String {
    let mut out = String::new();
    for t in &s.toks {
        let x = match *t {
            Tok::E => "e".to_string(),
            Tok::Blk => "b".to_string(),
            Tok::SL(g, top) => format!("{}{}", if top { "L" } else { "l" }, g),
            Tok::SR(g) => format!("R{}", g),
            Tok::EO(g) => format!("O{}", g),
            Tok::XO(g) => format!("o{}", g),
            Tok::EF(g) => format!("F{}", g),
            Tok::XF(g, req) => format!("{}{}", if req { "Q" } else { "f" }, g),
        };
        out.push_str(&x);
        out.push(',');
    }
    out.push('|');
    for c in &s.comps {
        let x = match *c {
            Comp::Sm { d, on } => format!("s{}{}", d, if on { "o" } else { "-" }),
            Comp::FOpen(c) => format!("p{}", c),
            Comp::OOpen => "q".to_string(),
            Comp::ORes => "r".to_string(),
        };
        out.push_str(&x);
        out.push(',');
    }
    out
}

fn dec(s: &str) -> State {
    let (a, b) = s.split_once('|').unwrap();
    let num = |x: &str| -> u8 { x.parse().unwrap() };
    let toks = a
        .split(',')
        .filter(|x| !x.is_empty())
        .map(|x| {
            let (h, t) = x.split_at(1);
            match h {
                "e" => Tok::E,
                "b" => Tok::Blk,
                "L" => Tok::SL(num(t), true),
                "l" => Tok::SL(num(t), false),
                "R" => Tok::SR(num(t)),
                "O" => Tok::EO(num(t)),
                "o" => Tok::XO(num(t)),
                "F" => Tok::EF(num(t)),
                "Q" => Tok::XF(num(t), true),
                "f" => Tok::XF(num(t), false),
                _ => panic!("bad token {}", x),
            }
        })
        .collect();
    let comps = b
        .split(',')
        .filter(|x| !x.is_empty())
        .map(|x| {
            let (h, t) = x.split_at(1);
            match h {
                "s" => Comp::Sm { d: t[..1].parse().unwrap(), on: &t[1..] == "o" },
                "p" => Comp::FOpen(num(t)),
                "q" => Comp::OOpen,
                "r" => Comp::ORes,
                _ => panic!("bad comp {}", x),
            }
        })
        .collect();
    State { toks, comps }
}

fn write_cert(g: &Graph, f: &str, m: i64, lam: i64, rho: i64, pot: &[i64]) {
    let mut out = std::io::BufWriter::new(std::fs::File::create(f).unwrap());
    writeln!(out, "window-certificate v1").unwrap();
    writeln!(out, "w {} noleak {} m {} lam {} rho {}", g.o.w, g.o.noleak as u8, m, lam, rho).unwrap();
    writeln!(out, "states {}", g.states.len()).unwrap();
    for (i, s) in g.states.iter().enumerate() {
        if g.live[i] {
            writeln!(out, "{} {}", pot[i], enc(s)).unwrap();
        } else {
            writeln!(out, "dead {}", enc(s)).unwrap();
        }
    }
    eprintln!("wrote {}", f);
}

/// Recheck a certificate from scratch: closure, deadness, and every edge.
pub fn check(f: &str) {
    let file = std::io::BufReader::new(std::fs::File::open(f).unwrap());
    let mut lines = file.lines().map(|l| l.unwrap());
    assert_eq!(lines.next().unwrap(), "window-certificate v1");
    let h: Vec<String> = lines.next().unwrap().split_whitespace().map(|s| s.to_string()).collect();
    let w: usize = h[1].parse().unwrap();
    let noleak = h[3] == "1";
    let m: i64 = h[5].parse().unwrap();
    let lam: i64 = h[7].parse().unwrap();
    let rho: i64 = h[9].parse().unwrap();
    assert!(m > 0 && lam >= 0 && lam <= m, "need 0 <= lam <= m");
    let o = Opts { w, noleak };
    let n: usize = lines.next().unwrap()[7..].parse().unwrap();
    let mut pot: HashMap<State, Option<i64>> = HashMap::new();
    let mut order = vec![];
    for _ in 0..n {
        let l = lines.next().unwrap();
        let (p, s) = l.split_once(' ').unwrap();
        let st = dec(s);
        assert_eq!(enc(&st), s, "non-canonical encoding");
        let v = if p == "dead" { None } else { Some(p.parse::<i64>().unwrap()) };
        order.push(st.clone());
        pot.insert(st, v);
    }
    let wi = w as i64;
    let cst = |dk: u32, de: u8| m * wi - lam * de as i64 - rho * dk as i64;
    let mut ok = true;
    let mut alpha = i64::MAX;
    step(&o, &State::start(w), true, false, &mut |c, s, dk| match pot.get(&s) {
        None => {
            ok = false;
        }
        Some(None) => {}
        Some(Some(p)) => alpha = alpha.min(cst(dk, empties(c)) - p),
    });
    let mut beta = i64::MAX;
    let mut nedges = 0usize;
    for st in &order {
        let ps = pot[st];
        step(&o, st, false, false, &mut |c, t, dk| {
            nedges += 1;
            match (ps, pot.get(&t)) {
                (_, None) => ok = false,
                (None, Some(Some(_))) => ok = false, // dead must stay dead
                (Some(a), Some(Some(b))) => {
                    if cst(dk, empties(c)) < b - a {
                        ok = false
                    }
                }
                _ => {}
            }
        });
        step(&o, st, false, true, &mut |c, _t, dk| match ps {
            None => ok = false, // a dead state cannot finish
            Some(a) => beta = beta.min(a + cst(dk, empties(c))),
        });
        if !ok {
            println!("CERTIFICATE FAILS at state {}", enc(st));
            std::process::exit(1);
        }
    }
    // a print of length 1 has no smelter; lengths >= 2 use first + middle* + last
    println!("BOUND w={} noleak={} m={} rho={} lam={} const={}", w, noleak as u8, m, rho, lam, alpha + beta);
    println!(
        "CERTIFICATE OK: w={} noleak={} states={} edges={}\n  every strip of width {} with k>=1 smelters: {}*area >= ({} + {}/14)*k + {}/14 + ({})\n  density per smelter >= {:.5}",
        w,
        noleak,
        n,
        nedges,
        w,
        m,
        rho,
        lam,
        lam,
        alpha + beta,
        (rho as f64 + lam as f64 / 14.0) / m as f64
    );
}
