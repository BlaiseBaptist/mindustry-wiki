//! Face-to-face handoff for a silicon → surge chain.
use crate::consts::{BELT_MAX, L};
use crate::types::{Config, Fed, Lay, Port, ProductPort, Tile, TiledLay};

use super::{area, single_inlets, FactoryOut, TileFallback};

pub(super) fn compact_surge(original: FactoryOut) -> FactoryOut {
    let Some(lay) = surge_feed(&original.fed).and_then(single_inlets).filter(|l| area(l) < area(&original.lay)) else {
        return original;
    };
    let mut compact = FactoryOut::new(original.fed, lay, original.copies);
    compact.horizon_tile = original.horizon_tile;
    compact.tile_fallback = original.tile_fallback.or_else(|| {
        (original.copies > 1.0).then_some(TileFallback::Ready(TiledLay {
            lay: original.lay,
            copies: original.copies,
        }))
    });
    compact
}

fn surge_feed(fed: &Fed) -> Option<Lay> {
    let [source, sink] = fed.stages.as_slice() else {
        return None;
    };
    if source.block != "silicon-smelter"
        || source.size != 2
        || !(source.count == 1.0 || source.count == 2.0)
        || sink.block != "surge-smelter"
        || sink.size != 3
        || sink.count != 1.0
        || fed.raw.len() != 5
        || fed.products.len() != 1
        || !fed.liquids.is_empty()
        || fed.stages.iter().any(|s| {
            s.unit
                || s.needs_erekir
                || s.random
                || s.lane.is_some()
                || !s.liquid_inputs.is_empty()
                || !s.liquid_outputs.is_empty()
                || s.item_outputs.len() != 1
        })
    {
        return None;
    }
    let product = fed.products.get("surge-alloy")?;
    let rate = product.rate;
    // Only use this wiring for the standard recipe balance. In particular
    // silicon must be entirely internal, with no export or external credit.
    if product.kind != "item"
        || !(rate > 0.0 && rate <= 0.8 + 1e-9)
        || 3.0 * rate > 1.5 * source.count + 1e-9
        || (source.item_outputs.get("silicon")? - 1.5).abs() > 1e-9
        || (sink.item_outputs.get("surge-alloy")? - 0.8).abs() > 1e-9
        || source.inputs.len() != 2
        || sink.inputs.len() != 4
        || (sink.inputs.get("silicon")? - 2.4).abs() > 1e-9
    {
        return None;
    }
    // Both smelters touch the surge face. Keep storage one tile back so
    // it cannot absorb silicon; a single producer needs no storage at all.
    //   .CC<      SS<.
    //   .CC<      SS<.
    //   *UU.      AAA<
    //   SSSS      AAA<
    //   SSSS      AAA<
    //   AAA<      .v.*
    //   AAA<
    //   AAA<
    //   .v..
    let paired = source.count == 2.0;
    let mut lay = Lay {
        width: 4,
        height: if paired { 9 } else { 6 },
        ..Default::default()
    };
    let mut machine = |block: &str, x, y, size| {
        lay.tiles.push(Tile::new(block, x, y, 0, size));
        lay.ports.powered.push([x, y]);
    };
    machine(&sink.block, 1, 2, 3);
    machine(&source.block, 0, 4, 2);
    if paired {
        machine(&source.block, 2, 4, 2);
        lay.tiles.push(Tile::new("container", 1, 7, 0, 2));
        for x in 1..=2 {
            lay.tiles.push(Tile::new("unloader", x, 6, 0, 1));
        }
    }
    let [nx, ny] = if paired { [0, 6] } else { [3, 0] };
    let mut node = Tile::new("power-node", nx, ny, 0, 1);
    node.config = Some(Config {
        links: Some(lay.ports.powered.iter().map(|[x, y]| [x - nx, y - ny]).collect()),
        ..Default::default()
    });
    lay.ports.node = Some([nx, ny]);
    lay.tiles.push(node);
    let (x, y) = if paired { (3, 7) } else { (2, 4) };
    let corner = if paired { "lead" } else { "coal" };
    for (res, machine, demand, runs, x, y) in [
        ("sand", source, 3.0, 2.0, x, y + 1),
        ("coal", source, 1.5, 2.0, x, y),
        ("lead", sink, 3.2, 1.25, 3, 3),
        ("copper", sink, 2.4, 1.25, 3, 2),
        ("titanium", sink, 1.6, 1.25, 3, 1),
    ] {
        let input = *fed.raw.get(res)?;
        if (machine.inputs.get(res)? - demand).abs() > 1e-9 || (input - demand * runs * rate).abs() > 1e-9 {
            return None;
        }
        // Reject side dumps from the neighboring smelter on the inside corner.
        let block = if res == corner {
            "armored-conveyor"
        } else if input > BELT_MAX {
            "titanium-conveyor"
        } else {
            "conveyor"
        };
        lay.tiles.push(Tile::new(block, x, y, L, 1));
        lay.ports.items.insert(
            res.into(),
            vec![Port {
                at: [x, y],
                rate: input,
                from: "east".into(),
                block: block.into(),
            }],
        );
    }
    lay.tiles.push(Tile::new("conveyor", 1, 0, 3, 1));
    lay.ports.products.insert(
        "surge-alloy".into(),
        ProductPort {
            at: [1, 0],
            mark: [1, 0],
            side: "south".into(),
            medium: Some("conveyor".into()),
            kind: "item".into(),
            rate,
            at_least: Some(product.at_least),
            ..Default::default()
        },
    );
    Some(lay)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{feed, plan, Stage};
    use indexmap::indexmap;
    use std::collections::HashSet;

    fn surge(rate: f64) -> Fed {
        let silicon = Stage {
            block: "silicon-smelter".into(),
            key: "si".into(),
            out: "silicon".into(),
            size: 2,
            count: rate * 2.0,
            power: true,
            inputs: indexmap! { "coal".into() => 1.5, "sand".into() => 3.0 },
            item_outputs: indexmap! { "silicon".into() => 1.5 },
            ..Default::default()
        };
        let alloy = Stage {
            block: "surge-smelter".into(),
            key: "alloy".into(),
            out: "surge-alloy".into(),
            size: 3,
            count: rate / 0.8,
            power: true,
            inputs: indexmap! {
                "copper".into() => 2.4, "lead".into() => 3.2,
                "titanium".into() => 1.6, "silicon".into() => 2.4,
            },
            item_outputs: indexmap! { "surge-alloy".into() => 0.8 },
            ..Default::default()
        };
        let primary = indexmap! { silicon.out.clone() => silicon.key.clone(), alloy.out.clone() => alloy.key.clone() };
        let targets = indexmap! { alloy.out.clone() => rate };
        let p = plan(&[silicon, alloy], &targets, &primary, &Default::default()).unwrap();
        feed(&p, 1.0, &Default::default())
    }

    #[test]
    fn direct_handoff_keeps_inputs_clear_on_both_sides_of_the_capacity_boundary() {
        for (rate, area, corner) in [(0.5, 24, "coal"), (0.51, 36, "lead"), (0.8, 36, "lead")] {
            let fed = surge(rate);
            let lay = surge_feed(&fed).unwrap();
            assert_eq!(lay.width * lay.height, area);
            assert_eq!(lay.ports.products["surge-alloy"].rate, rate);
            assert_eq!(lay.ports.items[corner][0].block, "armored-conveyor");
            let mut occupied = HashSet::new();
            for t in &lay.tiles {
                for (x, y) in crate::hub_ports::footprint(t) {
                    assert!((0..lay.width).contains(&x) && (0..lay.height).contains(&y));
                    assert!(occupied.insert((x, y)));
                }
            }
            for (res, input) in fed.raw {
                let ports = &lay.ports.items[&res];
                assert_eq!(ports.len(), 1);
                assert_eq!(ports[0].rate, input);
                let [x, y] = ports[0].at;
                assert!(!occupied.contains(&(x + 1, y)));
            }
        }
    }

    #[test]
    fn compaction_keeps_the_placement_count_and_original_tiling_option() {
        let fed = surge(0.8);
        let mut old = surge_feed(&fed).unwrap();
        old.width += 2;
        let result = compact_surge(FactoryOut::new(fed, old.clone(), 2.0));
        assert_eq!(result.copies, 2.0);
        assert_eq!(area(&result.lay), 36);
        let Some(TileFallback::Ready(fallback)) = result.tile_fallback else {
            panic!("missing tiled fallback");
        };
        assert_eq!(fallback.lay, old);
        assert_eq!(fallback.copies, 2.0);
    }

    #[test]
    fn leaves_larger_and_shared_chains_to_the_general_layouts() {
        assert!(surge_feed(&surge(1.6)).is_none());
        let mut fed = surge(0.8);
        fed.products.insert("silicon".into(), Default::default());
        assert!(surge_feed(&fed).is_none());
    }
}
