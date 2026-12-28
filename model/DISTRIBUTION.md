# Item distribution in Mindustry v160.9

For agents that design or prove silicon prints. Part 1 says what each allowed
block does, read from the source at tag `v160.9` (paths below are under
`core/src/mindustry/`). Part 2 lists tricks that save tiles, part 3 the smallest
prints found. JSON for all of them is in
[tests/fixtures/banks/tricks](../tests/fixtures/banks/tricks).

**Status words.** *Source*: read in the code. *Ran*: I ran it in the v160.9
`server-release.jar`, headless, with a private batch runner that feeds and counts
as `dumper/Sim.java` does. Nobody else has repeated those runs, so the JSON files
say `untested` until they were rerun; each `status` says what was run. Nothing here is proved in Bend.

## The three facts that matter most

Ports follow the corrected P9: every inlet and outlet is a distribution block of
the print, on its edge. (An earlier version of this file fed smelters directly
from outside. That is not allowed.) So a print needs 4k tiles of smelters, a coal
inlet, a sand inlet, an outlet and a node: **at least 4k + 4 tiles**.

1. **Sorters and gates are pipes for several items at once.** They hold nothing,
   so coal, sand and silicon can all cross the same tile and never block each
   other. Choose each sorter's item so that every item turns or goes straight as
   needed. They can be the inlet and outlet blocks too.
2. **A smelter is the best junction box.** It keeps coal and sand in separate
   buffers of 10, so a rich supply of one can't block the other. An unloader
   passes both on to the next smelter.
3. **An unloader with no item set (a "nulloader") moves coal and sand with one
   tile**, about 11 items/s in all, between every smelter it touches (up to 4).

Fact 1 alone gives k = 2 in 6x2, which is the floor of 12 tiles, cost 127 (*ran*):

```
A A ^ N B B      2 = sorter set to sand (sand straight on, coal and silicon turn)
A A 2 5 B B      5 = inverted sorter set to sand (sand turns, the rest straight on)
    c s          coal comes in from below at 2, sand from below at 5
```

- Coal enters 2, isn't sand, so it turns: left into A, or right through 5 into B.
- Sand enters 5 and turns: right into B, or left, straight through 2, into A.
- B's silicon enters 5, goes straight to 2, turns up into the belt. It can't
  go down, because the coal belt outside faces it. A's goes straight to the belt.

## 1. The blocks

Common rules (*source*, `entities/comp/BuildingComp.java`, `world/Edges.java`):

- **Time.** `Time.delta` is 1 at 60 ticks/s. All rates below assume that.
- **Pushing.** A block gives an item to a neighbour only if the neighbour's
  `acceptItem(source, item)` is true at that moment. Nothing is ever lost.
- **`offload`** (a finished craft): tries each neighbour once, starting at `cdump`,
  and moves `cdump` one on for each try. If nobody accepts, the item stays inside.
- **`dump(item)`**: the same for an item already inside. `dump()` with no item
  offers each neighbour every item held, lowest id first (sand 4, coal 5,
  silicon 9), before going to the next neighbour.
- **Neighbour order** (`proximity`). Blocks placed later are appended in placement
  order. Those already there when a block is placed come from a hash set, so
  their order isn't specified. Place smelters first to avoid that.
- **Update order** is placement order, except that a belt that slept goes to the
  end when it wakes (see [MACHINE.md](MACHINE.md)).
- **Direction from a big block.** For belts, gates, bridges and armored belts the
  side is the source's *nearest* cell (`Edges.getFacingEdge`). Sorters and
  junctions use `source.relativeTo(tile)` from the source's own tile, which has
  a half-tile offset for 2x2 blocks; for a tile that touches the side of a 2x2
  block it gives the same side.
- **Taking by unloader** needs `canUnload()`. It is true for smelters, plastanium
  conveyors (not at the loading end) and mass drivers. It is false for every other
  block in this list: an unloader can't take from belts, bridges, routers,
  distributors, junctions, sorters or gates.

| Block | Size | Cost | Holds | Passes on | Rate |
| --- | --- | ---: | --- | --- | --- |
| silicon smelter | 2x2 | 55 | 10 coal, 10 sand, 10 silicon | silicon to any neighbour | 1.5/s |
| power node | 1 | 8 | - | - | - |
| conveyor | 1 | 1 | 3 | its front | about 5/s, plan for 4 |
| titanium conveyor | 1 | 3 | 3 | its front | about 11/s |
| armored conveyor | 1 | 3 | 3 | its front | about 11/s |
| plastanium conveyor | 1 | 3 | one stack of 10 | end tile: front and sides | 40/s nominal |
| junction | 1 | 3 | 6 per direction | straight across | about 13/s per direction |
| bridge conveyor | 1 | 12 | 10 + 14 on the link | link, or 3 sides at the end | 11.06/s |
| phase conveyor | 1 | 32 | 10 | link, or 3 sides at the end | 30/s |
| sorter, inverted sorter | 1 | 4 | nothing | same tick | that of its feeder |
| overflow, underflow gate | 1 | 6 | nothing | same tick | that of its feeder |
| router | 1 | 3 | 1 | any neighbour | up to one per tick or so |
| distributor | 2x2 | 8 | 1 | any neighbour | as a router |
| unloader | 1 | 55 | nothing | from one neighbour to another | 11/s |
| mass driver | 3x3 | 375 | 120 | shots, then any neighbour | bursts |

### Silicon smelter (`production/GenericCrafter.java`)

- Accepts coal and sand from any side and any block, each while it holds fewer
  than 10 of it. Never accepts silicon.
- Crafts while it has 1 coal, 2 sand, power and at most 9 silicon. Inputs go when
  the craft ends (40 ticks).
- Silicon is offered at once when made (`offload`), then every 5 ticks from the
  buffer (`dump`), to every neighbour that accepts silicon: belts, bridges, routers,
  gates, sorters, junctions. **Any of these beside a smelter can swallow silicon.**
  Smelters, unlinked bridge or phase ends, and belts that face the smelter refuse.
- Two smelters side by side pass nothing to each other and don't share power.

### Conveyor, titanium conveyor (`distribution/Conveyor.java`)

- Accepts from behind when the last item is at least 0.4 along, and from either
  side when it is past 0.7. Never from its front. So a belt that points at a
  smelter can't take its silicon.
- Gives only to the tile it faces. Blocks behind and beside get nothing.
- A side entry lands halfway along the belt and needs a bigger gap. A full belt
  therefore refuses side entries, which is why a rich belt can pass a smelter.

### Armored conveyor (`distribution/ArmoredConveyor.java`)

- As titanium, but a side entry must come from a conveyor. The check is
  `source is a Conveyor OR it enters from behind`. **So any block may feed it from
  behind**, a smelter included: put it with its back to a smelter and it is an
  outlet; put it alongside and it is immune.
- A plastanium conveyor is not a `Conveyor` in this test.

### Plastanium conveyor (`distribution/StackConveyor.java`)

- The tile's role comes from its neighbours. *Load*: it faces another plastanium
  tile and none feeds it. *Unload*: a plastanium tile is behind and none in front.
  Everything else, a lone tile included, is *move*, which accepts nothing.
- The load tile accepts one item type at a time, up to 10, from any side but its
  front, and sends the stack only when it is full. A leftover of 1 to 9 waits.
- A stack moves one tile per 15 ticks. The unload tile hands items to its front and
  both sides, as many as are accepted in one tick.
- **An unloader may take from any tile but the load tile.** Smelters beside the
  line can't put anything in it, except at the load tile.
- Needs at least 2 tiles, so it rarely pays in a small print.

### Junction (`distribution/Junction.java`)

- An item entering from one side leaves on the opposite side after 26 ticks. Each
  direction has its own queue of 6, so two lines cross without mixing.
- Accepts whenever there is *some* block on the far side and room in the queue. It
  doesn't ask whether that block wants the item. **A smelter beside a junction
  puts silicon in it**, and that queue jams for good if the far block refuses it.

### Bridge conveyor, phase conveyor (`ItemBridge.java`, `BufferedItemBridge.java`)

- **Linked tile** (start or middle of a chain): accepts any item from every side
  except the one its link points to, while it holds fewer than 10. Sends only
  along the link. Range 4 (bridge) and 12 (phase), straight, over anything.
- **Unlinked tile** (end): accepts only from bridges linked to it, so **neither a
  smelter nor a belt can put anything in it**. It offers its items to all
  neighbours except on sides where a link comes in.
- One end can receive from several bridges. Items then share its buffer of 10.
- A bridge end dumps once per tick at most. A phase end does too, up to 60/s, more
  than the 30/s its link brings.
- **Power**: only a phase tile that *sends* needs it (18 power/s). The end needs
  none: `doDump` uses `delta`, not `edelta`.
- Two phase tiles can't share power by touching each other or a smelter; both are
  consumers. A node must touch or link the sending one.

### Sorter, inverted sorter (`distribution/Sorter.java`)

- Holds nothing and never updates. It accepts exactly when its target accepts,
  and hands the item over in the same call.
- A matching item goes straight on. Any other goes left or right, by turns when
  both accept. *Inverted* swaps the two. A sorter with no item set sends
  everything sideways; an inverted one sends everything straight on.
- **Two in a row work, three don't.** An item that came from a sorter or gate
  can't go into a third such block, straight on or sideways.

### Overflow, underflow gate (`distribution/OverflowGate.java`)

- Hold nothing, act in the same call. Overflow: straight on if accepted, else left
  or right by turns. Underflow: left or right first, else straight on.
- Sorters and gates count as the same kind for the rule of two in a row.
- **A gate with one item type is a 3-way splitter that can't jam**: each target
  takes what it wants and the rest waits outside.
- Silicon offered by a smelter beside it passes only if some target takes silicon.

### Router, distributor (`distribution/Router.java`)

- Holds 1 item, accepts anything when empty, from any side, silicon included.
- Offers it to the neighbours in turn, the giver too (unless that is an overflow
  gate). Smelters and belts get it on the next update; another router or a gate
  after 8 ticks.
- **Beside a smelter it takes silicon and jams**, unless something else beside it
  takes silicon. A gate does the same job safely.

### Unloader (`storage/Unloader.java`)

- Every 60/11 ticks it moves one item from one neighbour to another.
- With an item set, only that one. **With none set it goes round all items that
  can move**, one per turn, so it alternates coal and sand.
- *Giver*: the neighbour with the highest load, `held / 10`. *Taker*: the lowest.
  A neighbour that can only give, or only take, goes first. Equal loads: nothing
  moves (unless the giver can't take the item itself). Ties go to the one unused
  longest.
- So smelters around it are levelled, coal and sand separately. When one is at 5
  and another at 4 it swaps back and forth and wastes turns. A nulloader is thus
  safe for about 5.5 sand/s, or 1 to 2 smelters behind it at exact rates.
- It never touches silicon unless a neighbour accepts silicon. **Beside a belt,
  bridge start or router it pumps coal and sand out of the smelters too**; set it
  to silicon there.
- Two unloaders side by side ignore each other. It needs no power.

### Mass driver (`distribution/MassDriver.java`)

- 3x3, needs a linked partner of the same kind, at least 10 items per shot, and
  power. An unlinked one accepts nothing and dumps to any neighbour. Nine tiles,
  so no use inside a small print.

### Power node (`power/PowerNode.java`)

- At most 10 links, the grid's included. Touching blocks are powered without a
  link. A link reaches 6 tiles from the node's centre to the target's nearest edge.
- One node can therefore run 9 smelters by laser and up to 4 more by touch.
- Unloaders, bridges, gates, belts and phase *ends* need no power.

## 2. Tricks that save tiles

Each drawing is a whole print from
[tests/fixtures/banks/tricks](../tests/fixtures/banks/tricks), made to show one
trick. It isn't always the smallest print for its k.

**Reading a drawing.** Top row is north. A 2x2 block of one letter is a smelter.

| Mark | Block | Mark | Block |
| --- | --- | --- | --- |
| `N` | power node | `.` | empty |
| `> ^ < v` | titanium conveyor | `]` | armored conveyor facing east |
| `1 2 3` | sorter: coal, sand, silicon | `4 5 6` | inverted sorter: coal, sand, silicon |
| `Z` | sorter with no item (all turn) | `W` | inverted sorter with no item (all go straight) |
| `O` | overflow gate | `V` | underflow gate |
| `U` | unloader with no item | `c s i` | unloader: coal, sand, silicon |
| `P` | phase conveyor end | `e` | bridge conveyor end |
| `p b` | linked phase, bridge conveyor | `X R T` | junction, router, plastanium conveyor |

"coal from south at 2" means that the coal enters the print's edge tile in column 2
(counted from 0), pushed by a belt below it.

### 2.1 One tile as inlet, splitter and outlet (`k2-6x2`, `gate-inlet`)

```
A A 2 5 B B      coal from north at 2, sand from north at 3
A A v N B B      silicon leaves south through v
```

- **Why.** Sorters hold nothing. Coal turns at 2, or passes 5 and reaches B. Sand
  turns at 5, or passes 2 and reaches A. B's silicon passes 5 and turns at 2 into
  `v`. The two tiles serve both smelters with both inputs and take silicon out.
- **Limits.** Two such blocks in a row, not three. A smelter at most two hops
  away. Each item must have at least one way out that wants it.
- **Saves.** All belts between smelters. k = 2 needs 12 tiles, the floor.

With overflow gates, the middle smelter A sits under both inlets:

```
B B O O C C      sand from north at 2, coal from north at 3
B B A A C C      a gate hands an item to A first, else to B or C,
. v A A N >      or through the other gate to the far smelter
```

A gate offers its item ahead first, then to the sides. A's silicon leaves at
`v` and `>`, B's at `v`, C's at `>`. k = 3 in 18 tiles.

### 2.2 Unloader with no item: feed a smelter through a smelter (`null-unloader`)

```
. > B B U .      coal from south at 1, sand from north at 1
. N B B A A      only B is fed by belts
. > ^ v A A      U carries coal and sand from B to A
```

- **Why.** The unloader levels each item between the smelters it touches. B's own
  buffer is the pipe, with separate room for coal and sand.
- **Limits.** 11 items/s in all, and it wastes turns when loads are close. One full
  smelter takes 4.5 items/s, so plan for one, at most two, smelters behind one
  unloader. Nothing beside it may accept coal or sand by mistake. An empty tile or
  a silicon sorter is fine; a belt, router or bridge start is not.
- **Saves.** A second pair of feed lines. In the 9x2 print of
  `t3/bend-laws-snapshot` it adds the third smelter for 6 tiles.

### 2.3 One unloader for three or four smelters (`unloader-triple`, `unloader-quad`)

```
6 U D D O        coal from west at row 1, sand from west at row 0
C C D D N        the middle U touches A, B, C and D
C C U B B        the smelters form a pinwheel around it
4 A A B B
P A A > >
```

- **Why.** Four 2x2 blocks can turn around one centre tile. That is the only way
  one tile touches four smelters. A tile on the print's edge touches two at most.
- **Limits.** All flow through the centre shares 11/s. Four smelters need 18/s, so
  some must have a feed of their own. Here P gives sand to A and C, and coal enters
  only C, so U carries 4.5 coal + 6 sand = 10.5/s. That is close to the limit: a
  sister print failed 1 of 48 order runs.
- **Saves.** Up to three separate connections for one tile. The pinwheel's box is
  5x5 with 8 tiles left over at its rim. Three smelters around one unloader fit
  better: every print from k = 5 up uses that.

### 2.4 Silicon out without a belt

**a. Sorter with no item, or set to silicon** (`null-sorter-outlet`)

```
< N v . ^        coal from south at 2, sand from north at 2
A A 2 B B        silicon leaves at < and ^
A A Z B B        coal turns at Z into A or B; sand turns at 2, or
                 goes on to Z and turns there
```

A smelter gives its silicon to any sorter beside it, and the sorter passes it on in
the same tick. **A sorter set to silicon on the edge is a leak-proof outlet**:
silicon goes straight out, coal and sand can't. Put it opposite the source.

**b. Unloader set to silicon** (`silicon-unloader-outlet`)

```
B B i . . .      coal from south at 1, sand from south at 0
B B A A N .      i takes silicon from A and B and pushes it north
O O A A . .
```

It can't pump coal or sand. Costs 55; a silicon sorter costs 4 but must face the way
out. Use `i` when silicon has to turn a corner.

**c. Router that only ever sees silicon** (`router-outlet`)

```
B B 1 O <        coal from north at 2, sand from north at 3
B B A A N        R touches only A, so it can hold nothing but silicon
. R A A R
```

- **Limits.** Safe only while nothing that carries coal or sand touches it. If one
  does, it fills with an item nobody takes and jams.

**d. Belt that points away from two smelters** collects from both, as `v` does in 2.1.

- **Saves (all four).** The belt beside each smelter: about 1 tile each, 2 when it
  would need its own column.

### 2.5 Armored conveyor beside a smelter (`armored-inlet`)

```
] O B B          sand from west into ], coal from north into O
A A B B          silicon leaves south at v
A A v N
```

- **Why.** A plain belt at `]` would take A's silicon and carry it into the gate.
  The armored one takes side entries only from conveyors.
- **Limits.** With its *back* to a smelter it does take silicon.
- **Saves.** The empty tile between a feed belt and a smelter. k = 2 in 4x3 = 12
  tiles, also the floor (first found on `t3/bend-laws-snapshot`).

### 2.6 Bridge or phase end as the inlet (`k4-6x4`)

```
D D 6 O < P      sand from east at P, coal from north at 3
D D C C N v      P hands sand to < and to v
A A C C B B      silicon leaves at 6 and at the lower 6
A A 6 U B B
```

- **Why.** An unlinked end takes items only through its link, so smelters and belts
  beside it can't put silicon in. It offers items to three sides. It restarts the
  count of two instant blocks. It needs no power; its sending partner outside does.
- **Rates.** Phase 30/s, bridge 11/s. So a phase end is the one block of this list
  that brings more than 11/s through one tile, except perhaps plastanium (2.9).
- **Limits.** The end shares one buffer of 10. Send one item type only.
- **Saves.** Two or three inlet tiles from k = 4 up. The coal and sand rules of one
  inlet each can't be met without it.

### 2.7 Silicon crossing a feed: junction (`junction-crossing`)

```
A A Z B B        sand from north at 2, coal from south at 2
A A X B B        coal passes X and turns at Z
v N ^ 5 .        silicon leaves south at v and at 5
```

- **Why.** Each direction has a queue of its own, so coal and silicon don't mix.
- **Trap that turns out harmless.** A and B also push silicon *across* X. It stops at
  the other smelter, which refuses it. That queue of 6 fills once and stays full. It
  doesn't block the coal, which uses another queue.
- **Limits.** The far block must want whatever enters. 26 ticks of delay.
- **Saves.** Little over a sorter: use it where a third instant block would be in
  a row, since a junction restarts that count.

### 2.8 One node for all

A node powers what it touches and nine more by link (the tenth link is the grid's).
Range is 6 tiles from its centre to the *nearest edge* of the smelter. So one node
is enough for every print here with one phase or bridge *end* as inlet. Place it
where it uses a leftover tile; it needn't touch anything. `k8-8x6` has eight smelters
on one node. Phase ends inside the print need no power, so they need no link.

### 2.9 Plastanium line (`plastanium-feed`)

```
A A O B B        coal from north at 2, sand from south at 2
A A T B B        lower T loads, upper T unloads to both sides
v N T v .        silicon leaves at both v
```

- **Why.** The unload tile gives to its front and both sides, and a smelter can't put
  silicon into it. 40/s nominal.
- **Limits.** The load tile accepts silicon too, so no smelter may touch it. A stack
  leaves only when it holds 10.
- **Saves.** Nothing at k = 2: two tiles do what one gate does. Players also tap a
  moving line with unloaders (*source* allows it on every tile but the load tile). I
  haven't run that. I also haven't measured a load tile fed from three sides, which
  might take more than 11/s for 3 items of cost instead of 32.

### 2.10 Bridge over a smelter (`bridge-hop`)

```
< A A O B B >    coal from west at the lower left b
b A A b B B N    it hops A, and the right b (the end) gives it to B
                 and, through O, to A. Sand from north at O.
```

- **Why.** A linked pair passes over anything. A linked start refuses items from the
  side it points to, so A can't put silicon in it, though they touch.
- **Limits.** A smelter on any *other* side of the start does put silicon in. Range
  4 for a bridge, 12 for a phase conveyor (which then needs power).
- **Saves.** The way around a smelter, for two tiles and 24 items of cost.

### 2.11 Traps

| Trap | What happens |
| --- | --- |
| Router or distributor on a feed, beside a smelter | takes silicon, holds it, jams |
| Unloader with no item beside a belt, router or bridge start | drains coal and sand out of the print |
| Three sorters or gates in a row | the third refuses everything |
| Gate or unset sorter in a feed line, beside a smelter | silicon can go on into the next belt and jam it |
| Plain belt running beside a smelter | takes its silicon whenever it has a gap |
| Two smelters behind one unloader at full rate | about 5.5 sand/s in the worst case; 6 are needed |
| Unlinked phase end fed by a belt | accepts nothing; only a link can fill it |

**Players' sources.** Steam guide
[3031727399](https://steamcommunity.com/sharedfiles/filedetails/?id=3031727399):
two instant blocks in a row, bridge ends as containers, sorters with no item,
unloaders that level. The plastanium guide on mindustryschematics.com: unloaders
tapping a moving line. I checked each against the source. The Mindustry wiki and
this repo's docs added nothing.

## 3. The smallest prints found

Floor: 4k smelter tiles, two inlets, one outlet, one node. "Best" is the smallest I
have run. JSON: `k<k>-<w>x<h>.json` in `tests/fixtures/banks/tricks`, except
`../4x2.json` for k = 1, `k2-2x6-cost127.json` for k = 2, `k3-6x3-cost185.json` for
k = 3 and `k4-6x4-cost277.json` for k = 4. The 10x5 for k = 9 is tested, not
proved: five of its 14 long runs (supply +2 % and +5 % direct; +2 %, +5 % and +20 % by
belt) did not finish. The 10x6 of cost 994 is `k10-10x6-cost994.json`, a candidate not
checked here; its drawing is not below, which shows the older 10x6 of cost 999.

| k | Best | Tiles | Cost | Floor 4k + 4 | Tricks (2.x) |
| ---: | --- | ---: | ---: | ---: | --- |
| 1 | 4x2 | 8 | 73 | 8 | 1 |
| 2 | 2x6 | 12 | 127 | 12 | 1 |
| 3 | 6x3 | 18 | 185 | 16 | 1 (gates) |
| 4 | 6x4 | 24 | 277 | 20 | 1 (gates), 5, 6 |
| 5 | 7x4 | 28 | 442 | 24 | 1, 2, 3, 4a, 6 |
| 6 | 7x5 | 35 | 504 | 28 | 1, 2, 3, 4a, 6 |
| 7 | 8x5 | 40 | 667 | 32 | 1, 2, 3, 4a, 4b, 6 |
| 8 | 9x5 | 45 | 804 | 36 | 1, 2, 3, 4a, 6 |
| 9 | 10x5 | 50 | 870 | 40 | 1, 2, 3, 4a, 6 |
| 10 | 10x6 (candidate) | 60 | 994 | 44 | not checked here |

The 10x6 of cost 999 (`k10-10x6.json`) is in doubt and not in model/Table.bend: in long
runs its pauses come back for ever. For up to 7.95 silicon a second there is an 8x4 of 32 tiles and six
smelters, `k6-8x4-eight.json` (cost 497). At exactly 8.0 long runs fall behind without
end. `k6-8x4-eight-top.json` fails when its tiles are placed in reverse.

```
k = 1        k = 2    k = 3          k = 4          k = 5
A A 4 <      B B      ^ N C C ^ .    N C C D D .    D D P 6 O E E
A A v N      B B      A A C C B B    < C C D D >    D D U C C E E
             5 N      A A O 2 B B    A A V V B B    < A A C C B B
             2 >                     A A ^ P B B    N A A U 6 B B
             A A
             A A

k = 6            k = 7              k = 8                k = 9
E E X P 1 F F    E E . F F i G G    F F U P G G ^ H H    G G P 2 H H U 6 I I
E E D D V F F    E E N F F U G G    F F E E G G N H H    G G E E H H F F I I
3 U D D C C >    3 1 U s D D 2 P    R X E E U D D U 3    3 U E E c s F F D D
A A B B C C N    A A B B D D C C    A A U B B D D C C    A A N B B O C C D D
A A B B 6 U .    A A B B 1 V C C    A A s B B 2 P C C    A A O B B P C C U 6

k = 10
I I R ^ J J P U 3 O
I I F F J J G G H H
> U F F U U G G H H
C C V U D D N U E E
C C A A D D B B E E
2 O A A W P B B 3 4
```

In the k = 2, 3 and 4 drawings the arrows are plain conveyors, except the `^` in the
bottom row of k = 4, which is an armored conveyor.

Where the inputs enter (columns and rows count from 0, rows from the bottom):

| k | Coal from | Sand from |
| ---: | --- | --- |
| 1 | north at 2 | north at 3 |
| 2 | west at row 2 | west at row 3 |
| 3 | south at 3 | south at 2 |
| 4 | south at 2 | south at 3 |
| 5 | north at 4 | north at 2 |
| 6 | north at 4 | north at 3 |
| 7 | south at 5 | east at row 2 |
| 8 | north at 3 | south at 6 |
| 9 | south at 5 | north at 2 |
| 10 | north at 6 | south at 5 |

**How the bigger ones work.** The sand end P sits between smelters and feeds two or
three directions at once: smelters it touches, and gates or sorters. Unloaders
between staggered smelters pass on the rest. Silicon leaves through a sorter or
gate at the rim, mostly beside an unloader, which can't take silicon through it.

**How they were found.** Annealing in a fast simulator (`explore/sim2` of
`t3/bend-laws-snapshot`): moves change blocks, ports, node and smelter positions.
Then a second pass that counts lost smelter ticks over neighbour orders and
supplies, and drives them to zero. The second pass matters: the first 9x5 and
9x6 prints ran at 99.9 % and kept losing a craft now and then.

**What was checked.** Four supplies each: exact, both +50 %, coal x3, sand x1.8.
"Orders" are the neighbour orders together with the starts of the unloaders'
"last used" counters (`sim2 orders`).

| Check | k = 1 to 5 | k = 6 to 10 |
| --- | --- | --- |
| Rounded timing (`Nominal`): the state repeats, every smelter at full speed | **all** orders (2, 2, 96, 288, 110,592) | 60 to 200 random orders |
| Game timing (`Float`), 2 simulated hours | 6 random orders: no loss after 15 minutes | 6 to 40 random orders: no loss after 15 minutes, 30 for k = 10 |
| Real game (server jar), 100 to 300 s | 48 to 96 runs with random orders | 32 to 48 runs with random orders |

The k = 3 and k = 4 prints above are newer than this table, whose k = 3 and 4 counts
are of the earlier prints. They ran at full speed in the real game at exact supply,
both +50 %, coal x3, sand x1.8 and +2 %, each with both tile orders. In `sim2 drift`
(game timing) every neighbour order (24 and 96) repeats exactly without pauses at
exact supply, +2 %, +5 %, +20 %, +50 %, coal x3 and sand x1.8, direct and by belt.

A smelter does stand still now and then at the start, while buffers fill. For
k = 10 that can take up to half an hour. "Never pauses again" under `Float` timing is
measured, not proved. For k = 6 to 10 most orders are untried.

**Why order matters little (an argument, not a proof).** In k = 1 to 3 there are only
sorters and gates. Each smelter is reached directly from the inlet, and an item
waits outside until someone wants it. So a smelter with room gets the next item that
no other takes, and the order only decides who goes first. Unloaders weaken this: they
share 11 moves/s and their counters decide ties. There I rely on the runs.
