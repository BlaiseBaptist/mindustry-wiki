import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T
import ./PlastDuo.bend as W
import ./PlastSeat.bend as V
import ./PlastEve.bend as E
import ./PlastPour.bend as Po
import ./PlastWays.bend as Y
import ./Rate.bend as Ra

# A whole tick of the print of PlastPair, as the machine does it.
# Written by explore/plast/proof/pre.py from day.src.

# ---- The clock ----

# Ticks until the compressors hand out: every fifth tick.
def left_of(clock: Nat) -> Nat:
  match clock:
    case 0n:
      0n
    case 1n:
      4n
    case 2n:
      3n
    case 3n:
      2n
    case 4n:
      1n
    case 5n+p:
      left_of(p)

def ClockOk(+clock: Nat, +w: Bool) -> Data:
  M.Both(M.Both({B.fire_of(B.tick_of(B.later(clock), w)) == Nat.is_eq(H.after(left_of(clock)), 0n) : Bool}, {H.after(left_of(clock)) == left_of(B.later(clock)) : Nat}),
    M.Both(T.Le(H.after(left_of(clock)), 4n), T.Le(B.later(clock), 19n)))

def clock_on(clock: Nat, +w: Bool, +h: T.Le(clock, 19n)) -> ClockOk(clock, w):
  match clock:
    case 0n:
      (({==}, {==}), ({==}, {==}))
    case 1n:
      (({==}, {==}), ({==}, {==}))
    case 2n:
      (({==}, {==}), ({==}, {==}))
    case 3n:
      (({==}, {==}), ({==}, {==}))
    case 4n:
      (({==}, {==}), ({==}, {==}))
    case 5n:
      (({==}, {==}), ({==}, {==}))
    case 6n:
      (({==}, {==}), ({==}, {==}))
    case 7n:
      (({==}, {==}), ({==}, {==}))
    case 8n:
      (({==}, {==}), ({==}, {==}))
    case 9n:
      (({==}, {==}), ({==}, {==}))
    case 10n:
      (({==}, {==}), ({==}, {==}))
    case 11n:
      (({==}, {==}), ({==}, {==}))
    case 12n:
      (({==}, {==}), ({==}, {==}))
    case 13n:
      (({==}, {==}), ({==}, {==}))
    case 14n:
      (({==}, {==}), ({==}, {==}))
    case 15n:
      (({==}, {==}), ({==}, {==}))
    case 16n:
      (({==}, {==}), ({==}, {==}))
    case 17n:
      (({==}, {==}), ({==}, {==}))
    case 18n:
      (({==}, {==}), ({==}, {==}))
    case 19n:
      (({==}, {==}), ({==}, {==}))
    case 20n+c:
      Empty.absurd(ClockOk(20n+c, w), M.clash(h))

# ---- Nobody is left in the evening ----

def zeros_of(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, o: U.Over([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8])) -> M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both({0n == f5 : Nat}, {0n == f6 : Nat})):
  (z0, (z1, (z2, (z3, (z4, (z5, (z6, more))))))) = o
  ((z0, z1), (z5, z6))

def zeros(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +done: +List<Nat>, all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], Nil{}, done)) -> M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both({0n == f5 : Nat}, {0n == f6 : Nat})):
  zeros_of(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, U.over([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], done, all))

def idle_bal(+k: Nat, +g: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, h: Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, f0, f1)) -> Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, _, 0n)
  (%Equal.sym(Nat, 0n, f1, z1) : Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, f0, _); h)

def idle_pay(+t: M.Timing, +k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat, +ws: Nat, +q0: U32, +p0: U32, +q1: U32, +p1: U32, +f0: Nat, +f1: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, h: Ca.Pay(t, k, base, la, lb, d, s, ws, q0, p0, f0, q1, p1, f1)) -> Ca.Pay(t, k, base, la, lb, d, s, ws, q0, p0, 0n, q1, p1, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : Ca.Pay(t, k, base, la, lb, d, s, ws, q0, p0, _, q1, p1, 0n)
  (%Equal.sym(Nat, 0n, f1, z1) : Ca.Pay(t, k, base, la, lb, d, s, ws, q0, p0, f0, q1, p1, _); h)

def idle_held(+h: Nat, +ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +q: Nat, +f0: Nat, +f1: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, x: H.Held(h, ready, c, z, j, m, f0, q, f1)) -> H.Held(h, ready, c, z, j, m, 0n, q, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : H.Held(h, ready, c, z, j, m, _, q, 0n)
  (%Equal.sym(Nat, 0n, f1, z1) : H.Held(h, ready, c, z, j, m, f0, q, _); x)

def idle_slack(+z: Nat, +wa: Nat, +wb: Nat, +f0: Nat, +f1: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, x: H.Slack(z, wa, wb, f0, f1)) -> H.Slack(z, wa, wb, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : H.Slack(z, wa, wb, _, 0n)
  (%Equal.sym(Nat, 0n, f1, z1) : H.Slack(z, wa, wb, f0, _); x)

def idle_in(+y: Nat, +i: Nat, +f5: Nat, +z5: {0n == f5 : Nat}, h: T.Le(y, Nat.add(7n, Nat.add(i, f5)))) -> T.Le(y, Nat.add(7n, i)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Claim{T.V{2n}, T.K{0n}}], [y, i, f5], (h, (A.le_of_eq(f5, 0n, Equal.sym(Nat, 0n, f5, z5)), Unit{})), {==})

def behind_go(+y: Nat, +c: Nat, +c2: Nat, +f: Nat, +g: T.Le(c, Nat.add(c2, f)), h: T.Le(y, Nat.add(17n, Nat.add(c, 0n)))) -> T.Le(y, Nat.add(17n, Nat.add(c2, f))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{3n}, T.K{0n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [y, c2, f, c], (h, (g, Unit{})), {==})

def behind_on(ready: Bool, +y: Nat, +c: Nat, +c2: Nat, +r2: Bool, +g: T.Le(c, Nat.add(c2, H.late(r2, 1n))), h: H.Behind(ready, c, 0n, y)) -> H.Behind(r2, c2, 1n, y):
  match ready:
    case True{}:
      behind_go(y, c, c2, H.late(r2, 1n), g, h)
    case False{}:
      behind_go(y, c, c2, H.late(r2, 1n), g, h)

def idle_belt(+o1: U32, +v6: Nat, +u: P.Ride, +low6: U32, +c: Nat, +ready: Bool, +e6: D.Due, +f6: Nat, +c2: Nat, +r2: Bool, +z6: {0n == f6 : Nat}, +g: T.Le(c, Nat.add(c2, H.late(r2, 1n))), b: W.Belt6(o1, v6, u, low6, c, ready, e6, f6)) -> W.Belt6(o1, v6, u, low6, c2, r2, e6, 1n):
  (row, (flat, near)) = b
  (row, (flat, behind_on(ready, D.rear(e6), c, c2, r2, g, (%Equal.sym(Nat, 0n, f6, z6) : H.Behind(ready, c, _, D.rear(e6)); near))))

# ---- The tick ----

def with_dawn(+yes: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +h: Nat, +x: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +done: +List<Nat>, +hc: T.Le(clock, 19n), +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), hh: E.Known(k, h, B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})),
  +wos: M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), +ice: W.Chill(warm, k, Nat.add(d, x)), +pay: Ca.Pay(t, k, Nat.add(base, x), la, lb, Nat.add(d, x), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)), p0, p0, 1n, p1, p1, 1n),
  +slack: H.Slack(A.pred(z), wa, wb, 1n, 1n), +z6: {0n == f6 : Nat}, +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6), +ck: ClockOk(clock, warm),
  poured: Po.Poured(t, oa, ob, B.tick_of(B.later(clock), warm), s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 7n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 8n), yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, G.fill.go(6n, Q.parts(t, oa, ob, s5, s6, f7, al), B.tick_of(B.later(clock), warm), Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{Nat.add(M.ones(yes), l), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}})), dawned: H.Dawned(Nat.add(m0, m1), c, z, left_of(clock), m0, m1)) -> E.Evening(t, oa, ob, B.tick_of(B.later(clock), warm), s5, s6, f7, al, o1, gp, v5, v6, k, H.after(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)), p0, p1, B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  ((fire, same), (four, still)) = ck
  (+r2, more) = dawned
  (+c2, both) = more
  (held, later_) = both
  +later = {later_ : T.Le(c, Nat.add(c2, H.late(r2, 1n)))}
  E.after_feed(t, oa, ob, B.tick_of(B.later(clock), warm), s5, s6, f7, al, o1, gp, v5, v6, k, H.after(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)), p0, p1, B.later(clock), a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 7n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 8n), la, wa, lb, wb, c2, A.pred(z), r2, e6, yes, g, x, l, d, i, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}, G.fill.go(6n, Q.parts(t, oa, ob, s5, s6, f7, al), B.tick_of(B.later(clock), warm), Some{5n}, Game.North{}, 7n, 1n, 0n, G.Fill{Nat.add(M.ones(yes), l), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}}),
    fire, four, fast, slow, wos, ice, pay, (held, slack), idle_belt(o1, v6, u, low6, c, ready, e6, f6, c2, r2, z6, later, belt), hx, owe, hh, poured)

# g: what is owed before the tick, h: after it, unless the inlet is full then. x: what the tick asks for.
def tick_by(+yes: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +h: Nat, +x: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +done: +List<Nat>, +wm: Bool, +hc: T.Le(clock, 19n), +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +ice: W.Chill(warm, k, Nat.add(d, x)), hh: E.Known(k, h, B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})),
  +ck: ClockOk(clock, warm), +j4: T.Le(left_of(clock), 4n), zs: M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both({0n == f5 : Nat}, {0n == f6 : Nat})), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], Nil{}, done), core: W.Core(t, wm, k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), la, wa, lb, wb, d, i, f0, f1),
  inw: W.Inward(o1, v5, r, low5, i, e5, f5), outw: W.Outward(o1, v6, left_of(clock), u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6)) -> E.Evening(t, oa, ob, B.tick_of(B.later(clock), warm), s5, s6, f7, al, o1, gp, v5, v6, k, H.after(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)), p0, p1, B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  ((z0_, z1_), (z5, z6)) = zs
  (bal, (wos, (ice0, pay))) = core
  (row, (flat, near)) = inw
  ((held, slack), belt) = outw
  +z0 = {z0_ : {0n == f0 : Nat}}
  +z1 = {z1_ : {0n == f1 : Nat}}
  with_dawn(yes, clock, warm, gauge, t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, g, l, base, was, ws, q0, q1, h, x, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, done, hc, fast, slow, hx, owe, hh, wos, ice,
    Ca.pay_day(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), ws, x, q0, p0, q1, p1, idle_pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), ws, q0, p0, q1, p1, f0, f1, z0, z1, pay)),
    H.slack_dawn(z, wa, wb, idle_slack(z, wa, wb, f0, f1, z0, z1, slack)), z6, belt, ck,
    Po.fills(t, oa, ob, B.tick_of(B.later(clock), warm), s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 7n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 8n), yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, False{}, Nat.add(M.ones(yes), l), r, low5, n5, List.reverse.go(&2, Nat, done, Nil{}), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), e5, i, hx, owe, gp, fast,
      E.nine_set(R.nap_of(r, n5), R.nap_of(u, n6), n7, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 3n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 7n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 8n), List.reverse.go(&2, Nat, done, Nil{}), U.again([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], done, all)), row, flat,
      (({==}, {==}), (idle_bal(k, g, l, a0, a1, la, lb, P.len(r), d, i, f0, f1, z0, z1, bal), idle_in(D.rear(e5), i, f5, z5, near)))),
    H.dawn(Nat.add(m0, m1), ready, c, z, left_of(clock), m0, m1, {==}, j4, idle_held(Nat.add(m0, m1), ready, c, z, left_of(clock), m0, m1, f0, f1, z0, z1, held)))

def left_four(clock: Nat, +h: T.Le(clock, 19n)) -> T.Le(left_of(clock), 4n):
  match clock:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n:
      {==}
    case 20n+c:
      Empty.absurd(T.Le(left_of(20n+c), 4n), M.clash(h))

def tick_ok(+yes: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +h: Nat, +x: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +done: +List<Nat>, +wm: Bool, +hc: T.Le(clock, 19n), +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +ice: W.Chill(warm, k, Nat.add(d, x)), hh: E.Known(k, h, B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})),
  good: W.Good(t, wm, o1, v5, v6, k, left_of(clock), g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, Nil{}, done)) -> E.Evening(t, oa, ob, B.tick_of(B.later(clock), warm), s5, s6, f7, al, o1, gp, v5, v6, k, H.after(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)), p0, p1, B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  (all_, (core, (inw, outw))) = good
  +all = {all_ : U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], Nil{}, done)}
  tick_by(yes, clock, warm, gauge, t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, g, l, base, was, ws, q0, q1, h, x, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, done, wm, hc, fast, slow, hx, owe, ice, hh, clock_on(clock, warm, hc), left_four(clock, hc), zeros(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, done, all), all, core, inw, outw)
