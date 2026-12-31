import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlood.bend as FL
import ./FloorFlow.bend as O
import ./FloorKind.bend as KD
import ./FloorLess.bend as Z
import ./FloorLift.bend as V
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as SI
import ./FloorStill.bend as F
import ./FloorStir.bend as ST
import ./FloorSums.bend as U
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A MACHINE THAT NEVER GETS ONE OF ITS RAW ITEMS makes nothing (no_raw): the
# counting of FloorFlood holds without it. The rules (FloorStir) say which places
# never see that item; the machine's place has the rule Lacks.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# A craft that needs what is not there can't begin.
def affords_none(held: +List<Nat>, needs: +List<Nat>, g: Nat, +z: Yes(ST.zero_at(held, g)), +n: Yes(G.needed(G.nth0(needs, g))), +a: Yes(G.affords(held, needs))) -> Empty:
  match held needs g:
    case Nil{} needs g:
      M.clash(z)
    case Con{h, hs} Nil{} g:
      M.clash(n)
    case Con{+h, hs} Con{+d, ds} 0n:
      A.lt_not_le(0n, d, n, (%A.eq_of_is_eq(h, 0n, z) : Yes(Nat.is_le(d, _)); R.and_l(Nat.is_le(d, h), G.affords(hs, ds), a)))
    case Con{+h, +hs} Con{+d, +ds} 1n+q:
      affords_none(hs, ds, q, z, n, R.and_r(Nat.is_le(d, h), G.affords(hs, ds), a))

def is_lacks(r: ST.Rule) -> Bool:
  match r:
    case ST.Lacks{}:
      True{}
    case o:
      False{}

def lacks_is(r: ST.Rule, y: Yes(is_lacks(r))) -> {ST.Lacks{} == r : ST.Rule}:
  match r:
    case ST.Lacks{}:
      {==}
    case ST.Any{}:
      Empty.absurd({ST.Lacks{} == ST.Any{} : ST.Rule}, M.clash(y))
    case ST.Picks{}:
      Empty.absurd({ST.Lacks{} == ST.Picks{} : ST.Rule}, M.clash(y))
    case ST.Den{}:
      Empty.absurd({ST.Lacks{} == ST.Den{} : ST.Rule}, M.clash(y))
    case ST.Free{}:
      Empty.absurd({ST.Lacks{} == ST.Free{} : ST.Rule}, M.clash(y))
    case ST.Near{}:
      Empty.absurd({ST.Lacks{} == ST.Near{} : ST.Rule}, M.clash(y))
    case ST.Heavy{+hk, +hv}:
      Empty.absurd({ST.Lacks{} == ST.Heavy{hk, hv} : ST.Rule}, M.clash(y))
    case ST.Bin{}:
      Empty.absurd({ST.Lacks{} == ST.Bin{} : ST.Rule}, M.clash(y))
    case ST.Mixer{}:
      Empty.absurd({ST.Lacks{} == ST.Mixer{} : ST.Rule}, M.clash(y))
    case ST.Same{+c}:
      Empty.absurd({ST.Lacks{} == ST.Same{c} : ST.Rule}, M.clash(y))
    case ST.Wall{+d, +w}:
      Empty.absurd({ST.Lacks{} == ST.Wall{d, w} : ST.Rule}, M.clash(y))
    case ST.Dead{+c}:
      Empty.absurd({ST.Lacks{} == ST.Dead{c} : ST.Rule}, M.clash(y))
    case ST.Fresh{+p, +n, +a, +b}:
      Empty.absurd({ST.Lacks{} == ST.Fresh{p, n, a, b} : ST.Rule}, M.clash(y))

def poor_cell(c: G.Cell, +part: Maybe<&2, G.Part>, +n: Nat, +k: FF.Orb, +e: ST.Env, +y: Yes(ST.pure(c, e, ST.Lacks{})), +nd: Yes(G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))) -> Yes(V.pays_at(part, c, n, k)):
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      +gm = {ST.good_maker(m, e) : Bool}
      +q = {Bool.and(Nat.is_eq(G.makes_of(m), ST.goal(e)), Bool.not(G.needed(G.nth0(G.needs_of(m), ST.goal(e))))) : Bool}
      +sm = {R.and_l(L.same_maker(m, ST.maker(e)), q, R.and_l(gm, ST.none_of(held, e, ST.Lacks{}), y)) : Yes(L.same_maker(m, ST.maker(e)))}
      +nn = {(%Equal.sym(G.Maker, m, ST.maker(e), SI.maker_sound(m, ST.maker(e), sm)) : Yes(G.needed(G.nth0(G.needs_of(_), ST.bad(e)))); nd) : Yes(G.needed(G.nth0(G.needs_of(m), ST.bad(e))))}
      +z = {R.and_r(gm, ST.none_of(held, e, ST.Lacks{}), y) : Yes(ST.zero_at(held, ST.bad(e)))}
      Z.poor_paid(part, m, held, p, turn, n, k, T.not_i(G.affords(held, G.needs_of(m)), a => affords_none(held, G.needs_of(m), ST.bad(e), z, nn, a)))
    case G.Belt{+load, +low, +nap}:
      Z.other_paid(part, G.Belt{load, low, nap}, n, k, {==})
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      Z.other_paid(part, G.Held{it, fr, gt, ag, ts}, n, k, {==})
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Z.other_paid(part, G.Lanes{sn, e1, n1, w1, s1}, n, k, {==})
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Z.other_paid(part, G.Stock{hd, tk, tn, bf, ct, hh}, n, k, {==})
    case G.Flips{+e1, +n1, +w1, +s1}:
      Z.other_paid(part, G.Flips{e1, n1, w1, s1}, n, k, {==})
    case G.Lift{+tm, +ls, +pp}:
      Z.other_paid(part, G.Lift{tm, ls, pp}, n, k, {==})
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Z.other_paid(part, G.Tray{ls, ct, fl, cl, wm, tn}, n, k, {==})
    case G.Still{}:
      Z.other_paid(part, G.Still{}, n, k, {==})

def poor_at(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +n: Nat, +k: FF.Orb, +e: ST.Env, +y: ST.FitsAt(ST.Lacks{}, cell, e), +nd: Yes(G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))) -> Z.PaidAt(cell, part, n, k):
  match cell:
    case None{}:
      Unit{}
    case Some{+c}:
      poor_cell(c, part, n, k, e, y, nd)

# What is fixed: nobody hands the place i the item, and i's machine needs it.
def set_up(+parts: +List<G.Part>, +i: Nat, +e: ST.Env) -> Bool:
  Bool.and(Bool.and(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts)), Bool.and(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))))


def is_tidy(+parts: +List<G.Part>, +i: Nat, +e: ST.Env, +y: Yes(set_up(parts, i, e))) -> Yes(ST.tidy(parts, e)):
  R.and_l(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts), R.and_l(Bool.and(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts)), Bool.and(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))), y))

def is_tame(+parts: +List<G.Part>, +i: Nat, +e: ST.Env, +y: Yes(set_up(parts, i, e))) -> Yes(ST.tame_from(ST.rules(e), 0n, parts)):
  R.and_r(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts), R.and_l(Bool.and(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts)), Bool.and(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))), y))

def is_loose(+parts: +List<G.Part>, +i: Nat, +e: ST.Env, +y: Yes(set_up(parts, i, e))) -> Yes(ST.loose(ST.tally(e))):
  R.and_l(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e)))), R.and_r(Bool.and(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts)), Bool.and(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))), y))

def lacks_at(+parts: +List<G.Part>, +i: Nat, +e: ST.Env, +y: Yes(set_up(parts, i, e))) -> Yes(is_lacks(ST.nth(ST.rules(e), i))):
  R.and_l(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))), R.and_r(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e)))), R.and_r(Bool.and(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts)), Bool.and(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))), y)))

def needs_it(+parts: +List<G.Part>, +i: Nat, +e: ST.Env, +y: Yes(set_up(parts, i, e))) -> Yes(G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e)))):
  R.and_r(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))), R.and_r(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e)))), R.and_r(Bool.and(ST.tidy(parts, e), ST.tame_from(ST.rules(e), 0n, parts)), Bool.and(ST.loose(ST.tally(e)), Bool.and(is_lacks(ST.nth(ST.rules(e), i)), G.needed(G.nth0(G.needs_of(ST.maker(e)), ST.bad(e))))), y)))

# What the visit of place j counts.
def paid_here(+j: Nat, +cs: +List<G.Cell>, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +i: Nat, +e: ST.Env, +fx: Yes(set_up(parts, i, e)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cs, 0n, g)), +h: ST.Holds(cs, ST.rules(e), e)) ->
    Z.PaidAt(List.get(&2, G.Cell, cs, j), List.get(&2, G.Part, parts, j), Z.cost(parts, k, j, D.nth_mark(Z.less(ms, i), j)), k):
  Z.paid_other(Nat.is_eq(j, i), j, i, parts, ms, cs, List.get(&2, G.Cell, cs, j), G.Plant{parts, feeds, gauge}, g, k, {==}, {==}, sy,
    z => poor_at(List.get(&2, G.Cell, cs, j), List.get(&2, G.Part, parts, j), Z.cost(parts, k, j, D.nth_mark(Z.less(ms, i), j)), k, e,
      (%Equal.sym(ST.Rule, ST.Lacks{}, ST.nth(ST.rules(e), j), lacks_is(ST.nth(ST.rules(e), j), (%Equal.sym(Nat, j, i, A.eq_of_is_eq(j, i, z)) : Yes(is_lacks(ST.nth(ST.rules(e), _))); lacks_at(parts, i, e, fx)))) : ST.FitsAt(_, List.get(&2, G.Cell, cs, j), e);
        ST.get_ok(cs, ST.rules(e), j, e, h)), needs_it(parts, i, e, fx)))


def run_in(fuel: Nat, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +i: Nat, +e: ST.Env, +t: B.Tick, w: G.Work, +y: K.In(k, D.Crew{parts, Z.less(ms, i)}, None{}, b, n, w, 0n), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fx: Yes(set_up(parts, i, e)), +fc: Yes(FF.clean(G.cells_of(w), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), 0n, g)), +h: ST.Holds(G.cells_of(w), ST.rules(e), e)) -> K.In(k, D.Crew{parts, Z.less(ms, i)}, None{}, b, n, G.run(fuel, parts, t, w), 0n):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{j, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+j, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      +cl = {List.get(&2, G.Cell, cells, j) : Maybe<&2, G.Cell>}
      +pt = {List.get(&2, G.Part, parts, j) : Maybe<&2, G.Part>}
      run_in(f, k, parts, ms, feeds, gauge, g, b, n, i, e, t, G.visit(cl, pt, parts, t, j, v),
        Z.visit_paid(k, parts, Z.less(ms, i), b, n, t, j, cl, cells, done, r, sold, wrong, lost, {==}, y, ev, tm, fc, paid_here(j, cells, k, parts, ms, feeds, gauge, g, b, n, i, e, fx, sy, h)), ev, ck, tm, fx,
        FF.visit_ok(cl, pt, parts, t, j, v, k, ck, FF.timed_at(parts, j, k, tm), FF.seen_at(cells, j, k, fc), fc),
        K.say_visit(ms, parts, feeds, gauge, t, j, v, 0n, g, sy),
        ST.any_visit(cl, pt, parts, t, j, v, e, is_tidy(parts, i, e, fx), is_loose(parts, i, e, fx), ST.tame_at(ST.rules(e), j, parts, is_tame(parts, i, e, fx)), ST.tidy_at(parts, Some{j}, e, is_tidy(parts, i, e, fx)), ST.seen(cells, Some{j}, e, h), h))

def ran_in(p: G.Pour, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +i: Nat, +e: ST.Env, +t: B.Tick, +y: K.In(k, D.Crew{parts, Z.less(ms, i)}, None{}, b, n, G.work_of(p), 0n), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fx: Yes(set_up(parts, i, e)), +fc: Yes(FF.clean(G.cells_of(G.work_of(p)), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(p)), 0n, g)), +h: ST.Holds(G.cells_of(G.work_of(p)), ST.rules(e), e)) -> K.In(k, D.Crew{parts, Z.less(ms, i)}, None{}, b, n, G.work_of(G.ran(parts, t, p)), 0n):
  match p:
    case G.Pour{levels, +w}:
      run_in(Nat.mul(4n, List.length(&2, G.Part, parts)), k, parts, ms, feeds, gauge, g, b, n, i, e, t, w, y, ev, ck, tm, fx, fc, sy, h)

def tick_in(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +i: Nat, +e: ST.Env, s: G.State, +y: Le(Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n)), b), +l: Le(K.turns_in(D.Crew{parts, Z.less(ms, i)}, s), n), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fx: Yes(set_up(parts, i, e)), +ne: Yes(K.others(feeds, D.goal(k))), +fo: Yes(ST.feeds_ok(feeds, parts, e)),
  +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)), +h: ST.Holds(W.cells_of(s), ST.rules(e), e)) -> K.Done(G.tick(G.Plant{parts, feeds, gauge}, s), k, D.Crew{parts, Z.less(ms, i)}, b, n):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +u = {D.Crew{parts, Z.less(ms, i)} : D.Crew}
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      +p = {G.pour(feeds, parts, t, levels, p0) : G.Pour}
      +q = {Nat.mul(D.count(k), D.turns(u, order)) : Nat}
      +c = {D.total(k, cells, None{}) : Nat}
      +lo = {is_tidy(parts, i, e, fx) : Yes(ST.tidy(parts, e))}
      K.close_in(G.ran(parts, t, p), B.later(clock), fault, k, u, b, n,
        ran_in(p, k, parts, ms, feeds, gauge, g, b, n, i, e, t,
          K.pour_in(feeds, D.Box{k, u, None{}, b, n}, tm, t, levels, p0,
            R.and_i(Nat.is_le(Nat.add(Nat.add(c, q), 0n), b), Nat.is_le(D.turns(u, order), n),
              A.le_trans(Nat.add(Nat.add(c, q), 0n), Nat.add(c, Nat.mul(D.count(k), n)), b, U.by([c, q, Nat.mul(D.count(k), n)], U.P{U.P{U.V{0n}, U.V{1n}}, U.O{}}, U.P{U.V{0n}, U.V{2n}}, U.V{1n}, U.V{2n}, {==}, A.mul_le_mul_l(D.count(k), D.turns(u, order), n, l)), y), l), ne),
          ev, ck, tm, fx, FF.pour_ok(feeds, parts, t, levels, p0, k, fc), K.say_pour(ms, parts, feeds, gauge, t, levels, p0, 0n, g, sy),
          ST.held_all(G.work_of(p), e, ST.pour_ok(feeds, parts, t, levels, p0, e, lo, fo, ST.good_of(G.work_of(p0), e, is_loose(parts, i, e, fx), h)))))

def after_holds(s: G.State, +e: ST.Env, y: ST.Holds(F.state_cells(s), ST.rules(e), e)) -> ST.Holds(W.cells_of(s), ST.rules(e), e):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def before_holds(s: G.State, +e: ST.Env, y: ST.Holds(W.cells_of(s), ST.rules(e), e)) -> ST.Holds(F.state_cells(s), ST.rules(e), e):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

# As FloorFlood.all_ticks, without the machine at i.
def all_ticks(w: +List<S.Haul>, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +n: Nat, +i: Nat, +e: ST.Env, +s: G.State, +l: Le(K.turns_in(D.Crew{parts, Z.less(ms, i)}, s), n), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fx: Yes(set_up(parts, i, e)), +ne: Yes(K.others(feeds, D.goal(k))), +fo: Yes(ST.feeds_ok(feeds, parts, e)),
  +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)), +h: ST.Holds(W.cells_of(s), ST.rules(e), e)) ->
    Le(Nat.mul(D.ticks(k), L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s)), Nat.add(K.cells_in(k, s), Nat.mul(S.ticks(w), Nat.mul(D.count(k), n)))):
  match w:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(D.ticks(k), 0n), 0n, A.mul_zero(D.ticks(k))) : Le(_, Nat.add(K.cells_in(k, s), 0n))
      A.zero_le(Nat.add(K.cells_in(k, s), 0n))
    case Con{S.Haul{+bs}, +rest}:
      +u = {D.Crew{parts, Z.less(ms, i)} : D.Crew}
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +f2 = {L.loaded(feeds, bs) : +List<G.Feed>}
      +m2 = {G.Plant{parts, f2, gauge} : G.Plant}
      +c = {K.cells_in(k, s) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +s2 = {L.after(m, S.Haul{bs}, s) : G.State}
      FL.one_more(G.tick(m2, s), m2, k, u, c, p, S.ticks(rest), n, L.gained(~G.report, rest, m, s2),
        tick_in(k, parts, ms, f2, gauge, g, Nat.add(c, p), n, i, e, s, A.le_refl(Nat.add(c, p)), l, ev, ck, tm, fx, K.loaded_others(feeds, bs, D.goal(k), ne), ST.loaded_ok(feeds, bs, parts, e, fo), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy), h),
        z => all_ticks(rest, k, parts, ms, feeds, gauge, g, n, i, e, s2, z, ev, ck, tm, fx, ne, fo,
          FL.after_fine(s2, k, FF.step_fine(m, S.Haul{bs}, s, k, ck, tm, FL.to_fine(s, k, fc))), W.say_step(ms, m, S.Haul{bs}, s, 0n, g, sy),
          after_holds(s2, e, ST.step_ok(m, S.Haul{bs}, s, e, R.and_i(ST.tidy(parts, e), ST.feeds_ok(feeds, parts, e), is_tidy(parts, i, e, fx), fo), is_loose(parts, i, e, fx), is_tame(parts, i, e, fx), before_holds(s, e, h)))))
