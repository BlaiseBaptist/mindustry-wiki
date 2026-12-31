//! `encode(lay, meta, ids, deflate)`: a `.msch` schematic (Java DataOutput + zlib, "msch"
//! header, version 1), gen/blueprint.js ~4412–4440.

use indexmap::{IndexMap, IndexSet};

use crate::types::Lay;

/// Blocks of the game's `ItemBridge` class. An end without a link is stored as linked to nowhere, which
/// is also how the game saves one. Without that the next bridge a player builds in line and in range links
/// it to itself (`ItemBridge.playerPlaced`: only an end whose link is -1).
const LINKED_BRIDGES: [&str; 4] = ["bridge-conveyor", "phase-conveyor", "bridge-conduit", "phase-conduit"];
/// Diagonal, so never a valid link, and so long that it leaves the map however the print is turned.
const NOWHERE: i32 = 1000;

/// `meta`: the schematic's name and description tags.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Meta {
    pub name: String,
    pub description: String,
}

/// The uncompressed schematic body (what the JS hands to `deflate`).
///
/// `ids` maps item/unit names to content ids; a missing id writes 0, as `u16(undefined)` does.
pub fn encode_raw(lay: &Lay, meta: &Meta, ids: &IndexMap<String, i32>) -> Vec<u8> {
    let mut out: Vec<u8> = Vec::new();
    // JS: `v & 255`, `v >> 8` on int32s, `v >>> 24` etc. on uint32s.
    let u8 = |out: &mut Vec<u8>, v: i32| out.push((v & 255) as u8);
    let u16 = |out: &mut Vec<u8>, v: i32| {
        u8(out, v >> 8);
        u8(out, v);
    };
    let i32 = |out: &mut Vec<u8>, v: i32| out.extend_from_slice(&(v as u32).to_be_bytes());
    let utf = |out: &mut Vec<u8>, s: &str| {
        u16(out, s.len() as i32);
        out.extend_from_slice(s.as_bytes());
    };
    let cell = |x: i32, y: i32| ((x & 0xffff) << 16) | (y & 0xffff);
    let names: IndexSet<&str> = lay.tiles.iter().map(|t| t.block.as_str()).collect();
    let tags = [
        ("name", meta.name.as_str()),
        ("description", meta.description.as_str()),
        ("labels", "[]"),
    ];
    u16(&mut out, lay.width);
    u16(&mut out, lay.height);
    u8(&mut out, tags.len() as i32);
    for (k, v) in tags {
        utf(&mut out, k);
        utf(&mut out, v);
    }
    u8(&mut out, names.len() as i32);
    for n in &names {
        utf(&mut out, n);
    }
    i32(&mut out, lay.tiles.len() as i32);
    let id = |name: &str| ids.get(name).copied().unwrap_or(0);
    for t in &lay.tiles {
        u8(&mut out, names.get_index_of(t.block.as_str()).unwrap() as i32);
        i32(&mut out, cell(t.x, t.y));
        let bridge = LINKED_BRIDGES.contains(&t.block.as_str());
        match &t.config {
            c if bridge && c.as_ref().is_none_or(|c| c.point.is_none()) => {
                u8(&mut out, 7);
                i32(&mut out, NOWHERE);
                i32(&mut out, NOWHERE);
            }
            None => u8(&mut out, 0),
            Some(c) => {
                if let Some(item) = c.item.as_deref().filter(|s| !s.is_empty()) {
                    // content: item
                    u8(&mut out, 5);
                    u8(&mut out, 0);
                    u16(&mut out, id(item));
                } else if let Some(unit) = c.unit.as_deref().filter(|s| !s.is_empty()) {
                    // content: unit
                    u8(&mut out, 5);
                    u8(&mut out, 6);
                    u16(&mut out, id(unit));
                } else if let Some([x, y]) = c.point {
                    // Point2: bridge link
                    u8(&mut out, 7);
                    i32(&mut out, x);
                    i32(&mut out, y);
                } else if let Some(links) = &c.links {
                    // Point2[]
                    u8(&mut out, 8);
                    u8(&mut out, links.len() as i32);
                    for &[x, y] in links {
                        i32(&mut out, cell(x, y));
                    }
                } else {
                    u8(&mut out, 0);
                }
            }
        }
        u8(&mut out, t.rot);
    }
    out
}

/// The complete `.msch` bytes: `"msch"`, version 1, then `deflate(body)` (zlib).
pub fn encode(lay: &Lay, meta: &Meta, ids: &IndexMap<String, i32>, deflate: impl FnOnce(&[u8]) -> Vec<u8>) -> Vec<u8> {
    let body = deflate(&encode_raw(lay, meta, ids));
    let mut all = vec![0x6d, 0x73, 0x63, 0x68, 1];
    all.extend_from_slice(&body);
    all
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::{Config, Tile};

    #[test]
    fn tiny_layout_bytes() {
        let mut sorter = Tile::new("sorter", 0, 1, 0, 1);
        sorter.config = Some(Config {
            item: Some("sand".into()),
            ..Default::default()
        });
        let mut bridge = Tile::new("bridge-conveyor", -1, 2, 3, 1);
        bridge.config = Some(Config {
            point: Some([0, -3]),
            ..Default::default()
        });
        let mut node = Tile::new("power-node", 1, 0, 0, 1);
        node.config = Some(Config {
            links: Some(vec![[-1, 1]]),
            ..Default::default()
        });
        let lay = Lay {
            tiles: vec![sorter, bridge, node],
            width: 2,
            height: 3,
            ..Default::default()
        };
        let ids: IndexMap<String, i32> = [("sand".to_string(), 0x0102)].into_iter().collect();
        let meta = Meta {
            name: "N".into(),
            description: "".into(),
        };
        let got = encode_raw(&lay, &meta, &ids);
        #[rustfmt::skip]
        let want: Vec<u8> = vec![
            0, 2, 0, 3,                                   // width, height
            3,                                            // 3 tags
            0, 4, b'n', b'a', b'm', b'e', 0, 1, b'N',
            0, 11, b'd', b'e', b's', b'c', b'r', b'i', b'p', b't', b'i', b'o', b'n', 0, 0,
            0, 6, b'l', b'a', b'b', b'e', b'l', b's', 0, 2, b'[', b']',
            3,                                            // 3 block names
            0, 6, b's', b'o', b'r', b't', b'e', b'r',
            0, 15, b'b', b'r', b'i', b'd', b'g', b'e', b'-', b'c', b'o', b'n', b'v', b'e', b'y', b'o', b'r',
            0, 10, b'p', b'o', b'w', b'e', b'r', b'-', b'n', b'o', b'd', b'e',
            0, 0, 0, 3,                                   // 3 tiles
            0, 0, 0, 0, 1, 5, 0, 1, 2, 0,                 // sorter (0,1): item 0x0102, rot 0
            1, 0xff, 0xff, 0, 2, 7, 0, 0, 0, 0, 0xff, 0xff, 0xff, 0xfd, 3, // bridge (-1,2) -> (0,-3), rot 3
            2, 0, 1, 0, 0, 8, 1, 0xff, 0xff, 0, 1, 0,     // node (1,0) links [(-1,1)], rot 0
        ];
        assert_eq!(got, want);
        let full = encode(&lay, &meta, &ids, |b| b.to_vec());
        assert_eq!(&full[..5], b"msch\x01");
        assert_eq!(&full[5..], &want[..]);
    }

    #[test]
    fn an_end_without_a_link_is_linked_to_nowhere() {
        let ids = IndexMap::new();
        for block in LINKED_BRIDGES {
            let lay = Lay {
                tiles: vec![Tile::new(block, 0, 0, 0, 1)],
                width: 1,
                height: 1,
                ..Default::default()
            };
            let got = encode_raw(&lay, &Meta::default(), &ids);
            assert!(got.ends_with(&[7, 0, 0, 3, 232, 0, 0, 3, 232, 0]), "{block}");
        }
        // Duct bridges link by facing.
        let lay = Lay {
            tiles: vec![Tile::new("duct-bridge", 0, 0, 1, 1)],
            width: 1,
            height: 1,
            ..Default::default()
        };
        assert!(encode_raw(&lay, &Meta::default(), &ids).ends_with(&[0, 0, 0, 0, 0, 1]));
    }
}
