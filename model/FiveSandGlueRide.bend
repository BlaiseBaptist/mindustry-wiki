import Base
import ./Blocks.bend as B
import ./FiveFacts.bend as Ff
import ./FiveRide.bend as Rd
import ./FiveSandGlueJoin.bend as J
import ./FiveSeam.bend as Sm
import ./ThreeRide.bend as Ri
import ./Machine.bend as M

# FiveRide.ride with the sand half put in. What is left is the coal half: Coal, room and dd, and its three laws.
def ride(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, ~cs: J.CoalStart(~Coal, ~room), ~cv: J.CoalVisit(~Coal, ~room, ~dd), ~ct: J.CoalTurn(~Coal, ~room, ~dd), +t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride,
    +i: Rd.Inv(~(x => J.Half(~Coal, ~room, ~dd, x)), ~(x => J.Half(~Coal, ~room, ~dd, x)), t, a, g, r)) ->
      Rd.Step(~(x => J.Half(~Coal, ~room, ~dd, x)), ~(x => J.Half(~Coal, ~room, ~dd, x)), t, a, g, r, Ri.next(r), Rd.labour(t, Ri.now(r)), B.silicon(Ri.now(r))):
  Rd.ride(~(x => J.Half(~Coal, ~room, ~dd, x)), ~(x => J.Half(~Coal, ~room, ~dd, x)), ~(ev => x => J.Fine(~Coal, ~room, ~dd, ev, x)),
    ~(f => m => owed => h => p => fed => J.half_starts(~Coal, ~room, ~dd, ~cs, f, m, owed, h, p, fed)),
    ~(f => m => owed => h => p => fed => J.half_starts(~Coal, ~room, ~dd, ~cs, f, m, owed, h, p, fed)),
    ~(x => ev => p => c => s => v => J.both_visits(~Coal, ~room, ~dd, ~cv, x, ev, p, c, s, v)),
    ~(x => ev => p => s => v => g => J.half_visits(~Coal, ~room, ~dd, x, ev, p, s, v, g)),
    ~(x => h => p => i => t => J.half_turns(~Coal, ~room, ~dd, ~ct, x, h, p, i, t)),
    ~(x => h => p => i => t => J.half_turns(~Coal, ~room, ~dd, ~ct, x, h, p, i, t)), t, a, g, r, i)
