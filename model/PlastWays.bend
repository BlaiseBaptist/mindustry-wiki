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

# The belts of PlastPair, the belt after the sorter that never gets anything, and what takes
# the plastanium. Written by explore/plast/proof/pre.py from ways.src.


def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def ones_yes(+n: Nat, +c: Bool, +e: {Nat.is_eq(n, 60n) == c : Bool}) -> {O.rests(n) == M.ones(c) : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(n, 60n), c, e)

def swap_fuel(+rest: +List<Nat>, +x: Nat, +f1: Nat, +mm: Nat, +h: W.Fuel(M.len(rest), x, f1, mm)) -> W.Fuel(M.len(M.swap(rest)), x, f1, mm):
  %Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), O.len_swap(rest)) : W.Fuel(_, x, f1, mm)
  h

# ---- What takes it, and the belt nothing comes to ----

def sink_turn(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 8n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 8n <> rest)) ->
    W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, 8n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  (all, more) = h
  (W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, 0n}, (rest, (8n <> done, ({==}, ((T.second({f8 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, 0n], rest, 8n <> done), U.had(8n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, 0n, {==}, all)), more), few))))))

def idle_nod(c1: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c1 : Bool}, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 7n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 7n <> rest)) ->
    W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.requeue(c1, G.Belt{G.Empty{}, M.one(), new}, 7n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  match c1:
    case True{}:
      (all, more) = h
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, new, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, 0n, f8}, (M.swap(rest), (done, ({==},
        ((T.second({h7 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), new, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, 0n, f8], M.swap(rest), done), U.slept(7n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, new, ones_yes(new, True{}, ec), all)), more), swap_fuel(rest, Nat.mul(2n, f0), f1, mm, few)))))))
    case False{}:
      (all, more) = h
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, new, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, 0n, f8}, (rest, (7n <> done, ({==},
        ((T.second({h7 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), new, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, 0n, f8], rest, 7n <> done), U.had(7n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, new, ones_yes(new, False{}, ec), all)), more), few))))))

def idle_turn(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 7n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 7n <> rest)) ->
    W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.visit(Some{G.Belt{G.Empty{}, M.one(), n7}}, Some{G.Track{s6, False{}, Game.North{}, f7, al}}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, 7n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  idle_nod(Nat.is_eq(dozed(n7), 60n), dozed(n7), {==}, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, h, few)

# ---- What a belt is after its turn ----

def flat_of(r: P.Ride, +o1: U32, +v: Nat, +low: U32, +y: Nat, +h: R.Laid(o1, v, low, y)) -> W.Flat(o1, v, r, low, y):
  match r:
    case P.R0{}:
      Unit{}
    case P.R1{p}:
      (False{}, (low, ({==}, h)))
    case P.R2{p, q}:
      (False{}, (low, ({==}, h)))
    case P.R3{p, q, z}:
      (False{}, (low, ({==}, h)))

def awake(r: P.Ride) -> {R.nap_of(r, 0n) == 0n : Nat}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

def up(+r: P.Ride) -> {O.rests(R.nap_of(r, 0n)) == 0n : Nat}:
  %Equal.sym(Nat, R.nap_of(r, 0n), 0n, awake(r)) : {O.rests(_) == 0n : Nat}
  {==}

def stays_awake(r: P.Ride, +item: Nat, +low: U32, +me: Nat, +w: G.Work) -> {G.settle(me, G.Moved{R.belt(item, r, low, 0n), w}) == G.requeue(False{}, R.belt(item, r, low, 0n), me, w) : G.Work}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

# ---- The belt out ----

# All that one step of it needs to know; total: what lies on it and what was sold.
type Way6 is Data:
  Way6{t: M.Timing, oa: Fo.Three, ob: Fo.Three, tk: B.Tick, s5: U32, s6: U32, f7: Maybe<&2, Nat>, al: Bool, a0: Nat, m0: Nat, p0: U32, t0: Nat, a1: Nat, m1: Nat, p1: U32, t1: Nat, r: P.Ride, low5: U32, n5: Nat, u: P.Ride, low6: U32, n6: Nat, n7: Nat, done: +List<Nat>, rest: +List<Nat>, total: Nat}

def parts6(f: Way6) -> +List<G.Part>:
  match f:
    case Way6{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +total}:
      Q.parts(t, oa, ob, s5, s6, f7, al)

def tick6(f: Way6) -> B.Tick:
  match f:
    case Way6{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +total}:
      tk

def lane6(f: Way6) -> B.Lane:
  B.Lane{6n, Some{8n}, Game.South{}}

def item6(f: Way6) -> Nat:
  1n

def at6(f: Way6, sold: Nat) -> G.Work:
  match f:
    case Way6{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +total}:
      G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}

def P6(f: Way6, e: Nat, n: Nat) -> Data:
  match f:
    case Way6{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +total}:
      {Nat.add(n, e) == total : Nat}

def Q6(f: Way6, e: Nat) -> Data:
  M.Yes(False{})

def next_sum(+n: Nat, +e: Nat, +total: Nat, +h: {1n+Nat.add(n, e) == total : Nat}) -> {Nat.add(n, 1n+e) == total : Nat}:
  Equal.trans(Nat, Nat.add(n, 1n+e), 1n+Nat.add(n, e), total, A.add_succ(n, e), h)

def pass6_at(f: Way6, +e: Nat, +n: Nat, +h: P6(f, e, 1n+n)) -> R.Gone(~Way6, ~Nat, ~parts6, ~tick6, ~lane6, ~item6, ~at6, ~P6, ~Q6, f, e, n):
  match f:
    case Way6{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +total}:
      Inl{(1n+e, ({==}, next_sum(n, e, total, h)))}

def pass6(+f: Way6, +e: Nat, +n: Nat, +h: P6(f, e, 1n+n)) -> R.Gone(~Way6, ~Nat, ~parts6, ~tick6, ~lane6, ~item6, ~at6, ~P6, ~Q6, f, e, n):
  pass6_at(f, e, n, h)


def made_same(+n2: Nat, +e2: Nat, +n: Nat, +s: Nat, +h: Nat, +was: Nat, +its: {Nat.add(n2, e2) == Nat.add(n, s) : Nat}) -> T.Le(Nat.add(n, Nat.add(h, Nat.add(s, was))), Nat.add(n2, Nat.add(h, Nat.add(e2, was)))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{4n}, T.V{5n}}}], [n, h, s, was, n2, e2], (A.le_of_eq(Nat.add(n, s), Nat.add(n2, e2), Equal.sym(Nat, Nat.add(n2, e2), Nat.add(n, s), its)), Unit{}), {==})

def core_made(+t: M.Timing, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +n: Nat, +made: Nat, +made2: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +le: T.Le(made, made2),
  h: W.Core(t, warm, k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, n, made, la, wa, lb, wb, d, i, f0, f1)) -> W.Core(t, warm, k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, n, made2, la, wa, lb, wb, d, i, f0, f1):
  (bal, (wos, (ice, pay))) = h
  (bal, (wos, (ice, Ca.pay_count(t, k, base, la, lb, d, made, ws, q0, p0, f0, q1, p1, f1, made2, le, pay))))

def out_close(+e2: Nat, +r2: P.Ride, +q2: D.Due, +low: U32, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 6n <> rest, done), +core: W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), la, wa, lb, wb, d, i, f0, f1), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +held: H.Held(Nat.add(m0, m1), ready, c, z, j, m0, f0, m1, f1), +slack: H.Slack(z, wa, wb, f0, f1), +few: W.Fuel(M.len(rest), Nat.mul(2n, f0), f1, mm),
  or: T.Le(D.rear(q2), Nat.add(17n, Nat.add(c, H.late(ready, 0n)))) | M.Both(M.Yes(False{}), T.Le(D.rear(q2), Nat.add(25n, Nat.add(17n, Nat.add(c, H.late(ready, 0n)))))), keep: M.Both(P6(Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, e2, P.len(r2)), M.Both(R.Row(o1, v6, 12n, r2, q2), R.Laid(o1, v6, low, D.rear(q2))))) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(6n, G.Moved{R.belt(1n, r2, low, 0n), at6(Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, e2)})):
  match or:
    case Inl{+y}:
      (its, (row, near)) = keep
      %Equal.sym(G.Work, G.settle(6n, G.Moved{R.belt(1n, r2, low, 0n), at6(Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, e2)}), G.requeue(False{}, R.belt(1n, r2, low, 0n), 6n, at6(Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, e2)), stays_awake(r2, 1n, low, 6n, at6(Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, e2))) : W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, _)
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, r2, low, 0n, n7, e2}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, q2, f0, f1, f5, 0n, h7, f8}, (rest, (6n <> done, ({==},
        ((T.second({f6 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(r2, 0n), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, 0n, h7, f8], rest, 6n <> done), U.had(6n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, R.nap_of(r2, 0n), up(r2), all)),
          (core_made(t, B.warm_of(tk), k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), Nat.add(P.len(r2), Nat.add(Nat.add(m0, m1), Nat.add(e2, was))), la, wa, lb, wb, d, i, f0, f1, made_same(P.len(r2), e2, P.len(u), sold, Nat.add(m0, m1), was, its), core),
            (ins, ((held, slack), (row, (flat_of(r2, o1, v6, low, D.rear(q2), near), y)))))), few))))))
    case Inr{no}:
      (f, y) = no
      Empty.absurd(W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(6n, G.Moved{R.belt(1n, r2, low, 0n), at6(Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, e2)})), M.clash(f))

def out_after(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 6n <> rest, done), +core: W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), la, wa, lb, wb, d, i, f0, f1), +ins: W.Inward(o1, v5, r, low5, i, e5, f5), +held: H.Held(Nat.add(m0, m1), ready, c, z, j, m0, f0, m1, f1), +slack: H.Slack(z, wa, wb, f0, f1), +few: W.Fuel(M.len(rest), Nat.mul(2n, f0), f1, mm),
  x: R.Rolled(~Way6, ~Nat, ~parts6, ~tick6, ~lane6, ~item6, ~at6, ~P6, ~Q6, Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, o1, v6, 12n, Nat.add(17n, Nat.add(c, H.late(ready, 0n))), Nat.add(25n, Nat.add(17n, Nat.add(c, H.late(ready, 0n)))), G.roll(R.load_of(1n, u), R.nap_of(u, n6), s6, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{6n, Some{8n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(6n, G.roll(R.load_of(1n, u), R.nap_of(u, n6), s6, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{6n, Some{8n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))):
  (+e2, x1) = x
  (+r2, x2) = x1
  (+q2, x3) = x2
  (+low, x4) = x3
  (its, x5) = x4
  (keep, or) = x5
  %Equal.sym(G.Moved, G.roll(R.load_of(1n, u), R.nap_of(u, n6), s6, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{6n, Some{8n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Moved{R.belt(1n, r2, low, 0n), at6(Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, e2)}, its) : W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(6n, _))
  out_close(e2, r2, q2, low, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, all, core, ins, held, slack, few, or, keep)

def some_rear(r: P.Ride, q: D.Due, +o: U32, +v: Nat, +c: Nat, +some: T.Le(1n, P.len(r)), row: R.Row(o, v, c, r, q)) -> T.Le(1n, D.rear(q)):
  match r q:
    case P.R0{} q:
      Empty.absurd(T.Le(1n, D.rear(q)), M.clash(some))
    case P.R1{+p} D.D0{}:
      Empty.absurd(T.Le(1n, D.rear(D.D0{})), M.clash(row))
    case P.R1{+p} D.D1{+a}:
      (sp, one) = row
      one
    case P.R1{+p} D.D2{+a, +b}:
      Empty.absurd(T.Le(1n, D.rear(D.D2{a, b})), M.clash(row))
    case P.R1{+p} D.D3{+a, +b, +d}:
      Empty.absurd(T.Le(1n, D.rear(D.D3{a, b, d})), M.clash(row))
    case P.R2{+p, +y} D.D0{}:
      Empty.absurd(T.Le(1n, D.rear(D.D0{})), M.clash(row))
    case P.R2{+p, +y} D.D1{+a}:
      Empty.absurd(T.Le(1n, D.rear(D.D1{a})), M.clash(row))
    case P.R2{+p, +y} D.D2{+a, +b}:
      ((sp, one), (sq, ab)) = row
      A.le_trans(1n, a, b, one, A.le_trans(a, Nat.add(a, c), b, A.le_add_r(a, c), ab))
    case P.R2{+p, +y} D.D3{+a, +b, +d}:
      Empty.absurd(T.Le(1n, D.rear(D.D3{a, b, d})), M.clash(row))
    case P.R3{+p, +y, +z} D.D0{}:
      Empty.absurd(T.Le(1n, D.rear(D.D0{})), M.clash(row))
    case P.R3{+p, +y, +z} D.D1{+a}:
      Empty.absurd(T.Le(1n, D.rear(D.D1{a})), M.clash(row))
    case P.R3{+p, +y, +z} D.D2{+a, +b}:
      Empty.absurd(T.Le(1n, D.rear(D.D2{a, b})), M.clash(row))
    case P.R3{+p, +y, +z} D.D3{+a, +b, +d}:
      ((sp, one), ((sq, ab), (sz, bd))) = row
      A.le_trans(1n, a, d, one, A.le_trans(a, b, d, A.le_trans(a, Nat.add(a, c), b, A.le_add_r(a, c), ab), A.le_trans(b, Nat.add(b, c), d, A.le_add_r(b, c), bd)))

# Nothing on it: no deadline.
def bare_rear(q: D.Due, +o: U32, +v: Nat, +c: Nat, +w: Nat, row: R.Row(o, v, c, P.R0{}, q)) -> T.Le(D.rear(q), w):
  match q:
    case D.D0{}:
      A.zero_le(w)
    case D.D1{+a}:
      Empty.absurd(T.Le(a, w), M.clash(row))
    case D.D2{+a, +b}:
      Empty.absurd(T.Le(b, w), M.clash(row))
    case D.D3{+a, +b, +d}:
      Empty.absurd(T.Le(d, w), M.clash(row))

def pred_far(+y: Nat, +w: Nat, +h: T.Le(y, w)) -> T.Le(y, Nat.add(25n, w)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{25n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [y, w], (h, Unit{}), {==})

def out_nod(c1: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c1 : Bool}, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R0{}, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest)) ->
    W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.requeue(c1, G.Belt{G.Empty{}, M.one(), new}, 6n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R0{}, low6, n6, n7), done, rest, sold, False{}, False{}})):
  match c1:
    case True{}:
      (all, (core, (ins, (held, (row_, (flat, y)))))) = h
      +row = {row_ : R.Row(o1, v6, 12n, P.R0{}, e6)}
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R0{}, low6, new, n7, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, 0n, h7, f8}, (M.swap(rest), (done, ({==},
        ((T.second({f6 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), new, n7, 0n], [f0, f1, 0n, 0n, 0n, f5, 0n, h7, f8], M.swap(rest), done), U.slept(6n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), n6, n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, new, ones_yes(new, True{}, ec), all)), (core, (ins, (held, (row, (flat, bare_rear(e6, o1, v6, 12n, Nat.add(17n, Nat.add(c, H.late(ready, 0n))), row))))))), swap_fuel(rest, Nat.mul(2n, f0), f1, mm, few)))))))
    case False{}:
      (all, (core, (ins, (held, (row_, (flat, y)))))) = h
      +row = {row_ : R.Row(o1, v6, 12n, P.R0{}, e6)}
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R0{}, low6, new, n7, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, 0n, h7, f8}, (rest, (6n <> done, ({==},
        ((T.second({f6 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), new, n7, 0n], [f0, f1, 0n, 0n, 0n, f5, 0n, h7, f8], rest, 6n <> done), U.had(6n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), n6, n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, new, ones_yes(new, False{}, ec), all)), (core, (ins, (held, (row, (flat, bare_rear(e6, o1, v6, 12n, Nat.add(17n, Nat.add(c, H.late(ready, 0n))), row))))))), few))))))

def out_moves(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +some: T.Le(1n, P.len(u)), +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +slow: W.Slow(s6, o1, gp, v6), +one: {f6 == 1n : Nat}, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest)) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(6n, G.roll(R.load_of(1n, u), R.nap_of(u, n6), s6, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{6n, Some{8n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))):
  (all, (core, (ins, ((held, slack), (row_, (flat, y)))))) = h
  +row = {row_ : R.Row(o1, v6, 12n, u, e6)}
  +near0 = {H.behind_step(D.rear(e6), ready, c, some_rear(u, e6, o1, v6, 12n, some, row), (%one : H.Behind(ready, c, _, D.rear(e6)); y)) : T.Le(A.pred(D.rear(e6)), Nat.add(17n, Nat.add(c, H.late(ready, 0n))))}
  out_after(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, all, core, ins, held, slack, few,
    R.rolls(~Way6, ~Nat, ~parts6, ~tick6, ~lane6, ~item6, ~at6, ~P6, ~Q6, ~pass6, o1, gp, s6, v6, 12n, W.slow_speed(s6, o1, gp, v6, slow), Way6{t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, Nat.add(P.len(u), sold)}, sold, Nat.add(17n, Nat.add(c, H.late(ready, 0n))), Nat.add(25n, Nat.add(17n, Nat.add(c, H.late(ready, 0n)))), u, e6, R.nap_of(u, n6), some, row, near0, pred_far(A.pred(D.rear(e6)), Nat.add(17n, Nat.add(c, H.late(ready, 0n))), near0), A.le_add_r(25n, Nat.add(17n, Nat.add(c, H.late(ready, 0n)))), {==}))

def out_kind(u: P.Ride, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +slow: W.Slow(s6, o1, gp, v6), +one: {f6 == 1n : Nat}, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest)) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.visit(Some{R.belt(1n, u, low6, n6)}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, 6n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  match u:
    case P.R0{}:
      out_nod(Nat.is_eq(dozed(n6), 60n), dozed(n6), {==}, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, h, few)
    case P.R1{+p}:
      out_moves(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R1{p}, low6, n6, n7, sold, {==}, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, slow, one, h, few)
    case P.R2{+p, +y}:
      out_moves(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R2{p, y}, low6, n6, n7, sold, {==}, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, slow, one, h, few)
    case P.R3{+p, +y, +x}:
      out_moves(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R3{p, y, x}, low6, n6, n7, sold, {==}, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, slow, one, h, few)

def out_turn(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +slow: W.Slow(s6, o1, gp, v6), +h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 6n <> rest)) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.visit(Some{R.belt(1n, u, low6, n6)}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, 6n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  out_kind(u, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, slow, T.first({f6 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), 0n, n7, 0n], [f0, f1, 0n, 0n, 0n, f5, 0n, h7, f8], rest, 6n <> done), U.had(6n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, 0n, {==}, T.first(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 6n <> rest, done), M.Both(W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), la, wa, lb, wb, d, i, f0, f1), M.Both(W.Inward(o1, v5, r, low5, i, e5, f5), W.Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6))), h))), h, few)

# ---- The belt in ----

type Way5 is Data:
  Way5{t: M.Timing, oa: Fo.Three, ob: Fo.Three, tk: B.Tick, s5: U32, s6: U32, f7: Maybe<&2, Nat>, al: Bool, m0: Nat, p0: U32, t0: Nat, m1: Nat, p1: U32, t1: Nat, r: P.Ride, low5: U32, n5: Nat, u: P.Ride, low6: U32, n6: Nat, n7: Nat,
    done: +List<Nat>, rest: +List<Nat>, sold: Nat, k: Nat, g: Nat, l: Nat, la: Nat, lb: Nat, d: Nat, i: Nat, f0: Nat, f1: Nat}

# How much titanium the two hold.
type Stock is Data:
  Stock{a0: Nat, a1: Nat}

def parts5(f: Way5) -> +List<G.Part>:
  match f:
    case Way5{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +m0, +p0, +t0, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +sold, +k, +g, +l, +la, +lb, +d, +i, +f0, +f1}:
      Q.parts(t, oa, ob, s5, s6, f7, al)

def tick5(f: Way5) -> B.Tick:
  match f:
    case Way5{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +m0, +p0, +t0, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +sold, +k, +g, +l, +la, +lb, +d, +i, +f0, +f1}:
      tk

def lane5(f: Way5) -> B.Lane:
  B.Lane{5n, Some{2n}, Game.North{}}

def item5(f: Way5) -> Nat:
  0n

def at5(f: Way5, e: Stock) -> G.Work:
  match f e:
    case Way5{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +m0, +p0, +t0, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +sold, +k, +g, +l, +la, +lb, +d, +i, +f0, +f1} Stock{+a0, +a1}:
      G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}

def P5(f: Way5, e: Stock, n: Nat) -> Data:
  match f e:
    case Way5{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +m0, +p0, +t0, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +sold, +k, +g, +l, +la, +lb, +d, +i, +f0, +f1} Stock{a0, a1}:
      Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, f0, f1)

def Q5(f: Way5, e: Stock) -> Data:
  match e:
    case Stock{a0, a1}:
      M.Both(T.Le(10n, a0), T.Le(10n, a1))


def has_place(a: Nat, +e: {Q.room(a) == True{} : Bool}) -> T.Le(1n+a, 10n):
  match a:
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
      Empty.absurd(T.Le(11n, 10n), A.false_true(e))
    case 11n+x:
      Empty.absurd(T.Le(12n+x, 10n), A.false_true(e))

def is_full(a: Nat, +e: {Q.room(a) == False{} : Bool}) -> T.Le(10n, a):
  match a:
    case 0n:
      Empty.absurd(T.Le(10n, 0n), A.true_false(e))
    case 1n:
      Empty.absurd(T.Le(10n, 1n), A.true_false(e))
    case 2n:
      Empty.absurd(T.Le(10n, 2n), A.true_false(e))
    case 3n:
      Empty.absurd(T.Le(10n, 3n), A.true_false(e))
    case 4n:
      Empty.absurd(T.Le(10n, 4n), A.true_false(e))
    case 5n:
      Empty.absurd(T.Le(10n, 5n), A.true_false(e))
    case 6n:
      Empty.absurd(T.Le(10n, 6n), A.true_false(e))
    case 7n:
      Empty.absurd(T.Le(10n, 7n), A.true_false(e))
    case 8n:
      Empty.absurd(T.Le(10n, 8n), A.true_false(e))
    case 9n:
      Empty.absurd(T.Le(10n, 9n), A.true_false(e))
    case 10n+x:
      A.zero_le(x)

def pass_by(ca: Bool, cb: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +k: Nat, +g: Nat, +l: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +n: Nat, +ea: {Q.room(a0) == ca : Bool}, +eb: {Q.room(a1) == cb : Bool},
  +h: Bl.Bal(k, g, l, a0, a1, la, lb, 1n+n, d, i, f0, f1)) -> R.Gone(~Way5, ~Stock, ~parts5, ~tick5, ~lane5, ~item5, ~at5, ~P5, ~Q5, Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, Stock{a0, a1}, n):
  match ca cb:
    case True{} cb:
      Inl{(Stock{1n+a0, a1}, (Q.gives(True{}, cb, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, ea, eb), Bl.gives(k, g, l, a0, a1, la, lb, n, d, i, f0, f1, has_place(a0, ea), h)))}
    case False{} True{}:
      Inl{(Stock{a0, 1n+a1}, (Q.gives(False{}, True{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, ea, eb), Bl.swap(k, g, l, 1n+a1, a0, lb, la, n, d, i, f1, f0,
        Bl.gives(k, g, l, a1, a0, lb, la, n, d, i, f1, f0, has_place(a1, eb), Bl.swap(k, g, l, a0, a1, la, lb, 1n+n, d, i, f0, f1, h)))))}
    case False{} False{}:
      Inr{(Q.gives(False{}, False{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, ea, eb), (h, (is_full(a0, ea), is_full(a1, eb))))}

def pass5_at(f: Way5, e: Stock, +n: Nat, +h: P5(f, e, 1n+n)) -> R.Gone(~Way5, ~Stock, ~parts5, ~tick5, ~lane5, ~item5, ~at5, ~P5, ~Q5, f, e, n):
  match f e:
    case Way5{+t, +oa, +ob, +tk, +s5, +s6, +f7, +al, +m0, +p0, +t0, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +done, +rest, +sold, +k, +g, +l, +la, +lb, +d, +i, +f0, +f1} Stock{+a0, +a1}:
      pass_by(Q.room(a0), Q.room(a1), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, k, g, l, la, lb, d, i, f0, f1, n, {==}, {==}, h)

def pass5(+f: Way5, +e: Stock, +n: Nat, +h: P5(f, e, 1n+n)) -> R.Gone(~Way5, ~Stock, ~parts5, ~tick5, ~lane5, ~item5, ~at5, ~P5, ~Q5, f, e, n):
  pass5_at(f, e, n, h)

# ---- After its turn ----


def none_more(+x: Nat, +y: Nat, +h: T.Le(y, Nat.add(7n, x))) -> T.Le(y, Nat.add(7n, Nat.add(x, 0n))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{1n}}}], [y, x], (h, Unit{}), {==})

# i2: the steps until there is room on it.
def in_done(+i2: Nat, +b0: Nat, +b1: Nat, +r2: P.Ride, +q2: D.Due, +low: U32, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 5n <> rest, done), +core: M.Both(M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), M.Both(W.Chill(B.warm_of(tk), k, d), Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), ws, q0, p0, f0, q1, p1, f1))), +outs: W.Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6), +few: W.Fuel(M.len(rest), Nat.mul(2n, f0), f1, mm), +y: T.Le(D.rear(q2), Nat.add(7n, i2)), +bal: Bl.Bal(k, g, l, b0, b1, la, lb, P.len(r2), d, i2, f0, f1),
  +row: R.Row(o1, v5, 5n, r2, q2), +near: R.Laid(o1, v5, low, D.rear(q2))) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(5n, G.Moved{R.belt(0n, r2, low, 0n), at5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, Stock{b0, b1})})):
  %Equal.sym(G.Work, G.settle(5n, G.Moved{R.belt(0n, r2, low, 0n), at5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, Stock{b0, b1})}), G.requeue(False{}, R.belt(0n, r2, low, 0n), 5n, at5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, Stock{b0, b1})), stays_awake(r2, 0n, low, 5n, at5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, Stock{b0, b1}))) : W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, _)
  (W.St{b0, m0, p0, t0, b1, m1, p1, t1, r2, low, 0n, u, low6, n6, n7, sold}, (W.Gh{la, wa, lb, wb, d, i2, q2, c, z, ready, e6, f0, f1, 0n, f6, h7, f8}, (rest, (5n <> done, ({==},
    ((T.second({f5 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r2, 0n), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, 0n, f6, h7, f8], rest, 5n <> done), U.had(5n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, R.nap_of(r2, 0n), up(r2), all)),
      ((bal, core), ((row, (flat_of(r2, o1, v5, low, D.rear(q2), near), none_more(i2, D.rear(q2), y))), outs))), few))))))

def in_close(+b0: Nat, +b1: Nat, +r2: P.Ride, +q2: D.Due, +low: U32, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 5n <> rest, done), +core: M.Both(M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), M.Both(W.Chill(B.warm_of(tk), k, d), Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), ws, q0, p0, f0, q1, p1, f1))), +outs: W.Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6), +few: W.Fuel(M.len(rest), Nat.mul(2n, f0), f1, mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), or: T.Le(D.rear(q2), Nat.add(7n, i)) | M.Both(M.Both(T.Le(10n, b0), T.Le(10n, b1)), T.Le(D.rear(q2), Nat.add(7n, Bl.level(i)))), keep: M.Both(Bl.Bal(k, g, l, b0, b1, la, lb, P.len(r2), d, i, f0, f1), M.Both(R.Row(o1, v5, 5n, r2, q2), R.Laid(o1, v5, low, D.rear(q2))))) ->
    W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(5n, G.Moved{R.belt(0n, r2, low, 0n), at5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, Stock{b0, b1})})):
  match or:
    case Inl{+y}:
      (bal, (row, near)) = keep
      in_done(i, b0, b1, r2, q2, low, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, all, core, outs, few, y, bal, row, near)
    case Inr{full}:
      ((ta, tb), y) = full
      (bal, (row, near)) = keep
      in_done(Bl.level(i), b0, b1, r2, q2, low, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, all, core, outs, few, y, Bl.stands(k, g, l, b0, b1, la, lb, P.len(r2), d, i, f0, f1, ta, tb, h0, h1, bal), row, near)

def in_stock(e2: Stock, +r2: P.Ride, +q2: D.Due, +low: U32, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 5n <> rest, done), +core: M.Both(M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), M.Both(W.Chill(B.warm_of(tk), k, d), Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), ws, q0, p0, f0, q1, p1, f1))), +outs: W.Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6), +few: W.Fuel(M.len(rest), Nat.mul(2n, f0), f1, mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n),
  or: T.Le(D.rear(q2), Nat.add(7n, i)) | M.Both(Q5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, e2), T.Le(D.rear(q2), Nat.add(7n, Bl.level(i)))), keep: M.Both(P5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, e2, P.len(r2)), M.Both(R.Row(o1, v5, 5n, r2, q2), R.Laid(o1, v5, low, D.rear(q2))))) ->
    W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(5n, G.Moved{R.belt(0n, r2, low, 0n), at5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, e2)})):
  match e2:
    case Stock{+b0, +b1}:
      in_close(b0, b1, r2, q2, low, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, all, core, outs, few, h0, h1, or, keep)

def in_after(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 5n <> rest, done), +core: M.Both(M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), M.Both(W.Chill(B.warm_of(tk), k, d), Ca.Pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), ws, q0, p0, f0, q1, p1, f1))), +outs: W.Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6), +few: W.Fuel(M.len(rest), Nat.mul(2n, f0), f1, mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), x: R.Rolled(~Way5, ~Stock, ~parts5, ~tick5, ~lane5, ~item5, ~at5, ~P5, ~Q5, Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, o1, v5, 5n, Nat.add(7n, i), Nat.add(7n, Bl.level(i)), G.roll(R.load_of(0n, r), R.nap_of(r, n5), s5, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{5n, Some{2n}, Game.North{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(5n, G.roll(R.load_of(0n, r), R.nap_of(r, n5), s5, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{5n, Some{2n}, Game.North{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))):
  (+e2, x1) = x
  (+r2, x2) = x1
  (+q2, x3) = x2
  (+low, x4) = x3
  (its, x5) = x4
  (keep, or) = x5
  %Equal.sym(G.Moved, G.roll(R.load_of(0n, r), R.nap_of(r, n5), s5, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{5n, Some{2n}, Game.North{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Moved{R.belt(0n, r2, low, 0n), at5(Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, e2)}, its) : W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(5n, _))
  in_stock(e2, r2, q2, low, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, all, core, outs, few, h0, h1, or, keep)

# ---- Its turn ----

def six(+i: Nat) -> T.Le(Nat.add(6n, Nat.add(i, 1n)), Nat.add(7n, i)):
  T.lin(T.Claim{T.Plus{T.K{6n}, T.Plus{T.V{0n}, T.K{1n}}}, T.Plus{T.K{7n}, T.V{0n}}}, [], [i], Unit{}, {==})

def pred_mono(y: Nat, w: Nat, h: T.Le(y, w)) -> T.Le(A.pred(y), A.pred(w)):
  match y w:
    case 0n +w:
      A.zero_le(A.pred(w))
    case 1n++x 0n:
      Empty.absurd(T.Le(x, 0n), M.clash(h))
    case 1n++x 1n++z:
      h

def step_in(+y: Nat, +i: Nat, +f5: Nat, +some: T.Le(1n, y), +one: {f5 == 1n : Nat}, +h: T.Le(y, Nat.add(7n, Nat.add(i, f5)))) -> T.Le(A.pred(y), Nat.add(7n, i)):
  A.le_trans(A.pred(y), A.pred(Nat.add(7n, Nat.add(i, f5))), Nat.add(7n, i), pred_mono(y, Nat.add(7n, Nat.add(i, f5)), h), (%Equal.sym(Nat, f5, 1n, one) : T.Le(Nat.add(6n, Nat.add(i, _)), Nat.add(7n, i)); six(i)))

def step_level(+y: Nat, +i: Nat, +h: T.Le(y, Nat.add(7n, i))) -> T.Le(y, Nat.add(7n, Bl.level(i))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}], [y, Bl.level(i), i], (h, (Bl.level_over(i), Unit{})), {==})

def eleven(+i: Nat) -> T.Le(11n, Nat.add(7n, Bl.level(i))):
  T.lin(T.Claim{T.K{11n}, T.Plus{T.K{7n}, T.V{0n}}}, [T.Claim{T.K{4n}, T.V{0n}}], [Bl.level(i)], (Bl.level_least(i), Unit{}), {==})

def in_nod(c1: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c1 : Bool}, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, P.R0{}, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest)) ->
    W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.requeue(c1, G.Belt{G.Empty{}, M.one(), new}, 5n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, P.R0{}, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  match c1:
    case True{}:
      (all, (core, ((row_, (flat, y)), outs))) = h
      +row = {row_ : R.Row(o1, v5, 5n, P.R0{}, e5)}
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, P.R0{}, low5, new, u, low6, n6, n7, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, 0n, f6, h7, f8}, (M.swap(rest), (done, ({==},
        ((T.second({f5 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, new, R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, 0n, f6, h7, f8], M.swap(rest), done), U.slept(5n, [0n, 0n, 60n, 60n, 60n, n5, R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, new, ones_yes(new, True{}, ec), all)), (core, ((row, (flat, bare_rear(e5, o1, v5, 5n, Nat.add(7n, Nat.add(i, 0n)), row))), outs))), swap_fuel(rest, Nat.mul(2n, f0), f1, mm, few)))))))
    case False{}:
      (all, (core, ((row_, (flat, y)), outs))) = h
      +row = {row_ : R.Row(o1, v5, 5n, P.R0{}, e5)}
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, P.R0{}, low5, new, u, low6, n6, n7, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, 0n, f6, h7, f8}, (rest, (5n <> done, ({==},
        ((T.second({f5 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, new, R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, 0n, f6, h7, f8], rest, 5n <> done), U.had(5n, [0n, 0n, 60n, 60n, 60n, n5, R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, new, ones_yes(new, False{}, ec), all)), (core, ((row, (flat, bare_rear(e5, o1, v5, 5n, Nat.add(7n, Nat.add(i, 0n)), row))), outs))), few))))))

def in_moves(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +some: T.Le(1n, P.len(r)), +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fast: W.Fast(s5, o1, gp, v5), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +one: {f5 == 1n : Nat}, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest)) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.settle(5n, G.roll(R.load_of(0n, r), R.nap_of(r, n5), s5, M.one(), Q.parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{5n, Some{2n}, Game.North{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}))):
  (all, ((bal, core), ((row_, (flat, y)), outs))) = h
  +row = {row_ : R.Row(o1, v5, 5n, r, e5)}
  +a0_ = {step_in(D.rear(e5), i, f5, some_rear(r, e5, o1, v5, 5n, some, row), one, y) : T.Le(A.pred(D.rear(e5)), Nat.add(7n, i))}
  in_after(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, all, core, outs, few, h0, h1,
    R.rolls(~Way5, ~Stock, ~parts5, ~tick5, ~lane5, ~item5, ~at5, ~P5, ~Q5, ~pass5, o1, gp, s5, v5, 5n, W.fast_speed(s5, o1, gp, v5, fast), Way5{t, oa, ob, tk, s5, s6, f7, al, m0, p0, t0, m1, p1, t1, r, low5, n5, u, low6, n6, n7, done, rest, sold, k, g, l, la, lb, d, i, f0, f1}, Stock{a0, a1}, Nat.add(7n, i), Nat.add(7n, Bl.level(i)), r, e5, R.nap_of(r, n5), some, row, a0_, step_level(A.pred(D.rear(e5)), i, a0_), eleven(i), bal))

def in_kind(r: P.Ride, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fast: W.Fast(s5, o1, gp, v5), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +one: {f5 == 1n : Nat}, h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest)) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.visit(Some{R.belt(0n, r, low5, n5)}, Some{G.Track{s5, False{}, Game.North{}, Some{2n}, False{}}}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, 5n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  match r:
    case P.R0{}:
      in_nod(Nat.is_eq(dozed(n5), 60n), dozed(n5), {==}, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, h, few)
    case P.R1{+p}:
      in_moves(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.R1{p}, low5, n5, u, low6, n6, n7, sold, {==}, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, fast, h0, h1, one, h, few)
    case P.R2{+p, +y}:
      in_moves(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.R2{p, y}, low5, n5, u, low6, n6, n7, sold, {==}, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, fast, h0, h1, one, h, few)
    case P.R3{+p, +y, +x}:
      in_moves(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.R3{p, y, x}, low5, n5, u, low6, n6, n7, sold, {==}, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, fast, h0, h1, one, h, few)

def both_once(+f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, h: U.Once([f0, f1, 0n, 0n, 0n, f5, f6, h7, f8])) -> M.Both(T.Le(f0, 1n), T.Le(f1, 1n)):
  (a, (b, more)) = h
  (a, b)

def in_turn(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fast: W.Fast(s5, o1, gp, v5), +h: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest, done), +few: W.Few(1n+mm, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, 5n <> rest)) -> W.Fine(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, mm, G.visit(Some{R.belt(0n, r, low5, n5)}, Some{G.Track{s5, False{}, Game.North{}, Some{2n}, False{}}}, Q.parts(t, oa, ob, s5, s6, f7, al), tk, 5n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}})):
  +all = {T.first(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 5n <> rest, done), M.Both(W.Core(t, B.warm_of(tk), k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), la, wa, lb, wb, d, i, f0, f1), M.Both(W.Inward(o1, v5, r, low5, i, e5, f5), W.Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6))), h) : U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 5n <> rest, done)}
  +two = {both_once(f0, f1, f5, f6, h7, f8, U.once([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], 5n <> rest, done, Unit{}, all)) : M.Both(T.Le(f0, 1n), T.Le(f1, 1n))}
  in_kind(r, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, rest, done, mm, fast, T.first(T.Le(f0, 1n), T.Le(f1, 1n), two), T.second(T.Le(f0, 1n), T.Le(f1, 1n), two),
    T.first({f5 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 60n, 0n, R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, 0n, f6, h7, f8], rest, 5n <> done), U.had(5n, [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], rest, done, 0n, {==}, all)), h, few)
