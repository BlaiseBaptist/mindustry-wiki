# The seam for six smelters: SixPrint.six() (claude/bend2-sixframe)

What the coal half and the sand half have to give, exactly: model/NetSeam.bend (for any wiring) and model/SixSeam.bend (this print, every
number named). Both are statements; they were written before the frame is proved. If the frame shows that one of them is wrong or too weak, I
correct it here and say so at the top. The seam of the five-smelter print is now in explore/three/SEAM5.md.

STATUS: statements check. The frame (SixAny.six_from) is not proved yet. Last change of a statement: none so far.

## The aim
    SixAny.six_from(Coal, Sand, Fine, their laws, lim, the bound) : AnyUp.AnyUp(SixPrint.six(), Tb.rate(180n))
You work with numbers only. No block, belt, gate, item, luck or tick of the machine occurs. That each visit of the print is one of the events
below is my part, silicon too: a smelter is never full of it.

## A moment: N.Moment{b, m, owed, x, lag, gc, gs}
- x: `S.six(a, b, c, d, e, f, p, q, pl, ql, u, v, x, y)`.
  a to f: the smelters, `Dish{c, s, l, v}`: coal, sand, l + 1 steps to the end of the craft, v: already visited in this tick.
  p, q: the ends P (coal, gives to A, B) and Q (sand, gives to D, F, E), pl, ql: the phase conveyors outside that send to them, `Tank{n, v}`.
  u: unloader for sand of A, B, D. v: for sand of C, F. x: for coal of A, D, E. y: for coal of B, C, D, F. `Crane{k, us, v}`: it can move at its
  k-th visit from now; us: for each of its smelters, in that order, how many moves of this unloader ago it last took part.
- b: Cold (first tick, no power), then Rest and Go in turn: the conveyors outside send only in Go.
- Books in parts, m parts are one smelter-tick. owed <= 6 m comes on top of lag at each new tick, a working visit takes m off, never below 0.
  lag starts at 234 m (39 steps for each smelter). gc, gs: work that the coal and sand stand for that are due but not in the print yet;
  a coal is 40 m, a sand 20 m. They change only at the turn of a tick.

## The events (N.Ev; N.Visit says what is known, N.after what changes)
- `Cook{i, c, s, l, d}`: smelter i works (d = 1: l goes down, or at l = 0 it uses 1 coal and 2 sand and starts at 39) or stands still
  (d = 0: only in Cold, without coal, or with less than 2 sand). In one timing the last step can take one visit longer.
- `Give{j, t}`: end j gives one item to the smelter at place t of its rope, which has less than 10; or to nobody, if it is empty or all have 10.
  Which of several is not said (they go in turn; tell me if you need that).
- `Send{j, went}`: in Go one item goes on to the end, unless the conveyor is empty or the end has 10.
- `Lift{a, h}`: Wind: not yet, k goes down by 1 (k was 2 or more). At k = 1 one of these: Pass{g, t, k'}: one item from place g to place t, then k' is 5
  or 6; Idle: nobody can give while another takes; Even: all hold the same, 1 to 9. After Idle and Even k stays 1.
  t is the first in `Fore` of those with less than 10, g the last of those with 1 or more. Fore: who holds less; of equals, who took part longer ago.
- `Else`: a block without coal and sand. Nothing changes.
Each smelter, end, conveyor and unloader is visited exactly once a tick, in any order; nothing is said about the order staying the same.

## What to give
Choose `Coal, Sand : N.Moment -> Data` and `Fine : N.Ev -> N.Moment -> Data` (what coal promises sand about a visit).
1. `S.CoalVisits(~Coal, ~Sand, ~Fine)`: a visit keeps Coal, and Fine holds. Both may be used before the visit.
2. `S.SandVisits(~Sand, ~Fine)`: a visit keeps Sand, given Fine.
3. `S.Turns(~Coal)`, `S.Turns(~Sand)`: the turn of a tick (N.Turn, N.turned): all are visited, items come in (N.Came), marks are cleared, lag grows by owed.
4. `N.Starts(~Coal, S.wire())`, `N.Starts(~Sand, S.wire())`: the empty print after the first feeds.
5. `N.Bounds(~Sand, S.wire(), lim)`: lag is at most lim m, for one lim of your choice, 234 or more.
In 1 to 3 every law also gets N.Par: 1 <= m, owed <= 6 m, no more than 10 of anything anywhere, l <= 39, k from 1 to 6, us as long as the rope.
`S.from_coal`, `S.from_sand`, `S.from_turns` turn 1 to 3 into the general form that the frame takes.
If sand doesn't need coal's help, take Fine that says nothing (tests/model/sixseam.bend shows how all this looks in use).

## In Bend
- Give Coal, Sand, Fine by name, as defs with plain arguments: `def Coal(x: N.Moment) -> Data`, not `+x`, and no `x => ..`.
- `N.dish(ds, 3n)`, `N.tank`, `N.crane`, `N.after` compute away on the named state, so what is left to prove are numbers.
- The verdict checks laws with ~ arguments only where they are used: use each once.

## Tell me
Put into your SEAM.md what you miss (a fact about a visit, the order of an end's turns, a tighter k). Adding facts is cheap now.
