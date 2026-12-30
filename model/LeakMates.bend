# The smelters beside the quiet unloader k, step by step: the whole invariant for
# one of them, through every visit to another block than k.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P
import ./LeakCook.bend as C

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- What is known of smelter j ----

def bound(q: Nat) -> Nat:
  Nat.add(12n, Nat.mul(11n, q))

def early(n: Nat) -> Bool:
  Nat.is_lt(n, 5n)

def Mate(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, m => C.Cooks(early(n), n, m, J.todo(k, w), J.todo(j, w), J.young(us, bound(J.todo(k, w)), w), V.core(V.cell(B.cells_of(w), j)))>

def Cored(c: Maybe<&2, V.Core>) -> Data:
  match c:
    case None{}:
      Empty
    case Some{x}:
      Unit

def cooks_cored(+e: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +sp: Nat, c: Maybe<&2, V.Core>, k: C.Cooks(e, n, m, q, cj, sp, c)) -> Cored(c):
  match c:
    case None{}:
      k
    case Some{V.Core{a, b, x, p}}:
      Unit{}

def fuller_cored(c: Maybe<&2, V.Core>, d: Maybe<&2, V.Core>, k: Cored(c), f: V.Fuller(c, d)) -> Cored(d):
  match c d:
    case None{} d:
      Empty.absurd(Cored(d), k)
    case Some{V.Core{a, b, x, p}} None{}:
      f
    case Some{V.Core{a, b, x, p}} Some{y}:
      Unit{}

def thinner_cored(c: Maybe<&2, V.Core>, d: Maybe<&2, V.Core>, k: Cored(c), f: V.Thinner(c, d)) -> Cored(d):
  match c d:
    case None{} d:
      Empty.absurd(Cored(d), k)
    case Some{V.Core{a, b, x, p}} None{}:
      f
    case Some{V.Core{a, b, x, p}} Some{y}:
      Unit{}

def cored_awake(c: Maybe<&2, B.Cell>, k: Cored(V.core(c))) -> {M.ones(B.asleep(c)) == 0n : Nat}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd({M.ones(B.asleep(Some{B.Belt{a0, a1, a2}})) == 0n : Nat}, k)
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

def todo_cored(+x: Nat, +w: B.Work, +v: B.Work, +a: Cored(V.core(V.cell(B.cells_of(w), x))), +b: Cored(V.core(V.cell(B.cells_of(v), x))), p: S.Passed(x, w, v)) -> {J.todo(x, v) == J.todo(x, w) : Nat}:
  ((d, l), s) = p
  J.left_go(J.todo(x, v), J.todo(x, w), V.nap(B.cells_of(v), x), V.nap(B.cells_of(w), x), cored_awake(V.cell(B.cells_of(v), x), b), cored_awake(V.cell(B.cells_of(w), x), a), l)

def popped(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: No(Nat.is_eq(a, x))) -> {J.todo(x, B.Work{cells, done, a <> rest, sold, wrong, lost}) == V.cnt(rest, x) : Nat}:
  J.pop_todo_go(Nat.is_eq(a, x), V.cnt(rest, x), Equal.sym(Bool, Nat.is_eq(a, x), False{}, e))

def alone_todo(+x: Nat, +w: B.Work, +v: B.Work, h: J.Alone(x, w, v)) -> {J.todo(x, v) == J.todo(x, w) : Nat}:
  (a, b) = h
  b

def bound_low(+q: Nat) -> T.Le(12n, bound(q)):
  A.le_add_r(12n, Nat.mul(11n, q))

def bound_top(+q: Nat, +h: T.Le(q, 1n)) -> T.Le(bound(q), 23n):
  A.add_le_add_l(12n, Nat.mul(11n, q), 11n, A.mul_le_mul_l(11n, q, 1n, h))

# ---- A visit to another block than j and k ----

def grown(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +v: B.Work, +ek: {J.todo(k, v) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +e: No(Nat.is_eq(a, j)),
  +sp: T.Le(J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), v)), h: Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost}), o: S.Other(False{}, j, B.Work{cells, done, rest, sold, wrong, lost}, v)) -> Mate(n, us, j, k, v):
  (+m, +c) = h
  (x, +p) = o
  (+f, r) = x
  +kc = {cooks_cored(early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), V.core(V.cell(cells, j)), c) : Cored(V.core(V.cell(cells, j)))}
  +tj = {Equal.trans(Nat, J.todo(j, v), V.cnt(rest, j), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), todo_cored(j, B.Work{cells, done, rest, sold, wrong, lost}, v, kc, fuller_cored(V.core(V.cell(cells, j)), V.core(V.cell(B.cells_of(v), j)), kc, f), p),
    Equal.sym(Nat, J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), V.cnt(rest, j), popped(cells, done, rest, sold, wrong, lost, a, parts, t, j, e))) : {J.todo(j, v) == J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}}
  (m, (%Equal.sym(Nat, J.todo(k, v), J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), ek) : C.Cooks(early(n), n, m, _, J.todo(j, v), J.young(us, bound(_), v), V.core(V.cell(B.cells_of(v), j)))
    (%Equal.sym(Nat, J.todo(j, v), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), tj) : C.Cooks(early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), _, J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), v), V.core(V.cell(B.cells_of(v), j)))
      C.cooks_up(early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), v), V.core(V.cell(cells, j)), V.core(V.cell(B.cells_of(v), j)), sp, f, c))))

def thinned(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +v: B.Work, +ek: {J.todo(k, v) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +e: No(Nat.is_eq(a, j)),
  +sp: T.Le(1n+J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), v)), h: Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost}), o: S.OtherD(j, B.Work{cells, done, rest, sold, wrong, lost}, v)) -> Mate(n, us, j, k, v):
  (+m, +c) = h
  (x, +p) = o
  (+f, r) = x
  +kc = {cooks_cored(early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), V.core(V.cell(cells, j)), c) : Cored(V.core(V.cell(cells, j)))}
  +tj = {Equal.trans(Nat, J.todo(j, v), V.cnt(rest, j), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), todo_cored(j, B.Work{cells, done, rest, sold, wrong, lost}, v, kc, thinner_cored(V.core(V.cell(cells, j)), V.core(V.cell(B.cells_of(v), j)), kc, f), p),
    Equal.sym(Nat, J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), V.cnt(rest, j), popped(cells, done, rest, sold, wrong, lost, a, parts, t, j, e))) : {J.todo(j, v) == J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}}
  (m, (%Equal.sym(Nat, J.todo(k, v), J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), ek) : C.Cooks(early(n), n, m, _, J.todo(j, v), J.young(us, bound(_), v), V.core(V.cell(B.cells_of(v), j)))
    (%Equal.sym(Nat, J.todo(j, v), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), tj) : C.Cooks(early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), _, J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), v), V.core(V.cell(B.cells_of(v), j)))
      C.cooks_down(early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.todo(j, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), v), V.core(V.cell(cells, j)), V.core(V.cell(B.cells_of(v), j)), sp, f, c))))

# One of the unloaders us.
def from_us(b: Bool, +n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +e: No(Nat.is_eq(a, j)), +i: Yes(J.member(us, a)),
  +ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost}), +hz: {J.todo(a, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == 0n : Nat}, +tn: J.Turned(b, J.clock(V.cell(cells, a)), J.clock(V.cell(B.cells_of(B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})), a))), h: Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost}), o: P.Kept(b, j, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))) -> Mate(n, us, j, k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match b:
    case True{}:
      thinned(n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), ek, e, P.young_due(us, cells, done, rest, sold, wrong, lost, a, parts, t, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), bound_low(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), bound_top(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), hq), hz, tn, i, ls), h, o)
    case False{}:
      grown(n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), ek, e, P.young_up(us, cells, done, rest, sold, wrong, lost, a, parts, t, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), False{}, bound_low(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), hz, tn, ls), h, o)

def from_own(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +e: No(Nat.is_eq(a, j)), +i: Yes(J.member(us, a)),
  +ls: J.Lifts(us, B.Work{cells, done, a <> rest, sold, wrong, lost}), h: Mate(n, us, j, k, B.Work{cells, done, a <> rest, sold, wrong, lost}), o: P.Own(a, j, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))) -> Mate(n, us, j, k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (x, y) = o
  (+b, z) = x
  (kp, tn) = z
  (l, y2) = y
  (c, hz) = y2
  from_us(b, n, us, j, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hq, e, i, ls, hz, tn, h, kp)

# ---- j's own visit ----

def cooked(b: Bool, +n: Nat, +m: Nat, +q: Nat, +sp: Nat, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +w: B.Work, r: B.Moved, +ep: {p == C.steps(m) : U32}, +g: Yes(C.rule(early(n), n, m, q, 1n, Nat.add(c, s), sp)),
  k: C.Step(b, c, s, p, turn, w, r)) -> Sigma<&2, &2, Nat, m2 => C.Cooks(early(n), n, m2, q, 0n, sp, V.core(Some{V.cell_of(r)}))>:
  match b:
    case True{}:
      (h, e) = k
      %Equal.sym(B.Moved, r, B.Moved{B.Smelt{c, s, 0n, M.within(M.rounded((p + 1 : U32))), turn}, w}, e) : Sigma<&2, &2, Nat, m2 => C.Cooks(early(n), n, m2, q, 0n, sp, V.core(Some{V.cell_of(_)}))>
      (1n+m, (({==}, Equal.cong(U32, U32, x => M.within(M.rounded((x + 1 : U32))), p, C.steps(m), ep)), C.rule_more(early(n), n, m, q, Nat.add(c, s), sp, h, g)))
    case False{}:
      %Equal.sym(B.Moved, r, B.Moved{B.Smelt{c, s, 0n, p, turn}, w}, k) : Sigma<&2, &2, Nat, m2 => C.Cooks(early(n), n, m2, q, 0n, sp, V.core(Some{V.cell_of(_)}))>
      (m, (({==}, ep), C.rule_stay(early(n), n, m, q, Nat.add(c, s), sp, g)))

def cooked_any(+n: Nat, +m: Nat, +q: Nat, +sp: Nat, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +w: B.Work, r: B.Moved, +ep: {p == C.steps(m) : U32}, +g: Yes(C.rule(early(n), n, m, q, 1n, Nat.add(c, s), sp)),
  k: C.Stepped(c, s, p, turn, w, r)) -> Sigma<&2, &2, Nat, m2 => C.Cooks(early(n), n, m2, q, 0n, sp, V.core(Some{V.cell_of(r)}))>:
  (b, x) = k
  cooked(b, n, m, q, sp, c, s, p, turn, w, r, ep, g, x)

# Its visit leaves it as told, whatever power and timers do.
def Seen(+n: Nat, +j: Nat, +q: Nat, +sp: Nat, +v: B.Work) -> Data:
  M.Both({J.todo(j, v) == 0n : Nat}, Sigma<&2, &2, Nat, m => C.Cooks(early(n), n, m, q, 0n, sp, V.core(V.cell(B.cells_of(v), j)))>)

def seen_go(+n: Nat, +j: Nat, +q: Nat, +sp: Nat, +c: B.Cell, +v: B.Work, x: Sigma<&2, &2, Nat, m => C.Cooks(early(n), n, m, q, 0n, sp, V.core(Some{c}))>, z: O.Settled(j, c, v)) -> Seen(n, j, q, sp, v):
  (e, (o, d)) = z
  (d, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), j), Some{c}, e) : Sigma<&2, &2, Nat, m => C.Cooks(early(n), n, m, q, 0n, sp, V.core(_))>
    x))

def self_smelt(+n: Nat, +m: Nat, +q: Nat, +sp: Nat, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +on: Bool, +near: +List<B.Way>, +j: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work,
  +ec: {V.cell(B.cells_of(w), j) == Some{B.Smelt{c, s, 0n, p, turn}} : Maybe<&2, B.Cell>}, +z: O.Clear(j, w), +hq: T.Le(q, 1n), +ep: {p == C.steps(m) : U32}, +g: Yes(C.rule(early(n), n, m, q, 1n, Nat.add(c, s), sp))) ->
    Seen(n, j, q, sp, B.visit(Some{B.Smelt{c, s, 0n, p, turn}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)):
  +ready = {on && (B.warm_of(t) && True{}) : Bool}
  +r = {B.dump(B.fire_of(t), parts, t, j, near, B.cook(ready, c, s, 0n, p, turn, 1, 40, parts, t, j, near, w)) : B.Moved}
  +sh = {(%Equal.sym(U32, p, C.steps(m), ep) : Yes(U32.is_lt(M.rounded((_ + 1 : U32)), 40))
    C.short(m, C.few_steps(early(n), n, m, q, Nat.add(c, s), sp, {==}, hq, g))) : Yes(U32.is_lt(M.rounded((p + 1 : U32)), 40))}
  seen_go(n, j, q, sp, V.cell_of(r), B.settle(j, r),
    cooked_any(n, m, q, sp, c, s, p, turn, w, r, ep, g, C.dumped_any(B.fire_of(t), c, s, p, turn, parts, t, j, near, w, B.cook(ready, c, s, 0n, p, turn, 1, 40, parts, t, j, near, w), C.cook_step(ready, c, s, p, turn, parts, t, j, near, w, sh))),
    O.visit_self(j, B.Smelt{c, s, 0n, p, turn}, Some{B.Oven{on, 1, 40, near}}, parts, t, w, ec, {==}, z))

def self_made(made: Nat, +n: Nat, +m: Nat, +q: Nat, +sp: Nat, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +on: Bool, +near: +List<B.Way>, +j: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work,
  +ec: {V.cell(B.cells_of(w), j) == Some{B.Smelt{c, s, made, p, turn}} : Maybe<&2, B.Cell>}, +z: O.Clear(j, w), +hq: T.Le(q, 1n), +em: {made == 0n : Nat}, +ep: {p == C.steps(m) : U32}, +g: Yes(C.rule(early(n), n, m, q, 1n, Nat.add(c, s), sp))) ->
    Seen(n, j, q, sp, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)):
  match made:
    case 0n:
      self_smelt(n, m, q, sp, c, s, p, turn, on, near, j, parts, t, w, ec, z, hq, ep, g)
    case 1n+x:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Smelt{c, s, 1n+x, p, turn}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), A.succ_zero(x, em))

def self_cell(cl: Maybe<&2, B.Cell>, +n: Nat, +m: Nat, +q: Nat, +sp: Nat, +on: Bool, +near: +List<B.Way>, +j: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work,
  +ec: {V.cell(B.cells_of(w), j) == cl : Maybe<&2, B.Cell>}, +z: O.Clear(j, w), +hq: T.Le(q, 1n), k: C.Cooks(early(n), n, m, q, 1n, sp, V.core(cl))) ->
    Seen(n, j, q, sp, B.visit(cl, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)):
  match cl:
    case None{}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(None{}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Belt{a0, a1, a2}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      ((em, ep), g) = k
      self_made(a2, n, m, q, sp, a0, a1, a3, a4, on, near, j, parts, t, w, ec, z, hq, em, ep, g)
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Lanes{a0, a1, a2, a3, a4}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Flips{a0, a1, a2, a3}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Lift{+a0, +a1, +a2}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Lift{a0, a1, a2}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Tray{a0, a1, a2, a3, a4, a5}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)
    case Some{B.Still{}}:
      Empty.absurd(Seen(n, j, q, sp, B.visit(Some{B.Still{}}, Some{B.Oven{on, 1, 40, near}}, parts, t, j, w)), k)

# What the design says of j: a smelter with exact timing.
def Oven(+j: Nat, +parts: +List<B.Part>) -> Data:
  Sigma<&2, &2, Bool, on => Sigma<&2, &2, +List<B.Way>, near => {List.get(&2, B.Part, parts, j) == Some{B.Oven{on, 1, 40, near}} : Maybe<&2, B.Part>}>>

def head_one(+a: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, z: O.Clear(a, B.Work{cells, done, rest, sold, wrong, lost})) -> {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}:
  (d, (r, n)) = z
  %Equal.sym(Bool, Nat.is_eq(a, a), True{}, M.nat_same(a)) : {Nat.add(M.ones(_), V.cnt(rest, a)) == 1n : Nat}
  Equal.cong(Nat, Nat, x => 1n+x, V.cnt(rest, a), 0n, r)

def self_join(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +w: B.Work, +v: B.Work, +ek: {J.todo(k, v) == J.todo(k, w) : Nat}, +ey: {J.young(us, bound(J.todo(k, w)), v) == J.young(us, bound(J.todo(k, w)), w) : Nat},
  x: Seen(n, j, J.todo(k, w), J.young(us, bound(J.todo(k, w)), w), v)) -> Mate(n, us, j, k, v):
  (d, (m, c)) = x
  (m, (%Equal.sym(Nat, J.todo(k, v), J.todo(k, w), ek) : C.Cooks(early(n), n, m, _, J.todo(j, v), J.young(us, bound(_), v), V.core(V.cell(B.cells_of(v), j)))
    (%Equal.sym(Nat, J.todo(j, v), 0n, d) : C.Cooks(early(n), n, m, J.todo(k, w), _, J.young(us, bound(J.todo(k, w)), v), V.core(V.cell(B.cells_of(v), j)))
      (%Equal.sym(Nat, J.young(us, bound(J.todo(k, w)), v), J.young(us, bound(J.todo(k, w)), w), ey) : C.Cooks(early(n), n, m, J.todo(k, w), 0n, _, V.core(V.cell(B.cells_of(v), j)))
        c))))

def self_step(+n: Nat, +us: +List<Nat>, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: {J.todo(k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat}, +ey: {J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})) == J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}) : Nat},
  +hq: T.Le(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), 1n), +o: O.Once(a, B.Work{cells, done, a <> rest, sold, wrong, lost}), pt: Oven(a, parts), h: Mate(n, us, a, k, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Mate(n, us, a, k, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (on, (near, ep)) = pt
  (m, c) = h
  +z = {O.head_clear(a, cells, done, rest, sold, wrong, lost, o) : O.Clear(a, B.Work{cells, done, rest, sold, wrong, lost})}
  +one = {head_one(a, cells, done, rest, sold, wrong, lost, z) : {J.todo(a, B.Work{cells, done, a <> rest, sold, wrong, lost}) == 1n : Nat}}
  self_join(n, us, a, k, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), ek, ey,
    (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, a), Some{B.Oven{on, 1, 40, near}}, ep) : Seen(n, a, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), B.visit(V.cell(cells, a), _, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}))
      self_cell(V.cell(cells, a), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), on, near, a, parts, t, B.Work{cells, done, rest, sold, wrong, lost}, {==}, z, hq,
        (%one : C.Cooks(early(n), n, m, J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), _, J.young(us, bound(J.todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost})), B.Work{cells, done, a <> rest, sold, wrong, lost}), V.core(V.cell(cells, a)))
          c))))
