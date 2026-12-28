# What every allowed block does in one tick

Mindustry v160.9, at 60 ticks a second (`Time.delta` = 1). These are the rules of
[explore/sim2](../explore/sim2), which compares its whole state with the real game after every tick; the
table at the end says what was compared and what was only read. Source paths are below
`core/src/mindustry/world/blocks/`. [DISTRIBUTION.md](DISTRIBUTION.md) says how to use the blocks,
[MACHINE.md](MACHINE.md) covers belts and smelters.

"Offer X to B" always means: ask B's `acceptItem`, and if yes call `handleItem` at once. Later blocks of
the same tick see the result. Item order is by id: sand 4, coal 5, silicon 9.

## The tick

1. The clock rises: `Time.time += 1`. Mass drivers whose shot has landed leave the queue of their target.
2. Whatever is outside hands items in (in tests: the feeds, in order).
3. Power. With a source that never runs short, every connected block has it from the first tick on.
   (`dumper/Sim.java` updates power after the buildings instead: everything powered starts a tick later.)
4. Buildings, one after another, in **update order**.
5. Bolts of mass drivers move and arrive.

**Update order** is the order of placement. Not in it: sorters, gates, nodes, which only react. A belt that
was empty for 60 of its updates leaves the list; when it gets an item it joins at the end. If that happens
during step 4 it still updates in that tick. The game removes a sleeping entry without skipping the next one.

**Neighbor order** (`proximity`) decides whom a block serves first. When a block is placed, the neighbors
already there come in the order of a hash set of objects, which differs between runs; later ones are appended.
So a print must work for every order (rule P12). It matters for:
- *giving in turn* (smelter, router, distributor, bridge and phase ends, mass driver, plastanium): start at a
  saved position, move it on by one for each neighbor tried, stop at the first that accepts. If none does, the
  position is back where it was. Neighbors that never accept are passed without a trace, so only the
  order of the others counts.
- *unloaders*, as the last tie-break (below).

**The clock is a 32-bit float.** From 2^24 ticks (77.7 hours in one session) it only takes even values, from
2^25 multiples of 4, and so on. What compares times gets coarser: smelter dump timer, junctions, bridges. At
2^26 ticks (12.9 days) a bridge passes one item per 8 ticks, 7.5/s, and it halves with every doubling.
Belts, crafts, unloaders, routers, sorters, gates, phase and plastanium conveyors don't read the clock.
"For ever" with a junction or bridge therefore means: with an ideal clock.

## Who touches whom

A block sees each neighbor once, by shared edge. For belts, junctions, bridges and gates the side is that of the
neighbor's nearest cell; for 2x2 and 3x3 blocks this is the side they touch. Costs in items:

| Block | Size | Cost | Holds | Can an unloader take from it |
| --- | --- | ---: | --- | --- |
| silicon smelter | 2x2 | 55 | 10 coal, 10 sand, 10 silicon | yes, all three |
| conveyor / titanium, armored | 1 | 1 / 3 | 3 | no |
| plastanium conveyor | 1 | 3 | 10 of one item | yes, unless it is a loading end |
| junction | 1 | 3 | 6 in each direction | no |
| bridge / phase conveyor | 1 | 12 / 32 | 10, bridge 14 more under way | no |
| sorters / gates | 1 | 4 / 6 | nothing | no |
| router / distributor | 1 / 2x2 | 3 / 8 | 1 | no |
| unloader | 1 | 55 | nothing | no |
| mass driver | 3x3 | **375** | 120 | yes |
| power node | 1 | 8 | nothing | no |

The mass driver is 125 titanium, 75 silicon, 125 lead and 50 thorium (`content/Blocks.java`): 375, not 425.

## Unloader (`storage/Unloader.java`)

State: timer, last item (starts before sand), and for each neighbor a counter "last used". Every tick:

1. `timer += 1`. Stop if `timer < 60f/11f` (5.4545455, a whole multiple of 2^-21, so the timer never rounds) or if
   there are fewer than 2 neighbors. Unlike a crafter it needs no power.
2. **Item.** An item is possible if one neighbor *gives* it (can be unloaded and holds it) and *another* accepts it
   now. With an item set: that one or none. Without: the first possible one after the last item, by id,
   going round. The last item only changes when one is found, even if nothing moves then.
3. If no item: `timer = min(timer, 60f/11f)`, so it tries again every tick. Done.
4. For every neighbor: load = held / capacity (as float; a sorter, gate or node has 0), counter += 1.
5. Sort the neighbors, stable, starting from the *previous* sorted order, by:
   1. those that accept and don't give, before all others; those that give and don't accept, last;
   2. load, low first;
   3. counter, high (longest unused) first.
6. **Target** = first in that order that accepts. **Source** = last that gives.
7. Move one item if their loads differ, or if the source doesn't accept the item. Both counters become 0,
   `timer -= 60f/11f`. Otherwise nothing moves and `timer = min(timer, 60f/11f)`.

So one item per action, at most 11 a second, and the first action comes in tick 6.

Around **smelters** this means:
- Coal and sand: a smelter gives what it holds and accepts while it holds under 10. Between smelters the unloader
  moves from the fullest to the emptiest until they are equal. A difference of one is never settled: the item
  goes back and forth for ever, one move each 5 or 6 ticks, and uses up the unloader's turns.
- A smelter with 10 of the item no longer accepts, so it sorts last and is the source.
- Silicon: smelters give it and never accept it. It moves only if another neighbor accepts silicon: then the
  fullest smelter gives, down to 0. Never from smelter to smelter.
- **Next to anything that accepts everything** (belt, router, bridge start, junction, void) an unset unloader takes
  coal and sand out of the smelters too, in turn with silicon. Set it to silicon there.
- It may take the input a craft is about to use. The craft then stops where it is and goes on later.

**Counters may start with anything**: the game reuses these records without clearing them, whenever a neighbor
is placed or removed. They only break ties and all rise together, so only their order and equalities matter:
n neighbors can start in n!·2^(n-1) ways. `sim2 orders` goes through all of them, with all orders of the other
blocks. (A counter also wraps to 0 at 2^31-1. That takes over a year and is left out there.)

## Smelter (`production/GenericCrafter.java`)

- Accepts coal and sand, each below 10, from any block and side. Never silicon.
- Runs if powered with at least 1 coal, 2 sand and at most 9 silicon: `progress += 0.025f`. If any is missing it
  stands still and keeps its progress.
- At `progress >= 1`: takes 1 coal and 2 sand, offers the silicon to its neighbors in turn (else keeps it), then
  `progress %= 1`. This takes 40 ticks, except that rounding costs about one tick in 2.8 million. So smelters
  drift against feeds and unloaders, and a print can first pause after days (see REPORT.md).
- Then, if the clock is at least 5 past the last time: offers one silicon from its store in turn, and notes the
  time even if there was none.
- It hands silicon to **whatever accepts it**: a router that feeds it, a passing belt, a junction.

## Belts (`distribution/Conveyor.java`, `ArmoredConveyor.java`)

Speed per tick 0.035f, titanium and armored 0.0801f. Up to 3 items at 0..1. `minitem` and `mid` are worked out only
in the belt's own update.

- **Accepts** with fewer than 3 items: from behind if `minitem >= 0.4`, enters at 0; from a side if
  `minitem > 0.7`, enters at 0.5 below the items ahead. Not from the front if that is a belt.
  Note `minitem` is stale within a tick: something that offers repeatedly (the test feeds, a plastanium end) can
  put up to 3 items in at once.
- **Armored**: also only if the source is a conveyor (plastanium isn't) *or* stands directly behind. So a smelter
  beside it can't get in, one behind it can.
- **Update**, front item first: move by up to the speed, not closer than 0.4 to the item ahead, and not past
  `1 - max(0.4 - next.minitem, 0)` if the next belt goes the same way. An item at 1 is offered to the block ahead.
  `minitem` = the last remaining item's place, 1 if none.

## Sorters and gates (`Sorter.java`, `OverflowGate.java`)

They accept exactly if the block they would pass to accepts, and pass on in the same call.
- *Sorter*: its item goes straight on. Others go left or right; if both accept, a bit (one per side of entry)
  chooses and flips on each such item. *Inverted*: the other way round.
- *Overflow gate*: straight on if accepted, else left or right as above. *Underflow*: left or right, else straight.
- An item that came from a sorter or gate can't go to a third: two in a row work, three don't.
- The bits start as the block's placed rotation. Rotation has no other effect.

## Router, distributor (`Router.java`)

Holds one item, accepts from anyone when empty. Each update: +1/8 on its time; find the first neighbor, from this
item's own turn on, that accepts. A router, distributor, sorter or gate gets it only once the time is 1 (8 updates);
**while waiting for that one it doesn't try the others**. Any other block gets it at once. It also offers the
item back to the giver, unless that is an overflow gate.

## Junction (`Junction.java`)

A queue of 6 for each direction. Accepts if there is room and *any* block on the far side. Each update, for
direction east, north, west, south: if the first item is 26 ticks old, offer it to the far side. One item per
direction and tick. A refused item blocks its queue.

## Bridges (`ItemBridge.java`, `BufferedItemBridge.java`)

Range 4 (bridge) and 12 (phase), straight. Two that link to each other are both unlinked.
- **Accepts** below 10 items: a linked one from every side but the one it links towards; any one from a bridge that
  links to it. An unlinked one takes nothing else, so no smelter or belt can put anything in.
- *Linked bridge*: each update moves one item from its store to a buffer of 14, items in turn; every 4 ticks, if the
  buffer's first is 74 ticks old, offers it to the target. The 4 ticks start again even if nothing moved.
- *Linked phase conveyor*: with power, every 2nd update sends one item, items in turn, if accepted. Without power
  it fills up to 10 and sends nothing. Only the sending one needs power.
- *Unlinked*: offers one item an update to the neighbors in turn, but not on sides from which a link comes in.
  For each neighbor it tries sand, then coal, then silicon.

## Plastanium conveyor (`StackConveyor.java`)

- Its role comes from its surroundings when something is placed: *loads* if it faces another plastanium conveyor and
  nothing leads into it, *unloads* if one leads into it and none is ahead, else *moves*.
- Only a loading end accepts: one item type, under 10, not from its front, not in the 15 ticks after sending.
- Every update its cooldown (2 after sending, 1 on receiving) falls by 4/60; at 0 a full load (loading end) or any
  load (moving) goes on whole if the next is empty. An unloading end offers its items to front and sides, as many
  as are accepted within that tick.

## Mass driver (`MassDriver.java`)

Accepts under 120 items if its link is in range (under 55 tiles between centers). Each update, in this order:
1. reload falls by 1/200 (with power); the first in its queue is dropped if it no longer aims here.
2. Idle: becomes *accepting* if someone waits and 10 items fit, else *shooting* if linked.
3. Idle or accepting: offers one item to its neighbors in turn. Without power it ends here.
4. *Accepting*: idle again if nobody waits or under 10 fit; else turns 5 degrees towards the first in the queue.
5. *Shooting*: idle again if someone waits here and 10 fit. With 10 items and room for 10 at the target it joins the
   target's queue; once reloaded it turns; it fires when first in the queue, the target accepts, and both point
   within 2 degrees. All its items go (120 at most) and it is idle.
The bolt flies 5.5 units a tick; on arrival the target gets the items, up to 240 in all, and must reload. The shooter
leaves the queue after distance/5.5 ticks. `Sim.java` can't test this: it never runs `Time.update`.

## Power node

10 links at most, the grid's included; range 6 tiles from edge to edge. A node also powers what touches it.
Two smelters that touch share nothing. Naming a link twice, once from each node, removes it.

## What was checked how

"Game" = the official `server-release.jar`; every item and position, every timer, turn and counter and the update
order agree after every tick (`explore/sim2/game/Compare.java`). Numbers are in [REPORT.md](../REPORT.md).

| Behavior | Status |
| --- | --- |
| every block above, in random crowded prints and in real ones | compared with the game |
| neighbor order: given order is followed | compared with the game |
| unloader counters that start stale, equal or about to wrap | compared with the game |
| clock beyond 2^24, 2^25, 2^26 and 2^27 ticks | compared with the game |
| power before or after the buildings | compared with the game |
| which neighbor orders and counters occur in a real session | read from source only |
| frame rates other than 60 a second, where `Time.delta` isn't 1 | not modelled |
| power that runs short, damage, disabled blocks, other items than sand, coal, silicon | not modelled |
| rebuilding, loading a save (the update order may then change) | not modelled; try `--tiles N` |
| mass drivers elsewhere on the map (their angles round by position) | compared at one place only |
| `Nominal` timing (exact 40 ticks and 60/11) | an idealization, no game to compare with |
