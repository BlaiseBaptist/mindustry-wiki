NOT FINISHED: the check of a phase conveyor is in the shared definitions (no proof), its updates are proved for any recipe; the rest of the law is open.

Session bend2-auto, branch claude/bend2-genphase, from claude/bend2-genauto. Goal: the phase conveyor half of GenAuto.sound
(an inlet on an unlinked phase conveyor, fed over the link from outside), so that session recipe only has to do the belts.

## Done
| file | what it says |
| --- | --- |
| model/GenMoves.bend | model/Moves.bend for any recipe: where an item given to a block lands (`hand_is`, `give_is`, `unload_is`, ..). Same names. |
| model/GenLuck.bend | model/Luck.bend for any recipe: the order of the neighbours doesn't matter. Same names. |
| model/GenPhaseEnd.bend | `hands_is`: the end gives one item to a neighbour that takes it, or nobody takes it. |
| model/GenPhaseLink.bend | `sends_is`: every second update the linked one sends an item, or its end refuses. |
| model/GenPhaseDoor.bend | `door_asks`, `span_lands`: when an item comes in, and what that leaves. `link_updates`, `end_updates`: which of the laws above an update is. |
| model/GenPhaseLag.bend | How many items the inlet may refuse, and what that does to the credit: the 51 laws of the silicon files that name no block or item. |

They are written by explore/genphase/moves.py, ends.py, door.py and pure.py. `port.py` there turns any file about Blocks into one about GenBlocks as far as that goes
by itself: B. becomes G. where GenBlocks restates it, items become numbers, patterns get the new fields. It did all of Moves but one law. Session
recipe may use it for the belts.

## The phase conveyor in the shared definitions (claude/bend2-genauto 87491deb is merged here)
- `GenAutoOk`: `known`, `fit_at` (Link, Tail) and `line_at` (Thru) are filled in; explore/genauto/DESIGN.md says what they ask. Nothing else of it is
  changed. These are definitions: `Sound` stays open, and nothing may be called proved because of them.
- cert.py writes certificates for such lines. certs.py: of the 35 dry prints of class 1 and 1* `ok` is now True for 26 (new: blast/k4-6x4 and
  tricks/k4-6x4-cost277), and False for the others as it should be; of class 1 only pulver/k5-4x3 is left (a maker beside two outlets).
- tests/model/gen-auto-phase.bend: `ok` is True for blast/k4-6x4 turned to all four sides and for the silicon print, and False for eight wrong cases.
- check.py: the invariants held on both prints, 12 runs of 6000 ticks each (tested, not proved).

## Next
On these definitions: AutoTies, then AutoPhase, AutoHop, AutoExit, AutoThru, AutoIntake and the phase parts of AutoTie, AutoMorn, AutoStart and AutoKeep.

## Verdicts
Seen with `--verdict` (ALL PROOFS CHECK) on the text that is there: GenMoves, GenLuck, GenPhaseEnd, GenPhaseLink, GenPhaseDoor, GenPhaseLag.
