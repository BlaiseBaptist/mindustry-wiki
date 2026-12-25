fn main() {
    let v: serde_json::Value = serde_json::from_slice(&std::fs::read(std::env::args().nth(1).unwrap()).unwrap()).unwrap();
    let plan = serde_json::from_value(v["plan"].clone()).unwrap();
    let opts = serde_json::from_value(v["opts"].clone()).unwrap();
    let out = blueprint::factory(&plan, &opts).unwrap().unwrap();
    println!("{} {}x{}", out.copies, out.lay.width, out.lay.height);
    let mut g = vec![vec!['.'; out.lay.width as usize]; out.lay.height as usize];
    for t in &out.lay.tiles { let a = (t.size - 1) / 2; let c = match t.block.as_str() { "unloader" => 'u', "vault" => 'V', "power-node" => 'n', "bridge-conveyor" => 'b', "phase-conveyor" => 'p', "bridge-conduit" => 'B', "liquid-router" => 'r', "pulse-conduit" => '|', "titanium-conveyor" | "conveyor" => ['>', '^', '<', 'v'][t.rot as usize], b => b.chars().next().unwrap().to_ascii_uppercase() };
        for x in 0..t.size { for y in 0..t.size { g[(t.y - a + y) as usize][(t.x - a + x) as usize] = c; } } }
    for (y, r) in g.iter().enumerate().rev() { println!("{y:2} {}", r.iter().collect::<String>()); }
}
