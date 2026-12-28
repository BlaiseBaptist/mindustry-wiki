//! Prints smelter buffers and belt loads of the legacy shared-belt print
//! for one order, at chosen ticks.
use mixed::model::*;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let order: u32 = a[1].parse().unwrap();
    let upto: usize = a[2].parse().unwrap();
    let every: usize = a[3].parse().unwrap();
    let rows = ["v.<>.", "D>ssD", ">>Ssv", ">u.N>"];
    let mut t = parse(&rows);
    for x in t.iter_mut() { if x.block == Block::Node { x.links = vec![(2, 1)]; } }
    shuffle(&mut t, order);
    let (m, mut s) = compile_legacy(&t, Timing::Nominal, (3, 120), (3, 60));
    let mut tot = 0;
    for tick in 1..=upto {
        let r = m.tick(&mut s);
        tot += r.silicon;
        if tick % every == 0 || tick == upto {
            let mut line = format!("t{tick} si{tot} ");
            for (k, c) in s.cells.iter().enumerate() {
                if k >= t.len() { break; }
                let tl = &t[k];
                match c {
                    Cell::Smelt { coal, sand, made, progress, .. } => line += &format!("[S c{coal} a{sand} m{made} p{progress}] "),
                    Cell::Belt { load, n, .. } if *n > 0 => {
                        let l: String = load[..*n as usize].iter().map(|(i, p)| format!("{}{:.2}", match i { Item::Coal => 'c', Item::Sand => 'a', _ => 's' }, *p as f64 / ONE as f64)).collect::<Vec<_>>().join(",");
                        line += &format!("({},{}):{l} ", tl.x, tl.y);
                    }
                    _ => {}
                }
            }
            println!("{line}");
        }
    }
}
