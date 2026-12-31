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
import ./PressSums3.bend as Z
import ./PressTries.bend as Ts
import ./PressOffers.bend as Of
import ./PressSide.bend as Sd
import ./PressTwin.bend as W

# What is true all the time in the 8 by 2 print of PressTrio, and what is counted for it.
# Written by explore/graphite/proof/pre.py from state3.src.

type St is Data:
  St{a0: Nat, m0: Nat, p0: U32, t0: Nat, a1: Nat, m1: Nat, p1: U32, t1: Nat, a2: Nat, m2: Nat, p2: U32, t2: Nat, b: Bool, u: P.Ride, low4: U32, n4: Nat, b2: Bool,
    tm: U32, last: Nat, o: Ra.Order3, us: Nat, ux: Nat, uy: Nat, r: P.Ride, low7: U32, n7: Nat, v: P.Ride, low8: U32, n8: Nat, n9: Nat, sold: Nat}

# left, wait: of each press, as in PressClock. d: what the three owe together, in work; c: the crafts
# they have ended since base was 0. yy, vv, w, e, un: as in PressSums3. eo, z, tag: as in PressExit, of
# the belt out between A and B. w8: w of PressSums3Held. f0 .. h11: whose turn is still to come.
type Gh is Data:
  Gh{left0: Nat, wait0: Nat, left1: Nat, wait1: Nat, left2: Nat, wait2: Nat, d: Nat, c: Nat, yy: Nat, vv: Nat, w: Nat, e: Nat, eo: Nat, z: Nat, tag: Nat, w8: Nat, un: Nat,
    f0: Nat, f1: Nat, f2: Nat, f4: Nat, f6: Nat, f7: Nat, f8: Nat, h9: Nat, h10: Nat, h11: Nat}

def work(x: St, +todo: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +a2, +m2, +p2, +t2, +b, +u, +low4, +n4, +b2, +tm, +last, +o, +us, +ux, +uy, +r, +low7, +n7, +v, +low8, +n8, +n9, +sold}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, Ts.partners(o, us, ux, uy), r, low7, n7, v, low8, n8, n9), done, todo, sold, False{}, False{}}

def bit(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

# ---- The coal on belt 7 and the graphite on belt 8 ----

# While coal waits, the last coal x is not past the gap; after the belt's turn (f = 0) it may be one visit past it.
def Shut(+gp: U32, +fv: Nat, l: Nat, f: Nat, +x: U32) -> Data:
  match l f:
    case 0n f:
      Unit
    case 1n+l 0n:
      T.Le(T.val(x), Nat.add(T.val(gp), Nat.add(fv, 32n)))
    case 1n+l 1n+f:
      T.Under(x, gp)

# The low mark is the last coal's place once the belt has had its turn.
def Exact(f: Nat, +low: U32, +x: U32) -> Data:
  match f:
    case 0n:
      {low == x : U32}
    case 1n+f:
      Unit

# y comes behind x: a gap between them, unless y has not moved yet.
def Apart(+gp: U32, +x: U32, +y: U32) -> Data:
  M.Yes(Nat.is_eq(T.val(y), 0n) || Nat.is_le(Nat.add(T.val(y), T.val(gp)), Nat.add(T.val(x), 32n)))

# Three coal, of which two came in one tick (w over 6): none is more than 6 visits behind the one ahead.
# Otherwise the second has 2 more to go than visits until the next coal has room.
def Packed(+o1: U32, +fv: Nat, +x: U32, +q: U32, +q3: U32, +w: Nat, two: Bool) -> Data:
  match two:
    case True{}:
      M.Both(T.Le(T.val(x), Nat.add(T.val(q), Nat.mul(6n, fv))), T.Le(T.val(q), Nat.add(T.val(q3), Nat.mul(6n, fv))))
    case False{}:
      D.Near(o1, q, Nat.mul(2n+w, fv))

# The first has e steps to go at most. The last has 7 more than visits until the next coal has room.
def Coming(+o1: U32, +gp: U32, +fv: Nat, r: P.Ride, +low: U32, +l: Nat, +w: Nat, +e: Nat, +f7: Nat) -> Data:
  match r:
    case P.R0{}:
      {e == 13n : Nat}
    case P.R1{+x}:
      M.Both(M.Both(P.In(x), D.Near(o1, x, Nat.mul(e, fv))), M.Both(D.Near(o1, low, Nat.mul(7n+w, fv)), M.Both(D.Near(o1, x, Nat.mul(7n+w, fv)), M.Both(Shut(gp, fv, l, f7, x), Exact(f7, low, x)))))
    case P.R2{+x, +q}:
      M.Both(M.Both(P.In(x), D.Near(o1, x, Nat.mul(e, fv))), M.Both(D.Near(o1, low, Nat.mul(7n+w, fv)), M.Both(M.Both(P.In(q), D.Near(o1, q, Nat.mul(7n+w, fv))), M.Both(Apart(gp, x, q), M.Both(Shut(gp, fv, l, f7, q), Exact(f7, low, q))))))
    case P.R3{+x, +q, +q3}:
      M.Both(M.Both(P.In(x), D.Near(o1, x, Nat.mul(e, fv))), M.Both(D.Near(o1, low, Nat.mul(7n+w, fv)), M.Both(M.Both(P.In(q), M.Both(Apart(gp, x, q), Apart(gp, q, q3))),
        M.Both(M.Both(P.In(q3), D.Near(o1, q3, Nat.mul(7n+w, fv))), M.Both(Packed(o1, fv, x, q, q3, w, Nat.is_le(7n, w)), Exact(f7, low, q3))))))

# Three graphite: the belt has no room yet, and the first is not at the end.
def Third(+o1: U32, +sv: Nat, +x: U32, w: Nat) -> Data:
  match w:
    case 8n+i:
      D.Near(o1, x, Nat.mul(1n+i, sv))
    case i:
      M.Yes(False{})

def Going(+o1: U32, +sv: Nat, r: P.Ride, +low: U32, +w: Nat) -> Data:
  match r:
    case P.R0{}:
      Unit
    case P.R1{+x}:
      M.Both(D.Near(o1, low, Nat.mul(17n+w, sv)), M.Both(P.In(x), D.Near(o1, x, Nat.mul(17n+w, sv))))
    case P.R2{+x, +q}:
      M.Both(D.Near(o1, low, Nat.mul(17n+w, sv)), M.Both(M.Both(P.In(x), D.Near(o1, x, Nat.mul(5n+w, sv))), M.Both(P.In(q), D.Near(o1, q, Nat.mul(17n+w, sv)))))
    case P.R3{+x, +q, +q3}:
      M.Both(D.Near(o1, low, Nat.mul(17n+w, sv)), M.Both(M.Both(P.In(x), Third(o1, sv, x, w)), M.Both(M.Both(P.In(q), D.Near(o1, q, Nat.mul(5n+w, sv))), M.Both(P.In(q3), D.Near(o1, q3, Nat.mul(17n+w, sv))))))

# ---- The unloader's timer ----

# It acts at its un-th turn from now, at most.
def Ticking(+t: M.Timing, +tm: U32, +un: Nat) -> Data:
  M.Both(T.Below(tm, Tr.due_of(t)), T.Le(T.val(Tr.due_of(t)), Nat.add(T.val(tm), Nat.mul(un, T.val(Tr.unit_of(t))))))

# ---- The whole state ----

# What is asked, less what is owed, is made: c crafts are over and three are in work.
def Paid3(+k: Nat, +base: Nat, +left: Nat, +d: Nat, +c: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(left, k)), Nat.add(d, Nat.add(Nat.mul(270n, k), Nat.mul(90n, Nat.mul(c, k)))))

def Craft(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32) -> Data:
  M.Both(C.Wound(t, left, wait, p), T.Le(wait, 40n))

def Good(x: St, y: Gh, +t: M.Timing, +o1: U32, +gp: U32, +sv: Nat, +fv: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +a2, +m2, +p2, +t2, +b, +u, +low4, +n4, +b2, +tm, +last, +o, +us, +ux, +uy, +r, +low7, +n7, +v, +low8, +n8, +n9, +sold} Gh{+left0, +wait0, +left1, +wait1, +left2, +wait2, +d, +c, +yy, +vv, +w, +e, +eo, +z, +tag, +w8, +un, +f0, +f1, +f2, +f4, +f6, +f7, +f8, +h9, +h10, +h11}:
      M.Both(U.All([0n, 0n, 0n, 60n, Q.nap_of(u, n4), 60n, 0n, Q.nap_of(r, n7), Q.nap_of(v, n8), n9, 0n, 0n], [f0, f1, f2, 0n, f4, 0n, f6, f7, f8, h9, h10, h11], todo, done), M.Both(Z.Sums(a0, a1, a2, P.len(r), l, w, e, bit(Bool.not(b)), bit(b2), last, un, left0, left1, left2, yy, vv, f0, f1, f2, f7, f6), M.Both(Z.Held(m1, m2, wait1, wait2, w8, un, last, f1, f2, f6, f8), M.Both(E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f4), M.Both(M.Both(Craft(t, left0, wait0, p0), M.Both(Craft(t, left1, wait1, p1), Craft(t, left2, wait2, p2))), M.Both(M.Both(Paid3(k, base, Nat.add(left0, Nat.add(left1, left2)), d, c), M.Both(T.Le(d, Nat.mul(yy, k)), T.Le(d, Nat.add(Nat.mul(vv, k), g)))), M.Both(M.Both(Coming(o1, gp, fv, r, low7, l, w, e, f7), M.Both(M.Both(W.Outward(o1, sv, u, eo), T.Le(eo, 15n)), M.Both(Going(o1, sv, v, low8, w8), Ticking(t, tm, un)))), T.Le(c, Nat.add(P.len(u), Nat.add(P.len(v), Nat.add(Nat.add(m0, Nat.add(m1, m2)), Nat.add(sold, was))))))))))))

# At most this many more turns: A and B can wake the belt out, and the unloader the one behind the second sorter.
def waking(y: Gh) -> Nat:
  match y:
    case Gh{+left0, +wait0, +left1, +wait1, +left2, +wait2, +d, +c, +yy, +vv, +w, +e, +eo, +z, +tag, +w8, +un, +f0, +f1, +f2, +f4, +f6, +f7, +f8, +h9, +h10, +h11}:
      Nat.add(f0, Nat.add(f1, f6))

def Few(+m: Nat, y: Gh, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(M.len(todo), waking(y)), m)

# v is such a state.
def Fine(+t: M.Timing, +xa: +List<Of.Nb>, +xb: +List<Of.Nb>, +xc: +List<Of.Nb>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +tk: B.Tick, +o1: U32, +gp: U32, +sv: Nat, +fv: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +m: Nat, +v: G.Work) -> Type:
  &x:St -> &y:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {v == work(x, todo, done) : G.Work} & M.Both(Good(x, y, t, o1, gp, sv, fv, k, j, g, l, base, was, todo, done), Few(m, y, todo))
