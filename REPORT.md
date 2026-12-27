INTERIM - work in progress (branch claude/bend-fable-compose)

Model: not recorded here. A `Model: <id>` line was requested, but this session's
rules forbid writing a model identifier into any pushed file; ask in the session.

# Compose: independent parts of a print don't affect each other

Task: model/Compose.bend and tests/model/compose.bend.

## Status

- Toolchain: bend 2.0.41 and lean 4.34.0, both checksums matched.
- Baseline: `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK`.
- model/Compose.bend so far holds definitions only: a tick with any number of
  ports (`Plant`, `Stock`, `tick`) on top of Machine.run, and `join` of two
  plants. No theorem is checked yet.

## Finding so far (only computed by running the model, not yet kernel-checked)

The claim as stated is FALSE because of the shared update order.

- When a belt falls asleep, Machine.requeue puts the LAST entry of the rest of
  the update order in its place. That entry can belong to another group, so
  one group's sleeping belt reorders another group's updates.
- Counterexample: two copies of the repo's 4x2 print (Nominal, 1.5/1.5/3 each),
  cells and order placed one after the other. Alone, a copy delivers its first
  silicon on tick 136. Together they deliver 1 on tick 135 and 1 on tick 136,
  and stay one tick apart for ever (seen for 2000 ticks). At tick 60 the first
  copy's output belt sleeps and pulls the second copy's entries forward, so
  the second copy's smelter then updates before its inlet belts.
- The long-run rate was not affected in that run. Only the per-tick sum fails.

## Plan

Prove the strongest true version: the whole machine is the two groups run
alone at every tick exactly when every such swap stays inside its own group
(in particular when no belt falls asleep), and kernel-check the counterexample.

## Gaps

Everything above the definitions: no theorem is stated or checked yet.
