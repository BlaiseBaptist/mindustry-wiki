FINISHED
# Review: what Msch.generate_all really promises (branch claude/bend-review, no fixes)

Setup: both sha256 sums matched. `$BEND model/Runs.bend --verdict` -> `ALL PROOFS CHECK` (38 s);
`$BEND review/Interface.bend --verdict` -> `ALL PROOFS CHECK`. The bend binary tried to reach
bend-lang.com (blocked here); verdicts still printed. The Mindustry source could NOT be fetched
(this sandbox blocks every GitHub repo but this one), so game claims below cite dumper/Sim.java or
the repo's own comments, not v160.9 file:line. Treat game-side claims as unverified.

Statements read: `law generate` (LAWS.bend:11, R/P/query templates, +r runtime, `same: P(r) ==
feasible(...)`, seed, caps; concludes Objective.is_minimal on bytes+copies) and `law generate_all`
(model/Msch.bend:1501: templates R, runs, keep, search; +r, +area, +cost, positive, `small:
area <= 128`, start; concludes Opt.result over files with `decode` -> Some l holding a block,
served and measured on O.built(l)). Runs.runs(q,l,n) = M.serves(Job{l, split(q, n-1), Nominal}, q, n).

## Findings, most severe first
1. HIGH - rivals are only prints with siliconTrial's interface, which no law states.
   Machine.bend:1019-1031 + boot (1068-1069): unless the built print has exactly one node, >=1
   smelter, and east-facing belts at the tight box's (left,bottom), (left,bottom+1) and
   (right,bottom), the machine is faulty at tick 0 and never delivers (faulted_makes_none).
   review/Interface.bend proves, for legal files (Msch.valid true): the 4x2 print mirrored
   (fed from the east), a two-node print, and `bare` (smelter+node, area 6, cost 63, which beats
   the 4x2's 8/66 if outside belts may feed it) all have trial false and are faulty for every
   request and copy count; `bare_never` shows it makes 0 silicon at every horizon. So "no file
   made of these blocks beats it" really means "no file with this port layout and one node".
   Multi-node single prints are never rivals, so large requests are forced into identical copies.
2. HIGH (scope) - `small: area <= 128` (Msch.bend:1514) is unsatisfiable for big requests.
   It bounds the seed's TOTAL area over all copies. Smelters are 2x2 and craft at most once per
   40 ticks (Nominal), so 128 tiles hold <= 32 smelters = 48 silicon/s; above that (in practice
   well below, since each copy also needs a node and 3 port belts) generate_all cannot be called.
3. MEDIUM - "serves" is the Nominal model, not the game. Runs.bend:12 fixes Nominal (MACHINE.md:
   crafts 1 in 2,796,200 too fast). A request of exactly 1.5k/s is met by k smelters in the model
   and missed in the game by that margin. Documented in MACHINE.md, absent from the laws.
4. MEDIUM - copies are fed independently with an exact 1/n split (Machine.bend:4224-4235,
   Service.bend:64-67); the belts that split one supply cost no area or items in the score
   (Objective: n*w*h). Same rule for answer and rivals, so the ranking is consistent, but an
   n-copy answer is cheaper on paper than as built.
5. MEDIUM - update order = file order (Sim.java places instantly). A pasted print's order is the
   order constructions finish (Overlap.bend:7-18 even says nodes are queued last), and MACHINE.md
   says order can decide run vs jam. MACHINE.md "differences" covers only power for hand building.
6. LOW - any fault excludes a rival: a print that leaks one coal to the exit, or has tiles outside
   its header (Place.valid in trial; Sim.java throws "invalid footprint", the game does not), never
   serves. Same-score in-header/no-leak equivalents usually exist, so the optimum is rarely hit.
7. LOW - wanted rate 0: delivers is trivial and the feed never exceeds the budget, so any legal
   file (e.g. one conveyor, area 1) is optimal. Not machine-checked; harmless for real requests.
8. LOW - documented decode exclusions: node configs that are absolute positions (Schematic.bend:18)
   and zlib streams Java accepts but Zlib rejects (cut after the last byte read, damaged unread
   tail, Zlib.bend:13-16). Their built layouts also come from accepted files, so no score is lost.
9. INFO - generate_all is generic in `runs`; only `idle` (Empty) instantiates it today. Its meaning
   for Mindustry rests on the future instantiation using Runs.runs and on `keep` being true.

## Examined and found sound
- LAWS diff vs origin/main: r moved from erased to runtime and P gained an R argument; `same` now
  pins P(r) only at the given r, which is all the conclusion uses. No hypothesis became trivial;
  seed must be a real deployment, caps are cost ceilings only. Not weakened.
- Objective.is_minimal / Opt.result: copies > 0, nonempty box, rival scored as count*w*h and
  count*items with its own count; tight box (Place.w/h), not header. n = 0 cannot enter (Runs'
  Nat.sub(n,1) only matters at n = 0, which is excluded). Zero denominators are unwritable (Rate).
- Service.serves: delivers needs the loop average >= wanted with no per-loop shortfall; a print
  that stalls makes a finite total and fails for wanted > 0; budgets are checked on all copies.
- Lift/Msch: undecodable files are never legal; junk measure irrelevant; rivals over 128 handled by
  area; overlapping files judged on O.built; tiles kept in file order.
- Footprint: 2x2 smelter anchored lower-left matches Sim.java (line ~170); toggle-by-origin linking
  and the 10-slot rule match Machine.bend:878-930 as described in MACHINE.md.

## Not examined
Machine.bend tick semantics vs the game; Zlib/Bytes decoder internals; others() block-name list
completeness; block costs vs v160.9 (Sim.java's checkSiliconBlock asserts node = 8, unverified by
me); whether the game accepts `encode`'s output; Layouts, Scores, Finite, Repeat, Cycle, Probe,
Ceiling, Delivery; Search.bend and the keep proof (in progress, taken as given).
