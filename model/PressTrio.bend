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

# The print of 8 by 2 for three graphite presses, and what its second sorter takes.
# Written by explore/graphite/proof/pre.py from trio.src.
#
# 0, 1, 2: the presses A, B, C from left to right. 3: the sorter between A and B, which shares
# out the coal of belt 7 above it. 4: the belt out below it. 5: the sorter between B and C, 6: the
# unloader above it. 8: the belt outside that takes the graphite the unloader sends down through
# 5. 9: the belt outside that would bring the coal (always empty). 10, 11 take the graphite.
# Both sorters are set to graphite. Any order of updates and of neighbours, both timings.


def around1() -> B.Four:
  B.Four{Some{1n}, Some{7n}, Some{0n}, Some{4n}}

def around2() -> B.Four:
  B.Four{Some{2n}, Some{6n}, Some{1n}, Some{8n}}

def unit_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      2097152
    case M.Nominal{}:
      11

def due_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      11439011
    case M.Nominal{}:
      60

def parts3(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool) -> +List<G.Part>:
  [G.Oven{True{}, False{}, C.gain(t), C.full(t), wa}, G.Oven{True{}, False{}, C.gain(t), C.full(t), wb}, G.Oven{True{}, False{}, C.gain(t), C.full(t), wc},
    G.Gate{B.Sort{}, Some{0n}, around1()}, G.Track{s, False{}, Game.South{}, Some{10n}, False{}}, G.Gate{B.Sort{}, Some{0n}, around2()},
    G.Lifter{None{}, 2n, G.Grain{30n, 10n, 3n}, unit_of(t), due_of(t)}, G.Track{sf, False{}, Game.South{}, Some{3n}, False{}}, G.Track{s, False{}, Game.South{}, Some{11n}, False{}},
    G.Track{s, False{}, Game.South{}, f9, al}, G.Sink{0n}, G.Sink{0n}]

def cells3(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> +List<G.Cell>:
  [Q.oven(a0, m0, p0, t0), Q.oven(a1, m1, p1, t1), Q.oven(a2, m2, p2, t2), G.Flips{False{}, False{}, False{}, b}, Q.belt(0n, u, low4, n4), G.Flips{False{}, False{}, False{}, b2}, G.Lift{tm, last, ps},
    Q.belt(1n, r, low7, n7), Q.belt(0n, v, low8, n8), G.Belt{G.Empty{}, M.one(), n9}, G.Still{}, G.Still{}]

def room(+a: Nat) -> Bool:
  Nat.is_lt(a, 10n)

# ---- What the second sorter takes from the unloader ----


# x, y: whether the press on either side has room; h, k: what it holds then.
def side_table(x: Bool, y: Bool, d: Bool, z: Bool, +h: G.Cell, +k: G.Cell) -> {B.going(B.plan(B.Sort{}, False{}, Game.South{}, d, G.taken(G.guard(x, h)), G.taken(G.guard(y, k)), B.Sides{False{}, False{}, False{}, z})) == x || y : Bool}:
  match x y d z:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      {==}

# Coal: if press B or press C has room.
def takes_coal(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.accepts(3n, parts3(t, wa, wb, wc, s, sf, f9, al), cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}, G.part_at(parts3(t, wa, wb, wc, s, sf, f9, al), Some{5n}), G.cell_at(cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}), Game.South{}, B.plain(6n), 1n) == room(a1) || room(a2) : Bool}:
  side_table(room(a1), room(a2), G.accepts(2n, parts3(t, wa, wb, wc, s, sf, f9, al), cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{8n}, G.part_at(parts3(t, wa, wb, wc, s, sf, f9, al), Some{8n}), G.cell_at(cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{8n}), Game.South{}, B.onward(Some{5n}, B.Sort{}, B.plain(6n)), 1n), b2, Q.oven(1n+a1, m1, p1, t1), Q.oven(1n+a2, m2, p2, t2))

# Graphite: if the belt behind it has room.
def roomy(+v: P.Ride, +low: U32) -> Bool:
  Q.lets_in(v, U32.is_le(M.gap(), low))

def down_table(d: Bool, x: Bool, y: Bool, z: Bool) -> {B.going(B.plan(B.Sort{}, True{}, Game.South{}, d, x, y, B.Sides{False{}, False{}, False{}, z})) == d : Bool}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def down_open(c: Bool, +x: U32, +low: U32) -> {B.going(B.or_front(B.Stay{}, G.taken(G.belt_in(c && True{}, G.One{0n, x}, 0n, 0, low)), Game.South{})) == c : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def down_open2(c: Bool, +x: U32, +y: U32, +low: U32) -> {B.going(B.or_front(B.Stay{}, G.taken(G.belt_in(c && True{}, G.Two{0n, x, 0n, y}, 0n, 0, low)), Game.South{})) == c : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def down_shut(c: Bool, +x: U32, +y: U32, +z: U32, +low: U32) -> {B.going(B.or_front(B.Stay{}, G.taken(G.belt_in(c && True{}, G.Three{0n, x, 0n, y, 0n, z}, 0n, 0, low)), Game.South{})) == False{} : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def takes_made(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.accepts(3n, parts3(t, wa, wb, wc, s, sf, f9, al), cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}, G.part_at(parts3(t, wa, wb, wc, s, sf, f9, al), Some{5n}), G.cell_at(cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}), Game.South{}, B.plain(6n), 0n) == roomy(v, low8) : Bool}:
  match v:
    case P.R0{}:
      {==}
    case P.R1{+x1}:
      down_open(U32.is_le(M.gap(), low8), x1, low8)
    case P.R2{+x1, +x2}:
      down_open2(U32.is_le(M.gap(), low8), x1, x2, low8)
    case P.R3{+x1, +x2, +x3}:
      down_shut(U32.is_le(M.gap(), low8), x1, x2, x3, low8)
