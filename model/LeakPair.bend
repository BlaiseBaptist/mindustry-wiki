# Smelter j beside a quiet unloader k, through every visit to another block than k.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The visit of an unloader beside j ----

def Kept(b: Bool, +j: Nat, +w: B.Work, +v: B.Work) -> Data:
  match b:
    case True{}:
      S.OtherD(j, w, v)
    case False{}:
      S.Other(False{}, j, w, v)

def Own(+a: Nat, +j: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both(Sigma<&2, &2, Bool, b => M.Both(Kept(b, j, w, v), J.Turned(b, J.clock(V.cell(B.cells_of(w), a)), J.clock(V.cell(B.cells_of(v), a))))>,
    M.Both(Yes(V.lifts(V.cell(B.cells_of(v), a))), M.Both(O.Once(a, v), {J.todo(a, v) == 0n : Nat})))

def own_mid(b: Bool, +a: Nat, +j: Nat, +w: B.Work, +v: B.Work, +u: B.Work, +old: U32, +c: B.Cell, +ho: T.Le(T.val(old), 60n), d: L.Did(b, j, w, v, old, L.timer_of(Some{c})), +s: S.Same(j, v, u)) ->
    M.Both(Kept(b, j, w, u), J.Turned(b, T.val(old), J.clock(Some{c}))):
  match b:
    case True{}:
      (r, h) = d
      (S.then_drop(j, w, v, u, r, s), h)
    case False{}:
      (r, h) = d
      (S.then_same(False{}, j, w, v, u, r, s), h)

def own_pack(+a: Nat, +j: Nat, +w: B.Work, +v: B.Work, +u: B.Work, +old: U32, +c: B.Cell, +ho: T.Le(T.val(old), 60n), d: L.Outcome(j, w, v, old, L.timer_of(Some{c})), +s: S.Same(j, v, u),
  +ew: {T.val(old) == J.clock(V.cell(B.cells_of(w), a)) : Nat}, +ec: {Some{c} == V.cell(B.cells_of(u), a) : Maybe<&2, B.Cell>}) ->
    Sigma<&2, &2, Bool, b => M.Both(Kept(b, j, w, u), J.Turned(b, J.clock(V.cell(B.cells_of(w), a)), J.clock(V.cell(B.cells_of(u), a))))>:
  (+b2, h) = d
  (b2, (%ew : M.Both(Kept(b2, j, w, u), J.Turned(b2, _, J.clock(V.cell(B.cells_of(u), a))))
    (%ec : M.Both(Kept(b2, j, w, u), J.Turned(b2, T.val(old), J.clock(_)))
      own_mid(b2, a, j, w, v, u, old, c, ho, h, s))))

def own_join(+a: Nat, +j: Nat, +w: B.Work, +u: B.Work, +c: B.Cell, +l: Yes(V.lifts(Some{c})), z: O.Settled(a, c, u),
  o: Sigma<&2, &2, Bool, b => M.Both(Kept(b, j, w, u), J.Turned(b, J.clock(V.cell(B.cells_of(w), a)), J.clock(V.cell(B.cells_of(u), a))))>) -> Own(a, j, w, u):
  (e, (n, d)) = z
  (o, ((%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(u), a), Some{c}, e) : Yes(V.lifts(_))
    l), (n, d)))

def settled_cell(+i: Nat, +c: B.Cell, +v: B.Work, z: O.Settled(i, c, v)) -> {V.cell(B.cells_of(v), i) == Some{c} : Maybe<&2, B.Cell>}:
  (e, r) = z
  e

def own_visit(+set: Maybe<&2, M.Item>, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +a: Nat, +j: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work,
  +ec: {V.cell(B.cells_of(w), a) == Some{B.Lift{timer, last, ps}} : Maybe<&2, B.Cell>}, +z: O.Clear(a, w), +h: T.Le(T.val(timer), 60n), +e: No(Nat.is_eq(a, j))) ->
    Own(a, j, w, B.visit(Some{B.Lift{timer, last, ps}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)):
  +few = {Nat.is_lt(List.length(&2, B.Partner, ps), 2n) : Bool}
  +wait = {U32.is_lt((timer + 11 : U32), 60) : Bool}
  +r = {B.lifting(few, wait, set, timer, (timer + 11 : U32), 60, last, ps, parts, t, a, w) : B.Moved}
  +u = {B.settle(a, r) : B.Work}
  +st = {O.visit_self(a, B.Lift{timer, last, ps}, Some{B.Lifter{set, 11, 60}}, parts, t, w, ec, {==}, z) : O.Settled(a, V.cell_of(r), u)}
  own_join(a, j, w, u, V.cell_of(r), L.lifting_lift(few, wait, set, timer, (timer + 11 : U32), 60, last, ps, parts, t, a, w), st,
    own_pack(a, j, w, V.moved_of(r), u, timer, V.cell_of(r), h, L.lifting_out(few, wait, j, parts, t, set, timer, last, ps, a, w, h, {==}), S.settle_other(a, r, j, e),
      (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), a), Some{B.Lift{timer, last, ps}}, ec) : {T.val(timer) == J.clock(_) : Nat}
        {==}), Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(u), a), Some{V.cell_of(r)}, settled_cell(a, V.cell_of(r), u, st))))

def own_cell(c: Maybe<&2, B.Cell>, +set: Maybe<&2, M.Item>, +a: Nat, +j: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +ec: {V.cell(B.cells_of(w), a) == c : Maybe<&2, B.Cell>},
  +u: Yes(V.lifts(c)), +z: O.Clear(a, w), +h: T.Le(J.clock(c), 60n), +e: No(Nat.is_eq(a, j))) -> Own(a, j, w, B.visit(c, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)):
  match c:
    case None{}:
      Empty.absurd(Own(a, j, w, B.visit(None{}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Belt{a0, a1, a2}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Smelt{a0, a1, a2, a3, a4}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Lanes{a0, a1, a2, a3, a4}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Flips{a0, a1, a2, a3}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Lift{+a0, +a1, +a2}}:
      own_visit(set, a0, a1, a2, a, j, parts, t, w, ec, z, h, e)
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Tray{a0, a1, a2, a3, a4, a5}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))
    case Some{B.Still{}}:
      Empty.absurd(Own(a, j, w, B.visit(Some{B.Still{}}, Some{B.Lifter{set, 11, 60}}, parts, t, a, w)), M.clash(u))

def own_step(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +set: Maybe<&2, M.Item>, +ep: {List.get(&2, B.Part, parts, a) == Some{B.Lifter{set, 11, 60}} : Maybe<&2, B.Part>}, +e: No(Nat.is_eq(a, j)), l: J.Lift(a, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Own(a, j, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (u, (h, o)) = l
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), Some{B.Lifter{set, 11, 60}}, ep) : Own(a, j, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
  own_cell(V.cell(cells, a), set, a, j, parts, t, B.Work{cells, done, rest, sold, wrong, lost}, {==}, u, O.head_clear(a, cells, done, rest, sold, wrong, lost, o), h, e)

# ---- How many of them are still far from acting ----

def lift_yes(+u: Nat, +w: B.Work, l: J.Lift(u, w)) -> Yes(V.lifts(V.cell(B.cells_of(w), u))):
  (a, b) = l
  a

def alone_fresh(+b: Nat, +u: Nat, +w: B.Work, +v: B.Work, h: J.Alone(u, w, v)) -> {J.fresh(b, V.cell(B.cells_of(v), u), J.todo(u, v)) == J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w)) : Bool}:
  (e, f) = h
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), u), V.cell(B.cells_of(w), u), e) : {J.fresh(b, _, J.todo(u, v)) == J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w)) : Bool}
  %Equal.sym(Nat, J.todo(u, v), J.todo(u, w), f) : {J.fresh(b, V.cell(B.cells_of(w), u), _) == J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w)) : Bool}
  {==}

def or_no_l(a: Bool, b: Bool, e: No(a || b)) -> No(a):
  match a:
    case True{}:
      e
    case False{}:
      {==}

def or_no_r(a: Bool, b: Bool, e: No(a || b)) -> No(b):
  match a:
    case True{}:
      Empty.absurd(No(b), A.true_false(e))
    case False{}:
      e

def young_same(us: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +e: No(J.member(us, a)), ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> {J.young(us, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.young(us, b, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}:
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      (l, m) = ls
      %Equal.sym(Bool, J.fresh(b, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), u), J.todo(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))), J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost})),
        alone_fresh(b, u, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), J.alone_step(cells, done, rest, sold, wrong, lost, a, parts, t, u, or_no_l(Nat.is_eq(a, u), J.member(r, a), e), lift_yes(u, B.Work{cells, done, a <> rest, sold, wrong, lost}, l)))) :
        {Nat.add(M.ones(_), J.young(r, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))) == Nat.add(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), J.young(r, b, B.Work{cells, done, a <> rest, sold, wrong, lost})) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), n), J.young(r, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), J.young(r, b, B.Work{cells, done, a <> rest, sold, wrong, lost}), young_same(r, cells, done, rest, sold, wrong, lost, a, parts, t, b, or_no_r(Nat.is_eq(a, u), J.member(r, a), e), m))

def head_todo(+a: Nat, +r: Nat, +b: Bool, +e: Yes(b)) -> T.Le(1n, Nat.add(M.ones(b), r)):
  %Equal.sym(Bool, b, True{}, e) : T.Le(1n, Nat.add(M.ones(_), r))
  A.zero_le(r)

def one_own(+u: Nat, +a: Nat, +w: B.Work, +v: B.Work, +b: Nat, +bt: Bool, +hb: T.Le(12n, b), +hn: T.Le(1n, J.todo(a, w)), +hz: {J.todo(a, v) == 0n : Nat},
  +h: J.Turned(bt, J.clock(V.cell(B.cells_of(w), a)), J.clock(V.cell(B.cells_of(v), a))), +e: {a == u : Nat}) ->
    T.Le(M.ones(J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w))), M.ones(J.fresh(b, V.cell(B.cells_of(v), u), J.todo(u, v)))):
  %e : T.Le(M.ones(J.fresh(b, V.cell(B.cells_of(w), _), J.todo(_, w))), M.ones(J.fresh(b, V.cell(B.cells_of(v), _), J.todo(_, v))))
  %Equal.sym(Nat, J.todo(a, v), 0n, hz) : T.Le(M.ones(J.fresh(b, V.cell(B.cells_of(w), a), J.todo(a, w))), M.ones(J.fresh(b, V.cell(B.cells_of(v), a), _)))
  J.fresh_own(bt, b, V.cell(B.cells_of(w), a), V.cell(B.cells_of(v), a), J.todo(a, w), hb, hn, h)

def one_up(q: Bool, +u: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +bt: Bool, +hb: T.Le(12n, b), +hz: {J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == 0n : Nat},
  +h: J.Turned(bt, J.clock(V.cell(cells, a)), J.clock(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a))), +e: {Nat.is_eq(a, u) == q : Bool}, +l: Yes(V.lifts(V.cell(cells, u)))) ->
    T.Le(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), M.ones(J.fresh(b, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), u), J.todo(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))))):
  match q:
    case True{}:
      one_own(u, a, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), b, bt, hb, head_todo(a, V.cnt(rest, a), Nat.is_eq(a, a), M.nat_same(a)), hz, h, M.nat_sound(a, u, e))
    case False{}:
      %Equal.sym(Bool, J.fresh(b, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), u), J.todo(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))), J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost})), alone_fresh(b, u, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), J.alone_step(cells, done, rest, sold, wrong, lost, a, parts, t, u, e, l))) :
        T.Le(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), M.ones(_))
      A.le_refl(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))))

def young_up(us: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +bt: Bool, +hb: T.Le(12n, b), +hz: {J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == 0n : Nat}, +h: J.Turned(bt, J.clock(V.cell(cells, a)), J.clock(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a))), ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    T.Le(J.young(us, b, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      (l, m) = ls
      A.add_le_add(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), M.ones(J.fresh(b, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), u), J.todo(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})))), J.young(r, b, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(r, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})),
        one_up(Nat.is_eq(a, u), u, cells, done, rest, sold, wrong, lost, a, parts, t, b, bt, hb, hz, h, {==}, lift_yes(u, B.Work{cells, done, a <> rest, sold, wrong, lost}, l)), young_up(r, cells, done, rest, sold, wrong, lost, a, parts, t, b, bt, hb, hz, h, m))

# Unloader a acted: it wasn't far from it before, and is now.
def one_due(+u: Nat, +a: Nat, +w: B.Work, +v: B.Work, +b: Nat, +hb: T.Le(12n, b), +ht: T.Le(b, 23n), +hz: {J.todo(a, v) == 0n : Nat},
  h: J.Turned(True{}, J.clock(V.cell(B.cells_of(w), a)), J.clock(V.cell(B.cells_of(v), a))), +e: {a == u : Nat}) ->
    T.Le(1n+M.ones(J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w))), M.ones(J.fresh(b, V.cell(B.cells_of(v), u), J.todo(u, v)))):
  (p, q) = h
  %e : T.Le(1n+M.ones(J.fresh(b, V.cell(B.cells_of(w), _), J.todo(_, w))), M.ones(J.fresh(b, V.cell(B.cells_of(v), _), J.todo(_, v))))
  %Equal.sym(Nat, J.todo(a, v), 0n, hz) : T.Le(1n+M.ones(J.fresh(b, V.cell(B.cells_of(w), a), J.todo(a, w))), M.ones(J.fresh(b, V.cell(B.cells_of(v), a), _)))
  %Equal.sym(Nat, M.ones(J.fresh(b, V.cell(B.cells_of(w), a), J.todo(a, w))), 0n, J.none_due(J.fresh(b, V.cell(B.cells_of(w), a), J.todo(a, w)),
    f => J.fresh_due(b, V.cell(B.cells_of(w), a), J.todo(a, w), ht, p, f))) : T.Le(1n+_, M.ones(J.fresh(b, V.cell(B.cells_of(v), a), 0n)))
  J.ones_up(True{}, J.fresh(b, V.cell(B.cells_of(v), a), 0n), {T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, [T.Claim{T.V{0n}, T.K{11n}}, T.Claim{T.K{12n}, T.V{1n}}],
    [J.clock(V.cell(B.cells_of(v), a)), b], (q, (hb, Unit{})), {==}) : Yes(J.fresh(b, V.cell(B.cells_of(v), a), 0n))})

def due_add(+x: Nat, +y: Nat, +x2: Nat, +y2: Nat, +h: T.Le(x, x2), +g: T.Le(1n+y, y2)) -> T.Le(1n+Nat.add(x, y), Nat.add(x2, y2)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [x, y, x2, y2], (h, (g, Unit{})), {==})

def due_go(q: Bool, +u: Nat, +r: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +hb: T.Le(12n, b), +ht: T.Le(b, 23n), +hz: {J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == 0n : Nat},
  +h: J.Turned(True{}, J.clock(V.cell(cells, a)), J.clock(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a))), +e: {Nat.is_eq(a, u) == q : Bool}, +l: Yes(V.lifts(V.cell(cells, u))), m: J.Lifts(r, B.Work{cells, done, a <> rest, sold, wrong, lost}),
  i: Yes(q || J.member(r, a)), next: Yes(J.member(r, a)) -> J.Lifts(r, B.Work{cells, done, a <> rest, sold, wrong, lost}) -> T.Le(1n+J.young(r, b, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(r, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})))) ->
    T.Le(1n+Nat.add(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), J.young(r, b, B.Work{cells, done, a <> rest, sold, wrong, lost})), Nat.add(M.ones(J.fresh(b, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), u), J.todo(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})))), J.young(r, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})))):
  match q:
    case True{}:
      A.add_le_add(1n+M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), M.ones(J.fresh(b, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), u), J.todo(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})))), J.young(r, b, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(r, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})),
        one_due(u, a, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), b, hb, ht, hz, h, M.nat_sound(a, u, e)), young_up(r, cells, done, rest, sold, wrong, lost, a, parts, t, b, True{}, hb, hz, h, m))
    case False{}:
      due_add(M.ones(J.fresh(b, V.cell(cells, u), J.todo(u, B.Work{cells, done, a <> rest, sold, wrong, lost}))), J.young(r, b, B.Work{cells, done, a <> rest, sold, wrong, lost}), M.ones(J.fresh(b, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), u), J.todo(u, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})))), J.young(r, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})),
        one_up(False{}, u, cells, done, rest, sold, wrong, lost, a, parts, t, b, True{}, hb, hz, h, e, l), next(i, m))

def young_due(us: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +hb: T.Le(12n, b), +ht: T.Le(b, 23n), +hz: {J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == 0n : Nat}, +h: J.Turned(True{}, J.clock(V.cell(cells, a)), J.clock(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a))),
  +i: Yes(J.member(us, a)), ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> T.Le(1n+J.young(us, b, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))):
  match us:
    case Nil{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(i))
    case Con{+u, +r}:
      (l, m) = ls
      due_go(Nat.is_eq(a, u), u, r, cells, done, rest, sold, wrong, lost, a, parts, t, b, hb, ht, hz, h, {==}, lift_yes(u, B.Work{cells, done, a <> rest, sold, wrong, lost}, l), m, i, i2 => m2 => young_due(r, cells, done, rest, sold, wrong, lost, a, parts, t, b, hb, ht, hz, h, i2, m2))
