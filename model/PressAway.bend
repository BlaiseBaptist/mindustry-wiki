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

# The belt out of PressPair, the belt after the sorter that never gets anything, and what
# takes the graphite. Written by explore/graphite/proof/pre.py from away.src.


def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def sink_turn(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 6n <> rest, done), few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 6n <> rest)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{G.Still{}}, Some{G.Sink{0n}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 6n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  (all, more) = h
  (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, 0n}, (rest, (6n <> done, ({==}, ((T.second({f6 == 1n : Nat}, U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, 0n], rest, 6n <> done), U.had(6n, [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], rest, done, 0n, {==}, all)), more), few))))))

def idle_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 5n <> rest, done), few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 5n <> rest)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 5n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (all, more) = h
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, new, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, 0n, f6}, (M.swap(rest), (done, ({==}, ((T.second({h5 == 1n : Nat}, U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), new, 0n], [f0, f1, 0n, f3, f4, 0n, f6], M.swap(rest), done), U.slept(5n, [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], rest, done, new, P.ones_yes(new, True{}, ec), all)), more), P.swap_few(rest, Nat.add(f0, f1), mm, few)))))))
    case False{}:
      (all, more) = h
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, new, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, 0n, f6}, (rest, (5n <> done, ({==}, ((T.second({h5 == 1n : Nat}, U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), new, 0n], [f0, f1, 0n, f3, f4, 0n, f6], rest, 5n <> done), U.had(5n, [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], rest, done, new, P.ones_yes(new, False{}, ec), all)), more), few))))))

def idle_turn(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 5n <> rest, done), few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 5n <> rest)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{G.Belt{G.Empty{}, M.one(), n5}}, Some{G.Track{s, False{}, Game.South{}, f5, al}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 5n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  idle_nod(Nat.is_eq(dozed(n5), 60n), dozed(n5), {==}, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, h, few)

# ---- The belt out ----


# After its turn.
def away(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +u: P.Ride, +low: U32, +e2: Nat, +awake: {Q.nap_of(u, 0n) == 0n : Nat}, +all: U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), ones: M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), out: W.Outward(o1, v, u, e2), +long: T.Le(e2, 15n),
  room: E.Room(P.len(u), m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))))) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low, 0n, r, low4, n4, n5), 3n <> done, rest, sold, False{}, False{}}):
  (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low, 0n, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, e2, z, tag, f0, f1, 0n, f4, h5, f6}, (rest, (3n <> done, ({==},
    (((%Equal.sym(Nat, Q.nap_of(u, 0n), 0n, awake) : U.All([0n, 0n, 60n, _, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done)
      all), (ones, (ins, ((out, long), (room, sum))))), few))))))

def sold_one(+c0: Nat, +c1: Nat, +n: Nat, +mh: Nat, +sold: Nat, +was: Nat, +h: T.Le(Nat.add(c0, c1), Nat.add(Nat.add(1n, n), Nat.add(mh, Nat.add(sold, was))))) -> T.Le(Nat.add(c0, c1), Nat.add(n, Nat.add(mh, Nat.add(Nat.add(1n, sold), was)))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}], [c0, c1, n, mh, sold, was], (h, Unit{}), {==})


# W.One graphite, at y: it leaves or not.
def one_out(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +u: P.Ride, +y: U32, +ec: {U32.is_le(M.one(), y) == c : Bool}, +iny: P.In(y), +eg: Nat, +e2: Nat, +lg: T.Le(eg, 15n), +l2: T.Le(e2, 15n), +all: U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), ones: M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm),
  gone: E.Room(0n, m0, m1, j, tag, z, eg, wait0, f0, f0, wait1, f1, f1, 0n), stay: {U32.is_le(M.one(), y) == False{} : Bool} -> M.Both(D.Near(o1, y, Nat.mul(e2, v)), E.Room(1n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n)), +sum: T.Le(Nat.add(c0, c1), Nat.add( 1n, Nat.add(Nat.add(m0, m1), Nat.add(sold, was))))) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(3n, G.one.go(G.exits(c, Q.parts(t, oa, ob, s, sf, f5, al), tk, B.Lane{3n, Some{6n}, Game.South{}}, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), 0n, y, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      away(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, 1n+sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, z, tag, f0, f1, f4, h5, f6, rest, done, mm, P.R0{}, low3, eg, {==}, all, ones, ins, few, Unit{}, lg, gone, sold_one(c0, c1, 0n, Nat.add(m0, m1), sold, was, sum))
    case False{}:
      +got = {stay(ec) : M.Both(D.Near(o1, y, Nat.mul(e2, v)), E.Room(1n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n))}
      away(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, z, tag, f0, f1, f4, h5, f6, rest, done, mm, P.R1{y}, y, e2, {==}, all, ones, ins, few, (iny, T.first(D.Near(o1, y, Nat.mul(e2, v)), E.Room(1n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n), got)), l2,
        T.second(D.Near(o1, y, Nat.mul(e2, v)), E.Room(1n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n), got), sum)

# Past the middle still, a step on.
def step_past(+s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32, +q: U32, +hq: Sd.Past(q), +gear: W.Slow(s, o1, gp, v, mid)) -> Sd.Past(M.lead(q, s, M.one())):
  Sd.lead_past(q, s, hq, D.speed_short(o1, gp, s, v, 12n, W.slow_speed(s, o1, gp, v, mid, gear)))

def behind_past(+s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32, +q: U32, +y: U32, +hq: Sd.Past(q), +gear: W.Slow(s, o1, gp, v, mid)) -> Sd.Past(M.follow(q, y, s, M.one())):
  Sd.follow_past(q, y, s, hq, D.speed_short(o1, gp, s, v, 12n, W.slow_speed(s, o1, gp, v, mid, gear)))

def two_out(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +u: P.Ride, +y: U32, +q: U32, +ec: {U32.is_le(M.one(), y) == c : Bool}, +iny: P.In(y), +hq: Sd.Past(q), +gear: W.Slow(s, o1, gp, v, mid), +j4: T.Le(j, 4n), +e2: Nat, +l2: T.Le(e2, 15n), +all: U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), ones: M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm),
  +gone: E.Room(1n, m0, m1, j, tag, z, 15n, wait0, f0, f0, wait1, f1, f1, 0n), stay: {U32.is_le(M.one(), y) == False{} : Bool} -> M.Both(D.Near(o1, y, Nat.mul(e2, v)), E.Room(2n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n)), +sum: T.Le(Nat.add(c0, c1), Nat.add( 2n, Nat.add(Nat.add(m0, m1), Nat.add(sold, was))))) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(3n, G.two.go(G.exits(c, Q.parts(t, oa, ob, s, sf, f5, al), tk, B.Lane{3n, Some{6n}, Game.South{}}, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), 0n, y, 0n, q, s, M.one(), Q.parts(t, oa, ob, s, sf, f5, al), tk, B.Lane{3n, Some{6n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      one_out(U32.is_le(M.one(), M.lead(q, s, M.one())), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, 1n+sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, z, tag, f0, f1, f4, h5, f6, rest, done, mm, u, M.lead(q, s, M.one()), {==}, P.in_lead(q, s), 15n, 15n, {==}, {==}, all, ones, ins, few,
        E.then_last(m0, m1, j, tag, z, 15n, wait0, f0, f0, wait1, f1, f1, j4, {==}, gone),
        w => (W.from_middle(s, o1, gp, v, mid, M.lead(q, s, M.one()), step_past(s, o1, gp, v, mid, q, hq, gear), gear), gone), sold_one(c0, c1, 1n, Nat.add(m0, m1), sold, was, sum))
    case False{}:
      +got = {stay(ec) : M.Both(D.Near(o1, y, Nat.mul(e2, v)), E.Room(2n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n))}
      away(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, z, tag, f0, f1, f4, h5, f6, rest, done, mm, P.R2{y, M.follow(q, y, s, M.one())}, M.lower(y, M.follow(q, y, s, M.one())), e2, {==}, all, ones, ins, few,
        ((iny, T.first(D.Near(o1, y, Nat.mul(e2, v)), E.Room(2n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n), got)), behind_past(s, o1, gp, v, mid, q, y, hq, gear)), l2,
        T.second(D.Near(o1, y, Nat.mul(e2, v)), E.Room(2n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n), got), sum)

def three_out(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +u: P.Ride, +y: U32, +q: U32, +x3: U32, +ec: {U32.is_le(M.one(), y) == c : Bool}, +iny: P.In(y), +hq: Sd.Past(q), +h3: Sd.Past(x3), +gear: W.Slow(s, o1, gp, v, mid), +j4: T.Le(j, 4n), +e2: Nat, +l2: T.Le(e2, 15n), +all: U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), ones: M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm),
  +gone: E.Room(2n, m0, m1, j, tag, z, 15n, wait0, f0, f0, wait1, f1, f1, 0n), stay: {U32.is_le(M.one(), y) == False{} : Bool} -> M.Both(D.Near(o1, y, Nat.mul(e2, v)), E.Room(3n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n)), +sum: T.Le(Nat.add(c0, c1), Nat.add( 3n, Nat.add(Nat.add(m0, m1), Nat.add(sold, was))))) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.settle(3n, G.three.go(G.exits(c, Q.parts(t, oa, ob, s, sf, f5, al), tk, B.Lane{3n, Some{6n}, Game.South{}}, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), 0n, y, 0n, q, 0n, x3, s, M.one(), Q.parts(t, oa, ob, s, sf, f5, al), tk, B.Lane{3n, Some{6n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}))):
  match c:
    case True{}:
      two_out(U32.is_le(M.one(), M.lead(q, s, M.one())), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, 1n+sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, z, tag, f0, f1, f4, h5, f6, rest, done, mm, u, M.lead(q, s, M.one()), x3, {==}, P.in_lead(q, s), h3, gear, j4, 15n, {==}, all, ones, ins, few,
        E.next_out(0n, m0, m1, j, tag, z, 15n, wait0, f0, f0, wait1, f1, f1, gone),
        w => (W.from_middle(s, o1, gp, v, mid, M.lead(q, s, M.one()), step_past(s, o1, gp, v, mid, q, hq, gear), gear), gone), sold_one(c0, c1, 2n, Nat.add(m0, m1), sold, was, sum))
    case False{}:
      +got = {stay(ec) : M.Both(D.Near(o1, y, Nat.mul(e2, v)), E.Room(3n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n))}
      +q2 = {M.follow(q, y, s, M.one()) : U32}
      away(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, z, tag, f0, f1, f4, h5, f6, rest, done, mm, P.R3{y, q2, M.follow(x3, q2, s, M.one())}, M.lower(M.lower(y, q2), M.follow(x3, q2, s, M.one())), e2, {==}, all, ones, ins, few,
        ((iny, T.first(D.Near(o1, y, Nat.mul(e2, v)), E.Room(3n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n), got)), (behind_past(s, o1, gp, v, mid, q, y, hq, gear), behind_past(s, o1, gp, v, mid, x3, q2, h3, gear))), l2,
        T.second(D.Near(o1, y, Nat.mul(e2, v)), E.Room(3n, m0, m1, j, tag, z, e2, wait0, f0, f0, wait1, f1, f1, 0n), got), sum)

# ---- Its turn ----


# The lead item, a step on: if it doesn't leave, it has a step less to go.
def lead_stays(+s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32, +x: U32, +c: Nat, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +gear: W.Slow(s, o1, gp, v, mid),
  +inx: P.In(x), +near: D.Near(o1, x, Nat.mul(eo, v)), room: E.Room(1n+c, m0, m1, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 1n), +off: {U32.is_le(M.one(), M.lead(x, s, M.one())) == False{} : Bool}) ->
    M.Both(D.Near(o1, M.lead(x, s, M.one()), Nat.mul(A.pred(eo), v)), E.Room(1n+c, m0, m1, j, tag, A.pred(z), A.pred(eo), wx, ux, gx, wy, uy, gy, 0n)):
  +sp = {W.slow_speed(s, o1, gp, v, mid, gear) : D.Speed(o1, gp, s, v, 12n)}
  +near2 = {D.fall_near(o1, gp, x, s, v, 12n, eo, sp, inx, near) : D.Near(o1, M.lead(x, s, M.one()), Nat.mul(A.pred(eo), v))}
  (near2, E.moves(z, eo, c, m0, m1, j, tag, wx, ux, gx, wy, uy, gy, D.still_to_go(A.pred(eo), o1, M.lead(x, s, M.one()), v, D.speed_one(o1, gp, s, v, 12n, sp), near2, off), room))

def pred_15(eo: Nat, +h: T.Le(eo, 15n)) -> T.Le(A.pred(eo), 15n):
  match eo:
    case 0n:
      h
    case 1n++x:
      A.le_trans(x, 1n+x, 15n, A.le_succ(x), h)

def rest_nod(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, n3, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 1n, f4, h5, f6], 3n <> rest, done),
  ones: M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), +long: T.Le(eo, 15n), room: E.Room(0n, m0, m1, j, tag, A.pred(z), eo, wait0, f0, f0, wait1, f1, f1, 0n), sum: T.Le(Nat.add(c0, c1), Nat.add(0n, Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 3n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R0{}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, P.R0{}, low3, new, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, A.pred(z), tag, f0, f1, 0n, f4, h5, f6}, (M.swap(rest), (done, ({==},
        ((T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, new, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], M.swap(rest), done), U.slept(3n, [0n, 0n, 60n, n3, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 1n, f4, h5, f6], rest, done, new, P.ones_yes(new, True{}, ec), all)), (ones, (ins, ((Unit{}, long), (room, sum))))),
          P.swap_few(rest, Nat.add(f0, f1), mm, few)))))))
    case False{}:
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, P.R0{}, low3, new, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, A.pred(z), tag, f0, f1, 0n, f4, h5, f6}, (rest, (3n <> done, ({==},
        ((T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, new, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), U.had(3n, [0n, 0n, 60n, n3, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 1n, f4, h5, f6], rest, done, new, P.ones_yes(new, False{}, ec), all)), (ones, (ins, ((Unit{}, long), (room, sum))))),
          few))))))


def out_at(u: P.Ride, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +gear: W.Slow(s, o1, gp, v, mid), +j4: T.Le(j, 4n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 1n, f4, h5, f6], 3n <> rest, done),
  +ones: M.Both(W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4), W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)), +ins: M.Both(W.Inward(o1, vf, r, e), P.Dry(r, f4, l)), out: W.Outward(o1, v, u, eo), +long: T.Le(eo, 15n), +room: E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, 1n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.belt(0n, u, low3, n3)}, Some{G.Track{s, False{}, Game.South{}, Some{6n}, False{}}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 3n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  match u:
    case P.R0{}:
      rest_nod(Nat.is_eq(dozed(n3), 60n), dozed(n3), {==}, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f4, h5, f6, rest, done, mm, all, ones, ins, long, E.rests(m0, m1, z, j, tag, eo, wait0, f0, f0, wait1, f1, f1, room), sum, few)
    case P.R1{+x}:
      (inx_, near_) = out
      +inx = {inx_ : P.In(x)}
      +near = {near_ : D.Near(o1, x, Nat.mul(eo, v))}
      one_out(U32.is_le(M.one(), M.lead(x, s, M.one())), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, A.pred(z), tag, f0, f1, f4, h5, f6, rest, done, mm, P.R1{x}, M.lead(x, s, M.one()), {==}, P.in_lead(x, s), eo, A.pred(eo), long, pred_15(eo, long), T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), U.had(3n, [0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 1n, f4, h5, f6], rest, done, 0n, {==}, all)), ones, ins, few,
        E.last_out(z, m0, m1, eo, j, tag, wait0, f0, f0, wait1, f1, f1, j4, room),
        w => lead_stays(s, o1, gp, v, mid, x, 0n, m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, gear, inx, near, room, w), sum)
    case P.R2{+x, +q}:
      ((inx_, near_), hq) = out
      +inx = {inx_ : P.In(x)}
      +near = {near_ : D.Near(o1, x, Nat.mul(eo, v))}
      two_out(U32.is_le(M.one(), M.lead(x, s, M.one())), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, A.pred(z), tag, f0, f1, f4, h5, f6, rest, done, mm, P.R2{x, q}, M.lead(x, s, M.one()), q, {==}, P.in_lead(x, s), hq, gear, j4, A.pred(eo), pred_15(eo, long), T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), U.had(3n, [0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 1n, f4, h5, f6], rest, done, 0n, {==}, all)), ones, ins, few,
        E.first_out(z, 0n, m0, m1, eo, j, tag, wait0, f0, f0, wait1, f1, f1, room),
        w => lead_stays(s, o1, gp, v, mid, x, 1n, m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, gear, inx, near, room, w), sum)
    case P.R3{+x, +q, +x3}:
      ((inx_, near_), (hq, h3)) = out
      +inx = {inx_ : P.In(x)}
      +near = {near_ : D.Near(o1, x, Nat.mul(eo, v))}
      three_out(U32.is_le(M.one(), M.lead(x, s, M.one())), t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, A.pred(z), tag, f0, f1, f4, h5, f6, rest, done, mm, P.R3{x, q, x3}, M.lead(x, s, M.one()), q, x3, {==}, P.in_lead(x, s), hq, h3, gear, j4, A.pred(eo), pred_15(eo, long), T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), U.had(3n, [0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 1n, f4, h5, f6], rest, done, 0n, {==}, all)), ones, ins, few,
        E.first_out(z, 1n, m0, m1, eo, j, tag, wait0, f0, f0, wait1, f1, f1, room),
        w => lead_stays(s, o1, gp, v, mid, x, 2n, m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, gear, inx, near, room, w), sum)

def out_turn(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +gear: W.Slow(s, o1, gp, v, mid), +j4: T.Le(j, 4n), h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 3n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 3n <> rest)) -> W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.belt(0n, u, low3, n3)}, Some{G.Track{s, False{}, Game.South{}, Some{6n}, False{}}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 3n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  (all_, (ones, (ins, ((out, long), (room, sum))))) = h
  +all = {all_ : U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], 3n <> rest, done)}
  +one = {T.first({f3 == 1n : Nat}, U.All([0n, 0n, 60n, 0n, Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, 0n, f4, h5, f6], rest, 3n <> done), U.had(3n, [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], rest, done, 0n, {==}, all)) : {f3 == 1n : Nat}}
  out_at(u, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f4, h5, f6, rest, done, mm, gear, j4, (%one : U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, _, f4, h5, f6], 3n <> rest, done); all), ones, ins, out, long,
    (%one : E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, _); room), sum, few)
