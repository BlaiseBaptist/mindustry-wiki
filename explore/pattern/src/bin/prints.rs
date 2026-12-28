#[path = "../blocks.rs"]
mod blocks;
#[path = "../print.rs"]
mod print;
use blocks::*;
use print::*;
use std::io::Write;

/// A design file: rows of text, then lines `in coal|sand x y side`, `out x y side`, `to x y x2 y2`.
pub fn load(path: &str) -> Print {
    let s = std::fs::read_to_string(path).unwrap();
    let (mut rows, mut ins, mut br, mut outs) = (vec![], vec![], vec![], vec![]);
    for l in s.lines() {
        let f: Vec<&str> = l.split_whitespace().collect();
        if f.is_empty() || l.starts_with('#') { continue }
        match f[0] {
            "in" => ins.push(Inlet { item: ITEM.iter().position(|i| *i == f[1]).unwrap() as u8, x: f[2].parse().unwrap(), y: f[3].parse().unwrap(), from: SIDE.iter().position(|i| *i == f[4]).unwrap() as u8 }),
            "out" => outs.push(Outlet { x: f[1].parse().unwrap(), y: f[2].parse().unwrap(), side: SIDE.iter().position(|i| *i == f[3]).unwrap() as u8 }),
            "to" => { let v: Vec<i32> = f[1..].iter().map(|x| x.parse().unwrap()).collect(); br.push(((v[0], v[1]), (v[2], v[3]))) }
            _ => rows.push(l.to_string()),
        }
    }
    Print::parse(&rows, &br, ins, outs)
}

fn show(p: &Print) {
    for r in p.rows() { println!("  {r}") }
    println!("  k={} {}x{}={} cost {} power {} ports-ok {}", p.k(), p.w, p.h, p.w * p.h, p.cost(), p.all_power(), p.legal_inlets());
    let (r, c) = (p.rates(), p.caps());
    let mid: Vec<f64> = r.iter().zip(&c).map(|(a, b)| (a * 1.1).min(*b)).collect();
    for (n, q) in [("exact", &r), ("+10%", &mid), ("full", &c)] {
        let mut s = p.sim(q);
        s.run(20000);
        let a = s.sold;
        s.run(72000);
        println!("  {n}: {:.4}/s of {} fault {}", (s.sold - a) as f64 / 1200.0, 1.5 * p.k() as f64, s.fault);
    }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    match a[0].as_str() {
        // show FILE.. ; json OUTDIR FILE..
        "show" => for f in &a[1..] { println!("{f}"); show(&load(f)) },
        "json" => for f in &a[2..] {
            let p = load(f);
            let base = std::path::Path::new(f).file_stem().unwrap().to_str().unwrap();
            for (tag, r) in [("exact", p.rates()), ("full", p.caps())] {
                let t = format!("{base}-{tag}");
                std::fs::File::create(format!("{}/{t}.json", a[1])).unwrap().write_all(p.json(&format!("{t}: {} smelters, {}x{}", p.k(), p.w, p.h), &r).as_bytes()).unwrap();
            }
        },
        _ => {}
    }
}
