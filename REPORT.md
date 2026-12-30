NOT FINISHED: the proof is done but for its last recheck; fixtures, the before/after table and the trace comparison are missing.

Work of the session "units": smaller blueprints for unit factories, their exact rules, and a proof for one factory with one tier 1 unit.

- Rules: `model/UNITS.md`, compared with the game tick by tick by `explore/units/UnitRules.java` (32 million machine ticks, no difference).
- Proof: `model/UnitBest.bend`, law `one_factory`, type-checks (`--check-only`). `--verdict` seen so far for `UnitLane.bend` only.
- Smaller prints: `explore/units/results/prints/*.txt`, all passed in the game under uneven supply (`explore/units/lab.sh`). The search still ran when this was written.
- Next: `bend FILE --verdict` for the files in `explore/units/verify.txt`; compare `UnitMachine` with the game by traces; put the prints into
  `tests/fixtures/units/` with a table of before and after; small tests in `tests/model/`.
