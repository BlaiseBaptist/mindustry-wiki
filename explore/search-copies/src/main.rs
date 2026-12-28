use copies::{decide::*, limit::{self, SMELTER}, table::*};
use sim2::print::Print;
use std::collections::BTreeMap;
use std::process::Command;

const HELP: &str = "copies collect [--fetch] [--any] [--accepted] [--why] [--limits F] [--evidence F] [--out F]
    reads every branch claude/bend-* in this clone and writes the table (default table.txt)
copies win     [options]   the winner for every request, whether it is certain, and what would change it
copies single  [options]   the most tiles one print may have to beat several
copies mixed   [options]   prints of different sizes against equal ones
copies compare [options]   what the unconfirmed prints change
copies limit               the largest size, and from where on one print always wins
  --upto W         requests up to W silicon/s (default 60)      --table F
  --unconfirmed    count the prints that are marked so
  --print R=AREA,..  supposes a print of that area that serves up to R silicon/s
  --low R=AREA,..    supposes that every print for more than R has at least AREA tiles
  --strip K=600      supposes prints of 6.00 tiles a smelter for K or more smelters, all at full speed
  --floor K=500      supposes a limit of 5.00 tiles a smelter from K smelters on";

fn git(args: &[&str]) -> Result<Vec<u8>, String> {
    let o = Command::new("git").args(args).output().map_err(|e| e.to_string())?;
    if o.status.success() { Ok(o.stdout) } else { Err(format!("git {}: {}", args.join(" "), String::from_utf8_lossy(&o.stderr))) }
}

/// Lines "a | b | c" without comments.
fn rows(file: &str) -> Result<Vec<Vec<String>>, String> {
    let text = std::fs::read_to_string(file).map_err(|e| format!("{file}: {e}"))?;
    Ok(text.lines().filter(|l| !l.starts_with('#') && !l.trim().is_empty()).map(|l| l.split('|').map(|f| f.trim().to_string()).collect()).collect())
}

/// Checks what can be seen without running the print: its ports, the least number of inlets (P10), the size.
/// A file whose supply is built with blocks outside the print can have several feeds for one inlet; it then
/// lists the print's own under "print": {"ports": ..}, and those count. The rate is what the file asks for.
fn inspect(p: &Print, text: &str) -> Result<Known, String> {
    let rate = (p.want * 1000.0).round() as u64;
    let k = rate.div_ceil(SMELTER);
    if rate == 0 || (p.want * 1000.0 - rate as f64).abs() > 1e-6 || k > p.smelters() as u64 {
        return Err("it does not ask for a rate that its smelters can make".into());
    }
    let json = sim2::json::Json::parse(text)?;
    let ports: Option<Vec<String>> = json.get("print").and_then(|j| j.get("ports")).and_then(|j| j.arr())
        .map(|a| a.iter().filter_map(|j| j.get("item").and_then(|i| i.str()).map(String::from)).collect());
    let listed = |name: &str| ports.as_ref().map(|v| v.iter().filter(|i| *i == name).count() as u64);
    let (coal, sand) = (p.inlets.iter().filter(|i| i.item == sim2::COAL).count() as u64, p.inlets.iter().filter(|i| i.item == sim2::SAND).count() as u64);
    let (coal, sand) = (listed("coal").unwrap_or(coal), listed("sand").unwrap_or(sand));
    if (coal, sand) != (k.div_ceil(20), k.div_ceil(10)) {
        return Err(format!("{coal} coal and {sand} sand inlets (P10 asks for {} and {})", k.div_ceil(20), k.div_ceil(10)));
    }
    let (w, h) = p.size();
    if w > 128 || h > 128 {
        return Err("too large".into());
    }
    p.site(&sim2::Options::default())?;
    Ok(Known { area: (w * h) as u64, from: (k - 1) * SMELTER, rate, cost: p.cost() as u64, sure: false, note: format!("{w}x{h}") })
}

fn collect(args: &Args) -> Result<(), String> {
    if args.has("--fetch") {
        git(&["fetch", "-q", "origin", "+refs/heads/claude/bend-*:refs/remotes/origin/claude/bend-*"])?;
    }
    let evidence: BTreeMap<String, (String, Option<String>)> =
        rows(args.get("--evidence").unwrap_or("evidence.txt"))?.into_iter().map(|r| (r[0].clone(), (r[1].clone(), r.get(3).cloned()))).collect();
    let refs = String::from_utf8(git(&["for-each-ref", "--format=%(refname)", "refs/remotes/origin/claude/bend-*", "HEAD"])?).unwrap();
    let mut refs: Vec<&str> = refs.lines().collect();
    refs.insert(0, "HEAD");
    let mut seen: BTreeMap<String, (String, String)> = BTreeMap::new();
    for r in refs {
        for line in String::from_utf8_lossy(&git(&["ls-tree", "-r", "--full-tree", r])?).lines() {
            let (head, path) = line.split_once('\t').unwrap();
            let hash = head.split(' ').nth(2).unwrap()[..12].to_string();
            let wanted = path.ends_with(".json") && (path.contains("tests/fixtures/banks/") || path.contains("/prints/") || path.contains("/found/") || path.contains("/pattern/json/"));
            if wanted && !path.contains("rejected") {
                seen.entry(hash).or_insert((r.trim_start_matches("refs/remotes/origin/").into(), path.into()));
            }
        }
    }
    let mut t = Table::formulas();
    for r in rows(args.get("--limits").unwrap_or("limits.txt"))? {
        t.limit(rate(&r[0])?, r[1].parse().map_err(|_| "limits: area")?, &r[2]);
    }
    let mut unlisted = vec![];
    for (hash, (branch, path)) in &seen {
        let text = String::from_utf8_lossy(&git(&["cat-file", "blob", hash])?).into_owned();
        let Ok(p) = Print::parse(&text) else { continue };
        let mut known = match inspect(&p, &text) {
            Ok(k) => k,
            Err(e) => {
                if args.has("--why") {
                    println!("left out: {hash} {branch}:{path}: {e}");
                }
                continue;
            }
        };
        if let Some((_, Some(from))) = evidence.get(hash) {
            known.from = rate(from)?;
        }
        let status = evidence.get(hash).map_or("unlisted", |e| e.0.as_str());
        let note = format!("{} {status} {hash} {}", known.note, path.rsplit('/').next().unwrap());
        match status {
            "sampled" | "unconfirmed" if args.has("--accepted") => {}
            "accepted" | "sampled" | "unconfirmed" => t.add(Known { sure: status != "unconfirmed", note, ..known }),
            "unlisted" => {
                if args.has("--any") {
                    t.add(Known { sure: true, note, ..known.clone() });
                }
                unlisted.push((known.rate, known.area, known.cost, format!("{} {hash} {branch}:{path}", known.note)));
            }
            _ => {}
        }
    }
    t.tidy();
    t.check()?;
    let out = args.get("--out").unwrap_or("table.txt");
    std::fs::write(out, t.write()).map_err(|e| e.to_string())?;
    println!("{out}: {} known prints, {} limits", t.known.len(), t.low.len());
    unlisted.sort();
    for (r, area, cost, what) in unlisted {
        if t.best(r).is_none_or(|b| (area, cost) < (b.area, b.cost)) {
            println!("not in evidence.txt, better than the table: {area} tiles, cost {cost}, up to {}/s, {what}", rate_text(r));
        }
    }
    Ok(())
}

struct Args(Vec<String>);
impl Args {
    fn has(&self, f: &str) -> bool {
        self.0.iter().any(|a| a == f)
    }
    fn get(&self, f: &str) -> Option<&str> {
        self.0.iter().position(|a| a == f).and_then(|i| self.0.get(i + 1)).map(|s| s.as_str())
    }
    /// The rates (or, for `whole`, sizes) and numbers of "A=N,B=N".
    fn pairs(&self, f: &str) -> Result<Vec<(u64, u64)>, String> {
        let one = |p: &str| p.split_once('=').and_then(|(k, a)| Some((rate(k).ok()?, a.parse().ok()?))).ok_or(format!("{f} {p}: expected A=N"));
        self.get(f).map_or(Ok(vec![]), |s| s.split(',').map(one).collect())
    }
    fn table(&self, unconfirmed: bool) -> Result<Table, String> {
        let file = self.get("--table").unwrap_or("table.txt");
        let mut t = Table::read(&std::fs::read_to_string(file).map_err(|e| format!("{file}: {e}"))?)?;
        t.known.retain(|p| p.sure || unconfirmed);
        let supposed = |area, rate: u64| Known { area, from: (rate.div_ceil(SMELTER) - 1) * SMELTER, rate, cost: 0, sure: true, note: "supposed".into() };
        for (above, area) in self.pairs("--low")? {
            t.limit(above, area, "supposed");
        }
        let n = limit::most();
        for (k, hundredths) in self.pairs("--floor")? {
            for j in k / 1000..=n {
                t.limit((j - 1) * SMELTER, (hundredths * j).div_ceil(100), "supposed");
            }
        }
        for (k, hundredths) in self.pairs("--strip")? {
            for j in k / 1000..=n {
                let least = (hundredths * j).div_ceil(100).max(t.least(j * SMELTER - 1).unwrap());
                if let Some(area) = limit::boxed(j, least) {
                    t.add(supposed(area, j * SMELTER));
                }
            }
        }
        for (r, area) in self.pairs("--print")? {
            t.add(supposed(area, r));
        }
        t.tidy();
        t.check()?;
        Ok(t)
    }
    fn upto(&self) -> Result<u64, String> {
        self.get("--upto").map_or(Ok(60_000), rate)
    }
    fn unconfirmed(&self) -> bool {
        self.has("--unconfirmed")
    }
}

/// Copies worth looking at: with more, each would serve less than one smelter makes, or 1.2^c is hopeless.
fn copies(upto: u64) -> usize {
    (upto.div_ceil(SMELTER) as usize + 2).max(12)
}

/// (0, 3000], (3000, 4500] as "0-4.5": requests above the first number, up to the second.
fn join(v: &[Span]) -> String {
    let mut out: Vec<Span> = vec![];
    for &s in v {
        match out.last_mut() {
            Some(l) if l.hi == s.lo => l.hi = s.hi,
            _ => out.push(s),
        }
    }
    let more = if out.len() > 25 { format!(", .. ({} spans, the last ends at {})", out.len(), rate_text(out[out.len() - 1].hi)) } else { String::new() };
    if out.is_empty() {
        return "none".into();
    }
    out.iter().take(25).map(|s| format!("{}-{}", rate_text(s.lo), rate_text(s.hi))).collect::<Vec<_>>().join(", ") + &more
}

/// Neighbouring spans with the same line become one.
fn merged<T: PartialEq>(spans: Vec<(Span, T)>) -> Vec<(Span, T)> {
    let mut out: Vec<(Span, T)> = vec![];
    for (s, t) in spans {
        match out.last_mut() {
            Some((l, u)) if *u == t && l.hi == s.lo => l.hi = s.hi,
            _ => out.push((s, t)),
        }
    }
    out
}

fn cells(s: Span) -> String {
    format!("{} | {} | {}", rate_text(s.lo), rate_text(s.hi), s.hi.div_ceil(SMELTER))
}

fn win(args: &Args) -> Result<(), String> {
    let t = args.table(args.unconfirmed())?;
    let upto = args.upto()?;
    let d = Decider::new(&t, copies(upto));
    println!("above | up to (silicon/s) | smelters needed | copies x tiles | each serves up to | score | total cost | copies | area | c copies win if a print for w/c has <= t tiles (c: t)");
    let (mut certain, mut settled, mut several, mut open_one, mut none) = (vec![], vec![], vec![], vec![], vec![]);
    let mut lines = vec![];
    for s in d.spans(upto, copies(upto) as u64) {
        let Some(v) = d.verdict(s) else {
            none.push(s);
            continue;
        };
        if v.certain { certain.push(s) }
        if v.settled { settled.push(s) }
        if v.copies > 1 { several.push(s) } else if !v.certain { open_one.push(s) }
        let rivals: Vec<String> = v.rivals.iter().map(|r| format!("{}: {}", r.copies, r.tiles)).collect();
        lines.push((s, format!("{} x {} | {} | {} | {} | {} | {} | {}", v.copies, v.print.area, rate_text(v.print.rate), d.powers.show((v.copies, v.copies as u64 * v.print.area)),
            v.copies as u64 * v.print.cost, if v.certain { "certain" } else { "OPEN" }, if v.settled { "least" } else { "open" },
            if rivals.is_empty() { "-".into() } else { rivals.join("; ") })));
    }
    // A line changes where the number of smelters does, too.
    let lines = lines.into_iter().map(|(s, l)| (s, (s.hi.div_ceil(SMELTER), l))).collect();
    for (s, (_, l)) in merged(lines) {
        println!("{} | {l}", cells(s));
    }
    println!("number of copies certain: w = {}", join(&certain));
    println!("score certain too: w = {}", join(&settled));
    println!("one print wins now, but that is open: w = {}", join(&open_one));
    println!("several copies win among the known prints: w = {}", join(&several));
    if !none.is_empty() {
        println!("no known way: w = {}", join(&none));
    }
    Ok(())
}

/// For requests of which each span needs k smelters, with prints for them left out.
fn single(args: &Args) -> Result<(), String> {
    let t = args.table(args.unconfirmed())?;
    let upto = args.upto()?;
    let d = Decider::new(&t, copies(upto));
    println!("above | up to (silicon/s) | smelters needed | one print beats all known copies with at most (tiles) | and whatever is still open with at most | least possible | known");
    let lines = d.spans(upto, copies(upto) as u64).into_iter().map(|s| (s, (s.hi.div_ceil(SMELTER), format!("{} | {} | {} | {}", d.single(s), d.sure(s),
        d.least(s, 1).map_or("-".into(), |l| l.to_string()), d.known(s, 1).map_or("-".into(), |p| p.area.to_string()))))).collect();
    for (s, (_, l)) in merged(lines) {
        println!("{} | {l}", cells(s));
    }
    Ok(())
}

fn mixed(args: &Args) -> Result<(), String> {
    let t = args.table(args.unconfirmed())?;
    let upto = args.upto()?;
    let d = Decider::new(&t, copies(upto));
    let grid = t.known.iter().map(|p| p.rate).fold(upto, |mut a, mut b| {
        while b > 0 {
            (a, b) = (b, a % b);
        }
        a
    });
    let all = d.mixed(upto, grid);
    let (mut lines, mut better) = (vec![], vec![]);
    for (j, m) in all.iter().enumerate().skip(1) {
        let s = Span { lo: (j as u64 - 1) * grid, hi: j as u64 * grid };
        // Equal prints change only at whole thousandths, and c times a rate is a multiple of the grid.
        let (Some((c, p)), Some(m)) = (d.winner(s), m) else { continue };
        let equal = (c, c as u64 * p.area);
        if d.powers.order((m.0, m.1), equal).is_lt() {
            better.push(s);
            lines.push((s, format!("{c} x {}, {} | {:?}, {}", p.area, d.powers.show(equal), m.2, d.powers.show((m.0, m.1)))));
        }
    }
    println!("above | up to (silicon/s) | smelters needed | equal prints: copies x tiles, score | different ones: their tiles, score");
    for (s, l) in merged(lines) {
        println!("{} | {l}", cells(s));
    }
    println!("different sizes win: w = {}", join(&better));
    Ok(())
}

fn compare(args: &Args) -> Result<(), String> {
    let (without, with) = (args.table(false)?, args.table(true)?);
    let upto = args.upto()?;
    let (a, b) = (Decider::new(&without, copies(upto)), Decider::new(&with, copies(upto)));
    let name = |d: &Decider, v: &Verdict| format!("{} x {}, {}, {}", v.copies, v.print.area, d.powers.show((v.copies, v.copies as u64 * v.print.area)), if v.certain { "certain" } else { "open" });
    let (mut lines, mut other) = (vec![], vec![]);
    for s in b.spans(upto, copies(upto) as u64) {
        let (Some(x), Some(y)) = (a.verdict(s), b.verdict(s)) else { continue };
        if (x.copies, x.print.area, x.certain) != (y.copies, y.print.area, y.certain) {
            lines.push((s, format!("{} | {}", name(&a, &x), name(&b, &y))));
        }
        if x.copies != y.copies { other.push(s) }
    }
    println!("above | up to (silicon/s) | smelters needed | without: copies x tiles, score | with the unconfirmed prints");
    for (s, l) in merged(lines) {
        println!("{} | {l}", cells(s));
    }
    println!("another number of copies: w = {}", join(&other));
    Ok(())
}

fn main() {
    let args = Args(std::env::args().skip(1).collect());
    let r = match args.0.first().map(|s| s.as_str()) {
        Some("collect") => collect(&args),
        Some("win") => win(&args),
        Some("single") => single(&args),
        Some("mixed") => mixed(&args),
        Some("compare") => compare(&args),
        Some("limit") => {
            let k = limit::most();
            let t = Table::formulas();
            let d = Decider::new(&t, 40);
            // The most tiles for certain, at the start of each step.
            let full = (1..=k).rev().take_while(|&w| d.sure(Span { lo: (w - 1) * SMELTER, hi: w * SMELTER }) >= limit::SIDE * limit::SIDE).last().unwrap();
            println!("above {} silicon/s ({full} smelters or more) any one print that fits beats every number of copies", rate_text((full - 1) * SMELTER));
            println!("no print serves more than {} silicon/s ({k} smelters need {} tiles)", rate_text(k * SMELTER), limit::formula(k).unwrap().0);
            Ok(())
        }
        _ => Err(HELP.into()),
    };
    if let Err(e) = r {
        eprintln!("{e}");
        std::process::exit(1);
    }
}
