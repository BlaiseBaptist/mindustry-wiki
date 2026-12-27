//! topic <pictures.txt> <outdir>: converts each picture block to the exact text form (wired).
use fable_whole::layout::Layout;
use fable_whole::power;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let text = std::fs::read_to_string(&a[1]).unwrap();
    let mut name = String::new(); let mut rows: Vec<String> = vec![];
    let mut flush = |name: &str, rows: &mut Vec<String>| {
        if rows.is_empty() { return; }
        let r: Vec<&str> = rows.iter().map(|s| s.as_str()).collect();
        let mut l = Layout::parse(&r, true);
        power::wire(&mut l);
        let file = format!("{}/{}.txt", a[2], name.split_whitespace().collect::<Vec<_>>().join("-"));
        std::fs::write(&file, l.to_text()).unwrap(); println!("{file}");
        rows.clear();
    };
    for line in text.lines() {
        if let Some(n) = line.strip_prefix('#') { flush(&name, &mut rows); name = n.trim().to_string(); }
        else if line.trim().is_empty() { flush(&name, &mut rows); } else { rows.push(line.to_string()); }
    }
    flush(&name, &mut rows);
}
