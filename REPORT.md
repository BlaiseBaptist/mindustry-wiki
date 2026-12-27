FINISHED
# Review: what Msch.generate_all really promises (branch claude/bend-review, no fixes)

Setup: both sha256 sums matched. `$BEND model/Runs.bend --verdict` and `$BEND review/Interface.bend
--verdict` both printed `ALL PROOFS CHECK`. Mindustry's source could not be fetched (sandbox blocks
other GitHub repos), so game claims cite dumper/Sim.java or repo comments, not v160.9 file:line.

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
   (fed from the east), a two-node print, and `bare` (smelter+node, area 6, cost 63, beats the
   4x2's 8/66 if outside belts may feed it) have trial false, are faulty for every request and
   copy count, and (`bare_never`) make 0 silicon. "No file of these blocks beats it" really means
   "no file with this port layout and one node"; big requests are forced into identical copies.
2. HIGH (scope) - `small: area <= 128` (Msch.bend:1514) is unsatisfiable for big requests.
   It bounds the seed's TOTAL area over all copies. Smelters are 2x2 and craft at most once per
   40 ticks (Nominal), so 128 tiles hold <= 32 smelters = 48 silicon/s; above that (in practice
   well below, since each copy also needs a node and 3 port belts) generate_all cannot be called.
3. MEDIUM - "serves" is the Nominal model, not the game. Runs.bend:12 fixes Nominal (MACHINE.md:
   crafts 1 in 2,796,200 too fast). A request of exactly 1.5k/s is met by k smelters in the model
   and missed in the game by that margin. Documented in MACHINE.md, absent from the laws.
4. MEDIUM - copies get an exact 1/n split of supply (Machine.bend:4224-4235, Service.bend:64-67);
   the belts doing that split cost nothing in the score (n*w*h). Consistent for all sides, but an
   n-copy answer is cheaper on paper than as built.
5. MEDIUM - update order = file order (Sim.java places instantly). A pasted print's order is the
   order constructions finish (Overlap.bend:7-18 even says nodes are queued last), and MACHINE.md
   says order can decide run vs jam. MACHINE.md "differences" covers only power for hand building.
6. LOW - a rival that leaks one coal to the exit, or has tiles outside its header (Sim.java
   throws, the game does not), never serves. Same-score equivalents usually exist.
7. LOW - wanted rate 0: delivers is trivial and the feed never exceeds the budget, so any legal
   file (e.g. one conveyor, area 1) is optimal. Not machine-checked; harmless for real requests.
8. LOW - documented decode exclusions (absolute-position node configs, Schematic.bend:18; zlib
   streams cut or damaged after the last byte read, Zlib.bend:13-16). Accepted files build the
   same layouts, so no score is lost.
9. INFO - generate_all is generic in `runs`; only `idle` instantiates it. Its Mindustry meaning
   rests on a future instantiation with Runs.runs and on `keep` holding.

## Examined and found sound
- LAWS diff vs origin/main: r moved from erased to runtime and P gained an R argument; `same` now
  pins P(r) only at the given r, which is all the conclusion uses. No hypothesis became trivial;
  seed must be a real deployment, caps are cost ceilings only. Not weakened.
- Objective.is_minimal / Opt.result: copies > 0, nonempty box, rival scored as count*w*h and
  count*items with its own count; tight box (Place.w/h), not header. n = 0 cannot enter (Runs'
  Nat.sub(n,1) only matters at n = 0, which is excluded). Zero denominators are unwritable (Rate).
- Service.serves: loop average must meet wanted; a stalled print fails for wanted > 0; budgets
  are checked over all copies.
- Lift/Msch: undecodable files never legal; rivals over 128 lose on area; overlaps judged as built.
- Footprint (2x2 lower-left, as Sim.java), toggle-by-origin links, 10 slots (Machine.bend:878-930).

## Not examined
Machine tick semantics vs game; Zlib/Bytes internals; others() name list; block costs vs v160.9
(node = 8 per Sim.java, unverified); game acceptance of `encode` output; Layouts, Scores, Finite,
Repeat, Cycle, Probe, Ceiling, Delivery; Search.bend and the keep proof (taken as given).
