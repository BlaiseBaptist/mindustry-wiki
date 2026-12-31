import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressExit.bend as E
import ./PressOne.bend as P
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PressSplit.bend as X
import ./PressSums.bend as S
import ./Timing.bend as T
import ./PressPair.bend as Q
import ./PressRank.bend as Ra
import ./PressTrio.bend as Tr
import ./PressPick.bend as Pi

# Whether the unloader of the three-press print finds a coal or a graphite it can move, and
# how it sees its neighbours then. Written by explore/graphite/proof/tries.py and pre.py.


# The sorter, press B and press C as the unloader keeps them, in any order.
def partners(+o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat) -> +List<B.Partner>:
  Ra.three(o, B.Partner, B.Partner{5n, Game.South{}, us}, B.Partner{1n, Game.West{}, ux}, B.Partner{2n, Game.East{}, uy})


def coal_table(o: Ra.Order3, gb: Bool, gc: Bool, tb: Bool, tc: Bool, +s1: Nat, +d1: Game.Rot, +k1: Nat, +l1: Nat, +s2: Nat, +d2: Game.Rot, +k2: Nat, +l2: Nat, +s3: Nat, +d3: Game.Rot, +k3: Nat, +l3: Nat) -> {B.distinct(Ra.three(o, B.Stat, B.Stat{s1, d1, k1, l1, False{}, tb || tc}, B.Stat{s2, d2, k2, l2, gb, tb}, B.Stat{s3, d3, k3, l3, gc, tc}), False{}, False{}) == (tb || tc) && (gb || gc) : Bool}:
  match o gb gc tb tc:
    case Ra.XYZ{} True{} True{} True{} True{}:
      {==}
    case Ra.XYZ{} True{} True{} True{} False{}:
      {==}
    case Ra.XYZ{} True{} True{} False{} True{}:
      {==}
    case Ra.XYZ{} True{} True{} False{} False{}:
      {==}
    case Ra.XYZ{} True{} False{} True{} True{}:
      {==}
    case Ra.XYZ{} True{} False{} True{} False{}:
      {==}
    case Ra.XYZ{} True{} False{} False{} True{}:
      {==}
    case Ra.XYZ{} True{} False{} False{} False{}:
      {==}
    case Ra.XYZ{} False{} True{} True{} True{}:
      {==}
    case Ra.XYZ{} False{} True{} True{} False{}:
      {==}
    case Ra.XYZ{} False{} True{} False{} True{}:
      {==}
    case Ra.XYZ{} False{} True{} False{} False{}:
      {==}
    case Ra.XYZ{} False{} False{} True{} True{}:
      {==}
    case Ra.XYZ{} False{} False{} True{} False{}:
      {==}
    case Ra.XYZ{} False{} False{} False{} True{}:
      {==}
    case Ra.XYZ{} False{} False{} False{} False{}:
      {==}
    case Ra.XZY{} True{} True{} True{} True{}:
      {==}
    case Ra.XZY{} True{} True{} True{} False{}:
      {==}
    case Ra.XZY{} True{} True{} False{} True{}:
      {==}
    case Ra.XZY{} True{} True{} False{} False{}:
      {==}
    case Ra.XZY{} True{} False{} True{} True{}:
      {==}
    case Ra.XZY{} True{} False{} True{} False{}:
      {==}
    case Ra.XZY{} True{} False{} False{} True{}:
      {==}
    case Ra.XZY{} True{} False{} False{} False{}:
      {==}
    case Ra.XZY{} False{} True{} True{} True{}:
      {==}
    case Ra.XZY{} False{} True{} True{} False{}:
      {==}
    case Ra.XZY{} False{} True{} False{} True{}:
      {==}
    case Ra.XZY{} False{} True{} False{} False{}:
      {==}
    case Ra.XZY{} False{} False{} True{} True{}:
      {==}
    case Ra.XZY{} False{} False{} True{} False{}:
      {==}
    case Ra.XZY{} False{} False{} False{} True{}:
      {==}
    case Ra.XZY{} False{} False{} False{} False{}:
      {==}
    case Ra.YXZ{} True{} True{} True{} True{}:
      {==}
    case Ra.YXZ{} True{} True{} True{} False{}:
      {==}
    case Ra.YXZ{} True{} True{} False{} True{}:
      {==}
    case Ra.YXZ{} True{} True{} False{} False{}:
      {==}
    case Ra.YXZ{} True{} False{} True{} True{}:
      {==}
    case Ra.YXZ{} True{} False{} True{} False{}:
      {==}
    case Ra.YXZ{} True{} False{} False{} True{}:
      {==}
    case Ra.YXZ{} True{} False{} False{} False{}:
      {==}
    case Ra.YXZ{} False{} True{} True{} True{}:
      {==}
    case Ra.YXZ{} False{} True{} True{} False{}:
      {==}
    case Ra.YXZ{} False{} True{} False{} True{}:
      {==}
    case Ra.YXZ{} False{} True{} False{} False{}:
      {==}
    case Ra.YXZ{} False{} False{} True{} True{}:
      {==}
    case Ra.YXZ{} False{} False{} True{} False{}:
      {==}
    case Ra.YXZ{} False{} False{} False{} True{}:
      {==}
    case Ra.YXZ{} False{} False{} False{} False{}:
      {==}
    case Ra.YZX{} True{} True{} True{} True{}:
      {==}
    case Ra.YZX{} True{} True{} True{} False{}:
      {==}
    case Ra.YZX{} True{} True{} False{} True{}:
      {==}
    case Ra.YZX{} True{} True{} False{} False{}:
      {==}
    case Ra.YZX{} True{} False{} True{} True{}:
      {==}
    case Ra.YZX{} True{} False{} True{} False{}:
      {==}
    case Ra.YZX{} True{} False{} False{} True{}:
      {==}
    case Ra.YZX{} True{} False{} False{} False{}:
      {==}
    case Ra.YZX{} False{} True{} True{} True{}:
      {==}
    case Ra.YZX{} False{} True{} True{} False{}:
      {==}
    case Ra.YZX{} False{} True{} False{} True{}:
      {==}
    case Ra.YZX{} False{} True{} False{} False{}:
      {==}
    case Ra.YZX{} False{} False{} True{} True{}:
      {==}
    case Ra.YZX{} False{} False{} True{} False{}:
      {==}
    case Ra.YZX{} False{} False{} False{} True{}:
      {==}
    case Ra.YZX{} False{} False{} False{} False{}:
      {==}
    case Ra.ZXY{} True{} True{} True{} True{}:
      {==}
    case Ra.ZXY{} True{} True{} True{} False{}:
      {==}
    case Ra.ZXY{} True{} True{} False{} True{}:
      {==}
    case Ra.ZXY{} True{} True{} False{} False{}:
      {==}
    case Ra.ZXY{} True{} False{} True{} True{}:
      {==}
    case Ra.ZXY{} True{} False{} True{} False{}:
      {==}
    case Ra.ZXY{} True{} False{} False{} True{}:
      {==}
    case Ra.ZXY{} True{} False{} False{} False{}:
      {==}
    case Ra.ZXY{} False{} True{} True{} True{}:
      {==}
    case Ra.ZXY{} False{} True{} True{} False{}:
      {==}
    case Ra.ZXY{} False{} True{} False{} True{}:
      {==}
    case Ra.ZXY{} False{} True{} False{} False{}:
      {==}
    case Ra.ZXY{} False{} False{} True{} True{}:
      {==}
    case Ra.ZXY{} False{} False{} True{} False{}:
      {==}
    case Ra.ZXY{} False{} False{} False{} True{}:
      {==}
    case Ra.ZXY{} False{} False{} False{} False{}:
      {==}
    case Ra.ZYX{} True{} True{} True{} True{}:
      {==}
    case Ra.ZYX{} True{} True{} True{} False{}:
      {==}
    case Ra.ZYX{} True{} True{} False{} True{}:
      {==}
    case Ra.ZYX{} True{} True{} False{} False{}:
      {==}
    case Ra.ZYX{} True{} False{} True{} True{}:
      {==}
    case Ra.ZYX{} True{} False{} True{} False{}:
      {==}
    case Ra.ZYX{} True{} False{} False{} True{}:
      {==}
    case Ra.ZYX{} True{} False{} False{} False{}:
      {==}
    case Ra.ZYX{} False{} True{} True{} True{}:
      {==}
    case Ra.ZYX{} False{} True{} True{} False{}:
      {==}
    case Ra.ZYX{} False{} True{} False{} True{}:
      {==}
    case Ra.ZYX{} False{} True{} False{} False{}:
      {==}
    case Ra.ZYX{} False{} False{} True{} True{}:
      {==}
    case Ra.ZYX{} False{} False{} True{} False{}:
      {==}
    case Ra.ZYX{} False{} False{} False{} True{}:
      {==}
    case Ra.ZYX{} False{} False{} False{} False{}:
      {==}

def made_table(o: Ra.Order3, gb: Bool, gc: Bool, ts: Bool, +s1: Nat, +d1: Game.Rot, +k1: Nat, +l1: Nat, +s2: Nat, +d2: Game.Rot, +k2: Nat, +l2: Nat, +s3: Nat, +d3: Game.Rot, +k3: Nat, +l3: Nat) -> {B.distinct(Ra.three(o, B.Stat, B.Stat{s1, d1, k1, l1, False{}, ts}, B.Stat{s2, d2, k2, l2, gb, False{}}, B.Stat{s3, d3, k3, l3, gc, False{}}), False{}, False{}) == ts && (gb || gc) : Bool}:
  match o gb gc ts:
    case Ra.XYZ{} True{} True{} True{}:
      {==}
    case Ra.XYZ{} True{} True{} False{}:
      {==}
    case Ra.XYZ{} True{} False{} True{}:
      {==}
    case Ra.XYZ{} True{} False{} False{}:
      {==}
    case Ra.XYZ{} False{} True{} True{}:
      {==}
    case Ra.XYZ{} False{} True{} False{}:
      {==}
    case Ra.XYZ{} False{} False{} True{}:
      {==}
    case Ra.XYZ{} False{} False{} False{}:
      {==}
    case Ra.XZY{} True{} True{} True{}:
      {==}
    case Ra.XZY{} True{} True{} False{}:
      {==}
    case Ra.XZY{} True{} False{} True{}:
      {==}
    case Ra.XZY{} True{} False{} False{}:
      {==}
    case Ra.XZY{} False{} True{} True{}:
      {==}
    case Ra.XZY{} False{} True{} False{}:
      {==}
    case Ra.XZY{} False{} False{} True{}:
      {==}
    case Ra.XZY{} False{} False{} False{}:
      {==}
    case Ra.YXZ{} True{} True{} True{}:
      {==}
    case Ra.YXZ{} True{} True{} False{}:
      {==}
    case Ra.YXZ{} True{} False{} True{}:
      {==}
    case Ra.YXZ{} True{} False{} False{}:
      {==}
    case Ra.YXZ{} False{} True{} True{}:
      {==}
    case Ra.YXZ{} False{} True{} False{}:
      {==}
    case Ra.YXZ{} False{} False{} True{}:
      {==}
    case Ra.YXZ{} False{} False{} False{}:
      {==}
    case Ra.YZX{} True{} True{} True{}:
      {==}
    case Ra.YZX{} True{} True{} False{}:
      {==}
    case Ra.YZX{} True{} False{} True{}:
      {==}
    case Ra.YZX{} True{} False{} False{}:
      {==}
    case Ra.YZX{} False{} True{} True{}:
      {==}
    case Ra.YZX{} False{} True{} False{}:
      {==}
    case Ra.YZX{} False{} False{} True{}:
      {==}
    case Ra.YZX{} False{} False{} False{}:
      {==}
    case Ra.ZXY{} True{} True{} True{}:
      {==}
    case Ra.ZXY{} True{} True{} False{}:
      {==}
    case Ra.ZXY{} True{} False{} True{}:
      {==}
    case Ra.ZXY{} True{} False{} False{}:
      {==}
    case Ra.ZXY{} False{} True{} True{}:
      {==}
    case Ra.ZXY{} False{} True{} False{}:
      {==}
    case Ra.ZXY{} False{} False{} True{}:
      {==}
    case Ra.ZXY{} False{} False{} False{}:
      {==}
    case Ra.ZYX{} True{} True{} True{}:
      {==}
    case Ra.ZYX{} True{} True{} False{}:
      {==}
    case Ra.ZYX{} True{} False{} True{}:
      {==}
    case Ra.ZYX{} True{} False{} False{}:
      {==}
    case Ra.ZYX{} False{} True{} True{}:
      {==}
    case Ra.ZYX{} False{} True{} False{}:
      {==}
    case Ra.ZYX{} False{} False{} True{}:
      {==}
    case Ra.ZYX{} False{} False{} False{}:
      {==}

def taken_guard(b: Bool, +c: G.Cell) -> {G.taken(G.guard(b, c)) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def coal_seen(o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 1n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{5n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}), Game.South{}, B.plain(6n), 1n)}, B.Stat{1n, Game.West{}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1)))}, B.Stat{2n, Game.East{}, uy, Nat.mul(3n, a2), Bool.not(Nat.is_eq(a2, 0n)), G.taken(G.guard(Tr.room(a2), Q.oven(1n+a2, m2, p2, t2)))}) : +List<B.Stat>}:
  match o:
    case Ra.XYZ{}:
      {==}
    case Ra.XZY{}:
      {==}
    case Ra.YXZ{}:
      {==}
    case Ra.YZX{}:
      {==}
    case Ra.ZXY{}:
      {==}
    case Ra.ZYX{}:
      {==}

def coal_stats(+o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 1n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.room(a1) || Tr.room(a2)}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2)) : +List<B.Stat>}:
  %Tr.takes_coal(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9) : {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 1n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, _}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2)) : +List<B.Stat>}
  %taken_guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1)) : {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 1n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{5n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}), Game.South{}, B.plain(6n), 1n)}, B.Stat{1n, Game.West{}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), _}, Pi.holds(2n, Game.East{}, uy, a2)) : +List<B.Stat>}
  %taken_guard(Tr.room(a2), Q.oven(1n+a2, m2, p2, t2)) : {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 1n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{5n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}), Game.South{}, B.plain(6n), 1n)}, B.Stat{1n, Game.West{}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1)))}, B.Stat{2n, Game.East{}, uy, Nat.mul(3n, a2), Bool.not(Nat.is_eq(a2, 0n)), _}) : +List<B.Stat>}
  coal_seen(o, us, ux, uy, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)

def made_seen(o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 0n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{5n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}), Game.South{}, B.plain(6n), 0n)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2)) : +List<B.Stat>}:
  match o:
    case Ra.XYZ{}:
      {==}
    case Ra.XZY{}:
      {==}
    case Ra.YXZ{}:
      {==}
    case Ra.YZX{}:
      {==}
    case Ra.ZXY{}:
      {==}
    case Ra.ZYX{}:
      {==}

def made_stats(+o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 0n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.roomy(v, low8)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2)) : +List<B.Stat>}:
  %Tr.takes_made(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9) : {G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 0n, G.Grain{30n, 10n, 3n}) == Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, _}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2)) : +List<B.Stat>}
  made_seen(o, us, ux, uy, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)

# ---- What a try comes to ----

def can_coal(+a1: Nat, +a2: Nat) -> Bool:
  (Tr.room(a1) || Tr.room(a2)) && (Bool.not(Nat.is_eq(a1, 0n)) || Bool.not(Nat.is_eq(a2, 0n)))

def can_made(+v: P.Ride, +low8: U32, +m1: Nat, +m2: Nat) -> Bool:
  Tr.roomy(v, low8) && (Bool.not(Nat.is_eq(m1, 0n)) || Bool.not(Nat.is_eq(m2, 0n)))

def coal_try(+o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.try(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 1n, G.Grain{30n, 10n, 3n}) == G.chosen(can_coal(a1, a2), 1n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.room(a1) || Tr.room(a2)}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2))) : Maybe<&2, G.Chosen>}:
  %Equal.sym(+List<B.Stat>, G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 1n, G.Grain{30n, 10n, 3n}), Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.room(a1) || Tr.room(a2)}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2)), coal_stats(o, us, ux, uy, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) : {G.chosen(B.distinct(_, False{}, False{}), 1n, _) == G.chosen(can_coal(a1, a2), 1n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.room(a1) || Tr.room(a2)}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2))) : Maybe<&2, G.Chosen>}
  %Equal.sym(Bool, B.distinct(Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.room(a1) || Tr.room(a2)}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2)), False{}, False{}), can_coal(a1, a2), coal_table(o, Bool.not(Nat.is_eq(a1, 0n)), Bool.not(Nat.is_eq(a2, 0n)), Tr.room(a1), Tr.room(a2), 5n, Game.South{}, us, 0n, 1n, Game.West{}, ux, Nat.mul(3n, a1), 2n, Game.East{}, uy, Nat.mul(3n, a2))) :
    {G.chosen(_, 1n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.room(a1) || Tr.room(a2)}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2))) == G.chosen(can_coal(a1, a2), 1n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.room(a1) || Tr.room(a2)}, Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, a2))) : Maybe<&2, G.Chosen>}
  {==}

def made_try(+o: Ra.Order3, +us: Nat, +ux: Nat, +uy: Nat, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.try(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 0n, G.Grain{30n, 10n, 3n}) == G.chosen(can_made(v, low8, m1, m2), 0n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.roomy(v, low8)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2))) : Maybe<&2, G.Chosen>}:
  %Equal.sym(+List<B.Stat>, G.stats(partners(o, us, ux, uy), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), 6n, 0n, G.Grain{30n, 10n, 3n}), Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.roomy(v, low8)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2)), made_stats(o, us, ux, uy, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) : {G.chosen(B.distinct(_, False{}, False{}), 0n, _) == G.chosen(can_made(v, low8, m1, m2), 0n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.roomy(v, low8)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2))) : Maybe<&2, G.Chosen>}
  %Equal.sym(Bool, B.distinct(Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.roomy(v, low8)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2)), False{}, False{}), can_made(v, low8, m1, m2), made_table(o, Bool.not(Nat.is_eq(m1, 0n)), Bool.not(Nat.is_eq(m2, 0n)), Tr.roomy(v, low8), 5n, Game.South{}, us, 0n, 1n, Game.West{}, ux, Nat.mul(3n, m1), 2n, Game.East{}, uy, Nat.mul(3n, m2))) :
    {G.chosen(_, 0n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.roomy(v, low8)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2))) == G.chosen(can_made(v, low8, m1, m2), 0n, Ra.three(o, B.Stat, B.Stat{5n, Game.South{}, us, 0n, False{}, Tr.roomy(v, low8)}, Pi.made(1n, Game.West{}, ux, m1), Pi.made(2n, Game.East{}, uy, m2))) : Maybe<&2, G.Chosen>}
  {==}

