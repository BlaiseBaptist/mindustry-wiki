# From per-tick facts to AnyUp: what a print has to prove

All names are in `model/BehindAny.bend` unless a file is given. For prints with one coal inlet, then one sand inlet (`KeepUp.TwoPorts`,
proved for every row of the table: `KeepUp.ports`).

## The goal

`up_by(p, top, two, h) : AnyUp.AnyUp(p, top)`, where `two` is `KeepUp.ports_1()`, `ports_2()` or `ports_3()`, and
`h : StandUp(p, top)`. `StandUp` has the same arguments as `AnyUp` (r, c, s, gc, gd, fit, luck) and asks for
`StandAny(x, y, r, per_tick(gc), per_tick(gd))`, x being `KeepUp.begin(.., Nominal, ..)` and y the same with `Float`:

    StandAny = (most, BehindAny(~labour Nominal, owed_of(r), per_of(r), most, gc, gd, x))
             & (kept, SellsAny(~labour Nominal, ~B.silicon, kept, gc, gd, x))
             & (most, BehindAny(~labour Float, owed_of(r), per_of(r), most, gc, gd, y))

Labour is `~(z => Behind.labour_in(~M.Nominal{}, z))` or the same with `~M.Float{}`. `owed_of(a/(1+q)) = 2 a`, `per_of = 3 (1+q)`.
So this is `Behind.Steady` with arrivals. `lag_items` gives the first and the third part, `sells_any` the second.
The rates c and s the print is connected for matter only for the blocks: hauls take the place of the feeds' rates.

## One tick

- `fed(m, a, b, s) : B.Live`: plant m in state s at the start of a tick in which coal comes if `a`, sand if `b`. By computation it
  is `B.Live{B.Plant{parts, [Feed{.., Rate{1n, 0n}} or Feed{.., Rate{0n, 0n}}, ..]}, s}`. The feeds have whole numbers as levels, so a
  `step_eq` you have for all feed rates applies with those rates. `then(x) = B.live_state(B.step(x))`.
- `Owing{coal, sand}`: what each inlet owes, in 1/den of an item. `owing(gc, gd, a, b, o, s2)` is the debt after the tick (0 if five
  items wait at that inlet in s2: `full_at(0n, s2)` for coal, `full_at(1n, s2)` for sand; otherwise debt + num - den if an item
  came, at least 0, and debt + num if none came).
- `Light(gc, gd, o)`: neither debt reaches a whole item. You get it for the debt before and after each tick. It is all you get.

## lag_items: work held, in whole smelter-ticks (40 a coal, 20 a sand)

You choose `E` (what is fixed), `G` (ghost, for example a short copy of the state), `plant, gc, gd: E -> ..` (items a TICK), and
`Inv: E -> G -> Owing -> B.State -> Data`, `coal, sand: E -> G -> B.State -> Nat`, `owed, per, coal_full, sand_full: E -> Nat`.

    turn: @+e @+g @+o @+s @+i:Inv(e, g, o, s) @+was:Light(gc, gd, o) @+a:Bool @+b:Bool
          @+now:Light(gc, gd, owing(gc, gd, a, b, o, then(x))) -> ItemTurn(.., e, g, o, s, a, b, x)      where x = fed(plant(e), a, b, s)

`ItemTurn` = a new ghost h, `Inv(e, h, owing(..), then(x))`, and

- `ItemLine` for coal: `Inl{(five items don't wait, coal + (40 if a) <= coal' + work)}` or `Inr{coal_full <= coal'}`. When five items
  wait only the second will do. Count the waiting items (`levels`) as held.
- `ItemLine` for sand, with 20, b, `sand_full`.
- `ItemReason`: `Inl{owed <= per * work}`, or `Inr{Inl{Short coal'}}`, or `Inr{Inr{Short sand'}}`. `Short` counts the debt as held:
  `1 + den coal' + 40 debt' <= den coal_full`. `short_whole` gives it from `coal' + 40 <= coal_full` (sand: `sand' + 20 <= sand_full`).

So: whenever fewer smelters work than the request needs, one of the two stocks is at least one item below its full mark; and whenever
an inlet can't get rid of its items, that stock is at its full mark.

The other arguments: `two` (`Two(plant(e))`: no third feed, `+e => {==}`), and three facts about the one `e` you start with, given
right after it: `per_pos` (`per_of_pos(r)`), `coal_brings` (`coal_brings_of(r, gc, le)`), `sand_brings` (`sand_brings_of(r, gd, le)`);
both `le` are in `KeepUp.Enough`. Facts about the rates that `turn` needs go into `Inv`. At the start: `Inv(e, g, none(), s)`.
Result: `BehindAny(~work, owed, per, per * (coal_full + sand_full), gc, gd, B.Live{plant(e), s})`.

## sells_any

Same `E, G, Inv` and the same per-tick arguments. Show `Stage`: a new ghost, the invariant, and
`work + held <= 40 * silicon + held'`; and `cap`: `held <= kept`.

## If whole smelter-ticks are too coarse

`lag_by` is the same law with any two measures (they also see the debts) and `Behind.Line`, `Behind.Reason`; the debts are then yours.

# From AnyUp to the answer

- `AnyRuns.row_any(k, claim, q, ok, want, fit) : Rule.works(q, Table.design(k, q, n), n)`, n being `Table.copies(k, q)` and
  `claim : AnyUp(Table.chosen(k), Table.rate(Table.units_at(k)))`. `row_many`: the same for any n that makes enough. `core_any`: for any
  print with `Table.Core`, `copies_any`: for any print with two ports and any top rate.
- `RuleTop.sure(q, want, fit, run, rooms) : Final.Certain(official, q)`, with `run : RuleTop.Run(q)` (the claim about the picked print)
  and `rooms : RuleTop.Rooms(q)`. `rooms_over` gives the latter from `Top.Rooms(q)`, so every size limit for the older law counts.
- `RuleTop.steady_once(q, d, n, w) : Law.works(q, d, n)` needs `Rule.works` only once.
