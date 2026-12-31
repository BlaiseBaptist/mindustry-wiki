import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorBan.bend as J
import ./FloorHush.bend as U
import ./FloorDoom.bend as X
import ./FloorCalm.bend as Cm
import ./FloorFall.bend as FA
import ./FloorFine.bend as FF
import ./FloorKeep.bend as E
import ./FloorMate.bend as H
import ./FloorMates.bend as C
import ./FloorMore.bend as F
import ./FloorMove.bend as V
import ./FloorPace.bend as P
import ./FloorPick.bend as PK
import ./FloorPlan.bend as N
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as Si
import ./FloorSlow.bend as Z
import ./FloorStir.bend as ST
import ./FloorTouch.bend as T
import ./FloorTurns.bend as Tu
import ./FloorWait.bend as Wa
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./AnySupply.bend as S
import ./FloorQuiet.bend as Y
import ./FloorTick.bend as K
import ./FloorMade.bend as D
import ./FloorFlood.bend as FL
import ./FloorFlow.bend as O
import ./FloorWork.bend as W
import ./FloorLess.bend as Ls
import ./FloorSums.bend as UB
import ./FloorLift.bend as VI

# WHAT A PRINT WITH A HUNGRY UNLOADER PAYS OUT IN THE LONG RUN: what the machines
# but the starved one make, and a fixed amount.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

def Over(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +w: G.Work, b0: Bool) -> Data:
  match b0:
    case True{}:
      Two(Y.Over(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w, True{}), K.In(k, D.Crew{parts, Ls.less(ms, i)}, None{}, b, n, w, 0n))
    case False{}:
      Yes(X.lain_on(w, o, go, 28n, 0n))

def Ended(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, Bool, z => Over(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, w, z)>

# The starved machine counts nothing.
def lack_paid(part: Maybe<&2, G.Part>, c: G.Cell, +go: Nat, +n: Nat, +k: FF.Orb, +y: Yes(Cm.lacking(part, c, go))) -> Yes(VI.pays_at(part, c, n, k)):
  match part c:
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Craft{+m, +held, +p, +turn}:
      +a = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
      +b = {Nat.is_eq(G.nth0(held, G.makes_of(m)), 0n) : Bool}
      +c = {Bool.and(Nat.is_eq(G.nth0(held, go), 0n), B.has(G.fill_of(m))) : Bool}
      Ls.poor_paid(Some{G.Oven{powered, late, gain, full, near}}, m, held, p, turn, n, k, R.and_l(a, b, R.and_l(Bool.and(a, b), c, y)))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Belt{+load, +low, +nap}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Belt{load, low, nap}, n, k)), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Held{+it, +fr, +gt, +ag, +ts}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Held{it, fr, gt, ag, ts}, n, k)), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Lanes{sn, e1, n1, w1, s1}, n, k)), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Stock{hd, tk, tn, bf, ct, hh}, n, k)), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Flips{+e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Flips{e1, n1, w1, s1}, n, k)), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lift{+tm, +ls, +pp}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Lift{tm, ls, pp}, n, k)), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Tray{ls, ct, fl, cl, wm, tn}, n, k)), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Still{}:
      Empty.absurd(Yes(VI.pays_at(Some{G.Oven{powered, late, gain, full, near}}, G.Still{}, n, k)), M.clash(y))
    case None{} +c:
      Empty.absurd(Yes(VI.pays_at(None{}, c, n, k)), M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Track{sp, ar, ro, fr, al}}, c, n, k)), M.clash(y))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Hub{nr}}, c, n, k)), M.clash(y))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Cross{nr}}, c, n, k)), M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Span{ph, pw, tt, op, nr}}, c, n, k)), M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Gate{kd, it, nr}}, c, n, k)), M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Lifter{it, ks, gr, un, fu}}, c, n, k)), M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Stack{dk, fr, nr}}, c, n, k)), M.clash(y))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Sink{gl}}, c, n, k)), M.clash(y))
    case Some{G.Fixed{}} +c:
      Empty.absurd(Yes(VI.pays_at(Some{G.Fixed{}}, c, n, k)), M.clash(y))

def paid_here(+y: Nat, +cells: +List<G.Cell>, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +la: Yes(Cm.lacking(List.get(&2, G.Part, parts, i), ci, go)), +ec: {List.get(&2, G.Cell, cells, i) == Some{ci} : Maybe<&2, G.Cell>}, +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g))) ->
    Ls.PaidAt(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), Ls.cost(parts, k, y, D.nth_mark(Ls.less(ms, i), y)), k):
  Ls.paid_other(Nat.is_eq(y, i), y, i, parts, ms, cells, List.get(&2, G.Cell, cells, y), G.Plant{parts, feeds, gauge}, g, k, {==}, {==}, sy,
    q => (%Equal.sym(Nat, y, i, A.eq_of_is_eq(y, i, q)) : Ls.PaidAt(List.get(&2, G.Cell, cells, _), List.get(&2, G.Part, parts, _), Ls.cost(parts, k, _, D.nth_mark(Ls.less(ms, i), _)), k);
      (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, i), Some{ci}, ec) : Ls.PaidAt(_, List.get(&2, G.Part, parts, i), Ls.cost(parts, k, i, D.nth_mark(Ls.less(ms, i), i)), k);
        lack_paid(List.get(&2, G.Part, parts, i), ci, go, Ls.cost(parts, k, i, D.nth_mark(Ls.less(ms, i), i)), k, la))))

def out_run(b0: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +f: Nat, +t: B.Tick, +w: G.Work, y: U.Out(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w, b0), next: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.run(f, parts, t, w))) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.run(f, parts, t, w)):
  match b0:
    case True{}:
      next(y)
    case False{}:
      (False{}, X.lie_run(f, 28n, 0n, {==}, parts, t, w, o, v, rot, go, ch, y))

def out_any(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +f: Nat, +t: B.Tick, +w: G.Work, y: U.Outcome(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w), next: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.run(f, parts, t, w))) -> Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.run(f, parts, t, w)):
  (b0, z) = y
  out_run(b0, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, b, n, f, t, w, z, next)

def run_paid(fuel: Nat, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +t: B.Tick, w: G.Work, +u: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w), +y0: K.In(k, D.Crew{parts, Ls.less(ms, i)}, None{}, b, n, w, 0n), +fc: Yes(FF.clean(G.cells_of(w), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), 0n, g))) ->
    Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.run(fuel, parts, t, w)):
  match fuel w:
    case 0n G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (True{}, ((u, {==}), y0))
    case 0n G.Work{+cells, +done, Con{+j, +r}, +sold, +wrong, +lost}:
      (False{}, {==})
    case 1n+f G.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (True{}, ((u, {==}), y0))
    case 1n++f G.Work{+cells, +done, Con{+y, +r}, +sold, +b1, +b2}:
      +cl = {List.get(&2, G.Cell, cells, y) : Maybe<&2, G.Cell>}
      +pt = {List.get(&2, G.Part, parts, y) : Maybe<&2, G.Part>}
      out_any(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, b, n, f, t, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), U.step(Nat.is_eq(y, h), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, y, {==}, u),
        z => run_paid(f, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, b, n, ev, co, tm, t, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), z,
          Ls.visit_paid(k, parts, Ls.less(ms, i), b, n, t, y, cl, cells, done, r, sold, b1, b2, {==}, y0, ev, tm, fc,
            paid_here(y, cells, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ms, gauge, g, b, n, J.pick(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 4n, ck), U.cell_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, Nat.add(U.dh(h, G.Work{cells, done, y <> r, sold, b1, b2}), n0), U.base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2}, u)), sy)),
          FF.visit_ok(cl, pt, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, k, co, FF.timed_at(parts, y, k, tm), FF.seen_at(cells, y, k, fc), fc),
          K.say_visit(ms, parts, feeds, gauge, t, y, G.Work{cells, done, r, sold, b1, b2}, 0n, g, sy)))

# ---- A tick ----

def Next(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +r: G.After, b0: Bool) -> Data:
  match b0:
    case True{}:
      Two(Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, Y.state_of(r)), K.Done(r, k, D.Crew{parts, Ls.less(ms, i)}, b, n))
    case False{}:
      Yes(FA.doomed(Y.state_of(r), o, go, 28n, 0n))

def After(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +r: G.After) -> Data:
  Sigma<&2, &2, Bool, z => Next(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, r, z)>

def ran_paid(p: G.Pour, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +t: B.Tick, +u: U.Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.work_of(p)), +y0: K.In(k, D.Crew{parts, Ls.less(ms, i)}, None{}, b, n, G.work_of(p), 0n), +fc: Yes(FF.clean(G.cells_of(G.work_of(p)), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(p)), 0n, g))) ->
    Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.work_of(G.ran(parts, t, p))):
  match p:
    case G.Pour{+levels, +w}:
      run_paid(Nat.mul(4n, List.length(&2, G.Part, parts)), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, b, n, ev, co, tm, t, w, u, y0, fc, sy)

def close_two(b0: Bool, +p: G.Pour, +clock: Nat, +fault: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, y: Over(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.work_of(p), b0)) -> Next(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.close(p, clock, fault), b0):
  match b0:
    case True{}:
      (a, c) = y
      (Y.close_out(p, True{}, clock, fault, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, a), K.close_in(p, clock, fault, k, D.Crew{parts, Ls.less(ms, i)}, b, n, c))
    case False{}:
      Y.close_out(p, False{}, clock, fault, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, y)

def close_paid(+p: G.Pour, +clock: Nat, +fault: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, y: Ended(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.work_of(p))) -> After(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.close(p, clock, fault)):
  (+b0, z) = y
  (b0, close_two(b0, p, clock, fault, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, b, n, z))

def tick_paid(s: G.State, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +u: Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, s), +y: Le(Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n)), b), +l: Le(K.turns_in(D.Crew{parts, Ls.less(ms, i)}, s), n), +ne: Yes(K.others(feeds, D.goal(k))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g))) ->
    After(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, b, n, G.tick(G.Plant{parts, feeds, gauge}, s)):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +z = {Nat.mul(D.count(k), D.turns(D.Crew{parts, Ls.less(ms, i)}, order)) : Nat}
      +c = {D.total(k, cells, None{}) : Nat}
      close_paid(G.ran(parts, t, G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), B.later(clock), fault, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, b, n, ran_paid(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, b, n, ev, co, tm, t, Y.pour_calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, order, t, levels, u),
        K.pour_in(feeds, D.Box{k, D.Crew{parts, Ls.less(ms, i)}, None{}, b, n}, tm, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}},
          R.and_i(Nat.is_le(Nat.add(Nat.add(c, z), 0n), b), Nat.is_le(D.turns(D.Crew{parts, Ls.less(ms, i)}, order), n),
            A.le_trans(Nat.add(Nat.add(c, z), 0n), Nat.add(c, Nat.mul(D.count(k), n)), b, UB.by([c, z, Nat.mul(D.count(k), n)], UB.P{UB.P{UB.V{0n}, UB.V{1n}}, UB.O{}}, UB.P{UB.V{0n}, UB.V{2n}}, UB.V{1n}, UB.V{2n}, {==}, A.mul_le_mul_l(D.count(k), D.turns(D.Crew{parts, Ls.less(ms, i)}, order), n, l)), y), l), ne),
        FF.pour_ok(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, k, fc), K.say_pour(ms, parts, feeds, gauge, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, 0n, g, sy)))

# ---- Any number of ticks ----

# One tick and a bound for the rest.
def one_step(r: G.After, +m: G.Plant, +k: FF.Orb, +u: D.Crew, +c: Nat, +p: Nat, +x: Nat, +n: Nat, +e: Nat, +y: K.Done(r, k, u, Nat.add(c, p), n),
  f: Le(K.turns_in(u, L.live_state(G.after(m, r))), n) -> Le(Nat.mul(D.ticks(k), e), Nat.add(K.cells_in(k, L.live_state(G.after(m, r))), x))) ->
    Le(Nat.mul(D.ticks(k), Nat.add(G.report_of(r), e)), Nat.add(c, Nat.add(p, x))):
  match r:
    case G.After{+s, +sold}:
      +tk = {D.ticks(k) : Nat}
      +c2 = {K.cells_in(k, s) : Nat}
      +a = {Nat.mul(sold, tk) : Nat}
      +y1 = {R.and_l(Nat.is_le(Nat.add(a, c2), Nat.add(c, p)), Nat.is_le(K.turns_in(u, s), n), y) : Le(Nat.add(a, c2), Nat.add(c, p))}
      +y2 = {R.and_r(Nat.is_le(Nat.add(a, c2), Nat.add(c, p)), Nat.is_le(K.turns_in(u, s), n), y) : Le(K.turns_in(u, s), n)}
      +z = {f(y2) : Le(Nat.mul(tk, e), Nat.add(c2, x))}
      +q = {Nat.mul(tk, e) : Nat}
      %Equal.sym(Nat, Nat.mul(tk, Nat.add(sold, e)), Nat.add(Nat.mul(tk, sold), q), A.mul_add(tk, sold, e)) : Le(_, Nat.add(c, Nat.add(p, x)))
      %A.mul_comm(sold, tk) : Le(Nat.add(_, q), Nat.add(c, Nat.add(p, x)))
      A.le_trans(Nat.add(a, q), Nat.add(a, Nat.add(c2, x)), Nat.add(c, Nat.add(p, x)), A.add_le_add_l(a, q, Nat.add(c2, x), z),
        UB.by([a, c2, c, p, x], UB.P{UB.V{0n}, UB.P{UB.V{1n}, UB.V{4n}}}, UB.P{UB.V{2n}, UB.P{UB.V{3n}, UB.V{4n}}}, UB.P{UB.V{0n}, UB.V{1n}}, UB.P{UB.V{2n}, UB.V{3n}}, {==}, y1))

def done_low(r: G.After, +m: G.Plant, +k: FF.Orb, +u: D.Crew, +b: Nat, +n: Nat, y: K.Done(r, k, u, b, n)) -> Le(K.turns_in(u, L.live_state(G.after(m, r))), n):
  match r:
    case G.After{+s, +sold}:
      R.and_r(Nat.is_le(Nat.add(Nat.mul(sold, D.ticks(k)), K.cells_in(k, s)), b), Nat.is_le(K.turns_in(u, s), n), y)

def same_state(r: G.After, +m: G.Plant) -> {Y.state_of(r) == L.live_state(G.after(m, r)) : G.State}:
  match r:
    case G.After{s, sold}:
      {==}

# Whatever comes in on whichever belt.
def still_loaded(s: G.State, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +bs: +List<Bool>, +n0: Nat, u: Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, s)) -> Y.Still(k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, s):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      u

def still_back(s: G.State, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +bs: +List<Bool>, +n0: Nat, u: Y.Still(k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, s)) -> Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, s):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      u

def two_ways(b0: Bool, +rest: +List<S.Haul>, +bs: +List<Bool>, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +n1: Nat, +n: Nat, +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +s: G.State, +ne: Yes(K.others(feeds, D.goal(k))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)),
  +l1: Le(K.turns_in(D.Crew{parts, Ls.less(ms, i)}, s), n1), +l2: Le(K.turns_in(D.Crew{parts, ms}, s), n), +y: Next(k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n1)), n1, G.tick(G.Plant{parts, L.loaded(feeds, bs), gauge}, s), b0),
  more: Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)) -> Le(K.turns_in(D.Crew{parts, Ls.less(ms, i)}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)), n1) -> Le(K.turns_in(D.Crew{parts, ms}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)), n) -> Le(Nat.mul(D.ticks(k), L.gained(~G.report, rest, G.Plant{parts, feeds, gauge}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s))), Nat.add(K.cells_in(k, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)), Nat.add(Nat.mul(S.ticks(rest), Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n)))))) ->
    Le(Nat.mul(D.ticks(k), Nat.add(G.report_of(G.tick(G.Plant{parts, L.loaded(feeds, bs), gauge}, s)), L.gained(~G.report, rest, G.Plant{parts, feeds, gauge}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)))), Nat.add(K.cells_in(k, s), Nat.add(Nat.mul(1n+S.ticks(rest), Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n))))):
  match b0:
    case True{}:
      +c = {K.cells_in(k, s) : Nat}
      +p1 = {Nat.mul(D.count(k), n1) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +tp = {Nat.mul(S.ticks(rest), p1) : Nat}
      +e = {L.gained(~G.report, rest, G.Plant{parts, feeds, gauge}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)) : Nat}
      +r = {G.tick(G.Plant{parts, L.loaded(feeds, bs), gauge}, s) : G.After}
      +fu = {K.tick_in(k, parts, ms, L.loaded(feeds, bs), gauge, s, g, Nat.add(c, p), n, A.le_refl(Nat.add(c, p)), l2, ev, co, tm, K.loaded_others(feeds, bs, D.goal(k), ne), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy)) : K.Done(r, k, D.Crew{parts, ms}, Nat.add(c, p), n)}
      A.le_trans(Nat.mul(D.ticks(k), Nat.add(G.report_of(r), e)), Nat.add(c, Nat.add(p1, Nat.add(Nat.mul(S.ticks(rest), Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n))))), Nat.add(c, Nat.add(Nat.add(p1, tp), Nat.mul(30n, p))),
        one_step(r, G.Plant{parts, L.loaded(feeds, bs), gauge}, k, D.Crew{parts, Ls.less(ms, i)}, c, p1, Nat.add(Nat.mul(S.ticks(rest), Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n))), n1, e, ST.snd(Y.Still(k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, Y.state_of(r)), K.Done(r, k, D.Crew{parts, Ls.less(ms, i)}, Nat.add(c, p1), n1), y), q => more((%same_state(r, G.Plant{parts, L.loaded(feeds, bs), gauge}) : Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, _); still_back(Y.state_of(r), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, bs, 1n+n0, ST.fst(Y.Still(k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, Y.state_of(r)), K.Done(r, k, D.Crew{parts, Ls.less(ms, i)}, Nat.add(c, p1), n1), y))), q, done_low(r, G.Plant{parts, L.loaded(feeds, bs), gauge}, k, D.Crew{parts, ms}, Nat.add(c, p), n, fu))),
        UB.plain([c, p1, tp, Nat.mul(30n, p)], UB.P{UB.V{0n}, UB.P{UB.V{1n}, UB.P{UB.V{2n}, UB.V{3n}}}}, UB.P{UB.V{0n}, UB.P{UB.P{UB.V{1n}, UB.V{2n}}, UB.V{3n}}}, {==}))
    case False{}:
      +c = {K.cells_in(k, s) : Nat}
      +p1 = {Nat.mul(D.count(k), n1) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +tp = {Nat.mul(S.ticks(rest), p1) : Nat}
      +e = {L.gained(~G.report, rest, G.Plant{parts, feeds, gauge}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)) : Nat}
      +r = {G.tick(G.Plant{parts, L.loaded(feeds, bs), gauge}, s) : G.After}
      +fu = {K.tick_in(k, parts, ms, L.loaded(feeds, bs), gauge, s, g, Nat.add(c, p), n, A.le_refl(Nat.add(c, p)), l2, ev, co, tm, K.loaded_others(feeds, bs, D.goal(k), ne), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy)) : K.Done(r, k, D.Crew{parts, ms}, Nat.add(c, p), n)}
      A.le_trans(Nat.mul(D.ticks(k), Nat.add(G.report_of(r), e)), Nat.add(c, Nat.add(p, Nat.mul(29n, p))), Nat.add(c, Nat.add(Nat.add(p1, tp), Nat.mul(30n, p))),
        one_step(r, G.Plant{parts, L.loaded(feeds, bs), gauge}, k, D.Crew{parts, ms}, c, p, Nat.mul(29n, p), n, e, fu, q => FA.fall_on(28n, rest, k, parts, ms, feeds, gauge, g, n, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s), q, ev, co, tm, ne, o, go, rot, v, ch, 0n, {==},
          FL.after_fine(L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s), k, FF.step_fine(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s, k, co, tm, FL.to_fine(s, k, fc))), W.say_step(ms, G.Plant{parts, feeds, gauge}, S.Haul{bs}, s, 0n, g, sy),
          (%same_state(r, G.Plant{parts, L.loaded(feeds, bs), gauge}) : Yes(FA.doomed(_, o, go, 28n, 0n)); y))),
        UB.plain([c, Nat.add(p1, tp), p, Nat.mul(29n, p)], UB.P{UB.V{0n}, UB.P{UB.V{2n}, UB.V{3n}}}, UB.P{UB.V{0n}, UB.P{UB.V{1n}, UB.P{UB.V{2n}, UB.V{3n}}}}, {==}))

def any_way(+rest: +List<S.Haul>, +bs: +List<Bool>, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +n1: Nat, +n: Nat, +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +s: G.State, +ne: Yes(K.others(feeds, D.goal(k))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)),
  +l1: Le(K.turns_in(D.Crew{parts, Ls.less(ms, i)}, s), n1), +l2: Le(K.turns_in(D.Crew{parts, ms}, s), n), y: After(k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, ms, gauge, g, Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n1)), n1, G.tick(G.Plant{parts, L.loaded(feeds, bs), gauge}, s)),
  more: Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, 1n+n0, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)) -> Le(K.turns_in(D.Crew{parts, Ls.less(ms, i)}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)), n1) -> Le(K.turns_in(D.Crew{parts, ms}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)), n) -> Le(Nat.mul(D.ticks(k), L.gained(~G.report, rest, G.Plant{parts, feeds, gauge}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s))), Nat.add(K.cells_in(k, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)), Nat.add(Nat.mul(S.ticks(rest), Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n)))))) ->
    Le(Nat.mul(D.ticks(k), Nat.add(G.report_of(G.tick(G.Plant{parts, L.loaded(feeds, bs), gauge}, s)), L.gained(~G.report, rest, G.Plant{parts, feeds, gauge}, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s)))), Nat.add(K.cells_in(k, s), Nat.add(Nat.mul(1n+S.ticks(rest), Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n))))):
  (b0, z) = y
  two_ways(b0, rest, bs, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, n1, n, ev, co, tm, s, ne, fc, sy, l1, l2, z, more)

def leak_ticks(w: +List<S.Haul>, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(U.checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: U.Shape(ps, o, rot, ud, i, js), +n0: Nat, +ms: +List<W.Mark>, +gauge: Nat, +g: Nat, +n1: Nat, +n: Nat, +ev: Yes(O.even(k)), +co: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +s: G.State, +u: Y.Still(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, s), +ne: Yes(K.others(feeds, D.goal(k))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)),
  +l1: Le(K.turns_in(D.Crew{parts, Ls.less(ms, i)}, s), n1), +l2: Le(K.turns_in(D.Crew{parts, ms}, s), n)) -> Le(Nat.mul(D.ticks(k), L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s)), Nat.add(K.cells_in(k, s), Nat.add(Nat.mul(S.ticks(w), Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n))))):
  match w:
    case Nil{}:
      +x = {Nat.add(K.cells_in(k, s), Nat.add(Nat.mul(0n, Nat.mul(D.count(k), n1)), Nat.mul(30n, Nat.mul(D.count(k), n)))) : Nat}
      %Equal.sym(Nat, Nat.mul(D.ticks(k), 0n), 0n, A.mul_zero(D.ticks(k))) : Le(_, x)
      A.zero_le(x)
    case Con{S.Haul{+bs}, +rest}:
      any_way(rest, bs, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, ms, gauge, g, n1, n, ev, co, tm, s, ne, fc, sy, l1, l2,
        tick_paid(s, k, parts, hp, bad, mk, L.loaded(feeds, bs), h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, Y.checks_loaded(bs, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck), eh, ch, sh, n0, ms, gauge, g, Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n1)), n1, ev, co, tm, still_loaded(s, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, bs, n0, u), A.le_refl(Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n1))), l1,
          K.loaded_others(feeds, bs, D.goal(k), ne), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy)),
        z => p1 => p2 => leak_ticks(rest, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, 1n+n0, ms, gauge, g, n1, n, ev, co, tm, L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s), z, ne, FL.after_fine(L.after(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s), k, FF.step_fine(G.Plant{parts, feeds, gauge}, S.Haul{bs}, s, k, co, tm, FL.to_fine(s, k, fc))), W.say_step(ms, G.Plant{parts, feeds, gauge}, S.Haul{bs}, s, 0n, g, sy), p1, p2))

