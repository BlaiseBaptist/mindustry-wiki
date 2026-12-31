NOT FINISHED: what a phase conveyor and its end do in one update is there for any recipe; the rest waits for the frame of GenAuto.

Session bend2-auto, branch claude/bend2-genphase, from claude/bend2-genauto 99980644. Goal: the phase conveyor half of GenAuto.sound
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

## What the phase conveyor needs from the frame (for session recipe: please say in your branch if you want it otherwise)
- **What it holds.** `GenPhaseEnd.Ore{at, more}` is an item with `more` items behind it in the recipe; `stock(ore, n, take, turn, count, had)` is a
  phase conveyor with n of it. So the `Rule` of GenAutoSpot should know `kinds`; the ore of item i is then `Ore{i, kinds - 1 - i}`.
- **Two spots**, as in AutoSpot: `Link{fresh, item, n, odd, had, far}` and `Tail{fresh, item, n, r, h, from, side}`. New is `side`, the one the link
  comes from (`GenPhaseEnd.open_but(side)`): silicon only had the south, the other recipes' prints have all four.
- **The credit of a line** `h` for a Tail has the same meaning as for a Head: what the line has given less what it owes, in steps of work.
- **The first block of a line** is `Lip = Onto{fast} | Thru{far}`, one for each item of the list of lines.
- I leave GenAutoSpot, GenAutoPlan and GenAutoState to you, with those two spots in them, and port AutoTies, AutoPhase, AutoHop, AutoExit, AutoThru,
  AutoIntake and the phase parts of AutoTie, AutoMorn, AutoStart and AutoKeep on top of them.

## Verdicts
Seen with `--verdict` (ALL PROOFS CHECK) on the text that is there: GenMoves, GenLuck, GenPhaseEnd, GenPhaseLink, GenPhaseDoor.
Quick check only: GenPhaseLag.
