INTERIM (work in progress) - claude/bend-window

Setup: bend 2.0.41 and lean 4.34.0, checksums matched.
`bend model/Runs.bend --verdict` printed: ALL PROOFS CHECK

explore/window/ (Rust): column-by-column transfer matrix over strips of fixed
width w with only local necessary conditions. Exact minimum lengths per k for
w = 2, 3, 4 are in explore/window/results/. Density certificates (computed,
rechecked by `window check`), no-leak rule on:
  w=2: area >= 7k - 1,  w=3: area >= 7.5k,  w=4: area >= 8k - 16,
  w=5: area >= 7.5k - 7.5.
Running: w=5 exact, w=6 density. Final report to follow.
