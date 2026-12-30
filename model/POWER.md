# Overdrive and power, tick by tick

Mindustry v160.9, 60 ticks a second (`Time.delta` = 1). Goes with [BLOCKS.md](BLOCKS.md): same tick, same
update and neighbor orders. These are the rules of [explore/overdrive](../explore/overdrive), which compares its
whole state with the real game after every tick; the end says what was compared. Paths are below
`core/src/mindustry/`, `B` is `entities/comp/BuildingComp.java`, `C` is `content/Blocks.java`. Numbers are per
tick where nothing else is said; times 60 gives what the game shows.

## The tick with power

1. Time goes on; what is outside hands items in.
2. Every power graph is updated (`core/Logic.java:487`): from the state left by the last tick, it sets the
   `status` of every user, 0 to 1.
3. Every building is updated (`Logic.java:491`): the time scale runs out or not, then its efficiency (`B:1950`),
   then what it does (`B:2270`).

**A generator that starts to burn in tick t gives its power in tick t + 1.** Before that every user has status 0.

## Overdrive

| | projector (`C:1946`) | dome (`C:1954`) |
| --- | --- | --- |
| Size, cost in items | 2x2, 280 | 3x3, 660 |
| Power | 3.5 (210/s) | 10 (600/s) |
| Boost | 1.5, with phase fabric 2.25 | 2.5 |
| Must have | power | power, 1 phase fabric and 1 silicon per 300 ticks |
| May have | 1 phase fabric per 400 ticks | nothing more |
| Range | 80 (10 tiles), with phase fabric 100 | 200 (25 tiles) |

The rule (`world/blocks/defense/OverdriveProjector.java:97-125`), every tick:

    heat   += 0.08 * ((efficiency > 0 ? 1 : 0) - heat)
    charge += heat                       # starts anywhere from 0 to 60
    phaseHeat += 0.1 * (phase fabric held ? efficiency : 0 - phaseHeat)
    if charge >= 60: charge = 0, everything in range gets boost (1.5 + 0.75 * phaseHeat) * efficiency for 61 ticks

- **In range** is a block whose *center* is nearer than range + half its size (`ai/BlockIndexer.java:346`).
- **Several boosters don't add up.** The highest counts; a lower one doesn't renew the time (`B:467-474`).
- **Too little power lowers the boost** in proportion, down to below 1: then `max` with the present time scale keeps 1.
- **One tick in 61 has no boost.** Heat stays just below 1, so the charge needs 61 ticks to get to 60. A boost of 61
  ticks is counted down at the start of each update, and is over before the next one comes. What is left of the
  boost in the long run is (60 * boost + 1) / 61:

| | boost | lasting | silicon per smelter |
| --- | ---: | ---: | ---: |
| projector | 1.5 | 1.49180 | 2.2377/s |
| projector + phase fabric | 2.25 | 2.22951 | 3.3443/s |
| dome | 2.5 | 2.47541 | 3.7131/s |

  This is the number the calculator uses too (`effective` in its data).

**What the boost speeds up** (a block's `delta()` is its time scale, `B:1929`):

| Block | Effect | Source, below `world/blocks/` |
| --- | --- | --- |
| crafter | progress, use of liquids **and power**, dump timer 5 / scale | `production/GenericCrafter.java:236-340`, `power/PowerGraph.java:112` |
| unloader | timer += scale, still one item an action | `storage/Unloader.java:166` |
| conveyors | speed times scale; an empty boosted belt doesn't fall asleep | `distribution/Conveyor.java:259-266` |
| junction, bridge, router | waiting time / scale | `Junction.java:62`, `BufferedItemBridge.java:41`, `Router.java:63` |
| phase conveyor | transport counter; the end hands out one item for each whole unit of added-up scale, so several in a tick | `ItemBridge.java:363-369`, `B:1058` |
| fuel generator | power made **and** fuel and liquid used | `power/PowerGraph.java:100`, `power/ConsumeGenerator.java:148` |
| solar panel | power made, for nothing | `power/PowerGraph.java:100` |
| thorium reactor | power, fuel, and heat (up to scale 4) | `power/NuclearReactor.java:120-122` |
| impact reactor | power made and used, fuel, warmup | `power/ImpactReactor.java:91-100` |
| water extractor | water and power used | `production/SolidPump.java:127` |

Not boosted (`canOverdrive = false`): overflow and underflow gates, nodes, batteries, conduits, liquid routers and
bridges, walls, cores, projectors and domes. Sorters pass items at once and have nothing to speed up.

An overdriven belt or unloader carries more than 11/s, **but the belt that leads there is outside the range or
outside the print**. So this repository still counts 11/s for a titanium inlet, 30/s for phase conveyors.

## Who shares power

Everything joined is one graph (`B:1188-1210`):

- **Neighbors** that both have power are joined, unless both use it and neither makes any. So generators that touch each
  other or a machine need no link, and neither does a node or a battery that touches a machine. **Two machines that touch
  are not joined**, nor two phase conveyors.
- **Nodes** join what they are linked to, if the circle of their range around their center meets the other block's
  square (`power/PowerNode.java:199-218`, `:362-372`), or the other node's circle meets this one.

| | size, cost | links | range in tiles |
| --- | --- | ---: | ---: |
| power node (`C:2483`) | 1x1, 8 | 10 | 6 |
| large power node (`C:2491`) | 2x2, 18 | 15 | 15 |

A node doesn't link by itself to what it touches (`power/PowerNode.java:230`), as that is joined already.

## How it is shared (`world/blocks/power/PowerGraph.java:216-257`)

    needed = sum of usage * scale over the users that want power now
    made   = sum of production * productionEfficiency * scale over the generators
    if made < needed: batteries give what is missing, all by the same share, as far as they can
    if made > needed: the rest goes into the batteries, by free room; what doesn't fit is lost
    status = min(1, made / needed) for every user that wants power

- **Everybody gets the same share.** There is no priority and no switching off.
- **Who wants power** (`B:1950-1990`): a user whose items and liquids are there. A smelter without coal wants none, a
  smelter with coal but full of silicon does still want it. An idle user gets the status it would have if it
  joined: min(1, made / (needed + its own)).
- **Too little power slows down, it doesn't stop** (`B:1983`): efficiency is the smallest of status and the liquids'
  share. A smelter at status 0.9 crafts at 0.9 of its speed, and nothing is lost or restarted later.
- A phase conveyor or unlinked bridge end needs no power to hand items out; a linked phase conveyor does.
- Batteries: 4,000 (`C:2510`) and 50,000 (`C:2516`), empty when built. They have no limit on how fast they give.

## Generators

| Block | Size, cost | Makes | Uses | `C:` |
| --- | --- | ---: | --- | ---: |
| combustion | 1x1, 40 | 1 | a burnable item per 120 ticks | 2523 |
| steam | 2x2, 130 | 5.5 | a burnable item per 90 ticks, 0.1 water | 2554 |
| differential | 3x3, 335 | 18 | pyratite per 220 ticks, 0.1 cryofluid | 2589 |
| RTG | 2x2, 325 | 4.5 | thorium per 840 ticks or phase fabric per 12,600 | 2606 |
| solar panel | 1x1, 18 | 0.12 | light | 2619 |
| large solar panel | 3x3, 145 | 1.6 | light | 2624 |
| thorium reactor | 3x3, 850 | 15 when full (30 thorium) | thorium per 360 ticks, up to 0.04 cryofluid | 2630 |
| impact reactor | 4x4, 1800 | 130 | 25 power, blast compound per 140 ticks, 0.25 cryofluid | 2650 |

**Fuel generators** (`power/ConsumeGenerator.java:111-149`). Each tick: if it may work and nothing burns, it takes one
item; it makes production * (share of its liquid) * (burning value of the fuel); then the fire gets one tick (one scale) older.

- **It burns at full speed whatever is needed.** Fuel is used even when all the power is lost.
- **No gap if the next item is there when the last one is burnt.** Without one the output is 0 in every tick until it comes.
- **The fire's clock is a float**, 1 less 1/ticks each tick, and rounding moves its end: an item burns 121 ticks in a
  combustion generator (pyratite 361), 221 in a differential one, 90 in a steam generator (270) and 840 in an RTG, phase
  fabric 12,598. So combustion and differential generators need 0.8 and 0.5% less fuel than the numbers say.
- The burning value is that of the *item now held with the lowest id*, not of the one burning: coal 1, spore pod
  1.15, pyratite 1.4 (times 3 in burning time), blast compound 0.4 and it blows the generator up. RTG: thorium 1, phase fabric 0.6 (times 15).
- With no item held it keeps the last value while the fire lasts.
- It accepts every burnable item, each up to its capacity.

**Solar** (`power/SolarGenerator.java:26-34`): production * solarMultiplier * (light + 1 - darkness of a dark sector). 1 on
an ordinary map. No start, no gap.

**Thorium reactor** (`power/NuclearReactor.java:114-151`): makes 15 * thorium held / 30, so it must be *kept full*, not just fed. Heat rises by
0.005 * fullness * scale; each unit of coolant takes 0.125 away, so a full one needs 0.04 a tick (2.4/s). **At heat 0.999 it blows up**:
without coolant a full one lasts 200 ticks after its tank is empty. The hotter, the more it burns: one item per
360 / (scale + 10 * heat) ticks.

In 40,000 ticks of simulation with one thorium a second: 2.4 and 2.39 cryofluid a second are enough; at 2.3 it gets
hot, burns thorium faster than it comes and settles below full power; at 2.0 it blows up.
**It needs more thorium than it burns until it is full**: at exactly 1/6 a second it burns every item as it comes, never fills
and gives 0.04% of its power. At one a second it is full after 35 s; each item missing after that costs 30 of the 900/s.

**Impact reactor** (`power/ImpactReactor.java:87-110`): works only while status is at least 0.99 and its liquid and item are there.
Then warmup goes 0.001 of the way to 1 each tick, else it falls by 0.01 of itself. Makes 130 * warmup^5.
- It gives more than it takes from warmup 0.7192 on, 1,270 ticks (21 s) after the start. Before that others have to give it up to 25 a
  tick: **a print with only impact reactors never starts.** In all that is 23,600 units: 6 small batteries
  charged beforehand, or one large one. Full power comes after 6,905 ticks (115 s).
- **It works only while an item lies in it**, and every 140 ticks it uses one up. Fed at exactly 3/7 blast compound a second it
  is always empty at the wrong moment and never gets warm (made after 400 s: nothing at 0.43/s, 6,794/s at 0.45/s,
  7,605/s at 0.5/s). It needs a little more than it uses, until two are in it.
- A tick below 0.99 costs far more warmup than a tick of work gives: at 0.72 it is 26 times as much.

## What follows for a print

1. *Sharing:* a print is short in a tick exactly if made < needed and the batteries are empty.
2. *Even supply is not enough at the start.* A generator with nothing in stock goes dark when its next item
   is late by one tick, and the guarantee only says that n items come in n / rate seconds. Proved in
   [Lasting.bend](Lasting.bend): one item in stock when it starts is enough for ever (without a battery from tick
   2 on), or a battery with the power of one item's ticks. Without either the plant can go dark, but for no more than
   that time in all, however long it runs.
3. *Fuel first.* If fuel and machine share a belt, the machine's stock fills first or the generator's does,
   depending on the neighbor order. Test both.
4. A print needs a node of its own if anything in it needs power, even when its generators touch.

## Compared with the game

explore/overdrive runs random crowded prints in both and compares every number of the state after every tick, as bits:
time scale, boost, heat, charge, status, progress, items, liquids, belts, bridges, timers.

| What | Prints | Ticks | Differences |
| --- | ---: | ---: | --- |
| random prints 10000 to 12799, 600 ticks each | 2,800 | 1,674,914 | none |
| random prints 20000 to 20499, with large nodes, 600 ticks each | 500 | 298,096 | none |
| 16 overdriven silicon prints, 4 hard tests each, 6,000 ticks | 64 | 384,000 | none |
| 31 prints with generators and reactors, 3 hard tests each, 4,000 ticks | 93 | 372,000 | none |
| the 33 fixtures in tests/fixtures/power, 6 hard tests each, 6,000 ticks | 198 | 1,188,000 | none |
| prints in tests/fixtures/overdrive (one of them since replaced by a smaller one), 6 hard tests each, 6,000 ticks | 204 | 1,224,000 | none |

The first line's prints hold, among others, 1,758 projectors, 781 domes, 1,566 combustion, 182 steam, 66 differential and 192 RTG generators,
942 solar panels, 54 thorium and 21 impact reactors, 760 batteries, 7,003 power nodes. Earlier rounds found mistakes, all fixed since.

Blast compound in a generator, solar panels in the dark and a node cut off by plastanium walls were only read.

The rules of Lasting.bend were run beside every generator and power graph of the prints with generators (`overdrive lasting`),
in 8 hard tests of 12,000 ticks each: 4,992,000 generator ticks, 185,884 of them dark, no difference. A fire goes out when the
rules say so, and all users have full power exactly in the ticks when they say so. The burn time there is the
float's (121, 221, 90, 840). One thing is not in Lasting.bend: an unloader can take fuel out of a generator again.
Boosted generators aren't in it either.
