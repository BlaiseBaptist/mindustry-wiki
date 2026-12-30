//! The simulator against explore/sim2, which was compared with the real game: random silicon prints whose items can
//! reach what they have to, one item a tick at each inlet, both timings.
use finder::{geo::*, print, recipe::*, search::*, world::*};

fn random(r: &Recipe, gs: &[Geo], a: &Ask, rng: &mut Rng) -> Option<Part> {
    let i = rng.below(gs.len());
    let g = &gs[i];
    let s = starts(r, g, i as u32, a);
    if s.is_empty() { return None; }
    let mut p = s[rng.below(s.len())].clone();
    let mut left: Vec<usize> = (0..g.cells.len()).collect();
    rng.shuffle(&mut left);
    for c in left {
        let t: Vec<u32> = (0..128).filter(|&i| p.dom[c] >> i & 1 == 1).collect();
        let mut ok = false;
        for _ in 0..60 {
            let mut q = p.clone();
            q.dom[c] = 1 << t[rng.below(t.len())];
            if alive(r, g, a.k, &mut q) { p = q; ok = true; break; }
        }
        if !ok { return None; }
    }
    for o in 0..g.outer.len() {
        let (c, d, _) = g.outer[o];
        let can = c >= 100 || match known(g, &p, c as usize).unwrap() { T::Belt(_, r) => r == d, T::Empty | T::Node => false, _ => true };
        if can && !p.ports.contains(&(o as u8)) && rng.below(3) > 0 { p.yes |= 1 << o; } else { p.no |= 1 << o; }
    }
    // sim2 doesn't know a bridge without a link as an inlet
    if p.ports.iter().any(|&o| { let c = g.outer[o as usize].0; c < 100 && known(g, &p, c as usize) == Some(T::Span(false, NONE)) }) { return None; }
    Some(p)
}

#[test]
fn same_as_sim2() {
    let r = Recipe::load("silicon");
    let mut rng = Rng(std::env::var("SEED").map_or(1, |x| x.parse().unwrap()));
    let (mut n, mut busy, mut sold) = (0, 0, 0);
    let boxes: Vec<(Vec<Geo>, Ask)> = [(4, 2, 1), (5, 2, 1), (3, 3, 1), (4, 3, 1), (6, 2, 2), (4, 3, 2), (5, 3, 2), (4, 4, 2)].iter().map(|&(w, h, k)| (geos(&r, w, h, k), Ask::new(&r, k as u32, 0, false, 1, 0, 0))).collect();
    let want: usize = std::env::var("PRINTS").map_or(3000, |x| x.parse().unwrap());
    while n < want {
        let (gs, a) = &boxes[rng.below(boxes.len())];
        let Some(p) = random(&r, gs, a, &mut rng) else { continue };
        let g = &gs[p.geo as usize];
        n += 1;
        let order = Runner::order_of(g, rng.next() | 2);
        let float = n % 2 == 0;
        let mut w = World::new(&r, g, &Setup { ports: &p.ports, dom: &p.dom, yes: p.yes, no: p.no, order: &order, float, seed: 0, awake: false, beam: true });
        let text = print::json(&r, g, &p, &order, "x", 1.5);
        let mut q = sim2::print::Print::parse(&text).expect(&text);
        for i in &mut q.inlets { i.rate = 60.0; }
        let node = (0..g.cells.len()).find(|&c| known(g, &p, c) == Some(T::Node)).unwrap();
        q.nodes = vec![g.cells[node]];
        let o = sim2::Options { timing: if float { sim2::Timing::Float } else { sim2::Timing::Nominal }, ..Default::default() };
        let mut site = q.site(&o).expect(&text).0;
        for (i, t) in site.places.iter().enumerate() { if t.block.uses_power() { site.grid.push(i); } }
        let mut s = sim2::World::new(&site, &o).unwrap();
        for t in 0..3000 {
            w.tick();
            s.tick();
            assert_eq!(w.event.get(), None);
            if t % 50 == 49 {
                let mine: Vec<u64> = (0..3).map(|i| w.sold[i]).collect();
                let theirs: Vec<u64> = (0..3).map(|i| s.delivered(i)).collect();
                assert_eq!((w.each(), mine, w.feeds.iter().map(|f| f.fed).collect::<Vec<_>>()), (s.crafts(), theirs, s.fed()), "tick {t} float {float}\n{text}");
            }
        }
        busy += (w.crafts() > 20) as u32;
        sold += (w.sold[2] > 20) as u32;
    }
    println!("{n} prints the same, {busy} of them craft, {sold} deliver");
}
