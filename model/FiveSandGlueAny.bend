import Base
import ./AnyUp.bend as Up
import ./FiveAny.bend as An
import ./FiveSandGlueJoin.bend as J
import ./FiveSeam.bend as Sm
import ./FiveBelt.bend as G
import ./Table.bend as Tb

# The claim for the print with five smelters, with the sand half put in: only the coal half is left open.
# Coal: what it keeps. room: the parts of lag it still has in hand. cs, cv, ct: its laws for the start, a visit and a turn.
# The ticks dd that sand leaves to coal are 0 here, as FiveSeam.Bounds asks for 1230.
def five_with_coal(~Coal: Sm.Spot -> Data, ~room: Sm.Spot -> Nat, ~cs: J.CoalStart(~Coal, ~room), ~cv: J.CoalVisit(~Coal, ~room, ~0n), ~ct: J.CoalTurn(~Coal, ~room, ~0n)) -> Up.AnyUp(G.five(), Tb.rate(150n)):
  An.five_from(~(x => J.Half(~Coal, ~room, ~0n, x)), ~(x => J.Half(~Coal, ~room, ~0n, x)), ~(ev => x => J.Fine(~Coal, ~room, ~0n, ev, x)),
    ~(f => m => owed => h => p => fed => J.half_starts(~Coal, ~room, ~0n, ~cs, f, m, owed, h, p, fed)),
    ~(f => m => owed => h => p => fed => J.half_starts(~Coal, ~room, ~0n, ~cs, f, m, owed, h, p, fed)),
    ~(x => ev => p => c => s => v => J.both_visits(~Coal, ~room, ~0n, ~cv, x, ev, p, c, s, v)),
    ~(x => ev => p => s => v => g => J.half_visits(~Coal, ~room, ~0n, x, ev, p, s, v, g)),
    ~(x => h => p => i => t => J.half_turns(~Coal, ~room, ~0n, ~ct, x, h, p, i, t)),
    ~(x => h => p => i => t => J.half_turns(~Coal, ~room, ~0n, ~ct, x, h, p, i, t)),
    x => p => s => J.half_bounds(~Coal, ~room, ~0n, x, p, s), x => p => s => J.half_bounds(~Coal, ~room, ~0n, x, p, s))
