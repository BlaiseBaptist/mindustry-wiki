import Base
import ./AnyUp.bend as Up
import ./FiveAny.bend as An
import ./FiveBelt.bend as G
import ./FiveSandGlueJoin.bend as J
import ./FiveSeam.bend as Sm
import ./Table.bend as Tb

# The claim for the print with five smelters, with the sand half put in: only the coal half is left open.
# Coal: what it keeps. room: the parts of lag it still has in hand. dd: ticks that sand leaves to coal on top of FiveSand's 1025, any number.
# cs, cv, ct: its laws for the start, a visit and a turn. The smelters are never more than 1230 + dd ticks behind.
def five_with_coal(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~dd: Nat, ~cs: J.CoalStart(~Coal, ~room), ~cv: J.CoalVisit(~Coal, ~room, ~dd), ~ct: J.CoalTurn(~Coal, ~room, ~dd)) -> Up.AnyUp(G.five(), Tb.rate(150n)):
  An.five_from(~(x => J.Half(~Coal, ~room, ~dd, x)), ~(x => J.Half(~Coal, ~room, ~dd, x)), ~(ev => x => J.Fine(~Coal, ~room, ~dd, ev, x)),
    ~(f => m => owed => h => p => fed => J.half_starts(~Coal, ~room, ~dd, ~cs, f, m, owed, h, p, fed)),
    ~(f => m => owed => h => p => fed => J.half_starts(~Coal, ~room, ~dd, ~cs, f, m, owed, h, p, fed)),
    ~(x => ev => p => c => s => v => J.both_visits(~Coal, ~room, ~dd, ~cv, x, ev, p, c, s, v)),
    ~(x => ev => p => s => v => g => J.half_visits(~Coal, ~room, ~dd, x, ev, p, s, v, g)),
    ~(x => h => p => i => t => J.half_turns(~Coal, ~room, ~dd, ~ct, x, h, p, i, t)),
    ~(x => h => p => i => t => J.half_turns(~Coal, ~room, ~dd, ~ct, x, h, p, i, t)),
    Nat.add(1230n, dd), {==},
    x => p => s => J.half_bounds(~Coal, ~room, ~dd, x, p, s), x => p => s => J.half_bounds(~Coal, ~room, ~dd, x, p, s))
