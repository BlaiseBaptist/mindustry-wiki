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

For Ports they are `ports_swap`, `ports_read`, `ports_again` and `ports_whole`. For `model/Blocks.bend` they are
`blocks_swap`, `blocks_read`, `blocks_again` and `blocks_whole` in `model/TimingBlocks.bend`: they hold for every block
of that file, with no exception. No block but the smelter reads a craft clock, and it reads only its own.

## Any blocks, any luck (`model/TimingBlocks.bend`)

`Law.runs` and `Law.keeps` ask for every order of every block's neighbours and every start of the unloaders' counters
(P12). Those are infinitely many, and come down to a finite list:

1. A block meets its order only through its list of neighbours, so for n neighbours the n! orders are all there is
   (`norm_same`, `norm_in`). Plastanium conveyors see the orders of the whole print, but only through these lists.
2. Only the ranks of an unloader's counters matter, and ranks of ranks are the same ranks (`ranks_twice`).
3. For each block the condition takes *reps*, orders and starts of which every other gives the same block (`site_ok`).
   A belt has one rep. A smelter with 4 neighbours has 24.
4. `each` asks for a Nominal loop and a Float cover for every choice of one rep per block.

`quick_runs` is all this together, and `quick_runs_runs` proves that it implies `Law.runs(o, q, d, n)` for any update order o.
The proof is not a test of a few orders. But the list grows as a product over the blocks: the 4x2 has 24 choices, the 2x6 and the
6x2 have 4 and the 4x3 has 576. The 6x3 of the table has 103,680, because its underflow gates and its middle smelter have many
neighbours. That is too many to run, so nothing is claimed for it.

### Requests below the full rate

`Law.busy` asks for the labour of the request. Below the full rate the smelters may wait, so a cover, which says that no
smelter ever waits, is too strong when the supply is below full use too. Two things cover such requests:

- `keeps_less`: if one copy keeps working at the supply rates rs for the full rate, then n copies do at rs for every request
  of at most n times the full rate. So one check at full supply settles all requests of a row of the table at that supply.
- `labouring` (`Loops` in a proof): the Float run repeats after j ticks every r + 1 ticks, and in that loop the smelters do
  the labour of the request, waiting or not. `labouring_busy` proves that this is enough. At half its rate the 4x2 repeats
  every 5,592,400 ticks: about a minute of compiled Bend, far too long for the kernel.

A loop settles one request at one choice of rates. A row of the table serves infinitely many requests, each with its own
inlet rates, and `Law.keeps` asks every rate from the request's use upward. That is still open. What is missing is
a cover for states in which smelters wait: a version of `swap` for ticks that are not full work, and a stock of work done
ahead for each state of the cover. Even that would settle one rate at a time. All rates at once needs an argument about how
belts fill: a bound on how far the smelters can fall behind, which `model/Behind.bend` (claude/bend-three) turns into
`Law.runs` and `Law.keeps`. It is not enough to say that more supply never makes a smelter work less, since that is not true of every print: k2-cost126
stops because it gets more. The bound has to be proved for each print.

### More supply than is used (P11)

`Law.keeps` ranges over every rate an inlet may be offered. **No condition here covers them all.** `quick_keeps` takes a
list of rates, and `quick_keeps_at` proves what `Law.keeps` asks at the rates in that list, for every luck, and at no other
rate. A finite list of runs can't reach the rest: a hair more than is used takes any length of time to fill the belts,
and stops them at every filling on the way. `keeps_if` says what is left: the same for every rate on offer.

`stops` and `misses_keeps` go the other way (`misses_runs` for `Law.runs`). One rate on offer at which the Nominal loop
makes too little silicon, or the Float loop does too little work, refutes `Law.keeps`. It refutes the print with a plain
coal belt beside a smelter, `explore/law/k2-cost126.json`, at 2% more.

## Results

"Kernel" means that `--verdict` checked the proof. "Computed" means that the compiled program evaluated the condition; by
the theorem the claim follows, if one trusts the compiler. All are in `tests/model/timing.bend` but the ones marked *.

| print | supply per inlet | answer | how |
| --- | --- | --- | --- |
| 4x2 (Ports) | 5 coal, 5 sand | `runs8` | kernel |
| 7x2 (Ports) | 5 coal, 5 sand | `runs8` | kernel |
| 4x2, 7x2, 7x2 with titanium outlet, 14x2 (Ports) | exact | never waits | computed |
| 7x2 (Ports) | 1.7 coal, 3.3 sand | never waits | computed |
| coal passing a smelter, plain conveyor | 1.5 | no cover found; jams after 207 hours* | see below |
| the same | 1.6 | no cover found, stops within 20 minutes | computed |
| the same | 3, 4.5 | never waits, both tile orders | computed |
| the same, titanium | 1.5, 1.6, 3 | stops within 20 minutes | computed |
| the same, titanium | 4.5, 9 | never waits, both tile orders | computed |
| coal and sand on one belt | a tenth more | stops within 20 minutes | computed |
| 4x2 (Blocks), all 24 starts | exact | `Law.runs`* | computed |
| 4x2 (Blocks), all 24 starts | a fifth more; full belts | `keeps` at these rates | computed |
| 2x6 of cost 127 and 6x2 (Blocks), all 4 starts | a fifth more; full belts | `keeps` at these rates | computed |
| 4x2 (Blocks), all 24 starts | a full coal belt, exact sand; exact coal, a full sand belt | `keeps` at these rates* | computed |
| 2x6 and 6x2 (Blocks), all 4 starts | exact | `Law.runs`* | computed |
| 4x2, 2x6 and 6x2 (Blocks), any request a row serves, any copies | full belts | `keeps` at these rates | kernel, from the check above |
| 4x2 (24 starts), 2x6 and 6x2 (4 starts each), half the full rate | exact for the request | makes and works enough (4x2, one start; the rest*) | computed |
| k2-cost126 (Blocks) | 2% more | `Law.keeps` is false | computed |

The definition agrees with every real-game result that could be tested here. The 7x3 for k = 3 and the 3x9 for k = 4 have
no fixture, so they were not. Plain conveyor at 1.5 coal per second is on neither list of the task: it ran for 20
minutes in the game and does so here. Followed on by a C++ copy of the model it jams after 44,739,299 ticks. P8 says for
ever, so P8 refuses it. 20 minutes in the game can't show that.

## Can `Law.keeps` be decided for all rates?

This section is paper and small runs. Nothing in it is proved in Bend, and the runs are not in the repository.

**What a rate does.** A feed's backlog grows by the rate each tick and is cut at 5 items. At the cut the phase is lost, whatever
the rate was. If the print then never empties the backlog, the feed is always ready, and the print runs on as if there were
no rate. So the rate matters only up to then, by the tick at which the backlog first fills. The closer the supply is to the
use, the longer that takes, without limit.

**A short list of rates is not enough.** k2-cost126, one start, Nominal timing, sand at 9 per second, coal from 3.040 to 3.149
in steps of 0.001: after 30,000 ticks every run was back in the same state 40 ticks later, so its fate is settled. It jams at 89 of
the 110 rates and works at 21, in turns: 3.107 works, 3.106 and 3.108 don't. In steps of 0.0001 more such turns appear. In
20,000 ticks it also works at every coal rate from 3 to 10.7 in steps of 0.7. The table's 4x2 and 2x6 made what is asked at
each of 120 coal rates in steps of 0.01 above the use (30,000 ticks).

**What can be decided.**
- That a print fails: try rates and starts in turn. `misses_keeps` turns one failure into a proof of `Law.keeps -> Empty`.
- One varying feed, all others always ready: which loop the print ends in depends on the rate through its continued fraction,
  read by a finite machine. So the set of rates for each loop can be computed. This is a sketch.
- Two feeds with rates of their own, as every print has: I have no proof that it can be decided, and none that it can't. The
  arrivals are then a rotation of a torus with two free angles, and the step above has no counterpart that I know of.

**Proposed supply.** The smallest change I see that keeps the meaning "more supply than is used does no harm": in each tick an
inlet brings 0 or 1 item, in any pattern, as long as in every stretch of t ticks in which its backlog is not full it brings
at least floor(r t) items, where r per tick is the least rate `offers` allows it now.
- Every constant rate from r up to one item a tick is such a pattern, so the new law should imply `Law.keeps`. It is
  stricter: it also covers a supply that comes in bursts.
- It is decidable. The surplus over r t needs only a bounded counter in steps of 1 / den(r), so state and counters form a
  finite graph. A print fails exactly if some loop that can be reached makes too little silicon or does too little work.
- It still refuses k2-cost126, which fails at constant rates.
- The prints of the table seem to meet it: with random arrivals of this kind the 4x2, 2x6 and 6x3 fell behind by at most 3, 5 and
  23 silicon in about 300,000 ticks, with one start each and under Nominal timing. The invariant of claude/bend-three also uses
  only that the supply adds at least what is asked. Random runs can miss a failure: k2-cost126 passed them too.

The other way out is to allow only rates with denominators up to a bound. That is a finite list and decidable at once, but it says
less: a grid of 0.7 per second would accept k2-cost126.
