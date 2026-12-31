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
import ./PulvTwin.bend as W
import ./PulvCraft.bend as K
import ./PulvShare.bend as H

# The turn of a pulverizer of PulvPair: idle, at work, at the end of a craft, and what it hands out.
# Written by explore/pulver/proof/crew.py and pre.py.


# ---- Small sums ----

# Room for the turns still to come: a pulverizer with the belt empty may wake it.
def Spare(u: P.Ride, +n: Nat, +f: Nat, +mm: Nat) -> Data:
  match u:
    case P.R0{}:
      T.Le(Nat.add(n, Nat.add(1n, f)), mm)
    case P.R1{x}:
      T.Le(Nat.add(n, f), mm)
    case P.R2{x, y}:
      T.Le(Nat.add(n, f), mm)
    case P.R3{x, y, z}:
      T.Le(Nat.add(n, f), mm)

def fewer(+n: Nat, +f: Nat, +mm: Nat, +h: T.Le(Nat.add(n, Nat.add(1n, f)), mm)) -> T.Le(Nat.add(n, f), mm):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}], [n, f, mm], (h, Unit{}), {==})

def spare(u: P.Ride, +n: Nat, +f: Nat, +mm: Nat, +h: T.Le(Nat.add(n, Nat.add(1n, f)), mm)) -> Spare(u, n, f, mm):
  match u:
    case P.R0{}:
      h
    case P.R1{x}:
      fewer(n, f, mm, h)
    case P.R2{x, y}:
      fewer(n, f, mm, h)
    case P.R3{x, y, z}:
      fewer(n, f, mm, h)

def spare_end(u: P.Ride, +n: Nat, +f: Nat, +mm: Nat, +h: Spare(u, n, f, mm)) -> T.Le(Nat.add(n, f), mm):
  match u:
    case P.R0{}:
      fewer(n, f, mm, h)
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

def spare_woke(u: P.Ride, +n5: Nat, +rest: +List<Nat>, +f: Nat, +mm: Nat, +h: Spare(u, M.len(rest), f, mm)) -> T.Le(Nat.add(M.len(M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest)), f), mm):
  match u:
    case P.R0{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}], [M.len(M.wake(Nat.is_eq(n5, 60n), 5n, rest)), f, mm, M.len(rest)], (h, (O.len_woke(Nat.is_eq(n5, 60n), 5n, rest), Unit{})), {==})
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

def spare_more(u: P.Ride, +n: Nat, +f: Nat, +mm: Nat, +h: T.Le(Nat.add(n, f), mm)) -> Spare(La.more(u), n, f, mm):
  match u:
    case P.R0{}:
      h
    case P.R1{x}:
      h
    case P.R2{x, y2}:
      h
    case P.R3{x, y2, z}:
      h

def spare_kept(u: P.Ride, +c: Bool, +ec: {Q.lets_in(u, c) == False{} : Bool}, +n: Nat, +f: Nat, +mm: Nat, +h: T.Le(Nat.add(n, f), mm)) -> Spare(u, n, f, mm):
  match u:
    case P.R0{}:
      Empty.absurd(Spare(P.R0{}, n, f, mm), A.true_false(ec))
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

# ---- Whether the belt out takes it ----

# Taken: then it isn't full.
def free_in(u: P.Ride, +c: Bool, +h: {Q.lets_in(u, c) == True{} : Bool}) -> {La.full(u) == False{} : Bool}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{x}:
      {==}
    case P.R2{x, y}:
      {==}
    case P.R3{x, y, z}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))

# Refused: then its count isn't over.
def Shut(c: Nat) -> Type:
  &i:Nat -> {c == 1n+i : Nat}

def open_takes(u: P.Ride, +low5: U32, +open: T.Below(M.gap(), Q.low_of(u, low5)), +free: {La.full(u) == False{} : Bool}, +h: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == False{} : Bool}) -> Empty:
  match u:
    case P.R0{}:
      A.true_false(h)
    case P.R1{x}:
      A.true_false(Equal.trans(Bool, True{}, U32.is_le(M.gap(), low5), False{}, Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, open), h))
    case P.R2{x, y}:
      A.true_false(Equal.trans(Bool, True{}, U32.is_le(M.gap(), low5), False{}, Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, open), h))
    case P.R3{x, y, z}:
      A.true_false(free)

def shut(c5: Nat, +u: P.Ride, +low5: U32, +o1: U32, +v: Nat, +v1: Nat, +v2: Nat, +v4: Nat, lane: La.Lane(o1, v, v1, v2, v4, u, c5), open: La.Open(c5, Q.low_of(u, low5)), +h: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == False{} : Bool}) -> Shut(c5):
  match c5:
    case 0n:
      Empty.absurd(Shut(0n), open_takes(u, low5, open, La.free_open(u, o1, v, v1, v2, v4, lane), h))
    case 1n+i:
      (i, {==})

# ---- Sand goes on the belt, whether its count is over or not ----

def lay_any(c5: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +top: T.Le(wy, 39n), h: E.Room(c5, mx, my, j, tag, z, 0n, 1n, gx, wy, uy, gy, f)) ->
    &tag2:Nat -> &z2:Nat -> E.Room(12n+c5, mx, my, j, tag2, z2, 39n, 0n, gx, wy, uy, gy, f):
  match c5:
    case 0n:
      E.lays(mx, my, j, tag, z, 0n, gx, wy, uy, gy, f, few, top, h)
    case 1n++i:
      (2n, (Nat.add(17n, z), E.lays_on(i, mx, my, j, tag, z, 0n, gx, wy, uy, gy, f, few, top, h)))

def hand_any(c5: Nat, +a: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, h: E.Room(c5, 1n+a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) ->
    E.Room(12n+c5, a, my, j, tag, z, wx, ux, 0n, wy, uy, gy, f):
  match c5:
    case 0n:
      E.hands(a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f, 0n, h)
    case 1n++i:
      E.hands_on(i, a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f, 0n, h)

# ---- What a pulverizer can start on ----

def yes_and(b: Bool) -> {((b && True{}) && True{}) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def no_and(b: Bool) -> {((b && True{}) && False{}) == False{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# It holds two sand at most, and there is room for ten.
def starts(m: Nat, b: Nat, +warm: Bool, +few: T.Le(m, 2n)) -> {((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 1n+b) && True{}))) == warm : Bool}:
  match m b:
    case 0n 0n:
      yes_and(warm)
    case 0n 1n+x:
      yes_and(warm)
    case 1n 0n:
      yes_and(warm)
    case 1n 1n+x:
      yes_and(warm)
    case 2n 0n:
      yes_and(warm)
    case 2n 1n+x:
      yes_and(warm)
    case 3n++m b:
      Empty.absurd({((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(3n+m, 10n))) && (Nat.is_le(0n, 3n+m) && (Nat.is_le(1n, 1n+b) && True{}))) == warm : Bool}, M.clash(few))

def lacks(m: Nat, +warm: Bool, +few: T.Le(m, 2n)) -> {((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 0n) && True{}))) == False{} : Bool}:
  match m:
    case 0n:
      no_and(warm)
    case 1n:
      no_and(warm)
    case 2n:
      no_and(warm)
    case 3n++m:
      Empty.absurd({((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(3n+m, 10n))) && (Nat.is_le(0n, 3n+m) && (Nat.is_le(1n, 0n) && True{}))) == False{} : Bool}, M.clash(few))

# ---- When a craft ends, the last one ended 40 ticks before ----

def no_wait(wait: Nat, +t: M.Timing, +left: Nat, +p: U32, w: C.Wound(t, left, wait, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> {wait == 0n : Nat}:
  match wait:
    case 0n:
      {==}
    case 1n++i:
      Empty.absurd({1n+i == 0n : Nat}, K.no_calm(t, left, i, p, w, ends))

def pred_39(wait: Nat, +h: T.Le(wait, 39n)) -> T.Le(A.pred(wait), 39n):
  match wait:
    case 0n:
      {==}
    case 1n++i:
      A.le_trans(i, 1n+i, 39n, A.le_succ(i), h)

# The belt is woken: its turn is to come at least as often as before.
def turn_up(+b: Bool, +todo: +List<Nat>, +done: +List<Nat>, +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat, h: U.All([n0, n1, n2, n3, n4, n5, n6, n7], [g0, g1, g2, g3, g4, g5, g6, g7], todo, done)) -> T.Le(g5, L.count(M.wake(b, 5n, todo), 5n)):
  ((h0, (h1, (h2, (h3, (h4, ((one, its), more)))))), low) = h
  %its : T.Le(_, L.count(M.wake(b, 5n, todo), 5n))
  U.count_woke(b, 5n, todo)

def once_go(+g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat, h: U.Once([g0, g1, g2, g3, g4, g5, g6, g7])) -> T.Le(g5, 1n):
  (h0, (h1, (h2, (h3, (h4, (h5, more)))))) = h
  h5

def once5(+todo: +List<Nat>, +done: +List<Nat>, +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat, h: U.All([n0, n1, n2, n3, n4, n5, n6, n7], [g0, g1, g2, g3, g4, g5, g6, g7], todo, done)) -> T.Le(g5, 1n):
  once_go(g0, g1, g2, g3, g4, g5, g6, g7, U.once([n0, n1, n2, n3, n4, n5, n6, n7], [g0, g1, g2, g3, g4, g5, g6, g7], todo, done, Unit{}, h))

def quiet_fire(n: Nat, +m: Nat, +i: Nat) -> E.Quiet(n, m, 1n+i):
  match n m:
    case 0n 0n:
      Unit{}
    case 0n 1n+h:
      Unit{}
    case 1n+c m:
      Unit{}

def quiet_later(n: Nat, +m: Nat, j: Nat, +ec: {False{} == Nat.is_eq(j, 0n) : Bool}) -> E.Quiet(n, m, j):
  match n j:
    case n 0n:
      Empty.absurd(E.Quiet(n, m, 0n), A.false_true(ec))
    case n 1n+i:
      quiet_fire(n, m, i)

def quiet_none(n: Nat, +j: Nat) -> E.Quiet(n, 0n, j):
  match n:
    case 0n:
      Unit{}
    case 1n+c:
      Unit{}

def quiet_shut(+c: Nat, +m: Nat, +j: Nat, h: Shut(c)) -> E.Quiet(c, m, j):
  (+i, its) = h
  %Equal.sym(Nat, c, 1n+i, its) : E.Quiet(_, m, j)
  Unit{}

def at_most(+m: Nat, +o: Nat, +h: T.Le(Nat.add(m, o), 2n)) -> T.Le(m, 2n):
  T.lin(T.Claim{T.V{0n}, T.K{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}], [m, o], (h, Unit{}), {==})

def idle_low(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +w: Nat, +d: Nat, +e: Nat, +f: Nat, st: H.Share(k, g, q, h, s, 0n, w, d, e, 1n, f)) -> T.Le(d, Nat.mul(80n, k)):
  (one, ((line, cap), more)) = st
  cap

def top_of(+t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat, h: W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, y, f)) -> T.Le(wait, 39n):
  (a, ((b, top), more)) = h
  top

# A turn without work.
def own_idle(+t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, h: W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, 0n, 1n)) -> W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, 0n, 0n):
  (a, (b, more)) = h
  (a, (b, (Unit{}, K.chill_off(B.warm_of(tk), k, d))))

def chill_of(+t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat, h: W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, y, f)) -> P.Chill(B.warm_of(tk), f, k, d):
  (a, (b, (pace, chill))) = h
  chill

def idle_yet(+t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, h: W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, y, 1n)) -> {y == 0n : Nat}:
  (a, (b, ((same, nil), chill))) = h
  nil


# ---- The left pulverizer ----


# Its turn is over.
def done0(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +yy: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, wait0, d0, e, 0n, f4), W.Own(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, yy, 0n)), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)),
  room: E.Room(c5, m, m1, j, tag, z, wait0, 0n, 0n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), f1), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.Moved{Q.crusher(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}})):
  (W.St{a, m, p, turn, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, yy, left1, wait1, d1, c1, y1, e, c5, z, tag, 0n, f1, f4, f5, h6, f7}, (rest, (0n <> done, ({==},
    ((all, ((mine, other), (ins, ((lane, open), (room,
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m, m1, sold, was], (sum, Unit{}), {==})))))),
      few))))))

# It hands one out, or nobody takes it.

# The belt with one more on it.

def hands0(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +h: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +yy: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == c : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done),
  mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, wait0, d0, e, 0n, f4), W.Own(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, yy, 0n)), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), room: E.Room(c5, 1n+h, m1, j, tag, z, wait0, 0n, 1n, wait1, f1, f1, f5),
  +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m1), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f1, mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dumped(Q.sent_if(c, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), P.oven(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      +f5b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 5n) : Nat}
      +longer = {W.len_more(u, U32.is_le(M.gap(), low5), ec) : {P.len(La.more(u)) == 1n+P.len(u) : Nat}}
      %Equal.sym(Nat, Nat.sub(h, 0n), h, K.sub_zero(h)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.Moved{Q.crusher(a, _, p, 1n+0n), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}))
      done0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, 1n+0n, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6, sold, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), done, mm, left0, wait0, d0, c0, yy, left1, wait1, d1, c1, y1, e, 12n+c5, z, tag, f1, f4, f5b, h6, f7, (%Equal.sym(Nat, Q.nap_of(La.more(u), 0n), 0n, W.nap_more(u)) : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), _, n6, 0n], [0n, f1, 0n, 0n, f4, f5b, h6, f7], M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 0n <> done); U.woke(5n, Nat.is_eq(Q.nap_of(u, n5), 60n), [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done, {==}, {==}, all)),
        mine, other, ins, La.lane_more(s, o1, gp, v, v1, v2, v4, gear, u, c5, free_in(u, U32.is_le(M.gap(), low5), ec), lane), Unit{},
        E.room_up(11n+c5, h, m1, j, tag, z, wait0, 0n, 0n, wait1, f1, f1, f5, f5b, turn_up(Nat.is_eq(Q.nap_of(u, n5), 60n), rest, 0n <> done, 0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, 0n, f1, 0n, 0n, f4, f5, h6, f7, all), hand_any(c5, h, m1, j, tag, z, wait0, 0n, 1n, wait1, f1, f1, f5, room)),
        (%Equal.sym(Nat, P.len(La.more(u)), 1n+P.len(u), longer) : T.Le(Nat.add(c0, c1), Nat.add(_, Nat.add(Nat.add(h, m1), Nat.add(sold, was))))
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), h, m1, sold, was], (sum, Unit{}), {==})),
        spare_woke(u, n5, rest, f1, mm, spare))
    case False{}:
      done0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, 1n+h, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, yy, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, all, mine, other, ins, lane, open,
        E.nothing_out(c5, 1n+h, m1, j, tag, z, wait0, 0n, 1n, wait1, f1, f1, f5, quiet_shut(c5, 1n+h, j, shut(c5, u, low5, o1, v, v1, v2, v4, lane, open, ec)), room), sum, spare_end(u, M.len(rest), f1, mm, spare))

# Every 5 ticks, if it holds some.
def fires0(c: Bool, m: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +yy: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +ec: {c == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done),
  mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, wait0, d0, e, 0n, f4), W.Own(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, yy, 0n)), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), room: E.Room(c5, m, m1, j, tag, z, wait0, 0n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f1, mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(c, Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Moved{Q.crusher(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  match c m:
    case False{} +m:
      done0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, yy, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, all, mine, other, ins, lane, open,
        E.nothing_out(c5, m, m1, j, tag, z, wait0, 0n, 1n, wait1, f1, f1, f5, quiet_later(c5, m, j, ec), room), sum, spare_end(u, M.len(rest), f1, mm, spare))
    case True{} 0n:
      done0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, 0n, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, yy, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, all, mine, other, ins, lane, open,
        E.nothing_out(c5, 0n, m1, j, tag, z, wait0, 0n, 1n, wait1, f1, f1, f5, quiet_none(c5, j), room), sum, spare_end(u, M.len(rest), f1, mm, spare))
    case True{} 1n++h:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, ob, s, sf), tk, 0n, Q.west(), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low5)), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), Q.lays0(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, turn, rest, done, sold)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dumped(_, P.oven(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      hands0(Q.lets_in(u, U32.is_le(M.gap(), low5)), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, yy, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, {==}, gear, all, mine, other, ins, lane, open, room, sum, spare)

# ---- A craft in work ----


def works0(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +i: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +pace: {C.cut(C.stepped(t, p)) == P.turned(t, ps0) : U32}, did: H.Worked(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), 1n+a, A.pred(wait0), d0, e, f4),
  +dn: S.Done(k, base, had0, d0), +tal: S.Tally(t, had0, 1n+i, c0), +wound: C.Wound(t, i, A.pred(wait0), C.cut(C.stepped(t, p))), +w39: T.Le(wait0, 39n), room: E.Room(c5, m, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Moved{Q.crusher(1n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  fires0(B.fire_of(tk), m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, 1n+a, C.cut(C.stepped(t, p)), turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, i, A.pred(wait0), y, c0, 1n, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, all,
    (st, ((S.done_work(k, base, had0, d0, y, less, dn), S.tally_work(t, had0, i, c0, tal)), ((wound, pred_39(wait0, w39)), (pace, K.chill_off(B.warm_of(tk), k, y))))), other, ins, lane, open,
    E.turns(c5, m, m1, j, tag, z, wait0, 1n, wait1, f1, f1, f5, f5few, room), sum, spare(u, M.len(rest), f1, mm, few))

def warms0(left0: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), 1n+a, wait0, d0, e, 1n, f4), +dn: S.Done(k, base, had0, d0), +tal: S.Tally(t, had0, left0, c0), +wound: C.Wound(t, left0, wait0, p), +w39: T.Le(wait0, 39n), +same: {p == ps0 : U32}, room: E.Room(c5, m, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Moved{Q.crusher(1n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  match left0:
    case 0n:
      Empty.absurd(W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Moved{Q.crusher(1n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))), M.clash(K.some_left(0n, t, wait0, p, wound)))
    case 1n++i:
      works0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, i, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, K.paced_at(t, ps0, p, True{}, same, on),
        H.works(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, wait0, d0, e, f4, st), dn, tal,
        T.second(T.Le(1n, i), C.Wound(t, i, A.pred(wait0), C.cut(C.stepped(t, p))), C.wound_on(t, i, wait0, p, wound, on)), w39, room, sum, few)

# ---- The end of a craft ----


# The new sand lies on the belt out ...
def laid0(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == True{} : Bool}, +y: Nat, mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, 39n, y, e, 0n, f4), W.Own(t, tk, k, base, ps0, had0, C.cut((C.stepped(t, p) - C.full(t) : U32)), C.ticks(t), 39n, y, 1n+c0, 1n, 0n)), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm), made: &tag2:Nat -> &z2:Nat -> E.Room(12n+c5, m, m1, j, tag2, z2, 39n, 0n, 1n, wait1, f1, f1, f5)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Moved{Q.crusher(a, m, C.cut((C.stepped(t, p) - C.full(t) : U32)), 1n+0n), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}))):
  (+tag2, more1) = made
  (+z2, room2) = more1
  +f5b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 5n) : Nat}
  +longer = {W.len_more(u, U32.is_le(M.gap(), low5), ec) : {P.len(La.more(u)) == 1n+P.len(u) : Nat}}
  fires0(B.fire_of(tk), m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), 1n+0n, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6, sold, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), done, mm, C.ticks(t), 39n, y, 1n+c0, 1n, left1, wait1, d1, c1, y1, e, 12n+c5, z2, tag2, f1, f4, f5b, h6, f7, fj, gear, (%Equal.sym(Nat, Q.nap_of(La.more(u), 0n), 0n, W.nap_more(u)) : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), _, n6, 0n], [0n, f1, 0n, 0n, f4, f5b, h6, f7], M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 0n <> done); U.woke(5n, Nat.is_eq(Q.nap_of(u, n5), 60n), [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done, {==}, {==}, all)),
    mine, other, ins, La.lane_more(s, o1, gp, v, v1, v2, v4, gear, u, c5, free_in(u, U32.is_le(M.gap(), low5), ec), lane), Unit{},
    E.room_up(11n+c5, m, m1, j, tag2, z2, 39n, 0n, 1n, wait1, f1, f1, f5, f5b, turn_up(Nat.is_eq(Q.nap_of(u, n5), 60n), rest, 0n <> done, 0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, 0n, f1, 0n, 0n, f4, f5, h6, f7, all), room2),
    (%Equal.sym(Nat, P.len(La.more(u)), 1n+P.len(u), longer) : T.Le(Nat.add(1n+c0, c1), Nat.add(_, Nat.add(Nat.add(m, m1), Nat.add(sold, was))))
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m, m1, sold, was], (sum, Unit{}), {==})),
    spare_more(u, M.len(M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest)), f1, mm, spare_woke(u, n5, rest, f1, mm, spare(u, M.len(rest), f1, mm, few))))

# ... or the belt has no room, and the pulverizer keeps it.
def kept0(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == False{} : Bool}, +y: Nat, mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, 39n, y, e, 0n, f4), W.Own(t, tk, k, base, ps0, had0, C.cut((C.stepped(t, p) - C.full(t) : U32)), C.ticks(t), 39n, y, 1n+c0, 1n, 0n)), +room: E.Room(c5, m, m1, j, tag, z, 0n, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm), not: Shut(c5)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Moved{Q.crusher(a, 1n+m, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  (+c, its_) = not
  +its = {its_ : {c5 == 1n+c : Nat}}
  fires0(B.fire_of(tk), 1n+m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, C.ticks(t), 39n, y, 1n+c0, 1n, left1, wait1, d1, c1, y1, e, c5, Nat.add(17n, z), 2n, f1, f4, f5, h6, f7, fj, gear, all,
    mine, other, ins, lane, open,
    (%Equal.sym(Nat, c5, 1n+c, its) : E.Room(_, 1n+m, m1, j, 2n, Nat.add(17n, z), 39n, 0n, 1n, wait1, f1, f1, f5)
      E.keeps(c, m, m1, j, tag, z, 0n, 1n, wait1, f1, f1, f5, f5few, wo39, (%its : E.Room(_, m, m1, j, tag, z, 0n, 1n, 1n, wait1, f1, f1, f5); room))),
    T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m, m1, sold, was], (sum, Unit{}), {==}),
    spare_kept(u, U32.is_le(M.gap(), low5), ec, M.len(rest), f1, mm, fewer(M.len(rest), f1, mm, few)))

def goes0(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == c : Bool}, +y: Nat, mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, 39n, y, e, 0n, f4), W.Own(t, tk, k, base, ps0, had0, C.cut((C.stepped(t, p) - C.full(t) : U32)), C.ticks(t), 39n, y, 1n+c0, 1n, 0n)), +room: E.Room(c5, m, m1, j, tag, z, 0n, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.crafted(Q.sent_if(c, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), P.oven(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      laid0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, ec, y, mine, sum, few,
        lay_any(c5, m, m1, j, tag, z, 1n, wait1, f1, f1, f5, f5few, wo39, room))
    case False{}:
      kept0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, ec, y, mine, room, sum, few, shut(c5, u, low5, o1, v, v1, v2, v4, lane, open, ec))

def over0(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +pace: {C.cut((C.stepped(t, p) - C.full(t) : U32)) == P.turned(t, ps0) : U32}, did: H.Worked(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, 39n, d0, e, f4),
  +dn: S.Done(k, base, had0, d0), +tal: S.Tally(t, had0, left0, c0), +some: T.Le(1n, left0), +wound: C.Wound(t, C.ticks(t), 39n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(c5, m, m1, j, tag, z, 0n, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.crafted(G.unload(Q.parts(t, ob, s, sf), tk, 0n, Q.west(), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), P.oven(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  (+y, both) = did
  (less, st) = both
  %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, ob, s, sf), tk, 0n, Q.west(), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low5)), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), Q.lays0(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, turn, rest, done, sold)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.crafted(_, P.oven(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
  goes0(Q.lets_in(u, U32.is_le(M.gap(), low5)), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, {==}, y,
    (st, ((S.done_work(k, base, had0, d0, y, less, dn), S.tally_over(t, had0, left0, c0, some, tal)), ((wound, {==}), (pace, K.chill_off(B.warm_of(tk), k, y))))), room, sum, few)

def heats0(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), 1n+a, wait0, d0, e, 1n, f4), +dn: S.Done(k, base, had0, d0), +tal: S.Tally(t, had0, left0, c0), +wound: C.Wound(t, left0, wait0, p), +w39: T.Le(wait0, 39n), +same: {p == ps0 : U32}, room: E.Room(c5, m, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.heat(c, P.oven(), [m, 1n+a], C.stepped(t, p), C.full(t), turn, Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      warms0(left0, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, ec, st, dn, tal, wound, w39, same, room, sum, few)
    case False{}:
      +none = {no_wait(wait0, t, left0, p, wound, ec) : {wait0 == 0n : Nat}}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, K.sub_zero(m)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.crafted(G.unload(Q.parts(t, ob, s, sf), tk, 0n, Q.west(), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), P.oven(), [_, Nat.sub(a, 0n)], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      %Equal.sym(Nat, Nat.sub(a, 0n), a, K.sub_zero(a)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.crafted(G.unload(Q.parts(t, ob, s, sf), tk, 0n, Q.west(), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), P.oven(), [m, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      over0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, K.paced_at(t, ps0, p, False{}, same, ec),
        H.ends(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, d0, e, f4, (%none : X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), 1n+a, _, d0, e, 1n, f4); st)), dn, tal, K.some_left(left0, t, wait0, p, wound), C.wound_over(t, left0, wait0, p, wound, ec),
        (%none : E.Room(c5, m, m1, j, tag, z, _, 1n, 1n, wait1, f1, f1, f5); room), sum, few)

# ---- Its turn ----


# It has no scrap, or no power yet.
def lazy0(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +low: T.Le(d0, Nat.mul(80n, k)), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, wait0, d0, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, 0n, 1n), room: E.Room(c5, m, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Moved{Q.crusher(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  fires0(B.fire_of(tk), m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, 0n, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, all,
    (H.waits(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, wait0, d0, e, 1n, f4, low, st), own_idle(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, mine)), other, ins, lane, open,
    E.idles(c5, m, m1, j, tag, z, wait0, 1n, wait1, f1, f1, f5, room), sum, spare(u, M.len(rest), f1, mm, few))

def cooks0(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +cold: P.Chill(c, 1n, k, d0), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), 1n+a, wait0, d0, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, 0n, 1n), room: E.Room(c5, m, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.cook(c, P.oven(), [m, 1n+a], p, turn, C.gain(t), C.full(t), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      ((dn, tal), ((wound, w39), ((same, nil), chill))) = mine
      heats0(U32.is_lt(C.stepped(t, p), C.full(t)), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, {==}, st, dn, tal, wound, w39, same, room, sum, few)
    case False{}:
      lazy0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, 1n+a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, cold, st, mine, room, sum, few)

def turn0(a: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +m2: T.Le(m, 2n), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, wait0, d0, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, 0n, 1n), room: E.Room(c5, m, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a, m, p, turn)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.west()}}, Q.parts(t, ob, s, sf), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  match a:
    case 0n:
      %Equal.sym(Bool, ((B.warm_of(tk) && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 0n) && True{}))), False{}, lacks(m, B.warm_of(tk), m2)) :
        W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.cook(_, P.oven(), [m, 0n], p, turn, C.gain(t), C.full(t), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      lazy0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, 0n, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, idle_low(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), wait0, d0, e, f4, st), st, mine, room, sum, few)
    case 1n++a:
      %Equal.sym(Bool, ((B.warm_of(tk) && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 1n+a) && True{}))), B.warm_of(tk), starts(m, a, B.warm_of(tk), m2)) :
        W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.cook(_, P.oven(), [m, 1n+a], p, turn, C.gain(t), C.full(t), Q.parts(t, ob, s, sf), tk, 0n, Q.west(), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      cooks0(B.warm_of(tk), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, chill_of(t, tk, k, base, ps0, had0, p, left0, wait0, d0, c0, 0n, 1n, mine), st, mine, room, sum, few)

def turned0(+y0: Nat, +nil: {y0 == 0n : Nat}, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait1, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, 1n),
  +room: E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a0, m0, p0, t0)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.west()}}, Q.parts(t, ob, s, sf), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  turn0(a0, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, m0, p0, t0, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open,
    at_most(m0, m1, E.holds_few(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, f1, f1, f5, f5few, top_of(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, 1n, mine), wo39, room)),
    st, (%nil : W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, _, 1n); mine), room, sum, few)

def takes0(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 0n <> rest, done), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a0, m0, p0, t0)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.west()}}, Q.parts(t, ob, s, sf), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  (all_, (((st_, mine_), other_), (ins, ((lane, open), (room_, sum_))))) = h
  +all0 = {all_ : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], 0n <> rest, done)}
  +got = {U.had(0n, [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], rest, done, 0n, {==}, all0) : M.Both({f0 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done))}
  +one = {T.first({f0 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), got) : {f0 == 1n : Nat}}
  +all = {T.second({f0 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done), got) : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [0n, f1, 0n, 0n, f4, f5, h6, f7], rest, 0n <> done)}
  +other = {other_ : M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1))}
  +mine = {(%one : W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, _); mine_) : W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, 1n)}
  turned0(y0, idle_yet(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, mine), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, y1, e, c5, z, tag, f1, f4, f5, h6, f7, fj, gear,
    once5(0n <> rest, done, 0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, all0),
    top_of(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1, T.second(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1), other)), all, other, ins, lane, open,
    (%one : X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, _, f4); st_), mine,
    (%one : E.Room(c5, m0, m1, j, tag, z, wait0, _, _, wait1, f1, f1, f5); room_),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m0, m1, sold, was], (sum_, Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.K{1n}, T.V{3n}}], [M.len(rest), f1, mm, f0], (few, (A.le_of_eq(1n, f0, Equal.sym(Nat, f0, 1n, one)), Unit{})), {==}))

# ---- The right pulverizer ----


# Its turn is over.
def done1(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +yy: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a, wait1, d1, e, 0n, f4), W.Own(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, yy, 0n)), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)),
  room: E.Room(c5, m, m0, j, tag, z, wait1, 0n, 0n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), f0), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.Moved{Q.crusher(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}})):
  (W.St{a0, m0, p0, t0, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, yy, e, c5, z, E.swap_tag(tag), f0, 0n, f4, f5, h6, f7}, (rest, (1n <> done, ({==},
    ((all, ((other, mine), (ins, ((lane, open), (E.room_swap(c5, m, m0, j, tag, z, wait1, 0n, 0n, wait0, f0, f0, f5, room),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m0, m, sold, was], (sum, Unit{}), {==})))))),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [M.len(rest), f0, mm], (few, Unit{}), {==})))))))

# It hands one out, or nobody takes it.

# The belt with one more on it.

def hands1(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +h: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +yy: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == c : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done),
  mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a, wait1, d1, e, 0n, f4), W.Own(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, yy, 0n)), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), room: E.Room(c5, 1n+h, m0, j, tag, z, wait1, 0n, 1n, wait0, f0, f0, f5),
  +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m0), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f0, mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dumped(Q.sent_if(c, Q.place(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), P.oven(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      +f5b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 5n) : Nat}
      +longer = {W.len_more(u, U32.is_le(M.gap(), low5), ec) : {P.len(La.more(u)) == 1n+P.len(u) : Nat}}
      %Equal.sym(Nat, Nat.sub(h, 0n), h, K.sub_zero(h)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.Moved{Q.crusher(a, _, p, 1n+Q.place(ob)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}))
      done1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, 1n+Q.place(ob), b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6, sold, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), done, mm, left1, wait1, d1, c1, yy, left0, wait0, d0, c0, y0, e, 12n+c5, z, tag, f0, f4, f5b, h6, f7, (%Equal.sym(Nat, Q.nap_of(La.more(u), 0n), 0n, W.nap_more(u)) : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), _, n6, 0n], [f0, 0n, 0n, 0n, f4, f5b, h6, f7], M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 1n <> done); U.woke(5n, Nat.is_eq(Q.nap_of(u, n5), 60n), [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done, {==}, {==}, all)),
        mine, other, ins, La.lane_more(s, o1, gp, v, v1, v2, v4, gear, u, c5, free_in(u, U32.is_le(M.gap(), low5), ec), lane), Unit{},
        E.room_up(11n+c5, h, m0, j, tag, z, wait1, 0n, 0n, wait0, f0, f0, f5, f5b, turn_up(Nat.is_eq(Q.nap_of(u, n5), 60n), rest, 1n <> done, 0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, 0n, 0n, 0n, f4, f5, h6, f7, all), hand_any(c5, h, m0, j, tag, z, wait1, 0n, 1n, wait0, f0, f0, f5, room)),
        (%Equal.sym(Nat, P.len(La.more(u)), 1n+P.len(u), longer) : T.Le(Nat.add(c1, c0), Nat.add(_, Nat.add(Nat.add(h, m0), Nat.add(sold, was))))
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), h, m0, sold, was], (sum, Unit{}), {==})),
        spare_woke(u, n5, rest, f0, mm, spare))
    case False{}:
      done1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, 1n+h, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, yy, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, all, mine, other, ins, lane, open,
        E.nothing_out(c5, 1n+h, m0, j, tag, z, wait1, 0n, 1n, wait0, f0, f0, f5, quiet_shut(c5, 1n+h, j, shut(c5, u, low5, o1, v, v1, v2, v4, lane, open, ec)), room), sum, spare_end(u, M.len(rest), f0, mm, spare))

# Every 5 ticks, if it holds some.
def fires1(c: Bool, m: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +yy: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +ec: {c == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done),
  mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a, wait1, d1, e, 0n, f4), W.Own(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, yy, 0n)), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), room: E.Room(c5, m, m0, j, tag, z, wait1, 0n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f0, mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(c, Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Moved{Q.crusher(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  match c m:
    case False{} +m:
      done1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, yy, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, all, mine, other, ins, lane, open,
        E.nothing_out(c5, m, m0, j, tag, z, wait1, 0n, 1n, wait0, f0, f0, f5, quiet_later(c5, m, j, ec), room), sum, spare_end(u, M.len(rest), f0, mm, spare))
    case True{} 0n:
      done1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, 0n, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, yy, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, all, mine, other, ins, lane, open,
        E.nothing_out(c5, 0n, m0, j, tag, z, wait1, 0n, 1n, wait0, f0, f0, f5, quiet_none(c5, j), room), sum, spare_end(u, M.len(rest), f0, mm, spare))
    case True{} 1n++h:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low5)), Q.place(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), Q.lays1(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, turn, rest, done, sold)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dumped(_, P.oven(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      hands1(Q.lets_in(u, U32.is_le(M.gap(), low5)), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, yy, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, {==}, gear, all, mine, other, ins, lane, open, room, sum, spare)

# ---- A craft in work ----


def works1(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +i: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +pace: {C.cut(C.stepped(t, p)) == P.turned(t, ps1) : U32}, did: H.Worked(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), 1n+a, A.pred(wait1), d1, e, f4),
  +dn: S.Done(k, base, had1, d1), +tal: S.Tally(t, had1, 1n+i, c1), +wound: C.Wound(t, i, A.pred(wait1), C.cut(C.stepped(t, p))), +w39: T.Le(wait1, 39n), room: E.Room(c5, m, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Moved{Q.crusher(1n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  fires1(B.fire_of(tk), m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, 1n+a, C.cut(C.stepped(t, p)), turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, i, A.pred(wait1), y, c1, 1n, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, all,
    (st, ((S.done_work(k, base, had1, d1, y, less, dn), S.tally_work(t, had1, i, c1, tal)), ((wound, pred_39(wait1, w39)), (pace, K.chill_off(B.warm_of(tk), k, y))))), other, ins, lane, open,
    E.turns(c5, m, m0, j, tag, z, wait1, 1n, wait0, f0, f0, f5, f5few, room), sum, spare(u, M.len(rest), f0, mm, few))

def warms1(left1: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +st: X.Side(k, g, Nat.add(P.len(r), l), b, 1n+a, wait1, d1, e, 1n, f4), +dn: S.Done(k, base, had1, d1), +tal: S.Tally(t, had1, left1, c1), +wound: C.Wound(t, left1, wait1, p), +w39: T.Le(wait1, 39n), +same: {p == ps1 : U32}, room: E.Room(c5, m, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Moved{Q.crusher(1n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  match left1:
    case 0n:
      Empty.absurd(W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Moved{Q.crusher(1n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))), M.clash(K.some_left(0n, t, wait1, p, wound)))
    case 1n++i:
      works1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, i, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, K.paced_at(t, ps1, p, True{}, same, on),
        H.works(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, wait1, d1, e, f4, st), dn, tal,
        T.second(T.Le(1n, i), C.Wound(t, i, A.pred(wait1), C.cut(C.stepped(t, p))), C.wound_on(t, i, wait1, p, wound, on)), w39, room, sum, few)

# ---- The end of a craft ----


# The new sand lies on the belt out ...
def laid1(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == True{} : Bool}, +y: Nat, mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a, 39n, y, e, 0n, f4), W.Own(t, tk, k, base, ps1, had1, C.cut((C.stepped(t, p) - C.full(t) : U32)), C.ticks(t), 39n, y, 1n+c1, 1n, 0n)), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm), made: &tag2:Nat -> &z2:Nat -> E.Room(12n+c5, m, m0, j, tag2, z2, 39n, 0n, 1n, wait0, f0, f0, f5)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Moved{Q.crusher(a, m, C.cut((C.stepped(t, p) - C.full(t) : U32)), 1n+Q.place(ob)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}))):
  (+tag2, more1) = made
  (+z2, room2) = more1
  +f5b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 5n) : Nat}
  +longer = {W.len_more(u, U32.is_le(M.gap(), low5), ec) : {P.len(La.more(u)) == 1n+P.len(u) : Nat}}
  fires1(B.fire_of(tk), m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), 1n+Q.place(ob), b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6, sold, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), done, mm, C.ticks(t), 39n, y, 1n+c1, 1n, left0, wait0, d0, c0, y0, e, 12n+c5, z2, tag2, f0, f4, f5b, h6, f7, fj, gear, (%Equal.sym(Nat, Q.nap_of(La.more(u), 0n), 0n, W.nap_more(u)) : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), _, n6, 0n], [f0, 0n, 0n, 0n, f4, f5b, h6, f7], M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), 1n <> done); U.woke(5n, Nat.is_eq(Q.nap_of(u, n5), 60n), [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done, {==}, {==}, all)),
    mine, other, ins, La.lane_more(s, o1, gp, v, v1, v2, v4, gear, u, c5, free_in(u, U32.is_le(M.gap(), low5), ec), lane), Unit{},
    E.room_up(11n+c5, m, m0, j, tag2, z2, 39n, 0n, 1n, wait0, f0, f0, f5, f5b, turn_up(Nat.is_eq(Q.nap_of(u, n5), 60n), rest, 1n <> done, 0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, 0n, 0n, 0n, f4, f5, h6, f7, all), room2),
    (%Equal.sym(Nat, P.len(La.more(u)), 1n+P.len(u), longer) : T.Le(Nat.add(1n+c1, c0), Nat.add(_, Nat.add(Nat.add(m, m0), Nat.add(sold, was))))
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), m, m0, sold, was], (sum, Unit{}), {==})),
    spare_more(u, M.len(M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest)), f0, mm, spare_woke(u, n5, rest, f0, mm, spare(u, M.len(rest), f0, mm, few))))

# ... or the belt has no room, and the pulverizer keeps it.
def kept1(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == False{} : Bool}, +y: Nat, mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a, 39n, y, e, 0n, f4), W.Own(t, tk, k, base, ps1, had1, C.cut((C.stepped(t, p) - C.full(t) : U32)), C.ticks(t), 39n, y, 1n+c1, 1n, 0n)), +room: E.Room(c5, m, m0, j, tag, z, 0n, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm), not: Shut(c5)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Moved{Q.crusher(a, 1n+m, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  (+c, its_) = not
  +its = {its_ : {c5 == 1n+c : Nat}}
  fires1(B.fire_of(tk), 1n+m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, C.ticks(t), 39n, y, 1n+c1, 1n, left0, wait0, d0, c0, y0, e, c5, Nat.add(17n, z), 2n, f0, f4, f5, h6, f7, fj, gear, all,
    mine, other, ins, lane, open,
    (%Equal.sym(Nat, c5, 1n+c, its) : E.Room(_, 1n+m, m0, j, 2n, Nat.add(17n, z), 39n, 0n, 1n, wait0, f0, f0, f5)
      E.keeps(c, m, m0, j, tag, z, 0n, 1n, wait0, f0, f0, f5, f5few, wo39, (%its : E.Room(_, m, m0, j, tag, z, 0n, 1n, 1n, wait0, f0, f0, f5); room))),
    T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), m, m0, sold, was], (sum, Unit{}), {==}),
    spare_kept(u, U32.is_le(M.gap(), low5), ec, M.len(rest), f0, mm, fewer(M.len(rest), f0, mm, few)))

def goes1(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {Q.lets_in(u, U32.is_le(M.gap(), low5)) == c : Bool}, +y: Nat, mine: M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a, 39n, y, e, 0n, f4), W.Own(t, tk, k, base, ps1, had1, C.cut((C.stepped(t, p) - C.full(t) : U32)), C.ticks(t), 39n, y, 1n+c1, 1n, 0n)), +room: E.Room(c5, m, m0, j, tag, z, 0n, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.crafted(Q.sent_if(c, Q.place(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), P.oven(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      laid1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, ec, y, mine, sum, few,
        lay_any(c5, m, m0, j, tag, z, 1n, wait0, f0, f0, f5, f5few, wo39, room))
    case False{}:
      kept1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, ec, y, mine, room, sum, few, shut(c5, u, low5, o1, v, v1, v2, v4, lane, open, ec))

def over1(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +pace: {C.cut((C.stepped(t, p) - C.full(t) : U32)) == P.turned(t, ps1) : U32}, did: H.Worked(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, 39n, d1, e, f4),
  +dn: S.Done(k, base, had1, d1), +tal: S.Tally(t, had1, left1, c1), +some: T.Le(1n, left1), +wound: C.Wound(t, C.ticks(t), 39n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(c5, m, m0, j, tag, z, 0n, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.crafted(G.unload(Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), P.oven(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  (+y, both) = did
  (less, st) = both
  %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low5)), Q.place(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), Q.low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(Q.nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}), Q.lays1(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, turn, rest, done, sold)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.crafted(_, P.oven(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
  goes1(Q.lets_in(u, U32.is_le(M.gap(), low5)), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, {==}, y,
    (st, ((S.done_work(k, base, had1, d1, y, less, dn), S.tally_over(t, had1, left1, c1, some, tal)), ((wound, {==}), (pace, K.chill_off(B.warm_of(tk), k, y))))), room, sum, few)

def heats1(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +st: X.Side(k, g, Nat.add(P.len(r), l), b, 1n+a, wait1, d1, e, 1n, f4), +dn: S.Done(k, base, had1, d1), +tal: S.Tally(t, had1, left1, c1), +wound: C.Wound(t, left1, wait1, p), +w39: T.Le(wait1, 39n), +same: {p == ps1 : U32}, room: E.Room(c5, m, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.heat(c, P.oven(), [m, 1n+a], C.stepped(t, p), C.full(t), turn, Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      warms1(left1, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, ec, st, dn, tal, wound, w39, same, room, sum, few)
    case False{}:
      +none = {no_wait(wait1, t, left1, p, wound, ec) : {wait1 == 0n : Nat}}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, K.sub_zero(m)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.crafted(G.unload(Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), P.oven(), [_, Nat.sub(a, 0n)], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      %Equal.sym(Nat, Nat.sub(a, 0n), a, K.sub_zero(a)) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.crafted(G.unload(Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), P.oven(), [m, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      over1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, K.paced_at(t, ps1, p, False{}, same, ec),
        H.ends(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, d1, e, f4, (%none : X.Side(k, g, Nat.add(P.len(r), l), b, 1n+a, _, d1, e, 1n, f4); st)), dn, tal, K.some_left(left1, t, wait1, p, wound), C.wound_over(t, left1, wait1, p, wound, ec),
        (%none : E.Room(c5, m, m0, j, tag, z, _, 1n, 1n, wait0, f0, f0, f5); room), sum, few)

# ---- Its turn ----


# It has no scrap, or no power yet.
def lazy1(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +low: T.Le(d1, Nat.mul(80n, k)), +st: X.Side(k, g, Nat.add(P.len(r), l), b, a, wait1, d1, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, 0n, 1n), room: E.Room(c5, m, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Moved{Q.crusher(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}))):
  fires1(B.fire_of(tk), m, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, 0n, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, all,
    (H.waits(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, wait1, d1, e, 1n, f4, low, st), own_idle(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, mine)), other, ins, lane, open,
    E.idles(c5, m, m0, j, tag, z, wait1, 1n, wait0, f0, f0, f5, room), sum, spare(u, M.len(rest), f0, mm, few))

def cooks1(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +cold: P.Chill(c, 1n, k, d1), +st: X.Side(k, g, Nat.add(P.len(r), l), b, 1n+a, wait1, d1, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, 0n, 1n), room: E.Room(c5, m, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.cook(c, P.oven(), [m, 1n+a], p, turn, C.gain(t), C.full(t), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      ((dn, tal), ((wound, w39), ((same, nil), chill))) = mine
      heats1(U32.is_lt(C.stepped(t, p), C.full(t)), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, {==}, st, dn, tal, wound, w39, same, room, sum, few)
    case False{}:
      lazy1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, 1n+a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, cold, st, mine, room, sum, few)

def turn1(a: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +m2: T.Le(m, 2n), +st: X.Side(k, g, Nat.add(P.len(r), l), b, a, wait1, d1, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, 0n, 1n), room: E.Room(c5, m, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a, m, p, turn)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, ob, s, sf), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  match a:
    case 0n:
      %Equal.sym(Bool, ((B.warm_of(tk) && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 0n) && True{}))), False{}, lacks(m, B.warm_of(tk), m2)) :
        W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.cook(_, P.oven(), [m, 0n], p, turn, C.gain(t), C.full(t), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      lazy1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, 0n, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, idle_low(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), wait1, d1, e, f4, st), st, mine, room, sum, few)
    case 1n++a:
      %Equal.sym(Bool, ((B.warm_of(tk) && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 1n+a) && True{}))), B.warm_of(tk), starts(m, a, B.warm_of(tk), m2)) :
        W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.cook(_, P.oven(), [m, 1n+a], p, turn, C.gain(t), C.full(t), Q.parts(t, ob, s, sf), tk, 1n, Q.east(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))))
      cooks1(B.warm_of(tk), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open, chill_of(t, tk, k, base, ps1, had1, p, left1, wait1, d1, c1, 0n, 1n, mine), st, mine, room, sum, few)

def turned1(+y1: Nat, +nil: {y1 == 0n : Nat}, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +f5few: T.Le(f5, 1n), +wo39: T.Le(wait0, 39n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), other: M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +lane: La.Lane(o1, v, v1, v2, v4, u, c5), +open: La.Open(c5, Q.low_of(u, low5)), +st: X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, 1n, f4), +mine: W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, 1n),
  +room: E.Room(c5, m1, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m1, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a1, m1, p1, t1)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, ob, s, sf), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  turn1(a1, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, tag, f0, f4, f5, h6, f7, fj, gear, f5few, wo39, all, other, ins, lane, open,
    at_most(m1, m0, E.holds_few(c5, m1, m0, j, tag, z, wait1, 1n, 1n, wait0, f0, f0, f5, f5few, top_of(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, 1n, mine), wo39, room)),
    st, (%nil : W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, _, 1n); mine), room, sum, few)

def takes1(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 1n <> rest, done), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a1, m1, p1, t1)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, ob, s, sf), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  (all_, ((other_, (st_, mine_)), (ins, ((lane, open), (room_, sum_))))) = h
  +all0 = {all_ : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], 1n <> rest, done)}
  +got = {U.had(1n, [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], rest, done, 0n, {==}, all0) : M.Both({f1 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done))}
  +one = {T.first({f1 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), got) : {f1 == 1n : Nat}}
  +all = {T.second({f1 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done), got) : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, 0n, 0n, 0n, f4, f5, h6, f7], rest, 1n <> done)}
  +other = {other_ : M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0))}
  +mine = {(%one : W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, _); mine_) : W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, 1n)}
  turned1(y1, idle_yet(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, mine), t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, y0, e, c5, z, E.swap_tag(tag), f0, f4, f5, h6, f7, fj, gear,
    once5(1n <> rest, done, 0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, all0),
    top_of(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0, T.second(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), other)), all, other, ins, lane, open,
    (%one : X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, _, f4); st_), mine,
    (%one : E.Room(c5, m1, m0, j, E.swap_tag(tag), z, wait1, _, _, wait0, f0, f0, f5); E.room_swap(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5, room_)),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), m1, m0, sold, was], (sum_, Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.V{2n}}, T.Claim{T.K{1n}, T.V{3n}}], [M.len(rest), f0, mm, f1], (few, (A.le_of_eq(1n, f1, Equal.sym(Nat, f1, 1n, one)), Unit{})), {==}))

