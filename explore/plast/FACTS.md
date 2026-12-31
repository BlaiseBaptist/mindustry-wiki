# Plastanium compressor, Mindustry v160.9

From the game's source at the v160.9 tag, paths below `core/src/mindustry/`. The same numbers are in `explore/facts/facts.json`.

| fact | value | where |
| --- | --- | --- |
| recipe | 2 titanium + 15 oil -> 1 plastanium | content/Blocks.java:1125, 1133, 1135 |
| craft time | 60 ticks: 2 titanium and 15 oil a second in, 1 plastanium a second out | content/Blocks.java:1124, 1133 (0.25 oil a tick) |
| size, cost | 2x2; silicon 80 + lead 115 + graphite 60 + titanium 80 = 335 | content/Blocks.java:1121, 1126 |
| power | 3 a tick, 180 a second | content/Blocks.java:1134 |
| item capacity | 10 of each item (default, not changed) | world/Block.java:77 |
| oil capacity | 60, 4 seconds of work | content/Blocks.java:1123 |
| stops | when it holds 10 plastanium | world/blocks/production/GenericCrafter.java:205-213 |
| progress in float | a craft takes 60 ticks, once in 69,905 crafts 61, never fewer | explore/sim2/README.md; model/GenWetRecipes.bend (steps 8947849 of 2^29) |
| an unloader takes | any item it holds: titanium as well as plastanium | world/Block.java:108 (`unloadable`), world/blocks/storage/Unloader.java:125, 152 |

So an unloader beside a compressor can pull titanium out of it. An unset unloader does, and it can feed a neighbour that way or
leak titanium to the outlet. A set one (`plastanium`) takes only the product.

## Transport

Tested rates (model/BLOCKS.md), not the displayed ones.

| block | cost | rate | compressors it feeds with titanium | compressors whose plastanium it carries | where |
| --- | --- | --- | --- | --- | --- |
| conveyor | 1 | 4/s | 2 | 4 | content/Blocks.java:2070 |
| titanium conveyor | 3 | 11/s | 5 | 11 | content/Blocks.java:2078 |
| unloader | 55 | 11/s | 5 | 11 | content/Blocks.java:2162 |
| phase conveyor | 32 | 30/s | 15 | 30 | content/Blocks.java:2117, 0.3 power a tick when linked |

One titanium belt is enough up to five compressors. Six need 12 titanium a second, so a phase conveyor at the inlet or a second copy.

## Oil

| block | cost | holds | what it does | where |
| --- | --- | --- | --- | --- |
| conduit | 1 | 20 | gives forward only; an open end spills | content/Blocks.java:2323 |
| pulse conduit | 3 | 40 | the same | :2330 |
| liquid router | 6 | 120 | gives to all neighbours | :2346 |
| liquid junction | 12 | - | straight on | :2370 |
| bridge conduit | 12 | 100 | 4 tiles | :2375 |
| phase conduit | 42 | 100 | 12 tiles, 0.3 power a tick | :2387 |

Six compressors drink 90 oil a second. The planner takes 600 a second as the most that an outside conduit brings.
A tank that gets exactly 15 a second runs down in float arithmetic now and then: bring a little more (explore/sim2/README.md).

## Power nodes

Small: 1x1, copper 2 + lead 6 = 8, 10 links, 6 tiles. Large: 2x2, titanium 5 + lead 10 + silicon 3 = 18, 15 links, 15 tiles
(content/Blocks.java:2483-2496). A print needs one of its own.
