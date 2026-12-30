NOT FINISHED: six smelters (branch claude/bend2-six, from claude/bend2-four 9893016). Work in progress: no law for six smelters is proved yet.

# Proved
model/SixPrint.bend: `good : Tb.Good(6n, six())` and `ports : KeepUp.TwoPorts(six())`, no open argument (verdict seen:
ALL PROOFS CHECK). The laws of claude/bend2-four are unchanged. `AnyUp.AnyUp(six(), Tb.rate(180n))` is NOT proved.

# Tested only (`sim2 adversary` of claude/bend2-check a51e78f)
- Table.six(), 7x5, at 9/s: no failure. 60 beams, 6 stages, both timings, tile orders placed and 7: at most 2012
  smelter-ticks lost, at most 19 after tick 6000.
- Table.six_low(), 8x4, at 7.95/s: no failure, same settings: at most 2401 lost, at most 668 after tick 6000.
  (explore/six/results/table-prints-adversary.txt)
- The chosen 7x5, explore/six/k6-7x5.json, cost 765, before it was turned upside down: 6 beams, 2 stages, both
  timings: no failure, at most 728 lost. Longer runs on the turned print were still going.

# The chosen print (drawn in model/SixPrint.bend)
Coal on an outside belt into a gate, sand into the end of a phase conveyor, no block that holds two items. Every
unloader is set to one item. Prints with phase ends and gates only don't exist on 7x5 or 8x4 (searched in full).
A print must not have both phase ends in one row or column: building it links them, so it isn't Good.

# Plan of the proof (in full: explore/six/PLAN.md)
- An unloader evens out the smelters it touches. Sand: the unloaders join all six. Coal: they join A to E, and F gets
  at least half of the inflow by itself while it needs a sixth. So a smelter waits only if little is stored in all of
  them, or for the few ticks after a burst; an inlet jams only if much is stored.
- Lines for Behind.bend: all sand, all coal, and F's coal counted twice. F's line fails only when F works alone, and
  then the other lines are low.
- The lag after a burst: use the line of some ticks ago plus what was owed since.

# Next step
1. Long hostile runs of the turned print. 2. Test the invariant above on random states.
3. Bend: board and start, laws for set unloaders (none exist here yet), then along the Four files.

# Programs (explore/six/search)
few2, join2, join5, thin (.cpp): the searches, each with another score; `./join5 7 5 6 60 SEED 1 88`. conv.py makes sim2 files.
margin.py ranks by groups. marks.rs (from claude/bend2-five, for six smelters; needs its sim2.patch): least stock at a
jam, most stock at a wait. results/: 134 layouts, and the measurements of the first 71 (5 s each, noisy; stopped there).
