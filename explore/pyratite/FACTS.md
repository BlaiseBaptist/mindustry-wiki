# Pyratite in the pyratite mixer: the game's numbers (Mindustry v160.9)

Line numbers are those the compiler wrote into `server-release.jar` (v160.9), read with `javap -l`; the numbers themselves were read from
the same jar by `explore/facts/DumpFacts.java` (branch t3/finish-bend-proof, `explore/facts/facts.json`, entry `pyratite-mixer`). Paths are below `core/src/mindustry/`.

| what | number | where |
| --- | --- | --- |
| recipe | 2 lead + 2 sand + 1 coal make 1 pyratite | `content/Blocks.java:1194, 1203` |
| craft time | 80 ticks, the default of the class; 3/4 a second (60 ticks a second) | `world/blocks/production/GenericCrafter.java`, field `craftTime` |
| what one mixer uses | lead 3/2, sand 3/2, coal 3/4 a second | from the two rows above |
| size | 2x2 | `content/Blocks.java:1198` |
| cost | copper 50, lead 25: 75 | `content/Blocks.java:1192` |
| power | 0.2 a tick, 12 a second; at full power only it works at full speed | `content/Blocks.java:1202` |
| room for each item | 10 (default `itemCapacity`); it takes lead, sand and coal while it has fewer than 10 of that item | `GenericCrafter.java:369`, `gen/Building.java` |
| stops | with 10 pyratite in it: it works while it has at most 9 | `GenericCrafter.java:206-233` |
| progress | a 32-bit float, 1/80 a tick: a craft takes 80 ticks, and 81 once in about 21,000 | `GenericCrafter.java:238-266`; proved for the start in `model/PyraClock.bend`, count from `explore/sim2/README.md` |
| gives away | the finished item at once to the next neighbour in turn that takes it, and every 5 ticks one more | `GenericCrafter.java:309-352`, `gen/Building.java:653-685, 1822-1833` |
| an unloader can take | all four: lead, sand, coal and pyratite (`unloadable` is true) | `world/blocks/storage/Unloader.java:166-203`, `gen/Building.java:589` |

## Blocks used in the prints

| block | cost | what counts here | where |
| --- | --- | --- | --- |
| conveyor | 1 | holds 3; plan for 4 items a second (tested), so 4/(3/2) = 2 mixers' lead or sand, 5 mixers' coal or pyratite | `content/Blocks.java:2070-2076`, `Conveyor.java:255-384` |
| titanium conveyor | 3 | 11 a second (tested): lead or sand for 7 mixers, coal for 14 | `content/Blocks.java:2078-2083` |
| sorter, inverted sorter | 4 | hands on at once, holds nothing; an item passes at most two such blocks in a row | `content/Blocks.java:2129-2138`, `Sorter.java:97-142` |
| overflow, underflow gate | 6 | the same | `content/Blocks.java:2151-2160`, `OverflowGate.java:39-80` |
| unloader | 55 | one item each 60/11 ticks, 11 a second: all five items of a craft for 2 mixers (11 / 3.75) | `content/Blocks.java:2162-2166`, `Unloader.java:166-203` |
| power node | 8 | 6 tiles, 10 links | `content/Blocks.java:2483-2489` |
| large power node | 18 | 2x2, 15 tiles, 15 links | `content/Blocks.java:2491-2496` |

What one edge of a print can carry: each inlet on a titanium conveyor 11 a second, on an instant block what the belt outside brings. So the
three items need three supply lines up to 7 mixers, and one outlet by a plain conveyor is enough for 5 mixers.
