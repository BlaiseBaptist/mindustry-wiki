//! The table: for each k a lower limit L(k) and the best known print, one line each.
use crate::limit;

#[derive(Clone, Debug, PartialEq)]
pub struct Known {
    pub area: u64,
    pub cost: u64,
    pub note: String,
}

/// Index k, entry 0 unused. `low` is None where no print can exist.
#[derive(Clone, Debug, Default)]
pub struct Table {
    pub low: Vec<Option<u64>>,
    pub known: Vec<Option<Known>>,
}

impl Table {
    pub fn most(&self) -> usize {
        self.low.len() - 1
    }

    /// The formula limits alone.
    pub fn formulas() -> (Table, Vec<String>) {
        let n = limit::most();
        let mut t = Table { low: vec![None], known: vec![None] };
        let mut why = vec![String::new()];
        for k in 1..=n {
            let (a, w) = limit::formula(k).unwrap();
            t.low.push(Some(a));
            t.known.push(None);
            why.push(w.into());
        }
        (t, why)
    }

    pub fn write(&self, why: &[String]) -> String {
        let mut s = String::from("# k | L(k) | from | A(k) | cost | print and status\n");
        for k in 1..self.low.len() {
            let low = self.low[k].map_or("-".into(), |a| a.to_string());
            let known = self.known[k].as_ref().map_or("- | - |".into(), |p| format!("{} | {} | {}", p.area, p.cost, p.note));
            s += &format!("{k} | {low} | {} | {known}\n", why.get(k).map_or("", |w| w));
        }
        s
    }

    pub fn read(text: &str) -> Result<Table, String> {
        let mut t = Table { low: vec![None], known: vec![None] };
        for line in text.lines().filter(|l| !l.trim().is_empty() && !l.starts_with('#')) {
            let f: Vec<&str> = line.splitn(6, '|').map(str::trim).collect();
            let number = |s: &str| if s == "-" { Ok(None) } else { s.parse::<u64>().map(Some).map_err(|e| format!("{line}: {e}")) };
            if f.len() < 5 || number(f[0])? != Some(t.low.len() as u64) {
                return Err(format!("expected k = {}: {line}", t.low.len()));
            }
            let (low, area) = (number(f[1])?, number(f[3])?);
            if let Some(a) = area {
                if low.is_none_or(|l| a < l) {
                    return Err(format!("k = {}: a print of {a} tiles is below the limit {low:?}", f[0]));
                }
            }
            t.low.push(low);
            t.known.push(area.map(|area| Known { area, cost: number(f[4]).ok().flatten().unwrap_or(0), note: f.get(5).unwrap_or(&"").to_string() }));
        }
        Ok(t)
    }
}
