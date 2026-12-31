# The sand of two(): work in progress, nothing here is proved

model.py: every visit of every block as Z3 rules (after keeps2.py of claude/bend2-other 3c545d1). inv.py: the lines, best.py: their constants.
check.py: which visits can break the lines, from all states in range. climb.py, slack.py, tune.py: search for the constants by the size of the breaks.

The form is that of FiveSand (open or full, a count, a main line). What is new for two():
- C, F and G get sand from the unloaders alone, and C from both. One main line isn't enough. In its place:
  lag <= constant + a weighted sum of c, f, g - the clocks of U and V, for the weights 010, 100, 001, 011, 11e, 1e1, 331, 313 (e = 1/4, 3 for short).
- The pair lines 11e and 1e1 carry a waiting credit for the third smelter, as Fs does in FiveSand.
- With these, every visit of U and V keeps all main lines (Z3), IF at its turn both sources of an unloader hold at least 7 items and one of them 8.
What failed first: weights 1 for all three smelters (111). An unloader that serves A or D costs 16 steps of clock there. The lines for one, two and three smelters
need gaps of at least 20, 71 and 125 between them, since a tie in items can hide 39 steps of craft. That asks for c + f >= 218 at such a turn, and it can be 202.

Sources: src3.cpp goes through all states of A and D behind P (any order, coal pauses, L taking or not, U taking at each step): at U's turn they hold at
least 134 each and 304 together (needed: 121 and 281). src2.cpp: B and E behind Q hold 157 and more. A line that says this for A and D and keeps itself isn't
found yet. `3(a^+d^) + 2v + 12U + phase` fails: a gift to A at 9 items is mostly above the cut 159, so the line loses what P gave.
