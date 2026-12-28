INTERIM: search-second, a second exclusion of prints for k = 6 (area 26 to 34) and k = 7 (area 30 to 39)

Program: explore/search-second (Rust). A SAT solver proposes blocks for each tiling, long-run flow cuts reject
whole sets of layouts, and what passes the cuts runs in explore/sim2. The final report will list every assumption.
"Excluded" means: no print of this box makes k x 1.5 silicon a second for ever, however many smelters it holds.

So far (computed, not proved in Bend):
- k = 7: every box of area 30 to 39 is excluded by the cuts alone.
- k = 6: every box of area 26 to 34 except 8x4 is excluded by the cuts alone. 8x4: 54 of 54 tilings done, 856234
  layouts passed the cuts and every one fails in sim2 (in each of 4 placement orders at some supply).
- k = 1 to 5: nothing below 8, 12, 18, 24 and 28; prints of size 8, 12 and 24 found again without help.
- More smelters than k: my first version was wrong here (it dropped a print when one smelter stood still). Redone:
  the 13 boxes that hold more than k smelters and a free cell are excluded too, by reach alone.
- F1, F2, F3: none is assumed. A print that breaks each one passes the cuts and runs in sim2 (cargo test).
- Known weak spot: a block that carries nothing useful is replaced by an empty cell (A1). A changed print was found
  that needs such a block. All boxes are being repeated without A1; 8x4 for k = 6 may stay open on this point.
