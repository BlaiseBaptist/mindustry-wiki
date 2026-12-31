# The 112 designs without a quick way out: how large is a proof by running them?

All of this is computed, nothing here is proved. The programs belong in `src/bin/` of the crate `early` of
explore/last (branch claude/bend2-last b2560c9), built on explore/sim2 of t3/finish-bend-proof with its world.patch.
`cases.txt` holds the 112 designs.

- `order.rs`, results/one_order.txt: if the building order may be chosen, each of the 112 lets coal or sand out by tick
  424 at the latest (half of them by tick 235), with at most 18 blocks. That is under 8,000 visits of blocks.
- `anyo.rs`, results/all_orders.txt: the search over every building order (one order a run, no shortcut), for one luck
  and one pair of rates. Two gates: 1,700 to 87,000 visits. Drawing C: 1.8 million to over 6 million.
  results/all_orders_reduced.txt has the same with last's shortcut: C 133,000 to 206,000, a router over the link 1 million to
  over 4 million. Over is where the search was stopped, so nothing is known about those.
- `rate.rs`, results/long_runs.txt: silicon a second over 100 seconds in 72 choices of order and luck, for four pairs of rates.
  No design makes 4.6 or more in any. One pattern (underflow gate in column 7, router over the link, sand 11 and coal 5)
  has runs without any leak: it falls short by its rate there. With coal at 11 it leaks.
- `scan.rs`: the same designs with a new order every tick; used to find the best luck and rates.
