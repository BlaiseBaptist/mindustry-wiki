# Graphite press, Mindustry v160.9

From the game's source at the v160.9 tag, paths below `core/src/mindustry/`. The same numbers are in
`explore/facts/facts.json` (branch t3/finish-bend-proof).

| fact | value | where |
| --- | --- | --- |
| recipe | 2 coal -> 1 graphite | content/Blocks.java:1045, 1050 |
| craft time | 90 ticks (1.5 s): 4/3 coal a second in, 2/3 graphite a second out | content/Blocks.java:1046 |
| size, cost | 2x2; copper 75 + lead 30 = 105 | content/Blocks.java:1047, 1042 |
| power | none (no consumePower) | content/Blocks.java:1041-1051 |
| capacity | 10 of each item | world/Block.java:77 (itemCapacity, not changed by the press) |
| takes coal | while it holds fewer than 10 | entities/comp/BuildingComp.java:869-871 |
| stops | when it holds 10 graphite | world/blocks/production/GenericCrafter.java:205-230 |
| gives graphite | one item every 5 ticks to the next neighbour that takes it, and at once after a craft (offload) | GenericCrafter.java:364-366; BuildingComp.java:302-330, 332-348 |
| an unloader takes | any item it holds, coal as well as graphite | world/Block.java:108 (unloadable), world/blocks/storage/Unloader.java:121-122, BuildingComp.java:727-729 |
| progress in float | gains 11930465 / 2^30 a tick; a craft takes 90 ticks, now and then 89, never 91 | GenericCrafter.java:205-230; proved in model/PressClock.bend |

## Transport

The rate that counts is the tested one (model/BLOCKS.md), never what the game displays.

| block | cost | rate | presses it can feed with coal | presses whose graphite it can carry | where |
| --- | --- | --- | --- | --- | --- |
| conveyor | 1 | 4/s | 3 | 6 | content/Blocks.java:2070-2075 |
| titanium conveyor | 3 | 11/s | 8 | 16 | content/Blocks.java:2078-2082 |
| unloader | 55 | 11/s (one item every 60/11 ticks) | 8 | 16 | content/Blocks.java:2162-2164, Unloader.java:104 |
| sorter, inverted sorter | 4 | hands on at once, holds nothing | | | content/Blocks.java:2129-2137 |
| router | 3 | holds 1 item | | | content/Blocks.java:2140 |
| overflow gate, underflow gate | 6 | hands on at once, holds nothing | | | content/Blocks.java:2151-2159 |

`explore/facts/FACTS.md` gives a displayed speed of 11 for the titanium conveyor; the source says 10 (Blocks.java:2082).
Nothing here uses it.
