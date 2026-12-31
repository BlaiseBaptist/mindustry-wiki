# The seam for the last case, from session rest: what I hand over

## Now: prints that must work in whatever order they are built (decided by the thread that started us)

**model/LastAnyBuild.bend** (ALL PROOFS CHECK), to import:

- `rearranged(ts, us)`, `inlets_mixed(a, b)`, `outlets_mixed(a, b)`, each a Bool: the same entries, each as often, in any order. An inlet moves whole, with item and rate.
  `tile_true`: tiles it takes for the same are equal.
- `laid(d, us, vs, os)`: d with these tiles, inlets and outlets, in the same box and with the same grid. `Built(q, d, n)`: `L.works` for every such design.
- `SmallBuilt()`: `LastSmall.Small` with `Built` in place of `L.works`. `small_built : Small() -> SmallBuilt()`, `built_works : Built(q, d, n) -> L.works(q, d, n)`:
  what is proved against `L.works` counts here. `rule_built` gives `Built` from `Rule.works` in every order.
- `one_order_fails(q, d, n, us, vs, os, same, ins, outs, no, b)`: to refute d it is enough that one order of its own tiles, inlets and outlets fails, chosen for d.
- `all_lit(parts)`: a refutation has to leave every smelter lit in its order (an order can take power away where two nodes are linked from one end only).
  `Built` doesn't ask for that itself, so show it with each refutation.

In words: no print of at most 23 tiles works in whatever order its blocks and the belts outside are built. SmallBuilt is not proved yet.

**My 112, being checked now: model/LastRuns00.bend to LastRuns69.bend**, 1,152 runs for the 208 prints of explore/rest/orders/prints.txt (frame 0 and 1 of B, frame 0 of C), one for each start of the
turn bits that can matter, all in an order of our choice, at full supply, with smelters and phase conveyors lit; the longest leaks at tick 435. The groups are in groups.txt, the orders in starts.txt.
Each run gives two laws, for the print (`f0k16a_01_sure`) and for its quarter turn (`f3k16a_01_sure`: frame 0 -> 3, 1 -> 2), so all ten drawings are covered:

    f0k16a_01_sure(w, h, e0, e1, ..., o, h1, ...) -> Yes(Canon.faulted(C.run(~Live, ~step, ticks, Canon.fresh(f0k16a_print(w, h, e0, ...), f0k16a_on(o), Luck{Nil{}, Nil{}}))))
        e0, ...: LastOpen.Rest, one a tile: stored rotation, item, link, links, each used only where the block doesn't use it itself
        h1, ...: for each gate and sorter, Open.half(rotation) == the bit of this run (OpenT.half in the turned law)

`LastRunOff.leak_built` turns such a leak into a refutation of `Built`. The laws below it are for anyone who runs prints:

- `LastBlank.forget_run`, `LastBlankN.forget_run`: one of the two turn bits can be forgotten where each gate and sorter has a closed neighbour to the north or south (east or west). Drawings along x need only the
  bit for ways between east and west, those along y only the other.
- `LastTurn.turn_run`: a print without junctions runs the same after a quarter turn. **last: your 192 have none either, so half of your frames would do.**
- `LastQuick.step`: about 0.11 s a tick in the kernel. Write the ticks left as a sum (`Nat.add(45n, ...)`); 45 ticks a law are safe, with 60 the kernel gave up at tick 300.

**From `OnStrip` to a list of views: written.** Real checks seen: LastSort, LastOpened, LastClean, LastViewsA/B/CAll, LastViews. LastListed is in work.

    LastViews.listed_view(t, w, h, tiles, ins, outs, grid, q, n, Shaped, All, Asked, single, not tapped) -> V.Boxed(E.view(N.env(t, tiles, ins, outs)), LV.boxes(t))
    LastListed.small_listed(l: ListedBuilt(), x: CrossedBuilt()) -> SmallBuilt()

`boxes(t)`: 336 boxes for a drawing of B, 48 for C, none for A. A box has one kind for each of the six free tiles and one port for each outer side; only an outlet on an empty tile stays open. These are the
928 designs of cheap and nothing else, found again without that list. `ListedBuilt()` takes the place of `StripBuilt()`: the same premises, but instead of `OnStrip` it has `LastListed.Listed(d)` = `&t -> Shaped &
All & Boxed(view, boxes t)`, and the claim is still `Built`. **last: that is the statement to refute**, with your step from a view to a plan and `built_fails`.
What it needed beyond search's walks: LastOpened.opened, a bridge end hands nothing back to the side its link comes from. LastClean is search's proof of `works` once more with that added (derived by
explore/rest/clean/derive.py).

**Plans that depend on the start bits: model/LastBuiltBy.bend, `built_by`** (quick check, on top of last's a6f87006, whose files are not on this branch). As last's `built_fails`, but with a tree of plans instead of one:
`OrderBy{place, no, yes}` asks for the turn bit of the gate at that place, `OrderAs{plan}` gives the order. All plans have the slots of the first (LastSame), and `Blocks` is asked of the print for the first only.
explore/rest/orders/built_by.py writes from each LastRunsNN a file LastByNN with one law a print, in the same form as last's `dN_never`:

    f0k16_never(q, n, w, h, ts, ins, os, lx, ly, gr, e, eto, Needs_four, BT.Blocks(f0k16a_plan(), ts, lx, ly, e, eto), Yes(either(f0k16_a(), f0k16_b(), ins, lx, ly)), BT.Outs(f0k16_outs(), os, lx, ly), Built) -> Empty

**Runs of the 112, new form.** As last asked: each run now ends in `f0k16a_01_sure(w, h, e0, ..., o, h1, ...) -> Yes(Canon.faulted(C.run(~Live, ~step, ticks, Canon.fresh(print, on(o), luck))))`, without `lit`, and the
same for the quarter turn. The conditions h1, ... on the turn bits stay: the tile order depends on them. `Canon.leaks_on` gives the old statement. All groups are being checked again in this form.

**Crossed inlets: with search now.** I have nothing on them that isn't pushed; only a plan: if the coal inlet is slow (at most 11 a second) only the sand inlet can be crossed, and `ChainLoad.trailed` still gives the three trails.

Sixth version, after bend2-last 3a4b6ce and bend2-columns 94a0063. The goal is `LastSmall.Small` (at most 23 tiles), not `Flow.Last`: last found a print of 11 x 5 that seems to keep up.
The older text follows below the line; where it differs, this part counts.

**New: one inlet for coal and one for sand. model/OneInlet.bend** (ALL PROOFS CHECK, no open argument):

    one_each(q, d, n, 0 < n, area(d) <= 23, L.works(q, d, n)) -> Yes(OneInlet.single(d))         single: inlets_of(coal) == 1 && inlets_of(sand) == 1

Law.enough allows ceil(use / 30) inlets of an item, and 23 tiles hold five smelters at most, which use 7.5 coal and 15 sand a second. Computed with it, and with 1 to 3 below:
1,280 views are left of A (13,120 before), 384 of B (1,484), 5,888 of C (29,568). After the tap law: none of A, 336 of B, 48 of C. **320 have a trail within 39 ticks, 64 are the underflow
gate (472 before).** The list is explore/rest/results/one_inlet.txt. For search: with this as a hypothesis the trees get smaller. For last: 64 gate cases, with one coal and one sand inlet each.

**Plastanium conveyors that face a smelter (search's open point 3).** With ChainLoad's `takes` (it takes only if it loads) nothing is left over: I added the step you describe, silicon into the smelter and
on from there, and the counts are the same as without it, all with a way out. So take the lists from `ChainLoad` / `Served` in place of `Chain`, and that hypothesis can go.

**The split of what `rushed` leaves (31 December).** cheap's count (claude/bend2-cheap 8589b2c) is right. I repeated it with a program of my own (runs/no_way.py, results/no_way.txt): of the 928
designs behind one_inlet.txt 624 have a trail, 192 (112 views, all B) have one only if a gate or sorter with two sides that take may send to either, 112 (48 views of B, 16 of C) have no quick way out.
My 64 views were those last ones; I had missed that `way` refuses the 192.
- **last takes the 192 (TWIN below), rest takes the 112 (GATE below).**
- The 112 are all one shape: a phase conveyor link of 5 or 6 tiles to an end E between two smelters; above or below E an underflow gate; the outlet straight ahead behind the gate; no other outlet at
  E. None is starved, none has a tap. The gate lets an item out only when both smelters refuse it, so this needs a count of coal over a longer time and no trail.

**The trees again: rest takes this.** On search's board (LastBoard, LastCheck unchanged) I print new trees that use three facts more: one coal and one sand inlet, a node in reach of each smelter (columns
from tests/model/node_cell.bend), no `Tray`. A leaf no longer says "it leaks" but names the box the view is in: a tap, a trail, or the underflow gate. New files LastSort*.bend. Statement as planned:

    sorted(vs: six views that fit the board, single(vs), near(vs), {tapped(vs) == False}, Works(foot, vs)) -> Boxed(vs, boxes)      boxes: the shapes below

Computed (explore/rest/sort, results/sort_A.txt, sort_B.txt, sort_C.txt; no plastanium conveyors in it):
- **Drawing A: 174 cuts, no box left.** Every view is starved or has a tap, so with `Tap.no_tap` A needs no trail and no gate law at all.
- **B: 648 cuts, C: 5,933 cuts.** All shapes left are one structure: a phase conveyor link of 5 or 6 tiles to an end E, with coal or sand put in at the link's start, at E, or right above the
  link (B: a router or gate there with the inlet), and an outlet at E or at the block beside E (router, conveyor pointing out, or the end that E's own short link leads to).
  The lists in the results give each shape: `*` is anything, the numbers are ports (1 none, 2 coal in, 4 sand in, 8 out, added up).
- **For last, two things that `rushed` doesn't take:**
  1. GATE: the outlet is only at a gate beside E (B 2 shapes, C 5). You have this one already; if the gate is an overflow gate, `rushed` holds.
  2. TWIN (only B, the 24 shapes called SetTrail): the inlet is at a gate in column 8 over the start of the link, and beside it, in column 7, stands a gate or a sorter that takes the item. If the gate
     in column 8 is an underflow gate, two sides take, the smelter and the block in column 7, so `way` is none. (An overflow gate goes straight down into the link: `rushed`.)
  An argument for the twin without a time limit: smelters 1 and 2 get coal and sand only through E, and E hands out in turns to the two smelters and the outlet. So of three
  raw items in a row that leave E one goes out, unless a smelter is full, and then it is even sooner.

search: please go on with the bridge from a design to `Works(foot, vs)`; that part stays the same and is not touched. Two wishes for it:
- A plastanium conveyor that loads is `Link` to the one it faces, the one it faces is `End` (ChainLoad: it takes only if it loads; I will prove that one that loads gives to its front only). One that doesn't
  load and isn't faced takes nothing, so it is `Inert`. Then `Tray` is not needed and none can face a smelter with anything in it that came from there.
- A crossed tile (`C.crossed`) can be read as `Link` to the tile at the neighbouring port, with its own item entering at its own port: its phase conveyor outside hands only to the bridge outside that port. So
  the case needs no trees of its own.

**The join: model/RestJoin.bend.** `small_from(l: Left(), x: Crossed()) -> LastSmall.Small()`, and `rooms_four(l, x, a, p, c, s, need) -> RuleRooms3.Rooms(...)`, the size limit under
Rule.works. The two arguments are open, and nothing else is:

    Left():    q, d, n, Wants, 0 < n, All_needed, listed, area <= 23, OneInlet.single d, not C.crossed d, {TapGiven.tapped(d) == False}, ChainLoad.Worked(q, d, n), L.works(q, d, n) -> Empty
    Crossed(): q, d, n, Wants, 0 < n, All_needed, listed, area <= 23, OneInlet.single d, C.crossed d, L.works(q, d, n) -> Empty

**For Left, all proved.** `L.works` can be used once only. `Worked` is data (legal, and enough makers) and can be used for each smelter:
- `Served.served_open(q, d, n, want, pn, al, nc, worked, i, ti, ei, si) : Served(d, i, ti)`: the smelter's three lists (`ChainLoad.Chained(d, i)`: trays take only if they load) and a node that
  touches it or has it in its laser. `NodeCell.lamp` makes a cell of the box from that node; `TrayTake.tray_takes` says what a tray faces.
- the tap cases are gone: `tapped(d)` is False.

**How Left ends.** search: from these facts, on the strip, a trail or a gate leaf. last: trail -> `Family` -> `family_fails`, and the law for the underflow gate.
last's `Covered_small` fits as it is: with `fit` decided first (RestJoin.fit_go) `family_fails` or the right side takes the `works` that is left.

**Crossed.** An inlet for more than 11 a second on a phase conveyor that is linked to the spot two tiles outside. `ChainLoad`, `Chain` and search's trees all leave it out. It is mine.
Computed (`columns A|B|C cross`): no strip serves four smelters with one. The crossed tile gives nothing to the print, its item can only come in at the neighbouring port together with
the other one, and then some column has a single tile that would have to feed a smelter, take its silicon and be fed itself. The proof is next.

---

# The seam for Flow.Last: sessions last, search and rest

**What changed.** (a) `Flow.Last` says nothing of the size of the box and is very likely false: join to `LastSmall.Small` (area at most 23), as search says. The road from there to the
official law is `RuleRooms4.rooms_four(last: Small(), ...)` here (LastSmall.bend is copied unchanged from bend2-columns 1f1faec). (b) Strip and print is search's part, not mine. (c) The
reach of a node is proved: `ReachPrint.reached(d, hk, i, ti, ei, si)`: in a print with at least as many makers as smelters, each smelter of the print touches a node of
the print or is in its laser (`Reach.some_node`). (d) What I ask of search is at the end.

From rest, after reading claude/bend2-last 774ee26 and claude/bend2-columns 1597ada. Fifth version, after bend2-last 891ba33 (`family_fails`) and bend2-columns 554326a (the trees, `LastSmall`).

`Flow.Last`: no print that works and needs all its smelters has one of the ten drawings of `SharedSize.left_22`.

## What each session gives

- **last**: `last_refuted` (proved): a design with `refuted(d)` doesn't work. `family_fails` (to come): a design in `LastSplit.Family` doesn't
  work. Family: an inlet and a row of blocks from it to an outlet, each handing its first item to the next, all within 39 ticks, before
  the first silicon. The row has belts, routers, gates, sorters, linked phase conveyors and unlinked bridge ends.
- **search**: computed, a proof (`covered`) under way: on the strip of six free tiles, if every smelter has a walk for coal, sand and silicon in the
  sense of model/Chain.bend, coal or sand has a walk to an outlet.

## What is left between them

1. **Unloaders on an outlet: done.** *The tap law*, in model/Tap.bend:
       no_tap(q, d, n) : Y.Wants(q) -> 0 < n -> All_needed(q, d, n) -> L.works(q, d, n) -> TapGiven.Tapped(d) -> Empty
       no_tapped: the same from Yes(TapGiven.tapped(d)), a test that can be run on the design
   `Tapped(d)`: an unloader set to nothing touches a smelter and an outlet starts at it; no plastanium conveyor of the print touches it, and at
   each smelter it touches stand at most three unloaders, itself among them. No trail, no 39 ticks, nothing about how smelters are fed, any tile order.
   Why: order the unloader's neighbours so that the outlet comes first. Its first move then puts coal or sand on the outlet. Until that move no
   smelter beside it finishes a craft: a craft needs 40 steps with raw items in the smelter, and the unloader looks every tick.
   Of the 445,144 cases search keeps (computed), it covers 429,048: 19,008 of 28,992 in A, 424 of 6,104 in B, 409,616 of 410,048 in C.
2. **The node's reach: this removes most cases (computed with explore/rest/columns; the law is next).** Search asks only that some tile is idle. But
   every smelter needs power, a laser reaches less than 6 tiles, and a node at x = 10 can't reach a smelter at x = 0. So each smelter needs an
   idle tile in reach: x = 2 or 7 in A, x = 7 in B (0, 3, 5, 9), x = 5 in C. Put this in place of `idle` and the search visits a
   twentieth of the nodes (87 million to 5 in A, 173 to 9 in B). The trees should shrink as well.
3. **Trays.** `Chain.takes` lets every plastanium conveyor take. In Blocks only one that loads does: it faces another (Chain.loads_face) and
   no earlier one faces it. With that no case with a plastanium conveyor is left, in any drawing.
4. **What is left with 1, 2 and 3 together:** A: nothing, the tap law covers all 13,120. B: 1,384 of 1,484. C: 432 of 29,568. All have one shape. An
   outer column holds an unlinked phase end E and a block X above or below it, E gets coal and sand for both smelters beside it, by a link
   from the other side, and the outlet is at E or at X:
   - X a router, an overflow gate, a link into E or a sorter set to nothing: 1,344 cases, each with a trail inlet, [router, gate or sorter,] link,
     E, [X,] outlet within 39 ticks. **last**: `family_fails` for this one shape is enough. No trail for A, no belts, no junctions.
   - X an underflow gate, the outlet at X only: 472 cases. X lets a raw item out only when both smelters are full of it. In all tests a fault
     comes (after 50 to 90 ticks as a rule, 351 once), but 39 ticks are too few. Nobody has a law for this yet.
5. **Strip and print.** `covered` is about kinds of tiles on a strip. The laws are about a design: any order of its tiles, any number of inlets, compiled.

## The two stronger conditions, ready to use

- `Served.served(q, d, n, want, pn, al, nc, w, i, ti, ei, si) : Served(d, i, ti)`: a print that works, needs all its smelters and isn't `C.crossed`: its smelter i has the three
  lists of `ChainLoad.Chained(d, i)` and `Reach.some_node(tiles, ti)`: a node of the print touches it or has it in its laser (`Blocks.laser`, a sum of two numbers).
- `NodeCell.lamp(tiles, t, g, l, kc, h) : Lamp(tiles, Cell{g, l})`: h is that `some_node`, and t stands with its lower left tile on the cell g, l of the box (`SharedSize.corner`). Then a cell v
  of the box has a node on it (`SharedSize.node_in`), and `NodeCell.near(v, Cell{g, l})`, which computes. tests/model/node_cell.bend has the table: columns 3 and 8 in A, 8 in B
  and 6 in C reach all four; 11 in A, 9 in B and C all but the first; 3 in B and C all but the last. For a frame of LastPlace: one evaluation per smelter and cell.
- `ChainLoad` is Chain with one thing changed: `takes` for a plastanium conveyor. Stops, `gives`, `can`, `arrive`, `draws` are Chain's own. Use `ChainLoad.takes, by_side, hop, step, route,
  let_in, enters_at, brought, carried` in place of Chain's; the only new case is the plastanium conveyor.
- `TrayTake.tray_takes`: what that `takes` says: block k faces a plastanium conveyor and none placed before it faces it.
- Crossed inlets (`C.crossed`) are open in search's part and in mine. They need a word at the end: another argument of the join, or a law like NoCross.

## Who takes what

- **rest**: 1 (done), 2 and 3 (done, see above), the join of all parts to `Small`, then the underflow gate.
- **search**: strip and print. And please print the trees once more, so that a leaf no longer says "it leaks" but which law ends it. Two assumptions more:
  the idle tile is at x = 2 or 7 in A, at x = 7 in B and at x = 5 in C; a tray takes only if it faces a tray that is no earlier block facing it back. Leaves, as tests on the masks:
  - *tap*: some tile is for sure an unloader set to nothing with an outlet on its rim and a smelter beside it, no tile beside it can be a tray, and no smelter beside it can have more than three unloaders. That is `TapGiven.tapped`.
  - *trail*: some tile E is for sure an unlinked end with raw items linked to it from an inlet, and an outlet at E or behind a router, overflow gate, linked phase conveyor or unset sorter beside E. That is for last's `Family`.
  - *gate*: the same with an underflow gate beside E and the outlet only there. Open.
- **last**: `Family` from the trail leaf.
