import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidOne.bend as Q0
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOilMetal.bend as P
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./Timing.bend as T

# The turns of the belt out, of what takes the plastanium and of the belt outside
# with titanium, beside the spore press.
# Written by explore/plastoil/join/join.py from explore/plast/proof/out.src.

def sink_turn(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 8n <> rest, done), few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 8n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 8n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five, more) = h
  (P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P0.Gh{left, wait, d, e, eo, f0, f1, f2}, (rest, (8n <> done, ({==}, ((V.five_had8(qz, cz0, cz1, rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, five), more), few))))))

def far_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 6n <> rest, done), few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 6n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 6n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (five, more) = h
      (P0.St{a, p, turn, r, low1, n1, u, low2, n2, new, sold}, (P0.Gh{left, wait, d, e, eo, f0, f1, f2}, (M.swap(rest), (done, ({==}, ((V.five_slept6(qz, cz0, cz1, rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, new, P0.ones_yes(new, True{}, ec), five), more), P0.swap_few(rest, f0, m, few)))))))
    case False{}:
      (five, more) = h
      (P0.St{a, p, turn, r, low1, n1, u, low2, n2, new, sold}, (P0.Gh{left, wait, d, e, eo, f0, f1, f2}, (rest, (6n <> done, ({==}, ((V.five_had6(qz, cz0, cz1, rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, new, P0.ones_yes(new, False{}, ec), five), more), few))))))

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def far_turn(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 6n <> rest, done), few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 6n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{s, False{}, Game.South{}, f3, al}}, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 6n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  far_nod(Nat.is_eq(dozed(n3), 60n), dozed(n3), {==}, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, h, few)

# ---- The belt out ----

def leave_sum(+eo: Nat, +f0: Nat, +wait: Nat, +f2: Nat, +one: T.Le(1n, eo), +h: T.Le(Nat.add(eo, f0), Nat.add(wait, f2)), +its: {f2 == 1n : Nat}) -> T.Le(Nat.add(A.pred(eo), f0), Nat.add(wait, 0n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [A.pred(eo), f0, wait, eo, f2], (P0.pred_step(eo, one), (h, (A.le_of_eq(f2, 1n, its), Unit{}))), {==})


def empty_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, P0.O0{}, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest, done), few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 2n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, P0.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (five, (made, (rid, lv))) = h
      (P0.St{a, p, turn, r, low1, n1, P0.O0{}, low2, new, n3, sold}, (P0.Gh{left, wait, d, e, eo, f0, f1, 0n}, (M.swap(rest), (done, ({==}, ((T.second({f2 == 1n : Nat}, V.Five(qz, cz0, cz1, M.swap(rest), done, P0.nap1(r, n1), new, n3, f0, f1, 0n), V.five_slept2(qz, cz0, cz1, rest, done, P0.nap1(r, n1), n2, n3, f0, f1, f2, new, P0.ones_yes(new, True{}, ec), five)), (made, (rid, Unit{}))), P0.swap_few(rest, f0, m, few)))))))
    case False{}:
      (five, (made, (rid, lv))) = h
      (P0.St{a, p, turn, r, low1, n1, P0.O0{}, low2, new, n3, sold}, (P0.Gh{left, wait, d, e, eo, f0, f1, 0n}, (rest, (2n <> done, ({==}, ((T.second({f2 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 2n <> done, P0.nap1(r, n1), new, n3, f0, f1, 0n), V.five_had2(qz, cz0, cz1, rest, done, P0.nap1(r, n1), n2, n3, f0, f1, f2, new, P0.ones_yes(new, False{}, ec), five)), (made, (rid, Unit{}))), few))))))


def out_go(c: Bool, +x: U32, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +ec: {U32.is_le(M.one(), M.lead(x, s, M.one())) == c : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, P0.O1{x}, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest, done), few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(2n, G.one.go(G.exits(c, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, B.Lane{2n, Some{8n}, Game.East{}}, 1n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, P0.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}), 1n, M.lead(x, s, M.one()), G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, P0.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      (five, (made, (rid, lv))) = h
      (P0.St{a, p, turn, r, low1, n1, P0.O0{}, low2, 0n, n3, 1n+sold}, (P0.Gh{left, wait, d, e, eo, f0, f1, 0n}, (rest, (2n <> done, ({==}, ((T.second({f2 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 2n <> done, P0.nap1(r, n1), 0n, n3, f0, f1, 0n), V.five_had2(qz, cz0, cz1, rest, done, P0.nap1(r, n1), 0n, n3, f0, f1, f2, 0n, {==}, five)), (made, (rid, Unit{}))), few))))))
    case False{}:
      (five, (made, (rid, ((below, near_), (some_, room))))) = h
      +some = {some_ : T.Le(1n, eo)}
      +near = {D.fall_near(o1, gp, x, s, v, 12n, eo, P0.gear_speed(s, o1, gp, v, gear), below, near_) : D.Near(o1, M.lead(x, s, M.one()), Nat.mul(A.pred(eo), v))}
      +both = {V.five_had2(qz, cz0, cz1, rest, done, P0.nap1(r, n1), 0n, n3, f0, f1, f2, 0n, {==}, five) : M.Both({f2 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 2n <> done, P0.nap1(r, n1), 0n, n3, f0, f1, 0n))}
      (P0.St{a, p, turn, r, low1, n1, P0.O1{M.lead(x, s, M.one())}, M.lead(x, s, M.one()), 0n, n3, sold}, (P0.Gh{left, wait, d, e, A.pred(eo), f0, f1, 0n}, (rest, (2n <> done, ({==}, ((T.second({f2 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 2n <> done, P0.nap1(r, n1), 0n, n3, f0, f1, 0n), both),
        (made, (rid, ((P0.in_lead(x, s), near), (D.still_to_go(A.pred(eo), o1, M.lead(x, s, M.one()), v, D.speed_one(o1, gp, s, v, 12n, P0.gear_speed(s, o1, gp, v, gear)), near, ec),
          leave_sum(eo, f0, wait, f2, some, room, T.first({f2 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 2n <> done, P0.nap1(r, n1), 0n, n3, f0, f1, 0n), both))))))), few))))))

def out_turn(u: P0.Out, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest, done), few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{P0.belt2(u, low2, n2)}, Some{G.Track{s, False{}, Game.East{}, Some{8n}, False{}}}, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 2n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match u:
    case P0.O0{}:
      empty_nod(Nat.is_eq(dozed(n2), 60n), dozed(n2), {==}, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, h, few)
    case P0.O1{+x}:
      out_go(U32.is_le(M.one(), M.lead(x, s, M.one())), x, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, {==}, g, l, base, was, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, gear, h, few)
