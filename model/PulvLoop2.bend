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
import ./PulvAway.bend as Ou
import ./PulvBring.bend as Bi
import ./PulvCrew.bend as Ov

# The update loop of a tick for the print of PulvPair: the blocks' turns, in any order.
# Written by explore/pulver/proof/pre.py from loop2.src, after
# PressLoop2 of claude/bend2-graphite.


def few0(+fs: +List<Nat>, h: U.Once(fs)) -> T.Le(U.at(fs, 0n), 1n):
  match fs:
    case Nil{}:
      {==}
    case Con{f, q}:
      (a, b) = h
      a

def few1(+fs: +List<Nat>, h: U.Once(fs)) -> T.Le(U.at(fs, 1n), 1n):
  match fs:
    case Nil{}:
      {==}
    case Con{f, q}:
      (a, b) = h
      few0(q, b)

def left_turn(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 0n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 0n <> rest)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a0, m0, p0, t0)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.west()}}, Q.parts(t, ob, s, sf), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  Ov.takes0(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, fj, gear, h, few)

def right_turn(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 1n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 1n <> rest)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a1, m1, p1, t1)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, ob, s, sf), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  Ov.takes1(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, rest, done, mm, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, fj, gear, h, few)

def scrap_turn(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 4n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, 4n <> rest)) ->
    W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.belt(1n, r, low4, n4)}, Some{G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}}, Q.parts(t, ob, s, sf), tk, 4n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})):
  (all_, more) = h
  +all = {all_ : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], 4n <> rest, done)}
  +once = {U.once([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], 4n <> rest, done, Unit{}, all) : U.Once([f0, f1, 0n, 0n, f4, f5, h6, f7])}
  Bi.in_turn(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, rest, done, mm, few0([f0, f1, 0n, 0n, f4, f5, h6, f7], once), few1([f0, f1, 0n, 0n, f4, f5, h6, f7], once), fast, (all, more), few)

def whose(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, todo, done)) -> U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, done):
  (all, more) = h
  all

# The sorter and the node sleep, and there are no more blocks.
def no_sorter(+naps: +List<Nat>, +rest: +List<Nat>, +done: +List<Nat>, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, h: U.All(naps, [f0, f1, 0n, 0n, f4, f5, h6, f7], 2n <> rest, done)) -> Empty:
  A.zero_succ(0n, T.first({0n == 1n : Nat}, U.All(U.set(naps, 2n, 0n), [f0, f1, 0n, 0n, f4, f5, h6, f7], rest, 2n <> done), U.had(2n, naps, [f0, f1, 0n, 0n, f4, f5, h6, f7], rest, done, 0n, {==}, h)))

def no_node(+naps: +List<Nat>, +rest: +List<Nat>, +done: +List<Nat>, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, h: U.All(naps, [f0, f1, 0n, 0n, f4, f5, h6, f7], 3n <> rest, done)) -> Empty:
  A.zero_succ(0n, T.first({0n == 1n : Nat}, U.All(U.set(naps, 3n, 0n), [f0, f1, 0n, 0n, f4, f5, h6, f7], rest, 3n <> done), U.had(3n, naps, [f0, f1, 0n, 0n, f4, f5, h6, f7], rest, done, 0n, {==}, h)))

def no_more(+naps: +List<Nat>, +fs: +List<Nat>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +eight: {M.len(naps) == 8n : Nat}, h: U.All(naps, fs, Con{8n+i, rest}, done)) -> Empty:
  (seats, ((this_, more), was)) = h
  M.clash((%eight : T.Le(9n+i, _); this_))

# ---- All of them ----

# Every block had its turn.
def Ended(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +w: G.Work) -> Type:
  &x:W.St -> &y:W.Gh -> &done:+List<Nat> -> {w == W.work(x, Nil{}, done) : G.Work} & W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, x, y, Nil{}, done)


def turn_on(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +mm: Nat, +w: G.Work, fine: W.Fine(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, w), then: @+x:W.St -> @+y:W.Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+h:W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, x, y, todo, done) -> @+few:W.Few(mm, y, todo) -> Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(mm, Q.parts(t, ob, s, sf), tk, W.work(x, todo, done)))) -> Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(mm, Q.parts(t, ob, s, sf), tk, w)):
  (+x, more1) = fine
  (+y, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, both) = more4
  (good_, few_) = both
  +good = {good_ : W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, x, y, todo, done)}
  +few = {few_ : W.Few(mm, y, todo)}
  %Equal.sym(G.Work, w, W.work(x, todo, done), its) : Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(mm, Q.parts(t, ob, s, sf), tk, _))
  then(x, y, todo, done, good, few)

def loop(fuel: Nat, todo: +List<Nat>, x: W.St, y: W.Gh, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +done: +List<Nat>, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +h: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, x, y, todo, done), +few: W.Few(fuel, y, todo)) ->
    Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(fuel, Q.parts(t, ob, s, sf), tk, W.work(x, todo, done))):
  match fuel todo x y:
    case 0n Nil{} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, (done, ({==}, h))))
    case 0n Con{+i, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      Empty.absurd(Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(0n, Q.parts(t, ob, s, sf), tk, W.work(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, Con{i, rest}, done))), M.clash(few))
    case 1n++mm Nil{} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, (done, ({==}, h))))
    case 1n++mm Con{0n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      turn_on(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a0, m0, p0, t0)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.west()}}, Q.parts(t, ob, s, sf), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), left_turn(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, rest, done, mm, fj, gear, fast, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{1n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      turn_on(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.crusher(a1, m1, p1, t1)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, ob, s, sf), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), right_turn(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, rest, done, mm, fj, gear, fast, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{2n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      Empty.absurd(Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(1n+mm, Q.parts(t, ob, s, sf), tk, W.work(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, Con{2n, rest}, done))), no_sorter([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], rest, done, f0, f1, f4, f5, h6, f7, whose(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, 2n <> rest, done, h)))
    case 1n++mm Con{3n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      Empty.absurd(Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(1n+mm, Q.parts(t, ob, s, sf), tk, W.work(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, Con{3n, rest}, done))), no_node([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], rest, done, f0, f1, f4, f5, h6, f7, whose(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, 3n <> rest, done, h)))
    case 1n++mm Con{4n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      turn_on(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.belt(1n, r, low4, n4)}, Some{G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}}, Q.parts(t, ob, s, sf), tk, 4n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), scrap_turn(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, rest, done, mm, fj, gear, fast, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{5n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      turn_on(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{Q.belt(0n, u, low5, n5)}, Some{G.Track{s, False{}, Game.South{}, Some{7n}, False{}}}, Q.parts(t, ob, s, sf), tk, 5n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Ou.out_turn(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, rest, done, mm, gear, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{6n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      turn_on(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{G.Belt{G.Empty{}, M.one(), n6}}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, True{}}}, Q.parts(t, ob, s, sf), tk, 6n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Ou.idle_turn(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, rest, done, mm, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{7n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      turn_on(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, mm, G.visit(Some{G.Still{}}, Some{G.Sink{0n}}, Q.parts(t, ob, s, sf), tk, 7n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}), Ou.sink_turn(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, rest, done, mm, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{8n++i, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      Empty.absurd(Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, G.run(1n+mm, Q.parts(t, ob, s, sf), tk, W.work(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, Con{8n+i, rest}, done))), no_more([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], i, rest, done, {==}, whose(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, Con{8n+i, rest}, done, h)))
