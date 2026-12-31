# Unit factories and reconstructors, exactly

Mindustry v160.9 at 60 ticks a second. Serpulo only. Paths are below `core/src/mindustry/`. The rules marked *compared* are the class
`Rule` in [explore/units/UnitRules.java](../explore/units/UnitRules.java), which runs beside the game and compares every item count, the
progress, the payload and every unit that leaves, after every tick: 672 rows, 32.3 million machine ticks, no difference. The runs had
random supply, walls put before the exit and a unit limit of 0 at random times. *Read* means read in the source only.

## Numbers

| machine | size | cost | power/s | makes | ticks | takes |
| --- | --- | ---: | ---: | --- | ---: | --- |
| ground factory | 3 | 250 | 72 | dagger | 900 | 10 silicon, 10 lead |
| | | | | crawler | 600 | 8 silicon, 10 coal |
| | | | | nova | 2400 | 30 silicon, 20 lead, 20 titanium |
| air factory | 3 | 190 | 72 | flare | 900 | 15 silicon |
| | | | | mono | 2100 | 30 silicon, 15 lead |
| naval factory | 3 | 400 | 72 | risso | 2700 | 20 silicon, 35 metaglass |
| | | | | retusa | 2100 | 15 silicon, 20 titanium |
| additive reconstructor | 3 | 410 | 180 | tier 2 | 600 | 40 silicon, 40 graphite |
| multiplicative | 5 | 2100 | 360 | tier 3 | 1800 | 130 silicon, 80 titanium, 40 metaglass |
| exponential | 7 | 6800 | 780 | tier 4 | 5400 | 850 silicon, 750 titanium, 650 plastanium, cryofluid 60/s |
| tetrative | 9 | 10000 | 1500 | tier 5 | 14400 | 1000 silicon, 600 plastanium, 500 surge, 350 phase, cryofluid 180/s |

`content/Blocks.java:6302-6418`. A naval factory stands on water (`:6333`).

## Items (compared)

- **Room.** A reconstructor holds twice what it takes. A factory holds twice the *largest* amount that any of its plans takes of the item,
  whatever plan is set (`UnitFactory.java:99-107`, `:466`). Ground: 60 silicon, 40 lead, 20 coal, 40 titanium. Air: 60 silicon, 30 lead.
  Naval: 40 silicon, 70 metaglass, 40 titanium. So a dagger factory stores silicon for six daggers and lead for four.
- **Accepts** an item of the set plan while it holds less than its room (`:471`), from any side, also while a unit is being built or waits.
- The items are taken when the unit is finished, not when it starts (`:443`; `Reconstructor.java`, `consume()` in `updateTile`).
- An unloader can take items out of both, so one can share silicon between a factory and its reconstructor (*read*; used by prints that pass
  in the game).

## A factory, each tick (compared)

1. If it holds no finished unit and has the full amount of every item, its progress rises by 1 (by the power it gets, if that is less: *read*).
   If something is missing the progress stays where it is.
2. A finished unit moves towards the exit, 0.7 of a unit of length a tick: 18 ticks. In the 18th it already tries to leave.
3. If no unit is there and the progress has reached the time, the items are taken, the unit is there and the progress is 0. It moves from the
   next tick on. While a unit is there the progress stays 0.

So with items at hand and a free exit a factory makes one unit in **time + 18 ticks**, not in its time: dagger 918, crawler 618, nova 2418,
flare 918, mono 2118, risso 2718, retusa 2118. That is 3.92 daggers a minute, not 4. (The calculator's `unit_capacity` counts one tick more, which is safe.)

## A reconstructor, each tick (compared)

1. It takes a unit if it holds none, the unit has an upgrade, and the giver isn't on its exit side (`acceptPayload`). The unit counts as
   arrived in the giver's update.
2. The unit moves to the middle, 0.7 a tick. From the tick in which it arrives, the progress rises by 1 if all items are there. The machine looks
   at the unit it had a tick before (`constructing` is set after the check in `updateConsumption`), which only matters for a way of one tick.
3. At its time the items are taken and the upgraded unit moves out as from a factory.

Ticks a unit needs:

| size of the machine | in | in, after waiting at the giver's edge | out |
| --- | ---: | ---: | ---: |
| 3 | 18 | 18 | 18 |
| 3, one tile aside | 21 | 21 | 18 |
| 5 | 29 | 29 | 29 |
| 7 | 41 | 40 | 40 |
| 9 | 53 | 52 | 52 |

It is longer without waiting because the giver hands over the place the unit had one tick earlier. An additive reconstructor takes 600 + 35 or
36 ticks a unit, by the update order: at most 5.67 a minute, so only crawlers ever wait for it.

## Hand-over (compared)

- The block before the middle of the exit side is asked, and only that one (`movePayload`, `BuildingComp.java:824`). A reconstructor of the
  same size may stand up to one tile aside, and may turn left or right. It can't face back.
- If the next machine is busy the unit waits at the edge and the factory stands still. It tries again every tick.
- With no payload block there, the unit steps out, if the tile before the exit isn't solid (`PayloadBlock.java:223`). Belts aren't solid.

## Blocked exits (compared)

A unit stays inside and the machine stands still while
- a solid block is before the middle of the exit side;
- the team has as many units *of this type* as the unit limit (`entities/Units.java:115`). A finished unit still inside doesn't count. The
  factory builds one more and keeps it. The limit is the rule's `unitCap` plus what the cores add. In the middle of a chain the limit does nothing;
- for a unit that walks or swims: another one stands in the way (`UnitPayload.java:126`, *read*), or the tile next to it is solid.

**The update order changes** (compared, `tests/unit-traces.mjs`): a conveyor that has been empty for 60 ticks sleeps and leaves the list of
buildings (`entities/comp/BuildingComp.java:655-672`); the last building takes its place in the list (`EntityGroup.removeIndex`). It joins at the
end when an item wakes it. So a conveyor built before its factory can come after it later on, which costs one tick for that unit. The law in
`model/UnitLaw.bend` therefore allows any order in any tick.

**The first unit of a factory that looks west** needs 32 ticks to leave instead of 18, if it walks or swims: it starts facing east, turns 3 degrees a
tick, and can't step out while it looks back at the factory. The factory keeps the angle, so later units don't wait. (A game with a screen
turns it when it draws the factory.)

## What this means for prints

- A factory's and a reconstructor's stores are large: at least two units' worth. Uneven supply of the parts doesn't slow a print as long as the
  inlets bring enough on average since they were last full.
- Speed is limited by time + 18, by the hand-over, and by the crafters. A press makes 0.667 graphite a second and an additive
  reconstructor takes 40: one press is one tier 2 unit a minute.
- The exit side must look out of the print, and stay free outside.
