FINISHED. Session "placing", branch claude/bend-placing: what a pasted schematic builds, and moving a print.
Merged with t3/bend-laws-snapshot at 4020251; model/Law.bend, model/Blocks.bend and tests/model/law.bend are its versions,
unchanged. No change to them is needed.

Seen after the merge: `$BEND model/BlockPlace.bend --verdict` and `$BEND tests/model/blockplace.bend --verdict` both
print ALL PROOFS CHECK. No @unsafe, no holes, no assumed lemmas.

PROVED IN BEND (model/BlockPlace.bend; tiles, area, cost and boxes are read from the tiles, never from width/height)

Building. built(l: B.Layout) -> B.Layout
  built_apart(l): Yes(B.apart(tiles(built(l))))
  built_area(l): Yes(Nat.is_le(area(built(l)), area(l)))          built_cost(l): Yes(Nat.is_le(cost(built(l)), cost(l)))
  built_within(l, Yes(filled(tiles(l)))): Yes(within(B.bounds(tiles(built(l))), B.bounds(tiles(l))))
  built_filled(l, f): something is built                            built_linked(l): each link of built(l) hits a tile
  built_same(l, Yes(clean(l))): {built(l) == l}
  clean = no overlap, every link hits a tile of l, a block without a rotation is at East, no bridge gets auto-linked.
  drawn_area(ts, us, Drawn(ts, us)), drawn_cost: hold for ANY choice us of the file's tiles, with any rotations,
  settings and links, so they don't depend on built being exact.
Moving. move(d, dx, dy) adds to tiles, bridge targets, node links, inlets, outlets and grid; the tile order is kept.
  move_compile(dx, dy, d, t, l): {B.compile(Job{d, t, l}) == B.compile(Job{move(d, dx, dy), t, l})}; move_init: B.init too
  works_moved(dx, dy, q, d, n): L.works(q, d, n) -> L.works(q, move(d, dx, dy), n), and back
  built_works_moved: the same for L.works_built; moved, moved_back: the same for L.works_in(o, ..) at any order o
  move_area(dx, dy, d), move_cost(dx, dy, d): equal area and cost
Origin. to_origin(d) subtracts the lower left corner of the tiles' box.
  origin_area(d), origin_cost(d): equal to d's, for every design
  origin_works(q, d, n, Yes(all_linked(ts, ts)), L.works(q, d, n)): L.works(q, to_origin(d), n), with ts = B.tiles_of(d)
  origin_works_back(q, d, n, Yes(B.ports_ok(d, q)), linked, L.works(q, to_origin(d), n)): L.works(q, d, n)
  origin_corner(d, q, ports_ok, linked): the copy's box starts at (0, 0)
Any file. pasted(l, ins, os, gs) = B.Design{built(l), ins, os, gs}
  pasted_works(q, l, ins, os, gs, n, w): L.works for it gives L.works for to_origin of it, with no condition on l
  pasted_area, pasted_cost(l, ins, os, gs): that copy has at most the file's area and cost
There is no 128 limit and no centring anywhere in these laws, so long and off-centre files are included.

COMPUTED (tests, by {==}): 22 pairs of blocks at one position, 3 cases of position and coverage, node order, bridge and
node links, and clean = True for the 12 prints in tests/model/blocks.bend (k2_4x3 .. k8_8x6, p4x2, chain2, chain3).

READ FROM THE v160.9 SOURCE, NOT PROVED (built is a transcription; no run of the game was made)
- Order: only nodes have another schematicPriority, so they are queued last. A plan is skipped if it overlaps a queued
  one it can't replace at the same position. Replaced plans keep blocking during the paste.
- One group, transportation: conveyors, plastanium, junction, bridge, phase, sorters, gates, router, distributor, unloader.
  A distributor replaces a 1x1 block at its lower left tile, never the reverse. Only the four conveyors replace their own
  kind. The three plain conveyors don't replace plastanium. Smelter, node and driver replace nothing.
- Blocks without a rotation lose the one in the file: a sorter or gate always starts at East.
- A bridge with no link in the file gets linked to the next bridge of its kind built, if in line, in range and not
  adjacent. Files the game writes store "unlinked" as a link to nowhere, which prevents this.
- A link to a tile that was skipped stays if something else stands there, and is dropped if nothing does.

GAPS AND ASSUMPTIONS
- Clear ground, desktop controls, all blocks unlocked, resources in reach, built in queue order. On a phone a distributor
  doesn't replace a smaller block; only drawn_area and drawn_cost cover that.
- Not in built: a node that ends with no link links itself to things in range; the last bridge built before the paste may
  link to the paste's first one. drawn_area and drawn_cost still hold.
- A link to a tile outside the file is dropped, though a bridge of the surroundings could stand there.
- built(l) == l is false for "no overlap" alone; clean is what it takes. built(built(l)) == built(l) is false: a bridge
  whose dead link was dropped can be auto-linked by a second paste (tests: link_nowhere, pasted_again).
- origin_works needs all_linked. Not proved: that a dead link can be dropped from any B.Design without changing
  L.works. Judge a rival file l as pasted(l, ..), where the condition always holds.
- Absolute position: only the mass driver depends on it (rounded angles, from the source). B.placed refuses a linked
  one, so L.works never holds for it and these laws say nothing about it.
