# Compose (claude/bend-compose) - interim

Status: work in progress. Nothing new is proved yet.

- Toolchain: bend 2.0.41 and Lean 4.34.0, checksums matched.
- `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK` on the base branch.
- Plan: model/Compose.bend generalizes Machine.tick to a list of ports and
  proves that groups closed under item hand-offs run as if alone, under an
  exact condition on the shared update order (sleeping belts swap the last
  entry of the order into their place, which can move another group's entry).
  tests/model/compose.bend will hold a concrete counterexample.
