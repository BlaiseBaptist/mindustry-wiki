UNFINISHED (session handed over) — branch claude/bend-pattern; all code in explore/pattern (Rust)

## What exists
`cd explore/pattern && cargo run --release -- <cmd>`. Commands (src/main.rs):
validate [fixture] | slabs | column a b | band3 a b | band6 a b | edgeband len g | frame W H g |
table kmax | long ticks | patterns | anneal k w h iters restarts seed | scan k amin amax iters restarts |
periodic maxdensity*100 iters restarts.
Main public functions: sim::Machine::step(&self,&mut State)->Report; layout::Layout::{parse, check,
auto_inlets, auto_power, power, compile(Timing,shuffle)}; layout::verify(&Layout,Timing,shuffle,max)->Verdict;
families::{column(k), slabs(r,odd), band3(k), band6(k), edgeband(len,g), frame(w,h,g), trim(l,k)};
anneal::{search, search_periodic}.

## Simulator: checked against the game traces (computed, not proved)
sim.rs transcribes `step` of model/Machine.bend with real f32 and many inlets/sinks. `validate`:
17/18 traces in tests/fixtures/traces/silicon.json match every tick bit for bit (FNV of core lines);
the 18th, "powered by the source", differs as model/MACHINE.md documents and delivers nothing.

## Port rules as implemented (layout.rs)
Inlets/outlets on the box edge (P2); an inlet is fed from behind if its back faces out, else from the
side; rates 1 coal/40 and 1 sand/20 ticks per smelter split over its inlets (P3). Static check: no belt
leading nowhere; every belt a smelter can push silicon into must lead to an outlet (else "contaminated");
each smelter has a coal and a sand inlet and a silicon path. Power (P5) is a graph: node-node links
listed on both sides, node-smelter links, touching node-node and node-smelter; range 6 to the target's
edge; 10 links incl. the grid's. ASSUMPTION: a smelter bridges two nodes (measured fact 4); the column
family relies on it via touch (nodes 7 rows apart cannot link). Timing Nominal (P7).
"Runs" = whole state repeats (Brent) with exactly k silicon, k coal, 2k sand per 40 ticks and no fault:
since the model is deterministic this is exact for the model, for that tile order. Checked for 2-4 orders.

## Results (computed; results/table.txt has every k = 1..226 with box, cost, cycle period)
- column (2 wide, period 7 rows = `^^`, S, `<N`, S, `vv`, inner inlets side-fed): area 7k even, 7k+1 odd,
  k <= 36 (height 7k/2 <= 128). slabs (7 wide, central titanium collector): 7k for even k <= 12.
- k=7: annealing found 4x12 = 48 (results/k7-area48.txt), beating the column's 50. NOT yet in table.txt.
- Best areas k=1..20: 8,14,22,28,36,42,48*,56,64,70,78,84,92,98,106,112,120,126,134,140 (*k=7 above).
- k=1 (8) and k=2 (14) meet the floor 6k+ceil(k/3)+ceil(k/14) (claude/bend-floor) -> optimal given that
  floor. Others are best found only.
- Large k: band6 (height 6, period 5 columns: 4 smelters back to back, column with outlets top and
  bottom and a node) area 6*(5*floor(k/4)+{0,3,3,5}[k%4]) ~ 7.5k, up to k=102 (128x6). band3 ~7.5k+1.5.
  For 37<=k<=102 the best found is min(band3, band6) (see table).
- 103..226: frames of edge bands (inlets+outlets on one edge, titanium collector behind, 6 smelters per
  outlet; 7 per outlet jams). 128x128 holds 226. Bound: k <= 239 (2k inlets + ceil(k/8) outlets <= 508
  perimeter tiles; a titanium outlet passes at most 1 item / 5 ticks). Here 2-3 copies of band6 score
  far better than one frame (copies penalty 1.2^(c-1) is small next to frame areas of 11-72 per smelter).
- Long plain runs (results/long.txt): 1M ticks, 6 tile orders, column 35/36, slabs 12, band6 102,
  band3 51, frame 226: constant start-up lag, exactly k*1000 silicon in the last 40,000 ticks, no fault.

## Searches that found nothing (heuristic, NOT proofs; results/scan.txt, results/periodic.txt)
Annealing over every box shape: k=3 areas 20,21; k=4 26,27; k=5 32-34; k=6 38-41; k=7 44-47.
Periodic strips (cell h x p repeated 3 times) with density 7.0-7.43, h 3-6: none (12 cells).

## Gaps
- Nothing here is a Bend proof; all results are simulations of the Rust transcription.
- Tile orders tested: smelters first then belts, plus 1-5 shuffles; not all orders. Float timing not run.
- Node pruning/cost minimisation not done (costs in the table are not minimal; area is the target).
- k=37..102 strips may not be optimal; frames for 103..226 are crude.

## What I was about to try next
1. Generalise the k=7 4x12 find: a 4-wide column (inner smelters fed from both side edges) may give
   < 7k for odd k and maybe a denser long strip; add it as a family and re-run the table.
2. Anneal k=5 area 35, k=9 area 63, k=8..20 below the table values; periodic cells of width 4 vertical.
3. Fill frame corners (k 226 -> up to ~233).
