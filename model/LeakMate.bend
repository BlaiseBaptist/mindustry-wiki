# Smelter j beside an unloader k that finds nothing to move. Until k is due, j
# makes at most five steps of a craft. After that each step needs one coal and
# two sand, of which the at most two other unloaders us beside j take one each
# before k looks again: k would find something.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def todo(+x: Nat, +w: B.Work) -> Nat:
  V.cnt(V.todo_of(w), x)

# ---- Blocks that another one's visit leaves alone ----

def pop_go(b: Bool, +d: Nat, +r: Nat, +n: Nat, e: {False{} == b : Bool}, o: {Nat.add(d, Nat.add(Nat.add(M.ones(b), r), n)) == 1n : Nat}) -> {Nat.add(d, Nat.add(r, n)) == 1n : Nat}:
  match b:
    case True{}:
      Empty.absurd({Nat.add(d, Nat.add(r, n)) == 1n : Nat}, A.false_true(e))
    case False{}:
      o

def pop_once(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: {False{} == Nat.is_eq(a, x) : Bool}, +o: O.Once(x, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> O.Once(x, B.Work{cells, done, rest, sold, wrong, lost}):
  pop_go(Nat.is_eq(a, x), V.cnt(done, x), V.cnt(rest, x), V.nap(cells, x), e, o)

def pop_todo_go(b: Bool, +r: Nat, e: {False{} == b : Bool}) -> {Nat.add(M.ones(b), r) == r : Nat}:
  match b:
    case True{}:
      Empty.absurd({1n+r == r : Nat}, A.false_true(e))
    case False{}:
      {==}

def once_go(+x: Nat, +w: B.Work, +v: B.Work, +o: O.Once(x, w), d: S.OtherD(x, w, v)) -> O.Once(x, v):
  (p, q) = d
  O.once_passed(x, w, v, o, q)

def once_step(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: No(Nat.is_eq(a, x)), +o: O.Once(x, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> O.Once(x, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  once_go(x, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), pop_once(cells, done, rest, sold, wrong, lost, a, parts, t, x, Equal.sym(Bool, Nat.is_eq(a, x), False{}, e), o), S.visit_drop(V.cell(cells, a), List.get(&2, B.Part, parts, a), x, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e))

def lift_awake(c: Maybe<&2, B.Cell>, +e: Yes(V.lifts(c))) -> {M.ones(B.asleep(c)) == 0n : Nat}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd({M.ones(B.asleep(Some{B.Belt{a0, a1, a2}})) == 0n : Nat}, M.clash(e))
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

def cored(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Smelt{coal, sand, made, progress, turn}}:
      True{}
    case o:
      False{}

def core_awake(c: Maybe<&2, B.Cell>, +e: Yes(cored(c))) -> {M.ones(B.asleep(c)) == 0n : Nat}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd({M.ones(B.asleep(Some{B.Belt{a0, a1, a2}})) == 0n : Nat}, M.clash(e))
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

def left_go(+a: Nat, +b: Nat, +m: Nat, +n: Nat, +e: {m == 0n : Nat}, +f: {n == 0n : Nat}, +h: {Nat.add(a, m) == Nat.add(b, n) : Nat}) -> {a == b : Nat}:
  Equal.trans(Nat, a, Nat.add(a, 0n), b, Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)),
    Equal.trans(Nat, Nat.add(a, 0n), Nat.add(b, 0n), b, (%e : {Nat.add(a, _) == Nat.add(b, 0n) : Nat}
      (%f : {Nat.add(a, m) == Nat.add(b, _) : Nat}
        h)), A.add_zero(b)))

def lift_is(c: Maybe<&2, B.Cell>, +d: Maybe<&2, B.Cell>, +b: Bool, +eb: {V.lifts(c) == b : Bool}, +u: Yes(b), k: V.Still_is(b, c, d)) -> {d == c : Maybe<&2, B.Cell>}:
  match b:
    case True{}:
      k
    case False{}:
      Empty.absurd({d == c : Maybe<&2, B.Cell>}, M.clash(u))

# An unloader x keeps its cell and its place in the order.
def Alone(+x: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both({V.cell(B.cells_of(v), x) == V.cell(B.cells_of(w), x) : Maybe<&2, B.Cell>}, {todo(x, v) == todo(x, w) : Nat})

def alone_go(+x: Nat, +w: B.Work, +v: B.Work, +u: Yes(V.lifts(V.cell(B.cells_of(w), x))), o: S.OtherD(x, w, v)) -> Alone(x, w, v):
  ((d1, (d2, d3)), ((p1, p2), p3)) = o
  +s = {lift_is(V.cell(B.cells_of(w), x), V.cell(B.cells_of(v), x), V.lifts(V.cell(B.cells_of(w), x)), {==}, u, d3) : {V.cell(B.cells_of(v), x) == V.cell(B.cells_of(w), x) : Maybe<&2, B.Cell>}}
  (s, left_go(todo(x, v), todo(x, w), V.nap(B.cells_of(v), x), V.nap(B.cells_of(w), x),
    (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), x), V.cell(B.cells_of(w), x), s) : {M.ones(B.asleep(_)) == 0n : Nat}
      lift_awake(V.cell(B.cells_of(w), x), u)), lift_awake(V.cell(B.cells_of(w), x), u), p2))

def alone_pop(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: No(Nat.is_eq(a, x)), +v: B.Work, h: Alone(x, B.Work{cells, done, rest, sold, wrong, lost}, v)) -> Alone(x, B.Work{cells, done, a <> rest, sold, wrong, lost}, v):
  (s, q) = h
  (s, Equal.trans(Nat, todo(x, v), V.cnt(rest, x), Nat.add(M.ones(Nat.is_eq(a, x)), V.cnt(rest, x)), q,
    Equal.sym(Nat, Nat.add(M.ones(Nat.is_eq(a, x)), V.cnt(rest, x)), V.cnt(rest, x), pop_todo_go(Nat.is_eq(a, x), V.cnt(rest, x), Equal.sym(Bool, Nat.is_eq(a, x), False{}, e)))))

def alone_step(+cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +x: Nat, +e: No(Nat.is_eq(a, x)), +u: Yes(V.lifts(V.cell(cells, x)))) -> Alone(x, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  alone_pop(cells, done, rest, sold, wrong, lost, a, parts, t, x, e, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), alone_go(x, B.Work{cells, done, rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), u, S.visit_drop(V.cell(cells, a), List.get(&2, B.Part, parts, a), x, parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}, e)))

# ---- The unloaders beside j ----

def clock(c: Maybe<&2, B.Cell>) -> Nat:
  T.val(L.timer_of(c))

# Whether u can't act before its count reaches b, each visit to come counting eleven.
def fresh(+b: Nat, c: Maybe<&2, B.Cell>, +n: Nat) -> Bool:
  Nat.is_le(1n+Nat.add(clock(c), Nat.mul(11n, n)), b)

def young(us: +List<Nat>, +b: Nat, +w: B.Work) -> Nat:
  match us:
    case Nil{}:
      0n
    case Con{+u, r}:
      Nat.add(M.ones(fresh(b, V.cell(B.cells_of(w), u), todo(u, w))), young(r, b, w))

# What the design fixes for them.
def Fit(us: +List<Nat>, +j: Nat, +k: Nat, +parts: +List<B.Part>) -> Data:
  match us:
    case Nil{}:
      Unit
    case Con{+u, r}:
      M.Both(Sigma<&2, &2, Maybe<&2, M.Item>, set => {List.get(&2, B.Part, parts, u) == Some{B.Lifter{set, 11, 60}} : Maybe<&2, B.Part>}>,
        M.Both(M.Both(No(Nat.is_eq(j, u)), No(Nat.is_eq(k, u))), Fit(r, j, k, parts)))

def Lift(+u: Nat, +w: B.Work) -> Data:
  M.Both(Yes(V.lifts(V.cell(B.cells_of(w), u))), M.Both(T.Le(clock(V.cell(B.cells_of(w), u)), 60n), O.Once(u, w)))

def Lifts(us: +List<Nat>, +w: B.Work) -> Data:
  match us:
    case Nil{}:
      Unit
    case Con{+u, r}:
      M.Both(Lift(u, w), Lifts(r, w))

def member(us: +List<Nat>, +a: Nat) -> Bool:
  match us:
    case Nil{}:
      False{}
    case Con{+u, r}:
      Nat.is_eq(a, u) || member(r, a)

# A due visit, or a waiting one.
def Turned(b: Bool, +old: Nat, +new: Nat) -> Data:
  match b:
    case True{}:
      M.Both(T.Le(49n, old), T.Le(new, 11n))
    case False{}:
      M.Both(T.Le(new, 11n+old), T.Le(new, 60n))

def ones_up(+x: Bool, +y: Bool, h: V.Stays(x, y)) -> T.Le(M.ones(x), M.ones(y)):
  match x y:
    case False{} y:
      A.zero_le(M.ones(y))
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))

def stays_if(x: Bool, +y: Bool, h: Yes(x) -> Yes(y)) -> V.Stays(x, y):
  match x:
    case True{}:
      h({==})
    case False{}:
      Unit{}

# After its own visit, unloader a is as far from acting as before, or farther.
def fresh_own(+bt: Bool, +b: Nat, +x: Maybe<&2, B.Cell>, +y: Maybe<&2, B.Cell>, +n: Nat, +hb: T.Le(12n, b), +hn: T.Le(1n, n), h: Turned(bt, clock(x), clock(y))) ->
    T.Le(M.ones(fresh(b, x, n)), M.ones(fresh(b, y, 0n))):
  match bt:
    case True{}:
      (p, q) = h
      ones_up(fresh(b, x, n), fresh(b, y, 0n), V.stays_true(fresh(b, x, n), fresh(b, y, 0n),
        T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, [T.Claim{T.V{0n}, T.K{11n}}, T.Claim{T.K{12n}, T.V{1n}}], [clock(y), b], (q, (hb, Unit{})), {==})))
    case False{}:
      (+p, q) = h
      ones_up(fresh(b, x, n), fresh(b, y, 0n), stays_if(fresh(b, x, n), fresh(b, y, 0n), f =>
        T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.K{11n}, T.V{2n}}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Times{11n, T.V{3n}}}}, T.V{1n}}, T.Claim{T.K{11n}, T.Times{11n, T.V{3n}}}],
          [clock(y), b, clock(x), n], (p, (f, (A.mul_le_mul_l(11n, 1n, n, hn), Unit{}))), {==})))

def fresh_due(+b: Nat, +x: Maybe<&2, B.Cell>, +n: Nat, +hb: T.Le(b, 23n), +h: T.Le(49n, clock(x)), f: Yes(fresh(b, x, n))) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{11n, T.V{1n}}}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.K{49n}, T.V{0n}}],
    [clock(x), n, b], (f, (hb, (h, Unit{}))), {==}))

def none_due(c: Bool, e: Yes(c) -> Empty) -> {M.ones(c) == 0n : Nat}:
  match c:
    case True{}:
      Empty.absurd({1n == 0n : Nat}, e({==}))
    case False{}:
      {==}
