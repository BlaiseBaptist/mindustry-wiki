NOT FINISHED: paused on request. The laws for four pulverizers are written, but the last six files have no full verdict yet.

PAUSED. State on the branch:
- Proved (--verdict seen): every step of the 4x2 proof up to PulvManyUp, and the need for four machines (PulvManyNeed); list under "Verdicts seen".
- Not proved yet: PulvManyLists, PulvManyFirst (the main law), PulvManyUse, PulvManyFloor, PulvManyBest, tests/model/pulvmany.bend. They pass --check-only.
- Was running: --verdict of PulvManyFirst, PulvManyFloor, PulvManyLists; stopped after 5 minutes, no result. Nothing runs now.
- Before that PulvManyLists ran out of kernel fuel. The new last step (road) passes --verdict in a small file with the table parts as arguments.
- Next step: --verdict on those six in that order, two or three at a time (up to half an hour each), then finish this report and make the final call.
- Finished: the prints for 5 to 15 and the comparison with the calculator.

Sand from scrap in the pulverizer, v160.9, Serpulo. One, two and three machines and the size limits: claude/bend2-pulver and claude/bend2-floor.

## Laws for four pulverizers on the 4x2 (written; not yet proved in full, see the top)

tests/fixtures/banks/pulver/k4-4x2.json: 8 tiles, cost 242, up to 6 sand a second.

- `PulvManyFirst.four_pulverizers : Up.AnyUp(Rs.sand(), Md.print(), R.Rate{12n, 1n})`. For every rate up to 6 a second, every arrival pattern that
  keeps the guarantee and every order of neighbours: with Nominal timing the sand is never more than a constant behind what was asked for; with
  Float timing the same holds for the pulverizers' full ticks of work (GenLaw.Floats). No open argument.
- `PulvManyUse.copies_of_four`: for w above zero and at most what n copies make (6n), with enough scrap,
  `L.works(ask(w, bs), K.design_of(Md.print(), ask(w, bs), n), n)`. No open argument.
- `PulvManyBest.file_works`: the blueprint file reads back as the print, and a paste of it meets the request (GenFiles.Good), for w up to 6. No open argument.
- `PulvManyFloor.near_four`: for w above 9/2 and up to 6, no answer in any number of copies scores below 7 tiles in one copy. No open argument. The 4x2 has 8.
- `PulvManyBest.best_four : X.Best(ask(w, bs), C.design_of(Md.print(), ask(w, bs), 1n), 1n)` and `file_four : Gf.BestFile(...)` for the same w: the 4x2 is the
  best answer, and its file the best file. OPEN ARGUMENT `open: PulvManyFloor.NoSeven(w, bs)`: no print whose box has 7 tiles meets the request in one copy.
- `its_size` 8, `its_cost` 242. `PulvManyMade.begins_ready`: the print as the general model compiles it is the plant of the proof.

## Only tested or computed

- Prints for 5 to 15 pulverizers (tests/fixtures/banks/pulver/k5-* and up; sizes and costs in MANY.md). Each stood uneven supply, every kind of neighbour
  order, three building orders, both timings, lumps with pauses, each inlet by itself, and the real game (explore/pulver/many/tests.txt). From 10
  machines on neighbour orders with Float timing need longer than the 120 s of test.sh to reach full speed; long.sh gives them 600 s, and all pass.
- "No smaller print" for five and more: computed by explore/pulver/many/pack.py, only for the kinds of tile it knows, and not for boxes where it ran out of time.
- Comparison with the calculator for 1 to 50 pulverizers, copies included (MANY.md): our score is 19 % to 75 % of the calculator's. One large print
  wins up to 15 machines; above that, the fewest copies that do. For one pulverizer our print costs 67 against 65, for three 233 against 201.
- NoSeven: the finder found no 7x1 for four (explore/pulver/finder/k4.tsv on claude/bend2-pulver).

## Missing, and where to pick it up

- NoSeven. explore/pulver/many/proof/README.md has the argument in words: a 7x1 has room for two carrying blocks, only a bridge brings scrap from one to
  the other, and its start gives nothing to its neighbours, so two of the four get no scrap. FloorFence.no_raw (claude/bend2-floor a1a6190d) is the law to use.
- Proofs for five and more: left to GenAuto.sound (claude/bend2-genauto, five) and claude/bend2-genunload (six and more). Nothing here rests on them.
- Prints for 16 to 20: the search at 16 found none up to 32 tiles, with four boxes unfinished (15x2, 10x3, 6x5, 16x2) and one packing that failed (8x4). I stopped it.

## Verdicts seen

ALL PROOFS CHECK on the final text: PulvMany Sums, Pair, Belt, Cook, Roll, Four, Out, Exits, Turns, Order, Books, Scrap, State, Mill, Mills, Move0 to Move3,
Sand, Take, Idle, Loop, Feed, Tick, Sync, Sold, Toil, Nums, Made, Up, Need; the copied PressRound, PulvClock, PulvGate, PulvNeed and Pyra Line, Table, Gate, Out,
Turns, Order, Belt, Slow. Not run here: the copied Floor*, KilnSize, GenFile, GenFiles, GenPlace (their branches report theirs).

For whoever goes on: import a `PulvMany*First` file before GenBest, the other way round Bend overflows its stack. And join facts about a belt's table in a
law over variables (`PulvManyLists.road`), or the kernel runs out of fuel. Copied files and their commits: explore/pulver/many/proof/README.md.
