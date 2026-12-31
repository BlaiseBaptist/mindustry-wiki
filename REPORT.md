NOT FINISHED, PAUSED: six smelters (branch claude/bend2-six, from claude/bend2-four 9893016).
Proved: only the files under "Proved" below. AnyUp is not proved for any print with six smelters.
Was running: closing the sand lines of six() by going backwards from the broken state (sand/NOTES.md, last part). Nothing runs now.
Found (computed): the missing fact is about the unloaders' clocks: lag + the ticks still to be waited <= top. The top may also be higher than
800 if line A is higher. In the best setting 3 visits still break the new line, by 5, 3 and 1 ticks, and A isn't closed there.
Next step: find the fault in the last run (dbg.py and lfp3.py disagree on A), close A, then those 3 visits, then check all with check5.py.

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
  stands at the end (lumps.rs, results/lumps.txt).
- If six() is ever exported: its two phase ends must store "linked to nowhere".

# The real game, v160.9 (reported to me: run on the user's side with explore/six/game, not by this session)
Tiles placed, reversed and in three random orders; full and half rate; exact and plenty supply.
- six(): 9.0000 a second at full rate in all 10 runs; 4.495 to 4.503 at 4.5 with exact supply. All pass.
- Table.six(): the same, all pass.
- Table.six_low(): 8.0000 with plenty. With exact supply for 7.95 it shows 7.75. That is the test, not the print: RunPrint keeps only 1 item
  that an inlet can't take at once, the law and sim2 keep 5. The runner that keeps 5 (explore/sizes/game/RunSix.java, claude/bend2-sizes)
  gets 7.95.

# Computed: which prints exist (net.cpp of claude/bend2-seven ec48e97, small power node only)
- 7x5: none with fewer than three unloaders for coal or sand that are set to one item; one with three (drawn in results/nets.txt), the same
  arrangement as six() and the same coal, but C gets sand straight from a phase end. It is untested. 8x4: none with up to four.
- Without any ore unloader (the kind the four-smelter proof handles): none on 7x5, 8x4, 9x4, 12x3 and 6x6. Not finished: 13x3 (48 of 116
  arrangements), 10x4 (12 of 1080), 8x5 (15 of 956).

# Sand of six() as a set of lines (computed with Z3, explore/six/sand/NOTES.md)
- Form 1, one line for each set of smelters: failed. Nothing says that D, E, F are full while Q is blocked.
- Form 2, open or full as in FiveSand: failed. The source lines for D, E, F hold (the part expected to be hard). But the line for
  {A,B,C} can't get under 852, and the count needs it at 700 or less when supply is thrown away. Then all constants run away.
- Form 3, own constants for the full state and lag counted against what Q hands over: failed. One visit still breaks one line, supply
  thrown away while Q is blocked. The full line for {A,B,C} can't get under 869, and again 700 is needed. With nothing given: past 5000.
- The lines fail, not the print: an attacker stays about 500 smelter ticks away from the state that breaks them.
- Kept by every visit: C holds at most 70 more than F; A and B at most 70 more than each other and than D.
  And facts on smelters emptied in the middle of a craft (sand/facts.py), which should hold behind any unloader. True, but not enough.

# What is missing
- Sand: ONE statement, "the lag never passes 800". Taken as given, all lines of form 3 hold together; at 850 they don't with A at 30 (computed twice). The lines
  themselves only give 1090. The attacker finds at most 716. Pick up at sand/NOTES.md, form 3.
- Coal: nothing new. It has D behind both unloaders. V for one group by queue order is tested, not proved (PLAN.md, pot/).
- No Bend file for either half yet.

# Programs (explore/six)
search/: searches for prints. worst.cpp, reach.cpp, invariant.cpp: runs of a model of mine without silicon. pot/: V for coal and sand.
sand/: lines for sand and the search for their constants. game/: fixtures for the real game.
lumps.rs with lumps-world.patch: supply in lumps for sim2.
