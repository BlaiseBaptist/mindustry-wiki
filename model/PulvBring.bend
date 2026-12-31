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
import ./PulvShare.bend as H

# The scrap belt of PulvPair: its first goes through the sorter to a pulverizer with room.
# Written by explore/pulver/proof/pre.py from bring.src, after
# PressBring of claude/bend2-graphite.

# ---- A pulverizer with ten scrap ----

def sated_any(a: Nat, +k: Nat, +g: Nat, +m: Nat, +y: Bool, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +m2: Nat, +y2: Bool, +e2: Nat, +full: {Q.room(a) == False{} : Bool}, +fu: T.Le(u, 1n), +some: T.Le(1n, e2), +most: T.Le(e2, 13n),
  st: X.Side(k, g, m, y, a, w, d, e, u, f)) -> X.Side(k, g, m2, y2, a, w, d, e2, u, 0n):
  match a:
    case 0n:
      Empty.absurd(X.Side(k, g, m2, y2, 0n, w, d, e2, u, 0n), A.true_false(full))
    case 1n:
      Empty.absurd(X.Side(k, g, m2, y2, 1n, w, d, e2, u, 0n), A.true_false(full))
    case 2n:
      Empty.absurd(X.Side(k, g, m2, y2, 2n, w, d, e2, u, 0n), A.true_false(full))
    case 3n:
      Empty.absurd(X.Side(k, g, m2, y2, 3n, w, d, e2, u, 0n), A.true_false(full))
    case 4n:
      Empty.absurd(X.Side(k, g, m2, y2, 4n, w, d, e2, u, 0n), A.true_false(full))
    case 5n:
      Empty.absurd(X.Side(k, g, m2, y2, 5n, w, d, e2, u, 0n), A.true_false(full))
    case 6n:
      Empty.absurd(X.Side(k, g, m2, y2, 6n, w, d, e2, u, 0n), A.true_false(full))
    case 7n:
      Empty.absurd(X.Side(k, g, m2, y2, 7n, w, d, e2, u, 0n), A.true_false(full))
    case 8n:
      Empty.absurd(X.Side(k, g, m2, y2, 8n, w, d, e2, u, 0n), A.true_false(full))
    case 9n:
      Empty.absurd(X.Side(k, g, m2, y2, 9n, w, d, e2, u, 0n), A.true_false(full))
    case 10n++b:
      X.sated(k, g, m, y, b, w, d, e, u, f, m2, y2, e2, 0n, fu, some, most, st)

# ---- What both pulverizers have, by how much scrap is on its way ----

def Halves(+k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, +m: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +f: Nat) -> Data:
  M.Both(X.Side(k, g, m, Bool.not(b), a0, wait0, d0, e, f0, f), X.Side(k, g, m, b, a1, wait1, d1, e, f1, f))


# The lead scrap at x gets in, or the belt keeps it, with a count e2 that fits.
def Gone(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +vf: Nat, +l: Nat, +k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n: Nat, +x: U32) -> Type:
  (&a2:Nat -> &a3:Nat -> &b2:Bool -> {G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == Some{G.Work{Q.cells(a2, m0, p0, t0, a3, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>} & Halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(n, l), b2, a2, a3, 13n, 0n)) |
    ({G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>} & (&e2:Nat -> M.Both(Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, e2, 0n), D.Near(o1, x, Nat.mul(e2, vf)))))

def taken_if(c0: Bool, c1: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +vf: Nat, +l: Nat, +k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n: Nat, +x: U32, +gp: U32, +e0: {Q.room(a0) == c0 : Bool}, +e1: {Q.room(a1) == c1 : Bool}, +e: Nat, +f: Nat, +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +hf: T.Le(f, 1n), +gear: W.Fast(sf, o1, gp, vf), +end: {U32.is_le(M.one(), x) == True{} : Bool},
  +its: {G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == Q.after(Q.goes(c0, c1, b), a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}, st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, e, f)) -> Gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x):
  match c0 c1 b:
    case True{} True{} False{}:
      (s0, s1) = st
      Inl{(1n+a0, (a1, (True{}, (its, (X.gets(k, g, Nat.add(n, l), a0, wait0, d0, e, f0, f, s0), X.lets(k, g, Nat.add(n, l), a1, wait1, d1, e, f1, f, hf, s1))))))}
    case True{} True{} True{}:
      (s0, s1) = st
      Inl{(a0, (1n+a1, (False{}, (its, (X.lets(k, g, Nat.add(n, l), a0, wait0, d0, e, f0, f, hf, s0), X.gets(k, g, Nat.add(n, l), a1, wait1, d1, e, f1, f, s1))))))}
    case True{} False{} +b:
      (s0, s1) = st
      Inl{(1n+a0, (a1, (b, (its, (X.alone(k, g, Nat.add(n, l), Bool.not(b), a0, wait0, d0, e, f0, f, s0), sated_any(a1, k, g, 1n+Nat.add(n, l), b, wait1, d1, e, f1, f, Nat.add(n, l), b, 13n, e1, h1, {==}, {==}, s1))))))}
    case False{} True{} +b:
      (s0, s1) = st
      Inl{(a0, (1n+a1, (b, (its, (sated_any(a0, k, g, 1n+Nat.add(n, l), Bool.not(b), wait0, d0, e, f0, f, Nat.add(n, l), Bool.not(b), 13n, e0, h0, {==}, {==}, s0), X.alone(k, g, Nat.add(n, l), b, a1, wait1, d1, e, f1, f, s1))))))}
    case False{} False{} +b:
      (s0, s1) = st
      Inr{(its, (1n, ((sated_any(a0, k, g, 1n+Nat.add(n, l), Bool.not(b), wait0, d0, e, f0, f, 1n+Nat.add(n, l), Bool.not(b), 1n, e0, h0, {==}, {==}, s0), sated_any(a1, k, g, 1n+Nat.add(n, l), b, wait1, d1, e, f1, f, 1n+Nat.add(n, l), b, 1n, e1, h1, {==}, {==}, s1)),
        D.longer(o1, x, vf, 0n, 1n, D.ended(o1, x, vf, D.speed_one(o1, gp, sf, vf, 5n, W.fast_speed(sf, o1, gp, vf, gear)), end), {==}))))}

def gone_if(c: Bool, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +vf: Nat, +l: Nat, +k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n: Nat, +x: U32, +gp: U32, +ec: {U32.is_le(M.one(), x) == c : Bool}, +e: Nat, +f: Nat, +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +hf: T.Le(f, 1n), +gear: W.Fast(sf, o1, gp, vf), +es: Nat,
  +its: {G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == G.exits(c, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) : Maybe<&2, G.Work>}, st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, e, f), stay: {U32.is_le(M.one(), x) == False{} : Bool} -> M.Both(Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, es, 0n), D.Near(o1, x, Nat.mul(es, vf)))) -> Gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x):
  match c:
    case True{}:
      taken_if(Q.room(a0), Q.room(a1), t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x, gp, {==}, {==}, e, f, h0, h1, hf, gear, ec,
        Equal.trans(Maybe<&2, G.Work>, G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), G.exits(True{}, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Q.after(Q.goes(Q.room(a0), Q.room(a1), b), a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold), its, Q.gives(Q.room(a0), Q.room(a1), t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, rest, done, sold, {==}, {==})), st)
    case False{}:
      Inr{(its, (es, stay(ec)))}

def gone(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +vf: Nat, +l: Nat, +k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n: Nat, +x: U32, +gp: U32, +e: Nat, +f: Nat, +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +hf: T.Le(f, 1n), +gear: W.Fast(sf, o1, gp, vf), +es: Nat,
  st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, e, f), stay: {U32.is_le(M.one(), x) == False{} : Bool} -> M.Both(Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, es, 0n), D.Near(o1, x, Nat.mul(es, vf)))) -> Gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x):
  gone_if(U32.is_le(M.one(), x), t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x, gp, {==}, e, f, h0, h1, hf, gear, es, {==}, st, stay)

# ---- After its turn ----


def brought(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +r2: P.Ride, +low: U32, +e: Nat, +all: U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +awake: {Q.nap_of(r2, 0n) == 0n : Nat}, st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(P.len(r2), l), b, a0, a1, e, 0n), rid: W.Inward(o1, vf, r2, e), dry: P.Dry(r2, 0n, l)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r2, low, 0n, u, low5, n5, n6), 4n <> done, rest, sold, False{}, False{}}):
  (kept0, kept1) = kept
  (s0, s1) = st
  (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r2, low, 0n, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, 0n, f5, h6, f7}, (rest, (4n <> done, ({==},
    (((%Equal.sym(Nat, Q.nap_of(r2, 0n), 0n, awake) : U.All([0n, 0n, 60n, 60n, _, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done)
      all), (((s0, kept0), (s1, kept1)), ((rid, dry), (outs, (room, sum))))), few))))))


def one_in(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf), +x: U32, +n: Nat, +nz: {n == 0n : Nat}, +inx: P.In(x), got: Gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.one.go(G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), 1n, x, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (+a2, g1) = g0
      (+a3, g2) = g1
      (+b2, g3) = g2
      (its, st) = g3
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Some{G.Work{Q.cells(a2, m0, p0, t0, a3, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}, its) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.one.go(_, 1n, x, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      brought(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a2, m0, p0, t0, a3, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, P.R0{}, low4, 13n, all, kept, outs, room, sum, few, {==},
        (%nz : Halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(_, l), b2, a2, a3, 13n, 0n); st), {==}, Unit{})
    case Inr{g0}:
      (its, g1) = g0
      (+e2, both) = g1
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), None{}, its) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.one.go(_, 1n, x, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      brought(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, P.R1{x}, x, e2, all, kept, outs, room, sum, few, {==},
        (%nz : Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(_, l), b, a0, a1, e2, 0n); st), (inx, near), Unit{})

# The next one, right after the first got in: it still has all the time.
def one_more(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf), +q: U32, +st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+l, b, a0, a1, 13n, 0n)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.move1(1n, M.lead(q, sf, M.one()), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))):
  one_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, all, kept, outs, room, sum, few, h0, h1, gear, M.lead(q, sf, M.one()), 0n, {==}, P.in_lead(q, sf), gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, 0n, M.lead(q, sf, M.one()), gp, 13n, 0n, h0, h1, {==}, gear, 13n, st, w => (st, W.anywhere(sf, o1, gp, vf, M.lead(q, sf, M.one()), gear))))

def two_in(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf), +x: U32, +q: U32, +n: Nat, +nz: {n == 1n : Nat}, +inx: P.In(x), got: Gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.two.go(G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), 1n, x, 1n, q, sf, M.one(), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (+a2, g1) = g0
      (+a3, g2) = g1
      (+b2, g3) = g2
      (its, st) = g3
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Some{G.Work{Q.cells(a2, m0, p0, t0, a3, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}, its) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.two.go(_, 1n, x, 1n, q, sf, M.one(), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      one_more(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a2, m0, p0, t0, a3, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, all, kept, outs, room, sum, few, h0, h1, gear, q, (%nz : Halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(_, l), b2, a2, a3, 13n, 0n); st))
    case Inr{g0}:
      (its, g1) = g0
      (+e2, both) = g1
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), None{}, its) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.two.go(_, 1n, x, 1n, q, sf, M.one(), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      brought(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, P.R2{x, M.follow(q, x, sf, M.one())}, M.lower(x, M.follow(q, x, sf, M.one())), e2, all, kept, outs, room, sum, few, {==},
        (%nz : Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(_, l), b, a0, a1, e2, 0n); st), ((inx, near), P.in_follow(q, x, sf)), Unit{})

def two_more(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf), +q: U32, +x3: U32, +st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, 2n+l, b, a0, a1, 13n, 0n)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.move2(1n, M.lead(q, sf, M.one()), 1n, x3, sf, M.one(), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))):
  two_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, all, kept, outs, room, sum, few, h0, h1, gear, M.lead(q, sf, M.one()), x3, 1n, {==}, P.in_lead(q, sf), gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, 1n, M.lead(q, sf, M.one()), gp, 13n, 0n, h0, h1, {==}, gear, 13n, st, w => (st, W.anywhere(sf, o1, gp, vf, M.lead(q, sf, M.one()), gear))))

def three_in(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf), +x: U32, +q: U32, +x3: U32, +n: Nat, +nz: {n == 2n : Nat}, +inx: P.In(x), got: Gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, x)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.three.go(G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), 1n, x, 1n, q, 1n, x3, sf, M.one(), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (+a2, g1) = g0
      (+a3, g2) = g1
      (+b2, g3) = g2
      (its, st) = g3
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Some{G.Work{Q.cells(a2, m0, p0, t0, a3, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}, its) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.three.go(_, 1n, x, 1n, q, 1n, x3, sf, M.one(), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      two_more(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a2, m0, p0, t0, a3, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, all, kept, outs, room, sum, few, h0, h1, gear, q, x3, (%nz : Halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(_, l), b2, a2, a3, 13n, 0n); st))
    case Inr{g0}:
      (its, g1) = g0
      (+e2, both) = g1
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), None{}, its) : W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.settle(4n, G.three.go(_, 1n, x, 1n, q, 1n, x3, sf, M.one(), Q.parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})))
      +q2 = {M.follow(q, x, sf, M.one()) : U32}
      brought(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, P.R3{x, q2, M.follow(x3, q2, sf, M.one())}, M.lower(M.lower(x, q2), M.follow(x3, q2, sf, M.one())), e2, all, kept, outs, room, sum, few, {==},
        (%nz : Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(_, l), b, a0, a1, e2, 0n); st), ((inx, near), (P.in_follow(q, x, sf), P.in_follow(x3, q2, sf))), Unit{})

# ---- Its turn ----

# A step on.
def slides(e: Nat, +k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, +m: Nat, +b: Bool, +a0: Nat, +a1: Nat, +some: T.Le(1n, A.pred(e)), st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, m, b, a0, a1, e, 1n)) -> Halves(k, g, wait0, d0, f0, wait1, d1, f1, m, b, a0, a1, A.pred(e), 0n):
  match e:
    case 0n:
      Empty.absurd(Halves(k, g, wait0, d0, f0, wait1, d1, f1, m, b, a0, a1, A.pred(0n), 0n), M.clash(some))
    case 1n++i:
      (s0, s1) = st
      (H.slide(k, g, X.behind(Bool.not(b)), X.who(m, Bool.not(b)), X.half(m, Bool.not(b)), a0, wait0, d0, i, f0, some, s0),
        H.slide(k, g, X.behind(b), X.who(m, b), X.half(m, b), a1, wait1, d1, i, f1, some, s1))

def dries(+k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, l: Nat, b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +nil: {l == 0n : Nat}, st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, l, b, a0, a1, e, 1n)) -> Halves(k, g, wait0, d0, f0, wait1, d1, f1, l, b, a0, a1, e, 0n):
  match l b:
    case 0n True{}:
      (s0, s1) = st
      (H.dry(k, g, 1n, 0n, a0, wait0, d0, e, f0, 1n, s0), H.dry(k, g, 0n, 1n, a1, wait1, d1, e, f1, 1n, s1))
    case 0n False{}:
      (s0, s1) = st
      (H.dry(k, g, 0n, 1n, a0, wait0, d0, e, f0, 1n, s0), H.dry(k, g, 1n, 0n, a1, wait1, d1, e, f1, 1n, s1))
    case 1n+l2 b:
      Empty.absurd(Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+l2, b, a0, a1, e, 0n), A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_eq(w, 0n)), 1n+l2, 0n, nil)))

def lead_in(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +all: U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf), +x: U32, +e: Nat, +n: Nat, +inx: P.In(x), +near: D.Near(o1, x, Nat.mul(e, vf)), +st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, e, 1n)) -> Gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, M.lead(x, sf, M.one())):
  +sp = {W.fast_speed(sf, o1, gp, vf, gear) : D.Speed(o1, gp, sf, vf, 5n)}
  +near2 = {D.fall_near(o1, gp, x, sf, vf, 5n, e, sp, inx, near) : D.Near(o1, M.lead(x, sf, M.one()), Nat.mul(A.pred(e), vf))}
  gone(t, ob, tk, s, sf, o1, vf, l, k, g, wait0, d0, f0, wait1, d1, f1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, n, M.lead(x, sf, M.one()), gp, e, 1n, h0, h1, {==}, gear, A.pred(e), st,
    w => (slides(e, k, g, wait0, d0, f0, wait1, d1, f1, 1n+Nat.add(n, l), b, a0, a1, D.still_to_go(A.pred(e), o1, M.lead(x, sf, M.one()), vf, D.speed_one(o1, gp, sf, vf, 5n, sp), near2, w), st), near2))

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def nod4(c: Bool, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +e: Nat, +all: U.All([0n, 0n, 60n, 60n, n4, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], 4n <> rest, done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, l, b, a0, a1, e, 0n), +e13: {e == 13n : Nat}) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 4n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R0{}, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (kept0, kept1) = kept
      (s0, s1) = st
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, P.R0{}, low4, new, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, 0n, f5, h6, f7}, (M.swap(rest), (done, ({==},
        ((T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, new, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], M.swap(rest), done), U.slept(4n, [0n, 0n, 60n, 60n, n4, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, new, P.ones_yes(new, True{}, ec), all)),
          (((s0, kept0), (s1, kept1)), ((e13, Unit{}), (outs, (room, sum))))), P.swap_few(rest, Nat.add(f0, f1), mm, few)))))))
    case False{}:
      (kept0, kept1) = kept
      (s0, s1) = st
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, P.R0{}, low4, new, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, 0n, f5, h6, f7}, (rest, (4n <> done, ({==},
        ((T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, new, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, n4, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, new, P.ones_yes(new, False{}, ec), all)),
          (((s0, kept0), (s1, kept1)), ((e13, Unit{}), (outs, (room, sum))))), few))))))


def in_at(r: P.Ride, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +e: Nat, +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], 4n <> rest, done), +kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), +room: E.Room(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf),
  +st: Halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(P.len(r), l), b, a0, a1, e, 1n), rid: W.Inward(o1, vf, r, e), dry: P.Dry(r, 1n, l)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.belt(1n, r, low4, n4)}, Some{G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}}, Q.parts(t, ob, s, sf), tk, 4n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  match r:
    case P.R0{}:
      nod4(Nat.is_eq(dozed(n4), 60n), dozed(n4), {==}, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, e, all, kept, outs, room, sum, few, dries(k, g, wait0, d0, f0, wait1, d1, f1, l, b, a0, a1, e, dry, st), rid)
    case P.R1{+x}:
      (inx, near) = rid
      one_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x}, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, 0n, {==}, all)), kept, outs, room, sum, few, h0, h1, gear, M.lead(x, sf, M.one()), 0n, {==}, P.in_lead(x, sf),
        lead_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x}, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, 0n, {==}, all)), kept, outs, room, sum, few, h0, h1, gear, x, e, 0n, inx, near, st))
    case P.R2{+x, +q}:
      ((inx, near), inq) = rid
      two_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x, q}, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, 0n, {==}, all)), kept, outs, room, sum, few, h0, h1, gear, M.lead(x, sf, M.one()), q, 1n, {==}, P.in_lead(x, sf),
        lead_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x, q}, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, 0n, {==}, all)), kept, outs, room, sum, few, h0, h1, gear, x, e, 1n, inx, near, st))
    case P.R3{+x, +q, +x3}:
      ((inx, near), inq) = rid
      three_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x, q, x3}, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, 0n, {==}, all)), kept, outs, room, sum, few, h0, h1, gear, M.lead(x, sf, M.one()), q, x3, 2n, {==}, P.in_lead(x, sf),
        lead_in(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x, q, x3}, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, T.second({1n == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 1n, f5, h6, f7], rest, done, 0n, {==}, all)), kept, outs, room, sum, few, h0, h1, gear, x, e, 2n, inx, near, st))

def in_turn(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), +gear: W.Fast(sf, o1, gp, vf), h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 4n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 4n <> rest)) -> W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.belt(1n, r, low4, n4)}, Some{G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}}, Q.parts(t, ob, s, sf), tk, 4n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  (all_, (((s0, kept0), (s1, kept1)), ((rid, dry), (outs, (room, sum))))) = h
  +all = {all_ : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], 4n <> rest, done)}
  +one = {T.first({f4 == 1n : Nat}, U.All([0n, 0n, 60n, 60n, 0n, Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, 0n, f5, h6, f7], rest, 4n <> done), U.had(4n, [0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], rest, done, 0n, {==}, all)) : {f4 == 1n : Nat}}
  in_at(r, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, c5, z, tag, f0, f1, f5, h6, f7, rest, done, mm, e, (%one : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, _, f5, h6, f7], 4n <> rest, done); all), (kept0, kept1), outs, room, sum, few, h0, h1, gear,
    (%one : Halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(P.len(r), l), b, a0, a1, e, _); (s0, s1)), rid, (%one : P.Dry(r, _, l); dry))
