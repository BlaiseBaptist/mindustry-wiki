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
import ./PressDrop.bend as Dp
import ./PressPick.bend as Pi
import ./PressTries.bend as Ts

# The unloader's turn in the three-press print: it waits, rests, sells a graphite or
# carries a coal. Written by explore/graphite/proof/hoist.py and pre.py.


# What it does. BB, CC: a coal goes up from a press and falls back into it.
type Does is Data:
  Waits{}
  Rests{}
  SellB{}
  SellC{}
  BB{}
  BC{z: Bool}
  CC{}
  CB{z: Bool}

def work_of(l: Does, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> G.Work:
  match l:
    case Waits{}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}
    case Rests{}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}
    case SellB{}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, Nat.sub(m1, 1n), p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(v, 0), Q.low_of(v, low8), 0n, n9), done, M.wake(Nat.is_eq(Q.nap_of(v, n8), 60n), 8n, rest), sold, False{}, False{}}
    case SellC{}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, Nat.sub(m2, 1n), p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(v, 0), Q.low_of(v, low8), 0n, n9), done, M.wake(Nat.is_eq(Q.nap_of(v, n8), 60n), 8n, rest), sold, False{}, False{}}
    case BB{}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}
    case BC{+z}:
      G.Work{Tr.cells3(a0, m0, p0, t0, Nat.sub(a1, 1n), m1, p1, t1, 1n+a2, m2, p2, t2, b, u, low4, n4, z, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}
    case CC{}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}
    case CB{+z}:
      G.Work{Tr.cells3(a0, m0, p0, t0, 1n+a1, m1, p1, t1, Nat.sub(a2, 1n), m2, p2, t2, b, u, low4, n4, z, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def same(x: Bool, y: Bool) -> Bool:
  match x:
    case True{}:
      y
    case False{}:
      Bool.not(y)

# The second sorter turns from was, or it stays: then the giver (g) is full or the taker (c) is empty.
def shifts(+was: Bool, +z: Bool, +b2: Bool, +g: Nat, +c: Nat) -> Bool:
  (same(b2, was) && Bool.not(same(z, was))) || (same(z, b2) && (Nat.is_eq(c, 0n) || Bool.not(Tr.room(g))))

def full_ok(c: Nat, +g: Nat, +e: {Tr.room(g) == False{} : Bool}) -> Yes(Nat.is_eq(c, 0n) || Bool.not(Tr.room(g))):
  match c:
    case 0n:
      {==}
    case 1n+x:
      %Equal.sym(Bool, Tr.room(g), False{}, e) : Yes(Bool.not(_))
      {==}

def stays_ok(was: Bool, b2: Bool, +g: Nat, +c: Nat, +h: Yes(Nat.is_eq(c, 0n) || Bool.not(Tr.room(g)))) -> Yes(shifts(was, b2, b2, g, c)):
  match was b2:
    case True{} True{}:
      h
    case True{} False{}:
      h
    case False{} True{}:
      h
    case False{} False{}:
      h

# When it does that.
def When(l: Does, +a1: Nat, +m1: Nat, +a2: Nat, +m2: Nat, +b2: Bool, +v: P.Ride, +low8: U32, +last: Nat, +wait: Bool) -> Data:
  match l:
    case Waits{}:
      Yes(wait)
    case Rests{}:
      M.Both(No(wait), M.Both(No(Ts.can_coal(a1, a2)), No(Ts.can_made(v, low8, m1, m2))))
    case SellB{}:
      M.Both(M.Both(No(wait), Yes(Nat.is_eq(last, 1n) || Bool.not(Ts.can_coal(a1, a2)))), T.Le(1n, m1))
    case SellC{}:
      M.Both(M.Both(No(wait), Yes(Nat.is_eq(last, 1n) || Bool.not(Ts.can_coal(a1, a2)))), T.Le(1n, m2))
    case BB{}:
      M.Both(M.Both(No(wait), Yes(Nat.is_eq(last, 0n) || Bool.not(Ts.can_made(v, low8, m1, m2)))), M.Both(M.Both(T.Le(a2, a1), T.Le(1n, a1)), No(b2)))
    case BC{+z}:
      M.Both(M.Both(No(wait), Yes(Nat.is_eq(last, 0n) || Bool.not(Ts.can_made(v, low8, m1, m2)))), M.Both(M.Both(T.Le(a2, a1), T.Le(1n, a1)), M.Both(Yes(Tr.room(a2)), Yes(shifts(True{}, z, b2, a1, a2)))))
    case CC{}:
      M.Both(M.Both(No(wait), Yes(Nat.is_eq(last, 0n) || Bool.not(Ts.can_made(v, low8, m1, m2)))), M.Both(M.Both(T.Le(a1, a2), T.Le(1n, a2)), Yes(b2)))
    case CB{+z}:
      M.Both(M.Both(No(wait), Yes(Nat.is_eq(last, 0n) || Bool.not(Ts.can_made(v, low8, m1, m2)))), M.Both(M.Both(T.Le(a1, a2), T.Le(1n, a2)), M.Both(Yes(Tr.room(a1)), Yes(shifts(False{}, z, b2, a2, a1)))))

def timer_of(l: Does, +now: U32, +full: U32) -> U32:
  match l:
    case Waits{}:
      now
    case Rests{}:
      M.lower(now, full)
    case o:
      (now - full : U32)

def last_of(l: Does, +last: Nat) -> Nat:
  match l:
    case Waits{}:
      last
    case Rests{}:
      last
    case SellB{}:
      0n
    case SellC{}:
      0n
    case o:
      1n

def Turned(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +old: Nat, +wait: Bool, +now: U32, +full: U32, +res: G.Moved) -> Type:
  &l:Does -> &o2:Ra.Order3 -> &u1:Nat -> &u2:Nat -> &u3:Nat -> {res == G.Moved{G.Lift{timer_of(l, now, full), last_of(l, old), Ts.partners(o2, u1, u2, u3)}, work_of(l, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold)} : G.Moved} & When(l, a1, m1, a2, m2, b2, v, low8, old, wait)

# ---- The neighbours as they are kept after a move ----

def Reordered(+i: Maybe<&2, Nat>, +j: Maybe<&2, Nat>, +ls: +List<B.Stat>) -> Type:
  &o:Ra.Order3 -> &u1:Nat -> &u2:Nat -> &u3:Nat -> {B.ranks(B.kept(ls, i, j)) == Ts.partners(o, u1, u2, u3) : +List<B.Partner>}

def reorder(f: Pi.Form, +i: Maybe<&2, Nat>, +j: Maybe<&2, Nat>, +s1: Nat, +l1: Nat, +g1: Bool, +h1: Bool, +s2: Nat, +l2: Nat, +g2: Bool, +h2: Bool, +s3: Nat, +l3: Nat, +g3: Bool, +h3: Bool) -> Reordered(i, j, Pi.listed(f, B.Stat, B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}, B.Stat{2n, Game.East{}, s3, l3, g3, h3})):
  match f:
    case Pi.SYX{}:
      (Ra.XZY{}, (B.below(B.kept([B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}], i, j), B.zero_if(B.is_at(i, 5n) || B.is_at(j, 5n), s1)), (B.below(B.kept([B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}], i, j), B.zero_if(B.is_at(i, 1n) || B.is_at(j, 1n), s2)), (B.below(B.kept([B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}], i, j), B.zero_if(B.is_at(i, 2n) || B.is_at(j, 2n), s3)), {==}))))
    case Pi.SXY{}:
      (Ra.XYZ{}, (B.below(B.kept([B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}], i, j), B.zero_if(B.is_at(i, 5n) || B.is_at(j, 5n), s1)), (B.below(B.kept([B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}], i, j), B.zero_if(B.is_at(i, 1n) || B.is_at(j, 1n), s2)), (B.below(B.kept([B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}], i, j), B.zero_if(B.is_at(i, 2n) || B.is_at(j, 2n), s3)), {==}))))
    case Pi.YSX{}:
      (Ra.ZXY{}, (B.below(B.kept([B.Stat{2n, Game.East{}, s3, l3, g3, h3}, B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}], i, j), B.zero_if(B.is_at(i, 5n) || B.is_at(j, 5n), s1)), (B.below(B.kept([B.Stat{2n, Game.East{}, s3, l3, g3, h3}, B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}], i, j), B.zero_if(B.is_at(i, 1n) || B.is_at(j, 1n), s2)), (B.below(B.kept([B.Stat{2n, Game.East{}, s3, l3, g3, h3}, B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{1n, Game.West{}, s2, l2, g2, h2}], i, j), B.zero_if(B.is_at(i, 2n) || B.is_at(j, 2n), s3)), {==}))))
    case Pi.XSY{}:
      (Ra.YXZ{}, (B.below(B.kept([B.Stat{1n, Game.West{}, s2, l2, g2, h2}, B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}], i, j), B.zero_if(B.is_at(i, 5n) || B.is_at(j, 5n), s1)), (B.below(B.kept([B.Stat{1n, Game.West{}, s2, l2, g2, h2}, B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}], i, j), B.zero_if(B.is_at(i, 1n) || B.is_at(j, 1n), s2)), (B.below(B.kept([B.Stat{1n, Game.West{}, s2, l2, g2, h2}, B.Stat{5n, Game.South{}, s1, l1, g1, h1}, B.Stat{2n, Game.East{}, s3, l3, g3, h3}], i, j), B.zero_if(B.is_at(i, 2n) || B.is_at(j, 2n), s3)), {==}))))

# A result whose neighbours are known only after sorting.
def from_order(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +old: Nat, +wait: Bool, +now: U32, +full: U32, +l: Does, +i: Maybe<&2, Nat>, +j: Maybe<&2, Nat>, +ls: +List<B.Stat>,
  got: Reordered(i, j, ls), +why: When(l, a1, m1, a2, m2, b2, v, low8, old, wait)) ->
    Turned(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.Moved{G.Lift{timer_of(l, now, full), last_of(l, old), B.ranks(B.kept(ls, i, j))}, work_of(l, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold)}):
  (+o, g1) = got
  (+u1, g2) = g1
  (+u2, g3) = g2
  (+u3, e) = g3
  (l, (o, (u1, (u2, (u3, ((%Equal.sym(+List<B.Partner>, B.ranks(B.kept(ls, i, j)), Ts.partners(o, u1, u2, u3), e) : {G.Moved{G.Lift{timer_of(l, now, full), last_of(l, old), _}, work_of(l, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold)} == G.Moved{G.Lift{timer_of(l, now, full), last_of(l, old), Ts.partners(o, u1, u2, u3)}, work_of(l, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold)} : G.Moved}
    {==}), why))))))

# ---- A coal ----


# With at most as many as one with room, a press has room.
def fuller(+c: Nat, +b: Nat, +le: T.Le(c, b), +has: {Tr.room(b) == True{} : Bool}, +no: {Tr.room(c) == False{} : Bool}) -> Empty:
  A.lt_not_le(b, 10n, has, A.le_trans(10n, c, b, A.le_of_lt_false(c, 10n, no), le))

def coal_b(x: Bool, y: Bool, b2: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +k: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +old: Nat, +wait: Bool, +now: U32, +full: U32, +us: Nat, +ux: Nat, +uy: Nat, +ct: M.Both(No(wait), Yes(Nat.is_eq(old, 0n) || Bool.not(Ts.can_made(v, low8, m1, m2)))), +le: T.Le(a2, 1n+k), +top: T.Le(1n+k, 10n),
  +ex: {Tr.room(1n+k) == x : Bool}, +ey: {Tr.room(a2) == y : Bool}, +some: {x || y == True{} : Bool}) ->
    Turned(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(x, y, b2), a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})):
  match x y b2:
    case True{} True{} True{}:
      from_order(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, BC{False{}}, Some{1n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], reorder(Pi.SYX{}, Some{1n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k), uy, Nat.mul(3n, a2), Bool.not(Nat.is_eq(a2, 0n)), Tr.room(a2)), (ct, ((le, A.zero_le(k)), (ey, {==}))))
    case True{} True{} False{}:
      from_order(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, BB{}, Some{1n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], reorder(Pi.SYX{}, Some{1n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k), uy, Nat.mul(3n, a2), Bool.not(Nat.is_eq(a2, 0n)), Tr.room(a2)), (ct, ((le, A.zero_le(k)), {==})))
    case True{} False{} True{}:
      Empty.absurd(Turned(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(True{}, False{}, True{}), a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), fuller(a2, 1n+k, le, ex, ey))
    case True{} False{} False{}:
      Empty.absurd(Turned(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(True{}, False{}, False{}), a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), fuller(a2, 1n+k, le, ex, ey))
    case False{} True{} True{}:
      from_order(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, BC{True{}}, Some{1n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], reorder(Pi.SYX{}, Some{1n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k), uy, Nat.mul(3n, a2), Bool.not(Nat.is_eq(a2, 0n)), Tr.room(a2)), (ct, ((le, A.zero_le(k)), (ey, stays_ok(True{}, True{}, 1n+k, a2, full_ok(a2, 1n+k, ex))))))
    case False{} True{} False{}:
      from_order(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, BC{False{}}, Some{1n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], reorder(Pi.SYX{}, Some{1n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k), uy, Nat.mul(3n, a2), Bool.not(Nat.is_eq(a2, 0n)), Tr.room(a2)), (ct, ((le, A.zero_le(k)), (ey, stays_ok(True{}, False{}, 1n+k, a2, full_ok(a2, 1n+k, ex))))))
    case False{} False{} True{}:
      Empty.absurd(Turned(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(False{}, False{}, True{}), a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), M.clash(some))
    case False{} False{} False{}:
      Empty.absurd(Turned(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(False{}, False{}, False{}), a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(2n, Game.East{}, uy, a2), Pi.holds(1n, Game.West{}, ux, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+k, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), M.clash(some))

def coal_c(x: Bool, y: Bool, b2: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +k: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +old: Nat, +wait: Bool, +now: U32, +full: U32, +us: Nat, +ux: Nat, +uy: Nat, +ct: M.Both(No(wait), Yes(Nat.is_eq(old, 0n) || Bool.not(Ts.can_made(v, low8, m1, m2)))), +le: T.Le(a1, 1n+k), +top: T.Le(1n+k, 10n),
  +ex: {Tr.room(a1) == x : Bool}, +ey: {Tr.room(1n+k) == y : Bool}, +some: {x || y == True{} : Bool}) ->
    Turned(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(x, y, b2), a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 2n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})):
  match x y b2:
    case True{} True{} True{}:
      from_order(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, CC{}, Some{2n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], reorder(Pi.SXY{}, Some{2n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), Tr.room(a1), uy, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k)), (ct, ((le, A.zero_le(k)), {==})))
    case True{} True{} False{}:
      from_order(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, CB{True{}}, Some{2n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], reorder(Pi.SXY{}, Some{2n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), Tr.room(a1), uy, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k)), (ct, ((le, A.zero_le(k)), (ex, {==}))))
    case True{} False{} True{}:
      from_order(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, CB{True{}}, Some{2n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], reorder(Pi.SXY{}, Some{2n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), Tr.room(a1), uy, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k)), (ct, ((le, A.zero_le(k)), (ex, stays_ok(False{}, True{}, 1n+k, a1, full_ok(a1, 1n+k, ey))))))
    case True{} False{} False{}:
      from_order(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, CB{False{}}, Some{2n}, Some{5n}, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], reorder(Pi.SXY{}, Some{2n}, Some{5n}, us, 0n, False{}, True{}, ux, Nat.mul(3n, a1), Bool.not(Nat.is_eq(a1, 0n)), Tr.room(a1), uy, Nat.mul(3n, 1n+k), True{}, Tr.room(1n+k)), (ct, ((le, A.zero_le(k)), (ex, stays_ok(False{}, False{}, 1n+k, a1, full_ok(a1, 1n+k, ey))))))
    case False{} True{} True{}:
      Empty.absurd(Turned(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(False{}, True{}, True{}), a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 2n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), fuller(a1, 1n+k, le, ey, ex))
    case False{} True{} False{}:
      Empty.absurd(Turned(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(False{}, True{}, False{}), a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 2n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), fuller(a1, 1n+k, le, ey, ex))
    case False{} False{} True{}:
      Empty.absurd(Turned(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(False{}, False{}, True{}), a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 2n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), M.clash(some))
    case False{} False{} False{}:
      Empty.absurd(Turned(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold, old, wait, now, full, G.lifted(Dp.landed(Dp.falls(False{}, False{}, False{}), a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 2n, 5n, 1n, [Pi.sorter(5n, Game.South{}, us), Pi.holds(1n, Game.West{}, ux, a1), Pi.holds(2n, Game.East{}, uy, 1n+k)], now, full, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 1n+k, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), M.clash(some))


