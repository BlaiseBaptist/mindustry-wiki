# What every block with a liquid does in one tick

Mindustry v160.9, at 60 ticks a second. In the manner of [BLOCKS.md](BLOCKS.md), whose tick and update order hold here too. The rules
are those of `explore/sim2/src/fluid.rs` (session sims), which agrees with the game bit by bit; the table at the end says what was compared.
Source paths are below `core/src/mindustry/`; "Building" is `entities/comp/BuildingComp.java`, "Blocks" `content/Blocks.java`.

## The blocks

| Block | Blocks | Size | Cost | Holds | Pressure | Gives to |
| --- | ---: | --- | --- | ---: | ---: | --- |
| conduit | 2323 | 1 | metaglass 1 = 1 | 20 | 1 | the tile ahead |
| pulse conduit | 2330 | 1 | titanium 2, metaglass 1 = 3 | 40 | 1.025 | the tile ahead |
| plated conduit | 2338 | 1 | thorium 2, metaglass 1, plastanium 1 = 4 | 50 | 1.025 | the tile ahead, never the ground |
| liquid router | 2346 | 1 | graphite 4, metaglass 2 = 6 | 120 | 1 | all round |
| liquid container | 2355 | 2x2 | titanium 10, metaglass 15 = 25 | 700 | 1 | all round |
| liquid tank | 2362 | 3x3 | titanium 30, metaglass 40 = 70 | 1800 | 1 | all round |
| liquid junction | 2370 | 1 | graphite 4, metaglass 8 = 12 | nothing | - | straight across |
| bridge conduit | 2375 | 1 | graphite 4, metaglass 8 = 12 | 100 | 1 | its link, at most 4 tiles on; without one all round |
| phase conduit | 2387 | 1 | phase fabric 5, silicon 7, metaglass 20, titanium 10 = 42 | 100 | 1 | its link, at most 12 tiles on, with 18 power a second; without one all round |
| water extractor | 2939 | 2x2 | metaglass, graphite, lead, copper 30 each = 120 | 40 | - | all round; makes 6.6 water a second with 90 power a second |

(`explore/facts/FACTS.md` says graphite for the phase conduit's titanium. The sum is the same.)

**Amounts are 32-bit floats**, one for each liquid in each block, and move at once when a block is updated: there is no travel time and
no timer. Every block also has a *current* liquid, the one that came in or went out last (`LiquidModule.add`, also for a removal).
A new block's is water.

## Two ways to move

Both first ask where the liquid ends up: the neighbor, or through junctions what stands behind them (`getLiquidDestination`, Building 985,
LiquidJunction). *Full* means amount / capacity, here and there.

1. **Forward** (`moveLiquid`, Building 943): conduits to the tile ahead, linked bridges to their target. Here counts `pressure` times. If here is at
   least as full as there: move `(here - there) x own capacity`, at most what is here and what fits there.
2. **All round** (`dumpLiquid`, Building 886): routers, containers, tanks, bridge ends, extractors and every crafter that makes a liquid. For each neighbor
   in turn, if it is less full: move `(here - there) x own capacity / 2`, at most what fits there. (Bridge ends: the whole, not half.) A neighbor that is
   served later in the tick sees less. The turn goes round once and so never changes; the order of the neighbors does matter for who gets how much.

A liquid only ever goes from the fuller to the emptier. So a router gives liquid **back** to a router or container it came from, but never into a
conduit that points at it.

## Who takes what (`acceptLiquid`)

| Block | takes a liquid |
| --- | --- |
| crafter | that it uses, from anywhere, never what it makes (Building 873) |
| conduit | from behind and from both sides, not from the block it points at (Conduit 239) |
| plated conduit | the same, but from the sides only from a conduit or a junction (ArmoredConduit 23) |
| router, container, tank | from anywhere (LiquidRouter 41) |
| junction | passes straight on, if what is behind it accepts (LiquidJunction 44); holds nothing |
| bridge or phase conduit with a link | from a bridge that links to it and from every side but the one of its link (ItemBridge 446) |
| the same without a link | only from a bridge that links to it. No conduit or crafter can put anything in |

**One liquid at a time**: a pipe takes another liquid than its current one only while it holds under 0.2 of the current one. So the first to come
wins, and a pipe that stays full of water refuses cryofluid. But a pipe that runs dry once can be taken over by the other. A print
is safe only if no pipe can take both; junctions excepted, they can't mix two that cross.
A crafter keeps its liquids apart: a cryofluid mixer has a tank of 36 for each.

A bridge end gives nothing to the sides from which links come in (`checkDump`). It does give to a crafter, conduit or router on its other sides.

## Leaks

- A **conduit or pulse conduit with nothing ahead** pours 2/3 of what it holds on the ground every tick (`moveLiquidForward`, Building 928), unless the tile is
  solid ground. Ahead of a block that takes no liquids (a belt, a node, a wall) it doesn't leak; it just stays full.
- Plated conduits, routers, bridges and junctions never leak.
- Slag on the ground sets blocks on fire at random. A slag line must never end open, not even while a print is being built.
- A liquid outlet of a print is a conduit that points out of it: it leaks until the next conduit is there.

## Slag, oil and water that meet

When a conduit or bridge pushes forward and can't, both are over a tenth full and the other block doesn't use this liquid (Building 959): slag against oil damages both
blocks every tick, until one is gone. Slag against water or cryofluid: the pushing block loses 0.7 a tick. The others do nothing.

## Crafters

- A crafter works at the pace `min(1, held / used a tick)`: with the tank nearly empty it is slower, it doesn't stop (`ConsumeLiquid.efficiency`).
- What it makes it gives out in **every tick of the craft**, not at its end (`GenericCrafter.updateTile`). If its tank for that is full it stops, and keeps its progress.
- Then it hands the liquid all round, half the difference to each neighbor, so a melter with one conduit beside it is never more than about a tenth full.
- An unloader never touches liquids.

| Block | Blocks | takes a second | makes a second | tank |
| --- | ---: | --- | --- | ---: |
| cryofluid mixer | 1170 | water 12, titanium 0.5 | cryofluid 12 | 36 each |
| melter | 1220 | scrap 6 | slag 12 | 10 |
| spore press | 1271 | spore pod 3 | oil 18 | 60 |
| coal centrifuge | 1313 | oil 6 | coal 2 | 60 |
| cultivator | 2952 | water 18 | spore pod 0.6 | 80 |

**A supply of exactly what is used** lets one crafter's tank run down to nothing, and float rounding then makes it less than fully fast in every tick,
by a few millionths. No craft was lost in 20 minutes in the four prints tried. One part in 100,000 more and all stay full.

## What a line carries

Measured in the simulator, steady flow in units a second, with a source and a sink that never limit (`explore/fluids/search`, `flow`). n is the number of blocks in the line.

| line of | 1 | 2 | 3 | 5 | 10 | 20 | 40 | rule |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| conduit | 1200 | 1200 | 1200 | 1200 | 1200 | 1200 | 1200 | capacity x 60 |
| pulse conduit | 2400 | 2400 | 2400 | 2400 | 2400 | 2400 | 2400 | the same |
| plated conduit | 3000 | 3000 | 3000 | 3000 | 3000 | 3000 | 3000 | the same |
| bridge conduit, links of 4 | 6000 | 6000 | 6000 | 6000 | 6000 | 6000 | 6000 | the same |
| phase conduit, links of 12 | 6000 | 6000 | 6000 | 6000 | 6000 | | | the same |
| conduit, junction, conduit .. | 1200 | 1200 | 1200 | 1200 | 1200 | 1200 | 1200 | junctions cost nothing |
| liquid router | 3600 | 2400 | 1800 | 1200 | 655 | 343 | 176 | 7200 / (n + 1) |
| liquid container | 21000 | 14000 | 10500 | 7000 | 3818 | 2000 | 1024 | 42000 / (n + 1) |
| liquid tank | 54000 | 36000 | 27000 | 18000 | 9818 | 5143 | 2634 | 108000 / (n + 1) |
| conduit, router, conduit .. | 1029 | 900 | 800 | 655 | 450 | 277 | 157 | |

- So one plain conduit is enough for 66 cultivators. **No Serpulo crafter print of sensible size needs pulse conduits for speed**; long rows of routers are what slows a line.
- These are ceilings with a full source. A line can't be fed faster than what stands before it gives. The planner counts on 600 a second for an outside conduit (`PIPE_MAX_EXTERNAL`).

## What to build

- One liquid to several machines: a liquid router (6) that touches them, at most 4. A bridge end (12) reaches 3 and can be filled over other blocks.
- From several machines to one line: plain conduits. They take from both sides and behind, so one conduit between two machines empties both. A router is never needed.
- Two liquids in a print: keep every pipe of the one away from routers, bridge ends and makers of the other, or put a conduit there that *points at* them: it takes nothing from ahead.
- A water conduit that runs along a mixer takes the mixer's cryofluid whenever it is dry. Let it end at the mixer instead.
- A pasted bridge without a link must be saved as linked to nowhere, or the game may link it to the bridge placed before it (`ItemBridge.playerPlaced`).

## What was checked how

| | |
| --- | --- |
| all the above blocks in random crowded prints with crafters: 2,518 prints, 2,501,973 ticks (the five rows with only crafters that use or make liquids, or a multi-press) | session sims, compared with the game: every amount, bit by bit, after every tick (table in `explore/sim2/README.md`) |
| the lines in the table above up to 40 tiles, at three rates: 153 lines, 1,500 ticks each | compared with the game the same way: no difference |
| slag on the ground, slag against oil | compared up to the tick where it starts; what burns is random |
| pumps, oil extractor, cultivators on moss, water extractors on wet ground | read only: they depend on the map |
| overdriven pipes | none: liquid blocks have `canOverdrive = false` |
