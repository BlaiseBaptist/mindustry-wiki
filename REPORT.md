INTERIM (work in progress) - branch claude/bend-fable-whole

Model: line omitted on purpose. A scheduled prompt asked for `Model: <exact model ID>` here; this
session's standing rules forbid a model identifier in anything pushed to a repository.

# Whole-problem report (port rules P1-P7), interim 2

Checked so far (details and tools in explore/fable-whole/):
- `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK (baseline, bend 2.0.41, lean 4.34.0).
- `$BEND model/Whole.bend --verdict` -> ALL PROOFS CHECK. PROVED:
  `fewer_copies_win(c, a, t, K, k, b, floor, enough, small)`:
  if a rival print with k smelters covers >= 6k tiles (floor), its c+1+t copies hold K smelters
  (enough) and the answer's total area c*a is <= 7.2 K (small), then
  c*a*5^(1+t) <= (c+1+t)*b*6^(1+t), i.e. the answer scores no worse than any answer with more copies.
- Rust tick simulator (explore/fable-whole/src/sim.rs) replays 17 recorded game traces of
  tests/fixtures/traces/silicon.json tick for tick (18th differs as MACHINE.md says it must).

FOUND, IMPORTANT: the Nominal rule admits prints that do not work in the game.
  explore/fable-whole/prints/trick-k3-7x3.txt: 3 smelters in 7x3 = 21 tiles. Under Nominal timing it
  repeats every 40 ticks at full rate for ever. A coal belt runs alongside a smelter and never takes
  its silicon only because the craft tick is phase-locked to the coal item. Under Float timing (the
  game's) it delivers 2/3 of the rate from the start and 1/3 after about 3 million ticks.
  The best print without such a belt ("clean") needs 22 tiles (11x2) and keeps its rate for 300
  million Float ticks. So "lowest score under P1-P7 with Nominal timing" selects broken prints
  unless the rule "a belt beside a smelter that does not face it takes silicon" is made a law.

EXHAUSTIVELY COMPUTED (SAT over the clean static model + simulation; not kernel-checked):
  smallest clean area A(k) for k = 1..13: 8, 14, 22, 28, 36, 42, 48, 56, 64, 70, 78, 84, 92.

Still to do: larger k, the copy-count table, lemma list, final report.
