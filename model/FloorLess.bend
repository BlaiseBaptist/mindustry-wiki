import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlow.bend as O
import ./FloorHand.bend as H
import ./FloorKind.bend as KD
import ./FloorLift.bend as V
import ./FloorMade.bend as D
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
import ./Rate.bend as Rate

# As FloorTick, for a print with one machine (or some) that makes nothing: its mark
# is taken away (less), and what each visit counts is given (visit_paid) instead of
# read off the marks.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The marks without one ----

def less(ms: +List<W.Mark>, i: Nat) -> +List<W.Mark>:
  match ms i:
    case Nil{} i:
      Nil{}
    case Con{a, r} 0n:
      W.Lone{} <> r
    case Con{a, r} 1n+p:
      a <> less(r, p)

def less_none(ms: +List<W.Mark>, i: Nat, +l: Yes(Nat.is_lt(i, W.count(ms)))) -> {D.nth_mark(less(ms, i), i) == 0n : Nat}:
  match ms i:
    case Nil{} +i:
      Empty.absurd({1n == 0n : Nat}, A.lt_not_le(i, 0n, l, A.zero_le(i)))
    case Con{a, r} 0n:
      {==}
    case Con{a, r} 1n+p:
      less_none(r, p, l)

def less_other(ms: +List<W.Mark>, i: Nat, j: Nat, n: Yes(Bool.not(Nat.is_eq(j, i)))) -> {D.nth_mark(less(ms, i), j) == D.nth_mark(ms, j) : Nat}:
  match ms i j:
    case Nil{} i j:
      {==}
    case Con{a, r} 0n 0n:
      Empty.absurd({0n == W.one(a) : Nat}, M.clash(n))
    case Con{a, r} 0n 1n+q:
      {==}
    case Con{a, r} 1n+p 0n:
      {==}
    case Con{a, r} 1n+p 1n+q:
      less_other(r, p, q, n)

# ---- Each is visited once a tick ----

def mdrop(k: Nat, ms: +List<W.Mark>) -> +List<W.Mark>:
  match k ms:
    case 0n ms:
      ms
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{a, r}:
      mdrop(p, r)

def mtail(ms: +List<W.Mark>) -> +List<W.Mark>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{a, r}:
      r

def mdrop_tail(k: Nat, ms: +List<W.Mark>) -> {mdrop(1n+k, ms) == mtail(mdrop(k, ms)) : +List<W.Mark>}:
  match k ms:
    case 0n Nil{}:
      {==}
    case 0n Con{a, r}:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{a, r}:
      mdrop_tail(p, r)

def mdrop_get(k: Nat, ms: +List<W.Mark>) -> {D.nth_mark(ms, k) == D.nth_mark(mdrop(k, ms), 0n) : Nat}:
  match k ms:
    case 0n ms:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{a, r}:
      mdrop_get(p, r)

def worth_le(b: Bool, +n: Nat) -> Le(D.worth(b, n), n):
  match b:
    case True{}:
      A.zero_le(n)
    case False{}:
      A.le_refl(n)

def cons_turns(b: Bool, +u: D.Crew, +i: Nat, +js: +List<Nat>) -> Le(D.turns(u, B.cons_nat(b, i, js)), Nat.add(D.turn_of(u, i), D.turns(u, js))):
  match b:
    case True{}:
      A.le_refl(D.turns(u, i <> js))
    case False{}:
      A.le_add_l(D.turn_of(u, i), D.turns(u, js))

# As FloorFlood.order_turns, for any marks, one a place.
def order_turns(qs: +List<G.Tile>, +i: Nat, +parts: +List<G.Part>, +ms: +List<W.Mark>, xs: +List<W.Mark>, +e: {mdrop(i, ms) == xs : +List<W.Mark>}, +l: Le(G.tlen(qs), W.count(xs))) -> Le(D.turns(D.Crew{parts, ms}, G.order(qs, i)), W.mays(xs)):
  match qs xs:
    case Nil{} +xs:
      A.zero_le(W.mays(xs))
    case Con{t, rest} Nil{}:
      Empty.absurd(Le(D.turns(D.Crew{parts, ms}, G.order(t <> rest, i)), 0n), M.clash(l))
    case Con{+t, +rest} Con{+a, +r}:
      +u = {D.Crew{parts, ms} : D.Crew}
      +js = {G.order(rest, 1n+i) : +List<Nat>}
      +q = {Equal.trans(Nat, D.nth_mark(ms, i), D.nth_mark(mdrop(i, ms), 0n), W.one(a), mdrop_get(i, ms), Equal.cong(+List<W.Mark>, Nat, z => D.nth_mark(z, 0n), mdrop(i, ms), a <> r, e)) : {D.nth_mark(ms, i) == W.one(a) : Nat}}
      +h = {(%q : Le(D.turn_of(u, i), _); worth_le(D.is_track(List.get(&2, G.Part, parts, i)), D.nth_mark(ms, i))) : Le(D.turn_of(u, i), W.one(a))}
      A.le_trans(D.turns(u, B.cons_nat(G.updates(G.block_of(t)), i, js)), Nat.add(D.turn_of(u, i), D.turns(u, js)), Nat.add(W.one(a), W.mays(r)),
        cons_turns(G.updates(G.block_of(t)), u, i, js),
        A.add_le_add(D.turn_of(u, i), W.one(a), D.turns(u, js), W.mays(r), h,
          order_turns(rest, 1n+i, parts, ms, r, Equal.trans(+List<W.Mark>, mdrop(1n+i, ms), mtail(mdrop(i, ms)), r, mdrop_tail(i, ms), Equal.cong(+List<W.Mark>, +List<W.Mark>, z => mtail(z), mdrop(i, ms), a <> r, e)), l)))

# ---- A visit ----

def PaidAt(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +n: Nat, +k: FF.Orb) -> Data:
  match cell:
    case None{}:
      Unit
    case Some{+c}:
      Yes(V.pays_at(part, c, n, k))

# What a visit of the cell c at i needs, from the state before it.
def visit_paid(+k: FF.Orb, +parts: +List<G.Part>, +ms: +List<W.Mark>, +b: Nat, +n: Nat, +t: B.Tick, +i: Nat, cell: Maybe<&2, G.Cell>, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {List.get(&2, G.Cell, cells, i) == cell : Maybe<&2, G.Cell>}, +y: K.In(k, D.Crew{parts, ms}, None{}, b, n, G.Work{cells, done, i <> r, sold, wrong, lost}, 0n),
  +ev: Yes(O.even(k)), +tm: Yes(FF.all_timed(parts, k)), +fc: Yes(FF.clean(cells, k)), +pw: PaidAt(cell, List.get(&2, G.Part, parts, i), Nat.mul(D.count(k), D.worth(D.is_track(List.get(&2, G.Part, parts, i)), D.nth_mark(ms, i))), k)) ->
    K.In(k, D.Crew{parts, ms}, None{}, b, n, G.visit(cell, List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, wrong, lost}), 0n):
  match cell:
    case None{}:
      +u = {D.Crew{parts, ms} : D.Crew}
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
      +u = {D.Crew{parts, ms} : D.Crew}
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
          pw, e),
        A.le_trans(Nat.add(ti, n1), Nat.add(dn, Nat.add(ti, td)), n, U.plain([dn, ti, td], U.P{U.V{1n}, U.P{U.V{0n}, U.V{2n}}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, {==}), y2))

# What a visit of the block at j counts, by the marks ms.
def cost(+parts: +List<G.Part>, +k: FF.Orb, +j: Nat, +v: Nat) -> Nat:
  Nat.mul(D.count(k), D.worth(D.is_track(List.get(&2, G.Part, parts, j)), v))

def paid_mark(cell: Maybe<&2, G.Cell>, +j: Nat, +parts: +List<G.Part>, +ms: +List<W.Mark>, +cs: +List<G.Cell>, +m: G.Plant, +g: Nat, +k: FF.Orb, +e: {List.get(&2, G.Cell, cs, j) == cell : Maybe<&2, G.Cell>}, +sy: Yes(W.all_say(ms, m, cs, 0n, g))) ->
    PaidAt(cell, List.get(&2, G.Part, parts, j), cost(parts, k, j, D.nth_mark(ms, j)), k):
  match cell:
    case None{}:
      Unit{}
    case Some{+c}:
      K.part_pays(List.get(&2, G.Part, parts, j), c, D.count(k), D.nth_mark(ms, j), k, K.nth_pays(ms, j, 0n, m, cs, j, g, c, k, A.add_zero(j), e, sy))

# The mark still tells what a visit counts, but for the one taken away.
def paid_other(b: Bool, +j: Nat, +i: Nat, +parts: +List<G.Part>, +ms: +List<W.Mark>, +cs: +List<G.Cell>, +cell: Maybe<&2, G.Cell>, +m: G.Plant, +g: Nat, +k: FF.Orb, +e: {List.get(&2, G.Cell, cs, j) == cell : Maybe<&2, G.Cell>}, +ne: {Nat.is_eq(j, i) == b : Bool},
    +sy: Yes(W.all_say(ms, m, cs, 0n, g)), z: Yes(b) -> PaidAt(cell, List.get(&2, G.Part, parts, j), cost(parts, k, j, D.nth_mark(less(ms, i), j)), k)) ->
    PaidAt(cell, List.get(&2, G.Part, parts, j), cost(parts, k, j, D.nth_mark(less(ms, i), j)), k):
  match b:
    case True{}:
      z({==})
    case False{}:
      %Equal.sym(Nat, D.nth_mark(less(ms, i), j), D.nth_mark(ms, j), less_other(ms, i, j, (%Equal.sym(Bool, Nat.is_eq(j, i), False{}, ne) : Yes(Bool.not(_)); {==}))) :
        PaidAt(cell, List.get(&2, G.Part, parts, j), cost(parts, k, j, _), k)
      paid_mark(cell, j, parts, ms, cs, m, g, k, e, sy)

# A machine that lacks something counts nothing.
def poor_paid(part: Maybe<&2, G.Part>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +n: Nat, +k: FF.Orb, y: Yes(Bool.not(G.affords(held, G.needs_of(m))))) -> Yes(V.pays_at(part, G.Craft{m, held, p, turn}, n, k)):
  match part:
    case Some{G.Oven{powered, late, gain, full, near}}:
      T.or_l(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(n, D.count(k)), y)
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def other_paid(part: Maybe<&2, G.Part>, c: G.Cell, +n: Nat, +k: FF.Orb, y: Yes(KD.bare(c))) -> Yes(V.pays_at(part, c, n, k)):
  match part:
    case Some{G.Oven{powered, late, gain, full, near}}:
      K.bare_pays(c, n, k, y)
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}
