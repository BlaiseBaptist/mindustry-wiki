use std::collections::HashMap;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Block { Smelter, Conveyor, Titanium, Node }

/// 0 east, 1 north, 2 west, 3 south (as in the game).
pub type Dir = u8;
pub const DX: [i32; 4] = [1, 0, -1, 0];
pub const DY: [i32; 4] = [0, 1, 0, -1];

#[derive(Clone, Debug)]
pub struct Tile { pub block: Block, pub x: i32, pub y: i32, pub rot: Dir }

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Item { Coal = 0, Sand = 1, Silicon = 2 }

/// An inlet: the belt (tile index), the item, the outside direction it is fed from
/// (pointing from the belt to the outside tile), and its rate in items per tick (num/den).
#[derive(Clone, Debug)]
pub struct Inlet { pub tile: usize, pub item: Item, pub from: Dir, pub num: u64, pub den: u64 }

#[derive(Clone, Debug, Default)]
pub struct Layout {
    pub tiles: Vec<Tile>,
    pub inlets: Vec<Inlet>,
    /// Laser links (node tile index, target tile index: smelter or node), undirected.
    pub links: Vec<(usize, usize)>,
    /// The node the outside grid attaches to.
    pub grid: Option<usize>,
    /// Experiments only: the picture repeats every `wrap` columns (a strip without ends).
    pub wrap: Option<i32>,
}

impl Block {
    pub fn size(self) -> i32 { if self == Block::Smelter { 2 } else { 1 } }
    pub fn cost(self) -> u32 { match self { Block::Smelter => 55, Block::Conveyor => 1, Block::Titanium => 3, Block::Node => 8 } }
    pub fn is_belt(self) -> bool { matches!(self, Block::Conveyor | Block::Titanium) }
}

impl Layout {
    /// Tight box: (left, bottom, right, top), inclusive.
    pub fn bbox(&self) -> (i32, i32, i32, i32) {
        let (mut l, mut b, mut r, mut t) = (i32::MAX, i32::MAX, i32::MIN, i32::MIN);
        for q in &self.tiles {
            l = l.min(q.x); b = b.min(q.y);
            r = r.max(q.x + q.block.size() - 1); t = t.max(q.y + q.block.size() - 1);
        }
        if let Some(w) = self.wrap { l = 0; r = w - 1; }
        (l, b, r, t)
    }
    pub fn dims(&self) -> (i32, i32) { let (l, b, r, t) = self.bbox(); (r - l + 1, t - b + 1) }
    pub fn area(&self) -> i64 { let (w, h) = self.dims(); w as i64 * h as i64 }
    pub fn cost(&self) -> u32 { self.tiles.iter().map(|t| t.block.cost()).sum() }
    pub fn smelters(&self) -> usize { self.tiles.iter().filter(|t| t.block == Block::Smelter).count() }
    /// Map from covered tile to tile index; None if two blocks overlap.
    pub fn grid_map(&self) -> Option<HashMap<(i32, i32), usize>> {
        let mut m = HashMap::new();
        for (i, q) in self.tiles.iter().enumerate() {
            for dx in 0..q.block.size() { for dy in 0..q.block.size() {
                let x = match self.wrap { Some(w) => (q.x + dx).rem_euclid(w), None => q.x + dx };
                if m.insert((x, q.y + dy), i).is_some() { return None; }
            } }
        }
        Some(m)
    }

    /// Rows from the top. `> ^ < v` conveyors, `r u l D` titanium, `S` a smelter's lower left
    /// tile with `s` for its others, `N` a node, `.` empty.
    /// If `border` is set the picture has one extra tile all round: `c` / `a` there marks a coal /
    /// sand feed entering the ring belt next to it. Tile order: smelters, then belts row by row
    /// from the bottom, then nodes (smelters first fixes the neighbour order, see MACHINE.md).
    pub fn parse(rows: &[&str], border: bool) -> Layout {
        let h = rows.len() as i32;
        let w = rows.iter().map(|r| r.chars().count()).max().unwrap() as i32;
        let at = |x: i32, y: i32| -> char {
            if x < 0 || y < 0 || x >= w || y >= h { return '.'; }
            rows[(h - 1 - y) as usize].chars().nth(x as usize).unwrap_or('.')
        };
        let o = if border { 1 } else { 0 };
        let mut sm = vec![]; let mut belts = vec![]; let mut nodes = vec![];
        for y in 0..h { for x in 0..w {
            let c = at(x, y);
            if border && (x == 0 || y == 0 || x == w - 1 || y == h - 1) { continue; }
            let (px, py) = (x - o, y - o);
            if let Some(d) = ">^<v".find(c) { belts.push(Tile { block: Block::Conveyor, x: px, y: py, rot: d as u8 }); }
            else if let Some(d) = "rulD".find(c) { belts.push(Tile { block: Block::Titanium, x: px, y: py, rot: d as u8 }); }
            else if c == 'S' { sm.push(Tile { block: Block::Smelter, x: px, y: py, rot: 0 }); }
            else if c == 'N' { nodes.push(Tile { block: Block::Node, x: px, y: py, rot: 0 }); }
        } }
        let mut l = Layout::default();
        l.tiles.extend(sm); l.tiles.extend(belts); l.tiles.extend(nodes);
        if border {
            let m = l.grid_map().expect("overlap");
            for y in 0..h { for x in 0..w {
                let c = at(x, y);
                let item = match c { 'c' => Item::Coal, 'a' => Item::Sand, _ => continue };
                if !(x == 0 || y == 0 || x == w - 1 || y == h - 1) { continue; }
                for d in 0..4u8 {
                    let (nx, ny) = (x - o + DX[d as usize], y - o + DY[d as usize]);
                    if let Some(&i) = m.get(&(nx, ny)) {
                        if l.tiles[i].block.is_belt() {
                            l.inlets.push(Inlet { tile: i, item, from: (d + 2) % 4, num: 0, den: 1 });
                        }
                    }
                }
            } }
        }
        l
    }

    pub fn render(&self) -> Vec<String> {
        let (l, b, r, t) = self.bbox();
        let (w, h) = ((r - l + 3) as usize, (t - b + 3) as usize);
        let mut g = vec![vec!['.'; w]; h];
        for q in &self.tiles {
            let (x, y) = ((q.x - l + 1) as usize, (q.y - b + 1) as usize);
            match q.block {
                Block::Smelter => { let x1 = if self.wrap.is_some() && x + 1 > (r - l + 1) as usize { 1 } else { x + 1 }; g[y][x] = 'S'; g[y][x1] = 's'; g[y + 1][x] = 's'; g[y + 1][x1] = 's'; }
                Block::Conveyor => g[y][x] = ">^<v".chars().nth(q.rot as usize).unwrap(),
                Block::Titanium => g[y][x] = "rulD".chars().nth(q.rot as usize).unwrap(),
                Block::Node => g[y][x] = 'N',
            }
        }
        for g0 in g.iter_mut() { for c in g0.iter_mut() { if *c == '.' { *c = ' '; } } }
        for row in 1..h - 1 { for col in 1..w - 1 { if g[row][col] == ' ' { g[row][col] = '.'; } } }
        for i in &self.inlets {
            let q = &self.tiles[i.tile];
            let (x, y) = ((q.x - l + 1 + DX[i.from as usize]) as usize, (q.y - b + 1 + DY[i.from as usize]) as usize);
            g[y][x] = if i.item == Item::Coal { 'c' } else { 'a' };
        }
        g.iter().rev().map(|r| r.iter().collect::<String>()).collect()
    }
}

impl Layout {
    /// Exact form (tile order kept): one line per tile, inlet, link and the grid node.
    pub fn to_text(&self) -> String {
        let mut s = String::new();
        for t in &self.tiles { s += &format!("tile {} {} {} {}\n", match t.block { Block::Smelter => "smelter", Block::Conveyor => "conveyor", Block::Titanium => "titanium", Block::Node => "node" }, t.x, t.y, t.rot); }
        for i in &self.inlets { s += &format!("inlet {} {} {} {} {}\n", i.tile, if i.item == Item::Coal { "coal" } else { "sand" }, i.from, i.num, i.den); }
        for (a, b) in &self.links { s += &format!("link {a} {b}\n"); }
        if let Some(g) = self.grid { s += &format!("grid {g}\n"); }
        s
    }
    pub fn from_text(s: &str) -> Layout {
        let mut l = Layout::default();
        for line in s.lines() {
            let f: Vec<&str> = line.split_whitespace().collect();
            if f.is_empty() || f[0].starts_with('#') { continue; }
            let n = |i: usize| -> i64 { f[i].parse().unwrap() };
            match f[0] {
                "tile" => l.tiles.push(Tile { block: match f[1] { "smelter" => Block::Smelter, "conveyor" => Block::Conveyor, "titanium" => Block::Titanium, _ => Block::Node }, x: n(2) as i32, y: n(3) as i32, rot: n(4) as u8 }),
                "inlet" => l.inlets.push(Inlet { tile: n(1) as usize, item: if f[2] == "coal" { Item::Coal } else { Item::Sand }, from: n(3) as u8, num: n(4) as u64, den: n(5) as u64 }),
                "link" => l.links.push((n(1) as usize, n(2) as usize)),
                "grid" => l.grid = Some(n(1) as usize),
                _ => panic!("bad line {line}"),
            }
        }
        l
    }
}

impl Layout {
    /// Tile order: smelters, belts (row by row from the bottom), nodes. Links are dropped.
    pub fn normalize(&mut self) {
        let n = self.tiles.len();
        let mut idx: Vec<usize> = (0..n).collect();
        let rank = |b: Block| match b { Block::Smelter => 0, Block::Node => 2, _ => 1 };
        idx.sort_by_key(|&i| (rank(self.tiles[i].block), self.tiles[i].y, self.tiles[i].x));
        let mut inv = vec![0; n];
        for (new, &old) in idx.iter().enumerate() { inv[old] = new; }
        self.tiles = idx.iter().map(|&o| self.tiles[o].clone()).collect();
        for i in self.inlets.iter_mut() { i.tile = inv[i.tile]; }
        self.links.clear(); self.grid = None;
    }

    /// Repeats the columns [from, from + p) r more times, moving everything to their right.
    pub fn stretch(&self, from: i32, p: i32, r: i32) -> Layout {
        let mut l = Layout::default();
        let mut map = vec![];
        for (i, t) in self.tiles.iter().enumerate() {
            let reps: Vec<i32> = if t.x >= from + p { vec![t.x + r * p] } else if t.x >= from { (0..=r).map(|j| t.x + j * p).collect() } else { vec![t.x] };
            for x in reps { map.push(i); l.tiles.push(Tile { x, ..t.clone() }); }
        }
        for (new, &old) in map.iter().enumerate() {
            for inl in &self.inlets { if inl.tile == old { l.inlets.push(Inlet { tile: new, ..inl.clone() }); } }
        }
        l.normalize();
        l
    }
}
