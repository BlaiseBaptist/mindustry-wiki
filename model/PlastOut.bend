import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastOne.bend as P
import ./PlastTurns.bend as U
import ./Timing.bend as T

# The belt out of PlastOne, its far belt and what takes the plastanium.
# Written by explore/plast/proof/pre.py from out.src.


def sink_turn(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 5n <> rest, done), few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 5n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, P.parts(t, o, s, f3, al), tk, 5n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five, more) = h
  (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, f2}, (rest, (5n <> done, ({==}, ((U.five_had5(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five), more), few))))))

def far_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 4n <> rest, done), few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 4n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 4n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (five, more) = h
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, new, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, f2}, (M.swap(rest), (done, ({==}, ((U.five_slept4(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, new, P.ones_yes(new, True{}, ec), five), more), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (five, more) = h
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, new, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, f2}, (rest, (4n <> done, ({==}, ((U.five_had4(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, new, P.ones_yes(new, False{}, ec), five), more), few))))))

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def far_turn(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 4n <> rest, done), few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 4n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{s, False{}, Game.North{}, f3, al}}, P.parts(t, o, s, f3, al), tk, 4n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  far_nod(Nat.is_eq(dozed(n3), 60n), dozed(n3), {==}, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, h, few)

# ---- The belt out ----

def leave_sum(+eo: Nat, +f0: Nat, +wait: Nat, +f2: Nat, +one: T.Le(1n, eo), +h: T.Le(Nat.add(eo, f0), Nat.add(wait, f2)), +its: {f2 == 1n : Nat}) -> T.Le(Nat.add(A.pred(eo), f0), Nat.add(wait, 0n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [A.pred(eo), f0, wait, eo, f2], (P.pred_step(eo, one), (h, (A.le_of_eq(f2, 1n, its), Unit{}))), {==})


def empty_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, P.O0{}, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest, done), few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 2n, G.Work{P.cells(a, p, turn, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (five, (made, (rid, lv))) = h
      (P.St{a, p, turn, r, low1, n1, P.O0{}, low2, new, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, 0n}, (M.swap(rest), (done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(M.swap(rest), done, P.nap1(r, n1), new, n3, f0, f1, 0n), U.five_slept2(rest, done, P.nap1(r, n1), n2, n3, f0, f1, f2, new, P.ones_yes(new, True{}, ec), five)), (made, (rid, Unit{}))), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (five, (made, (rid, lv))) = h
      (P.St{a, p, turn, r, low1, n1, P.O0{}, low2, new, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, 0n}, (rest, (2n <> done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(rest, 2n <> done, P.nap1(r, n1), new, n3, f0, f1, 0n), U.five_had2(rest, done, P.nap1(r, n1), n2, n3, f0, f1, f2, new, P.ones_yes(new, False{}, ec), five)), (made, (rid, Unit{}))), few))))))


def out_go(c: Bool, +x: U32, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +ec: {U32.is_le(M.one(), M.lead(x, s, M.one())) == c : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest, done), few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(2n, G.one.go(G.exits(c, P.parts(t, o, s, f3, al), tk, B.Lane{2n, Some{5n}, Game.East{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}), 1n, M.lead(x, s, M.one()), G.Work{P.cells(a, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      (five, (made, (rid, lv))) = h
      (P.St{a, p, turn, r, low1, n1, P.O0{}, low2, 0n, n3, 1n+sold}, (P.Gh{left, wait, d, e, eo, f0, f1, 0n}, (rest, (2n <> done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(rest, 2n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n), U.five_had2(rest, done, P.nap1(r, n1), 0n, n3, f0, f1, f2, 0n, {==}, five)), (made, (rid, Unit{}))), few))))))
    case False{}:
      (five, (made, (rid, ((below, near_), (some_, room))))) = h
      +some = {some_ : T.Le(1n, eo)}
      +near = {D.fall_near(o1, gp, x, s, v, 12n, eo, P.gear_speed(s, o1, gp, v, gear), below, near_) : D.Near(o1, M.lead(x, s, M.one()), Nat.mul(A.pred(eo), v))}
      +both = {U.five_had2(rest, done, P.nap1(r, n1), 0n, n3, f0, f1, f2, 0n, {==}, five) : M.Both({f2 == 1n : Nat}, U.Five(rest, 2n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n))}
      (P.St{a, p, turn, r, low1, n1, P.O1{M.lead(x, s, M.one())}, M.lead(x, s, M.one()), 0n, n3, sold}, (P.Gh{left, wait, d, e, A.pred(eo), f0, f1, 0n}, (rest, (2n <> done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(rest, 2n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n), both),
        (made, (rid, ((P.in_lead(x, s), near), (D.still_to_go(A.pred(eo), o1, M.lead(x, s, M.one()), v, D.speed_one(o1, gp, s, v, 12n, P.gear_speed(s, o1, gp, v, gear)), near, ec),
          leave_sum(eo, f0, wait, f2, some, room, T.first({f2 == 1n : Nat}, U.Five(rest, 2n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n), both))))))), few))))))

def out_turn(u: P.Out, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest, done), few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 2n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{P.belt2(u, low2, n2)}, Some{G.Track{s, False{}, Game.East{}, Some{5n}, False{}}}, P.parts(t, o, s, f3, al), tk, 2n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match u:
    case P.O0{}:
      empty_nod(Nat.is_eq(dozed(n2), 60n), dozed(n2), {==}, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, h, few)
    case P.O1{+x}:
      out_go(U32.is_le(M.one(), M.lead(x, s, M.one())), x, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, {==}, g, l, base, was, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, gear, h, few)
