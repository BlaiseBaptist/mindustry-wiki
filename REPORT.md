UNFINISHED (session handed over; one search was still running, see "Unfinished")
# Banks of smelters: smallest single prints running k smelters (exploration, no proofs)
Proved: nothing (no Bend or Lean used). Computed: everything below, with explore/ (README.md there:
commands, the rules as implemented, every prune). Tile lists with links/ports: explore/layouts/*-tiles.txt.
Simulator = Rust copy of model/Machine.bend's tick, many feeds/sinks. `node explore/validate.mjs` prints
"18 as expected, 0 not": 17 recorded traces match bit for bit on every tick, the 18th ("powered by the
source") differs exactly as the Bend model does. Search timing: Nominal.

## 1. Exact search (exhaustive under A1, A2 and 4 tile orders, see section 4)
Rows top first; > ^ < v conveyor, S/s smelter, N node. All periodic from tick <=120, period 40, k per 40 ticks.
| k | area | cost | print | why smaller fails |
|---|------|------|-------|---|
| 1 | 4x2=8 | 66 | `>ssN`/`>Ss>` | 8 = 6k+2 |
| 2 | 7x2=14 | 123 | `>ssNss<`/`>SsvSs<` | 14 = 6k+2; 123 = least any print can cost |
| 3 | 3x7=21 | 181 | `>ss`/`>Ss`/`ss>`/`Ss<`/`^N>`/`>ss`/`>Ss` | area 20: no structure passes static checks |
| 4 | 3x9=27 | 238 | `ss<`/`Ss<`/`<ss`/`>Ss`/`vN^`/`ss<`/`Ss>`/`>ss`/`>Ss` | area 26: none |
Cost = minimum at that area (every speed/inlet/feed/order choice up to it). k=2 tiles: smelters (1,0),(4,0);
conveyors (0,0)r0 (3,0)r3 (6,0)r2 (0,1)r0 (6,1)r2; node (3,1), no links, grid on it; inlets coal (0,0),
sand (0,1), coal (6,0), sand (6,1), fed from behind; outlet (3,0) south. k=3,4: layouts/k3-tiles.txt, k4-tiles.txt.
**Caveat.** The k=3 and k=4 optima work only by an exact phase lock: a smelter's exit list contains
another smelter's inlet belt, which under Nominal is never open when silicon is offered. Under Float
timing both fault at tick 30,758,280; k1, k2, the 4-smelter strip and the clean k=3 print run at full
rate past 33M Float ticks. "Clean" (no smelter exit leads to a smelter input, BANKS_CLEAN=1): k=3 best
area 22, cost 181 (2x11, layouts/k3-clean-tiles.txt; no clean structure at 21); k=4: no clean structure
at 27, the 14x2 strip gives 28 at cost 246; cheapest clean area-28 cost NOT settled (search unfinished).

## 2. Patterns for large k (best found, simulated, all clean)
- 2-high strip, unit `>ssNss<` over `>SsvSs<`: area 7k (k even), 7k+1 (odd: add `>ssN`/`>Ss>`, k=5 18x2
  checked). Each node touches 2 smelters and links one of the next unit (4.5 tiles). k <= 36 (126x2).
- 6-high (gen/six.py): stacked pairs, inlets on rows 0 and 5, a shared column every 2 pairs: area 7.5k
  (k = 0 mod 4), 7.5k+3 (k = 2 mod 4). k=102 fits 128x6 (area 768); k=20 ran 4M Float ticks.
- Largest k in 128x128 found: 228, pinwheel ring of edge bands (gen/ring.py 128 7; upstream-first order
  only); groups of 6 give 224 in plain order. Model fact: a titanium line carries at most 7 smelters (8
  fails), a conveyor 3. For large k, copies beat one print (score of 2 six-high copies ~ 9k).

## 3. Lower bound (argued on paper, not proved; box W x H, k smelters at full rate)
(a) Belts push only forward, so an inlet's items reach one block; all coal/sand is consumed (rates sum
    to the request), so each inlet path ends at a smelter: >= 2k inlet tiles (one item type each).
(b) Each smelter needs an adjacent belt (not facing it) reaching an outlet; a tree of m such belts has
    <= 2m+1 free sides, so with M silicon belts k <= 3M, M >= ceil(k/3); they are not inlet tiles.
(c) Power: spanning tree on n nodes + k smelters, every edge at a node; a node has 4 touches + 10 slots,
    one grid slot: 14n - 1 >= n + k - 1, so n >= ceil(k/13).
    Area >= 6k + ceil(k/3) + ceil(k/13) = 8, 14, 20, 27 for k=1..4 (met at k=1,2,4 under Nominal).
(d) Needs a model fact (outlet passes <= 8 items per 40 ticks): 2k + ceil(k/8) <= 2(W+H) - 4; in
    128x128 k <= 239 (found 228). Gaps: 7k and 7.5k patterns against ~6.41k. Clean prints: no better
    bound argued; search shows clean needs 22 (k=3) and 28 (k=4).

## 4. Assumptions and gaps
- Exhaustive only under A1 (exactly one coal and one sand inlet per smelter), A2 (no dead-end or
  looping belts), tile order one of 4 (smelters, then belts row-major / reversed / downstream-first /
  upstream-first, nodes last). Other prunes are sound or domination arguments (explore/README.md).
- Rule choices: outlet = any belt facing out of the tight box; side-fed inlets enter at the middle;
  the model's 2 dummy feeder belts and sink kept; power by graph connectivity (smelters bridge nodes,
  adjacent nodes share), matching relayed in-game measurements but not Machine.bend.
- Float only spot-checked (<= 33M ticks; a full drift cycle is ~112M).

## Unfinished / next
- `BANKS_CLEAN=1 banks search 4 27 29` was at area 28 (>1.5 CPU-hours) when stopped: cheapest clean
  k=4 print. Next: k=5 search (areas 33+, needs stronger pruning), a Float survey of all area-21 k=3
  prints (`banks survey 3 21 32000000`), and a better 2D pattern for 103..228 than the 128x128 ring.
