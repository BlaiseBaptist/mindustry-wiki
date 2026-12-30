# The visit of the unloader k itself: nothing moves and all stays as told, or coal or sand is on the outlet.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakStill.bend as R
import ./LeakTurns.bend as Z
import ./LeakOut.bend as F
import ./TapBill.bend as P
import ./TapStill.bend as D

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Next(y: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match y:
    case True{}:
      Z.Leak(0n, o, w)
    case False{}:
      D.Quiet(n, b, i, o, k, ps, js, xs, parts, w)

def Nexts(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  Sigma<&2, &2, Bool, x => Next(x, n, b, i, o, k, ps, js, xs, parts, w)>

def rests(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +e: Z.Same(cells, done, rest, sold, wrong, lost, a, parts, t, B.Lift{N.tmr(1n+n), M.Silicon{}, ps}), +hb: Yes(Nat.is_lt(n, 5n) || N.barren(ps, parts, cells, a)),
  +g: Y.Geared(M.Nominal{}, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ko: No(Nat.is_eq(a, o)), +sk: Yes(O.seated(V.cell(cells, a))),
  +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: P.Owed(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> D.Quiet(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +z = {O.head_clear(a, cells, done, rest, sold, wrong, lost, ok) : O.Clear(a, B.Work{cells, done, rest, sold, wrong, lost})}
  +o1 = {Q.head_one(a, cells, done, rest, sold, wrong, lost, z) : {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}}
  +o0 = {Z.clear_rest(a, cells, done, rest, sold, wrong, lost, z) : {V.cnt(rest, a) == 0n : Nat}}
  +c = {B.Lift{N.tmr(1n+n), M.Silicon{}, ps} : B.Cell}
  ((((U.bare_same(o, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), ba, Z.same_cell(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, o, ko)), W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, [a], o, uo)),
      (((1n+n, ((%Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}, e) : {V.cell(B.cells_of(_), a) == Some{c} : Maybe<&2, B.Cell>}
          V.get_same(cells, a, c, Z.seat_taken(V.cell(cells, a), sk))),
          (%Equal.sym(Nat, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), 0n, Equal.trans(Nat, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.cnt(rest, a), 0n, Z.same_todo(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, a), o0)) : {Nat.add(1n+n, _) == 1n+n : Nat}
            A.add_zero(1n+n)))), U.once_keep(Nat.is_eq(a, a), cells, done, rest, sold, wrong, lost, a, parts, t, a, {==}, sk, ok)),
        J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, o, ko, oo))),
    (Z.alives_turn(js, n, ps, cells, done, rest, sold, wrong, lost, a, parts, t, c, e, o1, o0, l, hb, pins, al), R.hollows_step(xs, cells, done, rest, sold, wrong, lost, a, parts, t, hx))),
    (P.owed_step(Nat.is_eq(a, i), cells, done, rest, sold, wrong, lost, a, parts, t, b, i, n, a, g, sd, {==}, R.once_todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}, ok), P.fits(js, i, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}, mi, pins, al), pd), U.sound_step(cells, done, rest, sold, wrong, lost, a, parts, t, g, sd)))

def ends(q: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +r: B.Moved, +er: {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}, h: N.Turn(q, n, o, ps, parts, a, B.Work{cells, done, rest, sold, wrong, lost}, r),
  +g: Y.Geared(M.Nominal{}, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ko: No(Nat.is_eq(a, o)), +sk: Yes(O.seated(V.cell(cells, a))),
  +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: P.Owed(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Next(q, n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      Z.leaves(cells, done, rest, sold, wrong, lost, a, parts, t, o, ko, oo, r, er, h)
    case False{}:
      (e, hb) = h
      rests(n, b, i, o, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, Equal.trans(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.settle(a, r), B.settle(a, B.Moved{B.Lift{N.tmr(1n+n), M.Silicon{}, ps}, B.Work{cells, done, rest, sold, wrong, lost}}), er,
        Equal.cong(B.Moved, B.Work, x => B.settle(a, x), r, B.Moved{B.Lift{N.tmr(1n+n), M.Silicon{}, ps}, B.Work{cells, done, rest, sold, wrong, lost}}, e)), hb, g, mi, pins, l, ko, sk, ba, uo, ok, oo, al, hx, pd, sd)

def ended(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +r: B.Moved, +er: {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}, h: N.Turned(n, o, ps, parts, a, B.Work{cells, done, rest, sold, wrong, lost}, r),
  +g: Y.Geared(M.Nominal{}, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ko: No(Nat.is_eq(a, o)), +sk: Yes(O.seated(V.cell(cells, a))),
  +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: P.Owed(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Nexts(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+q, x) = h
  (q, ends(q, n, b, i, o, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, r, er, x, g, mi, pins, l, ko, sk, ba, uo, ok, oo, al, hx, pd, sd))

def own_turn(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +u: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +pk: {List.get(&2, B.Part, parts, a) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>},
  +ck: {V.cell(cells, a) == Some{B.Lift{N.tmr(u), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}, +cu: {Nat.add(u, J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost})) == 1n+n : Nat}, +ln: No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n)), +pl: R.Places(ps, i, o, rot, ud, js, xs, parts),
  +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +co: {V.cell(cells, o) == K.mouth_cell(nap) : Maybe<&2, B.Cell>},
  +g: Y.Geared(M.Nominal{}, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ko: No(Nat.is_eq(a, o)),
  +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: P.Owed(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Nexts(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +un = {Z.clock_now(n, u, (%Q.head_one(a, cells, done, rest, sold, wrong, lost, O.head_clear(a, cells, done, rest, sold, wrong, lost, ok)) : {Nat.add(u, _) == 1n+n : Nat}
    cu)) : {u == n : Nat}}
  +cn = {(%un : {V.cell(cells, a) == Some{B.Lift{N.tmr(_), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}
    ck) : {V.cell(cells, a) == Some{B.Lift{N.tmr(n), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}}
  +r = {B.update(Some{B.Lifter{None{}, 11, 60}}, B.Lift{N.tmr(n), M.Silicon{}, ps}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) : B.Moved}
  ended(n, b, i, o, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, r,
    (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{B.Lift{N.tmr(n), M.Silicon{}, ps}}, cn) : {B.visit(_, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), Some{B.Lifter{None{}, 11, 60}}, pk) : {B.visit(Some{B.Lift{N.tmr(n), M.Silicon{}, ps}}, _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}
      {==}),
    N.k_turn(n, parts, t, o, rot, ud, v, nap, a, ps, B.Work{cells, done, rest, sold, wrong, lost}, (eo, co), D.lined(ps, i, o, rot, ud, n, a, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}, (mi, ((pins, al), hx)), pl), ln),
    g, mi, pins, l, ko, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{B.Lift{N.tmr(n), M.Silicon{}, ps}}, cn) : Yes(O.seated(_))
      {==}), (nap, co), uo, ok, oo, al, hx, pd, sd)

def own_visit(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, f: D.Frame(i, o, rot, ud, v, a, ps, js, xs, parts), h: D.Quiet(n, b, i, o, a, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Nexts(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (f1, f2) = f
  (f3, eo) = f1
  (mi, ho) = f3
  (f5, f6) = f2
  (f7, f8) = f5
  (g, pk) = f7
  (pins, pl) = f8
  (f9, ko) = f6
  (l, ln) = f9
  (h1, bi) = h
  (h2, ar) = h1
  (st, tu) = h2
  (ba, uo) = st
  (nap, co) = ba
  (t1, oo) = tu
  (ck, ok) = t1
  (u, ck2) = ck
  (cc, cu) = ck2
  (al, hx) = ar
  (pd, sd) = bi
  own_turn(n, b, i, o, rot, ud, v, nap, u, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, pk, cc, cu, ln, pl, eo, co, g, mi, pins, l, ko, uo, ok, oo, al, hx, pd, sd)

def any_visit(q: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +e: {Nat.is_eq(a, k) == q : Bool}, +f: D.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +h: D.Quiet(n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Nexts(n, b, i, o, k, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n1 = {M.nat_sound(a, k, e) : {a == k : Nat}}
      +n2 = {Equal.sym(Nat, a, k, n1) : {k == a : Nat}}
      %n1 : Nexts(n, b, i, o, _, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      own_visit(n, b, i, o, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, (%n2 : D.Frame(i, o, rot, ud, v, _, ps, js, xs, parts)
        f), (%n2 : D.Quiet(n, b, i, o, _, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h))
    case False{}:
      (False{}, D.quiet_other(n, b, i, o, k, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, e, f, h))

# ---- The whole round ----

def Round(y: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match y:
    case True{}:
      F.Looses(0n, o, w)
    case False{}:
      D.Quiet(n, b, i, o, k, ps, js, xs, parts, w)

def Rounds(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  Sigma<&2, &2, Bool, y => Round(y, n, b, i, o, k, ps, js, xs, parts, w)>

def round_loose(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, h: M.Both(F.Looses(0n, o, w), F.Over(w))) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, w), F.Over(w)):
  (p, q) = h
  ((True{}, p), q)

def run_next(y: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +t: B.Tick, +fuel: Nat, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +w: B.Work,
  h: Next(y, n, b, i, o, k, ps, js, xs, parts, w), next: D.Quiet(n, b, i, o, k, ps, js, xs, parts, w) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), F.Over(B.run(fuel, parts, t, w)))) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), F.Over(B.run(fuel, parts, t, w))):
  match y:
    case True{}:
      round_loose(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w), F.run_loose(fuel, 0n, o, rot, ud, v, parts, t, eo, es, w, (False{}, h)))
    case False{}:
      next(h)

def run_calm2(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +t: B.Tick, +fuel: Nat, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +w: B.Work,
  h: Nexts(n, b, i, o, k, ps, js, xs, parts, w), next: D.Quiet(n, b, i, o, k, ps, js, xs, parts, w) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), F.Over(B.run(fuel, parts, t, w)))) -> M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), F.Over(B.run(fuel, parts, t, w))):
  (y, x) = h
  run_next(y, n, b, i, o, k, ps, js, xs, rot, ud, v, parts, t, fuel, eo, es, w, x, next)

def run_calm(fuel: Nat, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +t: B.Tick, +f: D.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, w: B.Work, h: D.Quiet(n, b, i, o, k, ps, js, xs, parts, w)) ->
    M.Both(Rounds(n, b, i, o, k, ps, js, xs, parts, B.run(fuel, parts, t, w)), F.Over(B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ((False{}, h), V.or_r(lost || wrong, True{}, {==}))
    case 0n B.Work{+cells, +done, Con{+a, +rest}, +sold, +wrong, +lost}:
      ((True{}, (True{}, {==})), {==})
    case 1n+g B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ((False{}, h), V.or_r(lost || wrong, True{}, {==}))
    case 1n++g B.Work{+cells, +done, Con{+a, +rest}, +sold, +wrong, +lost}:
      run_calm2(n, b, i, o, k, ps, js, xs, rot, ud, v, parts, t, g, eo, es, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), any_visit(Nat.is_eq(a, k), n, b, i, o, k, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, {==}, f, h), x => run_calm(g, n, b, i, o, k, ps, js, xs, rot, ud, v, parts, t, f, eo, es, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), x))
