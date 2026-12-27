mod sim;
mod trace;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    match args.get(1).map(|s| s.as_str()) {
        Some("validate") => {
            let path = args.get(2).map(|s| s.as_str()).unwrap_or("../../tests/fixtures/traces/silicon.json");
            let (ok, total, notes) = trace::validate(path, true);
            for n in notes {
                println!("{n}");
            }
            println!("VALIDATE {ok}/{total} traces match bit for bit");
        }
        _ => eprintln!("usage: pattern validate [fixture]"),
    }
}
