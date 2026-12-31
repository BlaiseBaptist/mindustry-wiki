NOT FINISHED, PAUSED on 31 December: two() (8x5, 40 tiles) is found and tested, also in the real game. That it keeps up is not proved.
- Proved: only `Tb.Good(7n, two())` and `K.TwoPorts(two())` (model/SevenTwo.bend). No AnyUp at any rate. Sand is closed in Z3, not in Bend.
- Was running: explore/seven/coal/levels.cpp, the largest lag at which A, D or F lacks coal (needed: under 1400). Finished for 5 and 4
  smelter-steps a tick: 1361 and 1379, under assumptions named in coal/NOTES.md. For 7, the full rate, stopped unfinished.
- Next: run it for 7, 6 and 3 (`./levels 7 2900`), check its assumptions, do the same for B, E, G. Then a form for coal, tested, then in Bend; then sand.

# Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text; no open arguments)

- model/SevenTwo.bend: `good : Tb.Good(7n, two())` and `ports : K.TwoPorts(two())`. The print: 8x5, 40 tiles, cost 627
  (the table's 8x5: 667), two unloaders (the table's: three). A small power node of its own.
- model/SevenPrint.bend: the same two for `seven()`, 8x5, cost 730. Superseded.
- model/SevenShare.bend: laws on numbers for a print fed by a tree of two phase ends. No such print was found, so no use yet.

Not proved for any print: `AnyUp(p, r)`, at any rate r.

# Real game, v160.9: run by the thread that started this session, not by me

explore/sizes/game/RunSix.java of claude/bend2-sizes (RunPrint, with 5 items waiting at a full inlet, as in the law), 120 s of start-up,
600 s measured. Files: explore/seven/game/. Nothing leaked, nothing unpowered. All 20 runs PASS. Silicon a second:

| asked | supply | listed | reversed | rand:1 | rand:2 | rand:3 |
|---|---|---|---|---|---|---|
| 10.50 | exact | 10.5000 | 10.5000 | 10.5000 | 10.5000 | 10.5000 |
| 10.50 | plenty | 10.5000 | 10.5000 | 10.5000 | 10.5000 | 10.5000 |
| 9.05 | exact | 9.0467 | 9.0517 | 9.0517 | 9.0500 | 9.0500 |
| 9.05 | plenty | 10.5000 | 10.5000 | 10.5000 | 10.5000 | 10.5000 |

One idle smelter in one run (9.05, exact, rand:2), none in the others.

# Tested in sim2: two() (explore/seven/k7-8x5-two.json, t3/finish-bend-proof ae4d038)

- `sim2 adversary` at 10.5, 10.2, 9.6 and 9.05 a second: lumps, pauses, each inlet by itself; tiles placed, reversed and shuffled; both timings.
  No failure. At most 922 smelter-ticks lost (1766 for the table's print, for which `adversary` found no failure on claude/bend2-check a51e78f).
- `sim2 drift`, 100 million ticks, 40 runs each for six supplies: no pause in the second half.

# Computed: sand of two() (explore/seven/sand, NOTES.md; `sh run.sh` repeats it)

An invariant for any rate up to 10.5, any order of visits. Z3: 0 of 136 cases open, given two tables for A, D and B, E. The tables are closed
under every visit, by a search over all their states. 1.7 million hostile runs from inside its critical mode: no failure. Not in Bend.
It allows coal to stop any smelter while the lag is at most 1400.

# Open: coal of two() (explore/seven/coal, NOTES.md)

Needed: nobody lacks coal once the lag is above 1400. Hostile search from the empty print: 784. No invariant yet; what failed is in NOTES.md.

# Computed: other prints (explore/seven/net.cpp, small node only, large nodes not searched)

- One arrangement of the smelters on 8x5 works with at most two unloaders, that of two(); with at most one, none was found (237 of 240 finished).
  On 10x4 none. At most 3 phase links.
- No unloader for coal or sand: none on 8x5, 10x4, 20x2, 7x6, 14x3, all searched in full. None on 11x4 (at most 4 links) and 9x5 (at most 2).
  8x6, 7x7, 12x4: none found, not finished.

# Missing, and where to pick it up

1. A form for coal, then its laws in Bend. 2. The sand lines and tables in Bend (generator: claude/bend2-other, explore/other/bend).
3. From the numbers to the print, up to AnyUp(two(), 210n), after model/Four*.bend.
