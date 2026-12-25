//! Dense production shelves for the stock T5 tree. Positions are the lower
//! left corners of the machines. Reuse the tree's port, bridge and power passes.
use super::*;

#[derive(Clone, Copy, Debug)]
pub(super) struct Shelf {
    pub phase: i32,
    pub surge: i32,
    pub silicon: i32,
    pub trunk: i32,
}

impl Shelf {
    fn compact_compressors(pk: &mut Pack, x:i32, t4:usize, t5:usize){
        pk.cold(x+5,0,U,90.,"oil");
        for y in 1..=3 {pk.p("liquid-router",x+5,y);}
        for dx in 1..=8 {if dx!=5{pk.p("liquid-router",x+dx,3);}}
        let mut lo=vec![];
        for dx in [3,6] {
            lo.push(pk.machine("plastanium-compressor",x+dx,1));
            pk.inlet("titanium",2.,x+dx,0,U);
        }
        let mut hi=vec![];
        for dx in [1,4,7] {
            hi.push(pk.machine("plastanium-compressor",x+dx,4));
            if dx!=1 {pk.unload(x+dx-1,4,Some("titanium"));}
        }
        pk.raw(hi[0],"titanium",6.);
        pk.send(&hi,t4,"plastanium");
        pk.send(&lo,t5,"plastanium");
    }
    // One bank per 300 s: south oil + titanium, a vault for smelting and
    // weaving, one for alloy, and one for the two reconstructor silicon feeds.
    pub(super) fn place(self, pk: &mut Pack, x: i32, t4: usize, t5: usize, bank_rate: f64) {
        let Self {phase:p, surge:a, silicon:s, ..} = self;
        if p < 12 { Self::compact_compressors(pk,x,t4,t5); }else{
        let comp = pk.compressors(x, 2);
        pk.send(&comp[0], t4, "plastanium");
        pk.send(&comp[1], t5, "plastanium");
        }
        let bank = pk.put("vault", x + 4, p, 3, 0, None, false);
        let surge = pk.put("vault", x + 4, a, 3, 0, None, false);
        let silicon = pk.put("vault", x + 4, s, 3, 0, None, false);
        let mut smelt = vec![];
        let mut weave = vec![];
        let mut alloy = vec![];
        for left in [true,false] {
            let side = x + if left {1} else {8};
            let seam = x + if left {3} else {7};
            let mut si = vec![];
            for dy in [-1,2] {
                smelt.push(pk.machine("silicon-smelter",side,p+dy));
                pk.unload(seam,p+dy.max(0),None);
                si.push(pk.machine("silicon-smelter",side,s+dy));
                pk.unload(seam,s+dy.max(0),None);
            }
            let col = x + if left {3} else {6};
            let tap = x + if left {4} else {6};
            weave.push(pk.machine("phase-weaver",col,p-3));
            pk.unload(tap,p-1,None);
            if left {
                weave.push(pk.machine("phase-weaver",col,p+4));
                pk.unload(tap,p+3,None);
            }
            let si_y = if s < 25 || !left { s + 4 } else { s - 3 };
            let si_uy = if s < 25 || !left { s + 3 } else { s - 1 };
            si.push(pk.machine("silicon-smelter", col, si_y));
            pk.unload(tap, si_uy, None);
            pk.send(&si,if left {t4} else {t5},"silicon");
            alloy.push(pk.machine("surge-smelter",x+if left {0} else {8},a));
            pk.unload(seam,a,None);
            pk.unload(seam,a+2,None);
        }
        alloy.push(pk.machine("surge-smelter", x + if a < 20 { 5 } else { 4 }, a - 4));
        pk.unload(x + if a < 20 { 5 } else { 4 }, a - 1, None);
        pk.unload(x + 6, a - 1, None);
        pk.send(&smelt,surge,"silicon");
        pk.send(&weave,t5,"phase-fabric");
        pk.send(&alloy,t5,"surge-alloy");
        pk.raw(bank,"coal",6.);
        pk.raw(bank,"thorium",bank_rate*1400.);
        pk.raw(bank,"sand",71./3.);
        pk.raw(surge,"copper",bank_rate*1500.);
        pk.raw(surge,"lead",7.);
        pk.raw(surge,"titanium",3.5);
        pk.raw(silicon,"coal",9.);
        pk.raw(silicon,"sand",18.);
    }
}

/// 10-wide dense bank (`x..x+10`, `y=0..=25`).
#[cfg(test)]
pub(super) fn place_10w(pk: &mut Pack, x: i32, t4: usize, t5: usize, bank_rate: f64) {
    // y=0..=5: 5 plastanium-compressors + oil manifold
    pk.cold(x + 5, 0, U, 90.0, "oil");
    for y in 1..=3 {
        pk.p("liquid-router", x + 5, y);
    }
    for dx in 1..=8 {
        if dx != 5 {
            pk.p("liquid-router", x + dx, 3);
        }
    }
    let mut lo = vec![];
    for (dx, tx) in [(2, 2), (6, 7)] {
        lo.push(pk.machine("plastanium-compressor", x + dx, 1));
        pk.inlet("titanium", 2.0, x + tx, 0, U);
    }
    let mut hi = vec![];
    for dx in [1, 4, 7] {
        hi.push(pk.machine("plastanium-compressor", x + dx, 4));
        if dx != 1 {
            pk.unload(x + dx - 1, 4, Some("titanium"));
        }
    }
    pk.raw(hi[0], "titanium", 6.0);
    pk.send(&hi, t4, "plastanium");
    pk.send(&lo, t5, "plastanium");

    // y=7..=14: phase vault + 3 phase-weavers + 4 silicon-smelters (for surge)
    let bank = pk.put("vault", x + 3, 9, 3, 0, None, false);
    let mut smelt = vec![];
    for (sx, ux) in [(0, 2), (7, 6)] {
        for (sy, uy) in [(7, 9), (9, 10)] {
            smelt.push(pk.machine("silicon-smelter", x + sx, sy));
            pk.unload(x + ux, uy, None);
        }
    }
    let mut weave = vec![];
    weave.push(pk.machine("phase-weaver", x + 1, 12));
    pk.unload(x + 2, 11, None);
    weave.push(pk.machine("phase-weaver", x + 3, 13));
    pk.unload(x + 3, 12, None);
    weave.push(pk.machine("phase-weaver", x + 5, 13));
    pk.unload(x + 5, 12, None);

    // y=15..=22: surge vault + 3 surge-smelters
    let surge = pk.put("vault", x + 3, 15, 3, 0, None, false);
    let mut alloy = vec![];
    alloy.push(pk.machine("surge-smelter", x + 0, 18));
    pk.unload(x + 3, 18, None);
    alloy.push(pk.machine("surge-smelter", x + 7, 18));
    pk.unload(x + 6, 18, None);
    alloy.push(pk.machine("surge-smelter", x + 3, 20));
    pk.unload(x + 4, 19, None);

    // y=22..=29: silicon vault + 6 silicon-smelters (3 to T4, 3 to T5)
    let silicon = pk.put("vault", x + 3, 24, 3, 0, None, false);
    let mut si_t4 = vec![];
    for (sy, uy) in [(23, 24), (26, 26)] {
        si_t4.push(pk.machine("silicon-smelter", x + 0, sy));
        pk.unload(x + 2, uy, None);
    }
    si_t4.push(pk.machine("silicon-smelter", x + 2, 28));
    pk.unload(x + 3, 27, None);

    let mut si_t5 = vec![];
    for (sy, uy) in [(23, 24), (26, 26)] {
        si_t5.push(pk.machine("silicon-smelter", x + 7, sy));
        pk.unload(x + 6, uy, None);
    }
    si_t5.push(pk.machine("silicon-smelter", x + 5, 28));
    pk.unload(x + 5, 27, None);

    pk.send(&si_t4, t4, "silicon");
    pk.send(&si_t5, t5, "silicon");
    pk.send(&smelt, surge, "silicon");
    pk.send(&weave, t5, "phase-fabric");
    pk.send(&alloy, t5, "surge-alloy");

    pk.raw(bank, "coal", 6.0);
    pk.raw(bank, "thorium", bank_rate * 1400.0);
    pk.raw(bank, "sand", 71.0 / 3.0);
    pk.raw(surge, "copper", bank_rate * 1500.0);
    pk.raw(surge, "lead", 7.0);
    pk.raw(surge, "titanium", 3.5);
    pk.raw(silicon, "coal", 9.0);
    pk.raw(silicon, "sand", 18.0);
}

#[cfg(test)]
pub(super) fn pack_10w(fed: &Fed) -> Option<Lay> {
    if fed.why.truthy() || fed.products.len() != 1 {
        return None;
    }
    let (res, product) = fed.products.iter().next().map(|(k, v)| (k.clone(), v.clone()))?;
    let chain = fed.stages.last()?.lane.clone()?;
    if product.kind != "unit"
        || chain.len() != 5
        || fed.stages.iter().any(|s| s.needs_erekir || s.generation.truthy() || s.random)
    {
        return None;
    }
    let upgrades = [
        "additive-reconstructor",
        "multiplicative-reconstructor",
        "exponential-reconstructor",
        "tetrative-reconstructor",
    ];
    if !["ground-factory", "air-factory", "naval-factory"].contains(&chain[0].block.as_str())
        || chain
            .iter()
            .enumerate()
            .any(|(i, s)| s.needs_erekir || (i > 0 && upgrades.get(i - 1).is_none_or(|u| s.block != *u)))
    {
        return None;
    }
    let mut stock: Vec<String> = fed.stages[..fed.stages.len() - 1]
        .iter()
        .map(|s| s.block.clone())
        .collect();
    js::sort_strings(&mut stock);
    if stock.join(",") != "graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter" {
        return None;
    }
    let count = |s: &Stage| (product.rate / unit_capacity(s) - 1e-9).ceil();
    let banks = (product.rate * 300.0 - 1e-9).ceil() as i32;
    let supported = ["reign", "toxopid", "corvus", "eclipse", "oct", "omura", "navanax"].contains(&res.as_str());
    if !(3..=5).contains(&banks) || count(&chain[4]) > banks as f64 || !supported {
        return None;
    }
    let split = banks >= 4 && ["scepter", "arkyid", "vela"].contains(&chain[3].out.as_str());
    let risso = chain[0].inputs.get("metaglass").is_some_and(|v| v.truthy());
    let y_starter = 30;
    let trunk_y = if risso { y_starter + 8 } else { y_starter + 6 };
    let t4_y = trunk_y + 3;
    let t5_y = if split { t4_y + 10 } else { t4_y + 7 };

    let mut pk = Pack {
        chain: chain.clone(),
        product_rate: product.rate,
        product_kind: product.kind.clone(),
        product_at_least: product.at_least,
        product_naval: product.naval,
        tiles: vec![],
        occ: HashSet::new(),
        powered: vec![],
        outlets: vec![],
        items: IndexMap::new(),
        liquids: IndexMap::new(),
        width: 0,
        height: 0,
        valid: true,
        jobs: vec![],
        to_starters: false,
        trunk_y,
        no_right_edge: false,
        rush: vec![],
        stuck: None,
        edge_reach: false,
    };

    let bank_rate = product.rate / banks as f64;
    let mut branches: HashMap<i32, usize> = HashMap::new();
    let _bridge = |pk: &mut Pack, x: i32, y: i32, dx: i32, dy: i32| {
        pk.put(
            "bridge-conduit",
            x,
            y,
            1,
            U,
            Some(Config {
                point: Some([dx, dy]),
                ..Default::default()
            }),
            false,
        );
    };

    for j in 0..banks {
        let x = 11 * j;
        let shared = split && (j < 2 || j >= banks - 2);
        let tx = if shared {
            if j < 2 { 10 } else { 11 * (banks - 1) - 1 }
        } else {
            x + 4
        };
        let t5 = pk.unit(4, x, t5_y, U);
        if let std::collections::hash_map::Entry::Vacant(e) = branches.entry(tx) {
            let t4 = pk.unit(3, tx - 3, t4_y, U);
            e.insert(t4);
            pk.raw(t4, "titanium", if shared { 7.0 } else { 5.0 });
            if shared {
                pk.put("payload-router", tx - 1, t5_y - 3, 3, 0, None, false);
            }
        }
        let t4 = branches[&tx];
        if !shared {
            pk.cold(x + 10, t5_y + 8, 3, 270.0, "cryofluid");
            pk.p("liquid-router", x + 9, t5_y + 7);
            for y in (t5_y - 1)..=(t5_y + 7) {
                pk.p("liquid-router", x + 10, y);
            }
            pk.p("liquid-router", x + 9, t5_y - 1);
            pk.p("liquid-router", x + 8, t5_y - 1);
        } else {
            // Two T5s share one T4: each T5 gets a dedicated 210/s conduit.
            let cx = if j % 2 == 0 { x + 9 } else { x + 10 };
            pk.cold(cx, t5_y + 8, 3, 210.0, "cryofluid");
            pk.p("liquid-router", cx, t5_y + 7);
            if j == 1 || j == banks - 1 {
                for y in (t5_y - 3)..=(t5_y + 6) {
                    pk.p("liquid-router", cx, y);
                }
                let target_x = tx + 2;
                let (lo_x, hi_x) = if cx < target_x { (cx + 1, target_x) } else { (target_x, cx - 1) };
                for rx in lo_x..=hi_x {
                    pk.p("liquid-router", rx, t5_y - 3);
                }
            }
        }
        place_10w(&mut pk, x, t4, t5, bank_rate);
    }

    // Starter strip (T1–T3) at y = y_starter..trunk_y
    pk.to_starters = true;
    let shift = 5 * (banks - 5);
    let reach = if split {
        6
    } else if banks == 5 {
        7
    } else if banks == 4 {
        5
    } else {
        4
    };
    let trunk_center = 25 + shift;
    pk.trunk(trunk_center, trunk_y, reach, &|i| {
        if split {
            i == 0 || i == 5
        } else if banks == 5 {
            i == 0 || i == 4 || i == 7
        } else {
            i == 0 || i == 4
        }
    });

    let sy = y_starter;
    let c0_unit = chain[0].unit_config.clone();
    pk.unit(0, 15 + shift, sy, R);
    let u1 = pk.unit(1, 18 + shift, sy, R);
    let u2 = pk.unit(2, 21 + shift, sy, U);
    let lower = pk.put("vault", 11 + shift, sy, 3, 0, None, false);
    pk.unload(14 + shift, sy + 1, None);
    let m0 = pk.machine("silicon-smelter", 11 + shift, sy + 3);
    pk.raw(m0, "coal", 1.5);
    pk.raw(m0, "sand", 3.0);
    let nova = c0_unit.as_deref() == Some("nova");
    for k in chain[0].inputs.keys() {
        if k != "silicon" && k != "metaglass" {
            pk.raw(lower, k, if nova { 2.0 } else { 1.0 });
        }
    }
    if nova {
        let sm = pk.machine("silicon-smelter", 9 + shift, sy);
        pk.raw(sm, "coal", 1.5);
        pk.raw(sm, "sand", 3.0);
    }
    let extra = pk.put("vault", 30 + shift, sy, 3, 0, None, false);
    pk.raw(extra, "coal", 9.0);
    pk.raw(extra, "sand", 13.0);
    let mut front = vec![];
    for (fx, ux) in [(27, 29), (34, 33)] {
        for (fy, uy) in [(sy, sy + 1), (sy + 2, sy + 2)] {
            front.push(pk.machine("silicon-smelter", fx + shift, fy));
            pk.unload(ux + shift, uy, None);
        }
    }
    let mut press = vec![];
    for k in 0..2 {
        press.push(pk.machine("graphite-press", 37 + shift, sy + 3 * k));
        pk.raw(press[k as usize], "coal", 4.0 / 3.0);
    }
    pk.send(&press, u1, "graphite");
    let last = front.pop()?;
    pk.send(&[last], u1, "silicon");
    pk.send(&front, u2, "silicon");
    let kiln = pk.machine("kiln", 15 + shift, sy + 3);
    pk.raw(kiln, "sand", 2.0);
    pk.raw(kiln, "lead", 2.0);
    pk.send(&[kiln], u2, "metaglass");
    pk.raw(u2, "titanium", 2.7);
    if risso {
        let k = pk.machine("kiln", 9 + shift, sy);
        pk.raw(k, "sand", 2.0);
        pk.raw(k, "lead", 2.0);
        pk.unit(0, 18 + shift, sy + 5, U);
        let more = pk.machine("silicon-smelter", 16 + shift, sy + 5);
        let glass = pk.machine("kiln", 19 + shift, sy + 5);
        pk.raw(more, "sand", 3.0);
        pk.raw(more, "coal", 1.5);
        pk.raw(glass, "sand", 2.0);
        pk.raw(glass, "lead", 2.0);
    }

    if !pk.valid {
        return None;
    }
    if !wire_unit_banks(&mut pk, &chain, fed, false, false) {
        return None;
    }
    #[cfg(test)]
    if !pk.valid {
        eprintln!("cryo_3bank post-cryo invalid");
    }
    // Keep T5 unit exits clear of power-nodes above the reconstructors.
    for j in 0..3 {
        for ix in (12 * j + 2)..=(12 * j + 8) {
            for iy in (trunk_y + 19)..64 {
                pk.occ.insert(cell(ix, iy));
            }
        }
    }
    finish_pack(pk, res, product.rate)
}

/// 12-wide T5 strip with compact 5-row starter (`trunk = 33..=35`, `H = 52..=54`).
pub(super) fn pack_12w_compact(fed: &Fed, shelf: Shelf) -> Option<Lay> {
    if fed.why.truthy() || fed.products.len() != 1 {
        return None;
    }
    let (res, product) = fed.products.iter().next().map(|(k, v)| (k.clone(), v.clone()))?;
    let chain = fed.stages.last()?.lane.clone()?;
    if product.kind != "unit"
        || chain.len() != 5
        || fed.stages.iter().any(|s| s.needs_erekir || s.generation.truthy() || s.random)
    {
        return None;
    }
    let upgrades = [
        "additive-reconstructor",
        "multiplicative-reconstructor",
        "exponential-reconstructor",
        "tetrative-reconstructor",
    ];
    if !["ground-factory", "air-factory", "naval-factory"].contains(&chain[0].block.as_str())
        || chain
            .iter()
            .enumerate()
            .any(|(i, s)| s.needs_erekir || (i > 0 && upgrades.get(i - 1).is_none_or(|u| s.block != *u)))
    {
        return None;
    }
    let mut stock: Vec<String> = fed.stages[..fed.stages.len() - 1]
        .iter()
        .map(|s| s.block.clone())
        .collect();
    js::sort_strings(&mut stock);
    if stock.join(",") != "graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter" {
        return None;
    }
    let count = |s: &Stage| (product.rate / unit_capacity(s) - 1e-9).ceil();
    let banks = (product.rate * 300.0 - 1e-9).ceil() as i32;
    let supported = ["reign", "toxopid", "corvus", "eclipse", "oct", "omura", "navanax"].contains(&res.as_str());
    if !(3..=5).contains(&banks) || count(&chain[4]) > banks as f64 || !supported {
        return None;
    }
    let split = banks >= 4 && ["scepter", "arkyid", "vela"].contains(&chain[3].out.as_str());
    let bank_rate = product.rate / banks as f64;
    let trunk_y = shelf.trunk;
    let mut pk = Pack {
        chain: chain.clone(),
        product_rate: product.rate,
        product_kind: product.kind.clone(),
        product_at_least: product.at_least,
        product_naval: product.naval,
        tiles: vec![],
        occ: HashSet::new(),
        powered: vec![],
        outlets: vec![],
        items: IndexMap::new(),
        liquids: IndexMap::new(),
        width: 0,
        height: 0,
        valid: true,
        jobs: vec![],
        to_starters: false,
        trunk_y,
        no_right_edge: false,
        rush: vec![],
        stuck: None,
        edge_reach: false,
    };
    let mut branches: HashMap<i32, usize> = HashMap::new();
    for j in 0..banks {
        let x = 12 * j;
        let shared = split && (j < 2 || j >= banks - 2);
        let tx = if shared {
            if j < 2 { 11 } else { 12 * (banks - 1) - 1 }
        } else {
            x + 5
        };
        let t5 = pk.unit(4, x + 1, trunk_y + 10, U);
        if let std::collections::hash_map::Entry::Vacant(e) = branches.entry(tx) {
            let t4 = pk.unit(3, tx - 3, trunk_y + 3, U);
            e.insert(t4);
            pk.raw(t4, "titanium", if shared { 7.0 } else { 5.0 });
            if shared {
                pk.put("payload-router", tx - 1, trunk_y + 10, 3, 0, None, false);
            }
        }
        let t4 = branches[&tx];
        let short_riser = shared && (j == 0 || j == banks - 2);
        pk.cold(
            x + if shared { 11 } else { 10 },
            trunk_y + 18,
            3,
            if short_riser { 210.0 } else { 270.0 },
            "cryofluid",
        );
        if shared {
            pk.p("liquid-router", x + 10, trunk_y + 17);
        }
        let mut y = trunk_y + 17;
        while y >= if short_riser { trunk_y + 14 } else { trunk_y + 9 } {
            pk.p("liquid-router", x + if shared { 11 } else { 10 }, y);
            y -= 1;
        }
        if !short_riser {
            let mut dx = if shared { 10 } else { 9 };
            while dx >= if shared { 3 } else { 9 } {
                pk.p("liquid-router", x + dx, trunk_y + 9);
                dx -= 1;
            }
            if !shared {
                pk.p("liquid-router", x + 9, trunk_y + 8);
            }
        }
        shelf.place(&mut pk, x, t4, t5, bank_rate);
    }

    // Compact 5-row starter strip at y = trunk_y - 5 .. trunk_y (7 rows for risso).
    pk.to_starters = true;
    let shift = 6 * (banks - 5);
    let reach = 2 * (banks - if split { 2 } else { 1 });
    pk.trunk(29 + shift, trunk_y, reach, &|i| {
        i == 0 || (!split && i < reach && i == if banks == 4 { 2 } else { 4 })
    });
    let sy = trunk_y - 5;
    let c0_unit = chain[0].unit_config.clone();
    pk.unit(0, 20 + shift, sy, R);
    let u1 = pk.unit(1, 23 + shift, sy, R);
    let u2 = pk.unit(2, 26 + shift, sy, U);
    let lower = pk.put("vault", 16 + shift, sy, 3, 0, None, false);
    pk.unload(19 + shift, sy + 1, None);
    let m0 = pk.machine("silicon-smelter", 16 + shift, sy + 3);
    pk.raw(m0, "coal", 1.5);
    pk.raw(m0, "sand", 3.0);
    let nova = c0_unit.as_deref() == Some("nova");
    for k in chain[0].inputs.keys() {
        if k != "silicon" && k != "metaglass" {
            pk.raw(lower, k, if nova { 2.0 } else { 1.0 });
        }
    }
    if nova {
        let sm = pk.machine(
            "silicon-smelter",
            if banks == 3 { 0 } else { 10 + shift },
            if banks == 3 { sy - 3 } else { sy },
        );
        pk.raw(sm, "coal", 1.5);
        pk.raw(sm, "sand", 3.0);
    }
    let extra = pk.put("vault", 35 + shift, sy + 1, 3, 0, None, false);
    pk.raw(extra, "coal", 9.0);
    pk.raw(extra, "sand", 13.0);
    let mut front = vec![];
    for (fx, ux) in [(32, 34), (39, 38)] {
        for (fy, uy) in [(sy, sy + 1), (sy + 3, sy + 3)] {
            front.push(pk.machine("silicon-smelter", fx + shift, fy));
            pk.unload(ux + shift, uy, None);
        }
    }
    let mut press = vec![];
    for (px, py) in [(12, sy + 3), (42, sy)] {
        press.push(pk.machine("graphite-press", px + shift, py));
        pk.raw(*press.last().unwrap(), "coal", 4.0 / 3.0);
    }
    pk.send(&press, u1, "graphite");
    let last = front.pop()?;
    pk.send(&[last], u1, "silicon");
    pk.send(&front, u2, "silicon");
    let kiln = pk.machine("kiln", 12 + shift, sy);
    pk.raw(kiln, "sand", 2.0);
    pk.raw(kiln, "lead", 2.0);
    pk.send(&[kiln], u2, "metaglass");
    pk.raw(u2, "titanium", 2.7);
    if chain[0].inputs.get("metaglass").is_some_and(|v| v.truthy()) {
        let k = pk.machine("kiln", if banks == 3 { 2 } else { 10 + shift }, sy);
        pk.raw(k, "sand", 2.0);
        pk.raw(k, "lead", 2.0);
        pk.unit(0, 23 + shift, sy - 3, U);
        let more = pk.machine("silicon-smelter", 21 + shift, sy - 3);
        let glass = pk.machine("kiln", 24 + shift, sy - 5);
        pk.raw(more, "sand", 3.0);
        pk.raw(more, "coal", 1.5);
        pk.raw(glass, "sand", 2.0);
        pk.raw(glass, "lead", 2.0);
    }

    if !pk.valid || !wire_unit_banks(&mut pk, &chain, fed, false, false) {
        return None;
    }
    finish_pack(pk, res, product.rate)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::FedProduct;
    fn reign() -> Fed {
        let mut fed = Fed::default();
        let mut lane = Vec::new();
        for (i, block) in ["ground-factory", "additive-reconstructor", "multiplicative-reconstructor", "exponential-reconstructor", "tetrative-reconstructor"].into_iter().enumerate() {
            lane.push(Stage { block: block.into(), size: [3, 3, 5, 7, 9][i], unit: true, unit_rate: Some(1.0 / [15.0, 10.0, 30.0, 90.0, 240.0][i]), ..Default::default() });
        }
        lane[0].unit_config = Some("dagger".into());
        lane[0].inputs.insert("lead".into(), 1.0);
        lane[3].out = "scepter".into();
        for block in ["graphite-press", "kiln", "phase-weaver", "plastanium-compressor", "silicon-smelter", "surge-smelter"] {
            fed.stages.push(Stage { block: block.into(), ..Default::default() });
        }
        fed.stages.push(Stage { lane: Some(lane), ..Default::default() });
        fed.products.insert("reign".into(), FedProduct { kind: "unit".into(), rate: 1.0 / 60.0, ..Default::default() });
        fed
    }
    #[test]
    fn test_10w() {
        let fed = reign();
        let lay = pack_10w(&fed);
        eprintln!("reign 10w: {:?}", lay.as_ref().map(|l| (l.width, l.height)));

        let mut fed_e = Fed::default();
        let mut lane = Vec::new();
        for (i, block) in ["air-factory", "additive-reconstructor", "multiplicative-reconstructor", "exponential-reconstructor", "tetrative-reconstructor"].into_iter().enumerate() {
            lane.push(Stage { block: block.into(), size: [3, 3, 5, 7, 9][i], unit: true, unit_rate: Some(1.0 / [15.0, 10.0, 30.0, 90.0, 240.0][i]), ..Default::default() });
        }
        lane[0].unit_config = Some("flare".into());
        lane[3].out = "antumbra".into();
        for block in ["graphite-press", "kiln", "phase-weaver", "plastanium-compressor", "silicon-smelter", "surge-smelter"] {
            fed_e.stages.push(Stage { block: block.into(), ..Default::default() });
        }
        fed_e.stages.push(Stage { lane: Some(lane), ..Default::default() });
        fed_e.products.insert("eclipse".into(), FedProduct { kind: "unit".into(), rate: 1.0 / 60.0, ..Default::default() });
        let lay_e = pack_10w(&fed_e);
        eprintln!("eclipse 10w: {:?}", lay_e.as_ref().map(|l| (l.width, l.height)));

        let fed_c = reign();
        for (p, a, s, t) in [(9, 17, 21, 32), (9, 17, 22, 33), (9, 17, 22, 34), (10, 18, 23, 35)] {
            let l = pack_12w_compact(&fed_c, Shelf { phase: p, surge: a, silicon: s, trunk: t });
            eprintln!("reign ({p},{a},{s},{t}): {:?}", l.as_ref().map(|x| (x.width, x.height)));
        }
        let l_e = pack_12w_compact(&fed_e, Shelf { phase: 10, surge: 18, silicon: 23, trunk: 35 });
        eprintln!("eclipse (10,18,23,35): {:?}", l_e.as_ref().map(|x| (x.width, x.height)));
        let mut fed_v = reign();
        fed_v.stages.last_mut().unwrap().lane.as_mut().unwrap()[0].unit_config = Some("nova".into());
        fed_v.stages.last_mut().unwrap().lane.as_mut().unwrap()[3].out = "vela".into();
        fed_v.products.clear();
        fed_v.products.insert("corvus".into(), FedProduct { kind: "unit".into(), rate: 0.5 / 60.0, ..Default::default() });
        let l_v = pack_12w_compact(&fed_v, Shelf { phase: 10, surge: 18, silicon: 23, trunk: 35 });
        eprintln!("corvus 0.5: {:?}", l_v.as_ref().map(|x| (x.width, x.height)));
    }
    #[test]
    fn test_12w_search() {
        let fed = reign();
        for phase in 9..=10 {
            for surge in 15..=17 {
                for silicon in 20..=23 {
                    for trunk in 28..=36 {
                        let shelf = Shelf { phase, surge, silicon, trunk };
                        if let Some(l) = pack_12w_compact(&fed, shelf) {
                            eprintln!("12w_compact {shelf:?} {}x{} = {}", l.width, l.height, l.width * l.height);
                            break;
                        }
                    }
                }
            }
        }
    }
    #[test]
    #[ignore]
    fn search_dense_bank() {
        // Offline search for a dense 12-wide bank in y = 6..Y1 that passes wire_unit_banks.
        const W: i32 = 12;
        const Y0: i32 = 6;
        const _Y1: i32 = 21; // 15 rows: y = 6..=20
        const _H: i32 = _Y1 - Y0;

        let specs: [(usize, i32); 16] = [
            (0, 2), (0, 2), (0, 2), (0, 2), // smelt x4
            (0, 2), (0, 2), (0, 2),         // weave x3
            (1, 3), (1, 3), (1, 3),         // alloy x3
            (2, 2), (2, 2), (2, 2),         // si_t4 x3
            (2, 2), (2, 2), (2, 2),         // si_t5 x3
        ];

        let mut rng: u64 = 0x1234_5678_9abc_def0;
        let mut next = |n: usize| -> usize {
            rng = rng.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
            ((rng >> 33) as usize) % n
        };

        let rel_cands = |ms: i32| -> Vec<(i32, i32, i32, i32)> {
            let mut out = vec![];
            let mut u_cells = vec![];
            for i in 0..3 {
                u_cells.push((-1, i));
                u_cells.push((3, i));
                u_cells.push((i, -1));
                u_cells.push((i, 3));
            }
            for (ux, uy) in u_cells {
                for mx in (ux - ms)..=(ux + 1) {
                    for my in (uy - ms)..=(uy + 1) {
                        let touches_u = (ux >= mx && ux < mx + ms && (uy == my - 1 || uy == my + ms))
                            || (uy >= my && uy < my + ms && (ux == mx - 1 || ux == mx + ms));
                        let overlaps_v = mx < 3 && mx + ms > 0 && my < 3 && my + ms > 0;
                        if touches_u && !overlaps_v {
                            out.push((ux, uy, mx, my));
                        }
                    }
                }
            }
            out
        };
        let c2 = rel_cands(2);
        let c3 = rel_cands(3);

        let fed = reign();
        for y1 in [23, 22, 21] {
            let h = y1 - Y0;
            let mut wired_tries = 0;
            let mut won = false;
            for attempt in 0..3000 {
                let mut vx = [0i32; 3];
                let mut vy = [0i32; 3];
                for v in 0..3 {
                    vx[v] = 1 + next((W - 4) as usize) as i32;
                    vy[v] = Y0 + 1 + next((h - 4) as usize) as i32;
                }
            let mut ux = [0i32; 16];
            let mut uy = [0i32; 16];
            let mut mx = [0i32; 16];
            let mut my = [0i32; 16];
            for m in 0..16 {
                let (v, ms) = specs[m];
                let list = if ms == 2 { &c2 } else { &c3 };
                for _ in 0..20 {
                    let (dux, duy, dmx, dmy) = list[next(list.len())];
                    let (tx, ty) = (vx[v] + dmx, vy[v] + dmy);
                    if tx >= 0 && tx + ms <= W && ty >= Y0 && ty + ms <= y1 {
                        ux[m] = vx[v] + dux;
                        uy[m] = vy[v] + duy;
                        mx[m] = tx;
                        my[m] = ty;
                        break;
                    }
                }
            }

            let score = |vx: &[i32; 3], vy: &[i32; 3], ux: &[i32; 16], uy: &[i32; 16], mx: &[i32; 16], my: &[i32; 16]| -> i32 {
                let mut grid = [0u8; (W * 20) as usize];
                let mut pen = 0i32;
                let mut mark = |x: i32, y: i32, s: i32| {
                    if x < 0 || x + s > W || y < Y0 || y + s > y1 {
                        pen += 100;
                        return;
                    }
                    for ix in x..x + s {
                        for iy in y..y + s {
                            let idx = (ix + (iy - Y0) * W) as usize;
                            if grid[idx] > 0 {
                                pen += 10;
                            }
                            grid[idx] += 1;
                        }
                    }
                };
                for v in 0..3 {
                    mark(vx[v], vy[v], 3);
                }
                for m in 0..16 {
                    mark(ux[m], uy[m], 1);
                    mark(mx[m], my[m], specs[m].1);
                }
                pen
            };

            let mut cur = score(&vx, &vy, &ux, &uy, &mx, &my);
            for step in 0..4000 {
                if cur == 0 {
                    break;
                }
                let m = next(16);
                let (v, ms) = specs[m];
                let list = if ms == 2 { &c2 } else { &c3 };
                let (dux, duy, dmx, dmy) = list[next(list.len())];
                let (nux, nuy, nmx, nmy) = (vx[v] + dux, vy[v] + duy, vx[v] + dmx, vy[v] + dmy);
                if nmx < 0 || nmx + ms > W || nmy < Y0 || nmy + ms > y1 {
                    continue;
                }
                let (oux, ouy, omx, omy) = (ux[m], uy[m], mx[m], my[m]);
                ux[m] = nux; uy[m] = nuy; mx[m] = nmx; my[m] = nmy;
                let ns = score(&vx, &vy, &ux, &uy, &mx, &my);
                if ns <= cur || (step < 1500 && next(20) == 0) {
                    cur = ns;
                } else {
                    ux[m] = oux; uy[m] = ouy; mx[m] = omx; my[m] = omy;
                }
            }

            if cur == 0 {
                let mut grid = [false; (W * 20) as usize];
                for v in 0..3 {
                    for ix in vx[v]..vx[v] + 3 {
                        for iy in vy[v]..vy[v] + 3 {
                            grid[(ix + (iy - Y0) * W) as usize] = true;
                        }
                    }
                }
                for m in 0..16 {
                    grid[(ux[m] + (uy[m] - Y0) * W) as usize] = true;
                    let ms = specs[m].1;
                    for ix in mx[m]..mx[m] + ms {
                        for iy in my[m]..my[m] + ms {
                            grid[(ix + (iy - Y0) * W) as usize] = true;
                        }
                    }
                }
                let free_perim = |v: usize| -> usize {
                    let mut cnt = 0;
                    for i in 0..3 {
                        for (px, py) in [
                            (vx[v] - 1, vy[v] + i),
                            (vx[v] + 3, vy[v] + i),
                            (vx[v] + i, vy[v] - 1),
                            (vx[v] + i, vy[v] + 3),
                        ] {
                            if px >= 0 && px < W && py >= Y0 && py < y1 && !grid[(px + (py - Y0) * W) as usize] {
                                cnt += 1;
                            }
                        }
                    }
                    cnt
                };
                let col_free = |col: i32| (Y0..y1).filter(|&y| !grid[(col + (y - Y0) * W) as usize]).count();
                if free_perim(0) >= 3 && free_perim(1) >= 4 && free_perim(2) >= 2 && (col_free(0) >= 4 || col_free(11) >= 4) {
                    wired_tries += 1;
                    if wired_tries > 25 {
                        break;
                    }
                    // Try wiring the full 5-bank strip!
                    let chain = fed.stages.last().unwrap().lane.clone().unwrap();
                    let trunk_y = y1 + 5; // 5-row starter!
                    let mut pk = Pack {
                        chain: chain.clone(),
                        product_rate: 1.0 / 60.0,
                        product_kind: "unit".into(),
                        product_at_least: false,
                        product_naval: None,
                        tiles: vec![],
                        occ: HashSet::new(),
                        powered: vec![],
                        outlets: vec![],
                        items: IndexMap::new(),
                        liquids: IndexMap::new(),
                        width: 0,
                        height: 0,
                        valid: true,
                        jobs: vec![],
                        to_starters: false,
                        trunk_y,
                        no_right_edge: false,
                        rush: vec![],
                        stuck: None,
                        edge_reach: false,
                    };
                    let mut branches: HashMap<i32, usize> = HashMap::new();
                    for j in 0..5 {
                        let x = 12 * j;
                        let shared = j < 2 || j >= 3;
                        let tx = if shared { if j < 2 { 11 } else { 47 } } else { x + 5 };
                        let t5 = pk.unit(4, x + 1, trunk_y + 10, U);
                        if let std::collections::hash_map::Entry::Vacant(e) = branches.entry(tx) {
                            let t4 = pk.unit(3, tx - 3, trunk_y + 3, U);
                            e.insert(t4);
                            pk.raw(t4, "titanium", if shared { 7.0 } else { 5.0 });
                            if shared {
                                pk.put("payload-router", tx - 1, trunk_y + 10, 3, 0, None, false);
                            }
                        }
                        let t4 = branches[&tx];
                        let short_riser = shared && (j == 0 || j == 3);
                        pk.cold(x + if shared { 11 } else { 10 }, trunk_y + 18, 3, if short_riser { 210.0 } else { 270.0 }, "cryofluid");
                        if shared { pk.p("liquid-router", x + 10, trunk_y + 17); }
                        let mut y = trunk_y + 17;
                        while y >= if short_riser { trunk_y + 14 } else { trunk_y + 9 } {
                            pk.p("liquid-router", x + if shared { 11 } else { 10 }, y);
                            y -= 1;
                        }
                        if !short_riser {
                            let mut dx = if shared { 10 } else { 9 };
                            while dx >= if shared { 3 } else { 9 } {
                                pk.p("liquid-router", x + dx, trunk_y + 9);
                                dx -= 1;
                            }
                            if !shared { pk.p("liquid-router", x + 9, trunk_y + 8); }
                        }
                        // Compressors at y=0..=5
                        Shelf::compact_compressors(&mut pk, x, t4, t5);
                        let bank = pk.put("vault", x + vx[0], vy[0], 3, 0, None, false);
                        let surge = pk.put("vault", x + vx[1], vy[1], 3, 0, None, false);
                        let silicon = pk.put("vault", x + vx[2], vy[2], 3, 0, None, false);
                        let mut smelt = vec![];
                        let mut weave = vec![];
                        let mut alloy = vec![];
                        let mut si_t4 = vec![];
                        let mut si_t5 = vec![];
                        for m in 0..16 {
                            let blk = match m {
                                0..=3 | 10..=15 => "silicon-smelter",
                                4..=6 => "phase-weaver",
                                _ => "surge-smelter",
                            };
                            let tid = pk.machine(blk, x + mx[m], my[m]);
                            pk.unload(x + ux[m], uy[m], None);
                            match m {
                                0..=3 => smelt.push(tid),
                                4..=6 => weave.push(tid),
                                7..=9 => alloy.push(tid),
                                10..=12 => si_t4.push(tid),
                                _ => si_t5.push(tid),
                            }
                        }
                        pk.send(&si_t4, t4, "silicon");
                        pk.send(&si_t5, t5, "silicon");
                        pk.send(&smelt, surge, "silicon");
                        pk.send(&weave, t5, "phase-fabric");
                        pk.send(&alloy, t5, "surge-alloy");
                        pk.raw(bank, "coal", 6.0);
                        pk.raw(bank, "thorium", 0.2 * 1400.0 / 60.0);
                        pk.raw(bank, "sand", 71.0 / 3.0);
                        pk.raw(surge, "copper", 0.2 * 1500.0 / 60.0);
                        pk.raw(surge, "lead", 7.0);
                        pk.raw(surge, "titanium", 3.5);
                        pk.raw(silicon, "coal", 9.0);
                        pk.raw(silicon, "sand", 18.0);
                    }
                    // Starter strip at Y1..trunk_y
                    pk.to_starters = true;
                    pk.trunk(29, trunk_y, 6, &|i| i == 0);
                    let sy = y1;
                    pk.unit(0, 20, sy, R);
                    let u1 = pk.unit(1, 23, sy, R);
                    let u2 = pk.unit(2, 26, sy, U);
                    let lower = pk.put("vault", 16, sy, 3, 0, None, false);
                    pk.unload(19, sy + 1, None);
                    let m0 = pk.machine("silicon-smelter", 16, sy + 3);
                    pk.raw(m0, "coal", 1.5); pk.raw(m0, "sand", 3.0);
                    pk.raw(lower, "lead", 1.0);
                    let extra = pk.put("vault", 35, sy + 1, 3, 0, None, false);
                    pk.raw(extra, "coal", 9.0); pk.raw(extra, "sand", 13.0);
                    let mut front = vec![];
                    for (fx, ux) in [(32, 34), (39, 38)] {
                        for (fy, uy) in [(sy, sy + 1), (sy + 3, sy + 3)] {
                            front.push(pk.machine("silicon-smelter", fx, fy));
                            pk.unload(ux, uy, None);
                        }
                    }
                    let mut press = vec![];
                    for (px, py) in [(12, sy + 3), (42, sy)] {
                        press.push(pk.machine("graphite-press", px, py));
                        pk.raw(*press.last().unwrap(), "coal", 4.0 / 3.0);
                    }
                    pk.send(&press, u1, "graphite");
                    let last = front.pop().unwrap();
                    pk.send(&[last], u1, "silicon");
                    pk.send(&front, u2, "silicon");
                    let kiln = pk.machine("kiln", 12, sy);
                    pk.raw(kiln, "sand", 2.0); pk.raw(kiln, "lead", 2.0);
                    pk.send(&[kiln], u2, "metaglass");
                    pk.raw(u2, "titanium", 2.7);
                    if pk.valid && wire_unit_banks(&mut pk, &chain, &fed, false, false) {
                        if let Some(lay) = finish_pack(pk, "reign".into(), 1.0 / 60.0) {
                            eprintln!("WIN 12x{h} on attempt {attempt}: {}x{} = {}", lay.width, lay.height, lay.width * lay.height);
                            eprintln!("  vx={vx:?} vy={vy:?}");
                            for m in 0..16 {
                                eprintln!("  m{m} (v{}, s{}): u=({},{}) m=({},{})", specs[m].0, specs[m].1, ux[m], uy[m], mx[m], my[m]);
                            }
                            won = true;
                            break;
                        }
                    }
                }
            }
            }
            if !won {
                eprintln!("no win for 12x{h} (wired_tries={wired_tries})");
            }
        }
    }
    #[test]
    #[ignore]
    fn search(){
        let fed=reign();
        for phase in 10..=13{
            for surge in phase+10..=phase+11{
                for silicon in surge+6..=surge+7{
                    for trunk in silicon+11..=44 {
                        let shelf=Shelf{phase,surge,silicon,trunk};
                        if let Some(l)=pack(&fed,shelf){
                            eprintln!("{shelf:?} {}x{}",l.width,l.height);
                            break;
                        }
                    }
                }
            }
        }
    }
}
