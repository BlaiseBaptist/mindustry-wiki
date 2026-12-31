import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T
import ./PulvPair.bend as Q

# What is true all the time in the print of PulvPair (two pulverizers, 4 by 1), and what
# is counted for it. Written by explore/pulver/proof/pre.py from twin.src, after PressTwin
# of claude/bend2-graphite.

type St is Data:
  St{a0: Nat, m0: Nat, p0: U32, t0: Nat, a1: Nat, m1: Nat, p1: U32, t1: Nat, b: Bool, r: P.Ride, low4: U32, n4: Nat, u: P.Ride, low5: U32, n5: Nat, n6: Nat, sold: Nat}

# Of each pulverizer: left as in PulvClock, wait (w) and d as in PulvShare, c the crafts it has
# ended, y 1 if it worked in this tick. e: as in PulvShare. c5: as c in PulvLane; z, tag: as in
# PulvExit. f: whose turn is still to come.
type Gh is Data:
  Gh{left0: Nat, wait0: Nat, d0: Nat, c0: Nat, y0: Nat, left1: Nat, wait1: Nat, d1: Nat, c1: Nat, y1: Nat, e: Nat, c5: Nat, z: Nat, tag: Nat, f0: Nat, f1: Nat, f4: Nat, f5: Nat, h6: Nat, f7: Nat}

def work(x: St, +todo: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold}:
      G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, todo, sold, False{}, False{}}

# The scrap on belt 4.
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

# What one pulverizer has done. ps, had: its progress and its working ticks when the tick began.
def Own(+t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat) -> Data:
  M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, c)), M.Both(M.Both(C.Wound(t, left, wait, p), T.Le(wait, 39n)), M.Both(P.Pace(t, f, y, ps, p), P.Chill(B.warm_of(tk), f, k, d))))

def Good(+t: M.Timing, +tk: B.Tick, +o1: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, x: St, y: Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      M.Both(U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, done), M.Both(M.Both(M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1))), M.Both(M.Both(Inward(o1, vf, r, e), P.Dry(r, f4, l)), M.Both(M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), M.Both(E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))))))))

def waking(y: Gh) -> Nat:
  match y:
    case Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}:
      Nat.add(f0, f1)

# m: at most this many more turns: a pulverizer can wake the belt out, once each.
def Few(+m: Nat, y: Gh, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(M.len(todo), waking(y)), m)

# w is such a state.
def Fine(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +m: Nat, +w: G.Work) -> Type:
  &x:St -> &y:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {w == work(x, todo, done) : G.Work} & M.Both(Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, x, y, todo, done), Few(m, y, todo))

# ---- The belt in ----

def Fast(+sf: U32, +o1: U32, +gp: U32, +vf: Nat) -> Data:
  M.Both(D.Speed(o1, gp, sf, vf, 5n), D.Wide(o1, vf, 5n, 12n))

def fast_speed(+sf: U32, +o1: U32, +gp: U32, +vf: Nat, h: Fast(sf, o1, gp, vf)) -> D.Speed(o1, gp, sf, vf, 5n):
  (a, b) = h
  a

def anywhere(+sf: U32, +o1: U32, +gp: U32, +vf: Nat, +p: U32, h: Fast(sf, o1, gp, vf)) -> D.Near(o1, p, Nat.mul(13n, vf)):
  (a, b) = h
  D.afar(o1, p, vf, 5n, 12n, b)

# ---- One more sand on the belt out ----

def len_more(u: P.Ride, +c: Bool, +h: {Q.lets_in(u, c) == True{} : Bool}) -> {P.len(La.more(u)) == 1n+P.len(u) : Nat}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      Empty.absurd({3n == 4n : Nat}, A.false_true(h))

def nap_more(u: P.Ride) -> {Q.nap_of(La.more(u), 0n) == 0n : Nat}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

def low_more(u: P.Ride, +low: U32) -> {Q.low_of(La.more(u), Q.low_of(u, low)) == Q.low_of(u, low) : U32}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}
