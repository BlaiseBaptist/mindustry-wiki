# While unloader k finds nothing to move: smelter i beside it stays empty, so
# does the belt o behind the outlet, and no smelter i means one turn less to pay.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Game.bend as Game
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

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Size(+parts: +List<B.Part>) -> Nat:
  List.length(&2, B.Part, parts)

# ---- Blocks nothing reaches but k ----

def clears(ps: +List<B.Part>, +x: Nat, +parts: +List<B.Part>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      S.clear(True{}, Some{p}, x, parts) && clears(r, x, parts)

def clear_at(ps: +List<B.Part>, a: Nat, +x: Nat, +parts: +List<B.Part>, +h: Yes(clears(ps, x, parts))) -> Yes(S.clear(True{}, List.get(&2, B.Part, ps, a), x, parts)):
  match ps a:
    case Nil{} a:
      {==}
    case Con{+p, +r} 0n:
      M.left(S.clear(True{}, Some{p}, x, parts), clears(r, x, parts), h)
    case Con{+p, +r} 1n+b:
      clear_at(r, b, x, parts, M.right(S.clear(True{}, Some{p}, x, parts), clears(r, x, parts), h))

# What the design says of block x: only k can reach it.
def Hidden(+x: Nat, +parts: +List<B.Part>) -> Data:
  M.Both(Yes(clears(parts, x, parts)), Yes(V.bares(parts, x)))

def Unlisted(+x: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  Yes(W.avoids(Size(parts), parts, B.cells_of(w), [k], x))

def not_k(+a: Nat, +k: Nat, +e: No(Nat.is_eq(a, k))) -> No(J.member([k], a)):
  %Equal.sym(Bool, Nat.is_eq(a, k), False{}, e) : No(_ || False{})
  {==}

def hidden_step(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +k: Nat, +ek: No(Nat.is_eq(a, k)), +e: No(Nat.is_eq(a, x)), h: Hidden(x, parts), +u: Unlisted(x, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> S.Other(True{}, x, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (c1, c2) = h
  S.visit_rel(V.cell(cells, a), List.get(&2, B.Part, parts, a), True{}, x, parts, c2, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e, clear_at(parts, a, x, parts, c1), W.ready(a, parts, cells, [k], x, u, not_k(a, k, ek)))

def kept_cell(+x: Nat, +w: B.Work, +v: B.Work, o: S.Other(True{}, x, w, v)) -> {V.cell(B.cells_of(v), x) == V.cell(B.cells_of(w), x) : Maybe<&2, B.Cell>}:
  (e, p) = o
  e

# ---- The empty smelter ----

def Idle(+i: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, turn => {V.cell(B.cells_of(w), i) == Some{B.Smelt{0n, 0n, 0n, 0, turn}} : Maybe<&2, B.Cell>}>

def Bare(+o: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, nap => {V.cell(B.cells_of(w), o) == Some{B.Belt{M.Empty{}, M.one(), nap}} : Maybe<&2, B.Cell>}>

def idle_same(+i: Nat, +w: B.Work, +v: B.Work, h: Idle(i, w), +e: {V.cell(B.cells_of(v), i) == V.cell(B.cells_of(w), i) : Maybe<&2, B.Cell>}) -> Idle(i, v):
  (+turn, c) = h
  (turn, Equal.trans(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), i), V.cell(B.cells_of(w), i), Some{B.Smelt{0n, 0n, 0n, 0, turn}}, e, c))

def bare_same(+o: Nat, +w: B.Work, +v: B.Work, h: Bare(o, w), +e: {V.cell(B.cells_of(v), o) == V.cell(B.cells_of(w), o) : Maybe<&2, B.Cell>}) -> Bare(o, v):
  (+nap, c) = h
  (nap, Equal.trans(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), o), V.cell(B.cells_of(w), o), Some{B.Belt{M.Empty{}, M.one(), nap}}, e, c))

def idle_cook(ready: Bool, fire: Bool, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.dump(fire, parts, t, i, near, B.cook(ready, 0n, 0n, 0n, 0, turn, 1, 40, parts, t, i, near, w)) == B.Moved{B.Smelt{0n, 0n, 0n, 0, turn}, w} : B.Moved}:
  match ready fire:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# Its visit moves it to the done ones and changes nothing.
def idle_visit(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +turn: Nat, +on: Bool, +near: +List<B.Way>, +ec: {V.cell(cells, a) == Some{B.Smelt{0n, 0n, 0n, 0, turn}} : Maybe<&2, B.Cell>},
  +ep: {List.get(&2, B.Part, parts, a) == Some{B.Oven{on, 1, 40, near}} : Maybe<&2, B.Part>}) ->
    {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.Work{List.set(&2, B.Cell, cells, a, B.Smelt{0n, 0n, 0n, 0, turn}), a <> done, rest, sold, wrong, lost} : B.Work}:
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{B.Smelt{0n, 0n, 0n, 0, turn}}, ec) : {B.visit(_, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.Work{List.set(&2, B.Cell, cells, a, B.Smelt{0n, 0n, 0n, 0, turn}), a <> done, rest, sold, wrong, lost} : B.Work}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), Some{B.Oven{on, 1, 40, near}}, ep) : {B.visit(Some{B.Smelt{0n, 0n, 0n, 0, turn}}, _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.Work{List.set(&2, B.Cell, cells, a, B.Smelt{0n, 0n, 0n, 0, turn}), a <> done, rest, sold, wrong, lost} : B.Work}
  %Equal.sym(B.Moved, B.dump(B.fire_of(t), parts, t, a, near, B.cook(on && (B.warm_of(t) && True{}), 0n, 0n, 0n, 0, turn, 1, 40, parts, t, a, near, B.Work{cells, done, rest, sold, wrong, lost})), B.Moved{B.Smelt{0n, 0n, 0n, 0, turn}, B.Work{cells, done, rest, sold, wrong, lost}},
    idle_cook(on && (B.warm_of(t) && True{}), B.fire_of(t), turn, parts, t, a, near, B.Work{cells, done, rest, sold, wrong, lost})) : {B.settle(a, _) == B.Work{List.set(&2, B.Cell, cells, a, B.Smelt{0n, 0n, 0n, 0, turn}), a <> done, rest, sold, wrong, lost} : B.Work}
  {==}

def some_taken(c: Maybe<&2, B.Cell>, +d: B.Cell, +e: {c == Some{d} : Maybe<&2, B.Cell>}) -> Yes(B.taken(c)):
  %Equal.sym(Maybe<&2, B.Cell>, c, Some{d}, e) : Yes(B.taken(_))
  {==}

def idle_self(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, h: Idle(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), p: Q.Oven(a, parts)) -> Idle(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+turn, +ec) = h
  (on, (near, ep)) = p
  %Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.Work{List.set(&2, B.Cell, cells, a, B.Smelt{0n, 0n, 0n, 0, turn}), a <> done, rest, sold, wrong, lost}, idle_visit(cells, done, rest, sold, wrong, lost, a, parts, t, turn, on, near, ec, ep)) : Idle(a, _)
  (turn, V.get_same(cells, a, B.Smelt{0n, 0n, 0n, 0, turn}, some_taken(V.cell(cells, a), B.Smelt{0n, 0n, 0n, 0, turn}, ec)))

def idle_step(q: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +k: Nat, +e: {Nat.is_eq(a, i) == q : Bool}, +ek: No(Nat.is_eq(a, k)), +hd: Hidden(i, parts), +u: Unlisted(i, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +h: Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +p: Q.Oven(i, parts)) -> Idle(i, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n = {M.nat_sound(a, i, e) : {a == i : Nat}}
      %n : Idle(_, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      idle_self(cells, done, rest, sold, wrong, lost, a, parts, t, (%Equal.sym(Nat, a, i, n) : Idle(_, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h), (%Equal.sym(Nat, a, i, n) : Q.Oven(_, parts)
        p))
    case False{}:
      idle_same(i, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), h, kept_cell(i, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), hidden_step(cells, done, rest, sold, wrong, lost, a, parts, t, i, k, ek, e, hd, u)))

# ---- The empty belt ----

# A slow belt that takes from behind only counts, into the sink v.
def Out(+o: Nat, +v: Nat, +parts: +List<B.Part>) -> Data:
  Sigma<&2, &2, Game.Rot, rot => {List.get(&2, B.Part, parts, o) == Some{B.Track{18790482, False{}, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}>

def bare_self(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +v: Nat, h: Bare(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), p: Out(a, v, parts)) -> Bare(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+nap, +ec) = h
  (rot, ep) = p
  +c = {B.Belt{M.Empty{}, M.one(), nap} : B.Cell}
  +part = {Some{B.Track{18790482, False{}, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{c}, ec) : Bare(a, B.visit(_, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), part, ep) : Bare(a, B.visit(Some{c}, _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
  (M.doze(Nat.is_lt(nap, 60n), nap), W.visit_cell(a, c, part, parts, t, B.Work{cells, done, rest, sold, wrong, lost}, ec, {==}))

def bare_step(q: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +k: Nat, +e: {Nat.is_eq(a, o) == q : Bool}, +ek: No(Nat.is_eq(a, k)), +hd: Hidden(o, parts), +u: Unlisted(o, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +h: Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +p: Out(o, v, parts)) -> Bare(o, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n = {M.nat_sound(a, o, e) : {a == o : Nat}}
      %n : Bare(_, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      bare_self(cells, done, rest, sold, wrong, lost, a, parts, t, v, (%Equal.sym(Nat, a, o, n) : Bare(_, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h), (%Equal.sym(Nat, a, o, n) : Out(_, v, parts)
        p))
    case False{}:
      bare_same(o, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), h, kept_cell(o, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), hidden_step(cells, done, rest, sold, wrong, lost, a, parts, t, o, k, ek, e, hd, u)))

# ---- Any block is visited once ----

def settled_once(+i: Nat, +c: B.Cell, +v: B.Work, z: O.Settled(i, c, v)) -> O.Once(i, v):
  (e, r) = z
  (o, d) = r
  o

def once_any(cl: Maybe<&2, B.Cell>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ec: {V.cell(cells, a) == cl : Maybe<&2, B.Cell>}, +k: Yes(O.seated(cl)), +o: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> O.Once(a, B.visit(cl, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match cl:
    case None{}:
      Empty.absurd(O.Once(a, B.visit(None{}, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), M.clash(k))
    case Some{+c}:
      settled_once(a, V.cell_of(B.update(List.get(&2, B.Part, parts, a), c, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), B.visit(Some{c}, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}),
        O.visit_self(a, c, List.get(&2, B.Part, parts, a), parts, t, B.Work{cells, done, rest, sold, wrong, lost}, ec, k, O.head_clear(a, cells, done, rest, sold, wrong, lost, o)))

def once_keep(q: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: {Nat.is_eq(a, x) == q : Bool}, +k: Yes(O.seated(V.cell(cells, x))), +o: O.Once(x, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> O.Once(x, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n = {M.nat_sound(a, x, e) : {a == x : Nat}}
      %n : O.Once(_, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      once_any(V.cell(cells, a), cells, done, rest, sold, wrong, lost, a, parts, t, {==}, (%Equal.sym(Nat, a, x, n) : Yes(O.seated(V.cell(cells, _)))
        k), (%Equal.sym(Nat, a, x, n) : O.Once(_, B.Work{cells, done, a <> rest, sold, wrong, lost})
        o))
    case False{}:
      J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, x, e, o)

# ---- What is paid ----

def sil() -> Y.Side:
  Y.Side{M.Nominal{}, Y.OfSilicon{}}

def bad() -> Y.Side:
  Y.Side{M.Nominal{}, Y.OfBad{}}

# The turn of the empty smelter i goes unused.
def Paid(+b: Nat, +i: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  T.Le(Nat.add(Y.bud(sil(), parts, None{}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(V.done_of(w), i))), b)

def Sound(+parts: +List<B.Part>, +w: B.Work) -> Data:
  T.Le(Y.bud(bad(), parts, None{}, w), 0n)

def sound_step(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +g: Y.Geared(M.Nominal{}, parts), +h: Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Sound(parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  A.le_trans(Y.bud(bad(), parts, None{}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), Y.bud(bad(), parts, None{}, B.Work{cells, done, a <> rest, sold, wrong, lost}), 0n,
    Y.visit_ok(M.Nominal{}, Y.OfBad{}, parts, V.cell(cells, a), a, t, cells, done, rest, sold, wrong, lost, Y.geared_at(M.Nominal{}, parts, a, g), {==},
      Y.first_fine(M.Nominal{}, parts, a, cells, done, a <> rest, sold, wrong, lost, h)), h)

def done_same(+x: Nat, +w: B.Work, +v: B.Work, o: S.OtherD(x, w, v)) -> {V.cnt(V.done_of(v), x) == V.cnt(V.done_of(w), x) : Nat}:
  (d, p) = o
  (q, s) = p
  (r, l) = q
  r

def paid_other(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +i: Nat, +g: Y.Geared(M.Nominal{}, parts), +sd: Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +e: No(Nat.is_eq(a, i)), +h: Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Paid(b, i, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  %Equal.sym(Nat, V.cnt(V.done_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), i), V.cnt(done, i), done_same(i, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), S.visit_drop(V.cell(cells, a), List.get(&2, B.Part, parts, a), i, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e))) :
    T.Le(Nat.add(Y.bud(sil(), parts, None{}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), _)), b)
  A.le_trans(Nat.add(Y.bud(sil(), parts, None{}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(done, i))),
    Nat.add(Y.bud(sil(), parts, None{}, B.Work{cells, done, a <> rest, sold, wrong, lost}), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(done, i))), b,
    A.add_le_add_r(Y.bud(sil(), parts, None{}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), Y.bud(sil(), parts, None{}, B.Work{cells, done, a <> rest, sold, wrong, lost}), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(done, i)),
      Y.visit_ok(M.Nominal{}, Y.OfSilicon{}, parts, V.cell(cells, a), a, t, cells, done, rest, sold, wrong, lost, Y.geared_at(M.Nominal{}, parts, a, g), {==},
        Y.first_fine(M.Nominal{}, parts, a, cells, done, a <> rest, sold, wrong, lost, sd))), h)

def paid_sum(+on: Nat, +s1: Nat, +tt: Nat, +tt2: Nat, +r: Nat, +d: Nat, +n: Nat, +b: Nat, +c: Bool, +ec: Yes(c), +hs: T.Le(tt2, tt),
  +h: T.Le(Nat.add(Nat.add(s1, Nat.add(tt, Nat.add(Nat.add(Nat.mul(1n, on), r), d))), Nat.mul(on, n)), b)) ->
    T.Le(Nat.add(Nat.add(s1, Nat.add(tt2, Nat.add(r, Nat.add(Nat.mul(0n, on), d)))), Nat.mul(on, Nat.add(M.ones(c), n))), b):
  %Equal.sym(Bool, c, True{}, ec) : T.Le(Nat.add(Nat.add(s1, Nat.add(tt2, Nat.add(r, Nat.add(Nat.mul(0n, on), d)))), Nat.mul(on, Nat.add(M.ones(_), n))), b)
  %Equal.sym(Nat, Nat.mul(on, 1n+n), Nat.add(on, Nat.mul(on, n)), A.mul_succ(on, n)) : T.Le(Nat.add(Nat.add(s1, Nat.add(tt2, Nat.add(r, Nat.add(Nat.mul(0n, on), d)))), _), b)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}},
    [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.K{0n}}, T.V{3n}}, T.V{4n}}}}, T.V{6n}}, T.V{7n}}, T.Claim{T.V{2n}, T.V{1n}}],
    [s1, tt, tt2, r, d, on, Nat.mul(on, n), b], (h, (hs, Unit{})), {==})

def paid_self(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, id: Idle(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), p: Q.Oven(a, parts), +h: Paid(b, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Paid(b, a, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+turn, +ec) = id
  (on, (near, ep)) = p
  +c = {B.Smelt{0n, 0n, 0n, 0, turn} : B.Cell}
  %Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}, idle_visit(cells, done, rest, sold, wrong, lost, a, parts, t, turn, on, near, ec, ep)) : Paid(b, a, parts, _)
  paid_sum(Y.oven_on(List.get(&2, B.Part, parts, a)), Nat.mul(sold, Y.iw(sil(), M.Silicon{})), Y.tot(sil(), cells), Y.tot(sil(), List.set(&2, B.Cell, cells, a, c)), Y.turns(1n, parts, rest), Y.turns(0n, parts, done),
    V.cnt(done, a), b, Nat.is_eq(a, a), M.nat_same(a),
    Y.tot_set(sil(), cells, a, c, 0n, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{c}, ec) : T.Le(Y.cw(sil(), c), Y.cwm(sil(), _))
      A.le_refl(Y.cw(sil(), c)))), h)

def paid_step(q: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +i: Nat, +g: Y.Geared(M.Nominal{}, parts), +sd: Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +e: {Nat.is_eq(a, i) == q : Bool}, +id: Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +p: Q.Oven(i, parts), +h: Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Paid(b, i, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n = {M.nat_sound(a, i, e) : {a == i : Nat}}
      %n : Paid(b, _, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      paid_self(cells, done, rest, sold, wrong, lost, a, parts, t, b, (%Equal.sym(Nat, a, i, n) : Idle(_, B.Work{cells, done, a <> rest, sold, wrong, lost})
        id), (%Equal.sym(Nat, a, i, n) : Q.Oven(_, parts)
        p), (%Equal.sym(Nat, a, i, n) : Paid(b, _, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h))
    case False{}:
      paid_other(cells, done, rest, sold, wrong, lost, a, parts, t, b, i, g, sd, e, h)
