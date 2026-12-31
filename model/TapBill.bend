# The tap law: an unset unloader k on an outlet, beside a smelter. The Leak files show that no smelter
# beside k finishes a craft while k moves nothing. Here smelter i is one of them, not a starved one: what
# all smelters together can still make, counted without what i holds.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakMate.bend as J
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakStill.bend as R
import ./LeakPour.bend as E

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- A smelter without silicon ----

def Cold(c: Maybe<&2, V.Core>) -> Data:
  match c:
    case None{}:
      Empty
    case Some{V.Core{a, b, x, p}}:
      {x == 0n : Nat}

def cooks_cold(+e: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +sp: Nat, c: Maybe<&2, V.Core>, k: C.Cooks(e, n, m, q, cj, sp, c)) -> Cold(c):
  match c:
    case None{}:
      k
    case Some{V.Core{a, b, x, p}}:
      ((e0, e1), g) = k
      e0

def mate_cold(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +w: B.Work, h: Q.Mate(n, us, j, k, w)) -> Cold(V.core(V.cell(B.cells_of(w), j))):
  (m, c) = h
  cooks_cold(Q.early(n), n, m, J.todo(k, w), J.todo(j, w), J.young(us, Q.bound(J.todo(k, w)), w), V.core(V.cell(B.cells_of(w), j)), c)

# What smelter j holds, in fortieths of a silicon.
def load(+j: Nat, +w: B.Work) -> Nat:
  Y.cwm(U.sil(), V.cell(B.cells_of(w), j))

def none_made(+a: Nat, +b: Nat, +x: Nat, +e: {x == 0n : Nat}) -> {Y.three(U.sil(), b, a, x) == 0n : Nat}:
  %Equal.sym(Nat, x, 0n, e) : {Nat.add(Nat.mul(b, 0n), Nat.add(Nat.mul(a, 0n), Nat.mul(_, 40n))) == 0n : Nat}
  %Equal.sym(Nat, Nat.mul(b, 0n), 0n, A.mul_zero(b)) : {Nat.add(_, Nat.add(Nat.mul(a, 0n), 0n)) == 0n : Nat}
  %Equal.sym(Nat, Nat.mul(a, 0n), 0n, A.mul_zero(a)) : {Nat.add(_, 0n) == 0n : Nat}
  {==}

def as_far(+a: Nat, +b: Nat, +x: Nat, +p: U32, +a2: Nat, +b2: Nat, +x2: Nat, +p2: U32, +e: {x == 0n : Nat}, +f: {p2 == p : U32}) ->
    T.Le(Nat.add(Y.three(U.sil(), b, a, x), Y.rk(U.sil(), p)), Nat.add(Y.three(U.sil(), b2, a2, x2), Y.rk(U.sil(), p2))):
  %Equal.sym(Nat, Y.three(U.sil(), b, a, x), 0n, none_made(a, b, x, e)) : T.Le(Nat.add(_, Y.rk(U.sil(), p)), Nat.add(Y.three(U.sil(), b2, a2, x2), Y.rk(U.sil(), p2)))
  %Equal.sym(U32, p2, p, f) : T.Le(Y.rk(U.sil(), p), Nat.add(Y.three(U.sil(), b2, a2, x2), Y.rk(U.sil(), _)))
  A.le_add_l(Y.three(U.sil(), b2, a2, x2), Y.rk(U.sil(), p))

def kept(c: Maybe<&2, B.Cell>, d: Maybe<&2, B.Cell>, h: Cold(V.core(c)), t: V.Thinner(V.core(c), V.core(d))) -> T.Le(Y.cwm(U.sil(), c), Y.cwm(U.sil(), d)):
  match c d:
    case None{} d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), None{}), Y.cwm(U.sil(), d)), h)
    case Some{B.Belt{+a0, +a1, +a2}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Belt{a0, a1, a2}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Lanes{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Flips{+a0, +a1, +a2, +a3}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Flips{a0, a1, a2, a3}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Lift{+a0, +a1, +a2}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Lift{a0, a1, a2}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Tray{a0, a1, a2, a3, a4, a5}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Still{}} +d:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Still{}}), Y.cwm(U.sil(), d)), h)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} None{}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), 0n), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Smelt{+b0, +b1, +b2, +b3, +b4}}:
      (t1, t2) = t
      as_far(a0, a1, a2, a3, b0, b1, b2, b3, h, t2)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Belt{+b0, +b1, +b2}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Belt{b0, b1, b2}})), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Held{b0, b1, b2, b3, b4, b5, b6}})), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Lanes{+b0, +b1, +b2, +b3, +b4}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Lanes{b0, b1, b2, b3, b4}})), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Stock{b0, b1, b2, b3, b4, b5, b6, b7}})), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Flips{+b0, +b1, +b2, +b3}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Flips{b0, b1, b2, b3}})), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Lift{+b0, +b1, +b2}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Lift{b0, b1, b2}})), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Tray{b0, b1, b2, b3, b4, b5}})), t)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}} Some{B.Still{}}:
      Empty.absurd(T.Le(Y.cwm(U.sil(), Some{B.Smelt{a0, a1, a2, a3, a4}}), Y.cwm(U.sil(), Some{B.Still{}})), t)

# Another block's visit takes nothing from what smelter j has made of its craft.
def load_kept(+j: Nat, +w: B.Work, +v: B.Work, h: Cold(V.core(V.cell(B.cells_of(w), j))), o: S.OtherD(j, w, v)) -> T.Le(load(j, w), load(j, v)):
  (d, p) = o
  (d1, d2) = d
  kept(V.cell(B.cells_of(w), j), V.cell(B.cells_of(v), j), h, d1)

# ---- The smelter's own visit ----

# The visit changes the block's own cell and nothing else.
def Plain(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +v: B.Work) -> Data:
  Sigma<&2, &2, B.Cell, c => {v == B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost} : B.Work}>

def settled(b: Bool, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +r: B.Moved, k: C.Step(b, c, s, p, turn, B.Work{cells, done, rest, sold, wrong, lost}, r)) -> Plain(cells, done, rest, sold, wrong, lost, a, B.settle(a, r)):
  match b:
    case True{}:
      (h, e) = k
      (B.Smelt{c, s, 0n, M.within(M.rounded((p + 1 : U32))), turn}, Equal.cong(B.Moved, B.Work, x => B.settle(a, x), r, B.Moved{B.Smelt{c, s, 0n, M.within(M.rounded((p + 1 : U32))), turn}, B.Work{cells, done, rest, sold, wrong, lost}}, e))
    case False{}:
      (B.Smelt{c, s, 0n, p, turn}, Equal.cong(B.Moved, B.Work, x => B.settle(a, x), r, B.Moved{B.Smelt{c, s, 0n, p, turn}, B.Work{cells, done, rest, sold, wrong, lost}}, k))

def settled_any(+c: Nat, +s: Nat, +p: U32, +turn: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +r: B.Moved, k: C.Stepped(c, s, p, turn, B.Work{cells, done, rest, sold, wrong, lost}, r)) -> Plain(cells, done, rest, sold, wrong, lost, a, B.settle(a, r)):
  (b, x) = k
  settled(b, c, s, p, turn, cells, done, rest, sold, wrong, lost, a, r, x)

def plain_smelt(+n: Nat, +m: Nat, +q: Nat, +sp: Nat, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +on: Bool, +near: +List<B.Way>, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +hq: T.Le(q, 1n), +ep: {p == C.steps(m) : U32}, +g: Yes(C.rule(Q.early(n), n, m, q, 1n, Nat.add(c, s), sp))) ->
    Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Smelt{c, s, 0n, p, turn}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +ready = {on && (B.warm_of(t) && True{}) : Bool}
  +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
  +sh = {(%Equal.sym(U32, p, C.steps(m), ep) : Yes(U32.is_lt(M.rounded((_ + 1 : U32)), 40))
    C.short(m, C.few_steps(Q.early(n), n, m, q, Nat.add(c, s), sp, {==}, hq, g))) : Yes(U32.is_lt(M.rounded((p + 1 : U32)), 40))}
  settled_any(c, s, p, turn, cells, done, rest, sold, wrong, lost, a, B.dump(B.fire_of(t), parts, t, a, near, B.cook(ready, c, s, 0n, p, turn, 1, 40, parts, t, a, near, w)),
    C.dumped_any(B.fire_of(t), c, s, p, turn, parts, t, a, near, w, B.cook(ready, c, s, 0n, p, turn, 1, 40, parts, t, a, near, w), C.cook_step(ready, c, s, p, turn, parts, t, a, near, w, sh)))

def plain_made(made: Nat, +n: Nat, +m: Nat, +q: Nat, +sp: Nat, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +on: Bool, +near: +List<B.Way>, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +hq: T.Le(q, 1n), +em: {made == 0n : Nat}, +ep: {p == C.steps(m) : U32}, +g: Yes(C.rule(Q.early(n), n, m, q, 1n, Nat.add(c, s), sp))) ->
    Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match made:
    case 0n:
      plain_smelt(n, m, q, sp, c, s, p, turn, on, near, a, parts, t, cells, done, rest, sold, wrong, lost, hq, ep, g)
    case 1n+x:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Smelt{c, s, 1n+x, p, turn}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), A.succ_zero(x, em))

def plain_cell(cl: Maybe<&2, B.Cell>, +n: Nat, +m: Nat, +q: Nat, +sp: Nat, +on: Bool, +near: +List<B.Way>, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +hq: T.Le(q, 1n), k: C.Cooks(Q.early(n), n, m, q, 1n, sp, V.core(cl))) -> Plain(cells, done, rest, sold, wrong, lost, a, B.visit(cl, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match cl:
    case None{}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(None{}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      ((em, ep), g) = k
      plain_made(a2, n, m, q, sp, a0, a1, a3, a4, on, near, a, parts, t, cells, done, rest, sold, wrong, lost, hq, em, ep, g)
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Belt{a0, a1, a2}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Lanes{a0, a1, a2, a3, a4}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Flips{a0, a1, a2, a3}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Lift{+a0, +a1, +a2}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Lift{a0, a1, a2}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Tray{a0, a1, a2, a3, a4, a5}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)
    case Some{B.Still{}}:
      Empty.absurd(Plain(cells, done, rest, sold, wrong, lost, a, B.visit(Some{B.Still{}}, Some{B.Oven{on, 1, 40, near}}, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), k)

def plain_visit(+n: Nat, +us: +List<Nat>, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick,
  +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +o: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), pt: Q.Oven(a, parts), h: Q.Mate(n, us, a, k, B.Work{cells, done, a <> rest, sold, wrong, lost})) ->
    Plain(cells, done, rest, sold, wrong, lost, a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (on, (near, ep)) = pt
  (m, c) = h
  +one = {Q.head_one(a, cells, done, rest, sold, wrong, lost, O.head_clear(a, cells, done, rest, sold, wrong, lost, o)) : {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), Some{B.Oven{on, 1, 40, near}}, ep) : Plain(cells, done, rest, sold, wrong, lost, a, B.visit(V.cell(cells, a), _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
  plain_cell(V.cell(cells, a), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), on, near, a, parts, t, cells, done, rest, sold, wrong, lost, hq,
    (%one : C.Cooks(Q.early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), _, J.young(us, Q.bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), V.core(V.cell(cells, a)))
      c))

# ---- The bill ----

# Smelter i's turns that are done count as lost; for that its own load is allowed on top of b.
def Owed(+b: Nat, +i: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  T.Le(Nat.add(Y.bud(U.sil(), parts, None{}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(V.done_of(w), i))), Nat.add(b, load(i, w)))

def owed_other(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +i: Nat, +g: Y.Geared(M.Nominal{}, parts), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +e: No(Nat.is_eq(a, i)), +cd: Cold(V.core(V.cell(cells, i))), +h: Owed(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Owed(b, i, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  +v = {B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}) : B.Work}
  +o = {S.visit_drop(V.cell(cells, a), List.get(&2, B.Part, parts, a), i, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e) : S.OtherD(i, B.Work{cells, done, rest, sold, wrong, lost}, v)}
  %Equal.sym(Nat, V.cnt(V.done_of(v), i), V.cnt(done, i), U.done_same(i, B.Work{cells, done, rest, sold, wrong, lost}, v, o)) : T.Le(Nat.add(Y.bud(U.sil(), parts, None{}, v), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), _)), Nat.add(b, load(i, v)))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.V{0n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}],
    [Y.bud(U.sil(), parts, None{}, v), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(done, i)), b, load(i, v), Y.bud(U.sil(), parts, None{}, B.Work{cells, done, a <> rest, sold, wrong, lost}), load(i, B.Work{cells, done, rest, sold, wrong, lost})],
    (Y.visit_ok(M.Nominal{}, Y.OfSilicon{}, parts, V.cell(cells, a), a, t, cells, done, rest, sold, wrong, lost, Y.geared_at(M.Nominal{}, parts, a, g), {==},
        Y.first_fine(M.Nominal{}, parts, a, cells, done, a <> rest, sold, wrong, lost, sd)), (h, (load_kept(i, B.Work{cells, done, rest, sold, wrong, lost}, v, cd, o), Unit{}))), {==})

def owed_sum(+on: Nat, +s1: Nat, +tt: Nat, +tt2: Nat, +ex: Nat, +c1: Nat, +c2: Nat, +r: Nat, +d: Nat, +n: Nat, +b: Nat, +c: Bool, +ec: Yes(c), +hs: T.Le(tt2, Nat.add(c2, ex)), +ht: T.Le(Nat.add(c1, ex), tt),
  +h: T.Le(Nat.add(Nat.add(s1, Nat.add(tt, Nat.add(Nat.add(Nat.mul(1n, on), r), d))), Nat.mul(on, n)), Nat.add(b, c1))) ->
    T.Le(Nat.add(Nat.add(s1, Nat.add(tt2, Nat.add(r, Nat.add(Nat.mul(0n, on), d)))), Nat.mul(on, Nat.add(M.ones(c), n))), Nat.add(b, c2)):
  %Equal.sym(Bool, c, True{}, ec) : T.Le(Nat.add(Nat.add(s1, Nat.add(tt2, Nat.add(r, Nat.add(Nat.mul(0n, on), d)))), Nat.mul(on, Nat.add(M.ones(_), n))), Nat.add(b, c2))
  %Equal.sym(Nat, Nat.mul(on, 1n+n), Nat.add(on, Nat.mul(on, n)), A.mul_succ(on, n)) : T.Le(Nat.add(Nat.add(s1, Nat.add(tt2, Nat.add(r, Nat.add(Nat.mul(0n, on), d)))), _), Nat.add(b, c2))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.V{7n}, T.V{8n}}},
    [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.K{0n}}, T.V{3n}}, T.V{4n}}}}, T.V{6n}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.V{2n}, T.Plus{T.V{8n}, T.V{10n}}}, T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.V{1n}}],
    [s1, tt, tt2, r, d, on, Nat.mul(on, n), b, c2, c1, ex], (h, (hs, (ht, Unit{}))), {==})

def owed_plain(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +b: Nat, +v: B.Work, +tk: Yes(B.taken(V.cell(cells, a))), pl: Plain(cells, done, rest, sold, wrong, lost, a, v), +h: Owed(b, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Owed(b, a, parts, v):
  (+c, e) = pl
  %Equal.sym(B.Work, v, B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}, e) : Owed(b, a, parts, _)
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(List.set(&2, B.Cell, cells, a, c), a), Some{c}, V.get_same(cells, a, c, tk)) :
    T.Le(Nat.add(Y.bud(U.sil(), parts, None{}, B.Work{List.set(&2, B.Cell, cells, a, c), a <> done, rest, sold, wrong, lost}), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, a)), V.cnt(a <> done, a))), Nat.add(b, Y.cwm(U.sil(), _)))
  owed_sum(Y.oven_on(List.get(&2, B.Part, parts, a)), Nat.mul(sold, Y.iw(U.sil(), M.Silicon{})), Y.tot(U.sil(), cells), Y.tot(U.sil(), List.set(&2, B.Cell, cells, a, c)), Y.ex(U.sil(), cells, a), Y.cwm(U.sil(), V.cell(cells, a)), Y.cw(U.sil(), c), Y.turns(1n, parts, rest), Y.turns(0n, parts, done),
    V.cnt(done, a), b, Nat.is_eq(a, a), M.nat_same(a), Y.refill(U.sil(), cells, a, c), Y.parted(U.sil(), cells, a), h)

def cold_taken(c: Maybe<&2, B.Cell>, h: Cold(V.core(c))) -> Yes(B.taken(c)):
  match c:
    case None{}:
      Empty.absurd(Yes(B.taken(None{})), h)
    case Some{x}:
      {==}

# What the visit asks of smelter i.
def Fits(+n: Nat, +i: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(Q.Oven(i, parts), O.Once(i, w)), Sigma<&2, &2, +List<Nat>, us => Q.Mate(n, us, i, k, w)>)

def fits_cold(+n: Nat, +i: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work, h: Fits(n, i, k, parts, w)) -> Cold(V.core(V.cell(B.cells_of(w), i))):
  (a, x) = h
  (+us, m) = x
  mate_cold(n, us, i, k, w, m)

def owed_self(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +n: Nat, +k: Nat, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +f: Fits(n, a, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +h: Owed(b, a, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Owed(b, a, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (x, y) = f
  (ov, on) = x
  (+us, m) = y
  owed_plain(cells, done, rest, sold, wrong, lost, a, parts, b, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}),
    cold_taken(V.cell(cells, a), fits_cold(n, a, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}, f)), plain_visit(n, us, k, cells, done, rest, sold, wrong, lost, a, parts, t, hq, on, ov, m), h)

def owed_step(q: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +b: Nat, +i: Nat, +n: Nat, +k: Nat, +g: Y.Geared(M.Nominal{}, parts), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +e: {Nat.is_eq(a, i) == q : Bool}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +f: Fits(n, i, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +h: Owed(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Owed(b, i, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match q:
    case True{}:
      +n1 = {M.nat_sound(a, i, e) : {a == i : Nat}}
      %n1 : Owed(b, _, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      owed_self(cells, done, rest, sold, wrong, lost, a, parts, t, b, n, k, hq, (%Equal.sym(Nat, a, i, n1) : Fits(n, _, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})
        f), (%Equal.sym(Nat, a, i, n1) : Owed(b, _, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})
        h))
    case False{}:
      owed_other(cells, done, rest, sold, wrong, lost, a, parts, t, b, i, g, sd, e, fits_cold(n, i, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}, f), h)

# ---- Smelter i among those beside k ----

def alive_fits(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +parts: +List<B.Part>, +w: B.Work, s: G.Pinned(j, us, k, parts), h: G.Alive(n, j, us, k, parts, w)) -> Fits(n, j, k, parts, w):
  (s1, s2) = s
  (ov, kj) = s2
  (h1, h2) = h
  (oj, ls) = h1
  (av, m) = h2
  ((ov, oj), (us, m))

def fits_go(q: Bool, +i: Nat, +j: Nat, +g: Bool, +n: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(i, j) == q : Bool}, here: Fits(n, j, k, parts, w), m: Yes(q || g), next: Yes(g) -> Fits(n, i, k, parts, w)) -> Fits(n, i, k, parts, w):
  match q:
    case True{}:
      %Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : Fits(n, _, k, parts, w)
      here
    case False{}:
      next(m)

def fits(js: +List<G.Mated>, +i: Nat, +n: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work, m: Yes(R.mated(js, i)), s: G.Pins(js, k, parts), h: G.Alives(js, n, k, parts, w)) -> Fits(n, i, k, parts, w):
  match js:
    case Nil{}:
      Empty.absurd(Fits(n, i, k, parts, w), M.clash(m))
    case Con{G.Mated{+j, +us}, +r}:
      (s1, s2) = s
      (h1, h2) = h
      fits_go(Nat.is_eq(i, j), i, j, R.mated(r, i), n, k, parts, w, {==}, alive_fits(n, j, us, k, parts, w, s1, h1), m, x => fits(r, i, n, k, parts, w, x, s2, h2))
