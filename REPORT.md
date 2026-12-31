NOT FINISHED, paused: the coal half of FiveBelt.five() is not proved. This block is the newest state; what follows it is older.
- Proved in Bend about coal: nothing yet. All below is computed with Z3 only, in explore/five/coal2 (rules, settle, keep, game and others are session one's, 98647935; facts.py is changed).
- one's new form (dd free, room 0) needs two things: no stop for coal above a lag THETA, and lag <= all coal in the print up to LIM = THETA + 104.
- Inlet facts, kept by every event (near.py, 304 of 304 unsat): cap, near, nearh, blog. They tell how long ago L and H were full.
- Stops: with an earlier, weaker backlog fact and r - h + x8 <= 90, 4 or 5 breaks were left at THETA 1600 (set4.py; one needed 1750). Not run again with near.py.
- Count: with a reserve for coal still to be lost, and one line in a + r + e (limq.py: C 1027, m0 360, 3.6, 1.4), all is kept up to LIM 1167. Needed: about 1700, or a lower THETA.
- Running at the pause: only near.py and limq.py; both had ended with the numbers above. Nothing runs now.
- Next: the ties of H with R or E just after a jam (eight_re, eight_er, six_ra, at a lag of 1168), then the cap m0 (nosand_r, nosand_e, 1285); run set4.py again at 1600, 1500, 1400.
- Then: replay in sim2, LINES.md, a new SEAM.md (the old one is out of date), model/FiveCoal*.bend with one's gen.py.

NOT FINISHED: `AnyUp` for five smelters isn't proved. An easier 28-tile print is found, placed and tested; its invariant is open, and I stopped there.

# Five smelters in 28 tiles for every arrival pattern (branch claude/bend2-five, from t3/finish-bend-proof bbeffe1)

## Second round, in progress: the invariant for coal and sand (not finished)
The print is now FiveBelt.five() (claude/bend2-three), cost 440; the model agrees with the corrected sim2 on it: 0 of 15.7 million steps refused.
No invariant is found yet. There are coal lines that nearly hold (explore/five/lines/coal.json: the search still breaks them by up to 10, no Z3).
Now: a split by smelter and item, which needs fewer lines. Plan, measurements and next step: explore/five/lines/PLAN.md.
LINES.md and model/FiveLines.bend don't exist yet. The rest of this file is the report of the first round.

There is no counterexample and no proof that the claim is out of reach. What is missing is work: the invariant and everything after it.

## Proved in Bend (each verdict seen on the final text: ALL PROOFS CHECK)
- model/FiveSmelters.bend, for the print five(), a 7x4 of 28 tiles and cost 494 (explore/five/candidates/k5-7x4-16.json), no open argument:
  `good : Tb.Good(5n, five())`, `core : Tb.Core(150n, 5n, five())`, `ports : KeepUp.TwoPorts(five())`.
- tests/model/fivesmelters.bend uses them.
- Copied unchanged, verdicts seen again here: Arrive, Craft, Drift, Enter, Luck, Moves, Order, Oven, Stock (claude/bend2-three 5a1cb2b),
  FourUp (908dd2a), TwoAny (claude/bend2-two f83dfab).
Not proved: `AnyUp.AnyUp(five(), Tb.rate(150n))`. No file here states it as a law.

## Only computed or tested
- Search for easy 28-tile prints (explore/five/easy, results/). With no unset unloader: 7x4 and 14x2 searched in full, none works.
  With at most one smelter out of sand's reach for each unset unloader (EASY=5): 7x4 in full, 37 work; 14x2 in full, none.
  "Work" here is the quick test at the full rate. The search without such a limit (EASY=2) was not run.
- Candidate 159, the print here before, has an unloader that only just breaks even in tools/fine.rs, so I dropped it. The table's 7x4 has the
  same shape; it was not run through that tool.
- `sim2 adversary` on candidates 16 and 18, both timings, 24 beams, 24 random orders of 1327104 (16) and 110592 (18): no failure, at most
  997 smelter-ticks lost (results/adversary-16-18.txt). Not all orders were tried.
- tools/lines.rs, hostile runs in both timings: the smelters were never further behind than the coal, or the sand, in the print is worth.
- explore/five/smt/coal.py: Z3 on a coarse model of the coal half, not compared with sim2. It assumes that a smelter lacks sand only while the
  smelters are at most 1000 ticks behind. The line that covers a blocked coal inlet (JB), the count of all coal, and the bound for a
  smelter without coal are kept by every event. Three cases of the helping lines JS and JC still break (results/coal-lines.txt).

## Missing, in this order
1. The three open cases of the coal lines. INVARIANT.md, last section, says what each lacks and what was tried.
2. The same for sand, with P (it alternates E and g), H before L, 6 for A and 8 for R. Nothing is done but the measurements. It must also give
   the bound 1000 that the coal half assumes.
3. Silicon: that no smelter fills up with it. 6 and w carry R's and H's; not looked at beyond the simulator.
4. A comparison of the model's rules with sim2, before any of it is written in Bend.
5. The Bend proof, along ThreeRuns, ThreeFeed, ThreeIn, ThreeDebt.credit_on, ThreePour, ThreeDusk, ThreeTick, ThreeRide and ThreeAny of
   claude/bend2-three. It needs the unloader laws of FourUp and the phase conveyor laws of claude/bend2-four 6a89b12 (not copied yet).

## Where things are
- explore/five/INVARIANT.md: the print with its parts named, the counts, what was measured, what Z3 says.
- explore/five/smt: coal.py checks the lines (under a second), tune.py searches the constants (`python3 tune.py 50`). Needs z3-solver.
- explore/five/tools: programs for sim2's src/bin. They use `stock_of` and `progress_of`, two readers to add to sim2's world.rs: items waiting
  at an inlet, and each smelter's craft progress.
- candidates/k5-7x4-18.json is the same print with a belt in place of the unloader w, cost 440, two less than the table's 442.
