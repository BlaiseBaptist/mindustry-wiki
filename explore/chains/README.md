# Whole chains in one blueprint

Laws: `model/LinkLaw.bend` (joining), `LinkMill`, `LinkHerd`, `LinkUse`, `LinkChains` (crafters), `LinkNot` (what is false), `LinkSize` (size), `ChainRule` (when a
chain print is best). Numbers of the game: `explore/facts/FACTS.md` on t3/finish-bend-proof, commit 9490eb4, with the source lines.

## The chains the calculator offers on Serpulo

A crafter is part of a chain when another crafter can make one of its inputs. The recipes are in `build/site/calc/data.json`; `use.ITEM=RECIPE` in the
address picks the maker of an item (gen/calc.js:37). Without it sand, coal, oil and the like come from drills, pumps or outside.

| final | middle items a crafter can make |
| --- | --- |
| silicon (smelter) | sand: pulverizer or disassembler; coal: centrifuge (oil: spore press; spores: cultivator) |
| silicon (crucible) | the same, and pyratite |
| metaglass | sand |
| pyratite | sand, coal |
| graphite (press, multi-press) | coal |
| plastanium | oil from spore presses (spores: cultivator), titanium from a separator |
| phase fabric | sand |
| surge alloy | silicon (and its sand and coal), copper, lead, titanium from a separator |
| blast compound | pyratite (and its sand), spores |
| copper, lead, titanium, graphite (separator, disassembler) | slag from melters |
| cryofluid | titanium from a separator |
| units | silicon, metaglass, graphite, plastanium, phase, surge and all their middle items |

Made today for one final crafter (`node explore/chains/measure.mjs OUT NAME=HASH`; all in one copy unless said):

| request | today | cost | layout |
| --- | --- | --- | --- |
| silicon 1.5, pulverizers | 4x5 | 386 | hub |
| silicon 1.5, coal from spores | 6x13 | 1385 | hub and liquid bank |
| silicon 5.33, crucible, pyratite | two 5x9, score 108 | 1081 | hub |
| metaglass 2, pulverizers | 4x5 | 451 | hub |
| pyratite 0.75, pulverizers | 3x6 | 297 | hub |
| graphite 0.67, coal from spores | 6x11 | 1562 | hub and liquid bank |
| copper 0.71, separator, melter | 7x4 | 463 | hub |
| plastanium 1, spore press and cultivators | 22x6 | 2561 | hub and liquid bank |
| phase fabric 0.5, pulverizers | 4x7 | 1122 | hub |
| surge alloy 0.8, own silicon | 4x9 | 568 | hub |
| surge alloy 0.8, own silicon and sand | 9x14 | 674 | belt snake |
| blast compound 0.75, own pyratite and sand, spores from outside | 6x12 | 1251 | hub |
| blast compound 0.75, spores from cultivators | 11x7 | 1349 | hub and liquid bank |
| dagger 1.2 a minute, own silicon and sand | 12x4 | 509 | unit tree |

How a layout comes about (gen/blueprint.js and its Rust port packages/blueprint): `factory.rs` builds several kinds and keeps the best score.
- **Hub** (`hub_anneal.rs`, `hub_ports.rs`): a container or vault in the middle; crafters around it give into it; unloaders hand each item on. It
  wins most small chains. The hub alone is 4 or 9 tiles, and each unloader is one more and costs 55.
- **Rows on a bus** (`layout/bus.rs`, `lanes.rs`), a **belt snake** (`layout/flush.rs`), and banks for one recipe (`layout/alloys.rs`, `pyratite.rs`, ...).
- **Unit tree** (`unit_tree.rs`, `unit_modules.rs`): factory and reconstructors as a tree, crafters flush against them.
- `shrink.rs`, `layout/compact.rs` push the result together; `tile_copies.rs` joins copies.
The labels in the last column are read off the blocks used, not off a record of the generator.

## Before and after

Fixtures: `tests/fixtures/chains/NAME.b64` (schematic) and `NAME.json` (ports). Score = tiles x copies x 1.2^(copies - 1). Costs on both sides are from the
game's data (Try.java writes them into the fixtures).

| request | today: size, cost | better: size, cost, fixture | proved least score |
| --- | --- | --- | --- |
| silicon 1.5 | 4x5 = 20, 386 | 3x3 = 9, 181, silicon-9 | 9 |
| silicon 3 | 5x8 = 40, 961 | two silicon-9, score 21.6, 362 | - |
| metaglass 1.5 | 3x5 = 15, 341 | 4x2 = 8, 187, metaglass-8-cheap | 8 |
| metaglass 2 | 4x5 = 20, 451 | 3x3 = 9, 246, metaglass-9 | 9 |
| metaglass 3 | 4x7 = 28, 594 | 5x3 = 15, 372, metaglass-15 | - |
| metaglass 4 | 7x5 = 35, 979 | 4x4 = 16, 432, metaglass-16 | - |
| pyratite 0.75 | 3x6 = 18, 297 | 4x2 = 8, 145, pyratite-8-cheap | 8 |
| pyratite 1.5 | 4x8 = 32, 847 | 6x3 = 18, 287, pyratite-18 | - |

metaglass-8 (190) and pyratite-8 (146) cost a little more and fall behind less at the start. The gain comes from leaving out the hub: pulverizers touch the
crafter and hand their sand over themselves, and one sorter or gate serves as inlet, splitter and outlet.
"Proved least" is ChainRule.nine_best and eight_best with LinkSize: it needs a crafter, the pulverizers, a node and a port side for each item. That
only pulverizers can make the sand in so little room is read off the recipes (the disassembler alone is 3x3).

**Tested, not proved.** Each fixture: 40 runs of 1200 s in the real game (`try.sh`), at full load, with shuffled build orders and supplies that are lazy, eager or
random within AnySupply.Fair: no failure, and no further behind in the second half than in the first. And `sim.sh`: dumper/Sim.java with steady supply makes the
asked rate exactly. (Sim crashes when an inlet block has no store, like a sorter; sim.sh runs a copy without that one check for such blocks.)
Short tests aren't enough: for two machines of silicon in 6x3 and of pyratite in 5x3 the finder has many prints that pass eight runs of 90 s, and each one tried
longer failed for some build order (between one in 10 and one in 40). No silicon print with two smelters survived (6x3, 5x4, 7x3), so two copies are the best known.
No large node is used: these machines all lie within reach of a small one, which is 1 tile instead of 4 and costs 8 instead of 18 (FACTS.md).

## Programs
`find/` looks for layouts (annealing over what items can reach); `scratch/hard.sh` tests what it finds; `Try.java`, `try.sh` the game runs;
`invariant.py` tests the invariant of LinkMill on random crafters; `verify.sh` checks the proofs; `measure.mjs` today's blueprints.
