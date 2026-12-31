# Writes sim/: explore/sim2's library with a crafter for any recipe of one or two items instead
# of the smelter, and the fix for unlinked phase inlets. Item slots stay "sand", "coal", "silicon".
import pathlib, re
here = pathlib.Path(__file__).parent
src, out = here / "../../sim2/src", here / "sim/src"
out.mkdir(parents=True, exist_ok=True)
def sub(s, a, b, n=1):
    assert s.count(a) == n, (a, s.count(a))
    return s.replace(a, b)
for f in src.glob("*.rs"):
    if f.name == "main.rs": continue
    s = f.read_text()
    if f.name == "print.rs":
        s = sub(s, "(options.via == Via::Belt || options.rate(i.item, i.rate) > 11.0)", "(options.via == Via::Belt || options.rate(i.item, i.rate) > 11.0 || tile.to.is_none())")
        s = sub(s, 'site.grid.insert(0, node.ok_or("no power node for the grid")?);', "if let Some(k) = node { site.grid.insert(0, k); }")
        # A bridge without a link of its own is fed the same way.
        s = sub(s, "if tile.block == Block::Phase && (", "if tile.block == Block::Bridge && tile.to.is_none() {\n                end = step(end, i.from, 2);\n                let mut p = Place::new(Block::Bridge, end.0, end.1, back);\n                p.to = Some((i.x, i.y));\n                entry = push(&mut site, p);\n            } else if tile.block == Block::Phase && (")
    if f.name == "world.rs":
        s = sub(s, "&& self.info[me].powered\n            && o.items[COAL as usize] >= 1\n            && o.items[SAND as usize] >= 2",
                   "&& (!recipe().power || self.info[me].powered)\n            && o.items[COAL as usize] >= recipe().need[1]\n            && o.items[SAND as usize] >= recipe().need[0]")
        s = sub(s, "o.items[COAL as usize] -= 1;", "o.items[COAL as usize] -= recipe().need[1];")
        s = sub(s, "o.items[SAND as usize] -= 2;", "o.items[SAND as usize] -= recipe().need[0];")
        s = sub(s, "{ 1.0 } else { 40.0 }", "{ 1.0 } else { recipe().ticks as f32 }")
        s = sub(s, "1f32 / 40f32", "1f32 / recipe().ticks as f32", 2)
        s = sub(s, "o.adds != 40", "o.adds != recipe().ticks")
        s = sub(s, "item <= COAL && self.ovens", "item <= COAL && recipe().need[item as usize] > 0 && self.ovens")
    if f.name == "lib.rs":
        s += """
/// need: sand and coal for a craft of `ticks` ticks.
#[derive(Clone, Copy, Debug)]
pub struct Recipe { pub need: [u32; 2], pub ticks: u32, pub power: bool }
pub static RECIPE: std::sync::OnceLock<Recipe> = std::sync::OnceLock::new();
pub fn recipe() -> Recipe { *RECIPE.get_or_init(|| Recipe { need: [2, 1], ticks: 40, power: true }) }
"""
    (out / f.name).write_text(s)
(here / "sim/Cargo.toml").write_text('[package]\nname = "sim2"\nversion = "0.1.0"\nedition = "2021"\n')
