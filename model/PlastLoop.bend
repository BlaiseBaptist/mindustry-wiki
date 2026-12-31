import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastCraft.bend as Cr
import ./PlastIn.bend as Bi
import ./PlastOne.bend as P
import ./PlastOut.bend as Ou
import ./PlastTurns.bend as U
import ./Timing.bend as T

# The update loop of a tick for the print of PlastOne.
# Written by explore/plast/proof/pre.py from loop.src.



# ---- The turns, from the state as a whole ----

def most_out(+todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +f2: Nat, h: U.Turn(2n, todo, done, nap, f2)) -> T.Le(f2, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  U.most(2n, todo, done, nap, a)

def most_five(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: U.Five(todo, done, n1, n2, n3, f0, f1, f2)) -> T.Le(f2, 1n):
  (h0, (h1, (h2, more))) = h
  most_out(todo, done, n2, f2, h2)

def press_at(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 0n <> rest, done), +few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 0n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Craft{P.press(), [a, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), P.sides(o)}}, P.parts(t, o, s, f3, al), tk, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five_, ((st, (paid, wound)), (rid, lv))) = h
  +five = {five_ : U.Five(0n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  +both = {U.five_had0(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five) : M.Both({f0 == 1n : Nat}, U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2))}
  +one = {T.first({f0 == 1n : Nat}, U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), both) : {f0 == 1n : Nat}}
  Cr.press_turn(a, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear,
    most_five(0n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five),
    T.second({f0 == 1n : Nat}, U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), both),
    (%one : S.Stock(k, g, l, a, left, d, P.len(r), e, _, f1); st), (%one : S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, _); paid), wound, rid, (%one : P.Leaving(o1, v, u, eo, wait, _, f2); lv),
    (%one : T.Le(Nat.add(M.len(rest), _), m); few))

def in_turn(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 1n <> rest, done), +few: P.Few(1n+m, P.Gh{left, wait, d, e, eo, f0, f1, f2}, 1n <> rest)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{P.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.North{}, Some{0n}, False{}}}, P.parts(t, o, s, f3, al), tk, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  (five_, ((st, pw), ((rid, dry), lv))) = h
  +five = {five_ : U.Five(1n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  +one = {T.first({f1 == 1n : Nat}, U.Five(rest, 1n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, 0n, {==}, five)) : {f1 == 1n : Nat}}
  Bi.in_at(r, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, e, rest, done, m, gear,
    (%one : U.Five(1n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, _, f2); five),
    (%one : S.Stock(k, g, l, a, left, d, P.len(r), e, f0, _); st), pw, rid, (%one : P.Dry(r, _, l); dry), lv, few)

# ---- All of them ----

# Every block had its turn.
def Ended(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +w: G.Work) -> Type:
  &x:P.St -> &y:P.Gh -> &done:+List<Nat> -> {w == P.work(x, Nil{}, done) : G.Work} & P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, x, y, Nil{}, done)


def turn_on(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +m: Nat, +w: G.Work, fine: P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, w), then: @+x:P.St -> @+y:P.Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+h:P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, x, y, todo, done) -> @+few:P.Few(m, y, todo) -> Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, G.run(m, P.parts(t, o, s, f3, al), tk, P.work(x, todo, done)))) -> Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, G.run(m, P.parts(t, o, s, f3, al), tk, w)):
  (+x, more1) = fine
  (+y, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, both) = more4
  (good_, few_) = both
  +good = {good_ : P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, x, y, todo, done)}
  +few = {few_ : P.Few(m, y, todo)}
  %Equal.sym(G.Work, w, P.work(x, todo, done), its) : Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, G.run(m, P.parts(t, o, s, f3, al), tk, _))
  then(x, y, todo, done, good, few)

def small_todo(+x: Nat, +rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, five: U.Five(Con{6n+x, rest}, done, n1, n2, n3, f0, f1, f2)) -> Empty:
  (h0, (h1, (h2, (h3, (h4, ((low, r0), l2)))))) = five
  U.not_small(x, low)

def no_three(+rest: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, five: U.Five(Con{3n, rest}, done, n1, n2, n3, f0, f1, f2)) -> Empty:
  (h0, (h1, (h2, (h3, (h4, ((low, r0), l2)))))) = five
  A.false_true(low)

def loop(fuel: Nat, todo: +List<Nat>, x: P.St, y: P.Gh, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +done: +List<Nat>, +gear: P.Gear(s, o1, gp, v), +h: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, x, y, todo, done), +few: P.Few(fuel, y, todo)) ->
    Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, G.run(fuel, P.parts(t, o, s, f3, al), tk, P.work(x, todo, done))):
  match fuel todo x y:
    case 0n Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, f2}, (done, ({==}, h))))
    case 0n Con{+i, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      Empty.absurd(Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, G.run(0n, P.parts(t, o, s, f3, al), tk, P.work(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Con{i, rest}, done))), M.clash(few))
    case 1n++m Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, f2}, (done, ({==}, h))))
    case 1n++m Con{0n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      turn_on(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Craft{P.press(), [a, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), P.sides(o)}}, P.parts(t, o, s, f3, al), tk, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), press_at(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, gear, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, y2, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, done2, gear, h2, few2)))
    case 1n++m Con{1n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      turn_on(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{P.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.North{}, Some{0n}, False{}}}, P.parts(t, o, s, f3, al), tk, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), in_turn(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, gear, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, y2, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, done2, gear, h2, few2)))
    case 1n++m Con{2n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      turn_on(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{P.belt2(u, low2, n2)}, Some{G.Track{s, False{}, Game.East{}, Some{5n}, False{}}}, P.parts(t, o, s, f3, al), tk, 2n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Ou.out_turn(u, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, gear, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, y2, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, done2, gear, h2, few2)))
    case 1n++m Con{4n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      turn_on(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Belt{G.Empty{}, M.one(), n3}}, Some{G.Track{s, False{}, Game.North{}, f3, al}}, P.parts(t, o, s, f3, al), tk, 4n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Ou.far_turn(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, y2, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, done2, gear, h2, few2)))
    case 1n++m Con{5n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      turn_on(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, P.parts(t, o, s, f3, al), tk, 5n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Ou.sink_turn(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, rest, done, m, h, few), (+x2 => +y2 => +todo2 => +done2 => +h2 => +few2 => loop(m, todo2, x2, y2, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, done2, gear, h2, few2)))
    case 1n++m Con{3n, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      Empty.absurd(Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, G.run(1n+m, P.parts(t, o, s, f3, al), tk, P.work(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Con{3n, rest}, done))), no_three(rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2,
        T.first(U.Five(Con{3n, rest}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), M.Both(P.Made(t, B.warm_of(tk), wb, p0, k, g, l, base, was, a, p, left, wait, d, P.len(r), e, f0, f1, Nat.add(P.out(u), Nat.add(sold, was))), M.Both(M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), P.Leaving(o1, v, u, eo, wait, f0, f2))), h)))
    case 1n++m Con{6n+i, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      Empty.absurd(Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, G.run(1n+m, P.parts(t, o, s, f3, al), tk, P.work(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Con{6n+i, rest}, done))), small_todo(i, rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2,
        T.first(U.Five(Con{6n+i, rest}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), M.Both(P.Made(t, B.warm_of(tk), wb, p0, k, g, l, base, was, a, p, left, wait, d, P.len(r), e, f0, f1, Nat.add(P.out(u), Nat.add(sold, was))), M.Both(M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), P.Leaving(o1, v, u, eo, wait, f0, f2))), h)))
