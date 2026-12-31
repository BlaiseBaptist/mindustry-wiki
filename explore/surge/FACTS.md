# Surge smelter, Mindustry v160.9

Read from the game's source at the v160.9 tag, paths below `core/src/mindustry/`. `explore/facts/facts.json` has the same numbers from the jar.

| fact | value | where |
| --- | --- | --- |
| recipe | 3 copper + 4 lead + 2 titanium + 3 silicon -> 1 surge alloy | content/Blocks.java:1159, 1167 |
| craft time | 75 ticks (1.25 s): 0.8 surge alloy a second | content/Blocks.java:1160 |
| size, cost | 3x3; silicon 80 + lead 80 + thorium 70 = 230 | content/Blocks.java:1161, 1157 |
| power | 4 a tick, 240 a second | content/Blocks.java:1166 |
| capacity | 20 of each item (the block's own number, not the default of 10) | content/Blocks.java:1163 |
| takes an input | while it holds fewer than 20 of it | world/blocks/production/GenericCrafter.java:368-370; entities/comp/BuildingComp.java (acceptItem) |
| stops | when it holds 20 surge alloy | GenericCrafter.java:204-211 |
| gives surge alloy | one item every 5 ticks to the next neighbor that takes it, and at once after a craft | GenericCrafter.java (dumpOutputs, offload) |
| an unloader takes | any item it holds: the four inputs as well as surge alloy | world/Block.java:108 (unloadable), BuildingComp.java:727-728 |
| progress in float | gains 7158279 / 2^29 a tick; a craft takes 75 ticks, once in 21,437 crafts 76 | explore/sim2/README.md, model/GenRecipes.bend |

## What one machine moves

Tested rates (model/BLOCKS.md), not what the game displays.

| item | a second for one machine | machines on a conveyor (4/s) | on a titanium conveyor or an unloader (11/s) | on a phase conveyor (30/s) |
| --- | --- | --- | --- | --- |
| copper | 2.4 | 1.66 | 4.58 | 12.5 |
| lead | 3.2 | 1.25 | 3.43 | 9.37 |
| titanium | 1.6 | 2.5 | 6.87 | 18.75 |
| silicon | 2.4 | 1.66 | 4.58 | 12.5 |
| surge alloy | 0.8 | 5 | 13.75 | 37.5 |
| the four inputs together | 9.6 | 0.41 | 1.14 | 3.12 |

So a plain conveyor brings enough of each item for one machine, for two only the titanium. One unset unloader can hand all four inputs on to one
further machine (9.6 of 11 a second). From four machines on, lead needs a phase conveyor as its inlet.

## Costs of the other blocks

Conveyor 1, titanium conveyor 3, junction 3, router 3, sorters 4, gates 6, distributor (2x2) 8, power node 8, large node (2x2) 18, bridge 12,
phase conveyor 32, unloader 55: Blocks.java:2070-2168 and 2483-2496. Range of a node 6 tiles, 10 links; large node 15 tiles, 15 links.
