NOT FINISHED: the size limits for three, four and five smelters are proved, but they still take NoLeak (and Last for four) as arguments. No branch has a proof of NoLeak yet.

# Size limits for three, four and five smelters (branch claude/bend2-cross)

The unit is 0.05 silicon a second, so 30 units are one smelter. `From(u, a)` is `Top.From`: for every request, design and number of copies n with `Law.works`, if the share of one of n - 1 copies is at least u units, the print has at least a tiles. `Rule.works` implies `Law.works` (`works_steady`), so the limits also hold under the official law.

## Proved

`model/NoCross.bend` (main result). NoCross is not needed, so it is not proved as a law of its own; it is gone from the statements.

| Law | Statement | Open arguments |
| --- | --- | --- |
| `from_three` | `From(61, 18)` | `NoLeak` |
| `from_four` | `From(91, 24)` | `NoLeak`, `Last` |
| `from_five` | `From(121, 28)` | `NoLeak` |
| `rooms_three` | `Top.Rooms(q)` for every q that needs 3 smelters (over 3, up to 4.5 silicon a second) | `NoLeak` |
| `rooms_four` | the same for 4 smelters (over 4.5, up to 6) | `NoLeak`, `Last` |
| `rooms_five` | the same for 5 smelters (over 6, up to 7.5) | `NoLeak` |

The old numbers From(21, 18), From(31, 24) and From(41, 28) are 61, 91 and 121 in this unit.

The open arguments, defined in `model/Flow.bend`:
- `NoLeak`: no print that works and needs all its smelters is `Flow.Leaking`. That is: no smelter has, besides smelters and nodes, only one neighbour that is an unloader letting coal and sand through and standing on an outlet.
- `Last`: no print that works and needs all its smelters has one of the ten drawings of `SharedSize.left_22` (four smelters in 11x2 or 2x11).

How NoCross went away: `Flow.bend` follows the lists of `Chain.chained`, which need uncrossed inlets. `NoCross.bend` follows the raw trails of `Chain.trailed`, which hold for every maker. If a smelter has one free cell, its trails stay on the block k there and on the outside blocks at k's own ports. An item could only leave them over a crossed inlet beside k. The phase conveyor on that inlet would then stand beside the one free cell, which `Flow.lone` excludes.

`model/Flow.bend` (from claude/bend-flow 083804a, put into this unit, end repaired) has the same limits with `NoCross` as one more argument. `model/Rooms3.bend` turns any proof of the limits into Rooms (`three_from`, `four_from`, `five_from`).
`model/Crossed.bend` is an unchanged copy from claude/bend-crossed 843de7e. No existing file under `model/` was changed.

## Verdicts seen

`bend FILE --verdict` printed ALL PROOFS CHECK on the committed text of:
- `model/Flow.bend`
- `model/Rooms3.bend`
- `model/Crossed.bend`
- `model/NoCross.bend`
- `tests/model/rooms3.bend`
- `tests/model/nocross.bend`

Tools: Bend 2.0.41 and Lean 4.34.0, both checksums compared. Nothing in this report is only computed or tested.

## Missing, and where to pick it up

1. `NoLeak`. `origin/claude/bend2-leak` 25b5629 has first files (`LeakStep.bend`, `LeakVisit.bend`) but no proof of `NoLeak`. With a term `leak : Flow.NoLeak()`, `NoCross.from_three(leak)` and `NoCross.rooms_three(leak, ...)` close 3 to 4.5 silicon a second, and `from_five`/`rooms_five` close 6 to 7.5.
2. `Last`. `origin/claude/bend2-last` 05582d0 has first files but no proof of `Last`. With both, `from_four`/`rooms_four` close 4.5 to 6.

These close the lower bound (no smaller print works). That the table's own prints for 3, 4 and 5 smelters work is a separate question, not treated here.

## Making the files again

`python3 explore/cross/expand.py` writes `model/NoCross.bend` from `explore/cross/walk.txt` and `model/Flow.bend`. It fills in the long parameter lists and copies the last definitions of `Flow.bend` without the NoCross argument.
