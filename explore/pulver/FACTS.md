# Pulverizer, Mindustry v160.9

From the game's source at the v160.9 tag (paths below `core/src/mindustry/`), compared with `explore/facts/facts.json`.

| fact | value | where |
| --- | --- | --- |
| recipe | 1 scrap -> 1 sand | content/Blocks.java:1309, 1297 |
| craft time | 40 ticks: 1.5 scrap a second in, 1.5 sand a second out | content/Blocks.java:1299 |
| size, cost | 1x1; copper 30 + lead 25 = 55 | content/Blocks.java:1296 |
| power | 0.5 a tick, 30 a second | content/Blocks.java:1310 |
| capacity | 10 of each item | world/Block.java:77 |
| takes scrap | while it holds fewer than 10 | entities/comp/BuildingComp.java:869-871 |
| stops | when it holds 10 sand | world/blocks/production/GenericCrafter.java:205-230 |
| gives sand | one every 5 ticks to the next neighbour that takes it, and at once after a craft | GenericCrafter.java:364-366; BuildingComp.java:302-348 |
| an unloader takes | any item it holds, scrap as well as sand | world/blocks/storage/Unloader.java:121-122, BuildingComp.java:727-729 |
| progress in float | a craft takes 40 ticks, once in 69,905 times 41, never less | explore/sim2/README.md |

## Belts, and how many pulverizers each serves

Scrap in and sand out are both 1.5 a second for each machine. The rates are the tested ones that the law uses, not those the game displays.

| block | cost | rate | pulverizers | where |
| --- | --- | --- | --- | --- |
| conveyor | 1 | 4/s | 2 (2.67) | content/Blocks.java:2070-2075 |
| titanium conveyor | 3 | 11/s | 7 (7.33) | content/Blocks.java:2078-2083 |
| unloader | 55 | 11/s | 7 (7.33) | content/Blocks.java:2162-2166 |
| phase conveyor | 32 | 30/s | 20 | content/Blocks.java:2117-2123 |
| sorter, inverted sorter | 4 | at once | as the belt in front | content/Blocks.java:2129-2138 |
| underflow, overflow gate | 6 | at once | as the belt in front | content/Blocks.java:2151-2160 |
| router | 3 | holds 1 item | | content/Blocks.java:2140-2143 |
| power node | 8 | 6 tiles, 10 links | | content/Blocks.java:2483-2489 |
| large power node | 18 | 15 tiles, 15 links, 2x2 | | content/Blocks.java:2491-2496 |

The law takes a second inlet for scrap only when more than 30 a second are used. So up to 7 machines one inlet of 11/s is
enough, and from 8 to 20 the inlet has to be a phase conveyor. Outlets may be several.

## A sorter that is set to nothing

A machine is one tile, so one block can do the work of two belts. A sorter without a setting (Sorter.java, getTileTarget) lets nothing
straight through: every item turns left or right. With scrap from the north and pulverizers east and west, scrap can go only into the
pulverizers. Sand from a pulverizer can go only north, where the belt points at the sorter and refuses it, or south, the outlet. So the two
never mix, and nothing waits inside the sorter that could block it.
