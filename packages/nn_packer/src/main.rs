//! CLI benchmark & evolutionary NN trainer for `nn_packer`.

use std::env;
use std::fs;
use std::time::Instant;

use nn_packer::json::{json_escape, parse_json, JsonVal};
use nn_packer::nn::PolicyValueNet;
use nn_packer::packer::{pack_factory, PackConfig};
use nn_packer::types::FactoryInput;

struct BenchCase {
    name: String,
    fed: FactoryInput,
    cur_area: i32,
    cur_is_hub: bool,
    m_area: i32,
}

fn load_cases(path: &str) -> Vec<BenchCase> {
    let raw = fs::read_to_string(path).expect("failed to read cases json");
    let val = parse_json(&raw).expect("failed to parse cases json");
    let arr = val.as_arr().expect("cases json must be array");
    let mut out = Vec::new();
    for item in arr {
        let name = item.get("name").and_then(JsonVal::as_str).unwrap().to_string();
        let fed = FactoryInput::from_json_val(item).expect("bad fed");
        let cur_area = item
            .get("curTotArea")
            .and_then(JsonVal::as_f64)
            .unwrap_or(0.0) as i32;
        let cur_is_hub = item
            .get("hasVault")
            .and_then(JsonVal::as_bool)
            .unwrap_or(false);
        let m_area: i32 = fed.stages.iter().map(|st| st.size * st.size * st.count as i32).sum();
        out.push(BenchCase {
            name,
            fed,
            cur_area,
            cur_is_hub,
            m_area,
        });
    }
    out
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let cases_path = args
        .get(1)
        .filter(|a| !a.starts_with("--"))
        .map(|s| s.as_str())
        .unwrap_or("/tmp/nn_packer_bench/fed_cases.json");
    let out_path = args
        .get(2)
        .filter(|a| !a.starts_with("--"))
        .map(|s| s.as_str())
        .unwrap_or("/tmp/nn_packer_bench/rust_out.json");

    let cases = load_cases(cases_path);
    let net = PolicyValueNet::default_net();
    let cfg = PackConfig::default();

    let mut json_entries: Vec<String> = Vec::new();
    let mut tot_cur = 0i32;
    let mut tot_new = 0i32;
    let mut hub_cur = 0i32;
    let mut hub_new = 0i32;
    let mut failed = 0usize;

    let t_all = Instant::now();
    println!(
        "{:<22} {:>6} {:>9} {:>6} {:>7} {:>4} {:>7}",
        "CASE", "CUR", "NEW", "AREA", "DELTA", "PH", "MS"
    );
    for c in &cases {
        let t0 = Instant::now();
        let res = pack_factory(&c.fed, &net, &cfg);
        let ms = t0.elapsed().as_millis() as u64;
        if let Some(lay) = res {
            let area = lay.area();
            let pct = (c.cur_area - area) as f64 / c.cur_area.max(1) as f64 * 100.0;
            println!(
                "{:<22} {:>6} {:>4}x{:<4} {:>6} {:>+6.1}% {:>4} {:>5}ms  (mArea={}{})",
                c.name,
                c.cur_area,
                lay.width,
                lay.height,
                area,
                pct,
                lay.phase_count,
                ms,
                c.m_area,
                if c.cur_is_hub { " HUB" } else { "" }
            );
            tot_cur += c.cur_area;
            tot_new += area;
            if c.cur_is_hub {
                hub_cur += c.cur_area;
                hub_new += area;
            }
            json_entries.push(format!("{}:{}", json_escape(&c.name), lay.to_json(Some(ms))));
        } else {
            failed += 1;
            println!("{:<22} {:>6}    FAILED  {:>5}ms", c.name, c.cur_area, ms);
            json_entries.push(format!("{}:null", json_escape(&c.name)));
        }
    }

    let tot_pct = (tot_cur - tot_new) as f64 / tot_cur.max(1) as f64 * 100.0;
    let hub_pct = (hub_cur - hub_new) as f64 / hub_cur.max(1) as f64 * 100.0;
    println!("---------------------------------------------------------------------");
    println!(
        "ALL 16: cur={} new={} ({:+.1}%) | HUB(v=Y): cur={} new={} ({:+.1}%) | failed={} | total={}ms",
        tot_cur,
        tot_new,
        tot_pct,
        hub_cur,
        hub_new,
        hub_pct,
        failed,
        t_all.elapsed().as_millis()
    );

    let out_json = format!("{{{}}}", json_entries.join(","));
    fs::write(out_path, out_json).expect("failed to write output json");
}
