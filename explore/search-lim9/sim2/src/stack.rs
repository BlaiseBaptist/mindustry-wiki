//! Which plastanium conveyors load, move or unload. The game works this out whenever a neighbor is
//! placed, from the neighbors' own current choices, so this replays the placements.
use crate::{Block, Place, D4};
use crate::world::Dock;

struct Net<'a> {
    places: &'a [Place],
    near: &'a [Vec<usize>],
    dock: Vec<Dock>,
    busy: Vec<bool>,
    placed: usize,
}

impl Net<'_> {
    fn is(&self, i: usize) -> bool {
        self.places[i].block == Block::Plastanium
    }
    fn at(&self, i: usize, dir: usize) -> Option<usize> {
        let (x, y) = (self.places[i].x + D4[dir].0, self.places[i].y + D4[dir].1);
        self.places[..self.placed].iter().position(|q| {
            let s = q.block.size();
            (q.x..q.x + s).contains(&x) && (q.y..q.y + s).contains(&y)
        })
    }
    /// `blends(tile, rotation, direction)`
    fn blends(&self, i: usize, direction: usize) -> bool {
        let p = &self.places[i];
        let side = (p.rot + 4 - direction) % 4;
        let Some(o) = self.at(i, side) else { return false };
        let q = &self.places[o];
        if !q.block.outputs_items() {
            return false;
        }
        let rotated = q.block.rotates() && !(self.is(o) && self.dock[o] == Dock::Unload);
        let faces = |a: (i32, i32), rot: usize, b: (i32, i32)| (a.0 + D4[rot].0, a.1 + D4[rot].1) == b;
        let ahead = faces(p.origin(), p.rot, q.origin());
        let faced = faces(q.origin(), q.rot, p.origin());
        if self.dock[i] == Dock::Load {
            return ahead || !rotated || faced;
        }
        self.is(o) && (ahead || !rotated && (side + 2) % 4 == p.rot || rotated && faced)
    }
    /// `onProximityUpdate`
    fn refresh(&mut self, i: usize) {
        if !self.is(i) {
            return;
        }
        let before = self.dock[i];
        self.dock[i] = Dock::Move;
        let straight = !self.blends(i, 1) && !self.blends(i, 3);
        let back = self.at(i, (self.places[i].rot + 2) % 4);
        if straight
            && self.blends(i, 0)
            && (!self.blends(i, 2) || back.is_some_and(|b| self.is(b) && self.dock[b] == Dock::Unload))
        {
            self.dock[i] = Dock::Load;
        }
        if straight && !self.blends(i, 0) && self.blends(i, 2) {
            self.dock[i] = Dock::Unload;
        }
        let near: Vec<usize> = self.near[i].iter().copied().filter(|&j| j < self.placed).collect();
        if self.dock[i] == Dock::Load && near.iter().any(|&j| self.is(j) && self.at(j, self.places[j].rot) == Some(i)) {
            self.dock[i] = Dock::Move;
        }
        if self.dock[i] != before {
            self.busy[i] = true;
            for j in near {
                if !(self.is(j) && self.busy[j] && self.dock[j] != Dock::Unload) {
                    self.refresh(j);
                }
            }
            self.busy[i] = false;
        }
    }
}

pub(crate) fn docks(places: &[Place], near: &[Vec<usize>]) -> Vec<Dock> {
    let n = places.len();
    let mut net = Net { places, near, dock: vec![Dock::Move; n], busy: vec![false; n], placed: 0 };
    if !places.iter().any(|p| p.block == Block::Plastanium) {
        return net.dock;
    }
    for i in 0..n {
        net.placed = i + 1;
        net.refresh(i);
        for &j in near[i].iter().filter(|&&j| j < i) {
            net.refresh(j);
        }
    }
    net.dock
}
