FINISHED. Session shared: size limits when one block may be several ports (branch claude/bend-shared).

Answer: shared ports change nothing. 8 and 12 tiles are proved outright. 18, 24 and 28 are proved up to one named
flow fact (and, for 24, ten named drawings). No print that runs under 18, 24 or 28 tiles was found.

Verdicts seen, each exactly ALL PROOFS CHECK: model/SharedSize.bend (new, about 55 s), tests/model/sharedsize.bend (new),
explore/shared/idle.bend (new), model/PortFacts.bend and model/Runs.bend (not mine). Not run by me: Floor.bend, FloorSmall.bend.

Proved in Bend (model/SharedSize.bend, S; F = PortFacts, FT = FloorTight; no @unsafe, no hole, nothing assumed unless it is an argument)
- Part 1. A tile holds at most as many ports as it has sides that look out of the box, and that is at most two:
  tile_ports(+d, +q, +y: Yes(B.legal(d, q)), +u, +v) -> Yes(is_le(ports_on(d, u, v), open_sides(box_of(d), u, v)))
    & Yes(is_le(open_sides(box_of(d), u, v), 2n))
  A box one tile wide, where three would fit, is not legal: it holds no smelter. The law is per tile, so for one-tile
  blocks it is per block; a distributor has four tiles.
- Part 2 (below, every law also takes +q, +d, +n and w: L.works(q, d, n)):
  shared_one(.., +p: Yes(is_le(1n, F.powered(d))), w) -> Yes(is_le(8n, F.area(d)))
  shared_two(.., +p: Yes(is_le(2n, F.powered(d))), w) -> Yes(is_le(12n, F.area(d)))
- Part 4 without any flow fact: odd_three, odd_four, odd_five(.., +p: at least 3, 4, 5 powered, w, +m: Yes(B.has_nat(areas, F.area(d))),
  +z: Yes(is_le(F.area(d), 27n))) -> Empty, areas [15, 17], [19, 21, 23], [23, 25, 27].
- Part 4 with it (flow: Yes(is_eq(smelters_of(d), kn)) -> Yes(touches(d))):
  shared_three(.., +p: at least 3, w, flow) -> Yes(is_le(18n, F.area(d)))
  shared_four(.., +p: at least 4, w, flow, last: Yes(listed(left_22(), drawing_of(d))) -> Empty) -> Yes(is_le(24n, F.area(d)))
  shared_five(.., +p: at least 5, w, flow) -> Yes(is_le(28n, F.area(d)))
- How: the kernel scans every way to stand the smelters in every box of the open areas (seen_1 .. seen_5_more). scan_sound,
  met_area and legal_met prove that the scan covers every legal design. least and met_area are the general forms.

Assumed (named arguments, never proved)
- touches(d), decidable: for every node v, each smelter touches a tile of the box that is neither smelter nor v, and if it
  touches only one such tile, that one touches another or is coal inlet, sand inlet and outlet at once (which part 1 rules out).
  Why it should hold where all k smelters run: coal, sand and silicon must all pass through what the smelter touches.
  It is not a consequence of B.legal: it fails for idle_two below. It is true of the filed prints for k = 1 to 5 (kernel, in
  the tests) and of all 14,562 running 12-tile prints that the block search listed before its time limit (touch_runs.py;
  only 5 drawings, all let through by shared_search.py first, so this is weak evidence).
- last: none of the ten drawings of left_22 (4 smelters in 11x2 or 2x11, five and their mirrors across the diagonal) works.
  Computed only: shared_search.py drops four of them for power or routes; blocks/ tried all blocks on the rest,
  with the node only where shared_search.py leaves it.

Computed (explore/shared/, not proved)
- shared_search.py: all boxes, with bridges, unloaders and bridge ends as inlets, necessary conditions only (routes, power).
  Left: k = 3 none in 15 to 17 tiles, k = 5 none in 23 to 27, k = 4 only 2 footprints (422 ways), both 11x2 = 22 tiles:
  smelters at x = 0, 3, 5, 9 with the node at 7, 0, and x = 0, 3, 6, 9 with the node at 5, 0. It accepts 15 of 15 known prints.
- blocks/ (Rust, on sim2): every block, setting and port use on those two. About 1,600 pass the item flood; none runs.
  Each was run in 16 orders of the tiles at full supply, under Nominal: orders and starting counters are sampled, not exhausted.
  Control: the same program finds running prints at once on the 12-tile footprints for k = 2.
- lonely.py: touches alone drops all of k = 3 and 5 and leaves k = 4 at 22 tiles, which the kernel scan now confirms.

Must change elsewhere: Final.Size(Works, powered, limit) is false as stated
- explore/shared/idle.bend: idle_two is the filed 4x2 plus two smelters with power and no input. Proved: it is legal, has 3 powered
  smelters and 16 tiles. Only tested (sim2, idle-two.json): it runs at 1.5/s. So "3 powered smelters need 18 tiles" fails.
  The limit has to speak of the smelters the request needs; shared_three to _five do so through flow.

Handover's three false assumptions (unloaders take only from smelters; an inlet up to 11/s is never a bridge end; a faster one is
a phase conveyor end) and `routed` of FloorSmall: no result here ever rested on them, so none changed and none was rerun.
The search lets unloaders empty plastanium, lets any port block be an inlet at any rate, and lets linked phase conveyors be inlets.
Nothing here uses FloorSmall. touches allows for links and stays an argument until claude/bend-chain has a true routing law.

Notes: PortFacts.bend, Floor.bend, FloorSmall.bend and explore/fable-floor/ come unchanged from their branches. An earlier commit of
this branch held a compiled Python cache with a container path in it; it is removed from the tip, not from the history.
