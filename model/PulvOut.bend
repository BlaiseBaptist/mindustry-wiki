import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PressOrder.bend as O
import ./PulvSums.bend as S
import ./PulvOne.bend as P
import ./PulvTurns.bend as U
import ./Timing.bend as T

# The belt out of PulvOne, the empty belt before the belt in, and what takes the sand.
# Written by explore/pulver/proof/pre.py from out.src, after PulvOut of claude/bend2-graphite.

def sink_turn(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 6n <> rest, done), few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 6n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{G.Still{}}, Some{G.Sink{0n}}, P.parts(t, s, s2), tk, 6n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five, more) = h
  (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, f2}, (rest, (6n <> done, ({==}, ((U.five_had4(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five), more), few))))))

def far_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 5n <> rest, done), few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 5n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 5n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (five, more) = h
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, new, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, f2}, (M.swap(rest), (done, ({==}, ((U.five_slept3(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, new, P.ones_yes(new, True{}, ec), five), more), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (five, more) = h
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, new, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, f2}, (rest, (5n <> done, ({==}, ((U.five_had3(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, new, P.ones_yes(new, False{}, ec), five), more), few))))))

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def far_turn(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 5n <> rest, done), few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 5n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{s2, False{}, Game.South{}, Some{3n}, True{}}}, P.parts(t, s, s2), tk, 5n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  far_nod(Nat.is_eq(dozed(n3), 60n), dozed(n3), {==}, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, h, few)

# ---- The belt out ----

def leave_sum(+eo: Nat, +f0: Nat, +w: Nat, +f2: Nat, +one: T.Le(1n, eo), +h: T.Le(Nat.add(eo, f0), Nat.add(w, f2)), +its: {f2 == 1n : Nat}) -> T.Le(Nat.add(A.pred(eo), f0), Nat.add(w, 0n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [A.pred(eo), f0, w, eo, f2], (P.pred_step(eo, one), (h, (A.le_of_eq(f2, 1n, its), Unit{}))), {==})


def empty_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, P.O0{}, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 4n <> rest, done), few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 4n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 4n, G.Work{P.cells(a, p, turn, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (five, (made, (pace, (rid, lv)))) = h
      (P.St{a, p, turn, r, low1, n1, P.O0{}, low2, new, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, 0n}, (M.swap(rest), (done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(M.swap(rest), done, P.nap1(r, n1), new, n3, f0, f1, 0n), U.five_slept2(rest, done, P.nap1(r, n1), n2, n3, f0, f1, f2, new, P.ones_yes(new, True{}, ec), five)), (made, (pace, (rid, Unit{})))), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (five, (made, (pace, (rid, lv)))) = h
      (P.St{a, p, turn, r, low1, n1, P.O0{}, low2, new, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, 0n}, (rest, (4n <> done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(rest, 4n <> done, P.nap1(r, n1), new, n3, f0, f1, 0n), U.five_had2(rest, done, P.nap1(r, n1), n2, n3, f0, f1, f2, new, P.ones_yes(new, False{}, ec), five)), (made, (pace, (rid, Unit{})))), few))))))


def out_go(c: Bool, +x: U32, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +ec: {U32.is_le(M.one(), M.lead(x, s2, M.one())) == c : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s2, o1, gp, v), h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 4n <> rest, done), few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 4n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(4n, G.one.go(G.exits(c, P.parts(t, s, s2), tk, B.Lane{4n, Some{6n}, Game.South{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}), 0n, M.lead(x, s2, M.one()), G.Work{P.cells(a, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      (five, (made, (pace, (rid, lv)))) = h
      (P.St{a, p, turn, r, low1, n1, P.O0{}, low2, 0n, n3, 1n+sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, 0n}, (rest, (4n <> done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(rest, 4n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n), U.five_had2(rest, done, P.nap1(r, n1), 0n, n3, f0, f1, f2, 0n, {==}, five)), (made, (pace, (rid, Unit{})))), few))))))
    case False{}:
      (five, (made, (pace, (rid, ((below, near_), (some_, room)))))) = h
      +some = {some_ : T.Le(1n, eo)}
      +near = {D.fall_near(o1, gp, x, s2, v, 12n, eo, P.gear_speed(s2, o1, gp, v, gear), below, near_) : D.Near(o1, M.lead(x, s2, M.one()), Nat.mul(A.pred(eo), v))}
      +both = {U.five_had2(rest, done, P.nap1(r, n1), 0n, n3, f0, f1, f2, 0n, {==}, five) : M.Both({f2 == 1n : Nat}, U.Five(rest, 4n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n))}
      (P.St{a, p, turn, r, low1, n1, P.O1{M.lead(x, s2, M.one())}, M.lead(x, s2, M.one()), 0n, n3, sold}, (P.Gh{left, w, d, e, A.pred(eo), y, f0, f1, 0n}, (rest, (4n <> done, ({==}, ((T.second({f2 == 1n : Nat}, U.Five(rest, 4n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n), both),
        (made, (pace, (rid, ((P.in_lead(x, s2), near), (D.still_to_go(A.pred(eo), o1, M.lead(x, s2, M.one()), v, D.speed_one(o1, gp, s2, v, 12n, P.gear_speed(s2, o1, gp, v, gear)), near, ec),
          leave_sum(eo, f0, w, f2, some, room, T.first({f2 == 1n : Nat}, U.Five(rest, 4n <> done, P.nap1(r, n1), 0n, n3, f0, f1, 0n), both)))))))), few))))))

def out_turn(u: P.Out, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s2, o1, gp, v), h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 4n <> rest, done), few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 4n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{P.belt2(u, low2, n2)}, Some{G.Track{s2, False{}, Game.South{}, Some{6n}, False{}}}, P.parts(t, s, s2), tk, 4n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match u:
    case P.O0{}:
      empty_nod(Nat.is_eq(dozed(n2), 60n), dozed(n2), {==}, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, h, few)
    case P.O1{+x}:
      out_go(U32.is_le(M.one(), M.lead(x, s2, M.one())), x, t, tk, s, s2, o1, gp, v, k, {==}, g, l, base, was, p0, had, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, gear, h, few)
