//! The raw line format of tests/model-traces.mjs BEND_SIDE, so this port can
//! be compared with model/Machine.bend tick by tick.
use crate::model::*;

fn item(i: Item, p: u32) -> String {
    let c = match i {
        Item::Coal => 'c',
        Item::Sand => 'a',
        Item::Silicon => 's',
    };
    format!("{c}{p}")
}

pub fn line(m: &Machine, s: &State, r: &Report) -> String {
    let mut out = String::new();
    for (p, c) in m.parts.iter().zip(&s.cells) {
        match (p, c) {
            (_, Cell::Belt { load, n, low, nap }) => {
                let l: Vec<String> = load[..*n as usize].iter().map(|(i, q)| item(*i, *q)).collect();
                out += &format!("B{}/{}/{};", l.join(","), low, nap);
            }
            (Part::Oven { outs, .. }, Cell::Smelt { coal, sand, made, progress, turn }) => {
                let e: String = outs
                    .iter()
                    .filter_map(|e| if let Exit::Into(i, _) = e { Some(format!("{i},")) } else { None })
                    .collect();
                out += &format!("S{coal}/{sand}/{made}/{progress}/{turn}/{}/{e};", s.clock);
            }
            _ => out += "-;",
        }
    }
    let order: String = s.order.iter().map(|i| format!("{i},")).collect();
    let fed: Vec<u64> = r.fed.clone();
    format!("{} {} {} {} {} {}", r.silicon, fed[0], fed[1], out, order, if s.fault { 1 } else { 0 })
}

pub fn bend_tiles(tiles: &[Tile]) -> String {
    let rot = ["East", "North", "West", "South"];
    let v: Vec<String> = tiles
        .iter()
        .map(|t| {
            let b = match t.block {
                Block::Smelter => "Smelter",
                Block::Conveyor => "Conveyor",
                Block::Titanium => "Titanium",
                Block::Node => "Node",
            };
            let links: Vec<String> = t.links.iter().map(|(a, c)| format!("G.Link{{{a}n, {c}n}}")).collect();
            format!("G.Tile{{G.{b}{{}}, {}n, {}n, G.{}{{}}, [{}]}}", t.x, t.y, rot[t.rot as usize], links.join(", "))
        })
        .collect();
    format!("[{}]", v.join(", "))
}
