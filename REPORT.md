NOT FINISHED: the last full checks of the 4x2 proof and the tests of the prints for 13 to 15 machines are still running.

Sand from scrap in the pulverizer, v160.9, Serpulo: the proof for four pulverizers, prints for five and more, and the comparison with the calculator.
One and two machines, the 7x1 for three and the size limits are on claude/bend2-pulver.

## Proved in Bend 2

All for the 4x2 with four pulverizers (tests/fixtures/banks/pulver/k4-4x2.json: 8 tiles, cost 242, up to 6 sand a second).

- `PulvManyFirst.four_pulverizers : Up.AnyUp(Rs.sand(), Md.print(), R.Rate{12n, 1n})`. For every rate up to 6 a second, every arrival
  pattern that keeps the guarantee (uneven, in lumps, with pauses) and every order of neighbours: under Nominal timing the sand is never
  more than a constant behind what was asked for, under Float timing the same holds for the pulverizers' full ticks of work (GenLaw.Floats).
  No open argument.
- `PulvManyUse.copies_of_four`: for every rate above zero that n copies can make, and enough scrap,
  `L.works(ask(w, bs), K.design_of(Md.print(), ask(w, bs), n), n)`. `its_size` is 8, `its_cost` 242. No open argument.
- `PulvManyMade.begins_ready`: the print as the general model compiles it is the plant of the proof.

These hold for other prints with pulverizers in pairs too: `PulvManySums` (how far m pulverizers on one titanium belt lag), `PulvManyPair` (two
pulverizers sharing a plain conveyor out: at most one sand is ever kept), `PulvManyCook.pulverizer_turn`, `PulvManyRoll.belt_turn`, `PulvManyLists`.

## Only tested or computed

- (13 to 15: tests still running.) Prints for 5 to 15 pulverizers: tests/fixtures/banks/pulver/k5-* and up, sizes and costs in MANY.md. Each went through uneven supply, every kind
  of neighbour order, three building orders, both timings, lumps with pauses, each inlet by itself, and the real game (explore/pulver/many/tests.txt).
- "No smaller print" for five and more is computed, and only for the kinds of tile explore/pulver/many/pack.py knows. UNKNOWN there means out of time.
- The comparison with the calculator at 1 to 50 pulverizers, copies included: MANY.md. Our score is 19 % to 75 % of the calculator's.

## Missing, and where to pick it up

- "Best" for four machines. The proved size limit for four is 7 tiles (claude/bend2-floor 16ff6b50) and the 4x2 has 8. What is missing is
  that no 7x1 works for four; that is with claude/bend2-pulver. With it, `GenBest.best_print` and `PulvManyFirst.four_pulverizers` give Best.
- Proofs for five and more. explore/pulver/many/proof/README.md lists which files carry over.
- Larger prints than 15. One inlet with a phase conveyor carries 30 scrap a second, so 20 pulverizers.

## Verdicts seen

Being collected; see the first line.
