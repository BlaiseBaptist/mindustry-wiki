//! Writes raw trace lines of this port and a Bend program that prints the
//! same lines from model/Machine.bend, for the cases of
//! tests/model-traces.mjs that are given as rows plus mixed-belt cases.
//! Usage: validate <outdir>  (then run validate.sh)
use mixed::model::*;
use mixed::raw;
use std::fs;

pub struct Case {
    pub name: &'static str,
    pub rows: Vec<&'static str>,
    pub links: Vec<(i32, i32)>,
    pub order: u32,
    pub ticks: usize,
}

fn cases() -> Vec<Case> {
    let long = vec![".>>vN...", ">^.ssv..", ">>>Ss>>>"];
    let laser = vec!["N...", "....", ">ss.", ">Ss>"];
    let mixing = vec!["v.<>.", "D>ssD", ">>Ssv", ">u.N>"];
    let c = |name, rows: &Vec<&'static str>, links: Vec<(i32, i32)>, order, ticks| Case { name, rows: rows.clone(), links, order, ticks };
    vec![
        c("long", &long, vec![(3, 0)], 0, 400),
        c("long, order 1", &long, vec![(3, 0)], 1, 400),
        c("long, order 2", &long, vec![(3, 0)], 2, 400),
        c("mixed belts", &vec![".>rvN...", ">u.ssD..", "r>>Ssr>r"], vec![(3, 0)], 0, 400),
        c("two smelters, one idle", &vec![".ss.", ".Ss.", ">ssN", ">Ss>"], vec![(1, 0), (1, 2)], 0, 400),
        c("two smelters, split inputs", &vec![".ss..", ".SsN.", ">^ss.", ">>Ss>"], vec![(1, 2), (2, 0)], 0, 900),
        c("laser", &laser, vec![(1, 0)], 0, 400),
        c("laser missing", &laser, vec![], 0, 800),
        c("laser duplicated", &laser, vec![(1, 0), (1, 0)], 0, 800),
        c("shared belt", &mixing, vec![(2, 1)], 0, 900),
        c("shared belt, order 1", &mixing, vec![(2, 1)], 1, 900),
        c("shared belt, order 2", &mixing, vec![(2, 1)], 2, 900),
        c("shared belt, order 3", &mixing, vec![(2, 1)], 3, 900),
    ]
}

pub fn tiles_of(c: &Case) -> Vec<Tile> {
    let mut t = parse(&c.rows);
    for x in t.iter_mut() {
        if x.block == Block::Node {
            x.links = c.links.clone();
        }
    }
    shuffle(&mut t, c.order);
    t
}

fn main() {
    let dir = std::env::args().nth(1).expect("outdir");
    fs::create_dir_all(&dir).unwrap();
    let mut bend = String::from(include_str!("../../bend_side.txt"));
    let mut names = String::new();
    for timing in [Timing::Float, Timing::Nominal] {
        for c in cases() {
            let tiles = tiles_of(&c);
            let (m, mut s) = compile_legacy(&tiles, timing, (3, 120), (3, 60));
            let mut out = String::new();
            for _ in 0..c.ticks {
                let r = m.tick(&mut s);
                out += &raw::line(&m, &s, &r);
                out.push('\n');
            }
            let t = if timing == Timing::Float { "Float" } else { "Nominal" };
            fs::write(format!("{dir}/{}.{t}.rust", names.lines().count()), out).unwrap();
            names += &format!("{} {}\n", c.name, t);
            bend += &format!(
                "    trace({}n, M.init(M.Job{{G.Layout{{20n, 20n, {}}}, request(), M.{t}{{}}}}))\n",
                c.ticks,
                raw::bend_tiles(&tiles)
            );
        }
    }
    fs::write(format!("{dir}/run.bend"), bend).unwrap();
    fs::write(format!("{dir}/names.txt"), names).unwrap();
}
