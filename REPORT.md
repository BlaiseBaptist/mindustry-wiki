NOT FINISHED: six smelters (branch claude/bend2-six, from claude/bend2-four 9893016). Work in progress: no law for six smelters is proved yet.

# Proved
model/SixPrint.bend: `good : Tb.Good(6n, six())` and `ports : KeepUp.TwoPorts(six())`, no open argument (verdict seen:
ALL PROOFS CHECK). The laws of claude/bend2-four are unchanged. `AnyUp.AnyUp(six(), Tb.rate(180n))` is NOT proved.

# Tested only (`sim2 adversary` of claude/bend2-check a51e78f)
- Table.six(), 7x5, at 9/s: no failure. 60 beams, 6 stages, both timings, tile orders placed and 7: at most 2012
  smelter-ticks lost, at most 19 after tick 6000.
- Table.six_low(), 8x4, at 7.95/s: no failure, same settings: at most 2401 lost, at most 668 after tick 6000.
  (explore/six/results/table-prints-adversary.txt)
- The chosen 7x5, explore/six/k6-7x5.json, cost 742, at 9/s: 4 beams, 2 stages, both timings, tile orders placed and
  3: no failure, at most 667 lost. Longer runs are still to do.

# The chosen print (drawn in model/SixPrint.bend)
Both ores come in through phase conveyors, no block holds two kinds of item, every unloader is set to one item. Some
unloaders do feed smelters: prints with phase ends and gates only don't exist on 7x5 or 8x4 (searched in full).
A print must not have both phase ends in one row or column: building it links them, so it isn't Good. It has its own
small power node; a large one takes 4 tiles and 35 tiles leave no room for it.

# Plan of the proof: explore/six/PLAN.md

# Next step
The inequality of PLAN.md held on 582 million random ticks (explore/six/invariant.cpp, a model without silicon). Next, in
Bend: 1. board and start of the print, 2. laws for set unloaders (copy FourUp of claude/bend2-five), 3. the facts that
give the waits Yc, Ys, and E's share of sand, 4. feeds, ticks, books along the Four files.

# Programs (explore/six/search)
few2, join2, join5, thin, mix (.cpp): the searches, each with another score; `./mix 7 5 6 60 SEED 1 80` finds the chosen one. conv.py makes sim2 files.
margin.py ranks by groups. marks.rs (from claude/bend2-five, for six smelters; needs its sim2.patch): least stock at a
jam, most stock at a wait. results/: 134 layouts, and the measurements of the first 71 (5 s each, noisy; stopped there).
