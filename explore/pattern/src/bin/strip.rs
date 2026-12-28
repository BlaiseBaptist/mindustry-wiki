//! strip K [text|json]: the best known print for K smelters. Small K are single designs from
//! `found/`; larger K put copies of the 20-smelter module side by side and a rest module last.
#[path = "../blocks.rs"]
mod blocks;
#[path = "../print.rs"]
mod print;
use blocks::*;
use print::*;
use std::path::{Path, PathBuf};

#[derive(Clone, Default)]
pub struct Piece { rows: Vec<Vec<char>>, ins: Vec<Inlet>, outs: Vec<Outlet>, to: Vec<[i32; 4]> }

pub fn read(path: &Path) -> Piece {
    let mut p = Piece::default();
    let side = |s: &str| SIDE.iter().position(|q| *q == s).unwrap() as u8;
    for l in std::fs::read_to_string(path).unwrap().lines() {
        let f: Vec<&str> = l.split_whitespace().collect();
        let n = |i: usize| f[i].parse::<i32>().unwrap();
        match f.first() {
            None => {}
            _ if l.starts_with('#') => {}
            Some(&"in") => p.ins.push(Inlet { item: (f[1] == "coal") as u8, x: n(2), y: n(3), from: side(f[4]) }),
            Some(&"out") => p.outs.push(Outlet { x: n(1), y: n(2), side: side(f[3]) }),
            Some(&"to") => p.to.push([n(1), n(2), n(3), n(4)]),
            _ => p.rows.push(l.chars().collect()),
        }
    }
    p
}

/// Puts `b` right of `a`. Inlets keep their order, so the last ones get what is left over.
pub fn beside(a: &Piece, b: &Piece) -> Piece {
    if a.rows.is_empty() { return b.clone() }
    assert_eq!(a.rows.len(), b.rows.len());
    let w = a.rows[0].len() as i32;
    let mut p = a.clone();
    for (r, q) in p.rows.iter_mut().zip(&b.rows) { r.extend(q) }
    p.ins.extend(b.ins.iter().map(|i| Inlet { x: i.x + w, ..i.clone() }));
    p.outs.extend(b.outs.iter().map(|o| Outlet { x: o.x + w, ..o.clone() }));
    p.to.extend(b.to.iter().map(|t| [t[0] + w, t[1], t[2] + w, t[3]]));
    p
}

pub fn text(p: &Piece) -> String {
    let mut s = String::new();
    for r in &p.rows { s += &r.iter().collect::<String>(); s.push('\n') }
    for i in &p.ins { s += &format!("in {} {} {} {}\n", ITEM[i.item as usize], i.x, i.y, SIDE[i.from as usize]) }
    for o in &p.outs { s += &format!("out {} {} {}\n", o.x, o.y, SIDE[o.side as usize]) }
    for t in &p.to { s += &format!("to {} {} {} {}\n", t[0], t[1], t[2], t[3]) }
    s
}

/// The smallest file `DIR/kNN-WxH.txt` for `k`.
fn best(dir: &Path, k: usize) -> Option<PathBuf> {
    let mut v: Vec<(i32, PathBuf)> = std::fs::read_dir(dir).ok()?.filter_map(|e| {
        let path = e.ok()?.path();
        let name = path.file_stem()?.to_str()?.to_string();
        let (n, size) = name.strip_prefix('k')?.split_once('-')?;
        let (w, h) = size.split_once('x')?;
        (n.parse::<usize>().ok()? == k).then_some((w.parse::<i32>().ok()? * h.parse::<i32>().ok()?, path))
    }).collect();
    v.sort();
    v.into_iter().next().map(|x| x.1)
}

pub fn make(root: &Path, k: usize) -> Result<Piece, String> {
    if let Some(f) = best(&root.join("found"), k) { return Ok(read(&f)) }
    let unit = read(&root.join("modules/k20-20x6.txt"));
    let mut p = Piece::default();
    for _ in 0..k / 20 { p = beside(&p, &unit) }
    if k % 20 > 0 { p = beside(&p, &read(&best(&root.join("modules"), k % 20).ok_or(format!("no rest module for {}", k % 20))?)) }
    if p.rows[0].len() > 128 { return Err(format!("{} tiles wide", p.rows[0].len())) }
    Ok(p)
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let p = make(Path::new(env!("CARGO_MANIFEST_DIR")), a[1].parse().unwrap()).unwrap_or_else(|e| { eprintln!("{e}"); std::process::exit(1) });
    if a.get(2).map_or(true, |f| f == "text") { return print!("{}", text(&p)) }
    let rows: Vec<String> = p.rows.iter().map(|r| r.iter().collect()).collect();
    let to: Vec<_> = p.to.iter().map(|t| ((t[0], t[1]), (t[2], t[3]))).collect();
    let q = Print::parse(&rows, &to, p.ins.clone(), p.outs.clone());
    println!("{}", q.json(&format!("{} smelters, {}x{}", q.k(), q.w, q.h), &q.rates()));
}
