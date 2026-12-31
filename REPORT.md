PAUSED, NOT FINISHED (three machines, and the sharper size limits for three and four). The report below is the older one, for one and two machines, which are finished.
- Proved since then (full `--verdict`, ALL PROOFS CHECK): PulvDry, PulvDryFlood, PulvDryPart, PulvDryStart, PulvDryEnough (a design with a dry zone delivers only what its other machines make), PulvDryRow, PulvDryTable (rows of seven), PulvDryOut (outside tiles hand nothing back).
- Quick pass only, full check not run: PulvDryGap (a row with a carrying block that nothing reaches has a dry zone, if no link leads to it).
- Was running, stopped without a result: the full checks of PulvManyLists (copy from claude/bend2-pulver2 63105e07) and PulvTriFirst. So `three_pulverizers` (AnyUp for the 7x1) is NOT proved yet; an earlier version of PulvManyLists ran out of fuel.
- Still open: no design of 7 tiles works with four machines (NoSeven), and none of 6 tiles with three. Outside searches found none; that is computed, not proved.
- Next: full check of PulvDryGap, PulvManyLists and PulvTriFirst; then the case with a link to the unreached block, then PulvDryNone (joins it all to NoSeven); then 6 tiles, blueprint file and test for the 7x1, verify.txt.

FINISHED: for sand from scrap the best prints for one and for two pulverizers are found, tested and proved to be the best; prints for 3 and 4 are tested, not proved.

Prints and proofs for 5 machines and more, the comparison with the calculator and the proofs for 3 and 4 belong to session bend2-pulver2.

## Prints (`tests/fixtures/banks/pulver/`)

| machines | sand/s | print | tiles | cost | calculator today: tiles, cost | proved least tiles |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.5 | 3x1 | 3 | 67 | 4, 65 | 3 |
| 2 | 3 | 4x1 | 4 | 122 | 14, 365 | 4 |
| 3 | 4.5 | 7x1 | 7 | 233 | 18, 201 | 6 |
| 4 | 6 | 4x2 | 8 | 242 | 18, 256 | 7 |

The trick: an unset sorter between two pulverizers. Scrap comes in from the north and turns left or right, sand leaves to the south.

## Proved (each file below printed ALL PROOFS CHECK under `bend FILE --verdict`, seen on the final text)

One pulverizer, any rate up to 3/2 a second:
- `PulvFirst.one_pulverizer : Up.AnyUp(Rs.sand(), PulvMade.print(), R.Rate{3n, 1n})`
- `PulvBest.best_one : for w, bs, want: positive(w), fit: C.Fits(ask(w, bs)), le: R.Le(w, 3/2) -> X.Best(ask(w, bs), C.design_of(print, ask(w, bs), 1n), 1n)`

Two pulverizers, any rate above 3/2 and up to 3 a second:
- `PulvFirst2.two_pulverizers : Up.AnyUp(Rs.sand(), PulvMade2.print(), R.Rate{3n, 0n})`
- `PulvBest2.best_two : for w, bs, want, fit, le: R.Le(w, 3), more: N.More(w) -> X.Best(ask(w, bs), C.design_of(print, ask(w, bs), 1n), 1n)`

AnyUp: for every arrival pattern that keeps the guaranteed rate, every order of the neighbours and both timings, the print is never more than a
fixed amount behind. Under Nominal timing that counts sand sold; under Float it counts the pulverizers' full ticks of work (40 for each sand).
Best: this print in one copy meets the request, and no print in any number of copies that does so scores lower, or the same with fewer copies.
No open arguments: `want` (more than nothing is asked for), `fit` (there is enough scrap), `le` and `more` (the range of rates) only say
which requests are meant. The size limits come from `FloorSand.sand_size` (claude/bend2-floor 16ff6b50, copied unchanged).
`its_size`, `its_cost` in both Best files: 3 tiles and 67, 4 tiles and 122.

Laws for blocks, for use with more machines (none knows a print): `PulvClock` (the time of a craft), `PulvShare` and `PulvSplit` (two machines
fed by turns), `PulvExit.holds_few` (two machines with one way out never hold more than two sand together), `PulvLane` and `PulvGears` (a slow
belt loaded from behind), `PulvGate.gate_four` (what a sorter sees, in any order). `explore/pulver/proof/README.md` says what each file is for.

## Only computed or tested

- No smaller box for 3 and 4 machines, and the least cost for each box: computer search (finder of claude/bend2-finder, tables in `explore/pulver/finder/`).
- All four prints: hostile supply, lumps with long pauses, all neighbour orders, tiles built in file order, reversed and at random, both timings,
  and the real game compared with the simulator after every tick (`explore/pulver/test.sh`, results in `tests.txt`): all ok.
- `explore/pulver/proof/try_two.py`: the invariant of the 4x1 on 300 random runs of 3000 ticks, before it was proved.

## Missing

- 3 and 4 machines: no AnyUp, and one tile between the proved limit and the print (6 and 7, 7 and 8). To go on, start from `PulvPair`, `PulvTwin` and
  the laws for blocks above; the 7x1 and the 4x2 need their own state and turns.
- That 67 and 122 are the least costs for their size is computed, not proved.

## To check again

`explore/pulver/verify.txt` lists the files in import order. `FloorSand`, `PulvBest` and `PulvBest2` take five to six minutes each, all others about a minute
or less. `explore/pulver/proof/chk.sh gen` writes the `Pulv*` files from their sources (`*.src`).
Copied unchanged: `Floor*` and `KilnSize` from claude/bend2-floor 16ff6b50, `Press*` from claude/bend2-graphite.
