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
| model/GenAutoTies.bend | model/AutoTies.bend on the shared definitions: a phase conveyor and its end stay in step (`Spot.Ties`) when a spot changes. |
| model/GenAutoPair.bend | What the check says: `link_shape`, `exit_shape` (the parts are as `Spot.Fit` wants them), `ties_new` (all pairs in step at the start). |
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

## The state in the middle of a tick (for the belts too; session recipe builds on these)
Ported from model/Auto*.bend of claude/bend2-auto deba92aa. The maker has any list of items, the goal any place; no law names silicon.
- GenAutoRead, GenAutoList, GenAutoState: one block of a print and what holds there; one block changes, the others stay (`blocks_set`).
- GenAutoPut, GenAutoStep, GenAutoEnd: `Stand`, `Fuel`; a block gets a new cell; its update ends. GenAutoFuel: gates that flip change nothing.
- GenAutoFire, GenAutoCount, GenAutoGoes: an item goes into a maker; what a tick counts (`five_fire`, the other items as a list); `goes_is`:
  whatever door an item takes, it lands in a maker. Named argument: no maker needs what it makes (`Free`; `recipe_ok` asks for it).
- GenAutoDrop, GenAutoSell: what is made goes on an outlet; the update of an outlet sells it. GenAutoShut: dead ends never take the item.
- GenDrift, GenEnter, GenAutoEntry: items on a belt. GenAutoInv: `naps` counts sleeping belts only (it was false before). GenAutoTally: `seen`.

## Next, and what it needs
AutoPhase, AutoHop, AutoExit, AutoThru, AutoIntake and the phase parts of AutoTie, AutoMorn, AutoStart and AutoKeep, on the files above. Hop and Exit
also use AutoDoze, AutoLevel, AutoScene, AutoTall, AutoGauge, AutoSold, AutoFlow and AutoFull. explore/genphase/autoport.py makes the first draft.

## Verdicts
Seen with `--verdict` (ALL PROOFS CHECK) on the text that is there: GenMoves, GenLuck, GenPhaseEnd, GenPhaseLink, GenPhaseDoor, GenPhaseLag.
Seen before claude/bend2-genauto 1f00e70c was merged, to be run again: GenAutoTies, GenAutoPair, GenAutoOk, tests/model/gen-auto-phase.bend and
gen-auto.bend. Only the quick check so far, no verdict yet: all files of the section on the middle of a tick.
