# From the end of a tick's round to the start of the next tick.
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
import ./LeakTurns.bend as Z
import ./LeakPour.bend as E

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- What was done is what is to do ----

def rev_cnt(+done: +List<Nat>, +x: Nat) -> {V.cnt(List.reverse.go(&2, Nat, done, Nil{}), x) == V.cnt(done, x) : Nat}:
  Equal.trans(Nat, V.cnt(List.reverse.go(&2, Nat, done, Nil{}), x), Nat.add(V.cnt(done, x), 0n), V.cnt(done, x), S.cnt_rev(done, Nil{}, x), A.add_zero(V.cnt(done, x)))

def night_once(+x: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: O.Once(x, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> O.Once(x, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  %Equal.sym(Nat, V.cnt(List.reverse.go(&2, Nat, done, Nil{}), x), V.cnt(done, x), rev_cnt(done, x)) : {Nat.add(_, V.nap(cells, x)) == 1n : Nat}
  h

def done_one(+d: Nat, +z: Nat, +e: {Nat.add(d, z) == 1n : Nat}, +a: {z == 0n : Nat}) -> {d == 1n : Nat}:
  %A.add_zero(d) : {_ == 1n : Nat}
  %a : {Nat.add(d, _) == 1n : Nat}
  e

# An awake block was done once, and is to be done once.
def night_todo(+x: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: O.Once(x, B.Work{cells, done, Nil{}, sold, wrong, lost}), +a: {V.nap(cells, x) == 0n : Nat}) -> {J.todo(x, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}:
  Equal.trans(Nat, V.cnt(List.reverse.go(&2, Nat, done, Nil{}), x), V.cnt(done, x), 1n, rev_cnt(done, x), done_one(V.cnt(done, x), V.nap(cells, x), h, a))

# ---- The clocks beside a smelter ----

def fresh_night(+c: Nat, h: Yes(Nat.is_le(1n+Nat.add(c, 0n), 12n))) -> Yes(Nat.is_le(1n+Nat.add(c, 11n), 23n)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{11n}}}, T.K{23n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.K{12n}}], [c], (h, Unit{}), {==})

def night_lift(+u: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, l: J.Lift(u, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> J.Lift(u, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  (a, b) = l
  (c, d) = b
  (a, (c, night_once(u, cells, done, sold, wrong, lost, d)))

def night_lifts(us: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, ls: J.Lifts(us, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> J.Lifts(us, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  match us:
    case Nil{}:
      Unit{}
    case Con{+u, +r}:
      (l, m) = ls
      (night_lift(u, cells, done, sold, wrong, lost, l), night_lifts(r, cells, done, sold, wrong, lost, m))

def lift_todo(+u: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +l: J.Lift(u, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> {J.todo(u, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}:
  night_todo(u, cells, done, sold, wrong, lost, G.lift_once(u, B.Work{cells, done, Nil{}, sold, wrong, lost}, l), J.lift_awake(V.cell(cells, u), P.lift_yes(u, B.Work{cells, done, Nil{}, sold, wrong, lost}, l)))

def fresh_up(+u: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +l: J.Lift(u, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> T.Le(M.ones(J.fresh(12n, V.cell(cells, u), 0n)), M.ones(J.fresh(23n, V.cell(cells, u), J.todo(u, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}})))):
  %Equal.sym(Nat, J.todo(u, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), 1n, lift_todo(u, cells, done, sold, wrong, lost, l)) : T.Le(M.ones(J.fresh(12n, V.cell(cells, u), 0n)), M.ones(J.fresh(23n, V.cell(cells, u), _)))
  J.ones_up(J.fresh(12n, V.cell(cells, u), 0n), J.fresh(23n, V.cell(cells, u), 1n), J.stays_if(J.fresh(12n, V.cell(cells, u), 0n), J.fresh(23n, V.cell(cells, u), 1n), x => fresh_night(J.clock(V.cell(cells, u)), x)))

def night_young(us: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, ls: J.Lifts(us, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> T.Le(J.young(us, 12n, B.Work{cells, done, Nil{}, sold, wrong, lost}), J.young(us, 23n, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}})):
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      (l, m) = ls
      A.add_le_add(M.ones(J.fresh(12n, V.cell(cells, u), 0n)), M.ones(J.fresh(23n, V.cell(cells, u), J.todo(u, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}))), J.young(r, 12n, B.Work{cells, done, Nil{}, sold, wrong, lost}), J.young(r, 23n, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), fresh_up(u, cells, done, sold, wrong, lost, l), night_young(r, cells, done, sold, wrong, lost, m))

# ---- The smelter's progress ----

def late_night(+a: Bool, +m: Nat, +raw: Nat, +sp: Nat, r: Yes(a || (Nat.is_le(Nat.add(m, 0n), 6n) && Nat.is_le(3n, Nat.add(raw, sp))))) -> Yes(a || (Nat.is_le(Nat.add(m, 1n), 7n) && Nat.is_le(3n, Nat.add(raw, sp)))):
  match a:
    case True{}:
      {==}
    case False{}:
      +q = {r : Yes(Nat.is_le(Nat.add(m, 0n), 6n) && Nat.is_le(3n, Nat.add(raw, sp)))}
      M.joined(Nat.is_le(Nat.add(m, 1n), 7n), Nat.is_le(3n, Nat.add(raw, sp)),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{7n}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{6n}}], [m], (M.left(Nat.is_le(Nat.add(m, 0n), 6n), Nat.is_le(3n, Nat.add(raw, sp)), q), Unit{}), {==}),
        M.right(Nat.is_le(Nat.add(m, 0n), 6n), Nat.is_le(3n, Nat.add(raw, sp)), q))

def lt_le(+a: Nat, +b: Nat, +e: Yes(Nat.is_lt(a, b))) -> T.Le(1n+a, b):
  Equal.trans(Bool, Nat.is_le(1n+a, b), Nat.is_lt(a, b), True{}, Equal.sym(Bool, Nat.is_lt(a, b), Nat.is_le(1n+a, b), A.lt_succ_le(a, b)), e)

def le_lt(+a: Nat, +b: Nat, +e: T.Le(1n+a, b)) -> Yes(Nat.is_lt(a, b)):
  Equal.trans(Bool, Nat.is_lt(a, b), Nat.is_le(1n+a, b), True{}, A.lt_succ_le(a, b), e)

def rule_night(e: Bool, f: Bool, +n: Nat, +m: Nat, +raw: Nat, +sp: Nat, +ee1: {Nat.is_lt(n, 5n) == e : Bool}, +ff: {Nat.is_lt(1n+n, 5n) == f : Bool}, r: Yes(C.rule(e, n, m, 0n, 0n, raw, sp))) -> Yes(C.rule(f, 1n+n, m, 1n, 1n, raw, sp)):
  match e f:
    case True{} True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{2n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{1n}, T.V{1n}}}], [m, n], (r, Unit{}), {==})
    case True{} False{}:
      V.or_l(Nat.is_le(m, 5n), Nat.is_le(Nat.add(m, 1n), 7n) && Nat.is_le(3n, Nat.add(raw, sp)),
        T.lin(T.Claim{T.V{0n}, T.K{5n}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.K{5n}}], [m, n], (r, (lt_le(n, 5n, ee1), Unit{})), {==}))
    case False{} True{}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(m, 1n), 2n+n)), A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(n, 5n), False{}, Equal.sym(Bool, Nat.is_lt(n, 5n), True{},
        le_lt(n, 5n, A.le_trans(1n+n, 2n+n, 5n, A.le_succ(1n+n), lt_le(1n+n, 5n, ff)))), ee1)))
    case False{} False{}:
      late_night(Nat.is_le(m, 5n), m, raw, sp, r)

def cooks_night(+n: Nat, +m: Nat, +sp: Nat, c: Maybe<&2, V.Core>, k: C.Cooks(Q.early(n), n, m, 0n, 0n, sp, c)) -> C.Cooks(Q.early(1n+n), 1n+n, m, 1n, 1n, sp, c):
  match c:
    case None{}:
      k
    case Some{V.Core{+a, +b, +x, +p}}:
      (k1, r) = k
      (k1, rule_night(Q.early(n), Q.early(1n+n), n, m, Nat.add(a, b), sp, {==}, {==}, r))

def night_mate(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +tk: {J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}, +oj: O.Once(j, B.Work{cells, done, Nil{}, sold, wrong, lost}), +ls: J.Lifts(us, B.Work{cells, done, Nil{}, sold, wrong, lost}), h: Q.Mate(n, us, j, k, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> Q.Mate(1n+n, us, j, k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  (+m, +c) = h
  +kc = {Q.cooks_cored(Q.early(n), n, m, 0n, 0n, J.young(us, 12n, B.Work{cells, done, Nil{}, sold, wrong, lost}), V.core(V.cell(cells, j)), c) : Q.Cored(V.core(V.cell(cells, j)))}
  (m, (%Equal.sym(Nat, J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), 1n, tk) : C.Cooks(Q.early(1n+n), 1n+n, m, _, J.todo(j, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), J.young(us, Q.bound(_), B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), V.core(V.cell(cells, j)))
    %Equal.sym(Nat, J.todo(j, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), 1n, night_todo(j, cells, done, sold, wrong, lost, oj, Q.cored_awake(V.cell(cells, j), kc))) : C.Cooks(Q.early(1n+n), 1n+n, m, 1n, _, J.young(us, 23n, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), V.core(V.cell(cells, j)))
    cooks_night(n, m, J.young(us, 23n, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), V.core(V.cell(cells, j)),
      C.cooks_up(Q.early(n), n, m, 0n, 0n, J.young(us, 12n, B.Work{cells, done, Nil{}, sold, wrong, lost}), J.young(us, 23n, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), V.core(V.cell(cells, j)), V.core(V.cell(cells, j)), night_young(us, cells, done, sold, wrong, lost, ls), V.fuller_refl(V.core(V.cell(cells, j))), c))))

def night_alive(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +tk: {J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}, +oj: O.Once(j, B.Work{cells, done, Nil{}, sold, wrong, lost}), +ls: J.Lifts(us, B.Work{cells, done, Nil{}, sold, wrong, lost}), av: Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, k <> us, j)), m: Q.Mate(n, us, j, k, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> G.Alive(1n+n, j, us, k, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  ((night_once(j, cells, done, sold, wrong, lost, oj), night_lifts(us, cells, done, sold, wrong, lost, ls)), (av, night_mate(n, us, j, k, cells, done, sold, wrong, lost, tk, oj, ls, m)))

def night_alives(js: +List<G.Mated>, +n: Nat, +k: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +tk: {J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}, h: G.Alives(js, n, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> G.Alives(js, 1n+n, k, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  match js:
    case Nil{}:
      Unit{}
    case Con{G.Mated{+j, +us}, +r}:
      (h1, h2) = h
      (h3, h4) = h1
      (oj, ls) = h3
      (av, m) = h4
      (night_alive(n, j, us, k, parts, cells, done, sold, wrong, lost, tk, oj, ls, av, m), night_alives(r, n, k, parts, cells, done, sold, wrong, lost, tk, h2))

def night_hollows(xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: R.Hollows(xs, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> R.Hollows(xs, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (p, q) = h
      (p, night_hollows(r, cells, done, sold, wrong, lost, q))

# ---- All of it ----

def one_later(+u: Nat, +n: Nat, +e: {Nat.add(u, 0n) == 1n+n : Nat}) -> {Nat.add(u, 1n) == 2n+n : Nat}:
  Equal.trans(Nat, Nat.add(u, 1n), 1n+Nat.add(u, 0n), 2n+n, A.add_succ(u, 0n), Equal.cong(Nat, Nat, x => 1n+x, Nat.add(u, 0n), 1n+n, e))

def night_clock(+n: Nat, +k: Nat, +ps: +List<B.Partner>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +tk: {J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}, h: R.Clock(n, k, ps, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> R.Clock(1n+n, k, ps, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  (+u, x) = h
  (c, e) = x
  (u, (c, (%Equal.sym(Nat, J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), 1n, tk) : {Nat.add(u, _) == 2n+n : Nat}
    one_later(u, n, e))))

def night_go(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, id: U.Idle(i, B.Work{cells, done, Nil{}, sold, wrong, lost}), ba: U.Bare(o, B.Work{cells, done, Nil{}, sold, wrong, lost}), ui: U.Unlisted(i, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), uo: U.Unlisted(o, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), +ck: R.Clock(n, k, ps, B.Work{cells, done, Nil{}, sold, wrong, lost}), +ok: O.Once(k, B.Work{cells, done, Nil{}, sold, wrong, lost}), oo: O.Once(o, B.Work{cells, done, Nil{}, sold, wrong, lost}), oi: O.Once(i, B.Work{cells, done, Nil{}, sold, wrong, lost}), al: G.Alives(js, n, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, Nil{}, sold, wrong, lost})) ->
    E.Hush(1n+n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  +tk = {night_todo(k, cells, done, sold, wrong, lost, ok, J.lift_awake(V.cell(cells, k), R.clock_lifts(n, k, ps, B.Work{cells, done, Nil{}, sold, wrong, lost}, ck))) : {J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}}
  ((((id, ba), (ui, uo)), ((night_clock(n, k, ps, cells, done, sold, wrong, lost, tk, ck), night_once(k, cells, done, sold, wrong, lost, ok)), (night_once(o, cells, done, sold, wrong, lost, oo), night_once(i, cells, done, sold, wrong, lost, oi)))),
    (night_alives(js, n, k, parts, cells, done, sold, wrong, lost, tk, al), night_hollows(xs, cells, done, sold, wrong, lost, hx)))

def idle_awake(+i: Nat, +w: B.Work, h: U.Idle(i, w)) -> {V.nap(B.cells_of(w), i) == 0n : Nat}:
  (t, c) = h
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), i), Some{B.Smelt{0n, 0n, 0n, 0, t}}, c) : {M.ones(B.asleep(_)) == 0n : Nat}
  {==}

def night2(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +b: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +id: U.Idle(i, B.Work{cells, done, Nil{}, sold, wrong, lost}), ba: U.Bare(o, B.Work{cells, done, Nil{}, sold, wrong, lost}), ui: U.Unlisted(i, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), uo: U.Unlisted(o, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), ck: R.Clock(n, k, ps, B.Work{cells, done, Nil{}, sold, wrong, lost}), ok: O.Once(k, B.Work{cells, done, Nil{}, sold, wrong, lost}), oo: O.Once(o, B.Work{cells, done, Nil{}, sold, wrong, lost}), +oi: O.Once(i, B.Work{cells, done, Nil{}, sold, wrong, lost}), al: G.Alives(js, n, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, Nil{}, sold, wrong, lost}), pd: U.Paid(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> M.Both(E.Hush(1n+n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), M.Both(U.Paid(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), {V.cnt(done, i) == 1n : Nat})):
  (night_go(n, i, o, k, ps, js, xs, parts, cells, done, sold, wrong, lost, id, ba, ui, uo, ck, ok, oo, oi, al, hx), (pd, done_one(V.cnt(done, i), V.nap(cells, i), oi, idle_awake(i, B.Work{cells, done, Nil{}, sold, wrong, lost}, id))))

def night(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +b: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: R.Quiet(n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> M.Both(E.Hush(1n+n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), M.Both(U.Paid(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), {V.cnt(done, i) == 1n : Nat})):
  (h1, h2) = h
  (st1, tu) = h1
  (s1, s2) = st1
  (id, ba) = s1
  (ui, uo) = s2
  (t1, t2) = tu
  (ck, ok) = t1
  (oo, oi) = t2
  (ar, bi) = h2
  (al, hx) = ar
  (pd, sd) = bi
  night2(n, i, o, k, ps, js, xs, parts, b, cells, done, sold, wrong, lost, id, ba, ui, uo, ck, ok, oo, oi, al, hx, pd)

def slept(b: Bool, +x: Maybe<&2, V.Head>, +h: V.Head, e: {N.unslept(b, x) == Some{h} : Maybe<&2, V.Head>}) -> {M.ones(b) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({1n == 0n : Nat}, N.none_some(h, e))
    case False{}:
      {==}

def front_awake(c: Maybe<&2, B.Cell>, +h: V.Head, e: {N.front(c) == Some{h} : Maybe<&2, V.Head>}) -> {M.ones(B.asleep(c)) == 0n : Nat}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      slept(Nat.is_eq(a2, 60n), V.head(a0), h, e)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      {==}
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      {==}
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      {==}
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def night_count(+r: Nat, +d: Nat, +m: Nat, +h: T.Le(Nat.add(r, d), 1n+m), +e: {d == 1n : Nat}) -> T.Le(Nat.add(1n+r, 0n), 1n+m):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.V{1n}}}], [r, m], ((%e : T.Le(Nat.add(r, _), 1n+m)
    h), Unit{}), {==})

def night_leak2(+r: Nat, +o: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +m: Nat, +hm: T.Le(m, 28n), +x: M.Item, +rx: Yes(N.raw(x)), +e: {N.front(V.cell(cells, o)) == Some{V.Head{x, N.spot(m)}} : Maybe<&2, V.Head>}, +oo: O.Once(o, B.Work{cells, done, Nil{}, sold, wrong, lost}), +hr: T.Le(Nat.add(r, V.cnt(done, o)), 1n+m)) -> Z.Leak(1n+r, o, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  (m, ((hm, (x, (rx, e))), (night_once(o, cells, done, sold, wrong, lost, oo), night_count(r, V.cnt(done, o), m, hr, done_one(V.cnt(done, o), V.nap(cells, o), oo, front_awake(V.cell(cells, o), V.Head{x, N.spot(m)}, e))))))

def night_leak(+r: Nat, +o: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Z.Leak(r, o, B.Work{cells, done, Nil{}, sold, wrong, lost})) -> Z.Leak(1n+r, o, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}):
  (+m, h1) = h
  (h2, h3) = h1
  (+hm, f) = h2
  (+x, g) = f
  (rx, +e) = g
  (oo, hr) = h3
  night_leak2(r, o, cells, done, sold, wrong, lost, m, hm, x, rx, e, oo, hr)
