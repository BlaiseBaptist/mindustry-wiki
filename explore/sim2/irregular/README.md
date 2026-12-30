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
- **An unloader between two smelters** (k3-9x2): it may move an item in any tick, and must within 20 ticks if it could all
  the time.

So one run covers both timings, every placement order, every neighbor order and every start of the counters. It follows more
than can happen: PASS holds for the real print, "not shown" says nothing. PASS means: from an empty print on, whatever the
inlets bring, only a bounded number of smelter-ticks is ever lost, and nothing but silicon leaves.

Why it is enough to look for loops with a full backlog and a starved smelter: src/split.rs, at the top.
Test of the method: every tick of 144 random runs of 60,000 ticks (6 prints, both items, both timings, shuffled update and
neighbor orders) is a step it allows; with 4% less supply than r it says "not shown". `exact.txt` has the results.

## Search: `sim2 adversary` (src/adversary.rs)

A beam search. It plays legs of 1 to 4000 ticks; in each an inlet brings as little as it may, floods, keeps up to n waiting, or
adds an item every n ticks. Each beam has other neighbor orders and likes lost work and, by weights of its own, much or little
of each item in each block. Its best states are followed for ever under every mix of late and flooding inlets, and at the end
the last legs are repeated for ever. A failure must repeat exactly or go on losing for 100,000 ticks. Then it starts again
from the state that lost most, up to 12 times ("one after the other"): losses that could go on would show there.
`search.txt` has the results. No failure found is no proof.

## Files

- `run.sh`: makes `exact.txt` and `search.txt`.
- `k2-cost126.case.txt`: the pattern that jams that print, for `game/run.sh`. Lines "P" name the ticks in which an inlet brings
  an item. `sim2 adversary --ticks N` writes such a case for any failure.
