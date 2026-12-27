//! run <print.txt> <float|nominal> <ticks> [window]: runs an exact-form print and prints silicon
//! delivered per window, to see whether it keeps its rate over a long time.
use fable_whole::layout::Layout;
use fable_whole::sim::{self, Timing};

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let l = Layout::from_text(&std::fs::read_to_string(&a[1]).unwrap());
    let timing = if a[2] == "float" { Timing::Float } else { Timing::Nominal };
    let ticks: u64 = a[3].parse().unwrap();
    let window: u64 = a.get(4).map_or(ticks / 20, |s| s.parse().unwrap());
    for r in l.render() { println!("{r}"); }
    let (m, order) = sim::compile_ports(&l, timing).unwrap();
    let mut st = m.start(order);
    let (mut sold, mut total) = (0u64, 0u64);
    let k = l.smelters() as u64;
    for t in 1..=ticks {
        let r = m.tick(&mut st);
        sold += r.silicon as u64; total += r.silicon as u64;
        if t % window == 0 { println!("tick {t}: {sold} silicon in the last {window} ticks (full rate would be {}), fault {}", k * window / 40, st.fault); sold = 0; }
    }
    println!("total {total} of nominal {}", k * ticks / 40);
}
