import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorKind.bend as KD
import ./FloorLift.bend as V
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./PulvDry.bend as Z
import ./Rate.bend as Rate

# WHAT A PRINT DELIVERS WITHOUT THE MACHINES OF AN EMPTY ZONE (dry_ticks, sums).
# FloorTick and FloorFlood count what the machines can make that something hands
# to. The two machines of a zone as in PulvDry never get anything, so they don't
# count either. Written by dryFlood.py from those two files and dryFlood.inc.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The marks without the zone ----

def cross_one(out: Bool, a: W.Mark) -> W.Mark:
  match out:
    case True{}:
      a
    case False{}:
      W.Lone{}

def crossed(ms: +List<W.Mark>, +i: Nat, +zo: Z.Zone) -> +List<W.Mark>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{a, r}:
      cross_one(Z.off_two(zo, Some{i}), a) <> crossed(r, 1n+i, zo)

# An empty machine can't start.
def idle_pays(c: G.Cell, +n: Nat, +k: FF.Orb, +g: Nat, y: Yes(Z.idle(c, g))) -> Yes(V.pays(c, n, k)):
  match c:
    case G.Craft{+m, +held, +p, turn}:
      +a = {Bool.not(G.needed(G.nth0(G.needs_of(m), g))) : Bool}
      +b = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
      T.or_l(b, Nat.is_eq(n, D.count(k)), R.and_r(a, b, R.and_l(Bool.and(a, b), Z.unmoved(m, p), R.and_r(Z.zero(held), Bool.and(Bool.and(a, b), Z.unmoved(m, p)), y))))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def zone_idle(+cs: +List<G.Cell>, +zo: Z.Zone, +g: Nat, +i: Nat, +e: {Z.off_two(zo, Some{i}) == False{} : Bool}, +gd: Yes(Z.good(cs, zo, g))) -> Yes(Z.idle_at(List.get(&2, G.Cell, cs, i), g)):
  +g1 = {Z.all_fine(cs, 0n, zo, g) : Bool}
  +g2 = {Z.blank_at(List.get(&2, G.Cell, cs, Z.hub_of(zo)), zo) : Bool}
  +g3 = {Z.idle_at(List.get(&2, G.Cell, cs, Z.left_of(zo)), g) : Bool}
  +g4 = {Z.idle_at(List.get(&2, G.Cell, cs, Z.right_of(zo)), g) : Bool}
  +y = {R.and_r(g2, Bool.and(g3, g4), R.and_r(g1, Bool.and(g2, Bool.and(g3, g4)), gd)) : Yes(Bool.and(g3, g4))}
  Z.two_idle(Nat.is_eq(i, Z.left_of(zo)), Nat.is_eq(i, Z.right_of(zo)), i, Z.left_of(zo), Z.right_of(zo), cs, g, {==}, {==}, (%Equal.sym(Bool, Z.off_two(zo, Some{i}), False{}, e) : Yes(Bool.not(_)); {==}), R.and_l(g3, g4, y), R.and_r(g3, g4, y))

def cross_pays(out: Bool, +a: W.Mark, +m: G.Plant, +cs: +List<G.Cell>, +i: Nat, +g: Nat, +c: G.Cell, +k: FF.Orb, +zo: Z.Zone, +o: {Z.off_two(zo, Some{i}) == out : Bool}, +e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>}, +y: Yes(W.says(a, m, cs, i, g)), +gd: Yes(Z.good(cs, zo, g))) ->
    Yes(V.pays(c, Nat.mul(D.count(k), W.one(cross_one(out, a))), k)):
  match out:
    case True{}:
      K.mark_pays(a, m, cs, i, g, c, k, e, y)
    case False{}:
      idle_pays(c, Nat.mul(D.count(k), 0n), k, g, (%e : Yes(Z.idle_at(_, g)); zone_idle(cs, zo, g, i, o, gd)))

# j: the place of the mark counted from i0 on.
def nth_dry(ms: +List<W.Mark>, j: Nat, +i0: Nat, +m: G.Plant, +cs: +List<G.Cell>, +i: Nat, +g: Nat, +c: G.Cell, +k: FF.Orb, +zo: Z.Zone, +s: {Nat.add(j, i0) == i : Nat}, +e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>},
  +y: Yes(W.all_say(ms, m, cs, i0, g)), +gd: Yes(Z.good(cs, zo, g))) -> Yes(V.pays(c, Nat.mul(D.count(k), D.nth_mark(crossed(ms, i0, zo), j)), k)):
  match ms j:
    case Nil{} j:
      K.may_pays(c, k)
    case Con{+a, +r} 0n:
      +o = {Z.off_two(zo, Some{i0}) : Bool}
      cross_pays(o, a, m, cs, i, g, c, k, zo, (%s : {Z.off_two(zo, Some{_}) == o : Bool}; {==}), e, (%s : Yes(W.says(a, m, cs, _, g)); R.and_l(W.says(a, m, cs, i0, g), W.all_say(r, m, cs, 1n+i0, g), y)), gd)
    case Con{+a, +r} 1n++p:
      nth_dry(r, p, 1n+i0, m, cs, i, g, c, k, zo, Equal.trans(Nat, Nat.add(p, 1n+i0), 1n+Nat.add(p, i0), i, A.add_succ(p, i0), s), e, R.and_r(W.says(a, m, cs, i0, g), W.all_say(r, m, cs, 1n+i0, g), y), gd)

# ---- A tick keeps the zone ----

def to_zone(s: G.State, +zo: Z.Zone, +g: Nat, y: Yes(Z.keeps(W.cells_of(s), zo, g))) -> Yes(Z.keeps(Z.state_cells(s), zo, g)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def of_zone(s: G.State, +zo: Z.Zone, +g: Nat, y: Yes(Z.keeps(Z.state_cells(s), zo, g))) -> Yes(Z.keeps(W.cells_of(s), zo, g)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def keeps_step(+m: G.Plant, +h: S.Haul, +s: G.State, +zo: Z.Zone, +g: Nat, +az: Yes(Z.alone(m, zo)), +kz: Yes(Z.keeps(W.cells_of(s), zo, g))) -> Yes(Z.keeps(W.cells_of(L.after(m, h, s)), zo, g)):
  of_zone(L.after(m, h, s), zo, g, Z.step_dry(m, h, s, zo, g, az, to_zone(s, zo, g, kz)))

# ---- A visit ----

# What a visit of the cell c at i needs, from the state before it.
def visit_in(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +zo: Z.Zone, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +t: B.Tick, +i: Nat, cell: Maybe<&2, G.Cell>, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {List.get(&2, G.Cell, cells, i) == cell : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, crossed(ms, 0n, zo)}, None{}, b, n, G.Work{cells, done, i <> r, sold, wrong, lost}, 0n),
  +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, cells, 0n, g)), +kz: Yes(Z.keeps(cells, zo, g))) ->
    K.In(k, D.Crew{parts, crossed(ms, 0n, zo)}, None{}, b, n, G.visit(cell, List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}), 0n):
  match cell:
    case None{}:
      +u = {D.Crew{parts, crossed(ms, 0n, zo)} : D.Crew}
      +s = {Nat.mul(sold, D.ticks(k)) : Nat}
      +t0 = {D.total(k, cells, None{}) : Nat}
      +ti = {D.turn_of(u, i) : Nat}
      +td = {D.turns(u, r) : Nat}
      +dn = {D.turns(u, done) : Nat}
      +q = {Nat.mul(D.count(k), td) : Nat}
      +qi = {Nat.mul(D.count(k), ti) : Nat}
      +y0 = {(%A.mul_add(D.count(k), ti, td) : Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, _)), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n))); y) :
        Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n)))}
      +y1 = {R.and_l(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b)}
      +y2 = {R.and_r(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(dn, Nat.add(ti, td)), n)}
      R.and_i(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, q)), 0n), b), Nat.is_le(Nat.add(Nat.add(ti, dn), td), n),
        A.le_trans(Nat.add(Nat.add(s, Nat.add(t0, q)), 0n), Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b,
          U.plain([s, t0, qi, q], U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.V{3n}}}, U.O{}}, U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.V{3n}}}}, U.O{}}, {==}), y1),
        A.le_trans(Nat.add(Nat.add(ti, dn), td), Nat.add(dn, Nat.add(ti, td)), n, U.plain([dn, ti, td], U.P{U.P{U.V{1n}, U.V{0n}}, U.V{2n}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, {==}), y2))
    case Some{+c}:
      +u = {D.Crew{parts, crossed(ms, 0n, zo)} : D.Crew}
      +s = {Nat.mul(sold, D.ticks(k)) : Nat}
      +t0 = {D.total(k, cells, None{}) : Nat}
      +ti = {D.turn_of(u, i) : Nat}
      +td = {D.turns(u, r) : Nat}
      +dn = {D.turns(u, done) : Nat}
      +q = {Nat.mul(D.count(k), td) : Nat}
      +qi = {Nat.mul(D.count(k), ti) : Nat}
      +y0 = {(%A.mul_add(D.count(k), ti, td) : Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, _)), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n))); y) :
        Yes(Bool.and(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n)))}
      +y1 = {R.and_l(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b)}
      +y2 = {R.and_r(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b), Nat.is_le(Nat.add(dn, Nat.add(ti, td)), n), y0) : Le(Nat.add(dn, Nat.add(ti, td)), n)}
      +w = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      +n1 = {Nat.add(dn, td) : Nat}
      +t1 = {D.total(k, cells, Some{i}) : Nat}
      +m = {D.mass(k, c) : Nat}
      +part = {List.get(&2, G.Part, parts, i) : Maybe<&2, G.Part>}
      K.settle_in(k, u, b, n, n1, i, G.update(part, c, parts, t, i, w),
        V.update_ok(D.Box{k, u, Some{i}, b, n1}, tm, t, part, c, i, w, qi, 0n,
          R.and_i(Nat.is_le(Nat.add(Nat.add(s, Nat.add(t1, q)), Nat.add(m, Nat.add(qi, 0n))), b), Nat.is_le(n1, n1),
            A.le_trans(Nat.add(Nat.add(s, Nat.add(t1, q)), Nat.add(m, Nat.add(qi, 0n))), Nat.add(Nat.add(s, Nat.add(t0, Nat.add(qi, q))), 0n), b,
              U.by([s, t0, t1, m, qi, q], U.P{U.P{U.V{0n}, U.P{U.V{2n}, U.V{5n}}}, U.P{U.V{3n}, U.P{U.V{4n}, U.O{}}}}, U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{4n}, U.V{5n}}}}, U.O{}}, U.P{U.V{2n}, U.V{3n}}, U.V{1n}, {==}, D.take_out(k, cells, i, c, e)), y1),
            A.le_refl(n1)),
          ev, FF.timed_at(parts, i, k, tm), (%e : Yes(FF.fits_at(None{}, _, k)); FF.seen_any(cells, i, None{}, k, fc)), fc,
          K.part_pays(part, c, D.count(k), D.nth_mark(crossed(ms, 0n, zo), i), k, nth_dry(ms, i, 0n, G.Plant{parts, feeds, gauge}, cells, i, g, c, k, zo, A.add_zero(i), e, sy, R.and_l(Z.good(cells, zo, g), Z.all_clean(Z.beside_of(zo), cells), kz))), e),
        A.le_trans(Nat.add(ti, n1), Nat.add(dn, Nat.add(ti, td)), n, U.plain([dn, ti, td], U.P{U.V{1n}, U.P{U.V{0n}, U.V{2n}}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, {==}), y2))

def run_in(fuel: Nat, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +zo: Z.Zone, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +t: B.Tick, w: G.Work, +y: K.In(k, D.Crew{parts, crossed(ms, 0n, zo)}, None{}, b, n, w, 0n),
  +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(G.cells_of(w), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(w), 0n, g)), +kz: Yes(Z.keeps(G.cells_of(w), zo, g)), +qz: Yes(Z.quiet(parts, zo))) -> K.In(k, D.Crew{parts, crossed(ms, 0n, zo)}, None{}, b, n, G.run(fuel, parts, t, w), 0n):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_in(f, k, parts, ms, zo, feeds, gauge, g, b, n, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v),
        visit_in(k, parts, ms, zo, feeds, gauge, g, b, n, t, i, List.get(&2, G.Cell, cells, i), cells, done, r, sold, wrong, lost, {==}, y, ev, tm, fc, sy, kz), ev, ck, tm,
        FF.visit_ok(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, k, ck, FF.timed_at(parts, i, k, tm), FF.seen_at(cells, i, k, fc), fc),
        K.say_visit(ms, parts, feeds, gauge, t, i, v, 0n, g, sy), Z.visit_keeps(parts, t, i, v, zo, g, qz, kz), qz)

def ran_in(p: G.Pour, +k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +zo: Z.Zone, +feeds: +List<G.Feed>, +gauge: Nat, +g: Nat, +b: Nat, +n: Nat, +t: B.Tick, +y: K.In(k, D.Crew{parts, crossed(ms, 0n, zo)}, None{}, b, n, G.work_of(p), 0n),
  +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(G.cells_of(G.work_of(p)), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, G.cells_of(G.work_of(p)), 0n, g)), +kz: Yes(Z.keeps(G.cells_of(G.work_of(p)), zo, g)), +qz: Yes(Z.quiet(parts, zo))) -> K.In(k, D.Crew{parts, crossed(ms, 0n, zo)}, None{}, b, n, G.work_of(G.ran(parts, t, p)), 0n):
  match p:
    case G.Pour{levels, +w}:
      run_in(Nat.mul(4n, List.length(&2, G.Part, parts)), k, parts, ms, zo, feeds, gauge, g, b, n, t, w, y, ev, ck, tm, fc, sy, kz, qz)

def tick_in(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +zo: Z.Zone, +feeds: +List<G.Feed>, +gauge: Nat, s: G.State, +g: Nat, +b: Nat, +n: Nat, +y: Le(Nat.add(K.cells_in(k, s), Nat.mul(D.count(k), n)), b), +l: Le(K.turns_in(D.Crew{parts, crossed(ms, 0n, zo)}, s), n),
  +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +tm: Yes(FF.all_timed(parts, k)), +ne: Yes(K.others(feeds, D.goal(k))), +fc: Yes(FF.clean(W.cells_of(s), k)), +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g)), +kz: Yes(Z.keeps(W.cells_of(s), zo, g)), +qz: Yes(Z.quiet(parts, zo)), +oz: Yes(Z.off_feeds(feeds, zo))) -> K.Done(G.tick(G.Plant{parts, feeds, gauge}, s), k, D.Crew{parts, crossed(ms, 0n, zo)}, b, n):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +u = {D.Crew{parts, crossed(ms, 0n, zo)} : D.Crew}
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      +p = {G.pour(feeds, parts, t, levels, p0) : G.Pour}
      +q = {Nat.mul(D.count(k), D.turns(u, order)) : Nat}
      +c = {D.total(k, cells, None{}) : Nat}
      K.close_in(G.ran(parts, t, p), B.later(clock), fault, k, u, b, n,
        ran_in(p, k, parts, ms, zo, feeds, gauge, g, b, n, t,
          K.pour_in(feeds, D.Box{k, u, None{}, b, n}, tm, t, levels, p0,
            R.and_i(Nat.is_le(Nat.add(Nat.add(c, q), 0n), b), Nat.is_le(D.turns(u, order), n),
              A.le_trans(Nat.add(Nat.add(c, q), 0n), Nat.add(c, Nat.mul(D.count(k), n)), b, U.by([c, q, Nat.mul(D.count(k), n)], U.P{U.P{U.V{0n}, U.V{1n}}, U.O{}}, U.P{U.V{0n}, U.V{2n}}, U.V{1n}, U.V{2n}, {==}, A.mul_le_mul_l(D.count(k), D.turns(u, order), n, l)), y), l), ne),
          ev, ck, tm, FF.pour_ok(feeds, parts, t, levels, p0, k, fc), K.say_pour(ms, parts, feeds, gauge, t, levels, p0, 0n, g, sy), Z.pour_keeps(feeds, parts, t, levels, p0, zo, g, qz, oz, kz), qz))
# FloorFlood.dry_ticks with the two machines of the zone left out. w: any arrivals;
# ms: marks that hold at the start; n: at least the visits of machines marked May
# in a tick. Every item delivered costs k's ticks of such a machine's time, for
# the count it makes at once, beyond what was inside at the start.
law dry_ticks:
  for w: +List<S.Haul>
  for +k: FF.Orb
  for +parts: +List<G.Part>
  for +ms: +List<W.Mark>
  for +zo: Z.Zone
  for +feeds: +List<G.Feed>
  for +gauge: Nat
  for +s: G.State
  for +g: Nat
  for +n: Nat
  for +l: Le(K.turns_in(D.Crew{parts, crossed(ms, 0n, zo)}, s), n)
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for +tm: Yes(FF.all_timed(parts, k))
  for +ne: Yes(K.others(feeds, D.goal(k)))
  for +fc: Yes(FF.clean(W.cells_of(s), k))
  for +sy: Yes(W.all_say(ms, G.Plant{parts, feeds, gauge}, W.cells_of(s), 0n, g))
  for +kz: Yes(Z.keeps(W.cells_of(s), zo, g))
  for +az: Yes(Z.alone(G.Plant{parts, feeds, gauge}, zo))
  Le(Nat.mul(D.ticks(k), L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s)), Nat.add(K.cells_in(k, s), Nat.mul(S.ticks(w), Nat.mul(D.count(k), n))))

def dry_ticks(w, k, parts, ms, zo, feeds, gauge, s, g, n, l, ev, ck, tm, ne, fc, sy, kz, az):
  match w:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(D.ticks(k), 0n), 0n, A.mul_zero(D.ticks(k))) : Le(_, Nat.add(K.cells_in(k, s), 0n))
      A.zero_le(Nat.add(K.cells_in(k, s), 0n))
    case Con{S.Haul{+bs}, +rest}:
      +u = {D.Crew{parts, crossed(ms, 0n, zo)} : D.Crew}
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +f2 = {L.loaded(feeds, bs) : +List<G.Feed>}
      +m2 = {G.Plant{parts, f2, gauge} : G.Plant}
      +c = {K.cells_in(k, s) : Nat}
      +p = {Nat.mul(D.count(k), n) : Nat}
      +s2 = {L.after(m, S.Haul{bs}, s) : G.State}
      X.one_more(G.tick(m2, s), m2, k, u, c, p, S.ticks(rest), n, L.gained(~G.report, rest, m, s2),
        tick_in(k, parts, ms, zo, f2, gauge, s, g, Nat.add(c, p), n, A.le_refl(Nat.add(c, p)), l, ev, ck, tm, K.loaded_others(feeds, bs, D.goal(k), ne), fc, K.say_loaded(ms, parts, feeds, gauge, bs, W.cells_of(s), 0n, g, sy), kz,
          R.and_l(Z.quiet(parts, zo), Z.off_feeds(feeds, zo), az), Z.loaded_off(feeds, bs, zo, R.and_r(Z.quiet(parts, zo), Z.off_feeds(feeds, zo), az))),
        z => dry_ticks(rest, k, parts, ms, zo, feeds, gauge, s2, g, n, z, ev, ck, tm, ne,
          X.after_fine(s2, k, FF.step_fine(m, S.Haul{bs}, s, k, ck, tm, X.to_fine(s, k, fc))), W.say_step(ms, m, S.Haul{bs}, s, 0n, g, sy), keeps_step(m, S.Haul{bs}, s, zo, g, az, kz), az))

# What the start x must be for the counting, with at most u visits a tick outside the zone.
def Sound(x: G.Live, +k: FF.Orb, +g: Nat, +ms: +List<W.Mark>, +zo: Z.Zone, +u: Nat) -> Data:
  match x:
    case G.Live{G.Plant{+parts, +feeds, +gauge}, +s}:
      +cs = {W.cells_of(s) : +List<G.Cell>}
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      Yes(Bool.and(FF.all_timed(parts, k), Bool.and(K.others(feeds, D.goal(k)), Bool.and(FF.clean(cs, k), Bool.and(Nat.is_le(K.turns_in(D.Crew{parts, crossed(ms, 0n, zo)}, s), u),
        Bool.and(W.all_say(ms, m, cs, 0n, g), Bool.and(Z.keeps(cs, zo, g), Z.alone(m, zo))))))))

def sums(+rt: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: G.Live, +k: FF.Orb, +g: Nat, +ms: +List<W.Mark>, +zo: Z.Zone, +u: Nat, +sl: Yes(N.all_slow(gs)), +ev: Yes(O.even(k)), +ck: Yes(FF.clock(k)), +ok: Sound(x, k, g, ms, zo, u), h: L.sure_from(~G.report, rt, n, gs, x)) -> X.Fits(rt, n, k, u):
  match x:
    case G.Live{G.Plant{+parts, +feeds, +gauge}, +s}:
      (+c, f) = h
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +cs = {W.cells_of(s) : +List<G.Cell>}
      +a1 = {FF.all_timed(parts, k) : Bool}
      +a2 = {K.others(feeds, D.goal(k)) : Bool}
      +a3 = {FF.clean(cs, k) : Bool}
      +a4 = {Nat.is_le(K.turns_in(D.Crew{parts, crossed(ms, 0n, zo)}, s), u) : Bool}
      +a5 = {W.all_say(ms, m, cs, 0n, g) : Bool}
      +a6 = {Z.keeps(cs, zo, g) : Bool}
      +a7 = {Z.alone(m, zo) : Bool}
      +o2 = {R.and_r(a1, Bool.and(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))), ok) : Yes(Bool.and(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))))}
      +o3 = {R.and_r(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7)))), o2) : Yes(Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7)))))}
      +o4 = {R.and_r(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))), o3) : Yes(Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))}
      +o5 = {R.and_r(a4, Bool.and(a5, Bool.and(a6, a7)), o4) : Yes(Bool.and(a5, Bool.and(a6, a7)))}
      +o6 = {R.and_r(a5, Bool.and(a6, a7), o5) : Yes(Bool.and(a6, a7))}
      +c0 = {K.cells_in(k, s) : Nat}
      +de = {Rate.den(rt) : Nat}
      +p = {Nat.mul(D.count(k), u) : Nat}
      +e = {Nat.add(Nat.mul(de, Nat.mul(n, c0)), Nat.mul(D.ticks(k), c)) : Nat}
      +w = {N.flood(1n+e, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+e, N.ones(gs)) : {S.ticks(w) == 1n+e : Nat}}
      +got = {L.gained(~G.report, w, m, s) : Nat}
      +y = {A.le_of_covers(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, got)), c), f(w, N.fair(1n+e, gs, m, s, sl))) : Le(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, got)), c))}
      +z = {dry_ticks(w, k, parts, ms, zo, feeds, gauge, s, g, u, R.and_l(a4, Bool.and(a5, Bool.and(a6, a7)), o4), ev, ck, R.and_l(a1, Bool.and(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))))), ok),
        R.and_l(a2, Bool.and(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7)))), o2), R.and_l(a3, Bool.and(a4, Bool.and(a5, Bool.and(a6, a7))), o3), R.and_l(a5, Bool.and(a6, a7), o5), R.and_l(a6, a7, o6), R.and_r(a6, a7, o6)) :
        Le(Nat.mul(D.ticks(k), got), Nat.add(c0, Nat.mul(S.ticks(w), p)))}
      N.steady_le(Nat.mul(Rate.num(rt), D.ticks(k)), Nat.mul(de, Nat.mul(n, p)), e,
        (%t : Le(Nat.mul(Nat.mul(Rate.num(rt), D.ticks(k)), _), Nat.add(Nat.mul(Nat.mul(de, Nat.mul(n, p)), _), e)); X.long_run(Rate.num(rt), de, n, got, c, D.ticks(k), c0, S.ticks(w), p, y, z)))
