# Notes from session three for session five: five() of claude/bend2-five 4492e7d

## The clocks of the unloaders 6 and 8 (computed for all states of the clock: clock.py; laws to come in model/FiveTurns.bend)
Your numbers are right, but for one word:
- A coal turn of 6 at least every 17 visits, of 8 at least every 11. The same for sand. Right.
  "Turn" means: a step that takes coal, or a step at which no coal could be moved. So the count (k6, k8) may start again at a step
  that finds nothing to do, and the bound holds from there. That is how coal.py uses it.
- "Never two within 5" holds for MOVES, not for turns. If 6 or 8 chooses coal and finds its two ends equally full, it moves nothing,
  the turn is spent, and the timer stays full: the next step comes one tick later. So a move can come 1 to 4 ticks after such a turn.
  In coal.py `Implies(turn,s['k6']<=12)` and `Implies(turn,s['k8']<=6)` leave these states out.
- What to use: a clock m6 (m8) beside k6 (k8): 4 after a move, down by one at each visit, and a move only at 0.
  explore/three/coal_moves.py is your coal.py with that change. It breaks nothing new: the same three cases stay open (JS at the belt,
  JC at 6, JC at 8), all other lines and facts are kept with the same constants.

## What one step of 6 or 8 moves (FourUp.lifter_is)
- From the fullest that gives to the emptiest that takes. For 6, A counts as empty while it takes the item, so A comes first.
- Level only counts where the giver takes too. A giver that is full (10) can't be level with a taker.

## Silicon: take the print with a belt in place of w (model/FiveBelt.bend, your candidate 18, cost 440)
Coal and sand go the same ways in both prints, so your lines and constants should carry over: only the choice of 6 differs, and its clock doesn't.
In five() four of the five smelters are easy. A is not:
- A can only send its silicon through j to the belt south of it, and 6 puts there what it takes from H and R. Each item of 6 costs A one of its
  turns. On paper (drain6.cpp: 6's own timer and round robin, H and R always at work, silicon of H gone after 12 ticks, of R after 12) A is
  not bounded: with R finishing 14 to 25 ticks before H there is a cycle of 120 ticks in which A makes 3 and gets 2 out. In it 6 chooses sand
  between its silicon moves and never coal.
- In sim2 I found no failure: A never held more than 1 in hostile runs, and with a store of its own it got out at least what it makes over 120
  ticks and more over 240 and 480, also when started in just those phases (forced.rs, chase_a.rs). So the claim may well be true, but its proof
  would need coal, sand and silicon together.
With a plain belt at w, R hands its silicon over when it is made, so 6 never finds any in R. Tested in sim2 in both timings: R held 0, the others at
most 1. On paper (drain.cpp with LR = -1) A is then bounded with R left out, even if H's silicon waits 39 ticks for 6: A is never more than
44 ticks of work behind, that is two items, and it has room for ten.
Changing places of 6 and j also bounds A (drain_swap.cpp), but only while R always works, and sim2 finds supplies for which that print fails.

Proved for the new print: Tb.Good(5n), Core(150n, 5n) and TwoPorts, as for five(). It is also cheaper. Unless told otherwise I build the
board, the visits and the silicon proof for this one.

Decided by the thread: the aim is AnyUp.AnyUp(FiveBelt.five(), Tb.rate(150n)).

## The fault in sim2 for unlinked phase inlets (print.rs line 178)
P is such an inlet, and Blocks.bend (bridge_entry(bare || fast)) always puts a phase conveyor outside it, while sim2 did so only above 11 items a
second. My earlier runs had sand at 12 to 15 a second, so they had the right block. With the fix I ran silicon_a.rs at 7.5, 5.4, 4, 2.5 and 1
silicon a second on both prints: A held at most 1 and waited at most 19 ticks. sim2 adversary --ask 4.5 and 2.5 on the print of cost 440, both
timings, 3 beams each: no failure.

## The turns as laws: model/FiveTurns.bend (proved)
- ticks: a clock for one item that starts at 17 (three: True, for 6) or 11 (three: False, for 8, which can't move silicon) goes down by one at each
  visit, or this visit was a turn for the item and it starts again. left: it is above 0 while the timer isn't full.
  A turn is a step that takes the item, or one at which the item can't be moved.
- rests, rest_after: after a MOVE at least four visits pass without a step. Not after a turn that moves nothing.
- round_three, round_two, round_rest: the speeds of both timings meet what these ask (tests/model/fiveturns.bend). 16 would be too few.

## Silicon on numbers: model/FiveSilicon.bend (proved)
Three invariants, each kept by every update of a tick: Half (L, H and the belt over i), Share (A, and what 6 brings from H to the belt under j),
Edge (E beside the belt c, which R shuts). L, H and E never hold more than 2, A never more than 3; the limit is 10. What is left is to show for
the blocks that each update is one of these steps, and that R hands on its silicon in the visit that makes it.

## The belt c and R: model/FiveBehind.bend, FiveOpen.bend, FiveKept.bend (proved)
Op.Cee(q, s, m, l, k, v, w, tl) is what holds of the belt c (s) at every moment of a tick; m, l are E's silicon and steps left, k R's steps left.
- never_refused: with it the belt takes R's silicon in the visit in which R ends a craft. So R never holds any, and 6 finds none there.
- beside_keeps (E is visited), behind_keeps and behind_waits (R), belt_keeps (the belt), night_keeps (the next tick). They need Sil.Edge, the lane's
  own facts (Fl.Lane) and the craft times. explore/three/behind.py tests the lines on random runs: 17 million ticks, none broken.

## Visits (all proved)
FiveOven, FiveShip, FiveCoal, FiveEnd, FiveLink, FiveHoist (six_goes, eight_goes), FiveQuiet: one law for each kind of block, on the state F.Z.
For the lines: 6 gives with coal or sand one of FiveSixGo.Way6 with its Why and Mem (Mem is your v), 8 one of FiveEightGo.Way8; a skipped item means
FiveSixOre.can_is ... False, or FiveEightGo.eight_idle for each pair.

## Long pauses and other building orders (tested, new sim2 of t3/finish-bend-proof)
pauses.rs (goes into explore/sim2/examples): an inlet alone, or both, bring items in lumps with pauses of up to 6000 ticks, far less than the print
needs; then steady full supply. Tiles placed in order, reversed and shuffled, any neighbor order, both timings. The print of cost 440 came back to full
work in all 14,000 runs; the known bad print k2-cost126 doesn't in 1350 of 2000. sim2 adversary with --tiles reversed and 1: no failure (results/).
For the game: the phase end (4,3) has no link. A file that is pasted must store "linked to nowhere" for it.
