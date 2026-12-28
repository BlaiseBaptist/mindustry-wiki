//! sim2 run [options] design.json...      measure like tests/model-banks.mjs (default 1200 s)
//! sim2 forever [options] design.json...  find the repeating state (Nominal timing, exact feeds)
//! sim2 cases [options] design.json...    write cases for game/Compare.java
//! sim2 fuzz [options]                    the same for random prints (--seed, --count)
//! sim2 show [options] cases.txt NAME T   print the state after tick T of a case
//! sim2 speed [options] design.json...    ticks a second
//! Options: --seconds N, --ticks N, --timing float|nominal, --feed float|exact, --via direct|belt,
//! --supply F, --neighbors placed|reversed|SEED, --json, --wide
use sim2::print::{item_name, Print};
use sim2::*;
use std::fmt::Write;

mod cases;

fn main() {
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    if args.is_empty() {
        return eprintln!("{}", include_str!("main.rs").lines().take_while(|l| l.starts_with("//!")).map(|l| &l[3..]).collect::<Vec<_>>().join("\n"));
    }
    let command = args.remove(0);
    let mut o = Options::default();
    let (mut seconds, mut ticks, mut json, mut seed, mut count, mut wide) = (1200, None, false, 1, 100, false);
    let mut files = vec![];
    let mut it = args.into_iter();
    while let Some(a) = it.next() {
        let mut value = || it.next().unwrap_or_else(|| die(&format!("{a} needs a value")));
        match a.as_str() {
            "--seconds" => seconds = number(&value()),
            "--ticks" => ticks = Some(number(&value())),
            "--seed" => seed = number(&value()),
            "--count" => count = number(&value()),
            "--supply" => o.supply = value().parse().unwrap_or_else(|_| die("bad --supply")),
            "--timing" => o.timing = if value() == "nominal" { Timing::Nominal } else { Timing::Float },
            "--feed" => o.feed = if value() == "float" { FeedCount::Float } else { FeedCount::Exact },
            "--via" => o.via = if value() == "belt" { Via::Belt } else { Via::Direct },
            "--neighbors" => {
                o.neighbors = match value().as_str() {
                    "placed" => Neighbors::Placed,
                    "reversed" => Neighbors::Reversed,
                    n => Neighbors::Shuffled(number(n)),
                }
            }
            "--json" => json = true,
            "--wide" => wide = true,
            _ if a.starts_with("--") => die(&format!("unknown option {a}")),
            _ => files.push(a),
        }
    }
    match command.as_str() {
        "run" | "forever" | "speed" => {
            let mut bad = false;
            for f in &files {
                let result = load(f).and_then(|p| match command.as_str() {
                    "run" => run(f, &p, &o, seconds, json),
                    "speed" => speed(&p, &o, ticks.unwrap_or(5_000_000)),
                    _ => forever(f, &p, &o, ticks.unwrap_or(4_000_000)),
                });
                match result {
                    Ok(ok) => bad |= !ok,
                    Err(e) => {
                        println!("{f}: error: {e}");
                        bad = true;
                    }
                }
            }
            std::process::exit(bad as i32);
        }
        "cases" => {
            for f in &files {
                let p = load(f).unwrap_or_else(|e| die(&e));
                match p.site(&o) {
                    Ok((site, _)) => print!("{}", cases::write(f, &site, &o, ticks.unwrap_or(3000))),
                    Err(e) => eprintln!("{f}: skipped: {e}"),
                }
            }
        }
        "fuzz" => {
            for n in seed..seed + count {
                let site = cases::random(n, wide);
                print!("{}", cases::write(&format!("fuzz-{n}{}", if wide { "-wide" } else { "" }), &site, &o, ticks.unwrap_or(1500)));
            }
        }
        "show" => print!("{}", cases::show(&std::fs::read_to_string(&files[0]).unwrap(), &files[1], number(&files[2]))),
        _ => die(&format!("unknown command {command}")),
    }
}

fn die(text: &str) -> ! {
    eprintln!("{text}");
    std::process::exit(2)
}
fn number(s: &str) -> u64 {
    s.parse().unwrap_or_else(|_| die(&format!("not a number: {s}")))
}
fn load(f: &str) -> Result<Print, String> {
    Print::parse(&std::fs::read_to_string(f).map_err(|e| e.to_string())?)
}

fn run(f: &str, p: &Print, o: &Options, seconds: u64, json: bool) -> Result<bool, String> {
    let r = p.measure(o, seconds)?;
    let list = |v: &[f64]| v.iter().map(|x| format!("{x:.4}")).collect::<Vec<_>>().join(", ");
    let ((w, h), cost) = (p.size(), p.cost());
    if json {
        let quoted = |s: &str| format!("\"{}\"", s.replace('\\', "\\\\").replace('"', "\\\""));
        let inlets: Vec<String> = r.inlets.iter().map(|i| format!("{{\"item\":\"{}\",\"asked\":{},\"fed\":{:.4}}}", item_name(i.0), i.1, i.2)).collect();
        println!("{{\"file\":{},\"name\":{},\"status\":\"{}\",\"width\":{w},\"height\":{h},\"cost\":{cost},\"rate\":{:.4},\"want\":{},\"outlets\":[{}],\"smelters\":[{}],\"inlets\":[{}],\"problems\":[{}]}}",
            quoted(f), quoted(&p.name), r.status, r.rate, p.want, list(&r.outlets), list(&r.smelters), inlets.join(","),
            r.problems.iter().map(|s| quoted(s)).collect::<Vec<_>>().join(","));
    } else {
        let mut s = format!("{f}: {}, {:.4} silicon/s (want {}), {w}x{h}, cost {cost}\n", r.status, r.rate, p.want);
        writeln!(s, "  smelters {}   outlets {}", list(&r.smelters), list(&r.outlets)).unwrap();
        for i in &r.inlets {
            writeln!(s, "  inlet {}: {:.4}/s of {}", item_name(i.0), i.2, i.1).unwrap();
        }
        r.problems.iter().for_each(|x| writeln!(s, "  problem: {x}").unwrap());
        print!("{s}");
    }
    Ok(r.status == "ok")
}

fn forever(f: &str, p: &Print, o: &Options, limit: u64) -> Result<bool, String> {
    let r = p.forever(o, limit)?;
    println!("{f}: {} for ever (Nominal): from tick {} every {} ticks crafts {:?}, silicon out {}, fed {:?}{}",
        if r.full() { "FULL SPEED" } else { "not full speed" }, r.start, r.ticks, r.crafts, r.silicon, r.fed,
        if r.foreign { ", coal or sand got out" } else { "" });
    Ok(r.full())
}

fn speed(p: &Print, o: &Options, ticks: u64) -> Result<bool, String> {
    let mut w = p.world(o)?;
    let t = std::time::Instant::now();
    (0..ticks).for_each(|_| w.tick());
    println!("{}: {:.2} million ticks/s, {} silicon", p.name, ticks as f64 / t.elapsed().as_secs_f64() / 1e6, w.delivered(SILICON));
    Ok(true)
}
