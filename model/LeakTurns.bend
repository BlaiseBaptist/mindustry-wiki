# What one visit makes of the quiet state: it stays quiet, or coal or sand is on
# its way out through belt o.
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
import ./LeakHollow.bend as H
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakStill.bend as R

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# Coal or sand is at the front of belt o. r: ticks since it got there; o moves it on
# once a tick.
def Leak(+r: Nat, +o: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, m => M.Both(M.Both(T.Le(m, 28n), N.Fronted(m, o, w)), M.Both(O.Once(o, w), T.Le(Nat.add(r, V.cnt(V.done_of(w), o)), 1n+m)))>

def Next(y: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match y:
    case True{}:
      Leak(0n, o, w)
    case False{}:
      R.Quiet(n, b, i, o, k, ps, js, xs, parts, w)

def Nexts(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  Sigma<&2, &2, Bool, x => Next(x, n, b, i, o, k, ps, js, xs, parts, w)>

# ---- The unloader's own visit, nothing moved ----

def too_few(+sp: Nat, +hs: T.Le(sp, 2n), h: T.Le(3n, sp)) -> Empty:
  M.clash(A.le_trans(3n, sp, 2n, h, hs))

def rule_go(b: Bool, +m: Nat, +cj: Nat, +sp: Nat, +raw: Nat, +sp2: Nat, +er: {raw == 0n : Nat}, +hs: T.Le(sp, 2n), +e: {Nat.is_le(m, 5n) == b : Bool}, r: Yes(b || (Nat.is_le(Nat.add(m, cj), 6n+1n) && Nat.is_le(3n, Nat.add(raw, sp))))) ->
    Yes(b || (Nat.is_le(Nat.add(m, cj), 6n+0n) && Nat.is_le(3n, Nat.add(raw, sp2)))):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(m, cj), 6n+0n) && Nat.is_le(3n, Nat.add(raw, sp2))), too_few(sp, hs, (%er : T.Le(3n, Nat.add(_, sp))
        M.right(Nat.is_le(Nat.add(m, cj), 6n+1n), Nat.is_le(3n, Nat.add(raw, sp)), r))))

def rule_down(e: Bool, +n: Nat, +m: Nat, +cj: Nat, +sp: Nat, +raw: Nat, +sp2: Nat, er: No(e) -> {raw == 0n : Nat}, +hs: T.Le(sp, 2n), r: Yes(C.rule(e, n, m, 1n, cj, raw, sp))) -> Yes(C.rule(e, n, m, 0n, cj, raw, sp2)):
  match e:
    case True{}:
      r
    case False{}:
      rule_go(Nat.is_le(m, 5n), m, cj, sp, raw, sp2, er({==}), hs, {==}, r)

def ones_one(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def young_len(us: +List<Nat>, +b: Nat, +w: B.Work) -> T.Le(J.young(us, b, w), List.length(&2, Nat, us)):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      A.add_le_add(M.ones(J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w))), 1n, J.young(r, b, w), List.length(&2, Nat, r), ones_one(J.fresh(b, V.cell(B.cells_of(w), u), J.todo(u, w))), young_len(r, b, w))

# With neither coal nor sand to be had, smelter j holds none.
def Dry(c: Maybe<&2, V.Core>) -> Data:
  match c:
    case None{}:
      Unit
    case Some{V.Core{a, b, x, p}}:
      {Nat.add(a, b) == 0n : Nat}

def holds_none(n: Nat, e: No(Bool.not(Nat.is_eq(n, 0n)))) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      Empty.absurd({1n+p == 0n : Nat}, A.true_false(e))

def sum_none(+a: Nat, +b: Nat, +e: {a == 0n : Nat}, +f: {b == 0n : Nat}) -> {Nat.add(a, b) == 0n : Nat}:
  %Equal.sym(Nat, a, 0n, e) : {Nat.add(_, b) == 0n : Nat}
  f

def dry_cell(c: Maybe<&2, B.Cell>, +hs: No(B.gives(c, M.Sand{})), +hc: No(B.gives(c, M.Coal{}))) -> Dry(V.core(c)):
  match c:
    case None{}:
      Unit{}
    case Some{B.Belt{+a0, +a1, +a2}}:
      Unit{}
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      sum_none(a0, a1, holds_none(a0, hc), holds_none(a1, hs))
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Unit{}
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Unit{}
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Unit{}
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Unit{}
    case Some{B.Lift{+a0, +a1, +a2}}:
      Unit{}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Unit{}
    case Some{B.Still{}}:
      Unit{}

def no_from(b: Bool, +g: Bool, h: Yes(b) -> Yes(g), e: No(g)) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), A.true_false((%h({==}) : {_ == False{} : Bool}
        e)))
    case False{}:
      {==}

def dry(+ps: +List<B.Partner>, +j: Nat, +k: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, p: Q.Oven(j, parts), +l: Yes(K.listed(ps, j)), +h: Yes(N.barren(ps, parts, cells, k))) -> Dry(V.core(V.cell(cells, j))):
  (on, x) = p
  (near, +ep) = x
  +gs = {K.giver(B.stats(ps, parts, cells, k, M.Sand{})) : Bool}
  +gc = {K.giver(B.stats(ps, parts, cells, k, M.Coal{})) : Bool}
  dry_cell(V.cell(cells, j),
    no_from(B.gives(V.cell(cells, j), M.Sand{}), gs, g => K.listed_gives(ps, j, parts, cells, k, M.Sand{}, l, (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{B.Oven{on, 1, 40, near}}, ep) : Yes(B.gives_at(_, V.cell(cells, j), M.Sand{}))
      g)), V.not_no(gs, M.left(Bool.not(gs), Bool.not(gc), h))),
    no_from(B.gives(V.cell(cells, j), M.Coal{}), gc, g => K.listed_gives(ps, j, parts, cells, k, M.Coal{}, l, (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{B.Oven{on, 1, 40, near}}, ep) : Yes(B.gives_at(_, V.cell(cells, j), M.Coal{}))
      g)), V.not_no(gc, M.right(Bool.not(gs), Bool.not(gc), h))))

def cooks_turn(+e: Bool, +n: Nat, +m: Nat, +cj: Nat, +sp: Nat, +sp2: Nat, c: Maybe<&2, V.Core>, d: No(e) -> Dry(c), +hs: T.Le(sp, 2n), k: C.Cooks(e, n, m, 1n, cj, sp, c)) -> C.Cooks(e, n, m, 0n, cj, sp2, c):
  match c:
    case None{}:
      k
    case Some{V.Core{+a, +b, +x, +p}}:
      (k1, r) = k
      (k1, rule_down(e, n, m, cj, sp, Nat.add(a, b), sp2, d, hs, r))

# The visit that moves nothing.
def Same(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +c: B.Cell) -> Data:
  {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost} : B.Work}

def same_cell(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +c: B.Cell, +e: Same(cells, done, rest, sold, wrong, lost, a, parts, t, c), +x: Nat, +n: No(Nat.is_eq(a, x))) -> {V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), x) == V.cell(cells, x) : Maybe<&2, B.Cell>}:
  %Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}, e) : {V.cell(B.cells_of(_), x) == V.cell(cells, x) : Maybe<&2, B.Cell>}
  V.get_other(cells, a, x, c, n)

def same_todo(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +c: B.Cell, +e: Same(cells, done, rest, sold, wrong, lost, a, parts, t, c), +x: Nat) -> {J.todo(x, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == V.cnt(rest, x) : Nat}:
  %Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}, e) : {J.todo(x, _) == V.cnt(rest, x) : Nat}
  {==}

def mate_turn(+n: Nat, +j: Nat, +us: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +c: B.Cell, +e: Same(cells, done, rest, sold, wrong, lost, a, parts, t, c), +kj: No(Nat.is_eq(a, j)), +hu: T.Le(List.length(&2, Nat, us), 2n), +o1: {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}, +o0: {V.cnt(rest, a) == 0n : Nat},
  d: No(Q.early(n)) -> Dry(V.core(V.cell(cells, j))), h: Q.Mate(n, us, j, a, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Q.Mate(n, us, j, a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+m, k) = h
  (m, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), j), V.cell(cells, j), same_cell(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, j, kj)) : C.Cooks(Q.early(n), n, m, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), J.todo(j, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), J.young(us, Q.bound(J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))), B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.core(_))
    %Equal.sym(Nat, J.todo(j, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), Equal.trans(Nat, J.todo(j, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.cnt(rest, j), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), same_todo(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, j), Equal.sym(Nat, J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), V.cnt(rest, j), Q.popped(cells, done, rest, sold, wrong, lost, a, parts, t, j, kj)))) :
      C.Cooks(Q.early(n), n, m, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), _, J.young(us, Q.bound(J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))), B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.core(V.cell(cells, j)))
    %Equal.sym(Nat, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), 0n, Equal.trans(Nat, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.cnt(rest, a), 0n, same_todo(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, a), o0)) : C.Cooks(Q.early(n), n, m, _, J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, Q.bound(_), B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.core(V.cell(cells, j)))
    cooks_turn(Q.early(n), n, m, J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, Q.bound(1n), B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, Q.bound(0n), B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.core(V.cell(cells, j)), d, A.le_trans(J.young(us, Q.bound(1n), B.Work{cells, done, a <> rest, sold, wrong, lost}), List.length(&2, Nat, us), 2n, young_len(us, Q.bound(1n), B.Work{cells, done, a <> rest, sold, wrong, lost}), hu),
      (%o1 : C.Cooks(Q.early(n), n, m, _, J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, Q.bound(_), B.Work{cells, done, a <> rest, sold, wrong, lost}), V.core(V.cell(cells, j)))
        k))))

def or_second(a: Bool, +b: Bool, h: Yes(a || b), e: No(a)) -> Yes(b):
  match a:
    case True{}:
      Empty.absurd(Yes(b), A.true_false(e))
    case False{}:
      h

def dry_if(n: Nat, +b: Bool, +h: Yes(Nat.is_lt(n, 5n) || b), +e: No(Q.early(n))) -> Yes(b):
  or_second(Nat.is_lt(n, 5n), b, h, e)

def alive_turn(+n: Nat, +j: Nat, +us: +List<Nat>, +ps: +List<B.Partner>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +c: B.Cell, +e: Same(cells, done, rest, sold, wrong, lost, a, parts, t, c), +o1: {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}, +o0: {V.cnt(rest, a) == 0n : Nat}, +l: Yes(K.listed(ps, j)), +hb: Yes(Nat.is_lt(n, 5n) || N.barren(ps, parts, cells, a)),
  +f: J.Fit(us, j, a, parts), +hu: T.Le(List.length(&2, Nat, us), 2n), +ov: Q.Oven(j, parts), +kj: No(Nat.is_eq(a, j)), oj: O.Once(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost}), av: Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, a <> us, j)), m: Q.Mate(n, us, j, a, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    G.Alive(n, j, us, a, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  ((J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, j, kj, oj), G.lifts_step(us, cells, done, rest, sold, wrong, lost, a, parts, t, j, a, f, ls)),
    (W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, a <> us, j, av), mate_turn(n, j, us, cells, done, rest, sold, wrong, lost, a, parts, t, c, e, kj, hu, o1, o0, x => dry(ps, j, a, parts, cells, ov, l, dry_if(n, N.barren(ps, parts, cells, a), hb, x)), m)))

def alives_turn(js: +List<G.Mated>, +n: Nat, +ps: +List<B.Partner>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +c: B.Cell, +e: Same(cells, done, rest, sold, wrong, lost, a, parts, t, c), +o1: {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}, +o0: {V.cnt(rest, a) == 0n : Nat}, +l: Yes(R.allin(js, ps)), +hb: Yes(Nat.is_lt(n, 5n) || N.barren(ps, parts, cells, a)),
  s: G.Pins(js, a, parts), h: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> G.Alives(js, n, a, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match js:
    case Nil{}:
      Unit{}
    case Con{G.Mated{+j, +us}, +r}:
      (s1, s2) = s
      (s3, s4) = s1
      (f, hu) = s3
      (ov, kj) = s4
      (h1, h2) = h
      (h3, h4) = h1
      (oj, ls) = h3
      (av, m) = h4
      (alive_turn(n, j, us, ps, cells, done, rest, sold, wrong, lost, a, parts, t, c, e, o1, o0, M.left(K.listed(ps, j), R.allin(r, ps), l), hb, f, hu, ov, kj, oj, ls, av, m),
        alives_turn(r, n, ps, cells, done, rest, sold, wrong, lost, a, parts, t, c, e, o1, o0, M.right(K.listed(ps, j), R.allin(r, ps), l), hb, s2, h2))

# ---- Both ways the visit can end ----

def fronted_same(+o: Nat, +w: B.Work, +v: B.Work, f: N.Fronted(0n, o, w), s: S.Same(o, w, v)) -> N.Fronted(0n, o, v):
  (+x, g) = f
  (r, h) = g
  (e, p) = s
  (x, (r, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), o), V.cell(B.cells_of(w), o), e) : {N.front(_) == Some{V.Head{x, 0}} : Maybe<&2, V.Head>}
    h)))

def leaves(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +ek: No(Nat.is_eq(a, o)), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +r: B.Moved, +er: {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}, f: N.Fronted(0n, o, V.moved_of(r))) -> Leak(0n, o, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +on = {J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, o, ek, oo) : O.Once(o, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))}
  (0n, (({==}, (%Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.settle(a, r), er) : N.Fronted(0n, o, _)
    fronted_same(o, V.moved_of(r), B.settle(a, r), f, S.settle_other(a, r, o, ek)))), (on, R.once_done(o, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), on))))

def clock_now(+n: Nat, +u: Nat, +e: {Nat.add(u, 1n) == 1n+n : Nat}) -> {u == n : Nat}:
  A.succ_inj(u, n, (%A.add_comm(u, 1n) : {_ == 1n+n : Nat}
    e))

def clear_rest(+a: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, z: O.Clear(a, B.Work{cells, done, rest, sold, wrong, lost})) -> {V.cnt(rest, a) == 0n : Nat}:
  (d, x) = z
  (r, n) = x
  r

def seat_taken(c: Maybe<&2, B.Cell>, +h: Yes(O.seated(c))) -> Yes(B.taken(c)):
  match c:
    case None{}:
      h
    case Some{x}:
      {==}

def rests(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +e: Same(cells, done, rest, sold, wrong, lost, a, parts, t, B.Lift{N.tmr(1n+n), M.Silicon{}, ps}), +hb: Yes(Nat.is_lt(n, 5n) || N.barren(ps, parts, cells, a)),
  +p: Q.Oven(i, parts), +g: Y.Geared(M.Nominal{}, parts), pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ki: No(Nat.is_eq(a, i)), +ko: No(Nat.is_eq(a, o)), +sk: Yes(O.seated(V.cell(cells, a))),
  +id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ui: U.Unlisted(i, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oi: O.Once(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: U.Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    R.Quiet(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +z = {O.head_clear(a, cells, done, rest, sold, wrong, lost, ok) : O.Clear(a, B.Work{cells, done, rest, sold, wrong, lost})}
  +o1 = {Q.head_one(a, cells, done, rest, sold, wrong, lost, z) : {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}}
  +o0 = {clear_rest(a, cells, done, rest, sold, wrong, lost, z) : {V.cnt(rest, a) == 0n : Nat}}
  +c = {B.Lift{N.tmr(1n+n), M.Silicon{}, ps} : B.Cell}
  ((((U.idle_same(i, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), id, same_cell(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, i, ki)), U.bare_same(o, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), ba, same_cell(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, o, ko))),
      (W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, [a], i, ui), W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, [a], o, uo))),
    (((1n+n, ((%Equal.sym(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}, e) : {V.cell(B.cells_of(_), a) == Some{c} : Maybe<&2, B.Cell>}
        V.get_same(cells, a, c, seat_taken(V.cell(cells, a), sk))),
        (%Equal.sym(Nat, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), 0n, Equal.trans(Nat, J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), V.cnt(rest, a), 0n, same_todo(cells, done, rest, sold, wrong, lost, a, parts, t, c, e, a), o0)) : {Nat.add(1n+n, _) == 1n+n : Nat}
          A.add_zero(1n+n)))), U.once_keep(Nat.is_eq(a, a), cells, done, rest, sold, wrong, lost, a, parts, t, a, {==}, sk, ok)),
      (J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, o, ko, oo), J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, i, ki, oi)))),
    ((alives_turn(js, n, ps, cells, done, rest, sold, wrong, lost, a, parts, t, c, e, o1, o0, l, hb, pins, al), R.hollows_step(xs, cells, done, rest, sold, wrong, lost, a, parts, t, hx)), R.bill_step(b, i, cells, done, rest, sold, wrong, lost, a, parts, t, g, id, p, pd, sd)))

def ends(q: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +r: B.Moved, +er: {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}, h: N.Turn(q, n, o, ps, parts, a, B.Work{cells, done, rest, sold, wrong, lost}, r),
  +p: Q.Oven(i, parts), +g: Y.Geared(M.Nominal{}, parts), pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ki: No(Nat.is_eq(a, i)), +ko: No(Nat.is_eq(a, o)), +sk: Yes(O.seated(V.cell(cells, a))),
  +id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ui: U.Unlisted(i, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oi: O.Once(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: U.Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    Next(q, n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      leaves(cells, done, rest, sold, wrong, lost, a, parts, t, o, ko, oo, r, er, h)
    case False{}:
      (e, hb) = h
      rests(n, b, i, o, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, Equal.trans(B.Work, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), B.settle(a, r), B.settle(a, B.Moved{B.Lift{N.tmr(1n+n), M.Silicon{}, ps}, B.Work{cells, done, rest, sold, wrong, lost}}), er,
        Equal.cong(B.Moved, B.Work, x => B.settle(a, x), r, B.Moved{B.Lift{N.tmr(1n+n), M.Silicon{}, ps}, B.Work{cells, done, rest, sold, wrong, lost}}, e)), hb, p, g, pins, l, ki, ko, sk, id, ba, ui, uo, ok, oo, oi, al, hx, pd, sd)

def ended(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +r: B.Moved, +er: {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}, h: N.Turned(n, o, ps, parts, a, B.Work{cells, done, rest, sold, wrong, lost}, r),
  +p: Q.Oven(i, parts), +g: Y.Geared(M.Nominal{}, parts), pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ki: No(Nat.is_eq(a, i)), +ko: No(Nat.is_eq(a, o)), +sk: Yes(O.seated(V.cell(cells, a))),
  +id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ui: U.Unlisted(i, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oi: O.Once(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: U.Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    Nexts(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (+q, x) = h
  (q, ends(q, n, b, i, o, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, r, er, x, p, g, pins, l, ki, ko, sk, id, ba, ui, uo, ok, oo, oi, al, hx, pd, sd))

def own_turn(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +u: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +pk: {List.get(&2, B.Part, parts, a) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>},
  +ck: {V.cell(cells, a) == Some{B.Lift{N.tmr(u), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}, +cu: {Nat.add(u, J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost})) == 1n+n : Nat}, +ln: No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n)), +pl: R.Places(ps, i, o, rot, ud, js, xs, parts),
  +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +co: {V.cell(cells, o) == K.mouth_cell(nap) : Maybe<&2, B.Cell>},
  +p: Q.Oven(i, parts), +g: Y.Geared(M.Nominal{}, parts), +pins: G.Pins(js, a, parts), +l: Yes(R.allin(js, ps)), +ki: No(Nat.is_eq(a, i)), +ko: No(Nat.is_eq(a, o)),
  +id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ui: U.Unlisted(i, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oi: O.Once(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +al: G.Alives(js, n, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +hx: R.Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: U.Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    Nexts(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +un = {clock_now(n, u, (%Q.head_one(a, cells, done, rest, sold, wrong, lost, O.head_clear(a, cells, done, rest, sold, wrong, lost, ok)) : {Nat.add(u, _) == 1n+n : Nat}
    cu)) : {u == n : Nat}}
  +cn = {(%un : {V.cell(cells, a) == Some{B.Lift{N.tmr(_), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}
    ck) : {V.cell(cells, a) == Some{B.Lift{N.tmr(n), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}}
  +r = {B.update(Some{B.Lifter{None{}, 11, 60}}, B.Lift{N.tmr(n), M.Silicon{}, ps}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) : B.Moved}
  ended(n, b, i, o, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, r,
    (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{B.Lift{N.tmr(n), M.Silicon{}, ps}}, cn) : {B.visit(_, List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), Some{B.Lifter{None{}, 11, 60}}, pk) : {B.visit(Some{B.Lift{N.tmr(n), M.Silicon{}, ps}}, _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) == B.settle(a, r) : B.Work}
      {==}),
    N.k_turn(n, parts, t, o, rot, ud, v, nap, a, ps, B.Work{cells, done, rest, sold, wrong, lost}, (eo, co), R.lined(ps, i, o, rot, ud, n, a, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}, ((p, id), ((pins, al), hx)), pl), ln),
    p, g, pins, l, ki, ko, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(cells, a), Some{B.Lift{N.tmr(n), M.Silicon{}, ps}}, cn) : Yes(O.seated(_))
      {==}), id, (nap, co), ui, uo, ok, oo, oi, al, hx, pd, sd)

def own_visit(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, f: R.Frame(i, o, rot, ud, v, a, ps, js, xs, parts), h: R.Quiet(n, b, i, o, a, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    Nexts(n, b, i, o, a, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (f1, f2) = f
  (f3, f4) = f1
  (p, eo) = f4
  (f5, f6) = f2
  (f7, f8) = f5
  (g, pk) = f7
  (pins, pl) = f8
  (f9, f10) = f6
  (l, ln) = f9
  (ki, ko) = f10
  (h1, h2) = h
  (st, tu) = h1
  (s1, s2) = st
  (id, ba) = s1
  (nap, co) = ba
  (ui, uo) = s2
  (t1, t2) = tu
  (ck, ok) = t1
  (u, ck2) = ck
  (ce, cu) = ck2
  (oo, oi) = t2
  (ar, bi) = h2
  (al, hx) = ar
  (pd, sd) = bi
  own_turn(n, b, i, o, rot, ud, v, nap, u, ps, js, xs, cells, done, rest, sold, wrong, lost, a, parts, t, pk, ce, cu, ln, pl, eo, co, p, g, pins, l, ki, ko, id, ui, uo, ok, oo, oi, al, hx, pd, sd)

# ---- Any visit ----

def any_visit(q: Bool, +n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +e: {Nat.is_eq(a, k) == q : Bool}, +f: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +h: R.Quiet(n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Nexts(n, b, i, o, k, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n1 = {M.nat_sound(a, k, e) : {a == k : Nat}}
      +n2 = {Equal.sym(Nat, a, k, n1) : {k == a : Nat}}
      %n1 : Nexts(n, b, i, o, _, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      own_visit(n, b, i, o, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, (%n2 : R.Frame(i, o, rot, ud, v, _, ps, js, xs, parts)
        f), (%n2 : R.Quiet(n, b, i, o, _, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h))
    case False{}:
      (False{}, R.quiet_other(n, b, i, o, k, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, e, f, h))
