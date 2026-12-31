# Blast compound in the blast mixer: the game's numbers (Mindustry v160.9)

The numbers are those of `explore/facts/facts.json`, entry `blast-mixer`, read from `server-release.jar`. The line numbers were read from
the same jar with `javap -l` (of `mindustry.content.Blocks$136` for the mixer; those of the shared classes are from `explore/pyratite/FACTS.md` on
claude/bend2-pyratite). Paths are below `core/src/mindustry/`.

| what | number | where |
| --- | --- | --- |
| recipe | 1 pyratite + 1 spore pod make 1 blast compound | `content/Blocks.java:1210, 1216` |
| craft time | 80 ticks, the default of the class; 3/4 a second (60 ticks a second) | `world/blocks/production/GenericCrafter.java:41` |
| what one mixer uses and makes | pyratite 3/4, spore pods 3/4, blast compound 3/4 a second | from the two rows above |
| size | 2x2 | `content/Blocks.java:1211` |
| cost | lead 30, titanium 20: 50 | `content/Blocks.java:1207` |
| power | 0.4 a tick, 24 a second; it slows down with less | `content/Blocks.java:1217` |
| room for each item | 10 (default `itemCapacity`, `world/Block.java:77`): it takes an item while it has fewer than 10 of it | `GenericCrafter.java:369` |
| stops | with 10 blast compound in it | `GenericCrafter.java:206-233` |
| progress | a 32-bit float, 1/80 a tick: a craft takes 80 ticks, and 81 once in about 21,000 | `GenericCrafter.java:238-266` |
| gives away | the finished item at once to the next neighbour in turn that takes it, and every 5 ticks one more | `GenericCrafter.java:309-352` |
| an unloader can take | all three: pyratite, spore pods and blast compound (`unloadable` is true) | `world/blocks/storage/Unloader.java:166-203` |

In the order of the game's ids the items are spore pod (13), blast compound (14), pyratite (15): places 0, 1, 2 in `GenRecipes.blast_compound`. For
metaglass they are lead, metaglass, sand. So the two recipes are the same but for the craft time (80, not 30), the cost and the power, and
every print for kilns is one for blast mixers with lead read as spore pods and sand as pyratite.

## What a belt, an unloader and a node are enough for

Tested rates, not the nominal ones (`explore/facts/FACTS.md`).

| block | cost | rate | enough for |
| --- | ---: | --- | --- |
| conveyor | 1 | 4 a second | one item of 5 mixers (3.75), or the blast compound of 5 |
| titanium conveyor | 3 | 11 | one item of 14 mixers |
| unloader | 55 | 11 | everything that goes into and out of 4 mixers (9) |
| phase conveyor | 32 | 30 | one item of 40 mixers; needs power |
| power node | 8 | - | 6 tiles, 10 links |
| large power node | 18 | - | 2x2, 15 tiles, 15 links |

With pyratite made in the print: one pyratite mixer (2x2, cost 75, 12 power a second, 1 coal + 2 lead + 2 sand in 80 ticks) feeds exactly one blast
mixer, as both take 80 ticks. The items from outside are then spore pods and coal at 3/4, lead and sand at 3/2 a second for each blast mixer.
