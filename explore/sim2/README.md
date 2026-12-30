# sim2: one tick simulator for every Serpulo production block

It restates Mindustry v160.9 and is compared with the real game, whole state after every tick. `cargo build --release`, then
`target/release/sim2` without arguments lists all commands. Rules: [model/BLOCKS.md](../../model/BLOCKS.md).

**Prints of any recipe.** Same JSON as tests/fixtures/banks. An inlet may bring any item that a crafter of the print uses, by its
name in the game ("lead", "phase-fabric", "spore-pod"). What the print is there to make is what one of its crafters makes and
none uses; `"product": "graphite"` says otherwise. `"want"` is a second and by default all that its crafters can make. A print that
needs power needs a power node of its own ("power-node" or "power-node-large").

**Crafters** are data: `src/recipes.rs`, with the lines of the game's source. The table at the end of this file says
which are in and how each was compared.

**Items** have numbers of our own (`NAMES` in src/lib.rs), so that the older silicon tests stay as they were. Wherever the game goes
through items by id, `ORDER` is used. `World::items` says which items a state lists.

**Craft times aren't exact.** Progress is a 32-bit float that rises by 1/time a tick. How long a craft can take, over all
remainders that ever occur (every other craft takes exactly its time):

| time | crafters | longest or shortest, how often |
| --- | --- | --- |
| 20 | spore press | 19 ticks, once in 419,430 |
| 30 | kiln, multi-press, coal centrifuge | **29 ticks**, once in 93,207 |
| 35 | separator | always 35 |
| 40 | smelter, pulverizer | 41 ticks, once in 69,905 |
| 60 | plastanium compressor | 61 ticks, once in 69,905 |
| 75 | surge smelter | 76 ticks, once in 21,437 |
| 80 | pyratite and blast mixer | 81 ticks, once in 20,971 |
| 90 | press, crucible | **89 ticks**, once in 8,473 |
| 120 | phase weaver | 121 ticks, once in 13,981 |

So a press can use coal slightly faster than 2 in 90 ticks: a law that says "at most one craft in 90 ticks" is false for it.

**Hostile supply**: `adversary`, `split` and `drift` take every crafter. `split` needs a print whose crafters all make the same item
and use none of it, with one item on each line. For the crafters above that take a tick less now and then it answers for one that never
does; `drift` follows the real one, tick for tick. Write rates with all their digits (1.3333333): fractions such as 4/3 are then exact.

**Comparing with the game**: `sh game/fuzz.sh graphite-press,kiln 400` (needs vendor/server-release.jar). `sh tests/run.sh` runs all tests.

## What was compared

Random crowded prints, 1500 ticks each, with items in the crafters at the start: small ones, wide ones, and wide ones with other
neighbor orders, unloader counters, clocks up to 2^26 and power first or last. All items, positions, timers, turns, progress bits and the
update order after every tick.

| crafters | prints | ticks | crafts | differences |
| --- | --- | --- | --- | --- |
| graphite press | 478 | 717,000 | 1,948 | 0 |
| kiln | 480 | 720,000 | 1,248 | 0 |
| pyratite mixer | 480 | 720,000 | 281 | 0 |
| blast mixer | 480 | 720,000 | 1,125 | 0 |
| pulverizer | 478 | 717,000 | 7,678 | 0 |
| phase weaver | 480 | 720,000 | 446 | 0 |
| surge smelter | 478 | 717,000 | 89 | 0 |
| silicon crucible | 480 | 720,000 | 161 | 0 |
| silicon smelter | 480 | 720,000 | 900 | 0 |
| pulverizer, smelter and surge smelter together | 480 | 720,000 | 4,576 | 0 |
| press, kiln, pyratite and blast mixer together | 480 | 720,000 | 1,885 | 0 |

These also have containers, vaults and large power nodes in them.
