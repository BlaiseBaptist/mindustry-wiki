import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y

# What one block's update may change in another block, for every plant. x is
# the block that is watched. With fix it is no target of the update and stays as
# it is. Without it, x can only be handed something: a smelter gains coal or
# sand, a belt keeps its front item, an unloader stays the same. Either way the
# number of turns x has left is kept, and a fault stays a fault.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def No(b: Bool) -> Data:
  M.No(b)

# ---- Lists ----

def get_other(xs: +List<B.Cell>, i: Nat, x: Nat, -c: B.Cell, e: No(Nat.is_eq(i, x))) ->
    {List.get(&2, B.Cell, List.set(&2, B.Cell, xs, i, c), x) == List.get(&2, B.Cell, xs, x) : Maybe<&2, B.Cell>}:
  match xs i x:
    case Nil{} i x:
      {==}
    case Con{h, t} 0n 0n:
      Empty.absurd({Some{c} == Some{h} : Maybe<&2, B.Cell>}, A.true_false(e))
    case Con{h, t} 0n 1n+y:
      {==}
    case Con{h, t} 1n+j 0n:
      {==}
    case Con{h, t} 1n+j 1n+y:
      get_other(t, j, y, c, e)

def get_same(xs: +List<B.Cell>, i: Nat, -c: B.Cell, e: Yes(B.taken(List.get(&2, B.Cell, xs, i)))) ->
    {List.get(&2, B.Cell, List.set(&2, B.Cell, xs, i, c), i) == Some{c} : Maybe<&2, B.Cell>}:
  match xs i:
    case Nil{} i:
      Empty.absurd({None{} == Some{c} : Maybe<&2, B.Cell>}, M.clash(e))
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+j:
      get_same(t, j, c, e)

# How often x stands in the list.
def cnt(xs: +List<Nat>, +x: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{h, t}:
      Nat.add(M.ones(Nat.is_eq(h, x)), cnt(t, x))

def cnt_append(xs: +List<Nat>, +ys: +List<Nat>, +x: Nat) -> {cnt(List.append(&2, Nat, xs, ys), x) == Nat.add(cnt(xs, x), cnt(ys, x)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(Nat, Nat.add(Nat.add(M.ones(Nat.is_eq(h, x)), cnt(t, x)), cnt(ys, x)), Nat.add(M.ones(Nat.is_eq(h, x)), Nat.add(cnt(t, x), cnt(ys, x))),
        A.add_assoc(M.ones(Nat.is_eq(h, x)), cnt(t, x), cnt(ys, x))) : {Nat.add(M.ones(Nat.is_eq(h, x)), cnt(List.append(&2, Nat, t, ys), x)) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(Nat.is_eq(h, x)), n), cnt(List.append(&2, Nat, t, ys), x), Nat.add(cnt(t, x), cnt(ys, x)), cnt_append(t, ys, x))

def cell(cells: +List<B.Cell>, x: Nat) -> Maybe<&2, B.Cell>:
  List.get(&2, B.Cell, cells, x)

def nap(cells: +List<B.Cell>, x: Nat) -> Nat:
  M.ones(B.asleep(cell(cells, x)))

def wake_other(woke: Bool, +i: Nat, +todo: +List<Nat>, +x: Nat, +e: No(Nat.is_eq(i, x))) -> {cnt(M.wake(woke, i, todo), x) == cnt(todo, x) : Nat}:
  match woke:
    case True{}:
      %Equal.sym(Nat, cnt(List.append(&2, Nat, todo, [i]), x), Nat.add(cnt(todo, x), cnt([i], x)), cnt_append(todo, [i], x)) : {_ == cnt(todo, x) : Nat}
      %Equal.sym(Bool, Nat.is_eq(i, x), False{}, e) : {Nat.add(cnt(todo, x), Nat.add(M.ones(_), 0n)) == cnt(todo, x) : Nat}
      A.add_zero(cnt(todo, x))
    case False{}:
      {==}

def wake_same(woke: Bool, +i: Nat, +todo: +List<Nat>) -> {Nat.add(cnt(M.wake(woke, i, todo), i), 0n) == Nat.add(cnt(todo, i), M.ones(woke)) : Nat}:
  match woke:
    case True{}:
      %Equal.sym(Nat, cnt(List.append(&2, Nat, todo, [i]), i), Nat.add(cnt(todo, i), cnt([i], i)), cnt_append(todo, [i], i)) : {Nat.add(_, 0n) == Nat.add(cnt(todo, i), 1n) : Nat}
      %Equal.sym(Bool, Nat.is_eq(i, i), True{}, M.nat_same(i)) : {Nat.add(Nat.add(cnt(todo, i), Nat.add(M.ones(_), 0n)), 0n) == Nat.add(cnt(todo, i), 1n) : Nat}
      A.add_zero(Nat.add(cnt(todo, i), 1n))
    case False{}:
      {==}

# ---- The relation ----

type Head is Data:
  Head{item: M.Item, pos: U32}

def head(l: M.Load) -> Maybe<&2, Head>:
  match l:
    case M.Empty{}:
      None{}
    case M.One{a, p}:
      Some{Head{a, p}}
    case M.Two{a, p, b, q}:
      Some{Head{a, p}}
    case M.Three{a, p, b, q, c, r}:
      Some{Head{a, p}}

# The front item of a belt stays.
def Ahead(h: Maybe<&2, Head>, k: Maybe<&2, Head>) -> Data:
  match h:
    case None{}:
      Unit
    case Some{+x}:
      {k == Some{x} : Maybe<&2, Head>}

def Awake(old: Bool, new: Bool) -> Data:
  match old:
    case True{}:
      Unit
    case False{}:
      No(new)

# A smelter: coal, sand, silicon made, progress.
type Core is Data:
  Core{coal: Nat, sand: Nat, made: Nat, progress: U32}

def core(a: Maybe<&2, B.Cell>) -> Maybe<&2, Core>:
  match a:
    case Some{B.Smelt{c, s, m, p, t}}:
      Some{Core{c, s, m, p}}
    case o:
      None{}

# A belt: its front item, and that it sleeps.
type Row is Data:
  Row{front: Maybe<&2, Head>, sleeps: Bool}

def row(a: Maybe<&2, B.Cell>) -> Maybe<&2, Row>:
  match a:
    case Some{B.Belt{l, low, n}}:
      Some{Row{head(l), Nat.is_eq(n, 60n)}}
    case o:
      None{}

def lifts(a: Maybe<&2, B.Cell>) -> Bool:
  match a:
    case Some{B.Lift{a0, a1, a2}}:
      True{}
    case o:
      False{}

def Fuller(a: Maybe<&2, Core>, b: Maybe<&2, Core>) -> Data:
  match a:
    case None{}:
      match b:
        case None{}:
          Unit
        case Some{x}:
          Empty
    case Some{Core{+c, +s, +m, +p}}:
      match b:
        case None{}:
          Empty
        case Some{Core{+c2, +s2, +m2, +p2}}:
          M.Both(M.Both(T.Le(c, c2), T.Le(s, s2)), M.Both({m2 == m : Nat}, {p2 == p : U32}))

def Later(a: Maybe<&2, Row>, b: Maybe<&2, Row>) -> Data:
  match a:
    case None{}:
      Unit
    case Some{Row{+h, +n}}:
      match b:
        case None{}:
          Empty
        case Some{Row{+h2, +n2}}:
          M.Both(Ahead(h, h2), Awake(n, n2))

def Still_is(yes: Bool, a: Maybe<&2, B.Cell>, b: Maybe<&2, B.Cell>) -> Data:
  match yes:
    case True{}:
      {b == a : Maybe<&2, B.Cell>}
    case False{}:
      Unit

def Grown(+a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>) -> Data:
  M.Both(Fuller(core(a), core(b)), M.Both(Later(row(a), row(b)), Still_is(lifts(a), a, b)))

def ahead_refl(h: Maybe<&2, Head>) -> Ahead(h, h):
  match h:
    case None{}:
      Unit{}
    case Some{x}:
      {==}

def ahead_trans(h: Maybe<&2, Head>, k: Maybe<&2, Head>, +l: Maybe<&2, Head>, x: Ahead(h, k), +y: Ahead(k, l)) -> Ahead(h, l):
  match h:
    case None{}:
      Unit{}
    case Some{+a}:
      {(%x : Ahead(_, l) y) : Ahead(Some{a}, l)}

def awake_refl(b: Bool) -> Awake(b, b):
  match b:
    case True{}:
      Unit{}
    case False{}:
      {==}

def awake_trans(a: Bool, b: Bool, -c: Bool, x: Awake(a, b), y: Awake(b, c)) -> Awake(a, c):
  match a b:
    case True{} b:
      Unit{}
    case False{} True{}:
      Empty.absurd(No(c), A.true_false(x))
    case False{} False{}:
      y

def awake_new(a: Bool, -b: Bool, e: No(b)) -> Awake(a, b):
  match a:
    case True{}:
      Unit{}
    case False{}:
      e

def fuller_refl(a: Maybe<&2, Core>) -> Fuller(a, a):
  match a:
    case None{}:
      Unit{}
    case Some{Core{+c, +s, +m, +p}}:
      ((A.le_refl(c), A.le_refl(s)), ({==}, {==}))

def fuller_trans(a: Maybe<&2, Core>, b: Maybe<&2, Core>, c: Maybe<&2, Core>, +x: Fuller(a, b), +y: Fuller(b, c)) -> Fuller(a, c):
  match a b c:
    case None{} None{} c:
      y
    case None{} Some{b} c:
      Empty.absurd(Fuller(None{}, c), x)
    case Some{Core{+c1, +s1, +m1, +p1}} None{} c:
      Empty.absurd(Fuller(Some{Core{c1, s1, m1, p1}}, c), x)
    case Some{Core{+c1, +s1, +m1, +p1}} Some{Core{+c2, +s2, +m2, +p2}} None{}:
      y
    case Some{Core{+c1, +s1, +m1, +p1}} Some{Core{+c2, +s2, +m2, +p2}} Some{Core{+c3, +s3, +m3, +p3}}:
      ((xa, xb), (xm, xp)) = x
      ((ya, yb), (ym, yp)) = y
      ((A.le_trans(c1, c2, c3, xa, ya), A.le_trans(s1, s2, s3, xb, yb)), (Equal.trans(Nat, m3, m2, m1, ym, xm), Equal.trans(U32, p3, p2, p1, yp, xp)))

def later_refl(a: Maybe<&2, Row>) -> Later(a, a):
  match a:
    case None{}:
      Unit{}
    case Some{Row{+h, +n}}:
      (ahead_refl(h), awake_refl(n))

def later_trans(a: Maybe<&2, Row>, b: Maybe<&2, Row>, c: Maybe<&2, Row>, +x: Later(a, b), +y: Later(b, c)) -> Later(a, c):
  match a b c:
    case None{} b c:
      Unit{}
    case Some{Row{+h, +n}} None{} c:
      Empty.absurd(Later(Some{Row{h, n}}, c), x)
    case Some{Row{+h, +n}} Some{Row{+h2, +n2}} None{}:
      y
    case Some{Row{+h, +n}} Some{Row{+h2, +n2}} Some{Row{+h3, +n3}}:
      (xa, xb) = x
      (ya, yb) = y
      (ahead_trans(h, h2, h3, xa, ya), awake_trans(n, n2, n3, xb, yb))

def still_refl(b: Bool, -a: Maybe<&2, B.Cell>) -> Still_is(b, a, a):
  match b:
    case True{}:
      {==}
    case False{}:
      Unit{}

def still_trans(u: Bool, +a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, +e: {lifts(a) == u : Bool}, +x: Still_is(u, a, b), +y: Still_is(lifts(b), b, c)) -> Still_is(u, a, c):
  match u:
    case True{}:
      Equal.trans(Maybe<&2, B.Cell>, c, b, a, (%e : Still_is(_, b, c)
        %x : Still_is(lifts(_), b, c)
        y), x)
    case False{}:
      Unit{}

def grown_refl(+a: Maybe<&2, B.Cell>) -> Grown(a, a):
  (fuller_refl(core(a)), (later_refl(row(a)), still_refl(lifts(a), a)))

def grown_trans(+a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, x: Grown(a, b), y: Grown(b, c)) -> Grown(a, c):
  (x1, (x2, x3)) = x
  (y1, (y2, y3)) = y
  (fuller_trans(core(a), core(b), core(c), x1, y1), (later_trans(row(a), row(b), row(c), x2, y2), still_trans(lifts(a), a, b, c, {==}, x3, y3)))

# x before and after: the same with fix, otherwise at most fuller.
def Keep(fix: Bool, +a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>) -> Data:
  match fix:
    case True{}:
      {b == a : Maybe<&2, B.Cell>}
    case False{}:
      Grown(a, b)

def keep_refl(fix: Bool, +a: Maybe<&2, B.Cell>) -> Keep(fix, a, a):
  match fix:
    case True{}:
      {==}
    case False{}:
      grown_refl(a)

def keep_trans(fix: Bool, +a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, x: Keep(fix, a, b), y: Keep(fix, b, c)) -> Keep(fix, a, c):
  match fix:
    case True{}:
      Equal.trans(Maybe<&2, B.Cell>, c, b, a, y, x)
    case False{}:
      grown_trans(a, b, c, x, y)

def keep_is(fix: Bool, +a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +e: {b == a : Maybe<&2, B.Cell>}) -> Keep(fix, a, b):
  %Equal.sym(Maybe<&2, B.Cell>, b, a, e) : Keep(fix, a, _)
  keep_refl(fix, a)

def Stays(a: Bool, b: Bool) -> Data:
  match a:
    case True{}:
      Yes(b)
    case False{}:
      Unit

def stays_refl(a: Bool) -> Stays(a, a):
  match a:
    case True{}:
      {==}
    case False{}:
      Unit{}

def stays_trans(a: Bool, b: Bool, -c: Bool, x: Stays(a, b), y: Stays(b, c)) -> Stays(a, c):
  match a b:
    case False{} b:
      Unit{}
    case True{} False{}:
      Empty.absurd(Yes(c), M.clash(x))
    case True{} True{}:
      y

def stays_true(a: Bool, -b: Bool, e: Yes(b)) -> Stays(a, b):
  match a:
    case True{}:
      e
    case False{}:
      Unit{}

def failed(w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      lost || wrong

def todo_of(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      todo

def done_of(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      done

# The turns x has left, counting the one it gets when it wakes.
def left(+x: Nat, +w: B.Work) -> Nat:
  Nat.add(cnt(todo_of(w), x), nap(B.cells_of(w), x))

def Rel(fix: Bool, +x: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both(M.Both({done_of(v) == done_of(w) : +List<Nat>}, {left(x, v) == left(x, w) : Nat}),
    M.Both(Keep(fix, cell(B.cells_of(w), x), cell(B.cells_of(v), x)), Stays(failed(w), failed(v))))

def rel_refl(+fix: Bool, +x: Nat, +w: B.Work) -> Rel(fix, x, w, w):
  (({==}, {==}), (keep_refl(fix, cell(B.cells_of(w), x)), stays_refl(failed(w))))

def rel_trans(+fix: Bool, +x: Nat, +w: B.Work, +v: B.Work, +u: B.Work, a: Rel(fix, x, w, v), b: Rel(fix, x, v, u)) -> Rel(fix, x, w, u):
  ((a1, a2), (a3, a4)) = a
  ((b1, b2), (b3, b4)) = b
  ((Equal.trans(+List<Nat>, done_of(u), done_of(v), done_of(w), b1, a1), Equal.trans(Nat, left(x, u), left(x, v), left(x, w), b2, a2)),
    (keep_trans(fix, cell(B.cells_of(w), x), cell(B.cells_of(v), x), cell(B.cells_of(u), x), a3, b3), stays_trans(failed(w), failed(v), failed(u), a4, b4)))

def rel_lose(+fix: Bool, +x: Nat, w: B.Work) -> Rel(fix, x, w, B.lose(w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (({==}, {==}), (keep_refl(fix, cell(cells, x)), stays_true(lost || wrong, True{}, {==})))

def or_true(b: Bool) -> Yes(b || True{}):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def rel_ship(+fix: Bool, +x: Nat, i: M.Item, w: B.Work) -> Rel(fix, x, w, B.ship(i, w)):
  match i w:
    case M.Silicon{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (({==}, {==}), (keep_refl(fix, cell(cells, x)), stays_refl(lost || wrong)))
    case M.Coal{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (({==}, {==}), (keep_refl(fix, cell(cells, x)), stays_true(lost || wrong, lost || True{}, or_true(lost))))
    case M.Sand{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (({==}, {==}), (keep_refl(fix, cell(cells, x)), stays_true(lost || wrong, lost || True{}, or_true(lost))))

def asleep_no(c: B.Cell, e: No(B.asleep(Some{c}))) -> {M.ones(B.asleep(Some{c})) == 0n : Nat}:
  %Equal.sym(Bool, B.asleep(Some{c}), False{}, e) : {M.ones(_) == 0n : Nat}
  {==}

# A cell is written that may be the one of x.
def put_go(b: Bool, +fix: Bool, +x: Nat, +i: Nat, +c: B.Cell, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, x) == b : Bool}, +has: Yes(B.taken(cell(cells, i))), +g: Grown(cell(cells, i), Some{c}), +z: No(B.asleep(Some{c})), +off: Yes(Bool.not(fix && b))) ->
    Rel(fix, x, B.Work{cells, done, todo, sold, wrong, lost}, B.put(i, c, B.asleep(cell(cells, i)), B.Work{cells, done, todo, sold, wrong, lost})):
  match b:
    case False{}:
      +s = {get_other(cells, i, x, c, e) : {cell(List.set(&2, B.Cell, cells, i, c), x) == cell(cells, x) : Maybe<&2, B.Cell>}}
      (({==}, (%Equal.sym(Maybe<&2, B.Cell>, cell(List.set(&2, B.Cell, cells, i, c), x), cell(cells, x), s) :
          {Nat.add(cnt(M.wake(B.asleep(cell(cells, i)), i, todo), x), M.ones(B.asleep(_))) == Nat.add(cnt(todo, x), nap(cells, x)) : Nat}
        Equal.cong(Nat, Nat, n => Nat.add(n, nap(cells, x)), cnt(M.wake(B.asleep(cell(cells, i)), i, todo), x), cnt(todo, x), wake_other(B.asleep(cell(cells, i)), i, todo, x, e)))),
        (keep_is(fix, cell(cells, x), cell(List.set(&2, B.Cell, cells, i, c), x), s), stays_refl(lost || wrong)))
    case True{}:
      match fix:
        case True{}:
          Empty.absurd(Rel(True{}, x, B.Work{cells, done, todo, sold, wrong, lost}, B.put(i, c, B.asleep(cell(cells, i)), B.Work{cells, done, todo, sold, wrong, lost})), M.clash(off))
        case False{}:
          +s = {get_same(cells, i, c, has) : {cell(List.set(&2, B.Cell, cells, i, c), i) == Some{c} : Maybe<&2, B.Cell>}}
          %M.nat_sound(i, x, e) : Rel(False{}, _, B.Work{cells, done, todo, sold, wrong, lost}, B.put(i, c, B.asleep(cell(cells, i)), B.Work{cells, done, todo, sold, wrong, lost}))
          (({==}, (%Equal.sym(Maybe<&2, B.Cell>, cell(List.set(&2, B.Cell, cells, i, c), i), Some{c}, s) :
              {Nat.add(cnt(M.wake(B.asleep(cell(cells, i)), i, todo), i), M.ones(B.asleep(_))) == Nat.add(cnt(todo, i), nap(cells, i)) : Nat}
            %Equal.sym(Nat, M.ones(B.asleep(Some{c})), 0n, asleep_no(c, z)) : {Nat.add(cnt(M.wake(B.asleep(cell(cells, i)), i, todo), i), _) == Nat.add(cnt(todo, i), nap(cells, i)) : Nat}
            wake_same(B.asleep(cell(cells, i)), i, todo))),
            ((%Equal.sym(Maybe<&2, B.Cell>, cell(List.set(&2, B.Cell, cells, i, c), i), Some{c}, s) : Grown(cell(cells, i), _)
              g), stays_refl(lost || wrong)))

def put_rel(+fix: Bool, +x: Nat, +i: Nat, +c: B.Cell, w: B.Work, +has: Yes(B.taken(cell(B.cells_of(w), i))), +g: Grown(cell(B.cells_of(w), i), Some{c}), +z: No(B.asleep(Some{c})),
  +off: Yes(Bool.not(fix && Nat.is_eq(i, x)))) -> Rel(fix, x, w, B.put(i, c, B.asleep(cell(B.cells_of(w), i)), w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      put_go(Nat.is_eq(i, x), fix, x, i, c, cells, done, todo, sold, wrong, lost, {==}, has, g, z, off)

# ---- Handing an item over ----

def TakeOk(+a: Maybe<&2, B.Cell>, got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+c}:
      M.Both(M.Both(Yes(B.taken(a)), Grown(a, Some{c})), No(B.asleep(Some{c})))

def guard_ok(ok: Bool, +a: Maybe<&2, B.Cell>, +c: B.Cell, +g: TakeOk(a, Some{c})) -> TakeOk(a, B.guard(ok, c)):
  match ok:
    case True{}:
      g
    case False{}:
      Unit{}

def BeltOk(+load: M.Load, got: Maybe<&2, M.Load>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+l}:
      Ahead(head(load), head(l))

def push_ok(load: M.Load, item: M.Item, y: U32) -> BeltOk(load, M.push(load, item, y)):
  match load:
    case M.Empty{}:
      Unit{}
    case M.One{a, p}:
      {==}
    case M.Two{a, p, b, q}:
      {==}
    case M.Three{a, p, b, q, c, r}:
      Unit{}

def belted_ok(got: Maybe<&2, M.Load>, +load: M.Load, +low: U32, +nap0: Nat, +y: U32, +ok: BeltOk(load, got)) -> TakeOk(Some{B.Belt{load, low, nap0}}, B.belted(got, y)):
  match got:
    case None{}:
      Unit{}
    case Some{+l}:
      (({==}, (Unit{}, ((ok, awake_new(Nat.is_eq(nap0, 60n), False{}, {==})), Unit{}))), {==})

def belt_in_ok(free: Bool, +load: M.Load, +low: U32, +nap0: Nat, +item: M.Item, +y: U32) -> TakeOk(Some{B.Belt{load, low, nap0}}, B.belt_in(free, load, item, y, low)):
  match free:
    case False{}:
      Unit{}
    case True{}:
      belted_ok(M.push(load, item, y), load, low, nap0, low, push_ok(load, item, y))

def belt_ok(e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +low: U32, +nap0: Nat, +item: M.Item) -> TakeOk(Some{B.Belt{load, low, nap0}}, B.belt_take(e, armored, belt, load, item, low)):
  match e:
    case M.Into{k, +side}:
      belt_in_ok(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, low, nap0, item, M.entry(side))
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def oven_ok(+coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, item: M.Item) -> TakeOk(Some{B.Smelt{coal, sand, made, progress, turn}}, B.oven_take(coal, sand, made, progress, turn, item)):
  match item:
    case M.Coal{}:
      guard_ok(Nat.is_lt(coal, 10n), Some{B.Smelt{coal, sand, made, progress, turn}}, B.Smelt{1n+coal, sand, made, progress, turn},
        (({==}, (((A.le_succ(coal), A.le_refl(sand)), ({==}, {==})), (Unit{}, Unit{}))), {==}))
    case M.Sand{}:
      guard_ok(Nat.is_lt(sand, 10n), Some{B.Smelt{coal, sand, made, progress, turn}}, B.Smelt{coal, 1n+sand, made, progress, turn},
        (({==}, (((A.le_refl(coal), A.le_succ(sand)), ({==}, {==})), (Unit{}, Unit{}))), {==}))
    case M.Silicon{}:
      Unit{}

def hub_ok(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +f: B.From, +item: M.Item, +s: Nat, +c: Nat, +i: Nat) ->
    TakeOk(Some{B.Held{held, from, gate, age, s, c, i}}, B.hub_take(held, f, item, s, c, i)):
  match held:
    case None{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})
    case Some{x}:
      Unit{}

def stock_ok(ok: Bool, item: M.Item, +s: Nat, +c: Nat, +i: Nat, +tk: M.Item, +turn: Nat, +buf: +List<B.Parcel>, +count: Nat, +had: Bool) ->
    TakeOk(Some{B.Stock{s, c, i, tk, turn, buf, count, had}}, B.guard(ok, B.stock_add(item, s, c, i, tk, turn, buf, count, had))):
  match ok item:
    case False{} item:
      Unit{}
    case True{} M.Sand{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})
    case True{} M.Coal{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})
    case True{} M.Silicon{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})

def tray_ok(ok: Bool, +last: Maybe<&2, M.Item>, +full: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat) ->
    TakeOk(Some{B.Tray{last, count, full, cool, warm, turn}}, B.tray_in(ok, item, count, cool, warm, turn)):
  match ok:
    case True{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})
    case False{}:
      Unit{}

def cross_ok(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, dir: Game.Rot, +item: M.Item, +tock: Bool) ->
    TakeOk(Some{B.Lanes{seen, e, n, w, s}}, B.cross_take(near, seen, e, n, w, s, dir, item, tock)):
  match dir:
    case Game.East{}:
      guard_ok(B.lane_ok(e, B.pick4(near, Game.East{})), Some{B.Lanes{seen, e, n, w, s}}, B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, (({==}, (Unit{}, (Unit{}, Unit{}))), {==}))
    case Game.North{}:
      guard_ok(B.lane_ok(n, B.pick4(near, Game.North{})), Some{B.Lanes{seen, e, n, w, s}}, B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, (({==}, (Unit{}, (Unit{}, Unit{}))), {==}))
    case Game.West{}:
      guard_ok(B.lane_ok(w, B.pick4(near, Game.West{})), Some{B.Lanes{seen, e, n, w, s}}, B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, (({==}, (Unit{}, (Unit{}, Unit{}))), {==}))
    case Game.South{}:
      guard_ok(B.lane_ok(s, B.pick4(near, Game.South{})), Some{B.Lanes{seen, e, n, w, s}}, B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, (({==}, (Unit{}, (Unit{}, Unit{}))), {==}))

def take_ok(part: Maybe<&2, B.Part>, a: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) -> TakeOk(a, B.take(part, a, dir, f, item, tock)):
  match part:
    case None{}:
      Unit{}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
      match a:
        case None{}:
          Unit{}
        case Some{B.Belt{+a0, +a1, +a2}}:
          belt_ok(M.meet(0n, dir, b2), b1, B.belt_of(f), a0, a1, a2, item)
        case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
          Unit{}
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
    case Some{B.Oven{+b0, +b1, +b2, +b3}}:
      match a:
        case None{}:
          Unit{}
        case Some{B.Belt{+a0, +a1, +a2}}:
          Unit{}
        case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
          oven_ok(a0, a1, a2, a3, a4, item)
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
    case Some{B.Hub{+b0}}:
      match a:
        case None{}:
          Unit{}
        case Some{B.Belt{+a0, +a1, +a2}}:
          Unit{}
        case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
          Unit{}
        case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
          hub_ok(a0, a1, a2, a3, f, item, a4, a5, a6)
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
    case Some{B.Cross{+b0}}:
      match a:
        case None{}:
          Unit{}
        case Some{B.Belt{+a0, +a1, +a2}}:
          Unit{}
        case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
          Unit{}
        case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
          Unit{}
        case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
          cross_ok(b0, a0, a1, a2, a3, a4, dir, item, tock)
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
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
      match a:
        case None{}:
          Unit{}
        case Some{B.Belt{+a0, +a1, +a2}}:
          Unit{}
        case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
          Unit{}
        case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
          Unit{}
        case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
          Unit{}
        case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
          stock_ok(Nat.is_lt(Nat.add(a0, Nat.add(a1, a2)), 10n) && (B.link_of(f) || B.not_ahead(b2, dir)), item, a0, a1, a2, a3, a4, a5, a6, a7)
        case Some{B.Flips{+a0, +a1, +a2, +a3}}:
          Unit{}
        case Some{B.Lift{+a0, +a1, +a2}}:
          Unit{}
        case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Gate{+b0, +b1, +b2}}:
      Unit{}
    case Some{B.Lifter{+b0, +b1, +b2}}:
      Unit{}
    case Some{B.Stack{+b0, +b1, +b2}}:
      match a:
        case None{}:
          Unit{}
        case Some{B.Belt{+a0, +a1, +a2}}:
          Unit{}
        case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
          Unit{}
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
          tray_ok(B.loads(b0) && (Nat.is_eq(a4, 0n) && ((Nat.is_eq(a1, 0n) || B.is_item(a0, item)) && (Nat.is_lt(a1, 10n) && Bool.not(B.is_place(b1, B.index_of(f)))))), a0, a2, item, a1, a3, a4, a5)
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Sink{}}:
      Unit{}
    case Some{B.Fixed{}}:
      Unit{}

# Whether x can't be changed by an item handed to block me. A smelter takes no silicon.
def spurns(p: Maybe<&2, B.Part>, item: M.Item) -> Bool:
  match p item:
    case Some{B.Oven{on, gain, full, near}} M.Silicon{}:
      True{}
    case _ _:
      False{}

def safe(fix: Bool, +x: Nat, +parts: +List<B.Part>, +me: Maybe<&2, Nat>, +item: M.Item) -> Bool:
  match fix:
    case True{}:
      Bool.not(B.is_at(me, x)) || spurns(B.part_at(parts, me), item)
    case False{}:
      True{}

def or_drop(+a: Bool, e: Yes(a || Bool.not(True{}))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def or_r(a: Bool, -b: Bool, e: Yes(b)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def stored_go(b: Bool, +fix: Bool, +x: Nat, got: Maybe<&2, B.Cell>, +me: Maybe<&2, Nat>, +w: B.Work, +tk: TakeOk(B.cell_at(B.cells_of(w), me), got),
  +e: {B.is_at(me, x) == b : Bool}, +off: Yes(Bool.not(fix && b) || Bool.not(B.taken(got)))) -> Rel(fix, x, w, B.stored(got, B.asleep(B.cell_at(B.cells_of(w), me)), me, w)):
  match got:
    case None{}:
      rel_lose(fix, x, w)
    case Some{+c}:
      match me:
        case None{}:
          rel_lose(fix, x, w)
        case Some{+i}:
          ((t, g), z) = tk
          put_rel(fix, x, i, c, w, t, g, z, (%Equal.sym(Bool, Nat.is_eq(i, x), b, e) : Yes(Bool.not(fix && _))
            or_drop(Bool.not(fix && b), off)))

def spurned(p: Maybe<&2, B.Part>, a: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, item: M.Item, +tock: Bool, e: Yes(spurns(p, item))) -> Yes(Bool.not(B.taken(B.take(p, a, dir, f, item, tock)))):
  match p:
    case None{}:
      {==}
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
      Empty.absurd(Yes(Bool.not(B.taken(B.take(Some{B.Track{b0, b1, b2, b3, b4}}, a, dir, f, item, tock)))), M.clash(e))
    case Some{B.Oven{+b0, +b1, +b2, +b3}}:
      match a:
        case None{}:
          {==}
        case Some{B.Belt{+a0, +a1, +a2}}:
          {==}
        case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
          match item:
            case M.Silicon{}:
              {==}
            case M.Coal{}:
              Empty.absurd(Yes(Bool.not(B.taken(B.take(Some{B.Oven{b0, b1, b2, b3}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, dir, f, M.Coal{}, tock)))), M.clash(e))
            case M.Sand{}:
              Empty.absurd(Yes(Bool.not(B.taken(B.take(Some{B.Oven{b0, b1, b2, b3}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, dir, f, M.Sand{}, tock)))), M.clash(e))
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
    case Some{B.Hub{+b0}}:
      Empty.absurd(Yes(Bool.not(B.taken(B.take(Some{B.Hub{b0}}, a, dir, f, item, tock)))), M.clash(e))
    case Some{B.Cross{+b0}}:
      Empty.absurd(Yes(Bool.not(B.taken(B.take(Some{B.Cross{b0}}, a, dir, f, item, tock)))), M.clash(e))
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
      Empty.absurd(Yes(Bool.not(B.taken(B.take(Some{B.Span{b0, b1, b2, b3, b4}}, a, dir, f, item, tock)))), M.clash(e))
    case Some{B.Gate{+b0, +b1, +b2}}:
      {==}
    case Some{B.Lifter{+b0, +b1, +b2}}:
      {==}
    case Some{B.Stack{+b0, +b1, +b2}}:
      Empty.absurd(Yes(Bool.not(B.taken(B.take(Some{B.Stack{b0, b1, b2}}, a, dir, f, item, tock)))), M.clash(e))
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def taking(+parts: +List<B.Part>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, item: M.Item, +tock: Bool, +w: B.Work) -> Maybe<&2, B.Cell>:
  B.take(B.part_at(parts, me), B.cell_at(B.cells_of(w), me), dir, f, item, tock)

# The item goes into block me, which is no sorter or gate.
def rest_go(fix: Bool, b: Bool, +x: Nat, +parts: +List<B.Part>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +w: B.Work,
  +tk: TakeOk(B.cell_at(B.cells_of(w), me), taking(parts, me, dir, f, item, tock, w)),
  +e: {B.is_at(me, x) == b : Bool}, +off: Yes(safe(fix, x, parts, me, item))) ->
    Rel(fix, x, w, B.stored(taking(parts, me, dir, f, item, tock, w), B.asleep(B.cell_at(B.cells_of(w), me)), me, w)):
  match fix b:
    case False{} +b:
      stored_go(b, False{}, x, taking(parts, me, dir, f, item, tock, w), me, w, tk, e, {==})
    case True{} False{}:
      stored_go(False{}, True{}, x, taking(parts, me, dir, f, item, tock, w), me, w, tk, e, {==})
    case True{} True{}:
      stored_go(True{}, True{}, x, taking(parts, me, dir, f, item, tock, w), me, w, tk, e, spurned(B.part_at(parts, me), B.cell_at(B.cells_of(w), me), dir, f, item, tock,
        (%e : Yes(Bool.not(_) || spurns(B.part_at(parts, me), item))
          off)))

def rest_rel(+fix: Bool, +x: Nat, +parts: +List<B.Part>, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +a: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +w: B.Work,
  +ep: {B.part_at(parts, me) == part : Maybe<&2, B.Part>}, +ea: {B.cell_at(B.cells_of(w), me) == a : Maybe<&2, B.Cell>}, +off: Yes(safe(fix, x, parts, me, item))) ->
    Rel(fix, x, w, B.stored(B.take(part, a, dir, f, item, tock), B.asleep(a), me, w)):
  %ep : Rel(fix, x, w, B.stored(B.take(_, a, dir, f, item, tock), B.asleep(a), me, w))
  %ea : Rel(fix, x, w, B.stored(B.take(B.part_at(parts, me), _, dir, f, item, tock), B.asleep(_), me, w))
  rest_go(fix, B.is_at(me, x), x, parts, me, dir, f, item, tock, w, take_ok(B.part_at(parts, me), B.cell_at(B.cells_of(w), me), dir, f, item, tock), {==}, off)

# ---- Sorters and gates ----

# Block x is behind no sorter or gate.
def away(m: Maybe<&2, Nat>, +x: Nat) -> Bool:
  Bool.not(B.is_at(m, x))

def bare(p: B.Part, +x: Nat) -> Bool:
  match p:
    case B.Gate{kind, item, B.Four{e, n, w, s}}:
      away(e, x) && (away(n, x) && (away(w, x) && away(s, x)))
    case o:
      True{}

def bares(ps: +List<B.Part>, +x: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      bare(p, x) && bares(r, x)

def open(fix: Bool, ps: +List<B.Part>, +x: Nat) -> Bool:
  match fix:
    case True{}:
      bares(ps, x)
    case False{}:
      True{}

def bare_m(p: Maybe<&2, B.Part>, +x: Nat) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{q}:
      bare(q, x)

def bares_get(ps: +List<B.Part>, k: Nat, +x: Nat, +h: Yes(bares(ps, x))) -> Yes(bare_m(List.get(&2, B.Part, ps, k), x)):
  match ps k:
    case Nil{} k:
      {==}
    case Con{+p, +r} 0n:
      M.left(bare(p, x), bares(r, x), h)
    case Con{+p, +r} 1n+j:
      bares_get(r, j, x, M.right(bare(p, x), bares(r, x), h))

def bares_at(+ps: +List<B.Part>, me: Maybe<&2, Nat>, +x: Nat, +h: Yes(bares(ps, x))) -> Yes(bare_m(B.part_at(ps, me), x)):
  match me:
    case None{}:
      {==}
    case Some{k}:
      bares_get(ps, k, x, h)

def pick_away(near: B.Four, d: Game.Rot, +x: Nat, +h: Yes(bare(B.Gate{B.Over{}, None{}, near}, x))) -> Yes(away(B.pick4(near, d), x)):
  match near d:
    case B.Four{+e, +n, +w, +s} Game.East{}:
      M.left(away(e, x), away(n, x) && (away(w, x) && away(s, x)), h)
    case B.Four{+e, +n, +w, +s} Game.North{}:
      M.left(away(n, x), away(w, x) && away(s, x), M.right(away(e, x), away(n, x) && (away(w, x) && away(s, x)), h))
    case B.Four{+e, +n, +w, +s} Game.West{}:
      M.left(away(w, x), away(s, x), M.right(away(n, x), away(w, x) && away(s, x), M.right(away(e, x), away(n, x) && (away(w, x) && away(s, x)), h)))
    case B.Four{+e, +n, +w, +s} Game.South{}:
      M.right(away(w, x), away(s, x), M.right(away(n, x), away(w, x) && away(s, x), M.right(away(e, x), away(n, x) && (away(w, x) && away(s, x)), h)))

def target_away(+near: B.Four, p: B.Pick, +x: Nat, +h: Yes(bare(B.Gate{B.Over{}, None{}, near}, x))) -> Yes(away(B.target(near, p), x)):
  match p:
    case B.Stay{}:
      {==}
    case B.Go{t, f}:
      pick_away(near, t, x, h)

def bare_same(kind: B.Valve, item: Maybe<&2, M.Item>, near: B.Four, -x: Nat, h: Yes(bare(B.Gate{kind, item, near}, x))) -> Yes(bare(B.Gate{B.Over{}, None{}, near}, x)):
  match near:
    case B.Four{e, n, w, s}:
      h

def or_l(a: Bool, -b: Bool, e: Yes(a)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{} || b), M.clash(e))

def next_safe(fix: Bool, +x: Nat, +parts: +List<B.Part>, +me: Maybe<&2, Nat>, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +p: B.Pick, +item: M.Item,
  +ep: {B.part_at(parts, me) == Some{B.Gate{kind, set, near}} : Maybe<&2, B.Part>}, +h: Yes(open(fix, parts, x))) -> Yes(safe(fix, x, parts, B.target(near, p), item)):
  match fix:
    case False{}:
      {==}
    case True{}:
      or_l(away(B.target(near, p), x), spurns(B.part_at(parts, B.target(near, p)), item), target_away(near, p, x, bare_same(kind, set, near, x,
        (%ep : Yes(bare_m(_, x))
          bares_at(parts, me, x, h)))))

def not_at(a: Bool, e: Yes(Bool.not(a) || False{})) -> Yes(Bool.not(a)):
  match a:
    case True{}:
      e
    case False{}:
      {==}

def flip_off(fix: Bool, +x: Nat, +parts: +List<B.Part>, +i: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +item: M.Item,
  +ep: {B.part_at(parts, Some{i}) == Some{B.Gate{kind, set, near}} : Maybe<&2, B.Part>}, +off: Yes(safe(fix, x, parts, Some{i}, item))) -> Yes(Bool.not(fix && Nat.is_eq(i, x))):
  match fix:
    case False{}:
      {==}
    case True{}:
      not_at(Nat.is_eq(i, x), (%ep : Yes(Bool.not(Nat.is_eq(i, x)) || spurns(_, item))
        off))

def flips_take(e: Bool, n: Bool, w: Bool, s: Bool, d: Game.Rot) -> TakeOk(Some{B.Flips{e, n, w, s}}, Some{B.toggle(B.Sides{e, n, w, s}, d)}):
  match d:
    case Game.East{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})
    case Game.North{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})
    case Game.West{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})
    case Game.South{}:
      (({==}, (Unit{}, (Unit{}, Unit{}))), {==})

def put_tk(+fix: Bool, +x: Nat, +i: Nat, +c: B.Cell, +w: B.Work, tk: TakeOk(cell(B.cells_of(w), i), Some{c}),
  +off: Yes(Bool.not(fix && Nat.is_eq(i, x)))) -> Rel(fix, x, w, B.put(i, c, B.asleep(cell(B.cells_of(w), i)), w)):
  ((t, g), z) = tk
  put_rel(fix, x, i, c, w, t, g, z, off)

def put_is(+fix: Bool, +x: Nat, +i: Nat, +c: B.Cell, +a: Maybe<&2, B.Cell>, +w: B.Work, +ea: {cell(B.cells_of(w), i) == a : Maybe<&2, B.Cell>}, tk: TakeOk(a, Some{c}),
  +off: Yes(Bool.not(fix && Nat.is_eq(i, x)))) -> Rel(fix, x, w, B.put(i, c, B.asleep(a), w)):
  %ea : Rel(fix, x, w, B.put(i, c, B.asleep(_), w))
  put_tk(fix, x, i, c, w, (%Equal.sym(Maybe<&2, B.Cell>, cell(B.cells_of(w), i), a, ea) : TakeOk(_, Some{c})
    tk), off)

def flip_rel(p: B.Pick, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +me: Maybe<&2, Nat>, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +item: M.Item, +e: Bool, +n: Bool, +w2: Bool, +s: Bool, +w: B.Work,
  +ep: {B.part_at(parts, me) == Some{B.Gate{kind, set, near}} : Maybe<&2, B.Part>}, +ea: {B.cell_at(B.cells_of(w), me) == Some{B.Flips{e, n, w2, s}} : Maybe<&2, B.Cell>},
  +off: Yes(safe(fix, x, parts, me, item))) -> Rel(fix, x, w, B.flip(me, p, B.Sides{e, n, w2, s}, w)):
  match p:
    case B.Stay{}:
      rel_refl(fix, x, w)
    case B.Go{turn, None{}}:
      rel_refl(fix, x, w)
    case B.Go{turn, Some{+d}}:
      match me:
        case None{}:
          rel_lose(fix, x, w)
        case Some{+i}:
          put_is(fix, x, i, B.toggle(B.Sides{e, n, w2, s}, d), Some{B.Flips{e, n, w2, s}}, w, ea, flips_take(e, n, w2, s, d), flip_off(fix, x, parts, i, kind, set, near, item, ep, off))


def hand_rel(fuel: Nat, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, +a: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  +ep: {B.part_at(parts, me) == part : Maybe<&2, B.Part>}, +ea: {B.cell_at(B.cells_of(w), me) == a : Maybe<&2, B.Cell>}, +op: Yes(open(fix, parts, x)), +off: Yes(safe(fix, x, parts, me, item))) ->
    Rel(fix, x, w, B.hand(fuel, parts, t, me, part, a, dir, f, item, w)):
  match fuel:
    case 0n:
      rel_lose(fix, x, w)
    case 1n++p:
      match part:
        case None{}:
          rest_rel(fix, x, parts, me, None{}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Gate{+kind, +set, +near}}:
          match a:
            case None{}:
              rel_lose(fix, x, w)
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +cs = {B.cells_of(w) : +List<B.Cell>}
              +pick = {B.plan(kind, B.straight(kind, set, item), dir,
                B.accepts(p, parts, cs, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cs, B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
                B.accepts(p, parts, cs, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cs, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
                B.accepts(p, parts, cs, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cs, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item),
                B.Sides{e, n, w2, s}) : B.Pick}
              +v = {B.flip(me, pick, B.Sides{e, n, w2, s}, w) : B.Work}
              +to = {B.target(near, pick) : Maybe<&2, Nat>}
              rel_trans(fix, x, w, v, B.hand(p, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(v), to), B.heading(pick, dir), B.onward(me, kind, f), item, v),
                flip_rel(pick, fix, x, parts, me, kind, set, near, item, e, n, w2, s, w, ep, ea, off),
                hand_rel(p, fix, x, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(v), to), B.heading(pick, dir), B.onward(me, kind, f), item, v, {==}, {==}, op,
                  next_safe(fix, x, parts, me, kind, set, near, pick, item, ep, op)))
            case Some{B.Belt{+a0, +a1, +a2}}:
              rel_lose(fix, x, w)
            case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
              rel_lose(fix, x, w)
            case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
              rel_lose(fix, x, w)
            case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
              rel_lose(fix, x, w)
            case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
              rel_lose(fix, x, w)
            case Some{B.Lift{+a0, +a1, +a2}}:
              rel_lose(fix, x, w)
            case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
              rel_lose(fix, x, w)
            case Some{B.Still{}}:
              rel_lose(fix, x, w)
        case Some{B.Sink{}}:
          rel_ship(fix, x, item, w)
        case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
          rest_rel(fix, x, parts, me, Some{B.Track{b0, b1, b2, b3, b4}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Oven{+b0, +b1, +b2, +b3}}:
          rest_rel(fix, x, parts, me, Some{B.Oven{b0, b1, b2, b3}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Hub{+b0}}:
          rest_rel(fix, x, parts, me, Some{B.Hub{b0}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Cross{+b0}}:
          rest_rel(fix, x, parts, me, Some{B.Cross{b0}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
          rest_rel(fix, x, parts, me, Some{B.Span{b0, b1, b2, b3, b4}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Lifter{+b0, +b1, +b2}}:
          rest_rel(fix, x, parts, me, Some{B.Lifter{b0, b1, b2}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Stack{+b0, +b1, +b2}}:
          rest_rel(fix, x, parts, me, Some{B.Stack{b0, b1, b2}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)
        case Some{B.Fixed{}}:
          rest_rel(fix, x, parts, me, Some{B.Fixed{}}, a, dir, f, item, B.tock_of(t), w, ep, ea, off)

def RelM(fix: Bool, +x: Nat, +w: B.Work, got: Maybe<&2, B.Work>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+v}:
      Rel(fix, x, w, v)

def sent_rel(ok: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  +op: Yes(open(fix, parts, x)), +off: Yes(safe(fix, x, parts, to, item))) -> RelM(fix, x, w, B.sent(ok, parts, t, to, dir, f, item, w)):
  match ok:
    case True{}:
      hand_rel(3n, fix, x, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, {==}, {==}, op, off)
    case False{}:
      Unit{}

def give_rel(+fix: Bool, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  +op: Yes(open(fix, parts, x)), +off: Yes(safe(fix, x, parts, to, item))) -> RelM(fix, x, w, B.give(parts, t, to, dir, f, item, w)):
  sent_rel(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), fix, x, parts, t, to, dir, f, item, w, op, off)

# ---- Belts ----

def RelV(fix: Bool, +x: Nat, +w: B.Work, r: B.Moved) -> Data:
  match r:
    case B.Moved{c, +v}:
      Rel(fix, x, w, v)

def relv_trans(+fix: Bool, +x: Nat, +w: B.Work, +v: B.Work, r: B.Moved, a: Rel(fix, x, w, v), b: RelV(fix, x, v, r)) -> RelV(fix, x, w, r):
  match r:
    case B.Moved{c, +u}:
      rel_trans(fix, x, w, v, u, a, b)

# x is not m.
def beyond(fix: Bool, m: Maybe<&2, Nat>, +x: Nat) -> Bool:
  match fix:
    case True{}:
      away(m, x)
    case False{}:
      True{}

def beyond_safe(fix: Bool, +x: Nat, +parts: +List<B.Part>, +m: Maybe<&2, Nat>, +item: M.Item, +h: Yes(beyond(fix, m, x))) -> Yes(safe(fix, x, parts, m, item)):
  match fix:
    case True{}:
      or_l(away(m, x), spurns(B.part_at(parts, m), item), h)
    case False{}:
      {==}

def front_of(ln: B.Lane) -> Maybe<&2, Nat>:
  match ln:
    case B.Lane{me, front, rot}:
      front

def exits_rel(end: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, ln: B.Lane, +item: M.Item, +w: B.Work, +h: Yes(beyond(fix, front_of(ln), x))) -> RelM(fix, x, w, B.exits(end, parts, t, ln, item, w)):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_rel(fix, x, parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, op, beyond_safe(fix, x, parts, front, item, h))
    case False{}:
      Unit{}

def one_rel(got: Maybe<&2, B.Work>, +fix: Bool, +x: Nat, +a: M.Item, +p: U32, +w: B.Work, r: RelM(fix, x, w, got)) -> RelV(fix, x, w, B.one.go(got, a, p, w)):
  match got:
    case Some{v}:
      r
    case None{}:
      rel_refl(fix, x, w)

def move1_rel(+fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +ln: B.Lane, +a: M.Item, +p: U32, +w: B.Work, +h: Yes(beyond(fix, front_of(ln), x))) -> RelV(fix, x, w, B.move1(a, p, parts, t, ln, w)):
  one_rel(B.leave(p, parts, t, ln, a, w), fix, x, a, p, w, exits_rel(U32.is_le(M.one(), p), fix, x, parts, op, t, ln, a, w, h))

def two_rel(got: Maybe<&2, B.Work>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +ln: B.Lane, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +w: B.Work, +h: Yes(beyond(fix, front_of(ln), x)),
  r: RelM(fix, x, w, got)) -> RelV(fix, x, w, B.two.go(got, a, p, b, q, speed, lim, parts, t, ln, w)):
  match got:
    case Some{+v}:
      relv_trans(fix, x, w, v, B.move1(b, M.lead(q, speed, lim), parts, t, ln, v), r, move1_rel(fix, x, parts, op, t, ln, b, M.lead(q, speed, lim), v, h))
    case None{}:
      rel_refl(fix, x, w)

def move2_rel(+fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +ln: B.Lane, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +w: B.Work, +h: Yes(beyond(fix, front_of(ln), x))) ->
    RelV(fix, x, w, B.move2(a, p, b, q, speed, lim, parts, t, ln, w)):
  two_rel(B.leave(p, parts, t, ln, a, w), fix, x, parts, op, t, ln, a, p, b, q, speed, lim, w, h, exits_rel(U32.is_le(M.one(), p), fix, x, parts, op, t, ln, a, w, h))

def three_rel(got: Maybe<&2, B.Work>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +ln: B.Lane, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r0: U32, +speed: U32, +lim: U32, +w: B.Work, +h: Yes(beyond(fix, front_of(ln), x)),
  r: RelM(fix, x, w, got)) -> RelV(fix, x, w, B.three.go(got, a, p, b, q, c, r0, speed, lim, parts, t, ln, w)):
  match got:
    case Some{+v}:
      relv_trans(fix, x, w, v, B.move2(b, M.lead(q, speed, lim), c, r0, speed, lim, parts, t, ln, v), r, move2_rel(fix, x, parts, op, t, ln, b, M.lead(q, speed, lim), c, r0, speed, lim, v, h))
    case None{}:
      rel_refl(fix, x, w)

def roll_rel(load: M.Load, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +ln: B.Lane, +nap0: Nat, +speed: U32, +lim: U32, +w: B.Work, +h: Yes(beyond(fix, front_of(ln), x))) ->
    RelV(fix, x, w, B.roll(load, nap0, speed, lim, parts, t, ln, w)):
  match load:
    case M.Empty{}:
      rel_refl(fix, x, w)
    case M.One{+a, +p}:
      move1_rel(fix, x, parts, op, t, ln, a, M.lead(p, speed, lim), w, h)
    case M.Two{+a, +p, +b, +q}:
      move2_rel(fix, x, parts, op, t, ln, a, M.lead(p, speed, lim), b, q, speed, lim, w, h)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      three_rel(B.leave(M.lead(p, speed, lim), parts, t, ln, a, w), fix, x, parts, op, t, ln, a, M.lead(p, speed, lim), b, q, c, r, speed, lim, w, h, exits_rel(U32.is_le(M.one(), M.lead(p, speed, lim)), fix, x, parts, op, t, ln, a, w, h))

# ---- Offering to the neighbours ----

def avoid(ws: +List<B.Way>, +x: Nat) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      Bool.not(Nat.is_eq(to, x)) && avoid(r, x)

def FoundOff(got: Maybe<&2, B.Found>, +x: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Found{k, to, dir, item}}:
      Yes(Bool.not(Nat.is_eq(to, x)))

def found_off(item: Maybe<&2, M.Item>, way: B.Way, +k: Nat, rest: Unit -> Maybe<&2, B.Found>, +x: Nat, h: Yes(avoid([way], x)), next: @u:Unit -> FoundOff(rest(u), x)) ->
    FoundOff(B.found(item, way, k, rest), x):
  match item:
    case Some{i}:
      match way:
        case B.Way{+to, dir}:
          M.left(Bool.not(Nat.is_eq(to, x)), True{}, h)
    case None{}:
      next(Unit{})

def avoid_one(w: B.Way, +r: +List<B.Way>, +x: Nat, +h: Yes(avoid(w <> r, x))) -> M.Both(Yes(avoid([w], x)), Yes(avoid(r, x))):
  match w:
    case B.Way{+to, dir}:
      (M.joined(Bool.not(Nat.is_eq(to, x)), True{}, M.left(Bool.not(Nat.is_eq(to, x)), avoid(r, x), h), {==}), M.right(Bool.not(Nat.is_eq(to, x)), avoid(r, x), h))

def seek_off(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +x: Nat, +h: Yes(avoid(ways, x))) ->
    FoundOff(B.seek(ways, k, turn, late, parts, cells, f, o), x):
  match ways:
    case Nil{}:
      Unit{}
    case Con{+way, +rest}:
      found_off(B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), way, k, u => B.seek(rest, 1n+k, turn, late, parts, cells, f, o), x,
        M.fst(Yes(avoid([way], x)), Yes(avoid(rest, x)), avoid_one(way, rest, x, h)),
        u => seek_off(rest, 1n+k, turn, late, parts, cells, f, o, x, M.snd(Yes(avoid([way], x)), Yes(avoid(rest, x)), avoid_one(way, rest, x, h))))

def early_off(got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +x: Nat, +h: Yes(avoid(ways, x)), g: FoundOff(got, x)) ->
    FoundOff(B.or_early(got, ways, turn, parts, cells, f, o), x):
  match got:
    case Some{y}:
      g
    case None{}:
      seek_off(ways, 0n, turn, False{}, parts, cells, f, o, x, h)

def scan_off(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +x: Nat, +h: Yes(avoid(ways, x))) -> FoundOff(B.scan(ways, turn, parts, cells, f, o), x):
  early_off(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o, x, h, seek_off(ways, 0n, turn, True{}, parts, cells, f, o, x, h))

def FoundSafe(fix: Bool, +x: Nat, +parts: +List<B.Part>, got: Maybe<&2, B.Found>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Found{k, to, dir, +item}}:
      Yes(safe(fix, x, parts, Some{to}, item))

def roads(fix: Bool, ws: +List<B.Way>, +x: Nat) -> Bool:
  match fix:
    case True{}:
      avoid(ws, x)
    case False{}:
      True{}

def off_safe(got: Maybe<&2, B.Found>, +x: Nat, +parts: +List<B.Part>, h: FoundOff(got, x)) -> FoundSafe(True{}, x, parts, got):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, +to, dir, +item}}:
      or_l(Bool.not(Nat.is_eq(to, x)), spurns(B.part_at(parts, Some{to}), item), h)

def free_safe(got: Maybe<&2, B.Found>, +x: Nat, +parts: +List<B.Part>) -> FoundSafe(False{}, x, parts, got):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, +to, dir, +item}}:
      {==}

def scan_safe(fix: Bool, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +x: Nat, +h: Yes(roads(fix, ways, x))) ->
    FoundSafe(fix, x, parts, B.scan(ways, turn, parts, cells, f, o)):
  match fix:
    case True{}:
      off_safe(B.scan(ways, turn, parts, cells, f, o), x, parts, scan_off(ways, turn, parts, cells, f, o, x, h))
    case False{}:
      free_safe(B.scan(ways, turn, parts, cells, f, o), x, parts)

# A smelter may stand beside a smelter: it has only silicon to give, which that one doesn't take.
def beside_oven(fix: Bool, ws: +List<B.Way>, +parts: +List<B.Part>, +x: Nat) -> Bool:
  roads(fix, ws, x) || spurns(List.get(&2, B.Part, parts, x), M.Silicon{})

def spurn_go(b: Bool, +to: Nat, +x: Nat, +parts: +List<B.Part>, +item: M.Item, +e: {Nat.is_eq(to, x) == b : Bool}, +i: {item == M.Silicon{} : M.Item}, +h: Yes(spurns(List.get(&2, B.Part, parts, x), M.Silicon{}))) ->
    Yes(Bool.not(b) || spurns(List.get(&2, B.Part, parts, to), item)):
  match b:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(M.Item, item, M.Silicon{}, i) : Yes(spurns(List.get(&2, B.Part, parts, to), _))
      %Equal.sym(Nat, to, x, M.nat_sound(to, x, e)) : Yes(spurns(List.get(&2, B.Part, parts, _), M.Silicon{}))
      h

def spurn_fix(fix: Bool, +to: Nat, +x: Nat, +parts: +List<B.Part>, +item: M.Item, +h: Yes(spurns(List.get(&2, B.Part, parts, x), M.Silicon{})), +i: {item == M.Silicon{} : M.Item}) -> Yes(safe(fix, x, parts, Some{to}, item)):
  match fix:
    case True{}:
      spurn_go(Nat.is_eq(to, x), to, x, parts, item, {==}, i, h)
    case False{}:
      {==}

def spurn_safe(got: Maybe<&2, B.Found>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +h: Yes(spurns(List.get(&2, B.Part, parts, x), M.Silicon{})), s: Y.Seen(B.silicon_only(), got)) -> FoundSafe(fix, x, parts, got):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, +to, dir, +item}}:
      spurn_fix(fix, to, x, parts, item, h, Y.only_ok(M.Silicon{}, None{}, item, s))

def oven_safe_go(b: Bool, +fix: Bool, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +x: Nat, +e: {roads(fix, ways, x) == b : Bool},
  +h: Yes(b || spurns(List.get(&2, B.Part, parts, x), M.Silicon{}))) -> FoundSafe(fix, x, parts, B.scan(ways, turn, parts, cells, f, B.silicon_only())):
  match b:
    case True{}:
      scan_safe(fix, ways, turn, parts, cells, f, B.silicon_only(), x, e)
    case False{}:
      spurn_safe(B.scan(ways, turn, parts, cells, f, B.silicon_only()), fix, x, parts, h, Y.scan_ok(ways, turn, parts, cells, f, B.silicon_only()))

def RelS(fix: Bool, +x: Nat, +w: B.Work, got: Maybe<&2, B.Sent>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Sent{k, item, +v}}:
      Rel(fix, x, w, v)

def emit_rel(got: Maybe<&2, B.Found>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +f: B.From, +w: B.Work, ok: FoundSafe(fix, x, parts, got)) -> RelS(fix, x, w, B.emit(got, parts, t, f, w)):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, +to, +dir, +item}}:
      hand_rel(3n, fix, x, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w, {==}, {==}, op, ok)

# ---- Smelters ----

def crafted_rel(out: Maybe<&2, B.Sent>, +fix: Bool, +x: Nat, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, r: RelS(fix, x, w, out)) ->
    RelV(fix, x, w, B.crafted(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{B.Sent{k, item, v}}:
      r
    case None{}:
      rel_refl(fix, x, w)

def dumped_rel(out: Maybe<&2, B.Sent>, +fix: Bool, +x: Nat, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, r: RelS(fix, x, w, out)) ->
    RelV(fix, x, w, B.dumped(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{B.Sent{k, item, v}}:
      r
    case None{}:
      rel_refl(fix, x, w)

def heat_rel(unfinished: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h: Yes(beside_oven(fix, near, parts, x))) ->
    RelV(fix, x, w, B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w)):
  match unfinished:
    case True{}:
      rel_refl(fix, x, w)
    case False{}:
      crafted_rel(B.unload(parts, t, me, near, turn, B.silicon_only(), w), fix, x, coal, sand, made, M.within((progress - full : U32)), turn, w,
        emit_rel(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.silicon_only()), fix, x, parts, op, t, B.plain(me), w, oven_safe_go(roads(fix, near, x), fix, near, turn, parts, B.cells_of(w), B.plain(me), x, {==}, h)))

def cook_rel(ready: Bool, coal: Nat, sand: Nat, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h: Yes(beside_oven(fix, near, parts, x))) ->
    RelV(fix, x, w, B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w)):
  match ready coal sand:
    case True{} 1n+c 1n+(1n+s):
      heat_rel(U32.is_lt(M.rounded((progress + gain : U32)), full), fix, x, parts, op, t, c, s, made, M.rounded((progress + gain : U32)), full, turn, me, near, w, h)
    case True{} 0n s:
      rel_refl(fix, x, w)
    case True{} 1n+c 0n:
      rel_refl(fix, x, w)
    case True{} 1n+c 1n+0n:
      rel_refl(fix, x, w)
    case False{} c s:
      rel_refl(fix, x, w)

def dump_go(c: B.Cell, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h: Yes(beside_oven(fix, near, parts, x))) -> RelV(fix, x, w, B.dump(True{}, parts, t, me, near, B.Moved{c, w})):
  match c:
    case B.Smelt{coal, sand, 1n+made, progress, +turn}:
      dumped_rel(B.unload(parts, t, me, near, turn, B.silicon_only(), w), fix, x, coal, sand, made, progress, turn, w,
        emit_rel(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.silicon_only()), fix, x, parts, op, t, B.plain(me), w, oven_safe_go(roads(fix, near, x), fix, near, turn, parts, B.cells_of(w), B.plain(me), x, {==}, h)))
    case B.Smelt{coal, sand, 0n, progress, +turn}:
      rel_refl(fix, x, w)
    case B.Belt{+a0, +a1, +a2}:
      rel_refl(fix, x, w)
    case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      rel_refl(fix, x, w)
    case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      rel_refl(fix, x, w)
    case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      rel_refl(fix, x, w)
    case B.Flips{+a0, +a1, +a2, +a3}:
      rel_refl(fix, x, w)
    case B.Lift{+a0, +a1, +a2}:
      rel_refl(fix, x, w)
    case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      rel_refl(fix, x, w)
    case B.Still{}:
      rel_refl(fix, x, w)

def dump_rel(fire: Bool, r: B.Moved, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h: Yes(beside_oven(fix, near, parts, x)), +g: RelV(fix, x, w, r)) -> RelV(fix, x, w, B.dump(fire, parts, t, me, near, r)):
  match fire:
    case False{}:
      g
    case True{}:
      match r:
        case B.Moved{+c, +v}:
          relv_trans(fix, x, w, v, B.dump(True{}, parts, t, me, near, B.Moved{c, v}), g, dump_go(c, fix, x, parts, op, t, me, near, v, h))

# ---- Routers, junctions, bridges ----

def hub_send_rel(go: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work,
  +h: Yes(safe(fix, x, parts, Some{to}, item))) -> RelV(fix, x, w, B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)):
  match go:
    case True{}:
      hand_rel(3n, fix, x, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, {==}, {==}, op, h)
    case False{}:
      rel_refl(fix, x, w)

# Not back into x, whatever the item.
def FoundFar(fix: Bool, +x: Nat, got: Maybe<&2, B.Found>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Found{k, to, dir, item}}:
      Yes(beyond(fix, Some{to}, x))

def off_far(got: Maybe<&2, B.Found>, +x: Nat, h: FoundOff(got, x)) -> FoundFar(True{}, x, got):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, to, dir, item}}:
      h

def free_far(got: Maybe<&2, B.Found>, +x: Nat) -> FoundFar(False{}, x, got):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, to, dir, item}}:
      {==}

def scan_far(fix: Bool, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +x: Nat, +h: Yes(roads(fix, ways, x))) ->
    FoundFar(fix, x, B.scan(ways, turn, parts, cells, f, o)):
  match fix:
    case True{}:
      off_far(B.scan(ways, turn, parts, cells, f, o), x, scan_off(ways, turn, parts, cells, f, o, x, h))
    case False{}:
      free_far(B.scan(ways, turn, parts, cells, f, o), x)

def hub_go_rel(got: Maybe<&2, B.Found>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work, h: FoundFar(fix, x, got)) ->
    RelV(fix, x, w, B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w)):
  match got:
    case None{}:
      rel_refl(fix, x, w)
    case Some{B.Found{+k, +to, +dir, it}}:
      hub_send_rel(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), fix, x, parts, op, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w, beyond_safe(fix, x, parts, Some{to}, item, h))

def hub_rel(held: Maybe<&2, M.Item>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h: Yes(roads(fix, near, x))) ->
    RelV(fix, x, w, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w)):
  match held:
    case None{}:
      rel_refl(fix, x, w)
    case Some{+i}:
      hub_go_rel(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), fix, x, parts, op, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w,
        scan_far(fix, near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from)), x, h))

def RelP(fix: Bool, +x: Nat, +w: B.Work, r: B.Passed) -> Data:
  match r:
    case B.Passed{+q, +v}:
      Rel(fix, x, w, v)

def ripe_rel(ripe: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h: Yes(beyond(fix, to, x))) -> RelM(fix, x, w, B.ripe_give(ripe, parts, t, to, dir, f, item, w)):
  match ripe:
    case True{}:
      give_rel(fix, x, parts, t, to, dir, f, item, w, op, beyond_safe(fix, x, parts, to, item, h))
    case False{}:
      Unit{}

def lane_go_rel(got: Maybe<&2, B.Work>, +fix: Bool, +x: Nat, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, r: RelM(fix, x, w, got)) -> RelP(fix, x, w, B.lane_go(got, item, age, rest, w)):
  match got:
    case Some{v}:
      r
    case None{}:
      rel_refl(fix, x, w)

def lane_rel(q: +List<B.Parcel>, +wait: Nat, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +h: Yes(beyond(fix, to, x))) -> RelP(fix, x, w, B.lane(q, wait, parts, t, to, dir, f, w)):
  match q:
    case Nil{}:
      rel_refl(fix, x, w)
    case Con{B.Parcel{+item, +age}, rest}:
      lane_go_rel(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), fix, x, item, age, rest, w, ripe_rel(Nat.is_le(wait, age), fix, x, parts, op, t, to, dir, f, item, w, h))

# x is on no side of a junction.
def around(fix: Bool, near: B.Four, +x: Nat) -> Bool:
  match fix:
    case True{}:
      bare(B.Gate{B.Over{}, None{}, near}, x)
    case False{}:
      True{}

def around_at(fix: Bool, +near: B.Four, +x: Nat, +d: Game.Rot, +h: Yes(around(fix, near, x))) -> Yes(beyond(fix, B.pick4(near, d), x)):
  match fix:
    case True{}:
      pick_away(near, d, x, h)
    case False{}:
      {==}

def cross_s_rel(r: B.Passed, +fix: Bool, +x: Nat, +q1: +List<B.Parcel>, +q2: +List<B.Parcel>, +q3: +List<B.Parcel>, +t: B.Tick, +w: B.Work, g: RelP(fix, x, w, r)) -> RelV(fix, x, w, B.cross_s(r, q1, q2, q3, t)):
  match r:
    case B.Passed{q, v}:
      g

def cross_w_rel(r: B.Passed, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +q1: +List<B.Parcel>, +q2: +List<B.Parcel>, +q3: +List<B.Parcel>, +me: Nat, +near: B.Four, +w: B.Work, +h: Yes(around(fix, near, x)), g: RelP(fix, x, w, r)) ->
    RelV(fix, x, w, B.cross_w(r, q1, q2, q3, parts, t, me, near)):
  match r:
    case B.Passed{+q, +v}:
      +l = {B.lane(q3, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v) : B.Passed}
      relv_trans(fix, x, w, v, B.cross_s(l, q1, q2, q, t), g, cross_s_rel(l, fix, x, q1, q2, q, t, v, lane_rel(q3, 26n, fix, x, parts, op, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v, around_at(fix, near, x, Game.South{}, h))))

def cross_n_rel(r: B.Passed, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +q1: +List<B.Parcel>, +q2: +List<B.Parcel>, +q3: +List<B.Parcel>, +me: Nat, +near: B.Four, +w: B.Work, +h: Yes(around(fix, near, x)), g: RelP(fix, x, w, r)) ->
    RelV(fix, x, w, B.cross_n(r, q1, q2, q3, parts, t, me, near)):
  match r:
    case B.Passed{+q, +v}:
      +l = {B.lane(q2, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v) : B.Passed}
      relv_trans(fix, x, w, v, B.cross_w(l, q1, q, q3, parts, t, me, near), g, cross_w_rel(l, fix, x, parts, op, t, q1, q, q3, me, near, v, h, lane_rel(q2, 26n, fix, x, parts, op, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v, around_at(fix, near, x, Game.West{}, h))))

def cross_e_rel(r: B.Passed, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +q1: +List<B.Parcel>, +q2: +List<B.Parcel>, +q3: +List<B.Parcel>, +me: Nat, +near: B.Four, +w: B.Work, +h: Yes(around(fix, near, x)), g: RelP(fix, x, w, r)) ->
    RelV(fix, x, w, B.cross_e(r, q1, q2, q3, parts, t, me, near)):
  match r:
    case B.Passed{+q, +v}:
      +l = {B.lane(q1, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v) : B.Passed}
      relv_trans(fix, x, w, v, B.cross_n(l, q, q2, q3, parts, t, me, near), g, cross_n_rel(l, fix, x, parts, op, t, q, q2, q3, me, near, v, h, lane_rel(q1, 26n, fix, x, parts, op, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v, around_at(fix, near, x, Game.North{}, h))))

def cross_rel(+fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +q0: +List<B.Parcel>, +q1: +List<B.Parcel>, +q2: +List<B.Parcel>, +q3: +List<B.Parcel>, +me: Nat, +near: B.Four, +w: B.Work, +h: Yes(around(fix, near, x))) ->
    RelV(fix, x, w, B.cross(q0, q1, q2, q3, parts, t, me, near, w)):
  cross_e_rel(B.lane(q0, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), w), fix, x, parts, op, t, q1, q2, q3, me, near, w, h,
    lane_rel(q0, 26n, fix, x, parts, op, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), w, around_at(fix, near, x, Game.East{}, h)))

def bridge_out_rel(beat: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +q: +List<B.Parcel>, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h: Yes(beyond(fix, Some{to}, x))) -> RelP(fix, x, w, B.bridge_out(beat, q, parts, t, me, to, dir, w)):
  match beat:
    case True{}:
      lane_rel(q, 74n, fix, x, parts, op, t, Some{to}, dir, B.linked(me), w, h)
    case False{}:
      rel_refl(fix, x, w)

def bridge_done_rel(r: B.Passed, +fix: Bool, +x: Nat, +s: Nat, +c: Nat, +i: Nat, +tk: M.Item, +turn: Nat, +w: B.Work, g: RelP(fix, x, w, r)) -> RelV(fix, x, w, B.bridge_done(r, s, c, i, tk, turn)):
  match r:
    case B.Passed{q, v}:
      g

def bridge_rel(tk: B.Taken, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +buffer: +List<B.Parcel>, +turn: Nat, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h: Yes(beyond(fix, Some{to}, x))) ->
    RelV(fix, x, w, B.bridge(tk, buffer, turn, parts, t, me, to, dir, w)):
  match tk:
    case B.Taken{+item, +s, +c, +i, +take}:
      bridge_done_rel(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), fix, x, s, c, i, take, turn, w, bridge_out_rel(B.beat_of(t), fix, x, parts, op, t, B.pushed(item, buffer), me, to, dir, w, h))

def phase_back_rel(got: Maybe<&2, B.Work>, +fix: Bool, +x: Nat, +i: M.Item, +s: Nat, +c: Nat, +si: Nat, +tk: M.Item, +turn: Nat, +count: Nat, +w: B.Work, r: RelM(fix, x, w, got)) ->
    RelV(fix, x, w, B.phase_back(got, i, s, c, si, tk, turn, count, w)):
  match got:
    case Some{v}:
      r
    case None{}:
      rel_refl(fix, x, w)

def phase_sent_rel(tk: B.Taken, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +count: Nat, +turn: Nat, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h: Yes(beyond(fix, Some{to}, x))) -> RelV(fix, x, w, B.phase_sent(tk, count, turn, parts, t, me, to, dir, w)):
  match tk:
    case B.Taken{None{}, +s, +c, +i, +take}:
      rel_refl(fix, x, w)
    case B.Taken{Some{+it}, +s, +c, +i, +take}:
      phase_back_rel(B.give(parts, t, Some{to}, dir, B.linked(me), it, w), fix, x, it, s, c, i, take, turn, count, w, give_rel(fix, x, parts, t, Some{to}, dir, B.linked(me), it, w, op, beyond_safe(fix, x, parts, Some{to}, it, h)))

def phase_go_rel(now: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +count: Nat, +take: M.Item, +s: Nat, +c: Nat, +i: Nat, +turn: Nat, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h: Yes(beyond(fix, Some{to}, x))) ->
    RelV(fix, x, w, B.phase_go(now, count, take, s, c, i, turn, parts, t, me, to, dir, w)):
  match now:
    case False{}:
      rel_refl(fix, x, w)
    case True{}:
      phase_sent_rel(B.take3(take, s, c, i), fix, x, parts, op, t, Nat.sub(count, 2n), turn, me, to, dir, w, h)

def out_go_rel(got: Maybe<&2, B.Sent>, +fix: Bool, +x: Nat, +s: Nat, +c: Nat, +i: Nat, +tk: M.Item, +turn: Nat, +buf: +List<B.Parcel>, +count: Nat, +w: B.Work, r: RelS(fix, x, w, got)) ->
    RelV(fix, x, w, B.out_go(got, s, c, i, tk, turn, buf, count, w)):
  match got:
    case None{}:
      rel_refl(fix, x, w)
    case Some{B.Sent{k, item, v}}:
      r

# Where a bridge or a phase conveyor sends: along its link, or without one to its neighbours.
def ends(fix: Bool, to: Maybe<&2, B.Way>, near: +List<B.Way>, +x: Nat) -> Bool:
  match to:
    case None{}:
      roads(fix, near, x)
    case Some{B.Way{k, d}}:
      beyond(fix, Some{k}, x)

def span_rel(to: Maybe<&2, B.Way>, phase: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +powered: Bool, +sides: B.Sides, +near: +List<B.Way>, +s: Nat, +c: Nat, +i: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +me: Nat, +w: B.Work, +h: Yes(ends(fix, to, near, x))) -> RelV(fix, x, w, B.span(to, phase, powered, sides, near, s, c, i, take, turn, buffer, count, had, parts, t, me, w)):
  match to phase:
    case None{} phase:
      +o = {B.Offer{B.has(s), B.has(c), B.has(i), sides, None{}} : B.Offer}
      out_go_rel(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w), fix, x, s, c, i, take, turn, buffer, count, w,
        emit_rel(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), fix, x, parts, op, t, B.plain(me), w, scan_safe(fix, near, turn, parts, B.cells_of(w), B.plain(me), o, x, h)))
    case Some{B.Way{+k, +d}} False{}:
      bridge_rel(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, s, c, i), fix, x, parts, op, t, B.older(buffer, 74n), turn, me, k, d, w, h)
    case Some{B.Way{+k, +d}} True{}:
      phase_go_rel(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))), fix, x, parts, op, t, Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, s, c, i, turn, me, k, d, w, h)

# ---- Plastanium conveyors ----

def tray_done_rel(done: Bool, +fix: Bool, +x: Nat, +k: Nat, +w: B.Work, +v: B.Work, more: Nat -> B.Work -> B.Moved, +r: Rel(fix, x, w, v),
  next: @+k:Nat -> @+v:B.Work -> Rel(fix, x, w, v) -> RelV(fix, x, w, more(k, v))) -> RelV(fix, x, w, B.tray_done(done, k, v, more)):
  match done:
    case True{}:
      r
    case False{}:
      next(k, v, r)

def poured_rel(out: Maybe<&2, B.Sent>, +fix: Bool, +x: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, more: Nat -> B.Work -> B.Moved, r: RelS(fix, x, w, out),
  next: @+k:Nat -> @+v:B.Work -> Rel(fix, x, w, v) -> RelV(fix, x, w, more(k, v))) -> RelV(fix, x, w, B.poured(out, last, count, turn, w, more)):
  match out:
    case None{}:
      rel_refl(fix, x, w)
    case Some{B.Sent{+k, item, +v}}:
      tray_done_rel(Nat.is_eq(count, 1n), fix, x, k, w, v, more, r, next)

def pour_rel(fuel: Nat, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +i: Nat, +near: +List<B.Way>, +w: B.Work, +h: Yes(roads(fix, near, x))) ->
    RelV(fix, x, w, B.pour_out(fuel, last, count, turn, parts, t, i, near, w)):
  match fuel:
    case 0n:
      rel_refl(fix, x, w)
    case 1n++p:
      poured_rel(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), fix, x, last, count, turn, w, k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v),
        emit_rel(B.scan(near, turn, parts, B.cells_of(w), B.plain(i), B.tray_offer(last)), fix, x, parts, op, t, B.plain(i), w, scan_safe(fix, near, turn, parts, B.cells_of(w), B.plain(i), B.tray_offer(last), x, h)),
        +k => +v => r => relv_trans(fix, x, w, v, B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v), r, pour_rel(p, fix, x, parts, op, t, last, Nat.sub(count, 1n), k, i, near, v, h)))

def beyond_off(fix: Bool, +k: Nat, +x: Nat, h: Yes(beyond(fix, Some{k}, x))) -> Yes(Bool.not(fix && Nat.is_eq(k, x))):
  match fix:
    case True{}:
      h
    case False{}:
      {==}

def pass_to_rel(front: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, a: Maybe<&2, B.Cell>, +fix: Bool, +x: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work,
  +h: Yes(beyond(fix, front, x)), +ea: {B.cell_at(B.cells_of(w), front) == a : Maybe<&2, B.Cell>}) -> RelV(fix, x, w, B.pass_to(front, part, a, last, count, warm, turn, w)):
  match front:
    case None{}:
      rel_refl(fix, x, w)
    case Some{+k}:
      match part:
        case None{}:
          rel_refl(fix, x, w)
        case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
          rel_refl(fix, x, w)
        case Some{B.Oven{+b0, +b1, +b2, +b3}}:
          rel_refl(fix, x, w)
        case Some{B.Hub{+b0}}:
          rel_refl(fix, x, w)
        case Some{B.Cross{+b0}}:
          rel_refl(fix, x, w)
        case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
          rel_refl(fix, x, w)
        case Some{B.Gate{+b0, +b1, +b2}}:
          rel_refl(fix, x, w)
        case Some{B.Lifter{+b0, +b1, +b2}}:
          rel_refl(fix, x, w)
        case Some{B.Stack{+b0, +b1, +b2}}:
          match a:
            case None{}:
              rel_refl(fix, x, w)
            case Some{B.Belt{+a0, +a1, +a2}}:
              rel_refl(fix, x, w)
            case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
              rel_refl(fix, x, w)
            case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
              rel_refl(fix, x, w)
            case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
              rel_refl(fix, x, w)
            case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
              rel_refl(fix, x, w)
            case Some{B.Flips{+a0, +a1, +a2, +a3}}:
              rel_refl(fix, x, w)
            case Some{B.Lift{+a0, +a1, +a2}}:
              rel_refl(fix, x, w)
            case Some{B.Still{}}:
              rel_refl(fix, x, w)
            case Some{B.Tray{+a0, +a1, True{}, +a3, +a4, +a5}}:
              rel_refl(fix, x, w)
            case Some{B.Tray{+a0, +a1, False{}, +a3, +a4, +a5}}:
              put_is(fix, x, k, B.Tray{last, Nat.add(a1, count), True{}, 16n, 0n, a5}, Some{B.Tray{a0, a1, False{}, a3, a4, a5}}, w, ea, (({==}, (Unit{}, (Unit{}, Unit{}))), {==}), beyond_off(fix, k, x, h))
        case Some{B.Sink{}}:
          rel_refl(fix, x, w)
        case Some{B.Fixed{}}:
          rel_refl(fix, x, w)

def pass_on_rel(go: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +h: Yes(beyond(fix, front, x))) ->
    RelV(fix, x, w, B.pass_on(go, front, last, count, warm, turn, parts, w)):
  match go:
    case False{}:
      rel_refl(fix, x, w)
    case True{}:
      pass_to_rel(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), fix, x, last, count, warm, turn, w, h, {==})

def hauling_rel(go: Bool, dock: B.Dock, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +i: Nat, +w: B.Work,
  +h: Yes(beyond(fix, front, x)), +g: Yes(roads(fix, near, x))) -> RelV(fix, x, w, B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)):
  match go dock:
    case False{} dock:
      rel_refl(fix, x, w)
    case True{} B.Unloads{}:
      pour_rel(count, fix, x, parts, op, t, last, count, turn, i, near, w, g)
    case True{} B.Loads{}:
      pass_on_rel(Nat.is_lt(9n, count), fix, x, parts, op, t, front, last, count, warm, turn, w, h)
    case True{} B.Hauls{}:
      pass_on_rel(True{}, fix, x, parts, op, t, front, last, count, warm, turn, w, h)

# ---- Unloaders ----

def strange(ps: +List<B.Partner>, +x: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, dir, used}, r}:
      Bool.not(Nat.is_eq(to, x)) && strange(r, x)

def strange_go(ps: +List<B.Partner>, +all: +List<B.Partner>, +x: Nat, +h: Yes(strange(ps, x))) -> Yes(strange(B.ranks.go(ps, all), x)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      M.joined(Bool.not(Nat.is_eq(to, x)), strange(B.ranks.go(r, all), x), M.left(Bool.not(Nat.is_eq(to, x)), strange(r, x), h),
        strange_go(r, all, x, M.right(Bool.not(Nat.is_eq(to, x)), strange(r, x), h)))

def farther(s: B.Stat, +x: Nat) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      Bool.not(Nat.is_eq(to, x))

# What gives holds some.
def stocked(s: B.Stat, x: Nat) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      Bool.not(gives) || Nat.is_lt(0n, load)

def far(ss: +List<B.Stat>, +x: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      farther(s, x) && far(r, x)

def far_bump(ss: +List<B.Stat>, +x: Nat, +h: Yes(far(ss, x))) -> Yes(far(B.bump(ss), x)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      +s = {B.Stat{to, dir, used, load, gives, takes} : B.Stat}
      M.joined(farther(s, x), far(B.bump(r), x), M.left(farther(s, x), far(r, x), h), far_bump(r, x, M.right(farther(s, x), far(r, x), h)))

def far_ins(yes: Bool, +s: B.Stat, +a: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +x: Nat, +hs: Yes(farther(s, x)), +ha: Yes(farther(a, x)), +hr: Yes(far(rest, x)), hm: @u:Unit -> Yes(far(more(u), x))) ->
    Yes(far(B.ins(yes, s, a, rest, more), x)):
  match yes:
    case True{}:
      M.joined(farther(s, x), farther(a, x) && far(rest, x), hs, M.joined(farther(a, x), far(rest, x), ha, hr))
    case False{}:
      M.joined(farther(a, x), far(more(Unit{}), x), ha, hm(Unit{}))

def far_insert(ss: +List<B.Stat>, +s: B.Stat, +x: Nat, +hs: Yes(farther(s, x)), +h: Yes(far(ss, x))) -> Yes(far(B.insert(s, ss), x)):
  match ss:
    case Nil{}:
      M.joined(farther(s, x), True{}, hs, {==})
    case Con{+a, +r}:
      far_ins(B.before(s, a), s, a, r, u => B.insert(s, r), x, hs, M.left(farther(a, x), far(r, x), h), M.right(farther(a, x), far(r, x), h),
        u => far_insert(r, s, x, hs, M.right(farther(a, x), far(r, x), h)))

def far_sort(ss: +List<B.Stat>, +acc: +List<B.Stat>, +x: Nat, +h: Yes(far(ss, x)), +g: Yes(far(acc, x))) -> Yes(far(B.sort(ss, acc), x)):
  match ss:
    case Nil{}:
      g
    case Con{+s, +r}:
      far_sort(r, B.insert(s, acc), x, M.right(farther(s, x), far(r, x), h), far_insert(acc, s, x, M.left(farther(s, x), far(r, x), h), g))

def far_one(m: Maybe<&2, B.Stat>, +x: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{s}:
      farther(s, x)

def far_if(yes: Bool, s: B.Stat, rest: Unit -> Maybe<&2, B.Stat>, +x: Nat, h: Yes(farther(s, x)), g: @u:Unit -> Yes(far_one(rest(u), x))) -> Yes(far_one(B.first_if(yes, s, rest), x)):
  match yes:
    case True{}:
      h
    case False{}:
      g(Unit{})

def far_first(ss: +List<B.Stat>, +x: Nat, +h: Yes(far(ss, x))) -> Yes(far_one(B.first_taker(ss), x)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      far_if(B.takes_of(s), s, u => B.first_taker(r), x, M.left(farther(s, x), far(r, x), h), u => far_first(r, x, M.right(farther(s, x), far(r, x), h)))

def far_later(m: Maybe<&2, B.Stat>, yes: Bool, s: B.Stat, +x: Nat, h: Yes(farther(s, x)), g: Yes(far_one(m, x))) -> Yes(far_one(B.last_if(m, yes, s), x)):
  match m yes:
    case Some{y} yes:
      g
    case None{} True{}:
      h
    case None{} False{}:
      {==}

def far_last(ss: +List<B.Stat>, +x: Nat, +h: Yes(far(ss, x))) -> Yes(far_one(B.last_giver(ss), x)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      far_later(B.last_giver(r), B.gives_of(s), s, x, M.left(farther(s, x), far(r, x), h), far_last(r, x, M.right(farther(s, x), far(r, x), h)))

def stock(ss: +List<B.Stat>, +x: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      stocked(s, x) && stock(r, x)

def stock_bump(ss: +List<B.Stat>, +x: Nat, +h: Yes(stock(ss, x))) -> Yes(stock(B.bump(ss), x)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      +s = {B.Stat{to, dir, used, load, gives, takes} : B.Stat}
      M.joined(stocked(s, x), stock(B.bump(r), x), M.left(stocked(s, x), stock(r, x), h), stock_bump(r, x, M.right(stocked(s, x), stock(r, x), h)))

def stock_ins(yes: Bool, +s: B.Stat, +a: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +x: Nat, +hs: Yes(stocked(s, x)), +ha: Yes(stocked(a, x)), +hr: Yes(stock(rest, x)), hm: @u:Unit -> Yes(stock(more(u), x))) ->
    Yes(stock(B.ins(yes, s, a, rest, more), x)):
  match yes:
    case True{}:
      M.joined(stocked(s, x), stocked(a, x) && stock(rest, x), hs, M.joined(stocked(a, x), stock(rest, x), ha, hr))
    case False{}:
      M.joined(stocked(a, x), stock(more(Unit{}), x), ha, hm(Unit{}))

def stock_insert(ss: +List<B.Stat>, +s: B.Stat, +x: Nat, +hs: Yes(stocked(s, x)), +h: Yes(stock(ss, x))) -> Yes(stock(B.insert(s, ss), x)):
  match ss:
    case Nil{}:
      M.joined(stocked(s, x), True{}, hs, {==})
    case Con{+a, +r}:
      stock_ins(B.before(s, a), s, a, r, u => B.insert(s, r), x, hs, M.left(stocked(a, x), stock(r, x), h), M.right(stocked(a, x), stock(r, x), h),
        u => stock_insert(r, s, x, hs, M.right(stocked(a, x), stock(r, x), h)))

def stock_sort(ss: +List<B.Stat>, +acc: +List<B.Stat>, +x: Nat, +h: Yes(stock(ss, x)), +g: Yes(stock(acc, x))) -> Yes(stock(B.sort(ss, acc), x)):
  match ss:
    case Nil{}:
      g
    case Con{+s, +r}:
      stock_sort(r, B.insert(s, acc), x, M.right(stocked(s, x), stock(r, x), h), stock_insert(acc, s, x, M.left(stocked(s, x), stock(r, x), h), g))

def stock_one(m: Maybe<&2, B.Stat>, +x: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{s}:
      stocked(s, x)

def stock_if(yes: Bool, s: B.Stat, rest: Unit -> Maybe<&2, B.Stat>, +x: Nat, h: Yes(stocked(s, x)), g: @u:Unit -> Yes(stock_one(rest(u), x))) -> Yes(stock_one(B.first_if(yes, s, rest), x)):
  match yes:
    case True{}:
      h
    case False{}:
      g(Unit{})

def stock_first(ss: +List<B.Stat>, +x: Nat, +h: Yes(stock(ss, x))) -> Yes(stock_one(B.first_taker(ss), x)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      stock_if(B.takes_of(s), s, u => B.first_taker(r), x, M.left(stocked(s, x), stock(r, x), h), u => stock_first(r, x, M.right(stocked(s, x), stock(r, x), h)))

def stock_later(m: Maybe<&2, B.Stat>, yes: Bool, s: B.Stat, +x: Nat, h: Yes(stocked(s, x)), g: Yes(stock_one(m, x))) -> Yes(stock_one(B.last_if(m, yes, s), x)):
  match m yes:
    case Some{y} yes:
      g
    case None{} True{}:
      h
    case None{} False{}:
      {==}

def stock_last(ss: +List<B.Stat>, +x: Nat, +h: Yes(stock(ss, x))) -> Yes(stock_one(B.last_giver(ss), x)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      stock_later(B.last_giver(r), B.gives_of(s), s, x, M.left(stocked(s, x), stock(r, x), h), stock_last(r, x, M.right(stocked(s, x), stock(r, x), h)))

def far_stats(ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +x: Nat, +h: Yes(strange(ps, x))) -> Yes(far(B.stats(ps, parts, cells, me, item), x)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      M.joined(Bool.not(Nat.is_eq(to, x)), far(B.stats(r, parts, cells, me, item), x), M.left(Bool.not(Nat.is_eq(to, x)), strange(r, x), h),
        far_stats(r, parts, cells, me, item, x, M.right(Bool.not(Nat.is_eq(to, x)), strange(r, x), h)))

def far_kept(ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +x: Nat, +h: Yes(far(ss, x))) -> Yes(strange(B.kept(ss, a, b), x)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      M.joined(Bool.not(Nat.is_eq(to, x)), strange(B.kept(r, a, b), x), M.left(Bool.not(Nat.is_eq(to, x)), far(r, x), h), far_kept(r, a, b, x, M.right(Bool.not(Nat.is_eq(to, x)), far(r, x), h)))

def far_ranks(+ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +x: Nat, +h: Yes(far(ss, x))) -> Yes(strange(B.ranks(B.kept(ss, a, b)), x)):
  strange_go(B.kept(ss, a, b), B.kept(ss, a, b), x, far_kept(ss, a, b, x, h))

# One item of x may be gone.
def Thinner(a: Maybe<&2, Core>, b: Maybe<&2, Core>) -> Data:
  match a:
    case None{}:
      match b:
        case None{}:
          Unit
        case Some{x}:
          Empty
    case Some{Core{+c, +s, +m, +p}}:
      match b:
        case None{}:
          Empty
        case Some{Core{+c2, +s2, +m2, +p2}}:
          M.Both(M.Both(T.Le(Nat.add(c, s), 1n+Nat.add(c2, s2)), T.Le(m2, m)), {p2 == p : U32})

def Dropped(+a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>) -> Data:
  M.Both(Thinner(core(a), core(b)), M.Both(Later(row(a), row(b)), Still_is(lifts(a), a, b)))

def RelD(+x: Nat, +w: B.Work, +v: B.Work) -> Data:
  M.Both(M.Both({done_of(v) == done_of(w) : +List<Nat>}, {left(x, v) == left(x, w) : Nat}),
    M.Both(Dropped(cell(B.cells_of(w), x), cell(B.cells_of(v), x)), Stays(failed(w), failed(v))))

def fuller_thinner(a: Maybe<&2, Core>, b: Maybe<&2, Core>, x: Fuller(a, b)) -> Thinner(a, b):
  match a b:
    case None{} None{}:
      Unit{}
    case None{} Some{b}:
      x
    case Some{Core{c, s, m, p}} None{}:
      x
    case Some{Core{+c, +s, +m, +p}} Some{Core{+c2, +s2, +m2, +p2}}:
      ((xc, xs), (xm, xp)) = x
      ((A.le_trans(Nat.add(c, s), Nat.add(c2, s2), 1n+Nat.add(c2, s2), A.add_le_add(c, c2, s, s2, xc, xs), A.le_succ(Nat.add(c2, s2))), A.le_of_eq(m2, m, xm)), xp)

def rel_drop(+x: Nat, +w: B.Work, +v: B.Work, r: Rel(False{}, x, w, v)) -> RelD(x, w, v):
  ((a, b), ((c, d), e)) = r
  ((a, b), ((fuller_thinner(core(cell(B.cells_of(w), x)), core(cell(B.cells_of(v), x)), c), d), e))

# ---- An unloader takes an item out ----

def put_other(+fix: Bool, +x: Nat, +i: Nat, +c: B.Cell, +woke: Bool, w: B.Work, +e: No(Nat.is_eq(i, x))) -> Rel(fix, x, w, B.put(i, c, woke, w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      +s = {get_other(cells, i, x, c, e) : {cell(List.set(&2, B.Cell, cells, i, c), x) == cell(cells, x) : Maybe<&2, B.Cell>}}
      (({==}, (%Equal.sym(Maybe<&2, B.Cell>, cell(List.set(&2, B.Cell, cells, i, c), x), cell(cells, x), s) :
          {Nat.add(cnt(M.wake(woke, i, todo), x), M.ones(B.asleep(_))) == Nat.add(cnt(todo, x), nap(cells, x)) : Nat}
        Equal.cong(Nat, Nat, n => Nat.add(n, nap(cells, x)), cnt(M.wake(woke, i, todo), x), cnt(todo, x), wake_other(woke, i, todo, x, e)))),
        (keep_is(fix, cell(cells, x), cell(List.set(&2, B.Cell, cells, i, c), x), s), stays_refl(lost || wrong)))

def later_none(r: Maybe<&2, Row>, +q: Maybe<&2, Row>, l: Later(r, None{})) -> Later(r, q):
  match r:
    case None{}:
      Unit{}
    case Some{Row{+h, +n}}:
      Empty.absurd(Later(Some{Row{h, n}}, q), l)

def still_no(u: Bool, +a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, +e: {lifts(a) == u : Bool}, +n: No(lifts(b)), h: Still_is(u, a, b)) -> Still_is(u, a, c):
  match u:
    case False{}:
      Unit{}
    case True{}:
      Empty.absurd({c == a : Maybe<&2, B.Cell>}, A.true_false((%e : {_ == False{} : Bool}
        (%h : {lifts(_) == False{} : Bool}
          n))))

def thin_step(a: Maybe<&2, Core>, +c: Nat, +s: Nat, +m: Nat, +p: U32, +c2: Nat, +s2: Nat, +m2: Nat, +h: T.Le(Nat.add(c, s), 1n+Nat.add(c2, s2)), +k: T.Le(m2, m), f: Fuller(a, Some{Core{c, s, m, p}})) ->
    Thinner(a, Some{Core{c2, s2, m2, p}}):
  match a:
    case None{}:
      f
    case Some{Core{+c0, +s0, +m0, +p0}}:
      ((xc, xs), (xm, xp)) = f
      ((A.le_trans(Nat.add(c0, s0), Nat.add(c, s), 1n+Nat.add(c2, s2), A.add_le_add(c0, c, s0, s, xc, xs), h), (%xm : T.Le(m2, _)
        k)), xp)

def smelt_drop(+a: Maybe<&2, B.Cell>, +c: Nat, +s: Nat, +m: Nat, +p: U32, +t: Nat, +c2: Nat, +s2: Nat, +m2: Nat, +h: T.Le(Nat.add(c, s), 1n+Nat.add(c2, s2)), +k: T.Le(m2, m),
  g: Grown(a, Some{B.Smelt{c, s, m, p, t}})) -> M.Both(Dropped(a, Some{B.Smelt{c2, s2, m2, p, t}}), No(False{})):
  (f, (l, q)) = g
  ((thin_step(core(a), c, s, m, p, c2, s2, m2, h, k, f), (later_none(row(a), None{}, l),
    still_no(lifts(a), a, Some{B.Smelt{c, s, m, p, t}}, Some{B.Smelt{c2, s2, m2, p, t}}, {==}, {==}, q))), {==})

def sub_one(n: Nat) -> T.Le(n, 1n+Nat.sub(n, 1n)):
  match n:
    case 0n:
      {==}
    case 1n+0n:
      {==}
    case 1n+(1n++m):
      A.le_refl(m)

def sub_le(n: Nat) -> T.Le(Nat.sub(n, 1n), n):
  match n:
    case 0n:
      {==}
    case 1n+0n:
      {==}
    case 1n+(1n++m):
      A.le_succ(m)

def drop_tray(a: Maybe<&2, Core>, f: Fuller(a, None{})) -> Thinner(a, None{}):
  match a:
    case None{}:
      Unit{}
    case Some{Core{+c, +s, +m, +p}}:
      f

def DropOk(+a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+c}:
      M.Both(Yes(B.taken(b)), M.Both(No(B.asleep(b)), M.Both(Dropped(a, Some{c}), No(B.asleep(Some{c})))))

def less_drop(b: Maybe<&2, B.Cell>, item: M.Item, +a: Maybe<&2, B.Cell>, +g: Grown(a, b)) -> DropOk(a, b, B.less_one(b, item)):
  match b:
    case None{}:
      Unit{}
    case Some{B.Belt{+b0, +b1, +b2}}:
      Unit{}
    case Some{B.Smelt{+b0, +b1, +b2, +b3, +b4}}:
      match item:
        case M.Coal{}:
          ({==}, ({==}, smelt_drop(a, b0, b1, b2, b3, b4, Nat.sub(b0, 1n), b1, b2, A.add_le_add_r(b0, 1n+Nat.sub(b0, 1n), b1, sub_one(b0)), A.le_refl(b2), g)))
        case M.Sand{}:
          ({==}, ({==}, smelt_drop(a, b0, b1, b2, b3, b4, b0, Nat.sub(b1, 1n), b2, (%A.add_succ(b0, Nat.sub(b1, 1n)) : T.Le(Nat.add(b0, b1), _)
            A.add_le_add_l(b0, b1, 1n+Nat.sub(b1, 1n), sub_one(b1))), A.le_refl(b2), g)))
        case M.Silicon{}:
          ({==}, ({==}, smelt_drop(a, b0, b1, b2, b3, b4, b0, b1, Nat.sub(b2, 1n), A.le_succ(Nat.add(b0, b1)), sub_le(b2), g)))
    case Some{B.Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}}:
      Unit{}
    case Some{B.Lanes{+b0, +b1, +b2, +b3, +b4}}:
      Unit{}
    case Some{B.Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}}:
      Unit{}
    case Some{B.Flips{+b0, +b1, +b2, +b3}}:
      Unit{}
    case Some{B.Lift{+b0, +b1, +b2}}:
      Unit{}
    case Some{B.Tray{+b0, +b1, +b2, +b3, +b4, +b5}}:
      (f, (l, q)) = g
      +n = {B.Tray{b0, Nat.sub(b1, 1n), Nat.is_lt(1n, b1), b3, b4, b5} : B.Cell}
      ({==}, ({==}, ((drop_tray(core(a), f), (later_none(row(a), None{}, l), still_no(lifts(a), a, Some{B.Tray{b0, b1, b2, b3, b4, b5}}, Some{n}, {==}, {==}, q))), {==})))
    case Some{B.Still{}}:
      Unit{}

def less_here(+i: Nat, +c: B.Cell, +w: B.Work, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +has: Yes(B.taken(cell(cells, i))), +z0: No(B.asleep(cell(cells, i))), +z: No(B.asleep(Some{c})), +d: Dropped(cell(B.cells_of(w), i), Some{c}),
  r: Rel(False{}, i, w, B.Work{cells, done, todo, sold, wrong, lost})) -> RelD(i, w, B.put(i, c, False{}, B.Work{cells, done, todo, sold, wrong, lost})):
  ((r1, r2), (r3, r4)) = r
  +s = {get_same(cells, i, c, has) : {cell(List.set(&2, B.Cell, cells, i, c), i) == Some{c} : Maybe<&2, B.Cell>}}
  ((r1, (%Equal.sym(Maybe<&2, B.Cell>, cell(List.set(&2, B.Cell, cells, i, c), i), Some{c}, s) : {Nat.add(cnt(todo, i), M.ones(B.asleep(_))) == left(i, w) : Nat}
      %Equal.sym(Bool, B.asleep(Some{c}), False{}, z) : {Nat.add(cnt(todo, i), M.ones(_)) == left(i, w) : Nat}
      (%z0 : {Nat.add(cnt(todo, i), M.ones(_)) == left(i, w) : Nat}
        r2))),
    ((%Equal.sym(Maybe<&2, B.Cell>, cell(List.set(&2, B.Cell, cells, i, c), i), Some{c}, s) : Dropped(cell(B.cells_of(w), i), _)
      d), r4))

def less_same(+x: Nat, +i: Nat, +c: B.Cell, +w: B.Work, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +ix: {i == x : Nat}, +has: Yes(B.taken(cell(cells, i))), +z0: No(B.asleep(cell(cells, i))), +z: No(B.asleep(Some{c})), +d: Dropped(cell(B.cells_of(w), i), Some{c}),
  +r: Rel(False{}, x, w, B.Work{cells, done, todo, sold, wrong, lost})) -> RelD(x, w, B.put(i, c, False{}, B.Work{cells, done, todo, sold, wrong, lost})):
  %ix : RelD(_, w, B.put(i, c, False{}, B.Work{cells, done, todo, sold, wrong, lost}))
  less_here(i, c, w, cells, done, todo, sold, wrong, lost, has, z0, z, d, (%Equal.sym(Nat, i, x, ix) : Rel(False{}, _, w, B.Work{cells, done, todo, sold, wrong, lost})
    r))

# The item that x gave is gone from it, or x is another block.
def less_go(b: Bool, got: Maybe<&2, B.Cell>, +x: Nat, +i: Nat, +w: B.Work, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, x) == b : Bool}, +r: Rel(False{}, x, w, B.Work{cells, done, todo, sold, wrong, lost}), d: DropOk(cell(B.cells_of(w), i), cell(cells, i), got)) ->
    RelD(x, w, B.stored(got, False{}, Some{i}, B.Work{cells, done, todo, sold, wrong, lost})):
  match b got:
    case b None{}:
      +v = {B.Work{cells, done, todo, sold, wrong, lost} : B.Work}
      rel_drop(x, w, B.lose(v), rel_trans(False{}, x, w, v, B.lose(v), r, rel_lose(False{}, x, v)))
    case False{} Some{+c}:
      +v = {B.Work{cells, done, todo, sold, wrong, lost} : B.Work}
      rel_drop(x, w, B.put(i, c, False{}, v), rel_trans(False{}, x, w, v, B.put(i, c, False{}, v), r, put_other(False{}, x, i, c, False{}, v, e)))
    case True{} Some{+c}:
      (has, (z0, (dr, z))) = d
      less_same(x, i, c, w, cells, done, todo, sold, wrong, lost, M.nat_sound(i, x, e), has, z0, z, dr, r)

def less_other(got: Maybe<&2, B.Cell>, +fix: Bool, +x: Nat, +i: Nat, +w: B.Work, +e: No(Nat.is_eq(i, x))) -> Rel(fix, x, w, B.stored(got, False{}, Some{i}, w)):
  match got:
    case None{}:
      rel_lose(fix, x, w)
    case Some{+c}:
      put_other(fix, x, i, c, False{}, w, e)

def less_rel(+x: Nat, +i: Nat, +item: M.Item, +w: B.Work, v: B.Work, +r: Rel(False{}, x, w, v), +g: Rel(False{}, i, w, v)) -> RelD(x, w, B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{i}), item), False{}, Some{i}, v)):
  match v:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      ((g1, g2), (g3, g4)) = g
      less_go(Nat.is_eq(i, x), B.less_one(cell(cells, i), item), x, i, w, cells, done, todo, sold, wrong, lost, {==}, r, less_drop(cell(cells, i), item, cell(B.cells_of(w), i), g3))

# ---- What an unloader's turn does ----

def moved_of(r: B.Moved) -> B.Work:
  match r:
    case B.Moved{c, w}:
      w

def cell_of(r: B.Moved) -> B.Cell:
  match r:
    case B.Moved{c, w}:
      c

def free_safe1(fix: Bool, +x: Nat, +parts: +List<B.Part>, +to: Nat, +item: M.Item, +h: No(fix)) -> Yes(safe(fix, x, parts, Some{to}, item)):
  match fix:
    case True{}:
      Empty.absurd(Yes(safe(True{}, x, parts, Some{to}, item)), A.true_false(h))
    case False{}:
      {==}

def lifted_rel(got: Maybe<&2, B.Work>, +fix: Bool, +x: Nat, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work, r: RelM(fix, x, w, got), +e: No(Nat.is_eq(from, x))) ->
    Rel(fix, x, w, moved_of(B.lifted(got, from, to, item, sorted, now, full, w))):
  match got:
    case None{}:
      rel_lose(fix, x, w)
    case Some{+v}:
      rel_trans(fix, x, w, v, B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v), r,
        less_other(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), fix, x, from, v, e))

def lifted_drop(got: Maybe<&2, B.Work>, +x: Nat, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work, r: RelM(False{}, x, w, got), g: RelM(False{}, from, w, got)) ->
    RelD(x, w, moved_of(B.lifted(got, from, to, item, sorted, now, full, w))):
  match got:
    case None{}:
      rel_drop(x, w, B.lose(w), rel_lose(False{}, x, w))
    case Some{+v}:
      less_rel(x, from, item, w, v, r, g)

# x is no partner: it stays as it is, or is only filled.
def not_safe(fix: Bool, +x: Nat, +parts: +List<B.Part>, +to: Nat, +item: M.Item, +h: No(Nat.is_eq(to, x))) -> Yes(safe(fix, x, parts, Some{to}, item)):
  match fix:
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(to, x), False{}, h) : Yes(Bool.not(_) || spurns(B.part_at(parts, Some{to}), item))
      {==}
    case False{}:
      {==}

def moving_rel(yes: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +me: Nat, +w: B.Work, +ht: No(Nat.is_eq(to, x)), +hf: No(Nat.is_eq(from, x))) ->
    Rel(fix, x, w, moved_of(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w))):
  match yes:
    case False{}:
      rel_refl(fix, x, w)
    case True{}:
      lifted_rel(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), fix, x, from, to, item, sorted, now, full, w,
        give_rel(fix, x, parts, t, Some{to}, dir, B.plain(me), item, w, op, not_safe(fix, x, parts, to, item, ht)), hf)

def not_no(b: Bool, e: Yes(Bool.not(b))) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), M.clash(e))
    case False{}:
      {==}

def move_rel(a: Maybe<&2, B.Stat>, b: Maybe<&2, B.Stat>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +me: Nat, +w: B.Work, +ha: Yes(far_one(a, x)), +hb: Yes(far_one(b, x))) ->
    Rel(fix, x, w, moved_of(B.move(a, b, item, sorted, now, full, parts, t, me, w))):
  match a b:
    case None{} b:
      rel_refl(fix, x, w)
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} None{}:
      rel_refl(fix, x, w)
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_rel(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), fix, x, parts, op, t, tk, td, fk, item, sorted, now, full, me, w, not_no(Nat.is_eq(tk, x), ha), not_no(Nat.is_eq(fk, x), hb))

def moving_drop(yes: Bool, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +me: Nat, +w: B.Work) ->
    RelD(x, w, moved_of(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w))):
  match yes:
    case False{}:
      rel_drop(x, w, w, rel_refl(False{}, x, w))
    case True{}:
      lifted_drop(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), x, from, to, item, sorted, now, full, w,
        give_rel(False{}, x, parts, t, Some{to}, dir, B.plain(me), item, w, {==}, {==}), give_rel(False{}, from, parts, t, Some{to}, dir, B.plain(me), item, w, {==}, {==}))

def move_drop(a: Maybe<&2, B.Stat>, b: Maybe<&2, B.Stat>, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +me: Nat, +w: B.Work) ->
    RelD(x, w, moved_of(B.move(a, b, item, sorted, now, full, parts, t, me, w))):
  match a b:
    case None{} b:
      rel_drop(x, w, w, rel_refl(False{}, x, w))
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} None{}:
      rel_drop(x, w, w, rel_refl(False{}, x, w))
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_drop(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), x, parts, t, tk, td, fk, item, sorted, now, full, me, w)

# What an unloader tries has the neighbours of its list.
def FarChosen(c: Maybe<&2, B.Chosen>, +x: Nat) -> Data:
  match c:
    case None{}:
      Unit
    case Some{B.Chosen{item, ss}}:
      Yes(far(ss, x))

def try_far(yes: Bool, +item: M.Item, +ss: +List<B.Stat>, +x: Nat, +h: Yes(far(ss, x))) -> FarChosen(B.chosen(yes, item, ss), x):
  match yes:
    case True{}:
      h
    case False{}:
      Unit{}

def or_far(a: Maybe<&2, B.Chosen>, b: Unit -> Maybe<&2, B.Chosen>, +x: Nat, h: FarChosen(a, x), g: @u:Unit -> FarChosen(b(u), x)) -> FarChosen(B.or_try(a, b), x):
  match a:
    case Some{c}:
      h
    case None{}:
      g(Unit{})

def tried_far(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +x: Nat, +h: Yes(strange(ps, x))) -> FarChosen(B.try(ps, parts, cells, me, item), x):
  try_far(B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, B.stats(ps, parts, cells, me, item), x, far_stats(ps, parts, cells, me, item, x, h))

def choose_far(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +x: Nat, +h: Yes(strange(ps, x))) -> FarChosen(B.choose(set, last, ps, parts, cells, me), x):
  match set:
    case Some{+item}:
      tried_far(ps, parts, cells, me, item, x, h)
    case None{}:
      or_far(B.try(ps, parts, cells, me, B.after_item(last)), u => B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last)), x,
        tried_far(ps, parts, cells, me, B.after_item(last), x, h),
        u => or_far(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last), x, tried_far(ps, parts, cells, me, B.after_item(B.after_item(last)), x, h),
          v => tried_far(ps, parts, cells, me, last, x, h)))

def far_all(+ss: +List<B.Stat>, +x: Nat, +h: Yes(far(ss, x))) -> Yes(far(B.sort(B.bump(ss), Nil{}), x)):
  far_sort(B.bump(ss), Nil{}, x, far_bump(ss, x, h), {==})

def act_rel(c: Maybe<&2, B.Chosen>, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +me: Nat, +w: B.Work, h: FarChosen(c, x)) -> Rel(fix, x, w, moved_of(B.act(c, now, full, last, ps, parts, t, me, w))):
  match c:
    case None{}:
      rel_refl(fix, x, w)
    case Some{B.Chosen{+item, +ss}}:
      +so = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      +hs = {far_all(ss, x, h) : Yes(far(so, x))}
      move_rel(B.first_taker(so), B.last_giver(so), fix, x, parts, op, t, item, so, now, full, me, w, far_first(so, x, hs), far_last(so, x, hs))

def act_drop(c: Maybe<&2, B.Chosen>, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +me: Nat, +w: B.Work) ->
    RelD(x, w, moved_of(B.act(c, now, full, last, ps, parts, t, me, w))):
  match c:
    case None{}:
      rel_drop(x, w, w, rel_refl(False{}, x, w))
    case Some{B.Chosen{+item, +ss}}:
      +so = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      move_drop(B.first_taker(so), B.last_giver(so), x, parts, t, item, so, now, full, me, w)

def lifting_rel(few: Bool, wait: Bool, +fix: Bool, +x: Nat, +parts: +List<B.Part>, +op: Yes(open(fix, parts, x)), +t: B.Tick, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +me: Nat, +w: B.Work, +h: Yes(strange(ps, x))) ->
    Rel(fix, x, w, moved_of(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w))):
  match few wait:
    case True{} wait:
      rel_refl(fix, x, w)
    case False{} True{}:
      rel_refl(fix, x, w)
    case False{} False{}:
      act_rel(B.choose(set, last, ps, parts, B.cells_of(w), me), fix, x, parts, op, t, now, full, last, ps, me, w, choose_far(set, last, ps, parts, B.cells_of(w), me, x, h))

def lifting_drop(few: Bool, wait: Bool, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +me: Nat, +w: B.Work) ->
    RelD(x, w, moved_of(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w))):
  match few wait:
    case True{} wait:
      rel_drop(x, w, w, rel_refl(False{}, x, w))
    case False{} True{}:
      rel_drop(x, w, w, rel_refl(False{}, x, w))
    case False{} False{}:
      act_drop(B.choose(set, last, ps, parts, B.cells_of(w), me), x, parts, t, now, full, last, ps, me, w)
