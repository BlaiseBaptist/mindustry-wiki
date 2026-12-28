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
