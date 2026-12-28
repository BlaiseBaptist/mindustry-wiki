use copies::{decide::*, limit, table::*};
use sim2::print::Print;
use std::collections::BTreeMap;
use std::process::Command;

const HELP: &str = "copies collect [--fetch] [--trust accepted|sampled|any] [--why] [--limits F] [--evidence F] [--out F]
    reads every branch claude/bend-* in this clone and writes the table (default table.txt)
copies win     [--table F] [--set k=AREA,..] [--low k=AREA,..] [--upto N] [--exact] [--long]
    the winner for every K, whether it is certain, and what would change it
copies single  [--table F] [--set ..] [--upto N]   the most tiles one print may have to beat several
copies mixed   [--table F] [--set ..] [--upto N]   prints of different sizes against equal ones
copies limit   the largest k that fits, and the formulas
  --strip k=600 supposes prints of 6.00 tiles a smelter from k on, --floor k=500 a limit of 5.00.
  --set gives k a known print of that area, --low another lower limit, --exact asks for c * k = K.";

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
/// lists the print's own under "print": {"ports": ..}, and those count.
fn inspect(p: &Print, text: &str) -> Result<(u64, (i32, i32), u32), String> {
    // k is what the print makes, not how many smelters stand in it: some may idle.
    let k = (p.want / 1.5).round() as u64;
    if k == 0 || (p.want - 1.5 * k as f64).abs() > 1e-6 || k > p.smelters() as u64 {
        return Err("it does not ask for a multiple of 1.5 silicon a second that its smelters can make".into());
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
    Ok((k, (w, h), p.cost()))
}

fn collect(args: &Args) -> Result<(), String> {
    if args.has("--fetch") {
        git(&["fetch", "-q", "origin", "+refs/heads/claude/bend-*:refs/remotes/origin/claude/bend-*"])?;
    }
    let trust = args.get("--trust").unwrap_or("sampled");
    let evidence: BTreeMap<String, (String, String)> =
        rows(args.get("--evidence").unwrap_or("evidence.txt"))?.into_iter().map(|r| (r[0].clone(), (r[1].clone(), r[2].clone()))).collect();
    let refs = String::from_utf8(git(&["for-each-ref", "--format=%(refname)", "refs/remotes/origin/claude/bend-*", "HEAD"])?).unwrap();
    let mut refs: Vec<&str> = refs.lines().collect();
    refs.insert(0, "HEAD");
    let mut seen: BTreeMap<String, (String, String)> = BTreeMap::new();
    for r in refs {
        for line in String::from_utf8_lossy(&git(&["ls-tree", "-r", "--full-tree", r])?).lines() {
            let (head, path) = line.split_once('\t').unwrap();
            let hash = head.split(' ').nth(2).unwrap()[..12].to_string();
            let wanted = path.ends_with(".json") && (path.contains("tests/fixtures/banks/") || path.contains("/prints/") || path.contains("/found/"));
            if wanted && !path.contains("rejected") {
                seen.entry(hash).or_insert((r.trim_start_matches("refs/remotes/origin/").into(), path.into()));
            }
        }
    }
    let (mut t, mut why) = Table::formulas();
    for r in rows(args.get("--limits").unwrap_or("limits.txt"))? {
        let (k, a): (usize, u64) = (r[0].parse().map_err(|_| "limits: k")?, r[1].parse().map_err(|_| "limits: area")?);
        if t.low[k].unwrap() < a {
            t.low[k] = Some(a);
            why[k] = r[2].clone();
        }
    }
    // A print for k + 1 serves k, so a limit for k holds for k + 1 too.
    for k in 2..t.low.len() {
        if t.low[k] < t.low[k - 1] {
            t.low[k] = t.low[k - 1];
            why[k] = why[k - 1].clone();
        }
    }
    let mut unlisted = vec![];
    for (hash, (branch, path)) in &seen {
        let text = String::from_utf8_lossy(&git(&["cat-file", "blob", hash])?).into_owned();
        let Ok(p) = Print::parse(&text) else { continue };
        if args.has("--why") {
            if let Err(e) = inspect(&p, &text) {
                println!("left out: {hash} {branch}:{path}: {e}");
            }
        }
        let Ok((k, (w, h), cost)) = inspect(&p, &text) else { continue };
        let k = k as usize;
        let area = (w * h) as u64;
        let (status, _) = evidence.get(hash).cloned().unwrap_or(("unlisted".into(), String::new()));
        if status == "unlisted" {
            unlisted.push((k, area, format!("{w}x{h} {hash} {branch}:{path}")));
        }
        let ok = match status.as_str() {
            "accepted" => true,
            "sampled" => trust != "accepted",
            "unlisted" => trust == "any",
            _ => false,
        };
        let known = Known { area, cost: cost as u64, note: format!("{w}x{h} {status} {hash} {}", path.rsplit('/').next().unwrap()) };
        // Least area, then cost, then the better evidence ("accepted" sorts first).
        let key = |p: &Known| (p.area, p.cost, p.note.split(' ').nth(1).unwrap().to_string());
        if ok && t.known[k].as_ref().is_none_or(|q| key(&known) < key(q)) {
            t.known[k] = Some(known);
        }
    }
    let out = args.get("--out").unwrap_or("table.txt");
    std::fs::write(out, t.write(&why)).map_err(|e| e.to_string())?;
    println!("{out}: known prints for {} sizes, limits up to k = {}", t.known.iter().flatten().count(), t.most());
    unlisted.sort();
    for (k, area, what) in unlisted {
        let best = t.known[k].as_ref().map(|p| p.area);
        if best.is_none_or(|b| area <= b) {
            println!("not in evidence.txt, no worse than the table: k = {k}, {area} tiles, {what}");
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
    fn pairs(&self, f: &str) -> Result<Vec<(usize, u64)>, String> {
        let one = |p: &str| p.split_once('=').and_then(|(k, a)| Some((k.parse().ok()?, a.parse().ok()?))).ok_or(format!("{f} {p}: expected k=AREA"));
        self.get(f).map_or(Ok(vec![]), |s| s.split(',').map(one).collect())
    }
    fn table(&self) -> Result<Table, String> {
        let file = self.get("--table").unwrap_or("table.txt");
        let mut t = Table::read(&std::fs::read_to_string(file).map_err(|e| format!("{file}: {e}"))?)?;
        for (k, a) in self.pairs("--low")? {
            t.low[k] = Some(a);
        }
        for (k, area) in self.pairs("--set")? {
            t.known[k] = Some(Known { area, cost: 0, note: "supposed".into() });
            t.low[k] = t.low[k].map(|l| l.min(area));
        }
        for (k, hundredths) in self.pairs("--floor")? {
            for j in k..=t.most() {
                t.low[j] = t.low[j].map(|l| l.max((hundredths * j as u64).div_ceil(100)));
            }
        }
        for (k, hundredths) in self.pairs("--strip")? {
            for j in k..=t.most() {
                let area = limit::boxed(j as u64, (hundredths * j as u64).div_ceil(100).max(t.low[j].unwrap_or(0)));
                if let Some(area) = area.filter(|&a| t.known[j].as_ref().is_none_or(|p| a < p.area)) {
                    t.known[j] = Some(Known { area, cost: 0, note: "supposed".into() });
                }
            }
        }
        Ok(t)
    }
    fn upto(&self, d: usize) -> Result<usize, String> {
        self.get("--upto").map_or(Ok(d), |s| s.parse().map_err(|_| "--upto: not a number".into()))
    }
}

/// 3,4,5,9 as "3-5,9".
fn spans(v: &[usize]) -> String {
    let mut out: Vec<(usize, usize)> = vec![];
    for &k in v {
        match out.last_mut() {
            Some(l) if l.1 + 1 == k => l.1 = k,
            _ => out.push((k, k)),
        }
    }
    let more = if out.len() > 40 { format!(",.. ({} in all, the last {})", v.len(), v[v.len() - 1]) } else { String::new() };
    out.truncate(40);
    out.iter().map(|&(a, b)| if a == b { a.to_string() } else { format!("{a}-{b}") }).collect::<Vec<_>>().join(",") + &more
}

fn win(args: &Args) -> Result<(), String> {
    let t = args.table()?;
    let n = args.upto(t.most())?;
    let d = Decider::new(&t, n, args.has("--exact"));
    let long = if args.has("--long") { n } else { 100 };
    println!("K | copies x k | tiles each | score | total cost | copies | area | c copies of k win if B(k) <= t (c: k: t)");
    let (mut certain, mut settled, mut several, mut none) = (vec![], vec![], vec![], vec![]);
    let mut open_one = vec![];
    for want in 1..=n {
        let Some(v) = d.verdict(want) else {
            none.push(want);
            continue;
        };
        if v.certain { certain.push(want) }
        if v.settled { settled.push(want) }
        if v.copies > 1 { several.push(want) } else if !v.certain { open_one.push(want) }
        if want <= long {
            let rivals: Vec<String> = v.rivals.iter().map(|r| format!("{}: {}: {}", r.copies, spans(&r.sizes), r.tiles)).collect();
            println!("{want} | {} x {} | {} | {} | {} | {} | {} | {}", v.copies, v.k, v.area, d.powers.show((v.copies, v.copies as u64 * v.area)), v.cost,
                if v.certain { "certain" } else { "OPEN" }, if v.settled { "least" } else { "open" },
                if rivals.is_empty() { "-".into() } else { rivals.join("; ") });
        }
    }
    println!("number of copies certain: K = {}", spans(&certain));
    println!("score certain too: K = {}", spans(&settled));
    println!("one print wins now, but that is open: K = {}", spans(&open_one));
    println!("several copies win among the known prints: K = {}", spans(&several));
    if !none.is_empty() {
        println!("no known way: K = {}", spans(&none));
    }
    Ok(())
}

fn single(args: &Args) -> Result<(), String> {
    let t = args.table()?;
    let n = args.upto(100)?;
    let d = Decider::new(&t, n, false);
    println!("K | one print beats all known copies with at most (tiles) | tiles a smelter | against | and whatever is still open with at most | tiles a smelter | L(K) | known");
    for want in 2..=n {
        let mut only = t.clone();
        for k in want..=t.most() {
            only.known[k] = None;
        }
        let e = Decider::new(&only, n, false);
        let (c, k) = e.winner(want).ok_or("no print")?;
        let (m, s) = (e.single(want).unwrap(), d.sure(want));
        println!("{want} | {m} | {}.{:02} | {c} x {k} | {s} | {}.{:02} | {}{}", m / want as u64, m * 100 / want as u64 % 100, s / want as u64, s * 100 / want as u64 % 100, t.low[want].map_or("-".into(), |l| l.to_string()),
            d.known(want, 1).map_or(String::new(), |(k, a)| format!(" | {a} (k = {k})")));
    }
    Ok(())
}

fn mixed(args: &Args) -> Result<(), String> {
    let t = args.table()?;
    let n = args.upto(100)?;
    let d = Decider::new(&t, n, false);
    let all = d.mixed(n);
    let mut better = vec![];
    println!("K where prints of different sizes score lower | equal: c x k, score | mixed: sizes, score");
    for want in 1..=n {
        let Some((c, k)) = d.winner(want) else { continue };
        let equal = (c, c as u64 * t.known[k].as_ref().unwrap().area);
        let m = all[want].as_ref().unwrap();
        if d.powers.order((m.0, m.1), equal).is_lt() {
            better.push(want);
            println!("{want} | {c} x {k}, {} | {:?}, {}", d.powers.show(equal), m.2, d.powers.show((m.0, m.1)));
        }
    }
    println!("mixed sizes win: K = {} of 1-{n}", spans(&better));
    Ok(())
}

fn main() {
    let args = Args(std::env::args().skip(1).collect());
    let r = match args.0.first().map(|s| s.as_str()) {
        Some("collect") => collect(&args),
        Some("win") => win(&args),
        Some("single") => single(&args),
        Some("mixed") => mixed(&args),
        Some("limit") => {
            let k = limit::most();
            let t = Table::formulas().0;
            let d = Decider::new(&t, k as usize, false);
            let full = (2..=k as usize).rev().take_while(|&w| d.sure(w) >= 128 * 128).last().unwrap();
            println!("from K = {full} on any one print that fits beats every number of copies");
            println!("by the formulas no print holds more than {k} smelters: k = {k} needs {:?} tiles, k = {} none", limit::formula(k), k + 1);
            Ok(())
        }
        _ => Err(HELP.into()),
    };
    if let Err(e) = r {
        eprintln!("{e}");
        std::process::exit(1);
    }
}
