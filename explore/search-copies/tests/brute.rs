//! A second program for the same questions, written without looking anything up in the first. Requests are tried one by one
//! at every whole and every half unit of rate; scores are plain fractions over one denominator in u128; winners come from
//! trying every number of copies and every print; certainty from trying every value of every open area.
use copies::{decide::*, limit, table::*};

const MOST: u32 = 14;

/// (above, area) and (area, highest rate, cost, serves above).
type Lows = Vec<(u64, Option<u64>)>;
type Prints = Vec<(u64, u64, u64, u64)>;

/// The score times 5^13.
fn score(c: u32, total: u64) -> u128 {
    total as u128 * 6u128.pow(c - 1) * 5u128.pow(MOST - c)
}

struct Random(u64);
impl Random {
    fn below(&mut self, n: u64) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (self.0 >> 11) % n
    }
}

/// Twice the request in; (score, copies, total cost) of the best.
fn best(prints: &Prints, twice: u64) -> Option<(u128, u32, u64)> {
    let mut all = vec![];
    for c in 1..=MOST {
        for &(area, rate, cost, from) in prints {
            if 2 * rate * c as u64 >= twice && 2 * from * (c as u64) < twice {
                all.push((score(c, c as u64 * area), c, c as u64 * cost));
            }
        }
    }
    all.into_iter().min()
}

fn table(low: &Lows, prints: &Prints) -> Table {
    let mut t = Table {
        low: low.iter().map(|&(above, area)| Low { above, area, why: String::new() }).collect(),
        known: prints.iter().map(|&(area, rate, cost, from)| Known { area, from, rate, cost, sure: true, note: String::new() }).collect(),
    };
    t.check().unwrap();
    t.tidy();
    t
}

/// The span of a request given twice over, which may be half a unit.
fn span(spans: &[Span], twice: u64) -> Span {
    *spans.iter().find(|s| 2 * s.lo < twice && twice <= 2 * s.hi).unwrap()
}

/// Limits and prints that agree: rates rise by 1 to 5 units.
fn sample(r: &mut Random) -> (Lows, Prints) {
    let steps = 2 + r.below(3) as usize;
    let (mut low, mut above, mut area) = (vec![], 0, 6 + r.below(4));
    for i in 0..steps {
        low.push((above, if i == steps - 1 && r.below(2) == 0 { None } else { Some(area) }));
        above += 1 + r.below(5);
        area += r.below(7);
    }
    let mut prints = vec![];
    for _ in 0..1 + r.below(4) {
        let rate = 1 + r.below(above);
        if let Some(l) = low.iter().rev().find(|l| l.0 < rate).unwrap().1 {
            let from = if r.below(3) == 0 { r.below(rate) } else { 0 };
            prints.push((l + r.below(3) * r.below(3), rate, 50 + r.below(4), from));
        }
    }
    (low, prints)
}

/// Every choice of least areas that doesn't fall.
fn every(choices: &[Vec<Option<u64>>], at: &mut Vec<Option<u64>>, f: &mut impl FnMut(&[Option<u64>])) {
    if at.len() == choices.len() {
        return f(at);
    }
    for &a in &choices[at.len()] {
        if at.last().is_none_or(|&b| b.unwrap_or(u64::MAX) <= a.unwrap_or(u64::MAX)) {
            at.push(a);
            every(choices, at, f);
            at.pop();
        }
    }
}

#[test]
fn random_tables_against_every_value() {
    let mut r = Random(88172645463325252);
    let (mut open, mut sure, mut several) = (0, 0, 0);
    for _ in 0..3000 {
        let (low, prints) = sample(&mut r);
        let t = table(&low, &prints);
        let d = Decider::new(&t, MOST as usize + 1);
        let upto = 12;
        let spans = d.spans(upto, MOST as u64);
        for twice in 1..=2 * upto {
            let s = span(&spans, twice);
            let v = d.verdict(s);
            let b = best(&prints, twice);
            assert_eq!(b.is_some(), v.is_some(), "{low:?} {prints:?} {twice}");
            let (Some(b), Some(v)) = (b, v) else { continue };
            // Copies beyond MOST aren't tried here; the first program would need them only for scores no table has.
            if b.0 > score(MOST, 14 * 6) || v.copies > MOST as usize { continue }
            if v.copies > 4 { continue }
            assert_eq!((b.0, b.1, b.2), (score(v.copies as u32, v.copies as u64 * v.print.area), v.copies as u32, v.copies as u64 * v.print.cost), "{low:?} {prints:?} {twice}");
            several += (v.copies > 1) as u32;
            let (mut same_copies, mut same_score) = (true, true);
            let mut wins = vec![false; MOST as usize + 1];
            // A print can stop serving at any rate, so the least areas for w, w/2, w/3 and w/4 are free within their limits, but
            // don't rise. From five copies on each has the least that is allowed.
            let least = |c: u32| low.iter().rev().find(|l| 2 * l.0 * (c as u64) < twice).unwrap().1;
            let choices: Vec<Vec<Option<u64>>> = (1..=4).rev().map(|c| match (least(c), prints.iter().filter(|p| 2 * p.1 * c as u64 >= twice && 2 * p.3 * (c as u64) < twice).map(|p| p.0).min()) {
                (None, _) => vec![None],
                (Some(l), Some(a)) => (l..=a).filter(|x| x - l < 3 || a - x < 2 || x % 4 == 0).map(Some).collect(),
                (Some(l), None) => vec![Some(l), Some(l + 1), Some(l + 9), None],
            }).collect();
            every(&choices, &mut vec![], &mut |areas| {
                let w = (1..=MOST).filter_map(|c| if c > 4 { least(c) } else { areas[4 - c as usize] }.map(|a| (score(c, c as u64 * a), c))).min().unwrap();
                wins[w.1 as usize] = true;
                same_copies &= w.1 == b.1;
                same_score &= w.0 == b.0;
            });
            assert_eq!(same_copies, v.certain, "{low:?} {prints:?} {twice} {v:?}");
            assert_eq!(same_score && same_copies, v.settled, "{low:?} {prints:?} {twice} {v:?}");
            for (c, _) in wins.iter().enumerate().filter(|&(c, w)| *w && c != v.copies) {
                assert!(v.rivals.iter().any(|q| q.copies == c), "{low:?} {prints:?} {twice} {c} {v:?}");
            }
            if v.certain { sure += 1 } else { open += 1 }
            for q in &v.rivals {
                for x in [q.tiles, q.tiles + 1] {
                    let beats = (score(q.copies as u32, q.copies as u64 * x), q.copies as u32) < (b.0, b.1);
                    assert_eq!(beats, x == q.tiles);
                }
            }
            // One print of at most `single` tiles beats the known copies, of at most `sure` tiles any copies.
            let known = |c: u32| prints.iter().filter(|p| 2 * p.1 * c as u64 >= twice && 2 * p.3 * (c as u64) < twice).map(|p| p.0).min();
            for (got, area) in [(d.single(s), &known as &dyn Fn(u32) -> Option<u64>), (d.sure(s), &least)] {
                if got > 200 { continue }
                for x in [got, got + 1] {
                    let one = (2..=MOST).filter_map(|c| area(c).map(|a| score(c, c as u64 * a))).all(|o| score(1, x) <= o);
                    assert_eq!(one, x == got, "{low:?} {prints:?} {twice} {got}");
                }
            }
        }
    }
    println!("{open} open, {sure} certain, {several} with several copies");
    assert!(open > 1000 && sure > 1000 && several > 1000, "{open} {sure} {several}");
}

#[test]
fn the_committed_table() {
    let text = std::fs::read_to_string(concat!(env!("CARGO_MANIFEST_DIR"), "/table.txt")).unwrap();
    for unconfirmed in [false, true] {
        let mut t = Table::read(&text).unwrap();
        t.known.retain(|p| p.sure || unconfirmed);
        let prints: Prints = t.known.iter().map(|p| (p.area, p.rate, p.cost, p.from)).collect();
        let d = Decider::new(&t, 14);
        let spans = d.spans(45_000, 14);
        // Every 0.025 silicon/s.
        for twice in (50..=90_000).step_by(50) {
            let v = d.verdict(span(&spans, twice)).unwrap();
            let b = best(&prints, twice).unwrap();
            assert_eq!(b, (score(v.copies as u32, v.copies as u64 * v.print.area), v.copies as u32, v.copies as u64 * v.print.cost));
        }
    }
}

/// Every way to put prints together, largest first.
fn split(prints: &Prints, from: usize, left: i64, c: u32, total: u64, out: &mut Vec<(u128, u32)>) {
    if left <= 0 {
        return out.push((score(c, total), c));
    }
    if c < 7 {
        for i in from..prints.len() {
            split(prints, i, left - prints[i].1 as i64, c + 1, total + prints[i].0, out);
        }
    }
}

#[test]
fn different_sizes() {
    let mut r = Random(1234567);
    for _ in 0..500 {
        let (low, mut prints) = sample(&mut r);
        prints.push((40, 5, 0, 0)); // so that few prints are always enough
        let low: Lows = low.iter().map(|&(a, l)| (a, l.map(|l| l.min(40)).or(Some(40)))).collect();
        let t = table(&low, &prints);
        let got = Decider::new(&t, 12).mixed(12, 1);
        for w in 1..=12u64 {
            let mut all = vec![];
            split(&prints, 0, w as i64, 0, 0, &mut all);
            let g = got[w as usize].as_ref().unwrap();
            assert_eq!(*all.iter().min().unwrap(), (score(g.0 as u32, g.1), g.0 as u32), "{prints:?} {w}");
            assert_eq!((g.2.iter().sum::<u64>(), g.2.len()), (g.1, g.0));
        }
    }
}

#[test]
fn limits_by_trying_every_box() {
    for k in (1..200u64).chain((200..3500).step_by(97)).chain(3520..3570) {
        // Slope.bend, and 4 k + 0.60742 (k - 1) - 0.37310316 in units of 1e-8.
        let fits = |a: u64| {
            let rest = (a as i64 - 4 * k as i64) * 100_000_000;
            rest >= 60_742_000 * (k as i64 - 1) - 37_310_316 && a >= 4 * k + (4 * k + 8) / 9 + (k + 14) / 14
        };
        let mut least: Option<u64> = None;
        for w in 2..=128u64 {
            for h in 2..=128u64 {
                if (w / 2) * (h / 2) >= k && fits(w * h) && least.is_none_or(|l| w * h < l) {
                    least = Some(w * h);
                }
            }
        }
        assert_eq!(limit::formula(k).map(|f| f.0), least, "k = {k}");
    }
}

#[test]
fn scores_and_rates_as_text() {
    let p = copies::Powers::up_to(40);
    assert_eq!(p.show((1, 8)), "8");
    assert_eq!(p.show((2, 100)), "120");
    assert_eq!(p.show((3, 105)), "151.2");
    assert_eq!(p.show((4, 180)), "311.04");
    assert_eq!(p.show((7, 1)), "2.9859.."); // 2.985984
    for (r, s) in [(7950, "7.95"), (1500, "1.5"), (9000, "9"), (60_001, "60.001"), (0, "0")] {
        assert_eq!((rate_text(r).as_str(), rate(s)), (s, Ok(r)));
    }
}
