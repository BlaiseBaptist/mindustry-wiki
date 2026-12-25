//! Place power nodes in the free cells of a routed plan.

use super::{Cls, Model, Node, Plan, Pos};

/// Power node reach and link limits (small, large). The large node's range is 15; stay inside it.
const REACH: [f64; 2] = [6.0, 14.9];
const LINKS: [usize; 2] = [10, 15];

#[derive(Clone, Copy)]
struct Load {
    x: i32,
    y: i32,
    size: i32,
}

fn centre(v: i32, size: i32) -> f64 {
    v as f64 + if size % 2 == 0 { 0.5 } else { 0.0 }
}

/// Distance test of the game: node centre to the target's box.
fn reaches(x: i32, y: i32, large: bool, t: Load) -> bool {
    let s = if large { 2 } else { 1 };
    let half = t.size as f64 / 2.0;
    let dx = ((centre(x, s) - centre(t.x, t.size)).abs() - half).max(0.0);
    let dy = ((centre(y, s) - centre(t.y, t.size)).abs() - half).max(0.0);
    let r = REACH[large as usize];
    dx * dx + dy * dy <= r * r
}

struct Spot {
    x: i32,
    y: i32,
    large: bool,
    near: Vec<u16>,
}

/// Nodes that reach every powered block and form one grid, or `None`. `skip` picks another first
/// node on a retry.
pub(super) fn place(
    model: &Model,
    plan: &Plan,
    free: &dyn Fn(i32, i32) -> bool,
    large: bool,
    skip: usize,
) -> Option<Vec<Node>> {
    let mut loads: Vec<Load> = Vec::new();
    for (e, &(x, y)) in model.elems.iter().zip(&plan.at) {
        if e.powered {
            loads.push(Load {
                x,
                y,
                size: e.part.size,
            });
        }
    }
    for w in plan.runs.iter().flatten().filter(|w| w.cls == Cls::Phase) {
        loads.push(Load {
            x: w.x,
            y: w.y,
            size: 1,
        });
    }
    if loads.is_empty() {
        return Some(vec![]);
    }
    let mut spots = Vec::new();
    for y in 0..plan.h {
        for x in 0..plan.w {
            if !free(x, y) {
                continue;
            }
            for big in [false, true] {
                if big
                    && !(large
                        && x + 1 < plan.w
                        && y + 1 < plan.h
                        && free(x + 1, y)
                        && free(x, y + 1)
                        && free(x + 1, y + 1))
                {
                    continue;
                }
                let near: Vec<u16> = (0..loads.len())
                    .filter(|&i| reaches(x, y, big, loads[i]))
                    .map(|i| i as u16)
                    .collect();
                spots.push(Spot { x, y, large: big, near });
            }
        }
    }
    let mut covered = vec![false; loads.len()];
    let mut left = loads.len();
    // (spot, links used, targets)
    let mut nodes: Vec<(usize, usize, Vec<Pos>)> = Vec::new();
    let mut taken = vec![false; (plan.w * plan.h) as usize];
    let cell = |x: i32, y: i32| (y * plan.w + x) as usize;
    let spot_load = |s: &Spot| Load {
        x: s.x,
        y: s.y,
        size: if s.large { 2 } else { 1 },
    };
    let mut skip = skip;
    while left > 0 {
        let mut best: Option<((i32, i32, i32), usize, Option<usize>)> = None;
        let mut ranked: Vec<(i32, usize)> = Vec::new();
        for (i, s) in spots.iter().enumerate() {
            let clash = if s.large {
                [(0, 0), (1, 0), (0, 1), (1, 1)]
                    .iter()
                    .any(|(a, b)| taken[cell(s.x + a, s.y + b)])
            } else {
                taken[cell(s.x, s.y)]
            };
            if clash {
                continue;
            }
            let fresh = s.near.iter().filter(|&&l| !covered[l as usize]).count();
            let room = LINKS[s.large as usize] - 1;
            if nodes.is_empty() {
                ranked.push((fresh.min(room - 1) as i32 * 4 - s.large as i32 * 5, i));
                continue;
            }
            // Join through a block another node already powers, or link to a node.
            let shared = s.near.iter().any(|&l| covered[l as usize]);
            let mut peer = None;
            if !shared {
                peer = nodes.iter().position(|(n, used, _)| {
                    let t = &spots[*n];
                    *used < LINKS[t.large as usize] - (*n == nodes[0].0) as usize
                        && (reaches(s.x, s.y, s.large, spot_load(t)) || reaches(t.x, t.y, t.large, spot_load(s)))
                });
                if peer.is_none() {
                    continue;
                }
            }
            let gain = fresh.min(room) as i32;
            // Relays head for the nearest block without power.
            let far = if gain > 0 {
                0
            } else {
                loads
                    .iter()
                    .zip(&covered)
                    .filter(|(_, &c)| !c)
                    .map(|(l, _)| (l.x - s.x).abs().max((l.y - s.y).abs()))
                    .min()
                    .unwrap_or(0)
            };
            let key = (gain * 4 - s.large as i32 * 5, -far, -(peer.is_some() as i32));
            if best.as_ref().is_none_or(|b| key > b.0) {
                best = Some((key, i, peer));
            }
        }
        let (i, peer) = if nodes.is_empty() {
            ranked.sort_by_key(|&(k, i)| (-k, i));
            let i = ranked.get(skip * 7).or(ranked.first())?.1;
            skip = 0;
            (i, None)
        } else {
            let b = best?;
            if b.0 .0 <= 0 && spots[b.1].near.iter().all(|&l| covered[l as usize]) && nodes.len() > loads.len() + 8 {
                return None;
            }
            (b.1, b.2)
        };
        let s = &spots[i];
        for (a, b) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
            if s.large || (a, b) == (0, 0) {
                taken[cell(s.x + a, s.y + b)] = true;
            }
        }
        let mut links: Vec<Pos> = Vec::new();
        let mut room = LINKS[s.large as usize] - nodes.is_empty() as usize;
        if let Some(p) = peer {
            let t = &spots[nodes[p].0];
            links.push((t.x - s.x, t.y - s.y));
            nodes[p].1 += 1;
            let back = (s.x - t.x, s.y - t.y);
            nodes[p].2.push(back);
            room -= 1;
        } else if !nodes.is_empty() {
            let l = *s.near.iter().find(|&&l| covered[l as usize])?;
            let l = loads[l as usize];
            links.push((l.x - s.x, l.y - s.y));
            room -= 1;
        }
        // Blocks only this side of the layout reaches come first.
        let mut fresh: Vec<u16> = s.near.iter().copied().filter(|&l| !covered[l as usize]).collect();
        fresh.sort_by_key(|&l| {
            let l = loads[l as usize];
            let d = (l.x - s.x).pow(2) + (l.y - s.y).pow(2);
            (d, l.x, l.y)
        });
        for l in fresh.into_iter().take(room) {
            covered[l as usize] = true;
            left -= 1;
            let l = loads[l as usize];
            links.push((l.x - s.x, l.y - s.y));
        }
        nodes.push((i, links.len(), links));
        if nodes.len() > loads.len() + 12 {
            return None;
        }
    }
    Some(
        nodes
            .into_iter()
            .map(|(i, _, links)| Node {
                x: spots[i].x,
                y: spots[i].y,
                large: spots[i].large,
                links,
            })
            .collect(),
    )
}
