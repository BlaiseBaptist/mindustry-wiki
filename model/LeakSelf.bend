# The visited block itself: it is counted once a round, and what the idle smelter,
# the empty outlet belt and a waiting unloader do.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# How often block x is done or still to come, asleep counting as to come.
def tally(+x: Nat, +w: B.Work) -> Nat:
  Nat.add(V.cnt(V.done_of(w), x), V.left(x, w))

def Once(+x: Nat, +w: B.Work) -> Data:
  {tally(x, w) == 1n : Nat}

def once_passed(+x: Nat, +w: B.Work, +v: B.Work, +o: Once(x, w), p: S.Passed(x, w, v)) -> Once(x, v):
  ((a, b), c) = p
  %Equal.sym(Nat, V.cnt(V.done_of(v), x), V.cnt(V.done_of(w), x), a) : {Nat.add(_, V.left(x, v)) == 1n : Nat}
  %Equal.sym(Nat, V.left(x, v), V.left(x, w), b) : {Nat.add(V.cnt(V.done_of(w), x), _) == 1n : Nat}
  o

# Belts, smelters and unloaders stay what they are.
def seated(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Belt{load, low, nap}}:
      True{}
    case Some{B.Smelt{coal, sand, made, progress, turn}}:
      True{}
    case Some{B.Lift{timer, last, ps}}:
      True{}
    case o:
      False{}

def taken_core(b: Maybe<&2, B.Cell>, +c: Nat, +s: Nat, +m: Nat, +p: U32, h: V.Thinner(Some{V.Core{c, s, m, p}}, V.core(b))) -> Yes(B.taken(b)):
  match b:
    case None{}:
      Empty.absurd(Yes(False{}), h)
    case Some{d}:
      {==}

def taken_row(b: Maybe<&2, B.Cell>, +h: Maybe<&2, V.Head>, +n: Bool, g: V.Later(Some{V.Row{h, n}}, V.row(b))) -> Yes(B.taken(b)):
  match b:
    case None{}:
      Empty.absurd(Yes(False{}), g)
    case Some{d}:
      {==}

def taken_of(a: Maybe<&2, B.Cell>, +b: Maybe<&2, B.Cell>, +k: Yes(seated(a)), d: V.Dropped(a, b)) -> Yes(B.taken(b)):
  match a:
    case None{}:
      Empty.absurd(Yes(B.taken(b)), M.clash(k))
    case Some{B.Belt{+a0, +a1, +a2}}:
      (x, (y, z)) = d
      taken_row(b, V.head(a0), Nat.is_eq(a2, 60n), y)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      (x, y) = d
      taken_core(b, a0, a1, a2, a3, x)
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      Empty.absurd(Yes(B.taken(b)), M.clash(k))
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Yes(B.taken(b)), M.clash(k))
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      Empty.absurd(Yes(B.taken(b)), M.clash(k))
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      Empty.absurd(Yes(B.taken(b)), M.clash(k))
    case Some{B.Lift{+a0, +a1, +a2}}:
      (x, (y, z)) = d
      %Equal.sym(Maybe<&2, B.Cell>, b, Some{B.Lift{a0, a1, a2}}, z) : Yes(B.taken(_))
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Yes(B.taken(b)), M.clash(k))
    case Some{B.Still{}}:
      Empty.absurd(Yes(B.taken(b)), M.clash(k))

def zero_l(a: Nat, b: Nat, e: {Nat.add(a, b) == 0n : Nat}) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+n:
      Empty.absurd({1n+n == 0n : Nat}, A.succ_zero(Nat.add(n, b), e))

def zero_r(a: Nat, b: Nat, e: {Nat.add(a, b) == 0n : Nat}) -> {b == 0n : Nat}:
  match a:
    case 0n:
      e
    case 1n+n:
      Empty.absurd({b == 0n : Nat}, A.succ_zero(Nat.add(n, b), e))

def Clear(+x: Nat, +w: B.Work) -> Data:
  M.Both({V.cnt(V.done_of(w), x) == 0n : Nat}, M.Both({V.cnt(V.todo_of(w), x) == 0n : Nat}, {V.nap(B.cells_of(w), x) == 0n : Nat}))

# The block at the head of the order isn't anywhere else.
def head_sum(+i: Nat, +d: Nat, +r: Nat, +n: Nat, +b: Bool, +s: Yes(b), +e: {Nat.add(d, Nat.add(Nat.add(M.ones(b), r), n)) == 1n : Nat}) -> {Nat.add(d, Nat.add(r, n)) == 0n : Nat}:
  A.succ_inj(Nat.add(d, Nat.add(r, n)), 0n, Equal.trans(Nat, 1n+Nat.add(d, Nat.add(r, n)), Nat.add(d, 1n+Nat.add(r, n)), 1n, Equal.sym(Nat, Nat.add(d, 1n+Nat.add(r, n)), 1n+Nat.add(d, Nat.add(r, n)), A.add_succ(d, Nat.add(r, n))),
    (%s : {Nat.add(d, Nat.add(Nat.add(M.ones(_), r), n)) == 1n : Nat}
      e)))

def head_clear(+i: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +o: Once(i, B.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    Clear(i, B.Work{cells, done, rest, sold, wrong, lost}):
  +z = {head_sum(i, V.cnt(done, i), V.cnt(rest, i), V.nap(cells, i), Nat.is_eq(i, i), M.nat_same(i), o) : {Nat.add(V.cnt(done, i), Nat.add(V.cnt(rest, i), V.nap(cells, i))) == 0n : Nat}}
  +y = {zero_r(V.cnt(done, i), Nat.add(V.cnt(rest, i), V.nap(cells, i)), z) : {Nat.add(V.cnt(rest, i), V.nap(cells, i)) == 0n : Nat}}
  (zero_l(V.cnt(done, i), Nat.add(V.cnt(rest, i), V.nap(cells, i)), z), (zero_l(V.cnt(rest, i), V.nap(cells, i), y), zero_r(V.cnt(rest, i), V.nap(cells, i), y)))

def clear_passed(+x: Nat, +w: B.Work, +v: B.Work, c: Clear(x, w), p: S.Passed(x, w, v)) -> Clear(x, v):
  (c1, (c2, c3)) = c
  ((a, b), d) = p
  +l = {Equal.trans(Nat, V.left(x, v), V.left(x, w), 0n, b,
    (%Equal.sym(Nat, V.cnt(V.todo_of(w), x), 0n, c2) : {Nat.add(_, V.nap(B.cells_of(w), x)) == 0n : Nat}
      c3)) : {V.left(x, v) == 0n : Nat}}
  (Equal.trans(Nat, V.cnt(V.done_of(v), x), V.cnt(V.done_of(w), x), 0n, a, c1),
    (zero_l(V.cnt(V.todo_of(v), x), V.nap(B.cells_of(v), x), l), zero_r(V.cnt(V.todo_of(v), x), V.nap(B.cells_of(v), x), l)))

# Afterwards it holds cell c, is counted once and, unless it fell asleep, is done.
def Settled(+i: Nat, +c: B.Cell, +v: B.Work) -> Data:
  M.Both({V.cell(B.cells_of(v), i) == Some{c} : Maybe<&2, B.Cell>}, M.Both(Once(i, v), {V.cnt(V.todo_of(v), i) == 0n : Nat}))

def requeue_self(gone: Bool, +i: Nat, +c: B.Cell, w: B.Work, +g: {B.asleep(Some{c}) == gone : Bool}, +has: Yes(B.taken(V.cell(B.cells_of(w), i))), z: Clear(i, w)) -> Settled(i, c, B.requeue(gone, c, i, w)):
  match gone w:
    case True{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (zd, (+zt, zn)) = z
      +s = {V.get_same(cells, i, c, has) : {V.cell(List.set(&2, B.Cell, cells, i, c), i) == Some{c} : Maybe<&2, B.Cell>}}
      +y = {Equal.trans(Nat, V.cnt(M.swap(todo), i), V.cnt(todo, i), 0n, S.cnt_swap(todo, i), zt) : {V.cnt(M.swap(todo), i) == 0n : Nat}}
      (s, ((%Equal.sym(Maybe<&2, B.Cell>, V.cell(List.set(&2, B.Cell, cells, i, c), i), Some{c}, s) : {Nat.add(V.cnt(done, i), Nat.add(V.cnt(M.swap(todo), i), M.ones(B.asleep(_)))) == 1n : Nat}
        %Equal.sym(Nat, V.cnt(M.swap(todo), i), 0n, y) : {Nat.add(V.cnt(done, i), Nat.add(_, M.ones(B.asleep(Some{c})))) == 1n : Nat}
        %Equal.sym(Bool, B.asleep(Some{c}), True{}, g) : {Nat.add(V.cnt(done, i), M.ones(_)) == 1n : Nat}
        %Equal.sym(Nat, V.cnt(done, i), 0n, zd) : {Nat.add(_, 1n) == 1n : Nat}
        {==}), y))
    case False{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (zd, (+zt, zn)) = z
      +s = {V.get_same(cells, i, c, has) : {V.cell(List.set(&2, B.Cell, cells, i, c), i) == Some{c} : Maybe<&2, B.Cell>}}
      (s, ((%Equal.sym(Maybe<&2, B.Cell>, V.cell(List.set(&2, B.Cell, cells, i, c), i), Some{c}, s) : {Nat.add(Nat.add(M.ones(Nat.is_eq(i, i)), V.cnt(done, i)), Nat.add(V.cnt(todo, i), M.ones(B.asleep(_)))) == 1n : Nat}
        %Equal.sym(Nat, V.cnt(todo, i), 0n, zt) : {Nat.add(Nat.add(M.ones(Nat.is_eq(i, i)), V.cnt(done, i)), Nat.add(_, M.ones(B.asleep(Some{c})))) == 1n : Nat}
        %Equal.sym(Bool, B.asleep(Some{c}), False{}, g) : {Nat.add(Nat.add(M.ones(Nat.is_eq(i, i)), V.cnt(done, i)), M.ones(_)) == 1n : Nat}
        %Equal.sym(Nat, V.cnt(done, i), 0n, zd) : {Nat.add(Nat.add(M.ones(Nat.is_eq(i, i)), _), 0n) == 1n : Nat}
        %Equal.sym(Bool, Nat.is_eq(i, i), True{}, M.nat_same(i)) : {Nat.add(Nat.add(M.ones(_), 0n), 0n) == 1n : Nat}
        {==}), zt))

def sleep_same(c: B.Cell) -> {B.asleep(Some{c}) == B.cell_asleep(c) : Bool}:
  match c:
    case B.Belt{+a0, +a1, +a2}:
      {==}
    case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      {==}
    case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      {==}
    case B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case B.Lift{+a0, +a1, +a2}:
      {==}
    case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case B.Still{}:
      {==}

def settle_self(+i: Nat, r: B.Moved, +has: Yes(B.taken(V.cell(B.cells_of(V.moved_of(r)), i))), z: Clear(i, V.moved_of(r))) -> Settled(i, V.cell_of(r), B.settle(i, r)):
  match r:
    case B.Moved{+c, +w}:
      requeue_self(B.cell_asleep(c), i, c, w, sleep_same(c), has, z)

# A visit to block i itself, whatever it does.
def visit_self(+i: Nat, +c: B.Cell, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +ec: {V.cell(B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>},
  +k: Yes(seated(Some{c})), z: Clear(i, w)) -> Settled(i, V.cell_of(B.update(part, c, parts, t, i, w)), B.visit(Some{c}, part, parts, t, i, w)):
  +r = {B.update(part, c, parts, t, i, w) : B.Moved}
  +d = {S.update_drop(part, c, i, parts, t, i, w) : V.RelD(i, w, V.moved_of(r))}
  settle_self(i, r, taken_of(V.cell(B.cells_of(w), i), V.cell(B.cells_of(V.moved_of(r)), i), (%Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), i), Some{c}, ec) : Yes(seated(_))
    k), S.reld_drop(i, w, V.moved_of(r), d)), clear_passed(i, w, V.moved_of(r), z, S.dropped_passed(i, w, V.moved_of(r), d)))
