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
import ./PressAway.bend as Ou
import ./PressBring.bend as Bi
import ./PressOven.bend as Ov

# The update loop of a tick for the print of PressPair: the blocks' turns, in any order.
# Written by explore/graphite/proof/pre.py from loop2.src.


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

def few_two(+fs: +List<Nat>, h: U.Once(fs)) -> T.Le(U.at(fs, 2n), 1n):
  match fs:
    case Nil{}:
      {==}
    case Con{f, q}:
      (a, b) = h
      few1(q, b)

def few3(+fs: +List<Nat>, h: U.Once(fs)) -> T.Le(U.at(fs, 3n), 1n):
  match fs:
    case Nil{}:
      {==}
    case Con{f, q}:
      (a, b) = h
      few_two(q, b)

def left_turn(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 0n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 0n <> rest)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a0, m0, p0, t0)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.west(oa)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  (all_, more) = h
  +all = {all_ : U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], 0n <> rest, done)}
  Ov.taken0(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f1, f3, f4, h5, f6, f0, fj, gear,
    few3([f0, f1, 0n, f3, f4, h5, f6], U.once([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], 0n <> rest, done, Unit{}, all)), U.had(0n, [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], rest, done, 0n, {==}, all), more, few)

def right_turn(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 1n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 1n <> rest)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a1, m1, p1, t1)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  (all_, more) = h
  +all = {all_ : U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], 1n <> rest, done)}
  Ov.taken1(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, rest, done, mm, left1, wait1, d1, c1, left0, wait0, d0, c0, e, eo, z, tag, f0, f3, f4, h5, f6, f1, fj, gear,
    few3([f0, f1, 0n, f3, f4, h5, f6], U.once([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], 1n <> rest, done, Unit{}, all)), U.had(1n, [0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], rest, done, 0n, {==}, all), more, few)

def coal_turn(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 4n <> rest, done), +few: W.Few(1n+mm, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, 4n <> rest)) ->
    W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.belt(1n, r, low4, n4)}, Some{G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 4n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})):
  (all_, more) = h
  +all = {all_ : U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], 4n <> rest, done)}
  +once = {U.once([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], 4n <> rest, done, Unit{}, all) : U.Once([f0, f1, 0n, f3, f4, h5, f6])}
  Bi.in_turn(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, few0([f0, f1, 0n, f3, f4, h5, f6], once), few1([f0, f1, 0n, f3, f4, h5, f6], once), fast, (all, more), few)

def whose(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, todo, done)) -> U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], todo, done):
  (all, more) = h
  all

# The sorter sleeps, and there are no more blocks.
def no_sorter(+naps: +List<Nat>, +rest: +List<Nat>, +done: +List<Nat>, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, h: U.All(naps, [f0, f1, 0n, f3, f4, h5, f6], 2n <> rest, done)) -> Empty:
  A.zero_succ(0n, T.first({0n == 1n : Nat}, U.All(U.set(naps, 2n, 0n), [f0, f1, 0n, f3, f4, h5, f6], rest, 2n <> done), U.had(2n, naps, [f0, f1, 0n, f3, f4, h5, f6], rest, done, 0n, {==}, h)))

def no_more(+naps: +List<Nat>, +fs: +List<Nat>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +seven: {M.len(naps) == 7n : Nat}, h: U.All(naps, fs, Con{7n+i, rest}, done)) -> Empty:
  (seats, ((this_, more), was)) = h
  M.clash((%seven : T.Le(8n+i, _); this_))

# ---- All of them ----

# Every block had its turn.
def Ended(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +w: G.Work) -> Type:
  &x:W.St -> &y:W.Gh -> &done:+List<Nat> -> {w == W.work(x, Nil{}, done) : G.Work} & W.Good(t, o1, v, vf, k, j, g, l, base, was, x, y, Nil{}, done)


def turn_on(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +mm: Nat, +w: G.Work, fine: W.Fine(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, w), then: @+x:W.St -> @+y:W.Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+h:W.Good(t, o1, v, vf, k, j, g, l, base, was, x, y, todo, done) -> @+few:W.Few(mm, y, todo) -> Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, G.run(mm, Q.parts(t, oa, ob, s, sf, f5, al), tk, W.work(x, todo, done)))) -> Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, G.run(mm, Q.parts(t, oa, ob, s, sf, f5, al), tk, w)):
  (+x, more1) = fine
  (+y, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, both) = more4
  (good_, few_) = both
  +good = {good_ : W.Good(t, o1, v, vf, k, j, g, l, base, was, x, y, todo, done)}
  +few = {few_ : W.Few(mm, y, todo)}
  %Equal.sym(G.Work, w, W.work(x, todo, done), its) : Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, G.run(mm, Q.parts(t, oa, ob, s, sf, f5, al), tk, _))
  then(x, y, todo, done, good, few)

def loop(fuel: Nat, todo: +List<Nat>, x: W.St, y: W.Gh, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +done: +List<Nat>, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +h: W.Good(t, o1, v, vf, k, j, g, l, base, was, x, y, todo, done), +few: W.Few(fuel, y, todo)) ->
    Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, G.run(fuel, Q.parts(t, oa, ob, s, sf, f5, al), tk, W.work(x, todo, done))):
  match fuel todo x y:
    case 0n Nil{} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, (done, ({==}, h))))
    case 0n Con{+i, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      Empty.absurd(Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, G.run(0n, Q.parts(t, oa, ob, s, sf, f5, al), tk, W.work(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, Con{i, rest}, done))), M.clash(few))
    case 1n++mm Nil{} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, (done, ({==}, h))))
    case 1n++mm Con{0n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      turn_on(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a0, m0, p0, t0)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.west(oa)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), left_turn(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, fj, gear, fast, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{1n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      turn_on(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.oven(a1, m1, p1, t1)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), Q.east(ob)}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 1n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), right_turn(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, fj, gear, fast, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{2n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      Empty.absurd(Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, G.run(1n+mm, Q.parts(t, oa, ob, s, sf, f5, al), tk, W.work(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, Con{2n, rest}, done))), no_sorter([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], rest, done, f0, f1, f3, f4, h5, f6, whose(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, 2n <> rest, done, h)))
    case 1n++mm Con{3n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      turn_on(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.belt(0n, u, low3, n3)}, Some{G.Track{s, False{}, Game.South{}, Some{6n}, False{}}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 3n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), Ou.out_turn(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, gear, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{4n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      turn_on(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{Q.belt(1n, r, low4, n4)}, Some{G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 4n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), coal_turn(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, fj, gear, fast, j4, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{5n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      turn_on(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{G.Belt{G.Empty{}, M.one(), n5}}, Some{G.Track{s, False{}, Game.South{}, f5, al}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 5n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), Ou.idle_turn(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{6n, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      turn_on(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, mm, G.visit(Some{G.Still{}}, Some{G.Sink{0n}}, Q.parts(t, oa, ob, s, sf, f5, al), tk, 6n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}), Ou.sink_turn(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, rest, done, mm, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(mm, todo2, x2, y2, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, done2, fj, gear, fast, j4, h2, few2)))
    case 1n++mm Con{7n++i, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      Empty.absurd(Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, G.run(1n+mm, Q.parts(t, oa, ob, s, sf, f5, al), tk, W.work(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, Con{7n+i, rest}, done))), no_more([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], i, rest, done, {==}, whose(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, Con{7n+i, rest}, done, h)))
