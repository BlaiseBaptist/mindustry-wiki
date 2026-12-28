PAUSED, unfinished: session "shared", branch claude/bend-flow

# Flow: a print whose every smelter is needed touches

The goal, From(21, 18) and From(41, 28) with no argument left, is NOT reached. S = SharedSize, C = Chain, L = Law, PF = PortFacts.
model/Chain.bend is brought in unchanged from claude/bend-chain 8ee8a43. tests/model/flow.bend is not written.
`From(u, a)` and `units` are stated in model/Flow.bend with the text of Top and Final on claude/bend-rate (f0ccb2f).

## The flow fact that I hold to be right
If every smelter of a print that works is needed (All_needed: 10 (smelters - 1) + 1 <= units of one copy's share), each smelter touches
two free tiles, or one that touches another free tile, or one in a corner of the box that also touches another smelter (`all_settled`).
S.touches is not the right form: one unset unloader can be the outlet and feed its smelter out of another. Links need no exception.
Proved: `settle_all`, that each smelter is settled or the print has the leak below, for a print that is not C.crossed and has no smelter
that is not a maker. Not proved: that a print with the leak, or a crossed one, cannot work.

## Results
| u, a | how sure |
|---|---|
| From(31, 24) | proved in Bend: `from_four`, open arguments NoLeak, NoCross, Last |
| From(21, 18) | computer-checked as `from_three`, open arguments NoLeak, NoCross; that text is not in model/Flow.bend, see below |
| From(41, 28) | unfinished: `from_five` has not checked |
| 4, 5, 6 smelters or more for 3, 4, 5 powered: 18, 24, 28 tiles | proved: `more_three`, `more_four`, `more_five`, no open argument |

Open arguments, each only for prints that need all their smelters:
- NoLeak: no smelter has as its only neighbour, but for smelters and nodes, an unloader that lets coal and sand and stands on an outlet.
  By hand: raw items would leave through the outlet. A proof has to follow the unloader and the belt outside step by step.
- NoCross: no inlet above 11 a second on a phase conveyor linked to the place two tiles outside it (C.crossed).
- Last: none of the ten drawings S.left_22 works.

## The ten drawings that remain, for session strips
Four smelters in 11 x 2, left columns 0 3 5 8, 0 3 5 9, 0 3 6 9, 0 4 6 9, 1 4 6 9, and the same five turned to 2 x 11.
With `all_settled` the scan of the even areas leaves nothing for 3 and 5 smelters and these ten for 4 (checked in Bend, and in Python).

## Where to go on
- explore/shared/flow-next.txt: the end of model/Flow.bend, rewritten so that 5 smelters split into even and odd areas (on all five areas
  at once the kernel runs out of fuel). It does NOT check: the last run stopped at `m (consumed more than once)` in `from_three`;
  the binder `m =>` in the closures probably has to be `+m =>`. After that from_three, from_four and from_five are to be checked again.
- Then NoLeak and NoCross in model/Flow.bend, then Last.
- On claude/bend-rate lit_ovens, lit_plant and powered moved from Final to Yield; model/Chain.bend imports them from Final and fails there.

## Verdicts seen
model/Flow.bend: ALL PROOFS CHECK (89 s), run on this text under another file name beside the same modules; not run again in this tree.
Not run again at the end: model/SharedSize.bend, model/Chain.bend and their tests. LAWS.bend and Serving.bend print SOME PROOFS FAIL alone.
