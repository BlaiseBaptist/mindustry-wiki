//! Reads layouts that a search left and finds which requests each serves in many placement orders.
use crate::{model::*, tiling::Tiling, trial::*};
use sim2::Neighbors;

fn numbers(s: &str) -> Vec<i32> {
    s.split(|c: char| !c.is_ascii_digit()).filter(|p| !p.is_empty()).map(|p| p.parse().unwrap()).collect()
}

fn block_of(s: &str) -> Type {
    let n: Vec<usize> = numbers(s).into_iter().map(|x| x as usize).collect();
    let yes = s.contains("true");
    match s.split('(').next().unwrap() {
        "Inert" => Type::Inert,
        "Belt" => Type::Belt(n[0] as u8, n[1]),
        "Plast" => Type::Plast(n[0]),
        "Junction" => Type::Junction,
        "End" => Type::End(yes),
        "Link" => Type::Link(yes, n[0], n[1]),
        "LinkOut" => Type::LinkOut(yes, n[0]),
        "Sorter" => Type::Sorter(yes, n[0]),
        "Router" => Type::Router,
        "Quarter" => Type::Quarter(n[0], n[1]),
        "Gate" => Type::Gate(yes),
        "Unloader" => Type::Unloader(n[0]),
        x => panic!("{x}"),
    }
}

/// A line "left ...: [(x, y), ...]; (x, y)=Block ...; (x, y)Side:Use ..." in a w x h box.
pub fn parse(line: &str, w: i32, h: i32) -> (Tiling, Vec<(usize, usize)>, Layout) {
    let line = line.rsplit(": [").next().unwrap();
    let mut parts = line.split("; ");
    let smelters: Vec<(i32, i32)> = numbers(parts.next().unwrap()).chunks(2).map(|p| (p[0], p[1])).collect();
    let (mut cells, mut types) = (vec![], vec![]);
    // Entries start at "(x, y)" followed by "=" or a side.
    let split = |s: &str| -> Vec<String> {
        let mut out: Vec<String> = vec![];
        for p in s.split(" (") {
            out.push(p.trim_start_matches('(').to_string());
        }
        out
    };
    for e in split(parts.next().unwrap()) {
        let (at, b) = e.split_once(")=").unwrap();
        let n = numbers(at);
        cells.push((n[0], n[1]));
        types.push(block_of(b));
    }
    let (mut at, mut uses) = (vec![], vec![]);
    for e in split(parts.next().unwrap_or("")).iter().filter(|e| !e.is_empty()) {
        let (p, r) = e.split_once(')').unwrap();
        let (n, (d, u)) = (numbers(p), r.split_once(':').unwrap());
        at.push((cells.iter().position(|&c| c == (n[0], n[1])).unwrap(), "ENWS".find(d).unwrap()));
        uses.push(*Face::ALL.iter().find(|f| format!("{f:?}") == u.trim()).unwrap());
    }
    (Tiling { w, h, smelters, cells }, at, Layout { cells: types, faces: uses })
}

/// By request, in steps of 0.05 a second above (k - 1) x 1.5: how many of `orders` placement orders pass all supplies.
pub fn range(line: &str, w: i32, h: i32, k: usize, orders: u64, ticks: u64) -> Vec<(f64, u64)> {
    let (t, at, l) = parse(line, w, h);
    let all = (1u32 << t.smelters.len()) - 1;
    (1..=30).map(|i| 1.5 * (k - 1) as f64 + 0.05 * i as f64).map(|q| {
        let fine = (0..orders).filter(|&i| {
            let o = match i { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, i => Neighbors::Shuffled(i * 7919) };
            let (s, most) = site_for(&t, &at, &l, q, o, all);
            SUPPLIES.iter().all(|&x| run(&s, &most, x, ticks, q).0 == Verdict::Fine)
        }).count();
        (q, fine as u64)
    }).collect()
}
