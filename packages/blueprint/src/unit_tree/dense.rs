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
