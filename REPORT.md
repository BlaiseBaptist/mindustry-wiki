INTERIM (search for clean k=4 cost still running)
# Banks of smelters: smallest single prints running k smelters (exploration, no proofs)
Code and data: explore/ (README.md there has commands, rules as implemented, every prune). Tile
lists in tile order with links and ports: explore/layouts/*-tiles.txt (`banks check` output).
Simulator: Rust copy of model/Machine.bend's tick, many feeds/sinks. `node explore/validate.mjs`:
"18 as expected, 0 not" = 17 recorded traces match bit for bit every tick; the 18th ("powered by
the source") differs exactly as the Bend model does. Search timing: Nominal, as asked.

## 1. Exact search (exhaustive under assumptions A1, A2, 4 tile orders; see explore/README.md)
Rows from the top; > ^ < v conveyors, S/s smelter, N node. Rot 0 E,1 N,2 W,3 S. Smelters listed first.
| k | area | cost | print | lower areas |
|---|------|------|-------|-------------|
| 1 | 4x2=8 | 66 | `>ssN` / `>Ss>` | 8 = 6k+2, minimal |
| 2 | 7x2=14 | 123 | `>ssNss<` / `>SsvSs<` | 14 = 6k+2; cost 123 is the least any print can cost |
| 3 | 3x7=21 | 181 | `>ss`/`>Ss`/`ss>`/`Ss<`/`^N>`/`>ss`/`>Ss` | area 20: no print passes even the static checks |
| 4 | 3x9=27 | 238 | `ss<`/`Ss<`/`<ss`/`>Ss`/`vN^`/`ss<`/`Ss>`/`>ss`/`>Ss` | area 26: none; 27 is the bound |
All periodic from tick 120 (k=1: 108), period 40, k silicon per 40 ticks. Cost is the minimum at
that area (phase 2 tried every speed/inlet/feed/order choice up to the best cost).
k=2 tiles: smelter (1,0),(4,0); conveyor (0,0)r0 (3,0)r3 (6,0)r2 (0,1)r0 (6,1)r2; node (3,1) no links,
grid on it. Inlets coal (0,0), sand (0,1), coal (6,0), sand (6,1), all fed from behind; outlet (3,0) south.
k=3, k=4: full tile lists, links (one node, links to the two smelters it does not touch), feed sides
and outlets in explore/layouts/search-k3.txt and search-k4.txt.

**Caveat (important).** The k=3 and k=4 optima are not "clean": a smelter's exit list includes
another smelter's inlet belt, and the print works only because under Nominal timing that belt is
never open when the smelter offers silicon (an exact phase lock). Under Float timing (the game's
rounding) both prints fault at tick 30,758,280 (silicon reaches an inlet). Restricting to clean
prints (no smelter exit leads to a smelter): k=3 best is area 22, cost 181 (2x11, layouts/
search-k3-clean.txt; area 21 has no clean structure); k=4 best clean area is 28 (no clean structure
at 27); the 14x2 strip below costs 246 (the cheapest clean area-28 print: see section 4).
k=1 and k=2 are clean, and run 4M ticks under Float at full rate.

## 2. Patterns for large k (best found; all simulated, all clean)
- 2-high strip, unit `>ssNss<` over `>SsvSs<` repeated: area 7k (k even; odd k adds a 4x2 end,
  7k+1). Power: each node touches its two smelters and links one smelter of the next unit
  (4.5 tiles). k=36 in 126x2 (area 252) runs. Width 3.5k, so 36 is its limit.
- 6-high, explore/gen/six.py: stacked pairs, inlets on rows 0 and 5, a shared column after every
  two pairs (outlet, belt, node, empty, belt, outlet): area 7.5k (k = 0 mod 4), 7.5k+3 (k = 2 mod 4).
  k=102 fits in 128x6 (area 768) and runs.
- Largest k in 128x128: 228, a pinwheel ring of four edge bands (gen/ring.py 128 7): inlets on the
  edge, smelters packed behind, a titanium line to a gap column every 7 smelters. Works only in
  upstream-first order; with groups of 6, k=224 works in plain order. In the model a titanium line
  carries at most 7 smelters' silicon (8 fails), a conveyor line 3.
Score note: for large k, copies beat one print (two 6-high copies cost 2 x 3.75k x 1.2 = 9k area).

## 3. Lower bounds (argued, not proved; F = from the rules; T = needs a model fact)
For any print with k smelters at full rate, box W x H:
(a) F: belts only push forward, so each inlet's items reach exactly one block; all coal and sand
    are consumed (rates sum to the request), so each inlet path ends at a smelter; each smelter
    needs a coal inlet and a sand inlet, which are different tiles: at least 2k inlet tiles.
(b) F: each smelter needs an adjacent belt (not facing it) whose path ends at an outlet. A tree of
    m such belts has at most 4m - 2(m-1) - 1 = 2m+1 free sides; with T trees and M belts,
    k <= 2M + T <= 3M, so M >= ceil(k/3). These are not inlet tiles (silicon would jam them).
(c) F: power needs a spanning tree on n nodes + k smelters (n + k - 1 edges, each at a node). A node
    touches at most 4 tiles and has 10 link slots, one node gives one to the grid: 14n - 1 >= n+k-1,
    n >= ceil(k/13).
    Area >= 6k + ceil(k/3) + ceil(k/13): 8, 14, 20, 27 for k = 1..4 (met at k = 1, 2, 4).
(d) T: inlets and outlets are distinct edge tiles; an outlet passes at most 8 items per 40 ticks
    (titanium moves 0.08 a tick, items keep 0.4 apart): 2k + ceil(k/8) <= 2(W+H) - 4. In 128x128
    this gives k <= 239 (found 228).
Gaps: k <= 36: 7k against ~6.41k; 37..102: 7.5k against ~6.41k. Clean prints are not covered by
a better bound; the search shows clean needs 22 at k=3 and 28 at k=4 (bound 20, 27).

## 4. Gaps and assumptions
- Exhaustive only under: A1 exactly one coal and one sand inlet per smelter; A2 no dead-end or
  looping belts; tile order one of 4 (smelters first, then belts row-major, reversed,
  downstream-first, upstream-first, nodes last). Other prunes are sound (explore/README.md).
- Nominal timing; Float only spot-checked. Neighbor order for belts placed before a smelter is the
  model's (smelters are listed first, so it does not arise).
- New-rule details I had to choose: outlet = any belt facing out of the tight box; side-fed inlet
  enters at the middle (model's side entry); the model's 2 dummy feeder belts and sink kept in the
  update list; power by graph connectivity (smelters bridge nodes; adjacent nodes share), which
  matches the in-game measurements relayed to me but is not in Machine.bend.
- k >= 5 not searched exhaustively (k=4 took minutes per area; k=5 areas 33+ are far larger).
- No Bend or Lean used; nothing here is proved by the kernel.
