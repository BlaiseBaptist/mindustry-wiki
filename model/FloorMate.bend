import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorDoom.bend as X
import ./FloorFine.bend as FF
import ./FloorMore.bend as F
import ./FloorMove.bend as V
import ./FloorPace.bend as P
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as Si
import ./FloorSlow.bend as Z
import ./FloorTouch.bend as T
import ./FloorTurns.bend as Tu
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# A MACHINE BESIDE THE HUNGRY UNLOADER, visit by visit: it holds no product, and its
# progress stays within FloorPace.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# n, a, rk: as in FloorPace.
def good(+m: G.Maker, +held: +List<Nat>, +p: U32, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat) -> Bool:
  Bool.and(Bool.and(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk))), Bool.and(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p)))

def mate(c: Maybe<&2, G.Cell>, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat) -> Bool:
  match c:
    case Some{G.Craft{+m, +held, +p, turn}}:
      good(m, held, p, mk, go, n, a, rk)
    case o:
      False{}

# What the recipe must be like.
def fair_maker(+mk: G.Maker, +go: Nat) -> Bool:
  Bool.and(Nat.is_eq(G.makes_of(mk), go), Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(mk), go))), Nat.is_le(2n, Z.all(G.needs_of(mk)))))

def oven_ok(p: Maybe<&2, G.Part>, +whole: U32) -> Bool:
  match p:
    case Some{G.Oven{powered, late, gain, +full, near}}:
      Bool.and(U32.is_eq(gain, 1), Z.brisk(9n, full, whole))
    case o:
      False{}


def join4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, x: Yes(a), y: Yes(b), z: Yes(c), w: Yes(d)) -> Yes(Bool.and(Bool.and(a, b), Bool.and(c, d))):
  R.and_i(Bool.and(a, b), Bool.and(c, d), R.and_i(a, b, x, y), R.and_i(c, d, z, w))

def covers_self(held: +List<Nat>) -> Yes(F.covers(held, held)):
  match held:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      R.and_i(Nat.is_le(x, x), F.covers(r, r), A.le_refl(x), covers_self(r))

# ---- Visits elsewhere ----

# old: what it has at least. rk2 is the risk afterwards.
def watched(c: Maybe<&2, G.Cell>, +j: Nat, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat, +rk2: Nat, +s: Nat, +old: +List<Nat>, +p: U32, +ln: Yes(Z.same_len(old, G.needs_of(mk))), +l: Le(Nat.add(rk2, s), Nat.add(rk, Z.all(old))), +u: Yes(P.pace(n, a, rk, s, p)),
  +y: Yes(F.holds_at(c, F.Watch{j, mk, old, p, go}))) -> Yes(mate(c, mk, go, n, a, rk2)):
  match c:
    case Some{G.Craft{+m, +held, +q, turn}}:
      +b1 = {Bool.and(L.same_maker(m, mk), Bool.not(G.needed(G.nth0(G.needs_of(m), go)))) : Bool}
      +b2 = {U32.is_eq(q, p) : Bool}
      +b3 = {F.covers(held, old) : Bool}
      +b4 = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +y2 = {R.and_r(b1, Bool.and(b2, Bool.and(b3, b4)), y) : Yes(Bool.and(b2, Bool.and(b3, b4)))}
      +y3 = {R.and_r(b2, Bool.and(b3, b4), y2) : Yes(Bool.and(b3, b4))}
      +cv = {R.and_l(b3, b4, y3) : Yes(F.covers(held, old))}
      join4(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk)), Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk2, Z.all(held), q), R.and_l(L.same_maker(m, mk), Bool.not(G.needed(G.nth0(G.needs_of(m), go))), R.and_l(b1, Bool.and(b2, Bool.and(b3, b4)), y)), Z.len_covers(held, old, G.needs_of(mk), cv, ln), R.and_r(b3, b4, y3),
        (%Equal.sym(U32, q, p, M.u32_sound(q, p, R.and_l(b2, Bool.and(b3, b4), y2))) : Yes(P.pace(n, a, rk2, Z.all(held), _));
          P.pace_on(n, a, rk, rk2, s, Z.all(held), p, A.le_trans(Nat.add(rk2, s), Nat.add(rk, Z.all(old)), Nat.add(rk, Z.all(held)), l, A.add_le_add_l(rk, Z.all(old), Z.all(held), Z.all_covers(held, old, cv))), u)))
    case None{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Yes(False{}), M.clash(y))

def watching(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +j: Nat, +w: G.Work, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat, +fm: Yes(fair_maker(mk, go)), +ec: {V.look(w, j) == Some{G.Craft{m, held, p, turn}} : Maybe<&2, G.Cell>}, +y: Yes(good(m, held, p, mk, go, n, a, rk))) -> F.Fit(w, F.Watch{j, mk, held, p, go}):
  +ab = {Bool.and(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk))) : Bool}
  +cd = {Bool.and(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p)) : Bool}
  +sm = {R.and_l(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk)), R.and_l(ab, cd, y)) : Yes(L.same_maker(m, mk))}
  +f1 = {Nat.is_eq(G.makes_of(mk), go) : Bool}
  +f2 = {Bool.not(G.needed(G.nth0(G.needs_of(mk), go))) : Bool}
  +f3 = {Nat.is_le(2n, Z.all(G.needs_of(mk))) : Bool}
  +nn = {(%Equal.sym(G.Maker, m, mk, Si.maker_sound(m, mk, sm)) : Yes(Bool.not(G.needed(G.nth0(G.needs_of(_), go)))); R.and_l(f2, f3, R.and_r(f1, Bool.and(f2, f3), fm))) : Yes(Bool.not(G.needed(G.nth0(G.needs_of(m), go))))}
  %Equal.sym(Maybe<&2, G.Cell>, V.look(w, j), Some{G.Craft{m, held, p, turn}}, ec) : Yes(F.holds_at(_, F.Watch{j, mk, held, p, go}))
  R.and_i(Bool.and(L.same_maker(m, mk), Bool.not(G.needed(G.nth0(G.needs_of(m), go)))), Bool.and(U32.is_eq(p, p), Bool.and(F.covers(held, held), Nat.is_eq(G.nth0(held, go), 0n))), R.and_i(L.same_maker(m, mk), Bool.not(G.needed(G.nth0(G.needs_of(m), go))), sm, nn),
    R.and_i(U32.is_eq(p, p), Bool.and(F.covers(held, held), Nat.is_eq(G.nth0(held, go), 0n)), M.u32_same(p), R.and_i(F.covers(held, held), Nat.is_eq(G.nth0(held, go), 0n), covers_self(held), R.and_l(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p), R.and_r(ab, cd, y)))))

# The visit of a block that is no unloader.
def mate_other(c: Maybe<&2, G.Cell>, +j: Nat, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat, +fm: Yes(fair_maker(mk, go)), +parts: +List<G.Part>, +t: B.Tick, +y: Nat, +cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +w: G.Work,
  +nl: Yes(Bool.not(F.is_lift(part))), +ne: Yes(Bool.not(Nat.is_eq(y, j))), +ec: {V.look(w, j) == c : Maybe<&2, G.Cell>}, +u: Yes(mate(c, mk, go, n, a, rk))) -> Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      +ab = {Bool.and(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk))) : Bool}
      +cd = {Bool.and(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p)) : Bool}
      watched(V.look(G.visit(cell, part, parts, t, y, w), j), j, mk, go, n, a, rk, rk, Z.all(held), held, p, R.and_r(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk)), R.and_l(ab, cd, u)), A.le_refl(Nat.add(rk, Z.all(held))), R.and_r(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p), R.and_r(ab, cd, u)),
        F.visit_ok(cell, part, parts, t, y, w, F.Watch{j, mk, held, p, go}, nl, ne, watching(m, held, p, turn, j, w, mk, go, n, a, rk, fm, ec, u)))
    case None{}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Still{}}:
      Empty.absurd(Yes(mate(V.look(G.visit(cell, part, parts, t, y, w), j), mk, go, n, a, rk)), M.clash(u))

# The deliveries before the visits.
def mate_pour(c: Maybe<&2, G.Cell>, +j: Nat, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat, +fm: Yes(fair_maker(mk, go)), +feeds: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour,
  +ec: {V.look(G.work_of(acc), j) == c : Maybe<&2, G.Cell>}, +u: Yes(mate(c, mk, go, n, a, rk))) -> Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      +ab = {Bool.and(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk))) : Bool}
      +cd = {Bool.and(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p)) : Bool}
      watched(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), j, mk, go, n, a, rk, rk, Z.all(held), held, p, R.and_r(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk)), R.and_l(ab, cd, u)), A.le_refl(Nat.add(rk, Z.all(held))), R.and_r(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p), R.and_r(ab, cd, u)),
        F.pour_ok(feeds, parts, t, levels, acc, F.Watch{j, mk, held, p, go}, watching(m, held, p, turn, j, G.work_of(acc), mk, go, n, a, rk, fm, ec, u)))
    case None{}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))
    case Some{G.Still{}}:
      Empty.absurd(Yes(mate(V.look(G.work_of(G.pour(feeds, parts, t, levels, acc)), j), mk, go, n, a, rk)), M.clash(u))

# ---- Its own visit ----

def works_stock(b: Bool, +x: Bool, +held: +List<Nat>, +ns: +List<Nat>, +ln: Yes(Z.same_len(held, ns)), +two: Le(2n, Z.all(ns)), +q: {Bool.and(x, G.affords(held, ns)) == b : Bool}) -> Yes(Bool.or(Bool.not(b), Nat.is_le(2n, Z.all(held)))):
  match b:
    case True{}:
      A.le_trans(2n, Z.all(ns), Z.all(held), two, Z.all_needs(held, ns, ln, R.and_r(x, G.affords(held, ns), q)))
    case False{}:
      {==}

# Afterwards: it, and the turns of the tick.
def Owned(+v: G.Work, +j: Nat, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat, +done: +List<Nat>, +r: +List<Nat>) -> Data:
  M.Both(Yes(mate(V.look(v, j), mk, go, n, a, rk)), M.Both({X.done_of(v) == j <> done : +List<Nat>}, {X.todo_of(v) == r : +List<Nat>}))

def mate_own(part: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +j: Nat, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat, +fm: Yes(fair_maker(mk, go)), +parts: +List<G.Part>, +t: B.Tick, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +bw: Bool, +bl2: Bool,
  +ov: Yes(oven_ok(part, G.whole_of(mk))), +la: Le(a, 1n), +lr: Le(rk, 1n), +ec: {List.get(&2, G.Cell, cells, j) == c : Maybe<&2, G.Cell>}, +u: Yes(mate(c, mk, go, n, a, rk))) -> Owned(G.visit(c, part, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r):
  match part c:
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Craft{+m, +held, +p, +turn}}:
      +ab = {Bool.and(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk))) : Bool}
      +cd = {Bool.and(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p)) : Bool}
      +sm = {R.and_l(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk)), R.and_l(ab, cd, u)) : Yes(L.same_maker(m, mk))}
      +em = {Si.maker_sound(m, mk, sm) : {m == mk : G.Maker}}
      +ln = {R.and_r(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk)), R.and_l(ab, cd, u)) : Yes(Z.same_len(held, G.needs_of(mk)))}
      +pc = {R.and_r(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p), R.and_r(ab, cd, u)) : Yes(P.pace(n, a, rk, Z.all(held), p))}
      +zz = {R.and_l(Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, a, rk, Z.all(held), p), R.and_r(ab, cd, u)) : Yes(Nat.is_eq(G.nth0(held, go), 0n))}
      +f1 = {Nat.is_eq(G.makes_of(mk), go) : Bool}
      +f2 = {Bool.not(G.needed(G.nth0(G.needs_of(mk), go))) : Bool}
      +f3 = {Nat.is_le(2n, Z.all(G.needs_of(mk))) : Bool}
      +whole = {G.whole_of(mk) : U32}
      +br = {R.and_r(U32.is_eq(gain, 1), Z.brisk(9n, full, whole), ov) : Yes(Z.brisk(9n, full, whole))}
      +b = {Z.works(powered, late, t, m, held) : Bool}
      +e1 = {U32.is_lt(FF.next(p), full) : Bool}
      +e2 = {U32.is_eq(M.lower(FF.next(p), whole), FF.next(p)) : Bool}
      +bk = {Z.brisk_at(8n, full, whole, p, P.pace_near(n, a, la, rk, Z.all(held), p, pc), P.brisk_to(8n, 9n, full, whole, {==}, br)) : Yes(Bool.and(Bool.and(e1, e2), FF.among(9n, FF.next(p))))}
      +bl = {R.and_l(Bool.and(e1, e2), FF.among(9n, FF.next(p)), bk) : Yes(Bool.and(e1, e2))}
      +nc = {G.Craft{m, held, Z.went(b, p), turn} : G.Cell}
      +up = {Z.turn_slow(powered, late, full, near, m, held, p, turn, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}, R.and_l(e1, e2, bl), (%Equal.sym(G.Maker, m, mk, em) : {M.lower(FF.next(p), G.whole_of(_)) == FF.next(p) : U32}; M.u32_sound(M.lower(FF.next(p), whole), FF.next(p), R.and_r(e1, e2, bl))),
        (%Equal.sym(G.Maker, m, mk, em) : Yes(Nat.is_eq(G.nth0(held, G.makes_of(_)), 0n)); (%Equal.sym(Nat, G.makes_of(mk), go, A.eq_of_is_eq(G.makes_of(mk), go, R.and_l(f1, Bool.and(f2, f3), fm))) : Yes(Nat.is_eq(G.nth0(held, _), 0n)); zz))) :
        {G.update(Some{G.Oven{powered, late, 1, full, near}}, G.Craft{m, held, p, turn}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}) == G.Moved{nc, G.Work{cells, done, r, sold, bw, bl2}} : G.Moved}}
      %Equal.sym(U32, gain, 1, M.u32_sound(gain, 1, R.and_l(U32.is_eq(gain, 1), Z.brisk(9n, full, whole), ov))) : Owned(G.settle(j, G.update(Some{G.Oven{powered, late, _, full, near}}, G.Craft{m, held, p, turn}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2})), j, mk, go, n, 1n+a, rk, done, r)
      %Equal.sym(G.Moved, G.update(Some{G.Oven{powered, late, 1, full, near}}, G.Craft{m, held, p, turn}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), G.Moved{nc, G.Work{cells, done, r, sold, bw, bl2}}, up) : Owned(G.settle(j, _), j, mk, go, n, 1n+a, rk, done, r)
      ((%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, j, nc), j), Some{nc}, V.get_same(cells, j, nc, (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, j), Some{G.Craft{m, held, p, turn}}, ec) : Yes(G.taken(_)); {==}))) : Yes(mate(_, mk, go, n, 1n+a, rk));
      join4(L.same_maker(m, mk), Z.same_len(held, G.needs_of(mk)), Nat.is_eq(G.nth0(held, go), 0n), P.pace(n, 1n+a, rk, Z.all(held), Z.went(b, p)), sm, ln, zz,
        P.pace_own(b, n, a, la, rk, Z.all(held), full, whole, p, lr, br, works_stock(b, Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), held, G.needs_of(m), (%Equal.sym(G.Maker, m, mk, em) : Yes(Z.same_len(held, G.needs_of(_))); ln), (%Equal.sym(G.Maker, m, mk, em) : Le(2n, Z.all(G.needs_of(_))); R.and_r(f2, f3, R.and_r(f1, Bool.and(f2, f3), fm))), {==}), pc))), ({==}, {==}))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} None{}:
      Empty.absurd(Owned(G.visit(None{}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Owned(G.visit(Some{G.Belt{load, low, nap}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Owned(G.visit(Some{G.Held{it, fr, gt, ag, ts}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Owned(G.visit(Some{G.Lanes{sn, e1, n1, w1, s1}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Owned(G.visit(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Owned(G.visit(Some{G.Flips{e1, n1, w1, s1}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Owned(G.visit(Some{G.Lift{tm, ls, pp}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Owned(G.visit(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Still{}}:
      Empty.absurd(Owned(G.visit(Some{G.Still{}}, Some{G.Oven{powered, late, gain, full, near}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(u))
    case None{} +c:
      Empty.absurd(Owned(G.visit(c, None{}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Track{sp, ar, ro, fr, al}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Hub{nr}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Cross{nr}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Span{ph, pw, tt, op, nr}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Gate{kd, it, nr}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Lifter{it, ks, gr, un, fu}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Stack{dk, fr, nr}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Sink{gl}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
    case Some{G.Fixed{}} +c:
      Empty.absurd(Owned(G.visit(c, Some{G.Fixed{}}, parts, t, j, G.Work{cells, done, r, sold, bw, bl2}), j, mk, go, n, 1n+a, rk, done, r), M.clash(ov))
