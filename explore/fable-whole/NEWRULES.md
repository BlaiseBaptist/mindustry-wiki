# The whole problem under rules P9 to P12 (all Distribution blocks)

Status of every statement is marked: PROVED (Bend, kernel-checked), COUNTED (a sound counting
argument on paper, small enough to put into Bend), SOURCE (read in the v160.9 source, file named),
ARGUED (case analysis on paper, not exhaustive over all blocks), CANDIDATE (a print drawn here and
not simulated: this branch's simulator knows only smelter, conveyor, titanium conveyor and node).

Rules as applied: P9 block list; ports are tiles of the print on its edge (correction); P10 one
coal inlet per 20 smelters and one sand inlet per 10, each inlet one item type; P11 oversupply must
back up on its own path; P12 every neighbour order and every unloader counter start; P8 Float timing.

## 1. What the source says (SOURCE, v160.9, fetched with curl, not committed)

- Blocks.java: smelter 40 ticks, 1 coal + 2 sand -> 1 silicon, item capacity 10 (Block.java).
  Unloader speed 60/11 ticks an item. Bridge range 4, phase conveyor range 12 with power use,
  node laserRange 6 and maxNodes 10, plastanium stacks of 10, junction capacity 6, router capacity 1.
- BuildingComp.getPowerConnections: two touching blocks that only consume power do not join grids.
  So smelters do not pass power on; neither do phase conveyors. A node is still needed.
- Unloader.java: takes from any neighbour with `unloadable` and the item (a smelter's inputs too),
  gives to the least full neighbour that accepts; conveyors, bridges, sorters, gates, routers,
  junctions and unloaders are not unloadable.
- ItemBridge.java: a linked bridge only transports; only the unlinked end dumps (`doDump`), and
  the end dumps without power. A bridge accepts items only while it has a valid link.
- Sorter.java: the sort item goes straight through, everything else to the two sides, never
  straight; an item is accepted only if its target accepts. OverflowGate.java: front first, the
  sides only when the front refuses (underflow gate: sides first). Both are `instantTransfer` and
  never hand to another instant block.
- ArmoredConveyor.java: accepts from a conveyor, or from the block directly behind it; nothing else.
- Router.java: accepts anything when empty, hands to any neighbour that accepts.

## 2. Which k and copy counts can be best (question 1)

- PROVED (model/Whole.bend, `fewer_copies_win_f`): if every print with k running smelters covers
  at least f*k tiles, an answer whose total area is at most 1.2*f*K is not beaten by any answer
  with more copies. With f = 4 (a smelter is 2x2) the threshold is 4.8 tiles a smelter.
- ARGUED from P10: n copies of one print repeat that print's inlets n times. "Each item gets
  ceil(rate/30) inlets, all but one full" then allows n >= 2 only when every inlet of the print
  is full, that is k a multiple of 20. So for a request of K smelters the answer is ONE print with
  K smelters, or copies of a print with 20, 40, ... smelters. This needs the rule-giver's
  confirmation: the calculator's tiled exports share inlets between copies, which is not "copies
  of a print" any more.
- COUNTED: a 128x128 box holds at most 3705 smelters by the floor of section 3, so requests above
  that need copies in any case.
- What must be known about A(k): its exact value for every k that a request can ask for; with
  copies restricted as above there is no averaging over k, so every single k matters.

## 3. The floor (question 2, lower side)

COUNTED. Tiles of a print in which k smelters run:

    4k + ceil((k+1)/14) + p + max(0, ceil((k - 2p)/4)),
    p = ceil(k/20) + ceil(k/10) + max(1, ceil(k/20))

4k smelters; nodes (a node powers at most 4 by touch and 10 by link, one link is the grid's);
p port tiles (coal inlets, sand inlets, outlets at 30 items/s at most each). Nothing outside feeds
or drains a smelter, so every smelter touches a tile that moves items. A port tile is on the edge
and touches at most 2 smelters (a third would overlap the first two); any other such tile touches
at most 4. The box must also hold k smelters: floor(W/2)*floor(H/2) >= k.
`newfloor` prints the table (results/newfloor.txt): k = 1..10 gives 8, 12, 16, 20, 24, 28, 34,
38, 42, 46; k = 20 gives 90; about 4.42k for large k.
Branch claude/bend-fable-floor proves the node and helper counting in Bend (`floor_shared`); the
port term and the "edge tile touches 2" step are on paper here.

ARGUED, stronger for k = 3: with 16 tiles the four non-smelter tiles are exactly coal inlet, sand
inlet, outlet, node. The outlet touches at most 2 smelters, so the third smelter's silicon would
have to pass through an inlet block. Every way I tried leaks coal out or jams. So A(3) >= 18
(17 is prime). Not exhaustive over all blocks.

## 4. Prints (question 2, upper side)

k = 1: 4x2 = 8, the old print (smelter, coal belt, sand belt, outlet belt, node). It meets the
floor, has one coal and one sand inlet, and this branch's simulator runs it for ever under Float
timing with oversupply. A(1) = 8: COUNTED floor + simulated print. This is the only exact value.

k = 2: CANDIDATE 4x3 = 12, equal to the floor (rows from the top):

    A G 2 2      A  armored conveyor pointing east: sand inlet, pushed from the west
    1 1 2 2      G  overflow gate: coal inlet, pushed from the north
    1 1 O N      O  conveyor pointing south: outlet;  N  node (touches smelter 2, links smelter 1)

Coal enters G from the north: front is smelter 1, when it is full the sides, where A refuses
(G is in front of it) and smelter 2 accepts. Sand enters G from A: front is smelter 2, when full
the sides, where only smelter 1 accepts. The gate holds nothing, so spare coal waits outside and
spare sand waits on A (P11). Silicon: A refuses a smelter at its side, G has no accepting target
for silicon from either smelter, O takes it from both. No block ever has two accepting targets,
and there is no unloader, so neighbour order and counters cannot matter (P12). All from the
source rules of section 1; not simulated, not run in the game.

k = 3: CANDIDATE 9x2 = 18: columns [outlet, node] S [coal sorter, sand sorter] S [unset unloader,
outlet] S. The sorters (sort item silicon) split each inlet between the two smelters beside them;
the unloader levels the third. The unloader makes P12 a real question here.

k >= 4: no print I trust. On paper a 2-high chain costs about 6k tiles, a pinwheel of smelters
around single service tiles about 5k, against a floor of about 4.42k.

## 5. What limits the area (question 2)

1. Three flows per smelter through neighbours: coal, sand in, silicon out. A tile that takes
   silicon and leads back into an input path jams (trace: a smelter hands silicon back into the
   router that feeds it). This is why the k = 2 print needs the armored conveyor.
2. Few inlets (P10): 30 items/s must fan out from one tile. Unloader 11/s, bridge and titanium
   belt about 11/s, phase conveyor 30/s but only its end dumps, sorter and gate split in the tick.
3. Outlets: an edge tile touches 2 smelters, so about k/2 outlet tiles or inner silicon lines.
4. Power: one node per 14 smelters at best; node tiles compete with service tiles for the same
   gaps (the 6-tile-a-smelter chain has no free tile for a node).
5. P11 and P12 forbid the cheap mixers: one router or one mixed belt for coal and sand deadlocks
   when either item is oversupplied (ARGUED: the router holds the spare item while the other
   starves), and anything that picks among neighbours depends on their order.

## 6. Can an exact optimum be proved for every request (question 3)

Not with what exists now. Honest account:
- Floors: pure counting is cheap to prove but stops at about 4.42k. Better floors need, for each
  of the 16 blocks, a lemma "this block hands item X only to ...", then a cut argument. That is a
  finite list of lemmas about the tick model of each block; it does not exist yet.
- Exhaustive search: a 4x4 box with 4 free tiles already has about 60 block states a tile (kind,
  rotation, sort item, link), times ports, times smelter positions. Static pruning as in the old
  SAT model is much weaker, because any neighbour can hand on anything. And each survivor must be
  shown to run for every neighbour order and counter start (P12) and every oversupply (P11): a
  model-checking problem with nondeterminism, not one simulation. Feasible for boxes up to about
  20 tiles, not for k >= 5.
- So exact values are within reach for k = 1 (done), k = 2 (if the candidate is confirmed: the
  floor is counting, the print has no choices, so "runs for ever" is an invariant proof over a
  deterministic machine), perhaps k = 3. Beyond that only bounds, with a gap of 0.6k to 1.6k tiles.
- The goal itself is not reachable at all sizes by search: P11 quantifies over a continuum of
  supply rates and P12 over all orders. Both must be discharged by proof (monotonicity in the
  supply; a "no choice" invariant), never by enumeration.

## 7. Lemmas that would finish it, in order (question 4)

1. Score arithmetic. PROVED: `fewer_copies_win_f`. Still missing: the P10 copy rule as a law.
2. Counting floor of section 3 in Bend. Evidence: COUNTED; branch claude/bend-fable-floor has
   most of it PROVED.
3. Block lemmas, one per block, from the tick model: who a block accepts from and hands to.
   Evidence: SOURCE reading above; 46 real-game traces exist (tests/fixtures/traces/blocks.json on
   t3/bend-laws-snapshot), not replayed by this branch.
4. "No choice" lemma: a print in which no block ever has two accepting targets behaves the same
   for every neighbour order (P12). Evidence: none beyond reading the code; needed for k = 2.
5. Monotone supply lemma: if a print runs at exact supply and spare items only ever wait at an
   inlet, it runs at every higher supply (P11). Evidence: old-block simulations at 1.25x to 8x.
6. A(1) = 8 and A(2) = 12: floor from 2, prints run by 3, 4, 5. Evidence: k = 1 simulated;
   k = 2 CANDIDATE.
7. Sharper floors for k >= 3 from 3 by cut arguments (silicon must reach an outlet without
   entering an input path; an edge tile serves 2 smelters). Evidence: ARGUED for k = 3 only.
8. A family of prints for all k with a proof by induction on length (a repeating unit whose
   invariant is preserved). Evidence: none yet; this is the largest missing piece.
9. The answer function: for a request, the print of 6 or 8, compared against rivals by 1, 2, 7.
