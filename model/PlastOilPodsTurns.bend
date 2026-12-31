import Base
import ./Blocks.bend as B
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as C
import ./PlastOilPods.bend as P
import ./PlastOilPodsCraft.bend as Cr
import ./PlastOilPodsIn.bend as Bi
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./Timing.bend as T

# The turns of the press, of its belt and of the belt outside with pods, from the
# state as a whole.
# Written by explore/plastoil/join/join.py from explore/fluids/proof/loop.src.

# ---- The turns, from the state as a whole ----

def few_f0(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, x: V.Three(xc, hc0, hc1, hc2, todo, done, n1, n3, f0, f1)) -> T.Le(f0, 1n):
  (h0, (h1, (h2, (h6, (h8, (h4, more)))))) = x
  V.turn_most(4n, todo, done, 0n, f0, h4)

def maker_at(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), good: P.Good(xc, hc0, hc1, hc2, z, w, o1, v, k, E, h, g, l, base, was, p0, Q0.St{a, p, turn, r, low, n1, n3}, Q0.Gh{left, d, row, f0, f1, n}, 4n <> rest, done), +few: Q0.Few(1n+m, Q0.Gh{left, d, row, f0, f1, n}, 4n <> rest)) ->
    P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{G.Craft{K.maker(z), [0n, 0n, a, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 4n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})):
  (three_, (st, ((((ow, wound), did)), (rid, cool)))) = good
  +three = {three_ : V.Three(xc, hc0, hc1, hc2, 4n <> rest, done, Q0.nap1(r, n1), n3, f0, f1)}
  +both = {V.three_had0(xc, hc0, hc1, hc2, rest, done, Q0.nap1(r, n1), n3, f0, f1, three) : M.Both({f0 == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1))}
  +one = {T.first({f0 == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), both) : {f0 == 1n : Nat}}
  Cr.maker_turn(w, a, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, gear, sz,
    T.second({f0 == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), both),
    (%one : S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, _, f1, 0n); st), ow, wound, (%one : P.Did(_, z, p0, p, was, n); did), rid,
    (%one : T.Le(Nat.add(M.len(rest), _), m); few), cool)

def belt_at(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), good: P.Good(xc, hc0, hc1, hc2, z, w, o1, v, k, E, h, g, l, base, was, p0, Q0.St{a, p, turn, r, low, n1, n3}, Q0.Gh{left, d, row, f0, f1, n}, 5n <> rest, done), +few: Q0.Few(1n+m, Q0.Gh{left, d, row, f0, f1, n}, 5n <> rest)) ->
    P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(r, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})):
  (three_, (st, (made, (rid, cool)))) = good
  +three = {three_ : V.Three(xc, hc0, hc1, hc2, 5n <> rest, done, Q0.nap1(r, n1), n3, f0, f1)}
  +one = {T.first({f1 == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 5n <> done, 0n, n3, f0, 0n), V.three_had1(xc, hc0, hc1, hc2, rest, done, Q0.nap1(r, n1), n3, f0, f1, 0n, {==}, three)) : {f1 == 1n : Nat}}
  Bi.belt_turn(r, row, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, low, rest, done, m, gear, sz,
    (%one : V.Three(xc, hc0, hc1, hc2, 5n <> rest, done, Q0.nap1(r, n1), n3, f0, _); three),
    (%one : S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, _, 0n); st), made, cool, few_f0(xc, hc0, hc1, hc2, 5n <> rest, done, Q0.nap1(r, n1), n3, f0, f1, three), few, rid)

# The belt outside stays empty.
def far_nod(c: Bool, +new: Nat, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, good: P.Good(xc, hc0, hc1, hc2, z, w, o1, v, k, E, h, g, l, base, was, p0, Q0.St{a, p, turn, r, low, n1, n3}, Q0.Gh{left, d, row, f0, f1, n}, 7n <> rest, done), +few: T.Le(Nat.add(M.len(rest), f0), m)) ->
    P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 7n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})):
  match c:
    case True{}:
      (three, others) = good
      (Q0.St{a, p, turn, r, low, n1, new}, (Q0.Gh{left, d, row, f0, f1, n}, (M.swap(rest), (done, ({==}, ((V.three_slept3(xc, hc0, hc1, hc2, rest, done, Q0.nap1(r, n1), n3, f0, f1, new, Bi.ones_yes(new, True{}, ec), three), others), Q0.swap_few(rest, f0, m, few)))))))
    case False{}:
      (three, others) = good
      (Q0.St{a, p, turn, r, low, n1, new}, (Q0.Gh{left, d, row, f0, f1, n}, (rest, (7n <> done, ({==}, ((V.three_had3(xc, hc0, hc1, hc2, rest, done, Q0.nap1(r, n1), n3, f0, f1, new, Bi.ones_yes(new, False{}, ec), three), others), few))))))

def far_at(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +good: P.Good(xc, hc0, hc1, hc2, z, w, o1, v, k, E, h, g, l, base, was, p0, Q0.St{a, p, turn, r, low, n1, n3}, Q0.Gh{left, d, row, f0, f1, n}, 7n <> rest, done), +few: Q0.Few(1n+m, Q0.Gh{left, d, row, f0, f1, n}, 7n <> rest)) ->
    P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{s, False{}, Game.South{}, f3, al}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 7n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})):
  far_nod(Nat.is_eq(Bi.dozed(n3), 60n), Bi.dozed(n3), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, n, rest, done, m, {==}, good, few)

