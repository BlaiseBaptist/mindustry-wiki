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
import ./PressSide.bend as Sd

# What is true all the time in the print of PressPair, and what is counted for it.
# Written by explore/graphite/proof/pre.py from twin.src.

type St is Data:
  St{a0: Nat, m0: Nat, p0: U32, t0: Nat, a1: Nat, m1: Nat, p1: U32, t1: Nat, b: Bool, u: P.Ride, low3: U32, n3: Nat, r: P.Ride, low4: U32, n4: Nat, n5: Nat, sold: Nat}

# Of each press: left and wait as in PressClock, d as in PressShare, c the crafts it has
# ended since base was 0. e: as in PressShare. eo, z, tag: as in PressExit. f: whose turn is still to come.
type Gh is Data:
  Gh{left0: Nat, wait0: Nat, d0: Nat, c0: Nat, left1: Nat, wait1: Nat, d1: Nat, c1: Nat, e: Nat, eo: Nat, z: Nat, tag: Nat, f0: Nat, f1: Nat, f3: Nat, f4: Nat, h5: Nat, f6: Nat}

def work(x: St, +todo: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold}:
      G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, todo, sold, False{}, False{}}

# The coal on belt 4, and the graphite on belt 3.
def Inward(+o1: U32, +vf: Nat, r: P.Ride, +e: Nat) -> Data:
  match r:
    case P.R0{}:
      {e == 13n : Nat}
    case P.R1{+p}:
      M.Both(P.In(p), D.Near(o1, p, Nat.mul(e, vf)))
    case P.R2{+p, +q}:
      M.Both(M.Both(P.In(p), D.Near(o1, p, Nat.mul(e, vf))), P.In(q))
    case P.R3{+p, +q, +z}:
      M.Both(M.Both(P.In(p), D.Near(o1, p, Nat.mul(e, vf))), M.Both(P.In(q), P.In(z)))

def Outward(+o1: U32, +v: Nat, r: P.Ride, +eo: Nat) -> Data:
  match r:
    case P.R0{}:
      Unit
    case P.R1{+p}:
      M.Both(P.In(p), D.Near(o1, p, Nat.mul(eo, v)))
    case P.R2{+p, +q}:
      M.Both(M.Both(P.In(p), D.Near(o1, p, Nat.mul(eo, v))), Sd.Past(q))
    case P.R3{+p, +q, +z}:
      M.Both(M.Both(P.In(p), D.Near(o1, p, Nat.mul(eo, v))), M.Both(Sd.Past(q), Sd.Past(z)))

# One press. m: coal on its way. y: whether its first is for this one.
def One(+t: M.Timing, +k: Nat, +g: Nat, +base: Nat, +m: Nat, +y: Bool, +a: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +e: Nat, +f: Nat, +f4: Nat) -> Data:
  M.Both(X.Side(k, g, m, y, a, left, d, e, f, f4), M.Both(S.Paid(k, base, left, d, c), M.Both(C.Wound(t, left, wait, p), T.Le(wait, 40n))))

def Good(+t: M.Timing, +o1: U32, +v: Nat, +vf: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, x: St, y: Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      M.Both(U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], todo, done), M.Both(M.Both(One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), M.Both(M.Both(Inward(o1, vf, r, e), P.Dry(r, f4, l)), M.Both(M.Both(Outward(o1, v, u, eo), T.Le(eo, 15n)), M.Both(E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3), T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))))))))

def waking(y: Gh) -> Nat:
  match y:
    case Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}:
      Nat.add(f0, f1)

# m: at most this many more turns: a press can wake the belt out, once each.
def Few(+m: Nat, y: Gh, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(M.len(todo), waking(y)), m)

# w is such a state.
def Fine(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +m: Nat, +w: G.Work) -> Type:
  &x:St -> &y:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {w == work(x, todo, done) : G.Work} & M.Both(Good(t, o1, v, vf, k, j, g, l, base, was, x, y, todo, done), Few(m, y, todo))

# ---- The two belts' steps ----

def Slow(+s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32) -> Data:
  M.Both(D.Speed(o1, gp, s, v, 12n), M.Both({M.middle() == mid : U32}, D.Near(o1, mid, Nat.mul(15n, v))))

def Fast(+sf: U32, +o1: U32, +gp: U32, +vf: Nat) -> Data:
  M.Both(D.Speed(o1, gp, sf, vf, 5n), D.Wide(o1, vf, 5n, 12n))

def slow_speed(+s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32, h: Slow(s, o1, gp, v, mid)) -> D.Speed(o1, gp, s, v, 12n):
  (a, b) = h
  a

def fast_speed(+sf: U32, +o1: U32, +gp: U32, +vf: Nat, h: Fast(sf, o1, gp, vf)) -> D.Speed(o1, gp, sf, vf, 5n):
  (a, b) = h
  a

def anywhere(+sf: U32, +o1: U32, +gp: U32, +vf: Nat, +p: U32, h: Fast(sf, o1, gp, vf)) -> D.Near(o1, p, Nat.mul(13n, vf)):
  (a, b) = h
  D.afar(o1, p, vf, 5n, 12n, b)

# An item past the middle has 15 steps to go at most.
def from_middle(+s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32, +p: U32, +hp: Sd.Past(p), h: Slow(s, o1, gp, v, mid)) -> D.Near(o1, p, Nat.mul(15n, v)):
  (a, (b, c)) = h
  Sd.nearer(o1, mid, p, Nat.mul(15n, v), (%b : T.Below(_, p); Sd.past_half(p, hp)), c)

def middle_past(+y: U32, +ey: {M.middle() == y : U32}) -> Sd.Past(y):
  %ey : Sd.Past(_)
  ({==}, {==})

# ---- One more graphite on the belt out ----

def len_more(r: P.Ride, +c: Bool, +y: U32, +h: {Q.lets_in(r, c) == True{} : Bool}) -> {P.len(Q.more(r, y)) == 1n+P.len(r) : Nat}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      Empty.absurd({3n == 4n : Nat}, A.false_true(h))

def nap_more(r: P.Ride, +y: U32) -> {Q.nap_of(Q.more(r, y), 0n) == 0n : Nat}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

def low_more(r: P.Ride, +y: U32, +low: U32) -> {Q.low_of(Q.more(r, y), Q.low_of(r, low)) == Q.low_of(r, low) : U32}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

# y is the middle: a name for it, since the checker would unfold the number bit by bit.
def outward_more(r: P.Ride, +y: U32, +ey: {M.middle() == y : U32}, +s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32, +eo: Nat, +gear: Slow(s, o1, gp, v, mid), h: Outward(o1, v, r, eo)) -> Outward(o1, v, Q.more(r, y), E.start(P.len(r), eo)):
  match r:
    case P.R0{}:
      (Sd.past_in(y, middle_past(y, ey)), from_middle(s, o1, gp, v, mid, y, middle_past(y, ey), gear))
    case P.R1{+p}:
      (h, middle_past(y, ey))
    case P.R2{+p, +q}:
      (x, x2) = h
      (x, (x2, middle_past(y, ey)))
    case P.R3{+p, +q, +z}:
      h
