//! The "shared belt" print of tests/model-traces.mjs (coal and sand meet on
//! one belt before the smelter) under the legacy ports, Nominal timing:
//! decided for the four recorded orders and for many shuffled orders.
use mixed::cycle::decide;
use mixed::model::*;

fn main() {
    let n: u32 = std::env::args().nth(1).map(|s| s.parse().unwrap()).unwrap_or(2000);
    let rows = ["v.<>.", "D>ssD", ">>Ssv", ">u.N>"];
    let (mut full, mut jam, mut partial) = (0, 0, 0);
    let mut starts = vec![];
    for order in 0..n {
        let mut t = parse(&rows);
        for x in t.iter_mut() {
            if x.block == Block::Node {
                x.links = vec![(2, 1)];
            }
        }
        shuffle(&mut t, order);
        let (m, s) = compile_legacy(&t, Timing::Nominal, (3, 120), (3, 60));
        let v = decide(&m, &s, 2_000_000).expect("no repeat");
        if order < 4 {
            println!("order {order}: repeat from tick {} period {} silicon/period {} fed {:?} fault {}", v.start, v.period, v.silicon, v.fed, v.fault);
        }
        if v.full(1) {
            full += 1;
            starts.push(v.start);
        } else if v.silicon == 0 {
            jam += 1
        } else {
            partial += 1;
            println!("order {order}: partial {} per {}", v.silicon, v.period);
        }
    }
    starts.sort();
    println!("{n} orders: {full} run at full rate for ever, {jam} jam for ever (no silicon in the cycle), {partial} other");
    if !starts.is_empty() {
        println!("cycle start among full ones: min {} max {}", starts[0], starts[starts.len() - 1]);
    }
}
