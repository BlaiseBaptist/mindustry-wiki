INTERIM: search-second, a second exclusion of prints for k = 6 (area 26 to 34) and k = 7 (area 30 to 39)

Program: explore/search-second (Rust). A SAT solver proposes blocks for each tiling, long-run flow cuts reject
whole sets of layouts, and what passes the cuts runs in explore/sim2. The final report will list every assumption.

So far (computed, not proved in Bend):
- k = 7: every box of area 30 to 39 is excluded by the cuts alone. To be repeated with the final version and proofs.
- k = 6: every box of area 26 to 34 except 8x4 is excluded by the cuts alone. 8x4 is running, nothing left so far.
- k = 1 to 5: nothing below 8, 12, 18, 24 and 28; prints of size 8, 12 and 24 found again without help.
