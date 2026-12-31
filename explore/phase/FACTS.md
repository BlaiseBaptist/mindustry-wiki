# Phase fabric in the phase weaver: the game's numbers (Mindustry v160.9)

The numbers are those of `explore/facts/facts.json` (entry `phase-weaver`), read from the game's jar. The lines are those the
compiler wrote into the same jar (`javap -c -l`), paths below `core/src/mindustry/`.

| what | number | where |
| --- | --- | --- |
| recipe | 4 thorium + 10 sand make 1 phase fabric | `content/Blocks.java:1141, 1151` |
| craft time | 120 ticks: 1/2 a second (60 ticks a second) | `content/Blocks.java:1142` |
| what one weaver uses | thorium 2, sand 5 a second | from the two rows above |
| size | 2x2 | `content/Blocks.java:1143` |
| cost | silicon 130, lead 120, thorium 75: 325 | `content/Blocks.java:1139` |
| power | 5 a tick, 300 a second; full speed only with full power | `content/Blocks.java:1152` |
| room for each item | 30 | `content/Blocks.java:1153` |
| takes | only thorium and sand, while it holds fewer than 30 of that item | `world/blocks/production/GenericCrafter.java:369`, `entities/comp/BuildingComp.java:869-871` |
| stops | with 30 phase fabric in it: it works while it holds at most 29 | `GenericCrafter.java:206-233` |
| progress | a 32-bit float, 1/120 a tick: a craft takes 120 ticks, and 121 once in about 14,000 | `GenericCrafter.java:238-266`; the count from `explore/sim2/README.md` |
| gives away | the finished item at once to the next neighbour in turn that takes it, and every 5 ticks one more of those that wait | `GenericCrafter.java:309-352`, `world/Block.java:445` |
| an unloader can take | all three: thorium, sand and phase fabric (`unloadable` is true). It can put thorium and sand in | `world/Block.java:108`, `world/blocks/storage/Unloader.java:121-122` |
| order of the items | sand 4, thorium 7, phase fabric 11: an unset unloader starts at sand | `content/Items.java:16-35` |

Phase fabric is itself the material of a phase conveyor (5 each), so a print with one needs some to begin with.

## What a belt or unloader can feed

Rates as tested in the game (`model/DISTRIBUTION.md`), not the nominal ones.

| block | cost | items a second | weavers it feeds with sand (5/s) | with thorium (2/s) | whose phase it carries (1/2/s) |
| --- | ---: | ---: | ---: | ---: | ---: |
| conveyor | 1 | 4 | **0**: 4/5 of one | 2 | 8 |
| titanium, armored conveyor | 3 | 11 | 2 | 5 | 22 |
| unloader | 55 | 11 | 2 | 5 | 22 |
| phase conveyor | 32 | 30 | 6 | 15 | 60 |
| junction, sorter, gate | 3, 4, 6 | what the belt outside brings | | | |

So the sand decides: a plain conveyor doesn't even feed one weaver, a titanium one feeds two. From three weavers on (15 sand a second)
a sand inlet has to be a phase conveyor, or a block that hands on at once with a faster line outside. From seven on not even a phase
conveyor is enough (35 a second), and a print needs a second sand inlet. That is why one blueprint sensibly has at most six weavers.
An unloader that moves everything a weaver needs (7 a second) can do so for one.

## Power nodes

| node | size | cost | links | range in tiles | where |
| --- | ---: | ---: | ---: | ---: | --- |
| small | 1 | 8 | 10 | 6 | `content/Blocks.java:2483-2489` |
| large | 2 | 18 | 15 | 15 | `content/Blocks.java:2491-2496` |

Every print needs one of its own. The phase conveyor needs power too (0.3 a tick).
