import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidCraft.bend as Cr
import ./FluidIn.bend as Bi
import ./FluidOne.bend as P
import ./FluidSums.bend as S
import ./FluidTurns.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./Timing.bend as T

# The turns of a tick for the print of FluidOne, one after the other.
# Written by explore/fluids/proof/pre.py from loop.src.


# ---- The turns, from the state as a whole ----

def few_f0(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, x: U.Three(todo, done, n1, n3, f0, f1)) -> T.Le(f0, 1n):
  (h0, more) = x
  U.turn_most(0n, todo, done, 0n, f0, h0)

def maker_at(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), good: P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, f0, f1, n}, 0n <> rest, done), +few: P.Few(1n+m, P.Gh{left, d, row, f0, f1, n}, 0n <> rest)) ->
    P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{G.Craft{P.maker(z), [a, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 0n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}})):
  (three_, (st, ((((ow, wound), did)), (rid, cool)))) = good
  +three = {three_ : U.Three(0n <> rest, done, P.nap1(r, n1), n3, f0, f1)}
  +both = {U.three_had0(rest, done, P.nap1(r, n1), n3, f0, f1, three) : M.Both({f0 == 1n : Nat}, U.Three(rest, 0n <> done, P.nap1(r, n1), n3, 0n, f1))}
  +one = {T.first({f0 == 1n : Nat}, U.Three(rest, 0n <> done, P.nap1(r, n1), n3, 0n, f1), both) : {f0 == 1n : Nat}}
  Cr.maker_turn(w, a, z, ws, fi, be, tt, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, gear, sz,
    T.second({f0 == 1n : Nat}, U.Three(rest, 0n <> done, P.nap1(r, n1), n3, 0n, f1), both),
    (%one : S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, _, f1, 0n); st), ow, wound, (%one : P.Did(_, z, p0, p, was, n); did), rid,
    (%one : T.Le(Nat.add(M.len(rest), _), m); few), cool)

def belt_at(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), good: P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, f0, f1, n}, 1n <> rest, done), +few: P.Few(1n+m, P.Gh{left, d, row, f0, f1, n}, 1n <> rest)) ->
    P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(r, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}})):
  (three_, (st, (made, (rid, cool)))) = good
  +three = {three_ : U.Three(1n <> rest, done, P.nap1(r, n1), n3, f0, f1)}
  +one = {T.first({f1 == 1n : Nat}, U.Three(rest, 1n <> done, 0n, n3, f0, 0n), U.three_had1(rest, done, P.nap1(r, n1), n3, f0, f1, 0n, {==}, three)) : {f1 == 1n : Nat}}
  Bi.belt_turn(r, row, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, low, rest, done, m, gear, sz,
    (%one : U.Three(1n <> rest, done, P.nap1(r, n1), n3, f0, _); three),
    (%one : S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, _, 0n); st), made, cool, few_f0(1n <> rest, done, P.nap1(r, n1), n3, f0, f1, three), few, rid)

# The belt outside stays empty.
def far_nod(c: Bool, +new: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, good: P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, f0, f1, n}, 3n <> rest, done), +few: T.Le(Nat.add(M.len(rest), f0), m)) ->
    P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 3n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}})):
  match c:
    case True{}:
      (three, others) = good
      (P.St{a, p, turn, r, low, n1, new}, (P.Gh{left, d, row, f0, f1, n}, (M.swap(rest), (done, ({==}, ((U.three_slept3(rest, done, P.nap1(r, n1), n3, f0, f1, new, Bi.ones_yes(new, True{}, ec), three), others), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (three, others) = good
      (P.St{a, p, turn, r, low, n1, new}, (P.Gh{left, d, row, f0, f1, n}, (rest, (3n <> done, ({==}, ((U.three_had3(rest, done, P.nap1(r, n1), n3, f0, f1, new, Bi.ones_yes(new, False{}, ec), three), others), few))))))

def far_at(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +good: P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, f0, f1, n}, 3n <> rest, done), +few: P.Few(1n+m, P.Gh{left, d, row, f0, f1, n}, 3n <> rest)) ->
    P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{18790482, False{}, Game.East{}, f3, al}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 3n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}})):
  far_nod(Nat.is_eq(Bi.dozed(n3), 60n), Bi.dozed(n3), z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, n, rest, done, m, {==}, good, few)

# ---- All of them ----

# Every block had its turn.
def Ended(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +j: G.Work) -> Type:
  &x:P.St -> &y:P.Gh -> &done:+List<Nat> -> {j == P.work(z, x, Nil{}, done) : G.Work} & P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, x, y, Nil{}, done)


def turn_on(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +m: Nat, +j: G.Work, fine: P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, j), then: @+x:P.St -> @+y:P.Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+good:P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, x, y, todo, done) -> @+few:P.Few(m, y, todo) -> Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, G.run(m, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, P.work(z, x, todo, done)))) -> Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, G.run(m, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, j)):
  (+x, more1) = fine
  (+y, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, both) = more4
  (good_, few_) = both
  +good = {good_ : P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, x, y, todo, done)}
  +few = {few_ : P.Few(m, y, todo)}
  %Equal.sym(G.Work, j, P.work(z, x, todo, done), its) : Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, G.run(m, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, _))
  then(x, y, todo, done, good, few)

def listed(+x: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n3: Nat, +rest: +List<Nat>, y: P.Gh, +r: P.Ride, +a: Nat, +p: U32, +turn: Nat, +low: U32, +z: C.Brew, +w: Bool, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32,
  good: P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, P.St{a, p, turn, r, low, n1, n3}, y, x <> rest, done)) -> M.Yes(U.small(x)):
  match y:
    case P.Gh{+left, +d, +row, +f0, +f1, +n}:
      (three, others) = good
      U.not_listed(x, rest, done, P.nap1(r, n1), n3, f0, f1, three)

def loop(fuel: Nat, todo: +List<Nat>, x: P.St, y: P.Gh, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +done: +List<Nat>, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +good: P.Good(z, w, o1, v, k, E, h, g, l, base, was, p0, x, y, todo, done), +few: P.Few(fuel, y, todo)) ->
    Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, G.run(fuel, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, P.work(z, x, todo, done))):
  match fuel todo x y:
    case 0n Nil{} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      (P.St{a, p, turn, r, low, n1, n3}, (P.Gh{left, d, row, f0, f1, n}, (done, ({==}, good))))
    case 0n Con{+i, +rest} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      Empty.absurd(Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, G.run(0n, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, P.work(z, P.St{a, p, turn, r, low, n1, n3}, Con{i, rest}, done))), M.clash(few))
    case 1n++m Nil{} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      (P.St{a, p, turn, r, low, n1, n3}, (P.Gh{left, d, row, f0, f1, n}, (done, ({==}, good))))
    case 1n++m Con{0n, +rest} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      turn_on(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{G.Craft{P.maker(z), [a, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 0n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}}), maker_at(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, n, rest, done, m, gear, sz, good, few), (+x2 => +y2 => +todo2 => +done2 => +good2 => +few2 => loop(m, todo2, x2, y2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, done2, gear, sz, good2, few2)))
    case 1n++m Con{1n, +rest} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      turn_on(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(r, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}}), belt_at(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, n, rest, done, m, gear, sz, good, few), (+x2 => +y2 => +todo2 => +done2 => +good2 => +few2 => loop(m, todo2, x2, y2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, done2, gear, sz, good2, few2)))
    case 1n++m Con{2n, +rest} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      Empty.absurd(Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, G.run(1n+m, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, P.work(z, P.St{a, p, turn, r, low, n1, n3}, Con{2n, rest}, done))), A.false_true(listed(2n, Con{2n, rest}, done, n1, n3, rest, P.Gh{left, d, row, f0, f1, n}, r, a, p, turn, low, z, w, o1, v, k, E, h, g, l, base, was, p0, good)))
    case 1n++m Con{3n, +rest} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      turn_on(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{18790482, False{}, Game.East{}, f3, al}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 3n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}}), far_at(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, n, rest, done, m, good, few), (+x2 => +y2 => +todo2 => +done2 => +good2 => +few2 => loop(m, todo2, x2, y2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, done2, gear, sz, good2, few2)))
    case 1n++m Con{4n++i, +rest} P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      Empty.absurd(Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, G.run(1n+m, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, P.work(z, P.St{a, p, turn, r, low, n1, n3}, Con{4n+i, rest}, done))), U.not_small(i, listed(4n+i, Con{4n+i, rest}, done, n1, n3, rest, P.Gh{left, d, row, f0, f1, n}, r, a, p, turn, low, z, w, o1, v, k, E, h, g, l, base, was, p0, good)))
