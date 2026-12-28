FINISHED. Session strips: four smelters in 11x2 (branch claude/bend-strips). `last` is NOT proved in full.

No print runs there. The step from a test run to "never works" is proved for every design, request, number of copies and inlet rate.
28 designs are refuted in the kernel. The other candidates fail by computation only.
Base: snapshot a53d849 with claude/bend-rate f0ccb2f merged (for Final.units). New: model/Strips.bend, tests/model/strips.bend, explore/strips/.

## Proved in Bend (S = model/Strips; no @unsafe, hole or assumed lemma)
Coal or sand at an outlet is a fault, faults never end, and L.works allows us any neighbour order and any supply an inlet's block carries.
So one finite run that leaks refutes a design, also for shares below full speed.
    fault_ends(+x, +r, +n, +k, +want: 0 < num r, +e: Yes(faulted(run k x)), d: Service.delivers(.., r, x, n)) -> Empty
    offers_full(+d, +q, +e: Yes(B.legal(d, q))) -> Yes(L.offers(d, tops(L.inlets(d), B.tiles_of(d)), q))    every inlet may be full
    works_clean(+q, +d, +n, +want: H.Wanted(q), +rs, +ok: Yes(L.offers(d, rs, share)), +l, +k, +e: Yes(faulted(run k at rs, l)), w: L.works(q, d, n)) -> Empty
    leak_fails(+q, +d, +n, +want, +l: B.Luck, +k: Nat, +e: Yes(leaks(d, l, k)), w: L.works(q, d, n)) -> Empty
    starved_fails(+q, +d, +n, +four: Needs_four(q, n), +e: Yes(starved(d)), w) -> Empty       at most 3 of Handover's makers
    share_four(+q, +n, +want, +pos: 0 < n, +u: Yes(31 <= F.units(M.split(q, n - 1)))) -> Needs_four(q, n)
    last_by(+q, +d, +n, +want, +pos, +u, +t: Trial, +e: Yes(tried(d, t)), w) -> Empty          Trial{luck, ticks}, a Bool to compute
    cut_off, begun, onward, leaks_from: the same with runs cut into pieces the kernel can carry (8 ticks each)
Designs: explore/strips/designs/{leak_0..leak_22, dry_0..dry_4}.bend, one per leaking skeleton and five dry ones. NAME_fails(+q, +n, +a, +b, ..)
holds for all rates a, b of the two inlets. The leak_* ones serve no request for silicon at all, the dry_* ones none that needs four smelters.

## Computed, not proved (explore/strips/README.md)
The 42 skeletons of explore/shared give 1,528 designs, 13,936 with the starting bits of sorters and gates. At full supply:
- 12,392 leak within 459 ticks. For each, in all of 24 sampled tile orders, at least one of 8 neighbour orders leaks. One is enough.
- 1,544 never deliver silicon (24 tile orders, 8 neighbour orders, 6,000 ticks each). 1,532 have a plastanium conveyor with no partner,
  which accepts nothing; in 12 an unlinked end has links coming in from both sides and hands nothing to its smelters.
No candidate is left that runs. There is no short named list of hard cases: all are of these two kinds.

## Gaps in `last`
1. The kernel has not carried out the test for the other designs. At about 25 s each this would be some 90 hours on one core.
2. A design in Bend is one order of its tiles, and the tile order sets the update order. Each proof is for one order; the rest are sampled.
   A proof for all orders needs either a law that renumbering blocks changes nothing but the update order, or one that says an item
   does arrive. Handover and Chain only say where items may go.
3. That these skeletons are all there is rests on explore/shared (computed, and one node). Not proved in Bend.
4. Mirror images are left out of the search. No law in Bend carries a refutation to the mirrored or turned drawing.

## As Top.From(u, a)
| limit | how sure |
|---|---|
| From(31, 24) | not proved. Needs the flow fact of session shared and `last`. For 11x2, `last` is computed as above at full supply, for every share of 31 units or more |
| From(41, 28) | nothing new here. 13x2 is excluded by the scan in SharedSize, given the flow fact |
No limit is proved here outright, and no print was found that contradicts one.

The three false assumptions of port_search.py and `routed`: nothing here rests on them. The search is explore/shared's, which has them right.
Reproduced from others: only the skeletons. The leak runs, the marks and the proofs are new.

## Verdicts seen, each exactly ALL PROOFS CHECK
model/Strips.bend (41 s), tests/model/strips.bend (51 s), and all 28 files of explore/strips/designs (20 to 60 s each, `check.sh`).
Setup: both checksums matched; lean was unpacked with Python's zstandard, as zstd was missing. model/Runs.bend printed the same.
