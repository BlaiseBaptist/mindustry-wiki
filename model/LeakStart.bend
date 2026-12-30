# LeakSetup.Given is the quiet state before the first tick.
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
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakStill.bend as R
import ./LeakPour.bend as E
import ./LeakSetup.bend as X
import ./LeakDay.bend as D

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def first_once(+x: Nat, +c: B.Cell, +cells: +List<B.Cell>, +order: +List<Nat>, +ec: {V.cell(cells, x) == Some{c} : Maybe<&2, B.Cell>}, +eo: {V.cnt(order, x) == 1n : Nat}, +aw: {M.ones(B.asleep(Some{c})) == 0n : Nat}) -> O.Once(x, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  %Equal.sym(Nat, V.cnt(order, x), 1n, eo) : {Nat.add(_, V.nap(cells, x)) == 1n : Nat}
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, x), Some{c}, ec) : {1n+M.ones(B.asleep(_)) == 1n : Nat}
  Equal.cong(Nat, Nat, z => 1n+z, M.ones(B.asleep(Some{c})), 0n, aw)

def val_0() -> {T.val(0) == 0n : Nat}:
  {==}

def val_none(+t: U32, +e: {t == 0 : U32}) -> {T.val(t) == 0n : Nat}:
  %Equal.sym(U32, t, 0, e) : {T.val(_) == 0n : Nat}
  val_0()

def new_timer(+c: Maybe<&2, B.Cell>, +last: M.Item, +near: +List<B.Partner>, +ec: {c == Some{B.Lift{0, last, near}} : Maybe<&2, B.Cell>}) -> {L.timer_of(c) == 0 : U32}:
  %Equal.sym(Maybe<&2, B.Cell>, c, Some{B.Lift{0, last, near}}, ec) : {L.timer_of(_) == 0 : U32}
  {==}

def new_clock(+c: Maybe<&2, B.Cell>, +last: M.Item, +near: +List<B.Partner>, +ec: {c == Some{B.Lift{0, last, near}} : Maybe<&2, B.Cell>}) -> {J.clock(c) == 0n : Nat}:
  val_none(L.timer_of(c), new_timer(c, last, near, ec))

def none_le(+a: Nat, +b: Nat, +e: {a == 0n : Nat}) -> T.Le(a, b):
  %Equal.sym(Nat, a, 0n, e) : T.Le(_, b)
  A.zero_le(b)

def first_lift(+u: Nat, +last: M.Item, +near: +List<B.Partner>, +cells: +List<B.Cell>, +order: +List<Nat>, +ec: {V.cell(cells, u) == Some{B.Lift{0, last, near}} : Maybe<&2, B.Cell>}, +eo: {V.cnt(order, u) == 1n : Nat}) -> J.Lift(u, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  ((%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, u), Some{B.Lift{0, last, near}}, ec) : Yes(V.lifts(_))
      {==}),
    (none_le(J.clock(V.cell(cells, u)), 60n, new_clock(V.cell(cells, u), last, near, ec)), first_once(u, B.Lift{0, last, near}, cells, order, ec, eo, {==})))

def first_lifts(us: +List<Nat>, +cells: +List<B.Cell>, +order: +List<Nat>, h: X.Unloaders(us, cells, order)) -> J.Lifts(us, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  match us:
    case Nil{}:
      Unit{}
    case Con{+u, +r}:
      (h1, h2) = h
      (+last, h3) = h1
      (+near, h4) = h3
      (ec, eo) = h4
      (first_lift(u, last, near, cells, order, ec, eo), first_lifts(r, cells, order, h2))

def first_mate(+j: Nat, +us: +List<Nat>, +k: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +ec: {V.cell(cells, j) == Some{B.Smelt{0n, 0n, 0n, 0, 0n}} : Maybe<&2, B.Cell>}, +eo: {V.cnt(order, j) == 1n : Nat}) -> Q.Mate(0n, us, j, k, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  (0n, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, j), Some{B.Smelt{0n, 0n, 0n, 0, 0n}}, ec) : C.Cooks(True{}, 0n, 0n, J.todo(k, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), J.todo(j, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), J.young(us, Q.bound(J.todo(k, B.Work{cells, Nil{}, order, 0n, False{}, False{}})), B.Work{cells, Nil{}, order, 0n, False{}, False{}}), V.core(_))
    (({==}, {==}), (%Equal.sym(Nat, V.cnt(order, j), 1n, eo) : Yes(Nat.is_le(Nat.add(0n, _), 1n))
      {==}))))

def first_alive(+j: Nat, +us: +List<Nat>, +k: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>, +ec: {V.cell(cells, j) == Some{B.Smelt{0n, 0n, 0n, 0, 0n}} : Maybe<&2, B.Cell>}, +eo: {V.cnt(order, j) == 1n : Nat}, ls: X.Unloaders(us, cells, order), av: Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, k <> us, j))) -> G.Alive(0n, j, us, k, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  ((first_once(j, B.Smelt{0n, 0n, 0n, 0, 0n}, cells, order, ec, eo, {==}), first_lifts(us, cells, order, ls)), (av, first_mate(j, us, k, cells, order, ec, eo)))

def first_alives(js: +List<G.Mated>, +k: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>, h: X.Ovens(js, k, parts, cells, order)) -> G.Alives(js, 0n, k, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  match js:
    case Nil{}:
      Unit{}
    case Con{G.Mated{+j, +us}, +r}:
      (h1, h2) = h
      (h3, av) = h1
      (h4, ls) = h3
      (ec, eo) = h4
      (first_alive(j, us, k, parts, cells, order, ec, eo, ls, av), first_alives(r, k, parts, cells, order, h2))

def first_hush(+i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>,
  +ck: {V.cell(cells, k) == Some{B.Lift{0, M.Silicon{}, ps}} : Maybe<&2, B.Cell>}, +ok: {V.cnt(order, k) == 1n : Nat}, +ci: {V.cell(cells, i) == Some{B.Smelt{0n, 0n, 0n, 0, 0n}} : Maybe<&2, B.Cell>}, +oi: {V.cnt(order, i) == 1n : Nat},
  +co: {V.cell(cells, o) == Some{B.Belt{M.Empty{}, M.one(), 0n}} : Maybe<&2, B.Cell>}, +oo: {V.cnt(order, o) == 1n : Nat}, ui: U.Unlisted(i, k, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), uo: U.Unlisted(o, k, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), al: G.Alives(js, 0n, k, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), hx: R.Hollows(xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}})) -> E.Hush(0n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  ((((((0n, ci), (0n, co)), (ui, uo))), (((0n, (ck, ok)), first_once(k, B.Lift{0, M.Silicon{}, ps}, cells, order, ck, ok, {==})),
      (first_once(o, B.Belt{M.Empty{}, M.one(), 0n}, cells, order, co, oo, {==}), first_once(i, B.Smelt{0n, 0n, 0n, 0, 0n}, cells, order, ci, oi, {==})))),
    (al, hx))

def plant_in(x: B.Live) -> B.Plant:
  match x:
    case B.Live{m, s}:
      m

def geared_in(x: B.Live, +p: Nat, g: Y.Good(M.Nominal{}, p, x)) -> Y.Geared(M.Nominal{}, Y.parts_in(plant_in(x))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      (g1, g2) = g
      (a, b) = g1
      a

def began_hush(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>, h: X.Began(i, o, k, ps, js, xs, parts, cells, order)) -> E.Hush(0n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  (h1, h2) = h
  (h3, h4) = h1
  (ck, ok) = h3
  (h5, h6) = h4
  (ci, oi) = h5
  (co, oo) = h6
  (h7, h8) = h2
  (ui, uo) = h7
  (h9, hx) = h8
  first_hush(i, o, k, ps, js, xs, parts, cells, order, ck, ok, ci, oi, co, oo, ui, uo, first_alives(js, k, parts, cells, order, h9), hx)

def begun(+z: Nat, s: X.Spots, x: B.Live, gr: Y.Geared(M.Nominal{}, Y.parts_in(plant_in(x))), h: X.Given(z, s, x)) -> D.Rest(0n, z, Y.ovens(Y.parts_in(plant_in(x))), s, x):
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      (h1, h2) = h
      (f, r) = h1
      (f1, f2) = f
      (hid, unf) = f1
      (ov, f3) = f2
      (eo, es) = f3
      (r1, r2) = r
      (ek, r3) = r1
      (sp, be) = h2
      ((((((hid, (ov, eo)), (((gr, ek), r3), r2))), es), unf), (sp, began_hush(i, o, rot, ud, v, k, ps, js, xs, parts, cells, order, be)))
