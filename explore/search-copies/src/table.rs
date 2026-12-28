//! The table: known prints with the highest rate each serves, and lower limits on the area by rate. Rates are whole
//! thousandths of a silicon a second.
use crate::limit;

#[derive(Clone, Debug, PartialEq)]
pub struct Known {
    pub area: u64,
    /// The rates it serves: above `from`, up to `rate`. Below `from` nobody has looked.
    pub from: u64,
    pub rate: u64,
    pub cost: u64,
    /// "unconfirmed" prints count only when asked for.
    pub sure: bool,
    pub note: String,
}

/// Any print that serves more than `above` has at least `area` tiles; None: there is no such print.
#[derive(Clone, Debug, PartialEq)]
pub struct Low {
    pub above: u64,
    pub area: Option<u64>,
    pub why: String,
}

/// `low` starts at 0 and rises in both columns. `known` leaves out a print that another one replaces
/// (all its rates, no more tiles, no higher cost at the same area).
#[derive(Clone, Debug, Default)]
pub struct Table {
    pub low: Vec<Low>,
    pub known: Vec<Known>,
}

/// 7950 as "7.95".
pub fn rate_text(r: u64) -> String {
    let s = format!("{}.{:03}", r / 1000, r % 1000);
    s.trim_end_matches('0').trim_end_matches('.').into()
}

pub fn rate(text: &str) -> Result<u64, String> {
    let (a, b) = text.split_once('.').unwrap_or((text, ""));
    let whole: u64 = a.parse().map_err(|_| format!("{text}: not a rate"))?;
    if b.len() > 3 {
        return Err(format!("{text}: at most 3 decimals"));
    }
    let part: u64 = if b.is_empty() { 0 } else { b.parse().map_err(|_| format!("{text}: not a rate"))? };
    Ok(whole * 1000 + part * 10u64.pow(3 - b.len() as u32))
}

impl Table {
    /// The formula limits alone.
    pub fn formulas() -> Table {
        let n = limit::most();
        let mut low: Vec<Low> = (1..=n).map(|k| {
            let (a, why) = limit::formula(k).unwrap();
            Low { above: (k - 1) * limit::SMELTER, area: Some(a), why: why.into() }
        }).collect();
        low.push(Low { above: n * limit::SMELTER, area: None, why: "too large".into() });
        Table { low, known: vec![] }
    }

    /// The least area a print for a rate above `above` can have; None: no such print.
    pub fn least(&self, above: u64) -> Option<u64> {
        self.low[self.low.partition_point(|l| l.above <= above) - 1].area
    }

    /// The best known print for the rate: least area, then cost.
    pub fn best(&self, rate: u64) -> Option<&Known> {
        self.known.iter().filter(|p| p.from < rate && p.rate >= rate).min_by_key(|p| (p.area, p.cost))
    }

    pub fn limit(&mut self, above: u64, area: u64, why: &str) {
        let at = self.low.partition_point(|l| l.above < above);
        if self.low.get(at).is_none_or(|l| l.above != above) {
            let (area, why) = (self.low[at - 1].area, self.low[at - 1].why.clone());
            self.low.insert(at, Low { above, area, why });
        }
        for l in &mut self.low[at..] {
            if l.area.is_some_and(|a| a < area) {
                (l.area, l.why) = (Some(area), why.into());
            }
        }
    }

    pub fn add(&mut self, p: Known) {
        self.known.push(p);
    }

    /// Leaves out what another print replaces. A confirmed print is only replaced by a confirmed one.
    pub fn tidy(&mut self) {
        self.known.sort_by_key(|p| (p.area, p.cost, !p.sure, u64::MAX - p.rate));
        let mut keep: Vec<Known> = vec![];
        for p in std::mem::take(&mut self.known) {
            if !keep.iter().any(|q| q.from <= p.from && q.rate >= p.rate && (q.sure || !p.sure)) {
                keep.push(p);
            }
        }
        self.known = keep;
    }

    pub fn write(&self) -> String {
        let mut s = String::from("# tiles | serves above | up to (silicon/s) | cost | print and status\n");
        for p in &self.known {
            s += &format!("print | {} | {} | {} | {} | {}\n", p.area, rate_text(p.from), rate_text(p.rate), p.cost, p.note);
        }
        s += "# a print that serves more than this (silicon/s) | has at least (tiles) | from\n";
        for l in &self.low {
            s += &format!("limit | {} | {} | {}\n", rate_text(l.above), l.area.map_or("none".into(), |a| a.to_string()), l.why);
        }
        s
    }

    pub fn read(text: &str) -> Result<Table, String> {
        let mut t = Table::default();
        for line in text.lines().filter(|l| !l.trim().is_empty() && !l.starts_with('#')) {
            let f: Vec<&str> = line.splitn(6, '|').map(str::trim).collect();
            let number = |s: &str| s.parse::<u64>().map_err(|e| format!("{line}: {e}"));
            match f[..] {
                ["print", area, from, r, cost, note] => t.known.push(Known {
                    area: number(area)?, from: rate(from)?, rate: rate(r)?, cost: number(cost)?, sure: !note.contains("unconfirmed"), note: note.into() }),
                ["limit", above, area, why] => {
                    let l = Low { above: rate(above)?, area: if area == "none" { None } else { Some(number(area)?) }, why: why.into() };
                    if t.low.last().map_or(l.above != 0, |m| m.above >= l.above || m.area.unwrap_or(u64::MAX) > l.area.unwrap_or(u64::MAX)) {
                        return Err(format!("limits must start at 0 and rise: {line}"));
                    }
                    t.low.push(l);
                }
                _ => return Err(format!("not a line of the table: {line}")),
            }
        }
        t.check()?;
        Ok(t)
    }

    pub fn check(&self) -> Result<(), String> {
        for p in &self.known {
            // It serves rates above every limit that starts below its own rate.
            if self.least(p.rate - 1).is_none_or(|l| p.area < l) {
                return Err(format!("a print of {} tiles for {} is below the limit", p.area, rate_text(p.rate)));
            }
        }
        Ok(())
    }
}
