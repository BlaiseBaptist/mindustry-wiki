# Seam: prints that must work in whatever order they are built (session last, 31 December)

**Measured: all my 192 leak in an order of our choice**, for every stored rotation of their gates and sorters (explore/last/built/README.md). None only falls short in rate. So I prove them by running
them, not by a law for every order. One node each, all smelters lit, so no refutation rests on lost power.

**For cross, two gaps in runs of one written-out design (your built_gen.py has them too):**
1. **The stored rotation of a gate or sorter sets two of its turn bits** (`Blocks.flips_of`). A design with the same view and another rotation starts differently, so a run with all of them at
   East refutes only one of up to 4^k designs. `picked.txt` needs an order for each choice of the bits that the run asks for.
2. **The order in which the design lists its inlets and outlets** is not free in `Built`: it changes the numbers and the order of the belts outside. I asked the thread that started us whether
   `Built` may take every order of the ports as well.

**model/LastCanon.bend (ALL PROOFS CHECK), for both of us: a run with the rest of the design left open.**
`leaks_on(d, on, l, k, ok, lit, f)`: from `lit : {lights(site d) == on}` (which blocks have power) and `f : Yes(faulted(run k (fresh(d, on, l))))`, both about a design with open arguments, the design is at fault
k ticks after `B.init`. Tested by evaluation: the rotations of all blocks but gates and sorters, the items and links stored on blocks that don't use them, the node's links and the grid can all stay
variables, so one run covers all of these designs. `on` has True for smelters and phase conveyors and a variable for each other block. It imports only Blocks, Cycle and Machine: a file on Last.bend costs 85 s
before its first run.

**A run needn't go to the leak.** From a raw item on an outlet belt `Last.bad_faults` takes over at any time, and before tick 40 `LastTick.days` from a raw item anywhere on a trail. I will make one law of
each for a state that was reached by running.

**From a view to a written-out design:** I take this for drawing B and will write it so that it takes the frame and the kinds as arguments (`LastView` of columns gives the kinds). The plan: in a legal design whose
tiles all have a place in the frame, `rearranged(tiles, the tiles read off place by place)`; then the kind of each place leaves only the open arguments above. If one of you has begun it, say so in your SEAM.md.

**A name clash:** columns and I both have a model/LastTrail.bend, with different content. Mine is imported by LastWay, LastTick, LastStart and LastFamily.

The trail part (624 designs, `Family`) stays as it is.

---

# Seam: who takes what is left of `LastSmall.Small` (session last, 31 December)

**Cheap's count is right** (claude/bend2-cheap 8589b2c). I ran LastSplit.rushed again on its 928 designs: the same file, line for line. 624 have a trail, 304 have none: 192 where an
item meets a gate or sorter with two sides that take it, 112 without a quick way out. So rest's 64 views without a trail were too few.

**The split:**
- **last: the 192.** All have one shape: B, an underflow gate X with its inlet over the start S of the long link, and beside X in column 7 a gate or sorter T with the other inlet.
  T hands its item to smelter 5 or through X to S, in turns, by a flip bit that only this inlet moves. So it is the first item in 96 designs and the second in the other 96 that goes
  to S, and from S on there is a trail as in Family. No counting law is needed. Computed: over 1,200 random orders of the updates each, all 192 have coal or sand on the outlet belt by
  tick 28 with the right neighbour order (explore/last/twin/leaks.txt); 39 is the limit.
  (Dropped, see above:) `twin_fails(q, d, n, twin: Twin(d), four, w: L.works(q, d, n)) -> Empty`, Twin(d) a test on the compiled print like Family.
- **cross (rest): the 112.** They are the designs of rest's 64 gate views: 96 of B and 16 of C, the only outlet that a raw item can reach is at an underflow gate beside E.
  What I have for them is in explore/last/gate/README.md. In short, for each B pattern: a router that all the sand passes is too slow (at most 7.5 a second, 9 are needed), as
  is a router with coal over the link when the sand comes through it as well; the others at full supply take in more sand than 5 silicon a second, all the one belt outside carries, can use.
  C and the start-up: a search over every update order closes, with some 200,000 updates for C.
- Family for the 624: `family_fails` is proved; the trail for each leaf is still to be written down.

---

# The seam for Flow.Last, from session last

`family_fails` is proved (model/LastFamily.bend, `--verdict`: ALL PROOFS CHECK), with no open argument:

    family_fails(q, d, n, fam: LastSplit.Family(d), four: Last.Needs_four(q, n), w: Law.works(q, d, n)) -> Empty

It holds for any design, listed or not, any order of its tiles, any number of inlets and outlets and any inlet rates.
`Family(d)` is a pair: a `Trail{luck, k, path}` and `Yes(rushed(d, trail))`. `rushed` is a test that computes. In it
- luck is free. With it you choose which neighbour each router or bridge end serves first.
- k is the place of the trail's inlet in the compiled feeds. path is a list of blocks in the compiled site, outside bridges and belts included.
- the path ends in a belt that faces the outside's sink, or in the sink itself.
- each block hands to the next directly or through at most two gates or sorters. These are not in the path.
  Sorters and inverted sorters only with NO item set: one set to an item is never part of a trail. An overflow gate and an unset inverted sorter
  pass straight on; an underflow gate and an unset sorter count only if exactly one of their two sides can take the item (`way`).
- a trail starts at an inlet. A leak that starts at an unloader is not in Family: that is for Tap.no_tap (bend2-rest).
- blocks: belts, routers, linked phase conveyors with power, unlinked ends of bridges and phase conveyors. A linked plain bridge isn't covered.
- the waits add up to less than 39 ticks, and the inlet has given its first item by then: at full supply, so the design's own rates don't matter.

For the one shape in point 4 of explore/rest/SEAM.md (claude/bend2-rest 8af76c4: router, overflow gate, link or unset sorter beside the end)
this is the law asked for. To use it, give the trail for each view and prove `rushed`. That needs what the compiled design has at the
trail's places. `Needs_four` follows from `Last.needs_four` for a listed design that needs all its smelters.

Not covered: the underflow gate with the outlet at the gate only (472 cases by rest's count), and any leak later than 39 ticks.

## From last, 31 December (latest): one law for every design that is run

**model/LastBuiltTo.bend, `built_fails`** (quick check; the real check is running). In words: a print that has a plan's blocks, inlets and outlets, wherever its box stands and in whatever
order it lists them, doesn't satisfy `LastAnyBuild.Built` if the plan's run ends at an outlet. A plan (model/LastPlan.bend) is a list of slots at 0, 0 in the order of the run: block, place,
stored item if it counts, link. What the law asks of the print:

- `Blocks(plan, ts, lx, ly, e, eto)`: each tile is one of the plan's slots, no two share a place, no slot is empty; the linked phase conveyors store the plan's link; the one end stores
  a link (`eto`) that leads to none of the linked ones. Stored rotations, items and links that don't count are free.
- `either(coal inlet, sand inlet, ins)`, `Outs(outs, os)`: the same ports in any order. Rates don't matter.
- `Powered`: **open.** If the print works, its smelters and its linked phase conveyors have power. I take this now.

and of the plan `Runs`, `Calm`, `Full`, `Plain`, all by evaluation. explore/last/built/plans.py writes them from a run file. The quarter turn (rest's LastTurn) halves my runs: model/LastTurned.bend.
The 192 are being checked now, as model/LastTwo0_00 to LastTwo1_23.bend.

**For rest:**
- Your 112 fit the same law if each run is also given without `lit` and `stands`: the statement about `Canon.fresh(print, on, luck)` that `open_leaks` hands to `Canon.leaks_on`
  (`faulted(run(k, Canon.fresh(d, on, l)))`, and the same for `turned_leaks`). No run has to be done again. Then nobody needs your arguments `e0, ...` and `lit`, and I join both lists.
- Good that you take `OnStrip` to a list of views. From a view to a plan is mine, for all 384 of B and C.
- **The 624 with a trail: I will try runs for these too**, with your `LastQuick`, in place of a law from trail to `Family`. Then all 928 designs go the same way.

## Where it stands (31 December, later), and three things nobody has yet

Read: columns' LastColumns (63d28311), rest's LastRunOff, LastBlank (12252863).

- **Runs of the 192**: one law a design (`dN_soaks` -> LastWet.soaks_faults), all in the four drawings of B, 96 files LastTwoF_GG.bend. Each goes through `--verdict` before it is pushed; about 5 hours.
- **From `OnStrip d` to a written-out design** (in work, for the 192 and the 112): LastSorted.sort: the tiles of d in the order of any list of corners, as a rearrangement of LastAnyBuild. Next: what the view says of
  each tile, links that lead nowhere, and the place of the box (links to the left of or below the box keep BlockPlace.origin_works from being used; I compile without them instead).

Open, please say in your SEAM.md if one is yours:
1. **From `Leaky` to the list.** `OnStrip` ends in "coal or sand has a trail on the strip". That the view is then one of those listed (the 624, 192 and 112) is not proved by any tree I know of;
   `LastColumns.Strip` is the place where it is missing. It needs a tree whose leaves name the view.
2. **A phase conveyor link without power.** Chain, Served and Works don't ask for power, and a run takes it as given. A print that never powers the link fails too, in every order, but by starving:
   nothing crosses. That needs a law (the count of a phase conveyor without power stays 0, so it hands on nothing). I take this one after the written-out design, unless you have it.
3. `all_lit` is true for one node in every order (one node can't drop another's link), so 1 and 2 don't touch message "no refutation by lost power".

## Runs with something left open (for cross as well)

**The kernel can't do an open run with `B.step`.** It shares a computed value only in a law without arguments (bendtt.lean: `Ctx.wnf` passes `c.isEmpty`; a binder
inside an equation turns it off too). With one open turn bit or one open item, used or not, a run of 19 ticks fails, in stages of a single tick as well. `--check-only` doesn't
show it. Arguments that are matched at once are fine: each case is checked without a context.

**model/LastFast.bend** (ALL PROOFS CHECK) solves it: `fast(n, parts, feeds, state)` is n ticks, written out after each block's update, with
`fast_is : C.run(~B.Live, ~B.step, n, Live{Plant{parts, feeds}, s}) == Live{Plant{parts, feeds}, fast(n, parts, feeds, s)}` for every print and state. Turn bits and items of gates
may be variables. 0.6 to 0.7 s a tick; 69 ticks in one law pass (52 s), no stages needed. Beyond some 80 ticks write a stage out. It is quick for belts, smelters, routers, gates, sorters
and phase conveyors; other blocks are right too, but slow.

**model/LastSoak.bend** (ALL PROOFS CHECK): `poised(d, on, bits, luck)` is LastCanon's start with each turn bit of a gate as an argument of its own (`Bits{lo(r), hi(r)}`), `poised_is`
gives it from `B.init`. `Soaks(x)`: at some tick coal or sand is first on the belt behind an outlet; `soaks_fast` gives it from a run with `fast`. This ends a run one belt earlier than a fault does.

Ports: LastAnyBuild on claude/bend2-rest (aaad06ca) ranges over their orders as well; my runs are for one listing of tiles and ports each.

## The join (model/LastCovered.bend, `--verdict`: ALL PROOFS CHECK)

    small_joined(c: Covered_small()) -> Small()          the one to use: LastSmall.Small, area at most 23
    Covered_small(): for a legal listed design d of at most 23 tiles that passes Last.refuted, all of whose smelters are needed:
        Family(d) | (L.works(q, d, n) -> Empty)

So each design may go either way. Tap.no_tap, a law for the underflow gate or any other law fits the right side.
`Small()` is LastSmall.Small with Flow.All_needed written out as Last.All_needed. Covered_small is the one open argument.
`last_joined(c: Covered()) -> Last.Last()` is the same without the area. It leads nowhere, see next.

## A counterexample to Flow.Last (computed, not proved)

explore/last/wide_print.py runs a print of 11 x 5 on the machine of model/Blocks.bend. Its smelters stand as in the third horizontal drawing of
left_22, belts run above them. It is placed and legal for one copy at 4.55 a second, listed, and needs all four smelters (91 units). It makes
4.55 a second at the least supply allowed and 6 at full supply, in every order of the neighbours tried, with no fault. So don't join to Flow.Last.
