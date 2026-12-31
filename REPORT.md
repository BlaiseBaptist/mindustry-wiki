NOT FINISHED: paused for three days at Blaise's wish; the one-machine prints are fully proved, the two-machine proofs still lack kernel verdicts.
- Proved: best print for one multi-press and for one crucible, each the 3x4, up to 4 a second (`MultiBest.one_multi_press`, `MultiCruBest.one_crucible`).
- Written, quick check only: two crucibles (6x4, up to 32/3 a second, `MultiDuo*`) and "keeps up" for two multi-presses (6x4, up to 22/3, `MultiPair*`).
- Was running: verdicts of the two-crucible files. Seen up to and with MultiDuoTick; stopped in MultiDuoNext. Still to run, in this order:
  MultiDuoNext, Runs, Start, Close, Any, Best; then all MultiPair* (One, Take, Out, Order, Steps, Belt, Loop, TurnA, TurnB, Feed, Tick, Next, Runs, Start, Close, Any).
- Unfinished: `MultiWetScan.bend` doesn't check yet (parse error at its end). It is to raise the size limit of two multi-presses from 21 to 24 tiles by counting
  the pipe that every print with water has; `MultiWetTry.bend` is its trial scan, not run yet.
- Next step: mend MultiWetScan, carry it over to legal designs (as `FloorDoors.ground_doors`), then state the best answer for two multi-presses.

# Graphite in the multi-press, silicon in the silicon crucible (session bend2-multi)

## Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text)
- `MultiBest.one_multi_press`: for every rate w in (0, 4] graphite a second and any budget with enough coal, one copy of the 3x4 (12 tiles,
  cost 288) works for every arrival pattern, order and timing, with its water, and nothing built of multi-presses that works scores lower or
  the same with fewer copies. Under it `MultiAny.multi_any : AnyUp(graphite_with_water, 3x4, 4/s)`.
- `MultiCruBest.one_crucible`: the same for silicon in crucibles, every w in (0, 4]: one copy of the 3x4 (12 tiles, cost 311). Under it
  `MultiCruAny.crucible_any : AnyUp(crucible_silicon, 3x4, 4/s)`. **This is the 3x4 to bring in.**
- `tests/model/multi-press.bend`: the 3x4 is legal with its conduit.
- Size limits (`MultiFloor`, `FloorCrucible`): 1 to 8 multi-presses 12, 21, 33, 42, 54, 63, 66, 75 tiles; crucibles 12, 24, 33, 42, 54, 57, 66, 75.
Open arguments: none in these laws.

## Written, quick check only (verdicts running, so not proved)
- `MultiDuoBest.two_crucibles`: for every w above 16/3 and up to 32/3 silicon a second, one copy of the 6x4 for two crucibles
  (24 tiles, cost 620) is the best answer; `MultiDuoAny.two_crucibles_any : AnyUp(crucible_silicon, 6x4, 32/3)`.

## Computed or tested, not proved (tests/fixtures/banks/multi/README.md has the table)
- Prints for 2 to 4 crucibles and 2 to 3 multi-presses, all with lumps, pauses, reversed and random building orders, hostile supply and 48
  cases of the real game: crucibles 24 tiles (10.67/s), 36 (14.67/s), 40 (16/s), 52 (21.33/s); multi-presses 24 (7.33/s), 40 (12/s).
- The complete search finds nothing for two crucibles below 24 tiles, for three none in 11x3 (33 tiles) and 7x5 (35).
- The 3x4 crucible runs up to 4.5/s in the simulator. Above, up to 5.33/s, the 5x3 (15 tiles) is needed, only since the law puts a plain
  conveyor behind an outlet that isn't a belt. Its proof is left to session genauto.

## The answer: when do they win on score?
- Multi-press against graphite presses: presses need 6 tiles up to 0.67/s, 10 up to 1.33, 16 up to 2. The multi-press needs 12 up to 4. So it
  wins above 1.33 graphite a second.
- Crucible against smelters: smelters need 8 tiles up to 1.5/s, 12 up to 3, 18 up to 4.5, 24 up to 6. The crucible needs 12 up to 4.
  Smelters win up to 1.5/s, from 1.5 to 3 both have 12 tiles and smelters cost less, **above 3 silicon a second crucibles win**, and by more
  and more: 24 tiles give 6/s with smelters, 10.67/s with crucibles.
- So if crucibles are allowed, the best silicon answers change for every rate above 3/s. They need pyratite, 1 for 8 silicon.

## Missing, and where to pick it up
1. Verdicts of MultiQuick, MultiQuickUp and MultiDuo* (order in explore/multi/verify.txt).
2. Proofs for three and more crucibles and two and more multi-presses: their prints use an unloader without a setting (class 3 in
   genauto's table); no invariant is written for them.
3. Best answers above 10.67 silicon/s and 4 graphite/s are the best known only; the size limits leave 33 to 36 and 21 to 24 tiles open.

Copied unchanged: Floor*, KilnSize from claude/bend2-floor (7ab25f3d, 16ff6b50); Pyra* from claude/bend2-pyratite (003f435c, ab3eefa3);
Press* from the branch of session graphite; GenLiquids from claude/bend2-recipe ab3fac92.
