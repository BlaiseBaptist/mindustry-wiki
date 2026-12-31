import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PulvClock.bend as C
import ./PressOrder.bend as O
import ./PulvSums.bend as S
import ./PulvCraft.bend as Cr
import ./PulvIn.bend as Bi
import ./PulvOne.bend as P
import ./PulvOut.bend as Ou
import ./PulvTurns.bend as U
import ./Timing.bend as T

# The update loop of a tick for the print of PulvOne.
# Written by explore/pulver/proof/pre.py from loop.src, after PulvLoop of claude/bend2-graphite.


# ---- The turns, from the state as a whole ----

def most_out(+todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f2: Nat, h: U.Turn(4n, todo, done, nap, f2)) -> T.Le(f2, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  U.most(4n, todo, done, nap, a)

def most_five(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: U.Five(todo, done, n1, n2, n3, f0, f1, f2)) -> T.Le(f2, 1n):
  (h0, (h1, (h2, more))) = h
  most_out(todo, done, n2, f2, h2)

def oven_at(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s2, o1, gp, v), h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 0n <> rest, done), +few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 0n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{G.Craft{P.oven(), [0n, a], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), P.sides()}}, P.parts(t, s, s2), tk, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five_, ((st, (work_, wound)), ((pace_, chill_), (rid, lv)))) = h
  +five = {five_ : U.Five(0n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  +both = {U.five_had0(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five) : M.Both({f0 == 1n : Nat}, U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2))}
  +one = {T.first({f0 == 1n : Nat}, U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), both) : {f0 == 1n : Nat}}
  +wk = {work_ : M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was))))}
  +pc = {(%one : P.Pace(t, _, y, p0, p); pace_) : M.Both({p == p0 : U32}, {y == 0n : Nat})}
  +y0 = {T.second({p == p0 : U32}, {y == 0n : Nat}, pc) : {y == 0n : Nat}}
  Cr.oven_turn(a, t, tk, s, s2, o1, gp, v, k, u, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, f1, f2, rest, done, m, gear,
    most_five(0n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five), (%one : P.Chill(B.warm_of(tk), _, k, d); chill_),
    T.second({f0 == 1n : Nat}, U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), both),
    (%one : S.Stock(k, g, l, a, w, d, P.len(r), e, _, f1); st),
    (%y0 : S.Done(k, base, Nat.add(_, had), d); T.first(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was))), wk)),
    (%y0 : S.Tally(t, Nat.add(_, had), left, Nat.add(P.out(u), Nat.add(sold, was))); T.second(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was))), wk)),
    wound, T.first({p == p0 : U32}, {y == 0n : Nat}, pc), rid, (%one : P.Leaving(o1, v, u, eo, w, _, f2); lv), (%one : T.Le(Nat.add(M.len(rest), _), m); few))

def in_turn(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 3n <> rest, done), +few: P.Few(1n+m, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, 3n <> rest)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{P.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{1n}, False{}}}, P.parts(t, s, s2), tk, 3n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five_, ((st, pw), (pace, ((rid, dry), lv)))) = h
  +five = {five_ : U.Five(3n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  +one = {T.first({f1 == 1n : Nat}, U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, 0n, {==}, five)) : {f1 == 1n : Nat}}
  Bi.in_at(r, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, e, rest, done, m, gear,
    (%one : U.Five(3n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, _, f2); five),
    (%one : S.Stock(k, g, l, a, w, d, P.len(r), e, f0, _); st), (pw, pace), rid, (%one : P.Dry(r, _, l); dry), lv, few)

# ---- All of them ----

# Every block had its turn.
def Ended(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +wo: G.Work) -> Type:
  &x:P.St -> &z:P.Gh -> &done:+List<Nat> -> {wo == P.work(x, Nil{}, done) : G.Work} & P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, x, z, Nil{}, done)


def turn_on(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +m: Nat, +wo: G.Work, fine: P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, wo), then: @+x:P.St -> @+z:P.Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+h:P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, x, z, todo, done) -> @+few:P.Few(m, z, todo) -> Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(m, P.parts(t, s, s2), tk, P.work(x, todo, done)))) -> Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(m, P.parts(t, s, s2), tk, wo)):
  (+x, more1) = fine
  (+z, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, both) = more4
  (good_, few_) = both
  +good = {good_ : P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, x, z, todo, done)}
  +few = {few_ : P.Few(m, z, todo)}
  %Equal.sym(G.Work, wo, P.work(x, todo, done), its) : Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(m, P.parts(t, s, s2), tk, _))
  then(x, z, todo, done, good, few)

def small_todo(+x: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, five: U.Five(Con{7n+x, rest}, done, n1, n2, n3, f0, f1, f2)) -> Empty:
  (h0, (h1, (h2, (h3, (h4, ((low, r0), l2)))))) = five
  U.not_small(x, low)

# The sorter and the node have no turns.
def not_one(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, five: U.Five(Con{1n, rest}, done, n1, n2, n3, f0, f1, f2)) -> Empty:
  (h0, (h1, (h2, (h3, (h4, ((low, r0), l2)))))) = five
  A.false_true(low)

def not_two(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, five: U.Five(Con{2n, rest}, done, n1, n2, n3, f0, f1, f2)) -> Empty:
  (h0, (h1, (h2, (h3, (h4, ((low, r0), l2)))))) = five
  A.false_true(low)

def loop(fuel: Nat, todo: +List<Nat>, x: P.St, z: P.Gh, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +done: +List<Nat>, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), +h: P.Good(t, tk, o1, v, k, g, l, base, was, p0, had, x, z, todo, done), +few: P.Few(fuel, z, todo)) ->
    Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(fuel, P.parts(t, s, s2), tk, P.work(x, todo, done))):
  match fuel todo x z:
    case 0n Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, f2}, (done, ({==}, h))))
    case 0n Con{+i, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      Empty.absurd(Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(0n, P.parts(t, s, s2), tk, P.work(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Con{i, rest}, done))), M.clash(few))
    case 1n++m Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, f2}, (done, ({==}, h))))
    case 1n++m Con{0n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      turn_on(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{G.Craft{P.oven(), [0n, a], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), P.sides()}}, P.parts(t, s, s2), tk, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), oven_at(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, gear2, h, few), (+x2 => +z2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, z2, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, done2, gear, gear2, h2, few2)))
    case 1n++m Con{3n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      turn_on(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{P.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{1n}, False{}}}, P.parts(t, s, s2), tk, 3n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), in_turn(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, gear, h, few), (+x2 => +z2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, z2, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, done2, gear, gear2, h2, few2)))
    case 1n++m Con{4n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      turn_on(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{P.belt2(u, low2, n2)}, Some{G.Track{s2, False{}, Game.South{}, Some{6n}, False{}}}, P.parts(t, s, s2), tk, 4n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Ou.out_turn(u, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, gear2, h, few), (+x2 => +z2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, z2, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, done2, gear, gear2, h2, few2)))
    case 1n++m Con{5n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      turn_on(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{s2, False{}, Game.South{}, Some{3n}, True{}}}, P.parts(t, s, s2), tk, 5n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Ou.far_turn(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, h, few), (+x2 => +z2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, z2, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, done2, gear, gear2, h2, few2)))
    case 1n++m Con{6n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      turn_on(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{G.Still{}}, Some{G.Sink{0n}}, P.parts(t, s, s2), tk, 6n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Ou.sink_turn(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, rest, done, m, h, few), (+x2 => +z2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, z2, t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, done2, gear, gear2, h2, few2)))
    case 1n++m Con{1n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      Empty.absurd(Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(1n+m, P.parts(t, s, s2), tk, P.work(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Con{1n, rest}, done))), not_one(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2,
        T.first(U.Five(Con{1n, rest}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), M.Both(P.Made(t, k, g, l, base, had, a, p, left, w, d, P.len(r), e, y, f0, f1, Nat.add(P.out(u), Nat.add(sold, was))), M.Both(M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d)), M.Both(M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), P.Leaving(o1, v, u, eo, w, f0, f2)))), h)))
    case 1n++m Con{2n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      Empty.absurd(Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(1n+m, P.parts(t, s, s2), tk, P.work(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Con{2n, rest}, done))), not_two(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2,
        T.first(U.Five(Con{2n, rest}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), M.Both(P.Made(t, k, g, l, base, had, a, p, left, w, d, P.len(r), e, y, f0, f1, Nat.add(P.out(u), Nat.add(sold, was))), M.Both(M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d)), M.Both(M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), P.Leaving(o1, v, u, eo, w, f0, f2)))), h)))
    case 1n++m Con{7n+i, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      Empty.absurd(Ended(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, G.run(1n+m, P.parts(t, s, s2), tk, P.work(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Con{7n+i, rest}, done))), small_todo(i, rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2,
        T.first(U.Five(Con{7n+i, rest}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), M.Both(P.Made(t, k, g, l, base, had, a, p, left, w, d, P.len(r), e, y, f0, f1, Nat.add(P.out(u), Nat.add(sold, was))), M.Both(M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d)), M.Both(M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), P.Leaving(o1, v, u, eo, w, f0, f2)))), h)))
