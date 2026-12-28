INTERIM

# Handover: where items can go

Branch `claude/bend-handover`, on the snapshot 3ae7401 with `model/Blocks.bend` and `tests/model/blocks.bend` of 95673f1 unchanged.

Verdicts seen, each exactly `ALL PROOFS CHECK`: `model/Handover.bend`, `model/Law.bend`, `model/Blocks.bend`,
`tests/model/blocks.bend` (all with `--verdict`).

Proved so far, for either timing and every luck (all laws are about the functions of `Blocks`):
- `take_ok`: what a block takes stands on a mark, or the block refuses it (`admits` is false).
- `hand_ok`, `give_ok`: one handover, through at most two sorters or gates, lands on a mark (`spill`).
- `roll_ok`: one update of a conveyor keeps every item on a mark and does not raise the weight.

Missing: the updates of the other blocks, the step over a tick, `reachable`, the final theorem, the tests, the fact table.
