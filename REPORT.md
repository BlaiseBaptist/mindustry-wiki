UNFINISHED (handed over; branch claude/bend-sat, files only in explore/sat/ and this report)

# SAT search for minimum-area silicon prints under port rules P1-P7
Setup: Bend 2.0.41, Lean 4.34.0, sha256 as given. `$BEND model/Runs.bend --verdict` printed ALL PROOFS CHECK.
Tools: CaDiCaL 1.7.3 (Ubuntu cadical 1.7.4-1; pysat's cadical153 for enumeration), drat-trim git 2e3b2dc0,
python-sat 1.9.dev27 (OR-tools 9.15.6755 installed, not used). No Bend code was written; nothing here is kernel-checked.

## Public entry points (Python, explore/sat/; README.md there gives the argument for each clause)
- `encode.Enc(w, h, k, depth=None, safe=False)`: CNF of static NECESSARY conditions for k running smelters in a tight w x h box.
- `proofs.py K LIMIT [--keep DIR]`: CaDiCaL DRAT proof + drat-trim check for every box of area < LIMIT.
- `search.py K [--start-area --max-area --cap --max-tries --max-assign --max-splits --safe --tag]`: refute or enumerate, then simulate.
- `sim.Machine(tiles, inlets, links=None, timing='nominal'|'float'|'drift')`: tick model transcribed from Machine.bend.
- `replay.py K [--tag]`: tile orders, Float, drift stress test, one-grid power plan. `adhoc.py`, `lowerbound.py`, `check_trace.py`.

## Proved by SAT (DRAT proofs, all VERIFIED by drat-trim; proofs/k*.tsv, files for k<=4 in proofs/files)
Every w x h box (w<=h; the rules are symmetric) with area below the bound is UNSAT for the static encoding:
k: 1  2  3  4  5  6  7  8  9  10
bound: 8 14 21 27 35 42 48 54 62 68   (k=1 checked by solving only, not by proofs.py)
These are lower bounds on area for ANY print, IF the encoding's clauses are necessary (argued on paper in README.md,
not proved against the tick model). Consistent with claude/bend-floor's 6k+ceil(k/3)+ceil(k/14); stronger from k=3 on.
Main assumptions: the relaxed power rule (any node within range or touching), inlets have positive rate, every belt
pointing out of the box is an outlet.

## Computed by simulation (my sim.py, Nominal timing, run to the first repeated state)
sim.py equals the kernel-checked Float states of the 4x2 print at ticks 8..137 (check_trace.py) and its Nominal cycle (108/40).
Best area with a working print (rows top first):
- k=2: 14 = bound. `vv / ss / Ss / <N / ss / Ss / ^^` (same as the 7x2 the other agents ran in the real game). All 12
  static 2x7 solutions listed in results/k2.json; 1 works up to symmetry within 200 tries.
- k=3: 21 = bound (other agents: 22). 258 static 3x7 solutions, 20 work, e.g. `vss / >Ss / ss> / Ss< / ^Nv / <ss / >Ss`,
  all plain conveyors. 18 of 20 pass every tile order tried, drift test, Float rate, one-grid power plan.
- k=4: 27 = bound (other agents: 28). 70 static 3x9 solutions; 200 tries each found none, a deep pass (5000 tries) found
  5 working of the 9 it reached (results/logs/k4_a27deep.log). Witness results/k4_27_witness1.json:
  `ss< / Ss< / <ss / vSs / vN^ / ss^ / Ss> / >ss / >Ss`, plain conveyors, 10/10 orders, drift ok, power plan ok.
  2x14 (two stacked 7x2) also works at 28.
- k=5: 36 (bound 35). 5x7 has 1598 static solutions; 0 of the ~320 tried work (30-40 tries each); run unfinished.
- k=6: 42 = bound (e.g. `vvvvvv / ssssss / SsSsSs / <<<<<N / ssssss / SsSsSs / ^^^^^^`).  k=7: 48 = bound (4x12).
- k=8: 56 (bound 54; 0 of 258 tried at 2x27 work).  k=9: 64 (bound 62).  k=10: 70 (bound 68).
k>=5 witnesses come from --safe search with caps, so they are "best found". For k>=5, the replays (orders, Float,
drift) passed, but the one-grid power check was not run on them.

## Important caveats
- The 3x7 and 3x9 winners are NOT silicon-safe: feed belts beside other smelters could take silicon. They stay clean
  because input-limited smelters craft in phase with the feeds, so those belts are never open (minitem < 0.7) when silicon
  is offered. With --safe these boxes have no solutions. They passed a drift test (one craft in 50 takes 41 ticks), but
  this is the model only. They need a real-game check before anyone relies on 21 or 27.
- Excluding a box by simulation means failing a finite family (inlet choices, sides, integer rate splits in 1/40 units,
  uniform and up to 2^6-8 mixed speeds, 4 fixed and 2-6 random tile orders). No box above the SAT bounds is excluded.
- Simulator choices beyond Machine.bend: one idle belt per inlet and one fixed block per outlet in the update order;
  inlet feeds enter from behind or the side by geometry; links are given automatically; inlets need not stay pure.

## Unfinished / next steps
1. k=5 at 35 and k=8 at 54-55: finish the simulation (logs in results/logs), then a deep pass like k=4's.
2. Run `replay.py` with the power check on the k>=5 witnesses (results/k*_safe.json).
3. Real-game checks of the k=3 21 and k=4 27 prints (timing-protected).
4. Optional: prove the encoding's necessity against Machine.bend; compare with the exhaustive search.
