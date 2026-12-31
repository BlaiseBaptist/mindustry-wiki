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
import ./PressTwin.bend as W
import ./PressShare.bend as H

# The turn of a press of PressPair: idle, at work, at the end of a craft, and what it hands out.
# Written by explore/graphite/proof/oven.py and pre.py.


# ---- Small sums ----

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

# Room for the turns still to come: a press with the belt empty may wake it.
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

def spare_woke(u: P.Ride, +n3: Nat, +rest: +List<Nat>, +f: Nat, +mm: Nat, +h: Spare(u, M.len(rest), f, mm)) -> T.Le(Nat.add(M.len(M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest)), f), mm):
  match u:
    case P.R0{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}], [M.len(M.wake(Nat.is_eq(n3, 60n), 3n, rest)), f, mm, M.len(rest)], (h, (O.len_woke(Nat.is_eq(n3, 60n), 3n, rest), Unit{})), {==})
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

def spare_more(u: P.Ride, +y: U32, +n: Nat, +f: Nat, +mm: Nat, +h: T.Le(Nat.add(n, f), mm)) -> Spare(Q.more(u, y), n, f, mm):
  match u:
    case P.R0{}:
      h
    case P.R1{x}:
      h
    case P.R2{x, y2}:
      h
    case P.R3{x, y2, z}:
      h

# Refused: then the belt isn't empty.
def Filled(u: P.Ride) -> Type:
  &c:Nat -> {P.len(u) == 1n+c : Nat}

def refused(u: P.Ride, +c: Bool, +h: {Q.lets_in(u, c) == False{} : Bool}) -> Filled(u):
  match u:
    case P.R0{}:
      Empty.absurd(Filled(P.R0{}), A.true_false(h))
    case P.R1{x}:
      (0n, {==})
    case P.R2{x, y}:
      (1n, {==})
    case P.R3{x, y, z}:
      (2n, {==})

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

# ---- What a press can start on ----

# It holds three graphite at most, and there is room for ten.
def starts(m: Nat, b: Nat, +few: T.Le(m, 3n)) -> {((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, 2n+b) && True{}))) == True{} : Bool}:
  match m b:
    case 0n 0n:
      {==}
    case 0n 1n+x:
      {==}
    case 1n 0n:
      {==}
    case 1n 1n+x:
      {==}
    case 2n 0n:
      {==}
    case 2n 1n+x:
      {==}
    case 3n 0n:
      {==}
    case 3n 1n+x:
      {==}
    case 4n+y b:
      Empty.absurd({((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(4n+y, 10n))) && (Nat.is_le(0n, 4n+y) && (Nat.is_le(2n, 2n+b) && True{}))) == True{} : Bool}, M.clash(few))

def lacks(m: Nat, a: Nat, +few: T.Le(m, 3n), +less: T.Le(a, 1n)) -> {((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, a) && True{}))) == False{} : Bool}:
  match m a:
    case 0n 0n:
      {==}
    case 0n 1n:
      {==}
    case 1n 0n:
      {==}
    case 1n 1n:
      {==}
    case 2n 0n:
      {==}
    case 2n 1n:
      {==}
    case 3n 0n:
      {==}
    case 3n 1n:
      {==}
    case 4n+y a:
      Empty.absurd({((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(4n+y, 10n))) && (Nat.is_le(0n, 4n+y) && (Nat.is_le(2n, a) && True{}))) == False{} : Bool}, M.clash(few))
    case m 2n+y:
      Empty.absurd({((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, 2n+y) && True{}))) == False{} : Bool}, M.clash(less))

# ---- When a craft ends, the last one ended 40 ticks before ----

def no_wait(wait: Nat, +t: M.Timing, +left: Nat, +p: U32, w: C.Wound(t, left, wait, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> {wait == 0n : Nat}:
  match wait:
    case 0n:
      {==}
    case 1n++i:
      Empty.absurd({1n+i == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), True{}, C.calm_on(t, left, i, p, w)), ends)))

def pred_40(wait: Nat, +h: T.Le(wait, 40n)) -> T.Le(A.pred(wait), 40n):
  match wait:
    case 0n:
      {==}
    case 1n++i:
      A.le_trans(i, 1n+i, 40n, A.le_succ(i), h)

# The belt is woken: its turn is to come at least as often as before.
def turn_up(+b: Bool, +todo: +List<Nat>, +done: +List<Nat>, +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, h: U.All([n0, n1, n2, n3, n4, n5, n6], [g0, g1, g2, g3, g4, g5, g6], todo, done)) -> T.Le(g3, L.count(M.wake(b, 3n, todo), 3n)):
  ((h0, (h1, (h2, ((one, its), more)))), low) = h
  %its : T.Le(_, L.count(M.wake(b, 3n, todo), 3n))
  U.count_woke(b, 3n, todo)

def once3(+g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, h: U.Once([g0, g1, g2, g3, g4, g5, g6])) -> T.Le(g3, 1n):
  (h0, (h1, (h2, (h3, more)))) = h
  h3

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

def none_left(+k: Nat, +g: Nat, +n: Nat, +y: Bool, +a: Nat, +d: Nat, +e: Nat, +f: Nat, +f4: Nat, st: X.Side(k, g, n, y, a, 0n, d, e, f, f4)) -> Empty:
  ((x, z), more) = st
  M.clash(z)

def at_most(+m: Nat, +o: Nat, +h: T.Le(Nat.add(m, o), 3n)) -> T.Le(m, 3n):
  T.lin(T.Claim{T.V{0n}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{3n}}], [m, o], (h, Unit{}), {==})

def other_wait(+t: M.Timing, +k: Nat, +g: Nat, +base: Nat, +n: Nat, +y: Bool, +a: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +e: Nat, +f: Nat, +f4: Nat, h: W.One(t, k, g, base, n, y, a, p, left, wait, d, c, e, f, f4)) -> T.Le(wait, 40n):
  (x, (y2, (w, z))) = h
  z

def second_(-A: Data, -B: Data, h: M.Both(A, B)) -> B:
  (a, b) = h
  b

def quiet_none(n: Nat, +j: Nat) -> E.Quiet(n, 0n, j):
  match n:
    case 0n:
      Unit{}
    case 1n+c:
      Unit{}

# ---- The left press ----


# Its turn is over.
def done0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), mine: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a, p, left0, wait0, d0, c0, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), m, m1, j, tag, z, eo, wait0, 0n, 0n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), f1), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.Moved{Q.oven(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}})):
  (W.St{a, m, p, turn, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, 0n, f1, f3, f4, h5, f6}, (rest, (0n <> done, ({==},
    ((all, ((mine, other), (ins, (outs, (room,
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m, m1, sold, was], (sum, Unit{}), {==})))))),
      few))))))

# It hands one out, or nobody takes it.

def holds0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +h: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), mine: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a, p, left0, wait0, d0, c0, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), 1n+h, m1, j, tag, z, eo, wait0, 0n, 1n, wait1, f1, f1, f3),
  +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m1), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f1, mm), filled: Filled(u)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.Moved{Q.oven(a, 1n+h, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}})):
  (+c, its) = filled
  done0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, 1n+h, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, all, mine, other, ins, outs,
    E.nothing_out(P.len(u), 1n+h, m1, j, tag, z, eo, wait0, 0n, 1n, wait1, f1, f1, f3, (%Equal.sym(Nat, P.len(u), 1n+c, its) : E.Quiet(_, 1n+h, j); Unit{}), room), sum, spare_end(u, M.len(rest), f1, mm, spare))

def hands0(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +h: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == c : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done),
  mine: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a, p, left0, wait0, d0, c0, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), 1n+h, m1, j, tag, z, eo, wait0, 0n, 1n, wait1, f1, f1, f3),
  +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m1), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f1, mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dumped(Q.sent_if(c, oa, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), P.press(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      (out, long) = outs
      +f3b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 3n) : Nat}
      +got = {E.hands(P.len(u), h, m1, j, tag, z, eo, wait0, 0n, 1n, wait1, f1, f1, f3, 0n, long, room) :
        M.Both(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m1, j, tag, z, E.start(P.len(u), eo), wait0, 0n, 0n, wait1, f1, f1, f3))}
      +longer = {W.len_more(u, U32.is_lt(M.side_gap(), low3), M.middle(), ec) : {P.len(Q.more(u, M.middle())) == 1n+P.len(u) : Nat}}
      %Equal.sym(Nat, Nat.sub(h, 0n), h, sub_zero(h)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.Moved{Q.oven(a, _, p, Q.next_turn(oa)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}}))
      done0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, Q.next_turn(oa), b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5, sold, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), done, mm,
        left0, wait0, d0, c0, left1, wait1, d1, c1, e, E.start(P.len(u), eo), z, tag, f1, f3b, f4, h5, f6,
        (%Equal.sym(Nat, Q.nap_of(Q.more(u, M.middle()), 0n), 0n, W.nap_more(u, M.middle())) : U.All([0n, 0n, 60n, _, Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3b, f4, h5, f6], M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 0n <> done)
          U.woke(3n, Nat.is_eq(Q.nap_of(u, n3), 60n), [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done, {==}, {==}, all)),
        mine, other, ins, (W.outward_more(u, M.middle(), {==}, s, o1, gp, v, mid, eo, gear, out), T.first(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m1, j, tag, z, E.start(P.len(u), eo), wait0, 0n, 0n, wait1, f1, f1, f3), got)),
        (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, h, m1, j, tag, z, E.start(P.len(u), eo), wait0, 0n, 0n, wait1, f1, f1, f3b)
          E.room_up(P.len(u), h, m1, j, tag, z, E.start(P.len(u), eo), wait0, 0n, 0n, wait1, f1, f1, f3, f3b, turn_up(Nat.is_eq(Q.nap_of(u, n3), 60n), rest, 0n <> done, 0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, 0n, f1, 0n, f3, f4, h5, f6, all),
            T.second(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m1, j, tag, z, E.start(P.len(u), eo), wait0, 0n, 0n, wait1, f1, f1, f3), got))),
        (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : T.Le(Nat.add(c0, c1), Nat.add(_, Nat.add(Nat.add(h, m1), Nat.add(sold, was))))
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), h, m1, sold, was], (sum, Unit{}), {==})),
        spare_woke(u, n3, rest, f1, mm, spare))
    case False{}:
      holds0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, all, mine, other, ins, outs, room, sum, spare, refused(u, U32.is_lt(M.side_gap(), low3), ec))

# Every 5 ticks, if it holds some.
def fires0(c: Bool, m: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +ec: {c == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done),
  mine: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a, p, left0, wait0, d0, c0, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), m, m1, j, tag, z, eo, wait0, 0n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f1, mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(c, Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Moved{Q.oven(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  match c m:
    case False{} +m:
      done0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, all, mine, other, ins, outs,
        E.nothing_out(P.len(u), m, m1, j, tag, z, eo, wait0, 0n, 1n, wait1, f1, f1, f3, quiet_later(P.len(u), m, j, ec), room), sum, spare_end(u, M.len(rest), f1, mm, spare))
    case True{} 0n:
      done0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, 0n, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, all, mine, other, ins, outs,
        E.nothing_out(P.len(u), 0n, m1, j, tag, z, eo, wait0, 0n, 1n, wait1, f1, f1, f3, quiet_none(P.len(u), j), room), sum, spare_end(u, M.len(rest), f1, mm, spare))
    case True{} 1n++h:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), oa, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), Q.lays0(t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, rest, done, sold)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dumped(_, P.press(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))
      hands0(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, {==}, gear, all, mine, other, ins, outs, room, sum, spare)

# ---- A craft in work ----


def works0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +i: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), did: H.Worked(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), 2n+a, i, d0, e, f4, Nat.mul(1n, k)),
  +paid: S.Paid(k, base, 1n+i, d0, c0), +wound: C.Wound(t, i, A.pred(wait0), C.cut(C.stepped(t, p))), +w40: T.Le(wait0, 40n), room: E.Room(P.len(u), m, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Moved{Q.oven(2n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  fires0(B.fire_of(tk), m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, 2n+a, C.cut(C.stepped(t, p)), turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, i, A.pred(wait0), y, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, all,
    (st, (S.paid_work(k, base, i, d0, y, c0, less, paid), (wound, pred_40(wait0, w40)))), other, ins, outs,
    E.turns(P.len(u), m, m1, j, tag, z, eo, wait0, 1n, wait1, f1, f1, f3, f3few, room), sum, spare(u, M.len(rest), f1, mm, few))

def warms0(left0: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), 2n+a, left0, d0, e, 1n, f4), +paid: S.Paid(k, base, left0, d0, c0), +wound: C.Wound(t, left0, wait0, p), +w40: T.Le(wait0, 40n), room: E.Room(P.len(u), m, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Moved{Q.oven(2n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  match left0:
    case 0n:
      Empty.absurd(W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Moved{Q.oven(2n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))), none_left(k, g, Nat.add(P.len(r), l), Bool.not(b), 2n+a, d0, e, 1n, f4, st))
    case 1n++i:
      +both = {C.wound_on(t, i, wait0, p, wound, on) : M.Both(T.Le(1n, i), C.Wound(t, i, A.pred(wait0), C.cut(C.stepped(t, p))))}
      works0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, 1n+i, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, i, fj, gear, f3few, wo40, all, other, ins, outs,
        H.works(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, i, d0, e, f4, T.first(T.Le(1n, i), C.Wound(t, i, A.pred(wait0), C.cut(C.stepped(t, p))), both), st),
        paid, T.second(T.Le(1n, i), C.Wound(t, i, A.pred(wait0), C.cut(C.stepped(t, p))), both), w40, room, sum, few)

# ---- The end of a craft ----


# The new graphite lies on the belt out ...
def laid0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == True{} : Bool}, +y: Nat, st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, 90n, y, e, 0n, f4), paid: S.Paid(k, base, 90n, y, 1n+c0), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm), made: &tag2:Nat -> &z2:Nat -> M.Both(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), m, m1, j, tag2, z2, E.start(P.len(u), eo), 40n, 0n, 1n, wait1, f1, f1, f3))) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Moved{Q.oven(a, m, C.cut((C.stepped(t, p) - C.full(t) : U32)), Q.next_turn(oa)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}}))):
  (out, long) = outs
  (+tag2, more1) = made
  (+z2, more2) = more1
  (long2, room2) = more2
  +f3b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 3n) : Nat}
  +longer = {W.len_more(u, U32.is_lt(M.side_gap(), low3), M.middle(), ec) : {P.len(Q.more(u, M.middle())) == 1n+P.len(u) : Nat}}
  fires0(B.fire_of(tk), m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), Q.next_turn(oa), b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5, sold, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), done, mm,
    90n, 40n, y, 1n+c0, left1, wait1, d1, c1, e, E.start(P.len(u), eo), z2, tag2, f1, f3b, f4, h5, f6, fj, gear,
    (%Equal.sym(Nat, Q.nap_of(Q.more(u, M.middle()), 0n), 0n, W.nap_more(u, M.middle())) : U.All([0n, 0n, 60n, _, Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3b, f4, h5, f6], M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 0n <> done)
      U.woke(3n, Nat.is_eq(Q.nap_of(u, n3), 60n), [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done, {==}, {==}, all)),
    (st, (paid, (wound, {==}))), other, ins, (W.outward_more(u, M.middle(), {==}, s, o1, gp, v, mid, eo, gear, out), long2),
    (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, m, m1, j, tag2, z2, E.start(P.len(u), eo), 40n, 0n, 1n, wait1, f1, f1, f3b)
      E.room_up(P.len(u), m, m1, j, tag2, z2, E.start(P.len(u), eo), 40n, 0n, 1n, wait1, f1, f1, f3, f3b, turn_up(Nat.is_eq(Q.nap_of(u, n3), 60n), rest, 0n <> done, 0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, 0n, f1, 0n, f3, f4, h5, f6, all), room2)),
    (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : T.Le(Nat.add(1n+c0, c1), Nat.add(_, Nat.add(Nat.add(m, m1), Nat.add(sold, was))))
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m, m1, sold, was], (sum, Unit{}), {==})),
    spare_more(u, M.middle(), M.len(M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest)), f1, mm, spare_woke(u, n3, rest, f1, mm, spare(u, M.len(rest), f1, mm, few))))

# ... or the belt has no room, and the press keeps it.
def kept0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == False{} : Bool}, +y: Nat, st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, 90n, y, e, 0n, f4), paid: S.Paid(k, base, 90n, y, 1n+c0), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(P.len(u), m, m1, j, tag, z, eo, 0n, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm), filled: Filled(u)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Moved{Q.oven(a, 1n+m, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  (+c, its_) = filled
  +its = {its_ : {P.len(u) == 1n+c : Nat}}
  fires0(B.fire_of(tk), 1n+m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, 90n, 40n, y, 1n+c0, left1, wait1, d1, c1, e, eo, Nat.add(20n, z), 2n, f1, f3, f4, h5, f6, fj, gear, all,
    (st, (paid, (wound, {==}))), other, ins, outs,
    (%Equal.sym(Nat, P.len(u), 1n+c, its) : E.Room(_, 1n+m, m1, j, 2n, Nat.add(20n, z), eo, 40n, 0n, 1n, wait1, f1, f1, f3)
      E.keeps(c, m, m1, j, tag, z, eo, 0n, 1n, wait1, f1, f1, f3, f3few, wo40, (%its : E.Room(_, m, m1, j, tag, z, eo, 0n, 1n, 1n, wait1, f1, f1, f3); room))),
    T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m, m1, sold, was], (sum, Unit{}), {==}),
    spare_kept(u, U32.is_lt(M.side_gap(), low3), ec, M.len(rest), f1, mm, fewer(M.len(rest), f1, mm, few)))

def goes0(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == c : Bool}, +y: Nat, st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, 90n, y, e, 0n, f4), paid: S.Paid(k, base, 90n, y, 1n+c0), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(P.len(u), m, m1, j, tag, z, eo, 0n, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.crafted(Q.sent_if(c, oa, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), P.press(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      laid0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, ec, y, st, paid, wound, sum, few,
        E.lays(P.len(u), m, m1, j, tag, z, eo, 0n, 1n, wait1, f1, f1, f3, f3few, wo40, second_(W.Outward(o1, v, u, eo), T.Le(eo, 15n), outs), room))
    case False{}:
      kept0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, ec, y, st, paid, wound, room, sum, few, refused(u, U32.is_lt(M.side_gap(), low3), ec))

def over0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), did: H.Worked(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, 90n, d0, e, f4, Nat.mul(left0, k)),
  +paid: S.Paid(k, base, left0, d0, c0), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(P.len(u), m, m1, j, tag, z, eo, 0n, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.crafted(G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), P.press(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))):
  (+y, both) = did
  (less, st) = both
  %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), oa, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), Q.lays0(t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, rest, done, sold)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.crafted(_, P.press(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
  goes0(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, y, st, S.paid_over(k, base, left0, d0, y, c0, less, paid), wound, room, sum, few)

def heats0(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), 2n+a, left0, d0, e, 1n, f4), +paid: S.Paid(k, base, left0, d0, c0), +wound: C.Wound(t, left0, wait0, p), +w40: T.Le(wait0, 40n), room: E.Room(P.len(u), m, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.heat(c, P.press(), [m, 2n+a], C.stepped(t, p), C.full(t), turn, Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      warms0(left0, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, ec, st, paid, wound, w40, room, sum, few)
    case False{}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.crafted(G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), P.press(), [_, Nat.sub(a, 0n)], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
      %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.crafted(G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), P.press(), [m, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
      over0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, H.ends(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, left0, d0, e, f4, st), paid, C.wound_over(t, left0, wait0, p, wound, ec),
        (%no_wait(wait0, t, left0, p, wound, ec) : E.Room(P.len(u), m, m1, j, tag, z, eo, _, 1n, 1n, wait1, f1, f1, f3); room), sum, few)

# ---- Its turn ----


def lazy0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +less: T.Le(a, 1n), +m3: T.Le(m, 3n), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, left0, d0, e, 1n, f4), +paid: S.Paid(k, base, left0, d0, c0), +wound: C.Wound(t, left0, wait0, p), +w40: T.Le(wait0, 40n), room: E.Room(P.len(u), m, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a, m, p, turn)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.west(oa)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  %Equal.sym(Bool, ((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, a) && True{}))), False{}, lacks(m, a, m3, less)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.cook(_, P.press(), [m, a], p, turn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
  fires0(B.fire_of(tk), m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, all,
    (H.waits(k, g, X.behind(Bool.not(b)), X.who(Nat.add(P.len(r), l), Bool.not(b)), X.half(Nat.add(P.len(r), l), Bool.not(b)), a, left0, d0, e, 1n, f4, less, st), (paid, (wound, w40))), other, ins, outs,
    E.idles(P.len(u), m, m1, j, tag, z, eo, wait0, 1n, wait1, f1, f1, f3, room), sum, spare(u, M.len(rest), f1, mm, few))

def turn0(a: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait1, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +m3: T.Le(m, 3n), +st: X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a, left0, d0, e, 1n, f4), +paid: S.Paid(k, base, left0, d0, c0), +wound: C.Wound(t, left0, wait0, p), +w40: T.Le(wait0, 40n), room: E.Room(P.len(u), m, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, f1, f1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f1), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a, m, p, turn)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.west(oa)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  match a:
    case 0n:
      lazy0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, 0n, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, m3, st, paid, wound, w40, room, sum, few)
    case 1n:
      lazy0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, 1n, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, m3, st, paid, wound, w40, room, sum, few)
    case 2n++a:
      %Equal.sym(Bool, ((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, 2n+a) && True{}))), True{}, starts(m, a, m3)) :
        W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(0n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.cook(_, P.press(), [m, 2n+a], p, turn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, Q.west(oa), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
      heats0(U32.is_lt(C.stepped(t, p), C.full(t)), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, st, paid, wound, w40, room, sum, few)


def taken0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +f0: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), got: M.Both({f0 == 1n : Nat}, U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [0n, f1, 0n, f3, f4, h5, f6], rest, 0n <> done)), more: M.Both(M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), M.Both(M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), M.Both(M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), M.Both(E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3), T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))))))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a0, m0, p0, t0)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.west(oa)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  (+one, all_) = got
  (((st_, (paid_, (wound_, w40_))), other_), (ins_, (outs_, (room_, sum_)))) = more
  +w40 = {w40_ : T.Le(wait0, 40n)}
  +other = {other_ : W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)}
  +room = {room_ : E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3)}
  +wo40 = {other_wait(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4, other) : T.Le(wait1, 40n)}
  turn0(a0, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, m0, p0, t0, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, fj, gear, f3few, wo40, all_, other, ins_, outs_,
    at_most(m0, m1, E.holds_few(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3, f3few, w40, wo40, room)),
    (%one : X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, left0, d0, e, _, f4); st_), paid_, wound_, w40,
    (%one : E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, _, _, wait1, f1, f1, f3); room),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m0, m1, sold, was], (sum_, Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.K{1n}, T.V{3n}}], [M.len(rest), f1, mm, f0], (few, (A.le_of_eq(1n, f0, Equal.sym(Nat, f0, 1n, one)), Unit{})), {==}))

# ---- The right press ----


# Its turn is over.
def done1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), mine: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a, p, left1, wait1, d1, c1, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), m, m0, j, tag, z, eo, wait1, 0n, 0n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), f0), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.Moved{Q.oven(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}})):
  (W.St{a0, m0, p0, t0, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, E.swap_tag(tag), f0, 0n, f3, f4, h5, f6}, (rest, (1n <> done, ({==},
    ((all, ((other, mine), (ins, (outs, (E.room_swap(P.len(u), m, m0, j, tag, z, eo, wait1, 0n, 0n, wait0, f0, f0, f3, room),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c0, c1, P.len(u), m0, m, sold, was], (sum, Unit{}), {==})))))),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [M.len(rest), f0, mm], (few, Unit{}), {==})))))))

# It hands one out, or nobody takes it.

def holds1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +h: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), mine: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a, p, left1, wait1, d1, c1, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), 1n+h, m0, j, tag, z, eo, wait1, 0n, 1n, wait0, f0, f0, f3),
  +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m0), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f0, mm), filled: Filled(u)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.Moved{Q.oven(a, 1n+h, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}})):
  (+c, its) = filled
  done1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, 1n+h, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, all, mine, other, ins, outs,
    E.nothing_out(P.len(u), 1n+h, m0, j, tag, z, eo, wait1, 0n, 1n, wait0, f0, f0, f3, (%Equal.sym(Nat, P.len(u), 1n+c, its) : E.Quiet(_, 1n+h, j); Unit{}), room), sum, spare_end(u, M.len(rest), f0, mm, spare))

def hands1(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +h: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == c : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done),
  mine: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a, p, left1, wait1, d1, c1, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), 1n+h, m0, j, tag, z, eo, wait1, 0n, 1n, wait0, f0, f0, f3),
  +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m0), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f0, mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dumped(Q.sent_if(c, ob, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), P.press(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      (out, long) = outs
      +f3b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 3n) : Nat}
      +got = {E.hands(P.len(u), h, m0, j, tag, z, eo, wait1, 0n, 1n, wait0, f0, f0, f3, 0n, long, room) :
        M.Both(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m0, j, tag, z, E.start(P.len(u), eo), wait1, 0n, 0n, wait0, f0, f0, f3))}
      +longer = {W.len_more(u, U32.is_lt(M.side_gap(), low3), M.middle(), ec) : {P.len(Q.more(u, M.middle())) == 1n+P.len(u) : Nat}}
      %Equal.sym(Nat, Nat.sub(h, 0n), h, sub_zero(h)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.Moved{Q.oven(a, _, p, Q.next_turn(ob)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}}))
      done1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, Q.next_turn(ob), b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5, sold, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), done, mm,
        left1, wait1, d1, c1, left0, wait0, d0, c0, e, E.start(P.len(u), eo), z, tag, f0, f3b, f4, h5, f6,
        (%Equal.sym(Nat, Q.nap_of(Q.more(u, M.middle()), 0n), 0n, W.nap_more(u, M.middle())) : U.All([0n, 0n, 60n, _, Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3b, f4, h5, f6], M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 1n <> done)
          U.woke(3n, Nat.is_eq(Q.nap_of(u, n3), 60n), [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done, {==}, {==}, all)),
        mine, other, ins, (W.outward_more(u, M.middle(), {==}, s, o1, gp, v, mid, eo, gear, out), T.first(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m0, j, tag, z, E.start(P.len(u), eo), wait1, 0n, 0n, wait0, f0, f0, f3), got)),
        (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, h, m0, j, tag, z, E.start(P.len(u), eo), wait1, 0n, 0n, wait0, f0, f0, f3b)
          E.room_up(P.len(u), h, m0, j, tag, z, E.start(P.len(u), eo), wait1, 0n, 0n, wait0, f0, f0, f3, f3b, turn_up(Nat.is_eq(Q.nap_of(u, n3), 60n), rest, 1n <> done, 0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, 0n, 0n, f3, f4, h5, f6, all),
            T.second(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m0, j, tag, z, E.start(P.len(u), eo), wait1, 0n, 0n, wait0, f0, f0, f3), got))),
        (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : T.Le(Nat.add(c1, c0), Nat.add(_, Nat.add(Nat.add(h, m0), Nat.add(sold, was))))
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), h, m0, sold, was], (sum, Unit{}), {==})),
        spare_woke(u, n3, rest, f0, mm, spare))
    case False{}:
      holds1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, all, mine, other, ins, outs, room, sum, spare, refused(u, U32.is_lt(M.side_gap(), low3), ec))

# Every 5 ticks, if it holds some.
def fires1(c: Bool, m: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +ec: {c == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done),
  mine: W.One(t, k, g, base, Nat.add(P.len(r), l), b, a, p, left1, wait1, d1, c1, e, 0n, f4), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)),
  room: E.Room(P.len(u), m, m0, j, tag, z, eo, wait1, 0n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f0, mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(c, Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Moved{Q.oven(a, m, p, turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  match c m:
    case False{} +m:
      done1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, all, mine, other, ins, outs,
        E.nothing_out(P.len(u), m, m0, j, tag, z, eo, wait1, 0n, 1n, wait0, f0, f0, f3, quiet_later(P.len(u), m, j, ec), room), sum, spare_end(u, M.len(rest), f0, mm, spare))
    case True{} 0n:
      done1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, 0n, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, all, mine, other, ins, outs,
        E.nothing_out(P.len(u), 0n, m0, j, tag, z, eo, wait1, 0n, 1n, wait0, f0, f0, f3, quiet_none(P.len(u), j), room), sum, spare_end(u, M.len(rest), f0, mm, spare))
    case True{} 1n++h:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), ob, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), Q.lays1(t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, rest, done, sold)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dumped(_, P.press(), [1n+h, a], p, turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))
      hands1(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, h, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, {==}, gear, all, mine, other, ins, outs, room, sum, spare)

# ---- A craft in work ----


def works1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +i: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), did: H.Worked(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), 2n+a, i, d1, e, f4, Nat.mul(1n, k)),
  +paid: S.Paid(k, base, 1n+i, d1, c1), +wound: C.Wound(t, i, A.pred(wait1), C.cut(C.stepped(t, p))), +w40: T.Le(wait1, 40n), room: E.Room(P.len(u), m, m0, j, tag, z, eo, wait1, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Moved{Q.oven(2n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  fires1(B.fire_of(tk), m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, 2n+a, C.cut(C.stepped(t, p)), turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, i, A.pred(wait1), y, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, all,
    (st, (S.paid_work(k, base, i, d1, y, c1, less, paid), (wound, pred_40(wait1, w40)))), other, ins, outs,
    E.turns(P.len(u), m, m0, j, tag, z, eo, wait1, 1n, wait0, f0, f0, f3, f3few, room), sum, spare(u, M.len(rest), f0, mm, few))

def warms1(left1: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +st: X.Side(k, g, Nat.add(P.len(r), l), b, 2n+a, left1, d1, e, 1n, f4), +paid: S.Paid(k, base, left1, d1, c1), +wound: C.Wound(t, left1, wait1, p), +w40: T.Le(wait1, 40n), room: E.Room(P.len(u), m, m0, j, tag, z, eo, wait1, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Moved{Q.oven(2n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  match left1:
    case 0n:
      Empty.absurd(W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Moved{Q.oven(2n+a, m, C.cut(C.stepped(t, p)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))), none_left(k, g, Nat.add(P.len(r), l), b, 2n+a, d1, e, 1n, f4, st))
    case 1n++i:
      +both = {C.wound_on(t, i, wait1, p, wound, on) : M.Both(T.Le(1n, i), C.Wound(t, i, A.pred(wait1), C.cut(C.stepped(t, p))))}
      works1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, 1n+i, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, i, fj, gear, f3few, wo40, all, other, ins, outs,
        H.works(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, i, d1, e, f4, T.first(T.Le(1n, i), C.Wound(t, i, A.pred(wait1), C.cut(C.stepped(t, p))), both), st),
        paid, T.second(T.Le(1n, i), C.Wound(t, i, A.pred(wait1), C.cut(C.stepped(t, p))), both), w40, room, sum, few)

# ---- The end of a craft ----


# The new graphite lies on the belt out ...
def laid1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == True{} : Bool}, +y: Nat, st: X.Side(k, g, Nat.add(P.len(r), l), b, a, 90n, y, e, 0n, f4), paid: S.Paid(k, base, 90n, y, 1n+c1), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm), made: &tag2:Nat -> &z2:Nat -> M.Both(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), m, m0, j, tag2, z2, E.start(P.len(u), eo), 40n, 0n, 1n, wait0, f0, f0, f3))) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Moved{Q.oven(a, m, C.cut((C.stepped(t, p) - C.full(t) : U32)), Q.next_turn(ob)), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}}))):
  (out, long) = outs
  (+tag2, more1) = made
  (+z2, more2) = more1
  (long2, room2) = more2
  +f3b = {L.count(M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 3n) : Nat}
  +longer = {W.len_more(u, U32.is_lt(M.side_gap(), low3), M.middle(), ec) : {P.len(Q.more(u, M.middle())) == 1n+P.len(u) : Nat}}
  fires1(B.fire_of(tk), m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), Q.next_turn(ob), b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5, sold, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), done, mm,
    90n, 40n, y, 1n+c1, left0, wait0, d0, c0, e, E.start(P.len(u), eo), z2, tag2, f0, f3b, f4, h5, f6, fj, gear,
    (%Equal.sym(Nat, Q.nap_of(Q.more(u, M.middle()), 0n), 0n, W.nap_more(u, M.middle())) : U.All([0n, 0n, 60n, _, Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3b, f4, h5, f6], M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), 1n <> done)
      U.woke(3n, Nat.is_eq(Q.nap_of(u, n3), 60n), [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done, {==}, {==}, all)),
    (st, (paid, (wound, {==}))), other, ins, (W.outward_more(u, M.middle(), {==}, s, o1, gp, v, mid, eo, gear, out), long2),
    (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, m, m0, j, tag2, z2, E.start(P.len(u), eo), 40n, 0n, 1n, wait0, f0, f0, f3b)
      E.room_up(P.len(u), m, m0, j, tag2, z2, E.start(P.len(u), eo), 40n, 0n, 1n, wait0, f0, f0, f3, f3b, turn_up(Nat.is_eq(Q.nap_of(u, n3), 60n), rest, 1n <> done, 0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, 0n, 0n, f3, f4, h5, f6, all), room2)),
    (%Equal.sym(Nat, P.len(Q.more(u, M.middle())), 1n+P.len(u), longer) : T.Le(Nat.add(1n+c1, c0), Nat.add(_, Nat.add(Nat.add(m, m0), Nat.add(sold, was))))
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), m, m0, sold, was], (sum, Unit{}), {==})),
    spare_more(u, M.middle(), M.len(M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest)), f0, mm, spare_woke(u, n3, rest, f0, mm, spare(u, M.len(rest), f0, mm, few))))

# ... or the belt has no room, and the press keeps it.
def kept1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == False{} : Bool}, +y: Nat, st: X.Side(k, g, Nat.add(P.len(r), l), b, a, 90n, y, e, 0n, f4), paid: S.Paid(k, base, 90n, y, 1n+c1), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(P.len(u), m, m0, j, tag, z, eo, 0n, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm), filled: Filled(u)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Moved{Q.oven(a, 1n+m, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}}))):
  (+c, its_) = filled
  +its = {its_ : {P.len(u) == 1n+c : Nat}}
  fires1(B.fire_of(tk), 1n+m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, 90n, 40n, y, 1n+c1, left0, wait0, d0, c0, e, eo, Nat.add(20n, z), 2n, f0, f3, f4, h5, f6, fj, gear, all,
    (st, (paid, (wound, {==}))), other, ins, outs,
    (%Equal.sym(Nat, P.len(u), 1n+c, its) : E.Room(_, 1n+m, m0, j, 2n, Nat.add(20n, z), eo, 40n, 0n, 1n, wait0, f0, f0, f3)
      E.keeps(c, m, m0, j, tag, z, eo, 0n, 1n, wait0, f0, f0, f3, f3few, wo40, (%its : E.Room(_, m, m0, j, tag, z, eo, 0n, 1n, 1n, wait0, f0, f0, f3); room))),
    T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), m, m0, sold, was], (sum, Unit{}), {==}),
    spare_kept(u, U32.is_lt(M.side_gap(), low3), ec, M.len(rest), f0, mm, fewer(M.len(rest), f0, mm, few)))

def goes1(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {Q.lets_in(u, U32.is_lt(M.side_gap(), low3)) == c : Bool}, +y: Nat, st: X.Side(k, g, Nat.add(P.len(r), l), b, a, 90n, y, e, 0n, f4), paid: S.Paid(k, base, 90n, y, 1n+c1), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(P.len(u), m, m0, j, tag, z, eo, 0n, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.crafted(Q.sent_if(c, ob, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), P.press(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      laid1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, ec, y, st, paid, wound, sum, few,
        E.lays(P.len(u), m, m0, j, tag, z, eo, 0n, 1n, wait0, f0, f0, f3, f3few, wo40, second_(W.Outward(o1, v, u, eo), T.Le(eo, 15n), outs), room))
    case False{}:
      kept1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, ec, y, st, paid, wound, room, sum, few, refused(u, U32.is_lt(M.side_gap(), low3), ec))

def over1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), did: H.Worked(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, 90n, d1, e, f4, Nat.mul(left1, k)),
  +paid: S.Paid(k, base, left1, d1, c1), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), +room: E.Room(P.len(u), m, m0, j, tag, z, eo, 0n, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.crafted(G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), P.press(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))):
  (+y, both) = did
  (less, st) = both
  %Equal.sym(Maybe<&2, G.Sent>, G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), Q.sent_if(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), ob, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, Q.more(u, M.middle()), Q.low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(Q.nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}), Q.lays1(t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, rest, done, sold)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.crafted(_, P.press(), [m, a], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
  goes1(Q.lets_in(u, U32.is_lt(M.side_gap(), low3)), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, y, st, S.paid_over(k, base, left1, d1, y, c1, less, paid), wound, room, sum, few)

def heats1(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +st: X.Side(k, g, Nat.add(P.len(r), l), b, 2n+a, left1, d1, e, 1n, f4), +paid: S.Paid(k, base, left1, d1, c1), +wound: C.Wound(t, left1, wait1, p), +w40: T.Le(wait1, 40n), room: E.Room(P.len(u), m, m0, j, tag, z, eo, wait1, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.heat(c, P.press(), [m, 2n+a], C.stepped(t, p), C.full(t), turn, Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      warms1(left1, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, ec, st, paid, wound, w40, room, sum, few)
    case False{}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.crafted(G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), P.press(), [_, Nat.sub(a, 0n)], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
      %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.crafted(G.unload(Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), turn, G.only(0n, None{}), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), P.press(), [m, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
      over1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, H.ends(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, left1, d1, e, f4, st), paid, C.wound_over(t, left1, wait1, p, wound, ec),
        (%no_wait(wait1, t, left1, p, wound, ec) : E.Room(P.len(u), m, m0, j, tag, z, eo, _, 1n, 1n, wait0, f0, f0, f3); room), sum, few)

# ---- Its turn ----


def lazy1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +less: T.Le(a, 1n), +m3: T.Le(m, 3n), +st: X.Side(k, g, Nat.add(P.len(r), l), b, a, left1, d1, e, 1n, f4), +paid: S.Paid(k, base, left1, d1, c1), +wound: C.Wound(t, left1, wait1, p), +w40: T.Le(wait1, 40n), room: E.Room(P.len(u), m, m0, j, tag, z, eo, wait1, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a, m, p, turn)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  %Equal.sym(Bool, ((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, a) && True{}))), False{}, lacks(m, a, m3, less)) : W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.cook(_, P.press(), [m, a], p, turn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
  fires1(B.fire_of(tk), m, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, all,
    (H.waits(k, g, X.behind(b), X.who(Nat.add(P.len(r), l), b), X.half(Nat.add(P.len(r), l), b), a, left1, d1, e, 1n, f4, less, st), (paid, (wound, w40))), other, ins, outs,
    E.idles(P.len(u), m, m0, j, tag, z, eo, wait1, 1n, wait0, f0, f0, f3, room), sum, spare(u, M.len(rest), f0, mm, few))

def turn1(a: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m: Nat, +p: U32, +turn: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait0, 40n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done), other: W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), +m3: T.Le(m, 3n), +st: X.Side(k, g, Nat.add(P.len(r), l), b, a, left1, d1, e, 1n, f4), +paid: S.Paid(k, base, left1, d1, c1), +wound: C.Wound(t, left1, wait1, p), +w40: T.Le(wait1, 40n), room: E.Room(P.len(u), m, m0, j, tag, z, eo, wait1, 1n, 1n, wait0, f0, f0, f3), +sum: T.Le(Nat.add(c1, c0), Nat.add(P.len(u), Nat.add(Nat.add(m, m0), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f0), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a, m, p, turn)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  match a:
    case 0n:
      lazy1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, 0n, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, m3, st, paid, wound, w40, room, sum, few)
    case 1n:
      lazy1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, 1n, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, m3, st, paid, wound, w40, room, sum, few)
    case 2n++a:
      %Equal.sym(Bool, ((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, 2n+a) && True{}))), True{}, starts(m, a, m3)) :
        W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(1n, G.dump(B.fire_of(tk), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.cook(_, P.press(), [m, 2n+a], p, turn, C.gain(t), C.full(t), Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, Q.east(ob), G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))))
      heats1(U32.is_lt(C.stepped(t, p), C.full(t)), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, a, m, p, turn, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all, other, ins, outs, {==}, st, paid, wound, w40, room, sum, few)


def taken1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +f1: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), got: M.Both({f1 == 1n : Nat}, U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, 0n, 0n, f3, f4, h5, f6], rest, 1n <> done)), more: M.Both(M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), M.Both(M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), M.Both(M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), M.Both(E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3), T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))))))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a1, m1, p1, t1)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  (+one, all_) = got
  ((other_, (st_, (paid_, (wound_, w40_)))), (ins_, (outs_, (room_, sum_)))) = more
  +w40 = {w40_ : T.Le(wait1, 40n)}
  +other = {other_ : W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4)}
  +room = {E.room_swap(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3, room_) : E.Room(P.len(u), m1, m0, j, E.swap_tag(tag), z, eo, wait1, f1, f1, wait0, f0, f0, f3)}
  +wo40 = {other_wait(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4, other) : T.Le(wait0, 40n)}
  turn1(a1, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, E.swap_tag(tag), f0, f3, f4, h5, f6, fj, gear, f3few, wo40, all_, other, ins_, outs_,
    at_most(m1, m0, E.holds_few(P.len(u), m1, m0, j, E.swap_tag(tag), z, eo, wait1, f1, f1, wait0, f0, f0, f3, f3few, w40, wo40, room)),
    (%one : X.Side(k, g, Nat.add(P.len(r), l), b, a1, left1, d1, e, _, f4); st_), paid_, wound_, w40,
    (%one : E.Room(P.len(u), m1, m0, j, E.swap_tag(tag), z, eo, wait1, _, _, wait0, f0, f0, f3); room),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.Plus{T.V{5n}, T.V{6n}}}}}], [c1, c0, P.len(u), m1, m0, sold, was], (sum_, Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.V{2n}}, T.Claim{T.K{1n}, T.V{3n}}], [M.len(rest), f0, mm, f1], (few, (A.le_of_eq(1n, f1, Equal.sym(Nat, f1, 1n, one)), Unit{})), {==}))

