INTERIM - branch claude/bend-window2, continues claude/bend-window (work in explore/window/)

Setup: bend 2.0.41 and lean 4.34.0, sha256 matched.
`bend model/Runs.bend --verdict` printed: ALL PROOFS CHECK

Plan
1. Boxes with short side >= 7: every smelter needs two private inlets on the edge,
   so area >= 7k - 28 by counting edge cells. Only widths 2..6 need local work.
2. Widths 2..6: a cell-by-cell transfer matrix, with the laser range of nodes added.
3. Simulate the densest patterns that have side belts, under Float timing.
The files now in explore/window/ are the earlier branch's, not yet rechecked here.
