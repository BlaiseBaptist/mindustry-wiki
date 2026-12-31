//! twin PRINTS ORDERS: in each print (one JSON a line), the ticks at which the start of the link first holds a raw item, and the outlet belts, over
//! random update orders (new ones each tick) and neighbour orders.
use sim2::*; use sim2::print::Print;
fn main() {
    let a: Vec<String> = std::env::args().collect(); let n: u64 = a[2].parse().unwrap();
    for l in std::fs::read_to_string(&a[1]).unwrap().lines() {
        let p = Print::parse(l).unwrap(); let nm = &p.name;
        let at: Vec<i32> = nm.split(" S").last().unwrap().split(' ').next().unwrap().split(',').map(|x| x.parse().unwrap()).collect();
        let (mut lo, mut hi, mut seen) = (999, 0, 0); let mut by = [0u64; 40];
        for s in 0..n {
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(s % 40), power_first: true, ..Options::default() };
            let site = p.site(&o).unwrap().0; let me = site.places.iter().position(|q| q.x == at[0] && q.y == at[1]).unwrap();
            let mut w = p.world(&o).unwrap(); let mut got = 0; let mut leak = 0;
            for t in 1..=400u64 { w.shuffle(s * 7919 + t * 31 + 5); w.tick(); let raw = |b: usize| { let h = w.holds(b); h[0] + h[1] > 0 };
                if got == 0 && (raw(me) || site.places.iter().enumerate().any(|(b, q)| q.x == 2 && q.block == Block::Phase && raw(b))) { got = t }
                if leak == 0 && p.outlets.iter().any(|e| { let (dx, dy) = [(1, 0), (0, 1), (-1, 0), (0, -1)][e.side]; site.places.iter().position(|q| q.x == e.x + dx && q.y == e.y + dy).map_or(false, |b| { let h = w.holds(b); h[0] + h[1] > 0 }) }) { leak = t; } if leak > 0 { break } }
            lo = lo.min(got); hi = hi.max(got); by[(s % 40) as usize] = by[(s % 40) as usize].max(leak); if leak == 0 { seen += 1 }
        }
        let out = by.iter().min().unwrap();
        println!("link {lo}..{hi} best luck leaks by {out} none {seen} | {nm}");
    }
}
