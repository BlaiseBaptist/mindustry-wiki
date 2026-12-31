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
| 10 | melter | 9 ticks, once in 838,861 |
| 20 | spore press | 19 ticks, once in 419,430 |
| 30 | kiln, multi-press, coal centrifuge | **29 ticks**, once in 93,207 |
| 35 | separator | always 35 |
| 40 | smelter, pulverizer | 41 ticks, once in 69,905 |
| 60 | plastanium compressor | 61 ticks, once in 69,905 |
| 75 | surge smelter | 76 ticks, once in 21,437 |
| 80 | pyratite and blast mixer | 81 ticks, once in 20,971 |
| 90 | press, crucible | **89 ticks**, once in 8,473 |
| 100 | cultivator | 101 ticks, once in 16,777 |
| 120 | phase weaver, cryofluid mixer | 121 ticks, once in 13,981 |

So a press can use coal slightly faster than 2 in 90 ticks: a law that says "at most one craft in 90 ticks" is false for it.

**Liquids**: "water", "slag", "oil" and "cryofluid" are items of an inlet too, with the rate in units a second, and an outlet at a
conduit, liquid router, tank or bridge conduit is one for a liquid. The supply stands behind an outside conduit and gives up to its rate as
long as there is room. Give a little more than the crafters use: at exactly the rate a tank runs down to nothing, and then the game's
float arithmetic makes a crafter slightly slower than full speed now and then. A tick in which a crafter works at less than full speed counts as one it stood still. Open
conduits spill (`World::spilled`), and slag that meets oil burns blocks (`World::burning`); both make a print fail. `split` and `apart` leave
liquids out: they take them to be there all the time, so check that with `run` or `adversary`. Not in: pumps and the oil extractor, which need a certain
floor, and crafters on floors that make them faster.

**Separators** draw what they make: the simulator has the game's own random numbers, so it makes the same items in the same order. The
game starts them from the place on the map. `--luck N` is another start (0: the print's corner at tile 45,45, as in Compare.java). A separator
throws away an item it is full of, and stops at 10 items (disassembler: 20) of what it made. `split` refuses a print with separators,
`forever` finds no repeat, and `adversary` and `run` know one luck at a time: try several.

**Overdrive projectors and domes** speed up every block in reach that the game speeds up, belts and unloaders too. A projector takes phase
fabric if it gets some; a dome needs phase fabric and silicon. **A machine that is updated after its projector (built after it) is without the
boost for one tick in 61**: 1.4918 times as fast instead of 1.5, 2.2295 instead of 2.25, 2.4754 instead of 2.5 (`tests/boost.rs`). The
heat stops just below 1, so a charge takes 61 ticks, and the boost it gives lasts 61 updates. Built before the projector it has the full speed.
These prints run with the game's own timing only: `forever` and `split` refuse them. `adversary` counts the ticks in which a crafter stands
still, or is without its boost for two ticks or more. `--luck N` gives projectors a random charge at the start, as in the game.

**Unit factories and reconstructors** (`src/units.rs`): `"unit": "dagger"` on the factory's tile says what it makes. A reconstructor takes what the
machine in front of it, in the direction that one points to, hands over. A print with any of them is there for units, so it needs `"want"`: units a second, and that is
the rate `run` gives. `run`, `forever`, `adversary` and `drift` count the ticks in which a factory or reconstructor misses items, liquid or
power (`World::starved`); `split` leaves them out. A ground factory with nothing in its way makes one in its time and 18 ticks (dagger: 918).
Units that leave are gone at once, there's no unit cap, and a naval factory stands in water. A unit that walks can't leave onto a solid block.

**Hostile supply**: `adversary`, `split` and `drift` take every crafter. `split` needs a print whose crafters all make the same item
and use none of it, with one item on each line. For the crafters above that take a tick less now and then it answers for one that never
does; `drift` follows the real one, tick for tick. Write rates with all their digits (1.3333333): fractions such as 4/3 are then exact.

**Lumps and long pauses**: `sim2 lumps` stops inlets altogether for up to 4000 ticks and floods them in between: each by itself, then all but one,
then all. After that the print has 20,000 ticks to get back to full speed (or to its `want`, if its crafters could make more), and the 20,000 after those count. It
does so with the tiles as placed, reversed and in `--count` random orders, and `--ticks N` writes a failure as a case for the game.
`adversary` never lets an inlet fall behind its rate, so it doesn't see this. Do both for a print you recommend. No failure found is no proof. Of the silicon
fixtures it finds source-touch, tricks/k10-10x6 (not -cost994) and tricks/k6-8x4-eight-top at fault, and explore/law/k2-cost126.

**Comparing with the game**: `sh game/fuzz.sh graphite-press,kiln 400` (needs vendor/server-release.jar). `sh tests/run.sh` runs all tests.

## What was compared

Random crowded prints, 1500 ticks each (2500 with unit factories), with items in the crafters at the start: small ones, wide ones, and wide ones with other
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
| multi-press | 360 | 540,000 | 452 | 0 |
| melter | 600 | 241,687 | 1,639 | 0 |
| cryofluid mixer, spore press and melter together | 598 | 300,644 | 1,053 | 0 |
| plastanium compressor and spore press together | 600 | 883,958 | 1,833 | 0 |
| coal centrifuge and cultivator together | 360 | 540,000 | 1,931 | 0 |
| multi-press and cultivator together | 360 | 535,684 | 864 | 0 |
| separator | 1,198 | 667,895 | 1,342 | 0 |
| disassembler | 1,198 | 710,769 | 536 | 0 |
| separator, disassembler, kiln and melter together | 958 | 402,258 | 2,818 | 0 |
| kiln with overdrive projectors | 1,198 | 1,797,000 | 1,570 | 0 |
| smelter, press and weaver with overdrive domes | 1,200 | 1,800,000 | 2,848 | 0 |
| multi-press, cryofluid mixer and spore press with projectors and domes | 1,196 | 1,780,573 | 2,784 | 0 |
| separator, disassembler and compressor with domes | 1,198 | 539,443 | 676 | 0 |
| ground and air factory, additive reconstructor | 2,181 | 5,452,500 | 1,128 units | 0 |
| smelter, ground factory, additive and multiplicative reconstructor | 1,775 | 4,437,500 | 2,800, and 974 units | 0 |
| kiln, naval factory, additive and multiplicative reconstructor | 1,809 | 4,522,500 | 4,110, and 809 units | 0 |
| press, ground and air factory, additive reconstructor, projectors | 2,159 | 5,397,500 | 5,062, and 1,343 units | 0 |
| all four reconstructors | 1,538 | 3,808,029 | 332 units | 0 |
| all three factories, all four reconstructors, domes | 1,553 | 3,835,277 | 529 units | 0 |

Those that use liquids have conduits of all kinds, liquid routers, containers, tanks, junctions, bridge and phase conduits and water extractors in
them, and compare every amount of liquid bit by bit. They stop where slag gets out: its puddles set blocks on fire at random. The others
also have containers, vaults and large power nodes in them.
