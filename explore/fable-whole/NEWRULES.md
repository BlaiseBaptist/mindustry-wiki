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
- Copies (coordinator's ruling): each copy brings its own minimal inlets and any number of copies
  is allowed, penalised only by the score. With A(1) = 8, A(2) = 12, A(3) = 18: two smelters as
  two copies score 8*2*1.2 = 19.2 > 12, three as 3 copies 34.6 or as 12 + 8 (not one print) -
  one print wins at k = 2, 3. In general n copies of k cost A(k)*n*1.2^(n-1) against A(nk).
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

CORRECTION. An earlier version of this file argued on paper that 6x2 cannot hold two smelters
and that sorters never hand to each other. Both were wrong: the ban on instant-to-instant hand-on
applies only when the SOURCE is itself instant (Sorter.java line 125), and the 6x2 print of the
snapshot uses exactly that. Paper arguments about these blocks are not to be trusted; the claims
below come from exhaustive search on the shared simulator explore/sim2 instead.

## 4. Prints and exhaustive search (question 2, upper side)

`blocksearch` (blocksearch/, needs explore/sim2 from t3/bend-laws-snapshot) enumerates EVERY print
with exactly 4k+4 tiles: all smelter placements, the node on any free tile, and for the coal inlet,
sand inlet and outlet tile any 1x1 block: the four belts in four rotations, junction, router, both
gates, both sorters with each setting, bridges linked or not, a phase conveyor end as inlet, an
unloader as outlet. Each candidate runs under Float timing; survivors run 300 s at exact supply
and with coal, sand, both doubled, in placed, reversed and three shuffled neighbour orders.

| k | floor 4k+4 | search at the floor                              | best print that passes  |
|---|-----------|---------------------------------------------------|--------------------------|
| 1 | 8         | (old 4x2, old-block simulator)                    | 8  = floor: exact        |
| 2 | 12        | 6x2: 268 prints pass, 4x3: 1992 pass              | 12 = floor: exact        |
| 3 | 16        | 8x2: 2,108,960 candidates, 4x4: 1,208,960: none   | 18 (9x2), 17 is prime    |
| 4 | 20        | 10x2: 301,120, 5x4: 602,240: none                 | 24; 22 (11x2) not searched |
| 5+| 4k+4      | no placement lets every smelter touch an item tile | -                       |

So A(1) = 8, A(2) = 12, A(3) = 18 and A(4) is 22 or 24, as far as sim2 with five neighbour orders
is the game. Not covered by the search: distributor and mass driver (they do not fit in four free
tiles), neighbour orders beyond five, supplies other than 1x and 2x. Results: results/blocks-*.txt.

Prints (prints/new/*.json, run by `chain`: 600 s, 10 neighbour orders, 4 supplies, all "ok"):
- k = 3, 9x2 = 18: "AA^NBBuCC" / "AA25BBUCC": the 6x2 print, then a column with an unset unloader U
  (levels coal and sand from B into C) under an unloader set to silicon u, which hands silicon out
  to the north. An unloader must not touch a belt: my first 9x2 put a belt outlet above U and sim2
  showed coal and sand leaving through it. A looser variant, 10x2 = 20, also passes.
- k = 4, 12x2 = 24 passes in sim2 but its sand inlet is a sorter at 12 items/s, which rule P10
  forbids (above 11/s the inlet tile must be a phase conveyor). The snapshot's 6x4 = 24 is valid.
- k = 2: my 4x3 (armored conveyor + overflow gate) is among the 1992; the cheapest found costs 126
  (a plain conveyor as coal inlet) against 128, but that belt runs beside a smelter, so it is
  less safe (P8 showed such belts fail at some supplies).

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
- Exact values so far: k = 1, 2, 3 (section 4), by search rather than proof. The search space at
  4k+4 is a few million prints; one more free tile multiplies it by about 30 block states and 5
  roles, so 11x2 for k = 4 (six free tiles) is already about 10^10 candidates without better
  pruning. Beyond k = 4 only bounds, with a gap of 0.6k to 1.6k tiles.
- What is proved in Bend for one print: model/Four.bend, the 4x3. It proves where every item
  can go for every state, neighbour order and flip bit (no choice, no leak). It does not prove the
  speed: that needs the tick model of gate, armored conveyor and feed under Float timing.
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
6. A(1) = 8 and A(2) = 12: floor from 2, prints run by 3, 4, 5. Evidence: both prints pass in
   sim2 and (per the coordinator) in the game; model/Four.bend PROVES lemma 4 for the 4x3.
7. Sharper floors for k >= 3. Evidence: exhaustive search says no 16-tile print for k = 3 and no
   20-tile print for k = 4; no proof.
8. A family of prints for all k with a proof by induction on length (a repeating unit whose
   invariant is preserved). Evidence: none yet; this is the largest missing piece.
9. The answer function: for a request, the print of 6 or 8, compared against rivals by 1, 2, 7.
