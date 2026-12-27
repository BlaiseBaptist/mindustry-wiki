# The tick model of the direct silicon trial

[Machine.bend](Machine.bend) steps a layout of silicon smelters, conveyors,
titanium conveyors and one power node, one game tick at a time. It restates
what `siliconTrial` in [Sim.java](../dumper/Sim.java) does with the v160.9
game. Bend proves facts about this model; that the model is the game is
checked by comparison, not proved.

A `Job` is a layout, a request and a timing. The feeds take their rates from
the request; nothing is fixed at 1.5 silicon, 1.5 coal and 3 sand per second.
`init` builds a `Live`: the fixed machine and its `State`. `step` is one tick.
`silicon`, `coal` and `sand` count what the coming tick delivers and takes.

## The two timings

- **`Float`** adds `1f / 40f` to a smelter's progress each tick, as the game
  does. Rounding loses one tick in 2,796,201: of 69,905 crafts, one takes 41
  ticks. A smelter really makes about 1.4999995 silicon/s, so an exact request
  for 1.5/s is refuted. Use `Float` to compare with the game.
- **`Nominal`** takes exactly 40 ticks per craft. **It is an approximation, not
  the game.** Its craft rate is too high by 1 part in 2,796,200 (3.6e-7). Use it
  for requests stated at the nominal rate.

`Nominal` can differ from the game in either direction. It accepts a request
that the game misses by up to that margin. The lost tick also slowly shifts
crafts against the feeds and the 5-tick unloading timer, so the game goes
through timings that `Nominal` never sees. We have no proof that a print whose
belts carry mixed items can't jam, or recover, at one of those.

For the 4x2 print at 1.5/1.5/3, `Nominal` first repeats a state at tick 108
with period 40: 1 silicon, 1 coal and 2 sand. Under `Float` we found no repeat
in 111 million ticks, so `decide` is only practical with `Nominal`.

## Floats

The tick length is fixed at 1. A `U32` counts units of 2^-29.

| Value in the game | Here | Exact? |
| --- | --- | --- |
| Item position on a belt (`ys`), `minitem` | `U32` | Yes. The speeds, 0.4f, 0.5f, 0.7f and 1f are all whole units, and sums stay below 2^32. `rounded` rounds each result to 24 bits, ties to even, as the game's floats do. |
| Craft progress | `U32` | Yes with `Float`. `Nominal` counts ticks to 40. |
| Unloading timer | `clock`, 0 to 4 | Yes for the first 2^24 ticks (77 hours). After that, `Sim.java`'s clock stops and its smelters stop unloading; the game's own clock gets coarser. The model goes on. |
| Time until an empty belt sleeps | `nap`, 0 to 60 | Yes. |
| Power satisfaction | a `Bool` per smelter | Yes. The trial's source gives far more than any print can use, so it is 0 or 1. |
| Feed counters | a `Nat` in units of 1/denominator | No, on purpose. The feeds are exactly the requested rate. `Sim.java`'s floats feed 1 coal too few in 2,796,201 ticks and 1/20 of a sand too many in 8,388,599. |
| Sideways offset, `clogHeat`, warmup, `mid` | left out | They don't affect items. `mid` is always the rearmost slot when an item enters from the side. |

## Rules

- **Belts** hold 3 items. The front item moves first. Each item keeps 0.4 behind
  the next, and 0.4 behind the rearmost item of a belt ahead that faces the
  same way. An item at 1 is offered to the block in front.
- **Accepting.** From behind: `minitem` at least 0.4, entering at 0. From the
  side: more than 0.7, entering at 0.5. Head-on: never. `minitem` is the value
  from the belt's last update, so it can be out of date, as in the game.
- **Smelters** hold up to 10 each of coal, sand and silicon. They run with 1
  coal, 2 sand, power and fewer than 10 silicon. Inputs are used up when the
  craft ends.
- **Unloading.** A finished silicon is offered at once; every 5 ticks one more
  is offered from the buffer. Neighbors are tried in turn, starting after the
  last one that accepted.
- **Update order.** Placement order at first. A belt that falls asleep is
  replaced by the last entry; one that wakes goes to the end. So the order of
  the tile list matters: it can decide whether a print runs or jams. Don't
  sort the tiles.
- **Ports.** Coal enters the lowest row and sand the row above, both at the
  west edge; silicon leaves the lowest row at the east edge. All three need an
  east-facing belt.
- **Power.** A smelter has power if the node touches it or links to it, and the
  node has at most 9 links, which leaves a slot for the grid. A link needs less
  than 6 tiles from the node's center to the smelter's edge. Links apply in
  order and **toggle**: naming the same smelter's lower left tile twice removes
  the link. Links to anything but a smelter do nothing.

## Faults

A fault never clears (`fault_sticks`), and from the faulty tick on nothing
counts as delivered (`fault_pays_nothing`, `faulted_makes_none`). It can't come
from the model itself: `never_lost` proves that the update loop never runs out
of fuel or follows a bad index. The two causes are the trial's own:

- the layout is one `siliconTrial` throws on (`trial` is false);
- a wrong item reached the exit or an input port.

So, apart from the differences below, a fault fails only prints on which the
trial would throw if it ran long enough; the real one stops after 600 seconds.
**That can exclude a print a player would call working**, such as one that leaks
a single coal to the exit. If such prints should count as rivals, the trial's
rule must change, not just the model.

## Differences from the trial and the game

1. **Neighbor order.** For belts placed before the smelter they touch, the
   game's order comes from identity hashes, so it isn't specified. We use tile
   order. The recorded traces were made with that order forced, so they
   **don't** test it. It matters only when a smelter has two or more belts it
   can unload to before it in the tile list. Running the game with reversed
   order moved some deliveries by a few ticks (14 instead of 15 after 900) but
   turned no print from running to jammed. We have no proof that it can't.
   Listing smelters before belts avoids the question.
2. **The trial's power source** stands on the nearest free tile and powers any
   smelter it happens to touch (`powered by the source`). We don't count that:
   only the print's own node connects to the grid. The model can fail a print
   that passes the trial this way.
3. **No free tile within 5 of the node.** The trial then crashes; the model
   doesn't.
4. **Misleading headers.** The trial throws on a tile outside the header. The
   game builds it, and so does the model: `trial` asks only that the tiles don't
   overlap and fit in 128 by 128, wherever they are.
5. **Building by hand.** We model `Sim.java`: everything is placed, then
   configured, and nothing links itself. When a player builds the print, each
   node is configured as it finishes, so links to unfinished blocks are lost,
   and unlinked nodes and smelters link themselves. A print can therefore have
   power in one case and not the other, both ways.
6. **Frame rate.** The real game's tick length varies. The model's is always 1.

## What is proved

- `state_sound`, `state_complete` (and `live_*`): the equality test is exact.
- `init_safe`, `step_safe`: every reachable state is `Safe`. Belt positions
  and progress are at most 1, buffers at most 10, `nap` 60, `turn` 7, `clock` 4,
  each feed owes at most 5 items, every index is valid, and the order plus the
  sleeping belts are no more than the parts.
- `coded`, `code_inj`: safe states have different codes below `2^bits(j)`.
- `beats`: `beat` returns the same counts and state as the separate functions.
- `repeat` and `decide` put these into [Repeat](Repeat.bend) and
  [Service](Service.bend). No invariant is left open.

Service feeds every copy in full. For n copies sharing one supply, build the
job from `split(request, n - 1)`.

## How it was checked

- `node --test tests/model-traces.mjs`: `Float` matches 17 of 18 recorded game
  traces bit for bit (positions, progress, order, deliveries). The other is
  `powered by the source`. The two traces with `Sim.java`'s float feeds and the
  auto-linked one are not compared.
- Once, by hand: the same 17 prints for 20,000 ticks, and 1,200 random layouts
  for 1,500 ticks against the real game. Of those, 1,193 matched on every tick,
  6 differed only in what is counted from the tick of a fault, and 1 was
  powered by the source. Faults came on the same tick every time.
- [tests/model/machine.bend](../tests/model/machine.bend): the kernel checks the
  4x2 print up to its first silicon on tick 137, and that the reversed print
  delivers nothing over any horizon. Running the file makes the long runs: 450
  silicon in the trial's second 300 seconds.

Not checked: `Float` against the game past 20,000 ticks, so the lost tick was
compared as a count only, and any other game version.

## Speed

On a busy Core Ultra 7 165H, for the 4x2 print:

- compiled, one thread: about 400,000 to 470,000 ticks per second;
- Bend's checker: about 60 ticks per second;
- the BendTT kernel can't evaluate 137 ticks at once, so the test goes 8 at a
  time.
