NOT FINISHED: six smelters (branch claude/bend2-six, from claude/bend2-four 9893016). AnyUp is not proved for any print with six
smelters. Both table prints and mine passed every test. What is missing is one quantity V, described below.

# Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text, no open argument)
- model/SixPrint.bend: `good : Tb.Good(6n, six())` and `ports : KeepUp.TwoPorts(six())`. six() is a 7x5, 35 tiles, cost 742.
- model/SixBoard.bend and SixStart.bend: `init_is`, what six() compiles to and how it starts, for every timing, luck and supply.
- model/FourUp.bend: copied unchanged from claude/bend2-five c77898a.
NOT proved: `AnyUp.AnyUp(six(), Tb.rate(180n))`, and AnyUp at any other rate or for any other six-smelter print.

# Tested, not proved (sim2 adversary)
- Table.six(), 7x5, at 9/s: no failure (60 beams, 6 stages, both timings, tile orders placed and 7). At most 19 smelter-ticks lost after tick 6000.
- Table.six_low(), 8x4, at 7.95/s: no failure, same settings; at most 668 after tick 6000. (results/table-prints-adversary.txt)
  Both with the sim2 of claude/bend2-check a51e78f.
- Both in lumps with long pauses, each inlet by itself, orders placed, reversed, random (lumps.rs): 17,046 runs, all recovered.
- six(), at 9/s, sim2 of t3 ae4d038: no failure, at most 667 lost (Nominal; tiles placed, reversed, orders 3 and 8; 4 beams, 2 stages).
  Lumps with long pauses, each inlet by itself, building orders placed, reversed and random: 21,877 runs, both timings, none
  stands at the end (lumps.rs, results/lumps.txt). Not run in the real game.
- If six() is ever exported: its two phase ends must store "linked to nowhere".

# Computed: which prints exist (net.cpp of claude/bend2-seven ec48e97, small power node only)
- 7x5: none with fewer than three unloaders for coal or sand that are set to one item; one with three (drawn in results/nets.txt), the same
  arrangement as six() and the same coal, but C gets sand straight from a phase end. It is untested. 8x4: none with up to four.
- Without any ore unloader (the kind the four-smelter proof handles): none on 7x5, 8x4, 9x4, 12x3 and 6x6. Not finished: 13x3 (48 of 116
  arrangements), 10x4 (12 of 1080), 8x5 (15 of 956).

# What is missing
PLAN.md: the proof of the four-smelter print carries over if there is a V, how many smelter-ticks can still be waited while both
ores are plentiful, that every single update keeps and that stays under the room (427 with the best thresholds; worst found
about 265, coal and sand searched apart). My first plan (PLAN.md of 9e51429) was false: a search for bad starts broke it, random runs never did.
- Found and tested (300 million updates, none broken), not proved: V for one group whose unloader always has a giver, by queue order.
- Open for coal: the first ticks without a giver, and smelter D behind both coal unloaders. Open for sand: all of it.
- A V linear in timers and crafts does not exist in my models. (An earlier commit said it did; that was a fault in a program.)
Next: finish V for coal (PLAN.md, pot/), then sand, then the Bend files along the Four files.

# Programs (explore/six)
search/: searches for prints. worst.cpp, reach.cpp, invariant.cpp: runs of a model of mine without silicon. pot/: V for coal and sand.
lumps.rs with lumps-world.patch: supply in lumps for sim2.
