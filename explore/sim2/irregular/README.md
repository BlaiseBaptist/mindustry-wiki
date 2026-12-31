# Irregular supply

The rule: in each tick an inlet brings 0 or 1 item, in any pattern, each inlet on its own, but in every stretch of t ticks
in which its backlog (at most 5 items) isn't full at least floor(r t). r is what the smelters use.

**As an automaton** (`FeedCount::Pattern`, `World::bring`). With r = num/den an inlet has a `debt`. It rises by num a tick; at
den an item must come, and den is taken off. An item that comes earlier sets it to 0, and so does a full backlog. The debt is
the most that any stretch up to now is behind r t, so this allows exactly what the rule allows. `tests/adversary.rs` checks
the rule for every stretch of random runs.

## Exact: `sim2 split` (src/split.rs)

The states of a whole print are too many (5 million and growing for the smallest one). But if every belt and every flip bit
serves one item (`World::apart` checks it), coal, sand and silicon can be followed one at a time:
- **Coal, sand**: all states of the belts, gates and inlets of the item, times how much of it each smelter holds. All else is
  left to the adversary: a smelter may use the item in any tick, but only once between 40 n and 40 n + 40, as a craft takes
  40 ticks (`Nominal`) or 40 to 41 (`Float`). Belts may be updated in any order, anew each tick, before or after the smelters.
- **Silicon**: a smelter may finish a craft at any tick, once in 40 n to 40 n + 40, and hands silicon to any neighbor that
  takes it. If never 10 wait, silicon stops no smelter.
- **Phase conveyors and bridges** on a supply line are followed whole, in any update order among the belts. An end that hands
  items to its neighbors may begin its round with any of them in every tick, which covers all neighbor orders.
- **An unloader between two smelters** (k3-9x2): it may move an item in any tick, and must within 20 ticks if it could all
  the time.

So one run covers both timings, every placement order, every neighbor order and every start of the counters. It follows more
than can happen: PASS holds for the real print, "not shown" says nothing. PASS means: from an empty print on, whatever the
inlets bring, only a bounded number of smelter-ticks is ever lost, and nothing but silicon leaves.

Why it is enough to look for loops with a full backlog and a starved smelter: src/split.rs, at the top.
It keeps two sets with one bit for each possible state: 9 GB for the coal of the 6x4. Groups of counts in place of counts would
save memory, but then the items no longer add up and even the 4x2 isn't shown to pass.
Not covered: junctions, routers, and unloaders other than the one above, so no print of the table from the 7x4 on.
Test of the method: every tick of 192 random runs of 60,000 ticks (8 prints, both items, both timings, shuffled update and
neighbor orders) is a step it allows; with 4% less supply than r it says "not shown". `exact.txt` has the results.

## Search: `sim2 adversary` (src/adversary.rs)

A beam search. It plays legs of 1 to 4000 ticks; in each an inlet brings as little as it may, floods, keeps up to n waiting, or
adds an item every n ticks. Each beam has other neighbor orders and likes lost work and, by weights of its own, much or little
of each item in each block. Its best states are followed for ever under every mix of late and flooding inlets, and at the end
the last legs are repeated for ever. A failure must repeat exactly or still lose work in the second half of 8,000,000 ticks (100,000 of 200,000 in the lines of
`search.txt` up to k5-7x4). Then it starts again
from the state that lost most, up to 12 times ("one after the other"): losses that could go on would show there.
`search.txt` has the results. No failure found is no proof.
`--ask R` asks for R silicon a second and supplies coal and sand for just that. Then only work missing against R counts; in a
stretch that doesn't repeat, more than 400 smelter-ticks of it. This is needed for the 8x4 (7.95), and it tests requests below
a print's largest. The exact check knows only the full rate.

## The outside end of a slow phase inlet

Before 1c01056 sim2 put a linked phase conveyor outside a phase inlet only above 11 items a second. The law (`Blocks.entry_of`,
`bare || fast`) does so for every phase inlet without a link, and with a bridge for every bridge inlet without one. An end without
a link takes nothing from a belt, so such a print made nothing at all. Now sim2 does as the law (test `slow_supply_gets_in`).
It changes a print only where an inlet without a link asks for 11 a second or less:

- 4x2, 2x6, 6x3: no such inlet. Never changed.
- 6x4, 7x4, 7x5, 8x5, 8x4, both 7x6: the sand inlet. Changed up to 5.5 silicon a second.
- 9x5, 10x5, 10x6: both inlets. Changed up to 11 silicon a second.

So all results at full rate stand, the exact ones too, and those of the fixtures that bring their own outside blocks. Of the
searches below full rate 20 were wrong, and all 20 said FAILS: 6x4 at 3 and 4.8, 7x4 at 3.75, 8x4 at 3.975, 7x5 at 4.5, 8x5 at 5.25,
9x5 at 6 and 9.6, 10x5 at 6.75 and 10.8, each in both timings. None had passed. `explore/check/results/search-low.txt` has them again.

## Files

- `run.sh`: makes `exact.txt` and `search.txt`.
- `k2-cost126.case.txt`: the pattern that jams that print, for `game/run.sh`. Lines "P" name the ticks in which an inlet brings
  an item. `sim2 adversary --ticks N` writes such a case for any failure.
