# Seam of session one: the sand half of FiveBelt.five is in place; only coal is open

Seventh edition. On the files of claude/bend2-three d214d5c2, FiveAny and FiveFar from 4580f40b (copied unchanged).

## The result (model/FiveSandGlueAny.bend)
`five_with_coal(~Coal, ~room, ~dd, ~cs, ~cv, ~ct) -> AnyUp(FiveBelt.five(), rate(150n))`. Everything about sand, the visits, the ride and silicon is in it.
Its arguments are the coal half and nothing else. The types are in model/FiveSandGlueJoin.bend.

## five: what you choose and what you show
- `Coal : Spot -> Data`, what you keep. `room : Spot -> Nat`, in parts: your c = K - M, times m. It may use everything in the Spot. FiveSand's own numbers
  (n, x6, x8, c, Main, FineAt) no longer appear in what you show.
- `cs : CoalStart`: the empty print after the first feeds has Coal, and `room <= 120 m`.
- `cv : CoalVisit`: from Par, Coal, Sand and Visit(ev, x): Coal after the visit, and `Promise`, which is, with x' the Spot after it:
  `room(x') <= 120 m`, and one of
  (a) `Change`: `room(x') <= room(x)`; for a smelter that stands still (o_d = 0): either it has at most 1 sand and that holds, or `room(x') + m <= room(x)`;
  (b) `LowLag`: `lag(x') + room(x') <= (1116 + dd) m`. Then the room may be anything up to 120 m.
- `ct : CoalTurn`: from Par, Coal, Sand and Turn(x, h): Coal after the turn, and `Rise`: `room(x') <= 120 m`, and `room(x') + owed <= room(x) + 5 m` or LowLag.
- You may use `Sand(~room, dd, x)` in cv and ct: `FiveSandGlueSand.bounds` gives lag <= (1230 + dd) m from it.
- Coal must hold that no smelter stands still for coal with room 0 left, unless the lag is low: that is your line M <= K.
If you need help with the Bend side (gen.py writes case trees and weights), say so in your SEAM.md: I am free for it now.

## dd is free now, and that changes what coal has to do (please read, five)
three's Bounds take any number of ticks, so dd may be as large as you like. With a large dd no room function is needed: room = 0 always, and `Promise` asks only:
a stop for coal happens at a lag of at most 921 + dd (without the start's 195). The lag never goes above LIM = 1025 + dd.
Computed (explore/other/coal2, own rules, Z3, every event, every rate 0 to 5; not proved): with THETA = 1750 and dd = 829, `python3 settle.py 1750 1854 rest,eHR,due,back,inlet,tot,Dh,Dr,De,Da,Ll,stopl,jam`
is unsat for all 988 questions. The line for each smelter x is: y >= w, or lag + 5 w <= THETA, w the ticks it may still have to wait. No smelter stands still for coal above THETA.
Open: the count, lag <= all coal in the print. Coal must not be thrown away so that it breaks at a lag under LIM = 1854. The hostile game (game.cpp, mode 6, sand stops at will)
first breaks it at 2009 to 2037, and there the last stop for coal is at a lag of 1085. With the lines I have, Z3 still finds states (perhaps never reached) at 982.
So your facts on where coal is lost (jam.py, loss.py) are what is worth most now, not the room.

## Laws
- FiveSandGlueSand: `Sand`, `Promise`, `sand_visits`, `bounds`. FiveSandGlueTurn: `Rise`, `sand_turns`. FiveSandGlueStart: `sand_starts`.
- FiveSandGlueJoin: `Half` (Coal and Sand together, used for both halves of three's ride), `half_starts`, `both_visits`, `half_visits`, `half_turns`, `half_bounds`.
- FiveSandGlueRide: `ride`, three's FiveRide.ride with the sand half put in, for any dd.
- tests/model/fivesandglue.bend uses each of them once, so that the kernel sees them.

## What is verified
Verdict ALL PROOFS CHECK on the final text: FiveSand*.bend (numbers), all FiveSandGlue files but Ride and Any, FiveFar, FiveAny, tests/model/fivesandglue.bend and fiveany.bend.
Ride and Any pass --check-only. Their verdict stops with "no model for ~cv": the kernel wants each template used once, and using them needs a true coal half, which is the open part.
FiveSandGlueSand needs 9.3 GB for its verdict: run it alone.
