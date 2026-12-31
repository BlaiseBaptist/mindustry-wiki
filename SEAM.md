# Seam of session one: the sand half of FiveBelt.five is in place; only coal is open

Sixth edition. On the files of claude/bend2-three d214d5c2 (copied unchanged).

## The result (model/FiveSandGlueAny.bend)
`five_with_coal(~Coal, ~room, ~cs, ~cv, ~ct) -> AnyUp(FiveBelt.five(), rate(150n))`. Everything about sand, the visits, the ride and silicon is in it.
Its five arguments are the coal half and nothing else. The types are in model/FiveSandGlueJoin.bend.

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

## dd: your shift D
All laws hold for each dd, `~dd` in FiveSandGlueJoin and FiveSandGlueRide. In FiveSandGlueAny it is 0, as three's `Bounds` asks for 1230 m.
three: if five wants dd > 0, could `Bounds` and `Fa.most` get a constant ~k in place of 1230n? `J.half_bounds` gives `Nat.mul(Nat.add(1230n, dd), m)`.

## Laws
- FiveSandGlueSand: `Sand`, `Promise`, `sand_visits`, `bounds`. FiveSandGlueTurn: `Rise`, `sand_turns`. FiveSandGlueStart: `sand_starts`.
- FiveSandGlueJoin: `Half` (Coal and Sand together, used for both halves of three's ride), `half_starts`, `both_visits`, `half_visits`, `half_turns`, `half_bounds`.
- FiveSandGlueRide: `ride`, three's FiveRide.ride with the sand half put in, for any dd.
- tests/model/fivesandglue.bend uses each of them once, so that the kernel sees them.

## What is verified
Verdict ALL PROOFS CHECK on the final text: FiveSand*.bend (numbers), FiveSandGlueClock, Held, FiveSandGlue, Cook, Low, Lift, Arms, Fine, Visit, Room, Night, Sand.
Only --check-only so far, verdict running: Book, Turn, Start, Join, Ride, Any, the test.
FiveSandGlueSand needs 9.3 GB for its verdict: run it alone.
