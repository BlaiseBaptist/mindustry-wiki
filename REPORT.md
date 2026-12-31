NOT FINISHED (session rest, branch claude/bend2-rest). Flow.Last is still open. The report of the task before follows below the line.

- Proved, verdicts seen: `Tap.no_tap`, `Tap.no_tapped` (model/Tap*.bend, tests/model/tap.bend): no print that works and needs all its smelters has an
  unset unloader on an outlet beside a smelter. Exact statement and conditions: explore/rest/SEAM.md. No open argument.
- Computed only: with a node in reach of every smelter, and plastanium conveyors that take only when they load, the tap law leaves nothing of drawing A,
  1,384 cases of B and 432 of C, all of one shape. 472 of them have an underflow gate and no law yet. Programs and results: explore/rest/README.md.
- I ran `refuted` on these leftovers to see whether one of them works (none does: 2,978 designs, one tile order each).
- Proved, verdicts seen: `Reach`, `ReachPrint.reached`: each smelter of a print that needs all of them touches a node of the print or is in its laser.
- `Flow.Last` doesn't bound the box and is very likely false (found by session search). `RuleRooms4.rooms_four` therefore needs only `LastSmall.Small`, the same up to 23 tiles.
  Verdict seen. `RuleRooms35.rooms_four` stays true but asks for too much.
- `ChainLoad`, `TrayFree`: verdicts seen. Chain's lists once more, with plastanium conveyors that take only if they load. `Served.served` (each smelter has these lists and a node in
  reach) and `TrayTake.tray_takes`: verdicts seen. `NodeCell.lamp`: the node as a cell of the
  box, with a test on two cells alone (verdict seen, also of tests/model/node_cell.bend, which lists the columns that reach each smelter).
- `RestJoin.rooms_four(l: Left(), x: Crossed(), ...)`: the size limit of four smelters with two open arguments, both stated in explore/rest/SEAM.md. Real check of
  the last text running.
- `OneInlet.one_each`: a print of at most 23 tiles that works has one coal inlet and one sand inlet. Verdict seen, nothing open. With it 336 cases of B and 48 of C are left (computed), 64 of them gates.
- Next: `Crossed` (mine). `Left`: strip and print is with session search, the underflow gate and the step from a trail to `Family` with session last.

---

FINISHED: the size limits for three and five smelters are proved with no open argument, for `Rule.works` and `Law.works`. Four smelters still need `Flow.Last` (session last).

# Size limits for three, four and five smelters (branch claude/bend2-cross)

The unit is 0.05 silicon a second, so 30 units are one smelter. `From(u, a)` is `Top.From`: for every request, design and number of copies n with `Law.works`, if the share of one of n - 1 copies is at least u units, the print has at least a tiles.

## Proved

| Law | Statement | Open arguments |
| --- | --- | --- |
| `NoTight.no_tight_holds` | `Tight.NoTight()`: no print that works and needs all its smelters is `Tight.Tighten` | none |
| `RuleRooms35.rooms_three` | `RuleRooms3.Rooms(q)`, that is with `Rule.works`, for every q that needs 3 smelters (over 3, up to 4.5 silicon a second) | none |
| `RuleRooms35.rooms_five` | the same for 5 smelters (over 6, up to 7.5) | none |
| `RuleRooms35.law_three`, `law_five` | `Top.Rooms(q)`, that is with `Law.works`, for 3 and 5 smelters | none |
| `RuleRooms35.rooms_four` | `Rooms(q)` with `Rule.works` for 4 smelters (over 4.5, up to 6) | `Flow.Last` |

With `no_tight_holds` as their argument, `Tight.from_three` gives `From(61, 18)` and `Tight.from_five` gives `From(121, 28)`; `Tight.from_four` gives `From(91, 24)` from `Last`.

- `Tighten(d)`: in the print, a smelter i has no neighbours but smelters, nodes and one unloader k. k lets coal and sand through and stands on an outlet. Every other smelter beside k has at most two other unloaders, and k's neighbours in the print are smelters and nodes.
- `Last`: no print that works and needs all its smelters has one of the ten drawings of `SharedSize.left_22` (four smelters in 11x2 or 2x11).

## How it goes

1. `NoCross`, `Crossed`, `Flow`: a print below the limit has no room for crossing goods, so it leaks. `Tight`: below 18, 24 and 28 tiles every leak is as in `Tighten` (scans over all boxes, proved, not only computed).
2. `LeakGiven.set_up`: from `B.legal(d, q)` and `Tighten(d)` follow a luck l and places s with `LeakSetup.Setup(d, l, s)`. The timing is nominal and the blocks stay in the file's order. The luck only makes k try the belt outside its outlet last.
3. `LeakRun.leak_run` (session leak): with a `Setup`, a print that needs all its smelters doesn't work.
4. `NoTight` joins 2 and 3. `RuleRooms35` puts the result into `RuleRooms3` and `Rooms3`.

The parts of `set_up`:
- `Beside`, `LeakPlace`, `LeakNear`, `LeakParts`, `LeakWhole`: nothing but k hands anything to i or to the belt outside.
- `LeakMouth`: that belt leads into a sink. `LeakFeeds`: no inlet enters at i or at the belt; how many smelters have power.
- `LeakSeats`, `LeakRing`: the smelters beside k, their other unloaders, and the rest. `LeakSpots`: the order in which k tries them.

`model/Crossed.bend` is an unchanged copy from claude/bend-crossed 843de7e, `model/Flow.bend` comes from claude/bend-flow 083804a with its end repaired. Session leak's files are unchanged copies from claude/bend2-leak ff69d77: LeakAges, Cook, Day, Group, Hollow, Lift, Lists, Mate, Mates, Night, Out, Pair, Pick, Pour, Quiet, Run, Self, Setup, Spot, Start, Step, Still, Stop, Turn, Turns, Visit. No file that was on main was changed.

## Only computed or tested

Not used by any proof: in three runs of 30000 random prints around such an unloader, every one that moved an item leaked (`explore/ruleleak`).

## Verdicts seen

`bend FILE --verdict` printed ALL PROOFS CHECK on the committed text of:
- `model/`: Flow, Rooms3, Crossed, NoCross, Tight, RuleRooms3, Beside, LeakNear, LeakParts, LeakWhole, LeakPlace, LeakMouth, LeakFeeds, LeakSeats, LeakRing, LeakSpots, LeakGiven, LeakRun, NoTight, RuleRooms35
- `tests/model/`: rooms3, nocross, tight, notight (says the laws above again in full)

Tools: Bend 2.0.41 and Lean 4.34.0, both checksums compared.

## Missing, and where to pick it up

- `Last`: worked on in claude/bend2-last. `RuleRooms35.rooms_four(last, ...)` then closes 4.5 to 6.
- `Flow.NoLeak` and `Flow.NoCross` are not proved as laws of their own; nothing needs them any more.
- These laws are the lower bound: no smaller print works. That the table's own prints for 3 and 5 smelters work is a separate question, not treated here.

## Making the files again

From the top of the repository: `explore/cross/expand.py` (NoCross), `explore/ruleleak/tight.py` (Tight), and in `explore/cross/` near, parts, whole, beside, place, mouth, feeds, seats, ring, spots, given (one file each).
