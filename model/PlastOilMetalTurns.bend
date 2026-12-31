import Base
import ./Blocks.bend as B
import ./FluidOne.bend as Q0
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOilMetal.bend as P
import ./PlastOilMetalCraft.bend as Cr
import ./PlastOilMetalIn.bend as Bi
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./PlastSums.bend as S
import ./PlastTurns.bend as U
import ./Timing.bend as T

# The turns of the compressor and of its belt, from the state as a whole.
# Written by explore/plastoil/join/join.py from explore/plast/proof/loop.src.

# ---- The turns, from the state as a whole ----

def most_out(+todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f2: Nat, h: U.Turn(2n, todo, done, nap, f2)) -> T.Le(f2, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  U.most(2n, todo, done, nap, a)

def most_five(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: V.Five(qz, cz0, cz1, todo, done, n1, n2, n3, f0, f1, f2)) -> T.Le(f2, 1n):
  (h0, (h1, (h2, more))) = h
  most_out(todo, done, n2, f2, h2)

def press_at(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 0n <> rest, done), +few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 0n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), K.sides(o)}}, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five_, ((st, (paid, wound)), (rid, lv))) = h
  +five = {five_ : V.Five(qz, cz0, cz1, 0n <> rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2)}
  +both = {V.five_had0(qz, cz0, cz1, rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, five) : M.Both({f0 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2))}
  +one = {T.first({f0 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), both) : {f0 == 1n : Nat}}
  Cr.press_turn(a, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear,
    most_five(qz, cz0, cz1, 0n <> rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, five),
    T.second({f0 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), both),
    (%one : S.Stock(k, g, l, a, left, d, P0.len(r), e, _, f1); st), (%one : S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, _); paid), wound, rid, (%one : P0.Leaving(o1, v, u, eo, wait, _, f2); lv),
    (%one : T.Le(Nat.add(M.len(rest), _), m); few))

def in_turn(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), h: P.Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 1n <> rest, done), +few: P0.Few(1n+m, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, 1n <> rest)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{P0.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{0n}, False{}}}, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 1n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five_, ((st, pw), ((rid, dry), lv))) = h
  +five = {five_ : V.Five(qz, cz0, cz1, 1n <> rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2)}
  +one = {T.first({f1 == 1n : Nat}, V.Five(qz, cz0, cz1, rest, 1n <> done, 0n, P0.nap2(u, n2), n3, f0, 0n, f2), V.five_had1(qz, cz0, cz1, rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, 0n, {==}, five)) : {f1 == 1n : Nat}}
  Bi.in_at(r, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, e, rest, done, m, gear,
    (%one : V.Five(qz, cz0, cz1, 1n <> rest, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, _, f2); five),
    (%one : S.Stock(k, g, l, a, left, d, P0.len(r), e, f0, _); st), pw, rid, (%one : P0.Dry(r, _, l); dry), lv, few)

