# Timing: what "for ever" means under Float (P8)

`model/Timing.bend` turns P8 into a definition, `runs8(q, design, n)`, and gives a condition that is quick to check and
implies it.

## The definition

A smelter's craft clock goes from 0 to 1 in 40 steps of 0.025. In 32-bit floats the 40 steps fall short of 1 now and
then, and the craft takes a 41st tick. From a clock at 0 the first craft does. After that each craft loses 2^-22 of a
craft (192 of our units of 2^-29) and the next late craft comes 2,796,201 ticks later. So a smelter that never waits
makes 69,905 silicon in 2,796,201 ticks: a little less than 1.5 per second. "At least 1.5 silicon per second" is false
for every print there is.

So the definition counts work, not silicon. A smelter *works* in a tick if its craft clock takes one full step, that is,
if the new clock is `pace(Float, old clock)`. A smelter that lacks coal or sand, has a full buffer or has no power does
not. One silicon is 40 such steps, whatever rounding does. `busy(job, q, n)` says:

> n copies of the print do at least 40 × (silicon asked) steps of work per second, over every stretch from the start, up
> to one constant that does not depend on the length.

and `runs8(q, d, n) = P.runs(q, d, n) & busy(float(d), q, n)`: the old Nominal claim, and full work under Float.

Why this is the right statement:

- **It asks for exactly what P8 says.** A smelter can do at most one step per tick. If q asks 1.5 silicon per second per
  smelter, `busy` holds exactly if the smelters of all copies together lose only a bounded number of smelter-ticks, for
  ever (`tireless_busy`, `busy_tireless`). A pause that happens once is forgiven. Pauses that keep coming back are not,
  however rare they are: they add up past every constant.
- **It does not forgive the rounding by a tolerance.** "1.4999 silicon per second is enough" would also accept a print
  that really waits one tick in 20,000.
- **A fault ends all work.** After a wrong item, or an inlet belt with a foreign item, nothing counts as work, so a jam is
  never accepted.
- **It can be decided** (`runs8_decide`): the machine is finite, so it repeats.
- **It implies the old claim** (`runs8_runs`).

### It does not know any block

The definition is `busy_on(S, step, dial, s, q, n)`. S is any state type, `step` one tick, and `dial` reads two things from
a state: whether the print has failed, and the craft clocks of its smelters. Belts, bridges, sorters, unloaders and what
comes later stay inside `step`. `busy_on_decide`, `tireless_busy`, `busy_tireless`, `steady_tireless` and `cover_tireless`
are proved at this level. For `model/Ports.bend` the three are `P.Live`, `P.step` and `dial`.

## The quick condition

Followed directly, a print repeats only after 14 million to 2 billion ticks. But all that Float adds to a print is a late
craft now and then. Everything else in a tick reads a craft clock for one thing only: does the craft end now?

1. `on_time_or_late`: from the start of any craft, the craft takes 40 ticks, or it takes 41 and at least 1,023 crafts of 40
   follow. After either the clock is at the start of a craft again. This is proved for every clock value by exact
   arithmetic on the rounding, not by trying values.
2. A *cover* is a list of states with the clocks blanked out, and `lags`: how many ticks each smelter is behind the first.
   `covered` follows the print from every state of the list twice: through one craft on time (40 ticks) and through one
   late craft (41 ticks, and `calm` crafts more, until the lateness has passed through all smelters). Every tick must be
   full work of every smelter, and both ways must end in a state of the list.
3. `cover_tireless`: if so, no smelter ever waits. A late craft may come at any craft: the check does not use when it
   comes. So the condition covers every way the craft clocks can drift against the belts and against the 5-tick
   unloading timer.
4. `quick(d, w, c)` starts a design, waits w ticks and checks the cover c. `quick_runs8`: with `P.runs` it gives `runs8`.

The cover is found by a program nobody has to trust: start with the state after w ticks and add where the two ways lead
until nothing is new. With supply to spare a cover has 5 states. At the exact rates it has 938, since every late craft
leaves 1/40 coal and 1/20 sand more on the belts, until they are full.

A new tick model needs four laws, stated in `cover_tireless`:

| law | says |
| --- | --- |
| `swap` | setting the clocks to others in which the same crafts end changes nothing in a tick of full work but the clocks |
| `read` | `dial` reads back the clocks that `paint` set, and `paint` does not touch the fault flag |
| `again` | painting twice is painting once |
| `whole` | painting a state's own clocks changes nothing |

For Ports they are `ports_swap`, `ports_read`, `ports_again` and `ports_whole`.
