import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The sums behind one maker with one belt in and a liquid out (slag, oil,
# cryofluid), without the machine. Written by explore/fluids/proof/pre.py from sums.src.
#
# k is one working tick, in a unit that makes everything whole. A craft takes one
# item and C ticks. An item crosses the belt in E visits at most, and stays h
# visits behind the one before it.
#   a: items in the maker, row: the items on its belt, l: items waiting at the inlet.
#   left: ticks the craft still has to go (C if there is no craft).
#   e, f, i in a row: visits until the first, second, third item is at the end, at most.
#   d: how far the work is behind what is asked for.
#   g: what the supply still owes, at most one item.
#   f0, f1: 1 if the maker, the belt still has its turn in this tick, else 0.
#   q: 1 while the inlet is being emptied onto the belt, else 0.
# The maker keeps up because d never gets above 2 C + E ticks (Cap): the work lags
# at most what is in the print and still owed (Line), and every item on the belt
# (Due) and at the inlet (Queue) gets there before the maker needs it.


type Row is Data:
  W0{}
  W1{e: Nat}
  W2{e: Nat, f: Nat}
  W3{e: Nat, f: Nat, i: Nat}

def count(row: Row) -> Nat:
  match row:
    case W0{}:
      0n
    case W1{e}:
      1n
    case W2{e, f}:
      2n
    case W3{e, f, i}:
      3n

def Sizes(+k: Nat, +C: Nat, +E: Nat, +h: Nat) -> Data:
  M.Both(M.Both(T.Le(Nat.mul(h, k), Nat.mul(1n, Nat.mul(C, k))), T.Le(Nat.mul(1n, k), Nat.mul(1n, Nat.mul(C, k)))), M.Both(T.Le(Nat.mul(E, k), Nat.mul(8n, Nat.mul(C, k))), M.Both(T.Le(1n, h), T.Le(1n, E))))

def gap_c(+k: Nat, +C: Nat, +E: Nat, +h: Nat, s: Sizes(k, C, E, h)) -> T.Le(Nat.mul(h, k), Nat.mul(1n, Nat.mul(C, k))):
  ((a, b), (c, (d, e))) = s
  a

def tick_c(+k: Nat, +C: Nat, +E: Nat, +h: Nat, s: Sizes(k, C, E, h)) -> T.Le(Nat.mul(1n, k), Nat.mul(1n, Nat.mul(C, k))):
  ((a, b), (c, (d, e))) = s
  b

def way_c(+k: Nat, +C: Nat, +E: Nat, +h: Nat, s: Sizes(k, C, E, h)) -> T.Le(Nat.mul(E, k), Nat.mul(8n, Nat.mul(C, k))):
  ((a, b), (c, (d, e))) = s
  c

def some_h(+k: Nat, +C: Nat, +E: Nat, +h: Nat, s: Sizes(k, C, E, h)) -> T.Le(1n, h):
  ((a, b), (c, (d, e))) = s
  d

def some_e(+k: Nat, +C: Nat, +E: Nat, +h: Nat, s: Sizes(k, C, E, h)) -> T.Le(1n, E):
  ((a, b), (c, (d, e))) = s
  e

def Rest(a: Nat, +C: Nat, +left: Nat) -> Data:
  match a:
    case 0n:
      {left == C : Nat}
    case 1n+b:
      Unit

def Line(+k: Nat, +C: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: Row) -> Data:
  T.Le(Nat.add(d, Nat.mul(C, k)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.add(Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)))), Nat.add(g, Nat.mul(left, k))))

def Cap(a: Nat, +f0: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +d: Nat) -> Data:
  match a:
    case 0n:
      T.Le(d, Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)))
    case 1n+b:
      T.Le(d, Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.mul(f0, k)))

# m: the items before it, on the belt and in the maker.
def Due(+m: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +f1: Nat, +d: Nat, +e: Nat) -> Data:
  T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.mul(m, Nat.mul(C, k)), Nat.mul(f1, k)))))

def Dues(row: Row, +a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +f1: Nat, +d: Nat) -> Data:
  match row:
    case W0{}:
      Unit
    case W1{+e}:
      M.Both(T.Le(1n, e), Due(a, k, C, E, h, left, f1, d, e))
    case W2{+e, +f}:
      M.Both(M.Both(T.Le(1n, e), Due(a, k, C, E, h, left, f1, d, e)), M.Both(Due(1n+a, k, C, E, h, left, f1, d, f), T.Le(Nat.add(e, h), f)))
    case W3{+e, +f, +i}:
      M.Both(M.Both(T.Le(1n, e), Due(a, k, C, E, h, left, f1, d, e)), M.Both(M.Both(Due(1n+a, k, C, E, h, left, f1, d, f), T.Le(Nat.add(e, h), f)),
        M.Both(Due(2n+a, k, C, E, h, left, f1, d, i), T.Le(Nat.add(f, h), i))))

def Queue(l: Nat, +q: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +row: Row) -> Data:
  match l:
    case 0n:
      Unit
    case 1n+r:
      T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k))), Nat.mul(q, k)))))

def Stock(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: Row, +f0: Nat, +f1: Nat, +q: Nat) -> Data:
  M.Both(M.Both(Rest(a, C, left), Line(k, C, g, l, a, left, d, row)), M.Both(Cap(a, f0, k, C, E, h, d), M.Both(Dues(row, a, k, C, E, h, left, f1, d), Queue(l, q, k, C, E, h, left, a, d, row))))

# ---- Small steps ----

def k_e(+k: Nat, +e: Nat, +o: T.Le(1n, e)) -> T.Le(Nat.mul(1n, k), Nat.mul(e, k)):
  A.mul_le_mul_r(1n, e, k, o)

def left_most(+k: Nat, +C: Nat, +left: Nat, +o: {left == C : Nat}) -> T.Le(Nat.mul(left, k), Nat.mul(C, k)):
  %Equal.sym(Nat, left, C, o) : T.Le(Nat.mul(_, k), Nat.mul(C, k))
  A.le_refl(Nat.mul(C, k))

def left_least(+k: Nat, +C: Nat, +left: Nat, +o: {left == C : Nat}) -> T.Le(Nat.mul(C, k), Nat.mul(left, k)):
  %Equal.sym(Nat, left, C, o) : T.Le(Nat.mul(C, k), Nat.mul(_, k))
  A.le_refl(Nat.mul(C, k))

def sum_up(+k: Nat, +e: Nat, +h: Nat) -> T.Le(Nat.mul(Nat.add(e, h), k), Nat.add(Nat.mul(e, k), Nat.mul(h, k))):
  A.le_of_eq(Nat.mul(Nat.add(e, h), k), Nat.add(Nat.mul(e, k), Nat.mul(h, k)), A.add_mul(e, h, k))

# An item h visits after one that is in time.
def due_next(+m: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +f1: Nat, +d: Nat, +e: Nat, +sz: Sizes(k, C, E, h), +o: Due(m, k, C, E, h, left, f1, d, e)) -> Due(1n+m, k, C, E, h, left, f1, d, Nat.add(e, h)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{2n}, T.V{5n}}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Claim{T.V{1n}, T.Plus{T.V{7n}, T.V{8n}}}, T.Claim{T.V{8n}, T.Times{1n, T.V{2n}}}], [d, Nat.mul(Nat.add(e, h), k), Nat.mul(C, k), Nat.mul(E, k), Nat.mul(left, k), Nat.mul(m, Nat.mul(C, k)), Nat.mul(f1, k), Nat.mul(e, k), Nat.mul(h, k)], (o, (sum_up(k, e, h), (gap_c(k, C, E, h, sz), Unit{}))), {==})

# The later of two deadlines.
def pick(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      y
    case False{}:
      x

def later(+x: Nat, +y: Nat) -> Nat:
  pick(Nat.is_le(x, y), x, y)

def later_if(b: Bool, +x: Nat, +y: Nat, +e: {Nat.is_le(x, y) == b : Bool}) -> M.Both(T.Le(x, pick(b, x, y)), T.Le(y, pick(b, x, y))):
  match b:
    case True{}:
      (e, A.le_refl(y))
    case False{}:
      (A.le_refl(x), A.lt_le(y, x, A.lt_of_le_false(x, y, e)))

def later_l(+x: Nat, +y: Nat) -> T.Le(x, later(x, y)):
  T.first(T.Le(x, later(x, y)), T.Le(y, later(x, y)), later_if(Nat.is_le(x, y), x, y, {==}))

def later_r(+x: Nat, +y: Nat) -> T.Le(y, later(x, y)):
  T.second(T.Le(x, later(x, y)), T.Le(y, later(x, y)), later_if(Nat.is_le(x, y), x, y, {==}))

def due_pick(b: Bool, +x: Nat, +y: Nat, +m: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +f1: Nat, +d: Nat, ox: Due(m, k, C, E, h, left, f1, d, x), oy: Due(m, k, C, E, h, left, f1, d, y)) -> Due(m, k, C, E, h, left, f1, d, pick(b, x, y)):
  match b:
    case True{}:
      oy
    case False{}:
      ox

# ---- The belt's turn ----

def slid(+y: Nat, +m: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +o: Due(m, k, C, E, h, left, 1n, d, 1n+y)) -> Due(m, k, C, E, h, left, 0n, d, y):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{6n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.K{0n}}}}}}], [d, Nat.mul(y, k), Nat.mul(C, k), Nat.mul(E, k), Nat.mul(left, k), Nat.mul(m, Nat.mul(C, k)), k], (o, Unit{}), {==})

def due_slide(e: Nat, +m: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +some: T.Le(1n, e), o: Due(m, k, C, E, h, left, 1n, d, e)) -> Due(m, k, C, E, h, left, 0n, d, A.pred(e)):
  match e:
    case 0n:
      Empty.absurd(Due(m, k, C, E, h, left, 0n, d, 0n), M.clash(some))
    case 1n++y:
      slid(y, m, k, C, E, h, left, d, o)

# The first item came closer, or moved up. e2: its new deadline.
def first_slides(+a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +e: Nat, +left_e: T.Le(1n, A.pred(e)), +some: T.Le(1n, e), o: Due(a, k, C, E, h, left, 1n, d, e)) -> M.Both(T.Le(1n, A.pred(e)), Due(a, k, C, E, h, left, 0n, d, A.pred(e))):
  (left_e, due_slide(e, a, k, C, E, h, left, d, some, o))

def moved(+f: Nat, +e2: Nat, +h: Nat) -> Nat:
  later(A.pred(f), Nat.add(e2, h))

# One that follows: it comes closer, unless the one before it holds it up.
def follows(+m: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +f: Nat, +e2: Nat, +sz: Sizes(k, C, E, h), +some: T.Le(1n, f), +o: Due(1n+m, k, C, E, h, left, 1n, d, f), +o2: Due(m, k, C, E, h, left, 0n, d, e2)) ->
    M.Both(Due(1n+m, k, C, E, h, left, 0n, d, moved(f, e2, h)), T.Le(Nat.add(e2, h), moved(f, e2, h))):
  (due_pick(Nat.is_le(A.pred(f), Nat.add(e2, h)), A.pred(f), Nat.add(e2, h), 1n+m, k, C, E, h, left, 0n, d, due_slide(f, 1n+m, k, C, E, h, left, d, some, o), due_next(m, k, C, E, h, left, 0n, d, e2, sz, o2)),
    later_r(A.pred(f), Nat.add(e2, h)))

def after_one(+e: Nat, +h: Nat, +f: Nat, +some: T.Le(1n, e), +o: T.Le(Nat.add(e, h), f)) -> T.Le(1n, f):
  A.le_trans(1n, e, f, some, A.le_trans(e, Nat.add(e, h), f, A.le_add_r(e, h), o))

# Each item's deadline after a turn of the belt in which the first stays on it.
def slide(row: Row, +h: Nat) -> Row:
  match row:
    case W0{}:
      W0{}
    case W1{e}:
      W1{A.pred(e)}
    case W2{+e, +f}:
      W2{A.pred(e), moved(f, A.pred(e), h)}
    case W3{+e, +f, +i}:
      W3{A.pred(e), moved(f, A.pred(e), h), moved(i, moved(f, A.pred(e), h), h)}

def first_of(row: Row) -> Nat:
  match row:
    case W0{}:
      2n
    case W1{e}:
      e
    case W2{e, f}:
      e
    case W3{e, f, i}:
      e

def dues_slide(row: Row, +a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +sz: Sizes(k, C, E, h), +stay: T.Le(1n, A.pred(first_of(row))), o: Dues(row, a, k, C, E, h, left, 1n, d)) -> Dues(slide(row, h), a, k, C, E, h, left, 0n, d):
  match row:
    case W0{}:
      Unit{}
    case W1{+e}:
      (some, due) = o
      (stay, due_slide(e, a, k, C, E, h, left, d, some, due))
    case W2{+e, +f}:
      ((some_, due), (duef, apart)) = o
      +some = {some_ : T.Le(1n, e)}
      +e2 = {due_slide(e, a, k, C, E, h, left, d, some, due) : Due(a, k, C, E, h, left, 0n, d, A.pred(e))}
      ((stay, e2), follows(a, k, C, E, h, left, d, f, A.pred(e), sz, after_one(e, h, f, some, apart), duef, e2))
    case W3{+e, +f, +i}:
      ((some_, due), ((duef, apart_), (duei, apart2))) = o
      +some = {some_ : T.Le(1n, e)}
      +apart = {apart_ : T.Le(Nat.add(e, h), f)}
      +somef = {after_one(e, h, f, some, apart) : T.Le(1n, f)}
      +e2 = {due_slide(e, a, k, C, E, h, left, d, some, due) : Due(a, k, C, E, h, left, 0n, d, A.pred(e))}
      +f2 = {moved(f, A.pred(e), h) : Nat}
      +both = {follows(a, k, C, E, h, left, d, f, A.pred(e), sz, somef, duef, e2) : M.Both(Due(1n+a, k, C, E, h, left, 0n, d, f2), T.Le(Nat.add(A.pred(e), h), f2))}
      ((stay, e2), (both, follows(1n+a, k, C, E, h, left, d, i, f2, sz, after_one(f, h, i, somef, apart2), duei, T.first(Due(1n+a, k, C, E, h, left, 0n, d, f2), T.Le(Nat.add(A.pred(e), h), f2), both))))

def count_slide(row: Row, +h: Nat) -> {count(row) == count(slide(row, h)) : Nat}:
  match row:
    case W0{}:
      {==}
    case W1{e}:
      {==}
    case W2{e, f}:
      {==}
    case W3{e, f, i}:
      {==}

# Every item anew: from wherever it is it needs E visits at most.
def anew(row: Row, +E: Nat, +h: Nat) -> Row:
  match row:
    case W0{}:
      W0{}
    case W1{e}:
      W1{E}
    case W2{e, f}:
      W2{E, Nat.add(E, h)}
    case W3{e, f, i}:
      W3{E, Nat.add(E, h), Nat.add(Nat.add(E, h), h)}

def count_anew(row: Row, +E: Nat, +h: Nat) -> {count(row) == count(anew(row, E, h)) : Nat}:
  match row:
    case W0{}:
      {==}
    case W1{e}:
      {==}
    case W2{e, f}:
      {==}
    case W3{e, f, i}:
      {==}

def dues_anew(row: Row, +a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +f1: Nat, +d: Nat, +sz: Sizes(k, C, E, h), +o: Due(a, k, C, E, h, left, f1, d, E)) -> Dues(anew(row, E, h), a, k, C, E, h, left, f1, d):
  match row:
    case W0{}:
      Unit{}
    case W1{e}:
      (some_e(k, C, E, h, sz), o)
    case W2{e, f}:
      ((some_e(k, C, E, h, sz), o), (due_next(a, k, C, E, h, left, f1, d, E, sz, o), A.le_refl(Nat.add(E, h))))
    case W3{e, f, i}:
      +o2 = {due_next(a, k, C, E, h, left, f1, d, E, sz, o) : Due(1n+a, k, C, E, h, left, f1, d, Nat.add(E, h))}
      ((some_e(k, C, E, h, sz), o), ((o2, A.le_refl(Nat.add(E, h))), (due_next(1n+a, k, C, E, h, left, f1, d, Nat.add(E, h), sz, o2), A.le_refl(Nat.add(Nat.add(E, h), h)))))

def line_row(+k: Nat, +C: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: Row, +two: Row, +e: {count(row) == count(two) : Nat}, o: Line(k, C, g, l, a, left, d, row)) -> Line(k, C, g, l, a, left, d, two):
  %e : T.Le(Nat.add(d, Nat.mul(C, k)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.add(Nat.mul(_, Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)))), Nat.add(g, Nat.mul(left, k))))
  o

def queue_row(l: Nat, +q: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +row: Row, +two: Row, +e: {count(row) == count(two) : Nat}, o: Queue(l, q, k, C, E, h, left, a, d, row)) -> Queue(l, q, k, C, E, h, left, a, d, two):
  match l:
    case 0n:
      Unit{}
    case 1n+r:
      %e : T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(_, Nat.mul(C, k))), Nat.mul(q, k)))))
      o

# The belt had its turn, the first item stays on it.
law stock_slide:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f0: Nat
  for +sz: Sizes(k, C, E, h)
  for +stay: T.Le(1n, A.pred(first_of(row)))
  for s: Stock(k, C, E, h, g, l, a, left, d, row, f0, 1n, 0n)
  Stock(k, C, E, h, g, l, a, left, d, slide(row, h), f0, 0n, 0n)

def stock_slide(k, C, E, h, g, l, a, left, d, row, f0, sz, stay, s):
  ((rest, line), (+cap, (dues, queue))) = s
  ((rest, line_row(k, C, g, l, a, left, d, row, slide(row, h), count_slide(row, h), line)), (cap, (dues_slide(row, a, k, C, E, h, left, d, sz, stay, dues), queue_row(l, 0n, k, C, E, h, left, a, d, row, slide(row, h), count_slide(row, h), queue))))

# The maker is full: nothing is due.
law stock_hold:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f0: Nat
  for +sz: Sizes(k, C, E, h)
  for +few: T.Le(f0, 1n)
  for s: Stock(k, C, E, h, g, l, 10n+b, left, d, row, f0, 1n, 0n)
  Stock(k, C, E, h, g, l, 10n+b, left, d, anew(row, E, h), f0, 0n, 0n)

def hold_due(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +b: Nat, +left: Nat, +d: Nat, +f0: Nat, +sz: Sizes(k, C, E, h), +few: T.Le(f0, 1n), +cap: T.Le(d, Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.mul(f0, k)))) -> Due(10n+b, k, C, E, h, left, 0n, d, E):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{4n}}}}}}}}}}}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{6n}}}, T.Claim{T.Times{1n, T.V{6n}}, T.Times{1n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{8n, T.V{2n}}}], [d, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(left, k), Nat.mul(b, Nat.mul(C, k)), Nat.mul(f0, k), k], (cap, (A.mul_le_mul_r(f0, 1n, k, few), (tick_c(k, C, E, h, sz), (way_c(k, C, E, h, sz), Unit{})))), {==})

def stock_hold(k, C, E, h, g, l, b, left, d, row, f0, sz, few, s):
  ((rest, line), (+cap, (dues, queue))) = s
  ((rest, line_row(k, C, g, l, 10n+b, left, d, row, anew(row, E, h), count_anew(row, E, h), line)), (cap, (dues_anew(row, 10n+b, k, C, E, h, left, 0n, d, sz, hold_due(k, C, E, h, b, left, d, f0, sz, few, cap)), queue_row(l, 0n, k, C, E, h, left, 10n+b, d, row, anew(row, E, h), count_anew(row, E, h), queue))))

# The first item gets in; the next one is the first then.
def tail(row: Row) -> Row:
  match row:
    case W0{}:
      W0{}
    case W1{e}:
      W0{}
    case W2{e, f}:
      W1{f}
    case W3{e, f, i}:
      W2{f, i}

def Some_on(row: Row) -> Data:
  match row:
    case W0{}:
      Empty
    case W1{e}:
      Unit
    case W2{e, f}:
      Unit
    case W3{e, f, i}:
      Unit

def dues_give(row: Row, +a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +f1: Nat, +d: Nat, o: Dues(row, a, k, C, E, h, left, f1, d)) -> Dues(tail(row), 1n+a, k, C, E, h, left, f1, d):
  match row:
    case W0{}:
      Unit{}
    case W1{+e}:
      Unit{}
    case W2{+e, +f}:
      ((some, due), (duef, apart)) = o
      (after_one(e, h, f, some, apart), duef)
    case W3{+e, +f, +i}:
      ((some, due), ((duef, apart), (duei, apart2))) = o
      ((after_one(e, h, f, some, apart), duef), (duei, apart2))

def line_give(+k: Nat, +C: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n: Nat, +o: T.Le(Nat.add(d, Nat.mul(C, k)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.add(Nat.add(Nat.mul(C, k), Nat.mul(n, Nat.mul(C, k))), Nat.mul(l, Nat.mul(C, k)))), Nat.add(g, Nat.mul(left, k))))) -> T.Le(Nat.add(d, Nat.mul(C, k)), Nat.add(Nat.add(Nat.add(Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k))), Nat.add(Nat.mul(n, Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)))), Nat.add(g, Nat.mul(left, k)))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [d, Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(n, Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), g, Nat.mul(left, k)], (o, Unit{}), {==})

def line_tail(row: Row, +k: Nat, +C: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, on: Some_on(row), o: Line(k, C, g, l, a, left, d, row)) -> Line(k, C, g, l, 1n+a, left, d, tail(row)):
  match row:
    case W0{}:
      Empty.absurd(Line(k, C, g, l, 1n+a, left, d, W0{}), on)
    case W1{e}:
      line_give(k, C, g, l, a, left, d, 0n, o)
    case W2{e, f}:
      line_give(k, C, g, l, a, left, d, 1n, o)
    case W3{e, f, i}:
      line_give(k, C, g, l, a, left, d, 2n, o)

def queue_give(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +n: Nat, +q: Nat, +o: T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.add(Nat.mul(C, k), Nat.mul(n, Nat.mul(C, k)))), Nat.mul(q, k)))))) -> T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.add(Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k))), Nat.mul(n, Nat.mul(C, k))), Nat.mul(q, k))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}, T.V{6n}}}}}], [d, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(left, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(n, Nat.mul(C, k)), Nat.mul(q, k)], (o, Unit{}), {==})

def queue_tail(row: Row, l: Nat, +q: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, on: Some_on(row), o: Queue(l, q, k, C, E, h, left, a, d, row)) -> Queue(l, q, k, C, E, h, left, 1n+a, d, tail(row)):
  match row l:
    case W0{} l:
      Empty.absurd(Queue(l, q, k, C, E, h, left, 1n+a, d, W0{}), on)
    case W1{e} 0n:
      Unit{}
    case W2{e, f} 0n:
      Unit{}
    case W3{e, f, i} 0n:
      Unit{}
    case W1{e} 1n+r:
      queue_give(k, C, E, h, left, a, d, 0n, q, o)
    case W2{e, f} 1n+r:
      queue_give(k, C, E, h, left, a, d, 1n, q, o)
    case W3{e, f, i} 1n+r:
      queue_give(k, C, E, h, left, a, d, 2n, q, o)

def cap_give(a: Nat, +f0: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +d: Nat, o: Cap(a, f0, k, C, E, h, d)) -> Cap(1n+a, f0, k, C, E, h, d):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}}], [d, Nat.mul(C, k), Nat.mul(E, k), Nat.mul(f0, k)], (o, Unit{}), {==})
    case 1n+b:
      o

law stock_give:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f0: Nat
  for +f1: Nat
  for +q: Nat
  for +on: Some_on(row)
  for s: Stock(k, C, E, h, g, l, a, left, d, row, f0, f1, q)
  Stock(k, C, E, h, g, l, 1n+a, left, d, tail(row), f0, f1, q)

def stock_give(k, C, E, h, g, l, a, left, d, row, f0, f1, q, on, s):
  ((rest, line), (+cap, (dues, queue))) = s
  ((Unit{}, line_tail(row, k, C, g, l, a, left, d, on, line)), (cap_give(a, f0, k, C, E, h, d, cap), (dues_give(row, a, k, C, E, h, left, f1, d, dues), queue_tail(row, l, q, k, C, E, h, left, a, d, on, queue))))

# The belt is empty.
def stock_bare(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +f0: Nat, +f1: Nat, +new: Nat, +q: Nat, s: Stock(k, C, E, h, g, l, a, left, d, W0{}, f0, f1, q)) -> Stock(k, C, E, h, g, l, a, left, d, W0{}, f0, new, q):
  s

# ---- The maker's turn ----

# Nothing to work on.
law stock_wait:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f0: Nat
  for +f1: Nat
  for s: Stock(k, C, E, h, g, l, 0n, left, d, row, f0, f1, 0n)
  Stock(k, C, E, h, g, l, 0n, left, d, row, 0n, f1, 0n)

def stock_wait(k, C, E, h, g, l, left, d, row, f0, f1, s):
  s

# In the first tick there is no power yet; hardly anything is asked for then.
def cap_cold(a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +d: Nat, +sz: Sizes(k, C, E, h), +o: T.Le(d, Nat.mul(1n, k))) -> Cap(a, 0n, k, C, E, h, d):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{3n}}}, T.Claim{T.Times{1n, T.V{3n}}, T.Times{1n, T.V{1n}}}], [d, Nat.mul(C, k), Nat.mul(E, k), k], (o, (tick_c(k, C, E, h, sz), Unit{})), {==})
    case 1n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{3n}}}, T.Claim{T.Times{1n, T.V{3n}}, T.Times{1n, T.V{1n}}}], [d, Nat.mul(C, k), Nat.mul(E, k), k], (o, (tick_c(k, C, E, h, sz), Unit{})), {==})

def stock_cold(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: Row, +f0: Nat, +f1: Nat, +sz: Sizes(k, C, E, h), +o: T.Le(d, Nat.mul(1n, k)), s: Stock(k, C, E, h, g, l, a, left, d, row, f0, f1, 0n)) -> Stock(k, C, E, h, g, l, a, left, d, row, 0n, f1, 0n):
  ((rest, line), (cap, (dues, queue))) = s
  ((rest, line), (cap_cold(a, k, C, E, h, d, sz, o), (dues, queue)))

# y off d, or all of it.
def Lessened(+d: Nat, +y: Nat) -> Type:
  &v:Nat -> T.Le(d, Nat.add(v, y)) & (T.Le(Nat.add(v, y), d) | {v == 0n : Nat})

def lessen_if(+d: Nat, +y: Nat, o: {Nat.is_le(y, d) == True{} : Bool} | {Nat.is_lt(d, y) == True{} : Bool}) -> Lessened(d, y):
  match o:
    case Inl{x}:
      +e = {A.add_sub_of_le(y, d, x) : {Nat.add(y, Nat.sub(d, y)) == d : Nat}}
      +s = {Nat.sub(d, y) : Nat}
      +i = {Equal.trans(Nat, Nat.add(s, y), Nat.add(y, s), d, A.add_comm(s, y), e) : {Nat.add(s, y) == d : Nat}}
      (s, (A.le_of_eq(d, Nat.add(s, y), Equal.sym(Nat, Nat.add(s, y), d, i)), Inl{A.le_of_eq(Nat.add(s, y), d, i)}))
    case Inr{x}:
      (0n, (A.lt_le(d, y, x), Inr{{==}}))

def lessen(+d: Nat, +y: Nat) -> Lessened(d, y):
  lessen_if(d, y, A.le_or_gt(y, d))

# The deadlines stay, or are set anew because nothing is behind.
def Kept(+row: Row, +two: Row, +E: Nat, +h: Nat) -> Type:
  {row == two : Row} | {anew(row, E, h) == two : Row}

# After the maker's turn: v is behind, y was done.
def Worked(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +new: Nat, +d: Nat, +row: Row, +f1: Nat, +y: Nat) -> Type:
  &v:Nat -> &two:Row -> T.Le(d, Nat.add(v, y)) & (Kept(row, two, E, h) & Stock(k, C, E, h, g, l, a, new, v, two, 0n, f1, 0n))

# What a turn does to the sums: y off d; a craft with left to go has new to go, or
# is over (b items stay) and the next has new to go.
def On(+k: Nat, +C: Nat, +left: Nat, +new: Nat, +y: Nat) -> Data:
  T.Le(Nat.mul(left, k), Nat.add(Nat.mul(new, k), y))

def Over(+k: Nat, +C: Nat, +left: Nat, +new: Nat, +y: Nat) -> Data:
  M.Both({new == C : Nat}, M.Both(T.Le(Nat.mul(left, k), y), T.Le(Nat.mul(1n, k), y)))

def due_on(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +m: Nat, +left: Nat, +new: Nat, +y: Nat, +f1: Nat, +d: Nat, +v: Nat, +e: Nat, +on: On(k, C, left, new, y), +le: T.Le(Nat.add(v, y), d), +o: Due(m, k, C, E, h, left, f1, d, e)) -> Due(m, k, C, E, h, new, f1, v, e):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{7n}}, T.V{8n}}, T.Claim{T.Plus{T.V{8n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{9n}, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Claim{T.V{9n}, T.Plus{T.V{4n}, T.V{7n}}}], [v, Nat.mul(e, k), Nat.mul(C, k), Nat.mul(E, k), Nat.mul(new, k), Nat.mul(m, Nat.mul(C, k)), Nat.mul(f1, k), y, d, Nat.mul(left, k)], (le, (o, (on, Unit{}))), {==})

def due_over(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +m: Nat, +left: Nat, +new: Nat, +y: Nat, +f1: Nat, +d: Nat, +v: Nat, +e: Nat, +nw: {new == C : Nat}, +lf: T.Le(Nat.mul(left, k), y), +le: T.Le(Nat.add(v, y), d), +o: Due(1n+m, k, C, E, h, left, f1, d, e)) -> Due(m, k, C, E, h, new, f1, v, e):
  %Equal.sym(Nat, new, C, nw) : Due(m, k, C, E, h, _, f1, v, e)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{2n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{7n}}, T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{8n}, T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}}}}, T.Claim{T.V{8n}, T.V{6n}}], [v, Nat.mul(e, k), Nat.mul(C, k), Nat.mul(E, k), Nat.mul(m, Nat.mul(C, k)), Nat.mul(f1, k), y, d, Nat.mul(left, k)], (le, (o, (lf, Unit{}))), {==})

def dues_on(row: Row, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +a: Nat, +left: Nat, +new: Nat, +y: Nat, +f1: Nat, +d: Nat, +v: Nat, +on: On(k, C, left, new, y), +le: T.Le(Nat.add(v, y), d), o: Dues(row, a, k, C, E, h, left, f1, d)) -> Dues(row, a, k, C, E, h, new, f1, v):
  match row:
    case W0{}:
      Unit{}
    case W1{+e}:
      (some, due) = o
      (some, due_on(k, C, E, h, a, left, new, y, f1, d, v, e, on, le, due))
    case W2{+e, +f}:
      ((some, due), (duef, apart)) = o
      ((some, due_on(k, C, E, h, a, left, new, y, f1, d, v, e, on, le, due)), (due_on(k, C, E, h, 1n+a, left, new, y, f1, d, v, f, on, le, duef), apart))
    case W3{+e, +f, +i}:
      ((some, due), ((duef, apart), (duei, apart2))) = o
      ((some, due_on(k, C, E, h, a, left, new, y, f1, d, v, e, on, le, due)), ((due_on(k, C, E, h, 1n+a, left, new, y, f1, d, v, f, on, le, duef), apart), (due_on(k, C, E, h, 2n+a, left, new, y, f1, d, v, i, on, le, duei), apart2)))

def dues_over(row: Row, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +a: Nat, +left: Nat, +new: Nat, +y: Nat, +f1: Nat, +d: Nat, +v: Nat, +nw: {new == C : Nat}, +lf: T.Le(Nat.mul(left, k), y), +le: T.Le(Nat.add(v, y), d), o: Dues(row, 1n+a, k, C, E, h, left, f1, d)) -> Dues(row, a, k, C, E, h, new, f1, v):
  match row:
    case W0{}:
      Unit{}
    case W1{+e}:
      (some, due) = o
      (some, due_over(k, C, E, h, a, left, new, y, f1, d, v, e, nw, lf, le, due))
    case W2{+e, +f}:
      ((some, due), (duef, apart)) = o
      ((some, due_over(k, C, E, h, a, left, new, y, f1, d, v, e, nw, lf, le, due)), (due_over(k, C, E, h, 1n+a, left, new, y, f1, d, v, f, nw, lf, le, duef), apart))
    case W3{+e, +f, +i}:
      ((some, due), ((duef, apart), (duei, apart2))) = o
      ((some, due_over(k, C, E, h, a, left, new, y, f1, d, v, e, nw, lf, le, due)), ((due_over(k, C, E, h, 1n+a, left, new, y, f1, d, v, f, nw, lf, le, duef), apart), (due_over(k, C, E, h, 2n+a, left, new, y, f1, d, v, i, nw, lf, le, duei), apart2)))

def queue_on(l: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +a: Nat, +left: Nat, +new: Nat, +y: Nat, +d: Nat, +v: Nat, +row: Row, +on: On(k, C, left, new, y), +le: T.Le(Nat.add(v, y), d), o: Queue(l, 0n, k, C, E, h, left, a, d, row)) -> Queue(l, 0n, k, C, E, h, new, a, v, row):
  match l:
    case 0n:
      Unit{}
    case 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{7n}}, T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{8n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.K{0n}}}}}, T.Claim{T.V{8n}, T.Plus{T.V{3n}, T.V{6n}}}], [v, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(new, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), y, d, Nat.mul(left, k)], (le, (o, (on, Unit{}))), {==})

def queue_over(l: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +a: Nat, +left: Nat, +new: Nat, +y: Nat, +d: Nat, +v: Nat, +row: Row, +nw: {new == C : Nat}, +lf: T.Le(Nat.mul(left, k), y), +le: T.Le(Nat.add(v, y), d), o: Queue(l, 0n, k, C, E, h, left, 1n+a, d, row)) -> Queue(l, 0n, k, C, E, h, new, a, v, row):
  match l:
    case 0n:
      Unit{}
    case 1n+r:
      %Equal.sym(Nat, new, C, nw) : Queue(1n+r, 0n, k, C, E, h, _, a, v, row)
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{7n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.K{0n}}}}}, T.Claim{T.V{7n}, T.V{5n}}], [v, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), y, d, Nat.mul(left, k)], (le, (o, (lf, Unit{}))), {==})

# Nothing behind: nothing is due.
def due_none(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +m: Nat, +new: Nat, +f1: Nat) -> Due(m, k, C, E, h, new, f1, 0n, E):
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [], [Nat.mul(E, k), Nat.mul(C, k), Nat.mul(new, k), Nat.mul(m, Nat.mul(C, k)), Nat.mul(f1, k)], Unit{}, {==})

def queue_none(l: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +a: Nat, +new: Nat, +row: Row) -> Queue(l, 0n, k, C, E, h, new, a, 0n, row):
  match l:
    case 0n:
      Unit{}
    case 1n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.K{0n}}}}}, [], [Nat.mul(E, k), Nat.mul(C, k), Nat.mul(new, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k))], Unit{}, {==})

def rest_new(a: Nat, +C: Nat, +new: Nat, +o: {new == C : Nat}) -> Rest(a, C, new):
  match a:
    case 0n:
      o
    case 1n+b:
      Unit{}

def cap_low(a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +d: Nat, +o: T.Le(d, Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)))) -> Cap(a, 0n, k, C, E, h, d):
  match a:
    case 0n:
      o
    case 1n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}}], [d, Nat.mul(C, k), Nat.mul(E, k)], (o, Unit{}), {==})

def zeroed(+d: Nat, +y: Nat, +v: Nat, +o: {v == 0n : Nat}, +le: T.Le(d, Nat.add(v, y))) -> T.Le(d, Nat.add(0n, y)):
  %o : T.Le(d, Nat.add(_, y))
  le

# A tick of work that doesn't end the craft.
law stock_work:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f1: Nat
  for +new: Nat
  for +sz: Sizes(k, C, E, h)
  for +on: On(k, C, left, new, Nat.mul(1n, k))
  for s: Stock(k, C, E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n)
  Worked(k, C, E, h, g, l, 1n+b, new, d, row, f1, Nat.mul(1n, k))

def work_by(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +b: Nat, +left: Nat, +d: Nat, +row: Row, +f1: Nat, +new: Nat, +sz: Sizes(k, C, E, h), +on: On(k, C, left, new, Nat.mul(1n, k)), x: Lessened(d, Nat.mul(1n, k)),
  s: Stock(k, C, E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n)) -> Worked(k, C, E, h, g, l, 1n+b, new, d, row, f1, Nat.mul(1n, k)):
  (+v, (+less, or)) = x
  match or:
    case Inl{+le}:
      ((rest, line), (cap, (dues, queue))) = s
      (v, (row, (less, (Inl{{==}}, ((Unit{}, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{7n}}}, T.V{8n}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{9n}}}}, T.Claim{T.V{9n}, T.Plus{T.V{6n}, T.Times{1n, T.V{7n}}}}], [v, Nat.mul(C, k), Nat.mul(b, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), g, Nat.mul(new, k), k, d, Nat.mul(left, k)], (le, (line, (on, Unit{}))), {==})),
        (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.K{0n}}}}], [v, Nat.mul(C, k), Nat.mul(E, k), k, d], (le, (cap, Unit{})), {==}), (dues_on(row, k, C, E, h, 1n+b, left, new, Nat.mul(1n, k), f1, d, v, on, le, dues), queue_on(l, k, C, E, h, 1n+b, left, new, Nat.mul(1n, k), d, v, row, on, le, queue))))))))
    case Inr{+zero}:
      ((rest, line), (cap, (dues, queue))) = s
      (0n, (anew(row, E, h), (zeroed(d, Nat.mul(1n, k), v, zero, less), (Inr{{==}}, ((Unit{}, line_row(k, C, g, l, 1n+b, new, 0n, row, anew(row, E, h), count_anew(row, E, h), T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.V{5n}}}}, [], [Nat.mul(C, k), Nat.mul(b, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), g, Nat.mul(new, k)], Unit{}, {==}))),
        (T.lin(T.Claim{T.K{0n}, T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.K{0n}}}, [], [Nat.mul(C, k), Nat.mul(E, k)], Unit{}, {==}), (dues_anew(row, 1n+b, k, C, E, h, new, f1, 0n, sz, due_none(k, C, E, h, 1n+b, new, f1)), queue_none(l, k, C, E, h, 1n+b, new, anew(row, E, h)))))))))

def stock_work(k, C, E, h, g, l, b, left, d, row, f1, new, sz, on, s):
  work_by(k, C, E, h, g, l, b, left, d, row, f1, new, sz, on, lessen(d, Nat.mul(1n, k)), s)

# The turn that ends the craft.
law stock_over:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f1: Nat
  for +y: Nat
  for +sz: Sizes(k, C, E, h)
  for +lf: T.Le(Nat.mul(left, k), y)
  for +ky: T.Le(Nat.mul(1n, k), y)
  for s: Stock(k, C, E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n)
  Worked(k, C, E, h, g, l, b, C, d, row, f1, y)

def over_by(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +b: Nat, +left: Nat, +d: Nat, +row: Row, +f1: Nat, +y: Nat, +sz: Sizes(k, C, E, h), +lf: T.Le(Nat.mul(left, k), y), +ky: T.Le(Nat.mul(1n, k), y), x: Lessened(d, y),
  s: Stock(k, C, E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n)) -> Worked(k, C, E, h, g, l, b, C, d, row, f1, y):
  (+v, (+less, or)) = x
  match or:
    case Inl{+le}:
      ((rest, line), (cap, (dues, queue))) = s
      (v, (row, (less, (Inl{{==}}, ((rest_new(b, C, C, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{1n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{7n}}, T.Claim{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{8n}}}}, T.Claim{T.V{8n}, T.V{6n}}], [v, Nat.mul(C, k), Nat.mul(b, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), g, y, d, Nat.mul(left, k)], (le, (line, (lf, Unit{}))), {==})),
        (cap_low(b, k, C, E, h, v, T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.Times{1n, T.V{5n}}, T.V{3n}}], [v, Nat.mul(C, k), Nat.mul(E, k), y, d, k], (le, (cap, (ky, Unit{}))), {==})),
          (dues_over(row, k, C, E, h, b, left, C, y, f1, d, v, {==}, lf, le, dues), queue_over(l, k, C, E, h, b, left, C, y, d, v, row, {==}, lf, le, queue))))))))
    case Inr{+zero}:
      ((rest, line), (cap, (dues, queue))) = s
      (0n, (anew(row, E, h), (zeroed(d, y, v, zero, less), (Inr{{==}}, ((rest_new(b, C, C, {==}), line_row(k, C, g, l, b, C, 0n, row, anew(row, E, h), count_anew(row, E, h), T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.V{0n}}}}, [], [Nat.mul(C, k), Nat.mul(b, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), g], Unit{}, {==}))),
        (cap_low(b, k, C, E, h, 0n, T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}}, [], [Nat.mul(C, k), Nat.mul(E, k)], Unit{}, {==})), (dues_anew(row, b, k, C, E, h, C, f1, 0n, sz, due_none(k, C, E, h, b, C, f1)), queue_none(l, k, C, E, h, b, C, anew(row, E, h)))))))))

def stock_over(k, C, E, h, g, l, b, left, d, row, f1, y, sz, lf, ky, s):
  over_by(k, C, E, h, g, l, b, left, d, row, f1, y, sz, lf, ky, lessen(d, y), s)

# ---- The start of a tick ----

# What the supply owes after an item came (b = 1) or not (b = 0).
def Owing(+b: Nat, +k: Nat, +C: Nat, +x: Nat, +g: Nat, +new: Nat) -> Data:
  T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(b, Nat.mul(C, k))))

def due_day(+m: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +x: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +o: Due(m, k, C, E, h, left, 0n, d, e)) -> Due(m, k, C, E, h, left, 1n, Nat.add(d, x), e):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.K{0n}}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{7n}}}], [d, x, Nat.mul(e, k), Nat.mul(C, k), Nat.mul(E, k), Nat.mul(left, k), Nat.mul(m, Nat.mul(C, k)), k], (o, (hx, Unit{})), {==})

def dues_day(row: Row, +a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), o: Dues(row, a, k, C, E, h, left, 0n, d)) -> Dues(row, a, k, C, E, h, left, 1n, Nat.add(d, x)):
  match row:
    case W0{}:
      Unit{}
    case W1{+e}:
      (some, due) = o
      (some, due_day(a, k, C, E, h, left, d, x, e, hx, due))
    case W2{+e, +f}:
      ((some, due), (duef, apart)) = o
      ((some, due_day(a, k, C, E, h, left, d, x, e, hx, due)), (due_day(1n+a, k, C, E, h, left, d, x, f, hx, duef), apart))
    case W3{+e, +f, +i}:
      ((some, due), ((duef, apart), (duei, apart2))) = o
      ((some, due_day(a, k, C, E, h, left, d, x, e, hx, due)), ((due_day(1n+a, k, C, E, h, left, d, x, f, hx, duef), apart), (due_day(2n+a, k, C, E, h, left, d, x, i, hx, duei), apart2)))

def queue_old(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +x: Nat, +row: Row, +hx: T.Le(x, Nat.mul(1n, k)), +o: T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k))), 0n))))) -> T.Le(Nat.add(Nat.add(d, x), Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k))), Nat.add(k, 0n))))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.V{2n}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.Plus{T.V{7n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.V{2n}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.K{0n}}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{7n}}}], [d, x, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(left, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), k], (o, (hx, Unit{})), {==})

def queue_new(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +left: Nat, +a: Nat, +d: Nat, +x: Nat, +row: Row, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(1n, Nat.mul(C, k))), +line: T.Le(Nat.add(d, Nat.mul(C, k)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.add(Nat.mul(count(row), Nat.mul(C, k)), 0n)), Nat.add(g, Nat.mul(left, k))))) -> T.Le(Nat.add(Nat.add(d, x), Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k))), Nat.add(k, 0n))))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.V{2n}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.Plus{T.V{7n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.K{0n}}}, T.Plus{T.V{8n}, T.V{4n}}}}, T.Claim{T.V{8n}, T.Times{1n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{7n}}}], [d, x, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(left, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), k, g], (line, (hg, (hx, Unit{}))), {==})

def queue_day(b: Bool, l: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +left: Nat, +a: Nat, +d: Nat, +x: Nat, +row: Row, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(1n, Nat.mul(C, k))), line: Line(k, C, g, l, a, left, d, row), o: Queue(l, 0n, k, C, E, h, left, a, d, row)) ->
    Queue(Nat.add(M.ones(b), l), 1n, k, C, E, h, left, a, Nat.add(d, x), row):
  match b l:
    case True{} 0n:
      queue_new(k, C, E, h, g, left, a, d, x, row, hx, hg, line)
    case True{} 1n+r:
      queue_old(k, C, E, h, left, a, d, x, row, hx, o)
    case False{} 0n:
      Unit{}
    case False{} 1n+r:
      queue_old(k, C, E, h, left, a, d, x, row, hx, o)

# With an empty maker the work isn't too far behind for the day's first tick.
def due_first(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +x: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +rest: {left == C : Nat}, +some: T.Le(1n, e), +o: Due(0n, k, C, E, h, left, 0n, d, e)) -> T.Le(Nat.add(d, x), Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{5n}, T.Plus{T.K{0n}, T.K{0n}}}}}, T.Claim{T.V{5n}, T.V{2n}}, T.Claim{T.V{1n}, T.Times{1n, T.V{6n}}}, T.Claim{T.Times{1n, T.V{6n}}, T.V{4n}}], [d, x, Nat.mul(C, k), Nat.mul(E, k), Nat.mul(e, k), Nat.mul(left, k), k], (o, (left_most(k, C, left, rest), (hx, (k_e(k, e, some), Unit{})))), {==})

def cap_zero(row: Row, l: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +left: Nat, +d: Nat, +x: Nat, +sz: Sizes(k, C, E, h), +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(1n, Nat.mul(C, k))), +rest: {left == C : Nat}, line: Line(k, C, g, l, 0n, left, d, row),
  dues: Dues(row, 0n, k, C, E, h, left, 0n, d), queue: Queue(l, 0n, k, C, E, h, left, 0n, d, row)) -> T.Le(Nat.add(d, x), Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k))):
  match row l:
    case W0{} 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.K{0n}, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.V{2n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{6n}}}, T.Claim{T.Times{1n, T.V{6n}}, T.Times{1n, T.V{2n}}}], [d, x, Nat.mul(C, k), Nat.mul(E, k), g, Nat.mul(left, k), k], (line, (left_most(k, C, left, rest), (hg, (hx, (tick_c(k, C, E, h, sz), Unit{}))))), {==})
    case W0{} 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{0n}}}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{1n}, T.Times{1n, T.V{5n}}}, T.Claim{T.Times{1n, T.V{5n}}, T.V{3n}}], [d, x, Nat.mul(C, k), Nat.mul(E, k), Nat.mul(left, k), k], (queue, (left_most(k, C, left, rest), (hx, (k_e(k, E, some_e(k, C, E, h, sz)), Unit{})))), {==})
    case W1{+e} l:
      (some, due) = dues
      due_first(k, C, E, h, left, d, x, e, hx, rest, some, due)
    case W2{+e, +f} l:
      ((some, due), more) = dues
      due_first(k, C, E, h, left, d, x, e, hx, rest, some, due)
    case W3{+e, +f, +i} l:
      ((some, due), more) = dues
      due_first(k, C, E, h, left, d, x, e, hx, rest, some, due)

def cap_day(a: Nat, +row: Row, +l: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +g: Nat, +left: Nat, +d: Nat, +x: Nat, +sz: Sizes(k, C, E, h), +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(1n, Nat.mul(C, k))), rest: Rest(a, C, left), line: Line(k, C, g, l, a, left, d, row),
  cap: Cap(a, 0n, k, C, E, h, d), dues: Dues(row, a, k, C, E, h, left, 0n, d), queue: Queue(l, 0n, k, C, E, h, left, a, d, row)) -> Cap(a, 1n, k, C, E, h, Nat.add(d, x)):
  match a:
    case 0n:
      cap_zero(row, l, k, C, E, h, g, left, d, x, sz, hx, hg, rest, line, dues, queue)
    case 1n+b:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(C, k), Nat.mul(E, k), k], (cap, (hx, Unit{})), {==})

def line_day(b: Bool, +k: Nat, +C: Nat, +g: Nat, +new: Nat, +x: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: Row, +owe: Owing(M.ones(b), k, C, x, g, new), +o: Line(k, C, g, l, a, left, d, row)) ->
    Line(k, C, new, Nat.add(M.ones(b), l), a, left, Nat.add(d, x), row):
  match b:
    case True{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{8n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.K{0n}}}}], [d, x, Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), new, Nat.mul(left, k), g], (o, (owe, Unit{})), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{8n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{6n}, T.K{0n}}}], [d, x, Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), new, Nat.mul(left, k), g], (o, (owe, Unit{})), {==})

# A new tick asks for x, at most a tick of work, and an item comes or not.
law stock_day:
  for +b: Bool
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +new: Nat
  for +x: Nat
  for +sz: Sizes(k, C, E, h)
  for +hx: T.Le(x, Nat.mul(1n, k))
  for +hg: T.Le(g, Nat.mul(1n, Nat.mul(C, k)))
  for +owe: Owing(M.ones(b), k, C, x, g, new)
  for +s: Stock(k, C, E, h, g, l, a, left, d, row, 0n, 0n, 0n)
  Stock(k, C, E, h, new, Nat.add(M.ones(b), l), a, left, Nat.add(d, x), row, 1n, 1n, 1n)

def stock_day(b, k, C, E, h, g, l, a, left, d, row, new, x, sz, hx, hg, owe, s):
  ((rest_, line_), (cap_, (dues_, queue_))) = s
  +rest = {rest_ : Rest(a, C, left)}
  +line = {line_ : Line(k, C, g, l, a, left, d, row)}
  +cap = {cap_ : Cap(a, 0n, k, C, E, h, d)}
  +dues = {dues_ : Dues(row, a, k, C, E, h, left, 0n, d)}
  +queue = {queue_ : Queue(l, 0n, k, C, E, h, left, a, d, row)}
  ((rest, line_day(b, k, C, g, new, x, l, a, left, d, row, owe, line)), (cap_day(a, row, l, k, C, E, h, g, left, d, x, sz, hx, hg, rest, line, cap, dues, queue), (dues_day(row, a, k, C, E, h, left, d, x, hx, dues), queue_day(b, l, k, C, E, h, g, left, a, d, x, row, hx, hg, line, queue))))

# An item goes from the inlet onto the belt.
def push(row: Row, +E: Nat, +h: Nat) -> Row:
  match row:
    case W0{}:
      W1{E}
    case W1{+e}:
      W2{e, later(E, Nat.add(e, h))}
    case W2{+e, +f}:
      W3{e, f, later(E, Nat.add(f, h))}
    case W3{e, f, i}:
      W3{e, f, i}

def Room(row: Row) -> Data:
  match row:
    case W0{}:
      Unit
    case W1{e}:
      Unit
    case W2{e, f}:
      Unit
    case W3{e, f, i}:
      Empty

def due_push(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +n: Nat, +o: T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(n, Nat.mul(C, k))), Nat.add(k, 0n)))))) -> Due(Nat.add(n, a), k, C, E, h, left, 1n, d, E):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{5n}, T.K{0n}}}}}}, T.Claim{T.Plus{T.V{7n}, T.V{6n}}, T.V{4n}}], [d, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(left, k), Nat.mul(Nat.add(n, a), Nat.mul(C, k)), k, Nat.mul(a, Nat.mul(C, k)), Nat.mul(n, Nat.mul(C, k))], (o, (A.le_of_eq(Nat.add(Nat.mul(n, Nat.mul(C, k)), Nat.mul(a, Nat.mul(C, k))), Nat.mul(Nat.add(n, a), Nat.mul(C, k)), Equal.sym(Nat, Nat.mul(Nat.add(n, a), Nat.mul(C, k)), Nat.add(Nat.mul(n, Nat.mul(C, k)), Nat.mul(a, Nat.mul(C, k))), A.add_mul(n, a, Nat.mul(C, k)))), Unit{})), {==})

def dues_push(row: Row, +a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +d: Nat, +sz: Sizes(k, C, E, h), room: Room(row), +o: Queue(1n, 1n, k, C, E, h, left, a, d, row), dues: Dues(row, a, k, C, E, h, left, 1n, d)) -> Dues(push(row, E, h), a, k, C, E, h, left, 1n, d):
  match row:
    case W0{}:
      (some_e(k, C, E, h, sz), due_push(k, C, E, h, left, a, d, 0n, o))
    case W1{+e}:
      (some, due_) = dues
      +due = {due_ : Due(a, k, C, E, h, left, 1n, d, e)}
      ((some, due), (due_pick(Nat.is_le(E, Nat.add(e, h)), E, Nat.add(e, h), 1n+a, k, C, E, h, left, 1n, d, due_push(k, C, E, h, left, a, d, 1n, o), due_next(a, k, C, E, h, left, 1n, d, e, sz, due)), later_r(E, Nat.add(e, h))))
    case W2{+e, +f}:
      ((some, due), (duef_, apart)) = dues
      +duef = {duef_ : Due(1n+a, k, C, E, h, left, 1n, d, f)}
      ((some, due), ((duef, apart), (due_pick(Nat.is_le(E, Nat.add(f, h)), E, Nat.add(f, h), 2n+a, k, C, E, h, left, 1n, d, due_push(k, C, E, h, left, a, d, 2n, o), due_next(1n+a, k, C, E, h, left, 1n, d, f, sz, duef)), later_r(E, Nat.add(f, h)))))
    case W3{e, f, i}:
      Empty.absurd(Dues(W3{e, f, i}, a, k, C, E, h, left, 1n, d), room)

def count_push(row: Row, +E: Nat, +h: Nat, room: Room(row)) -> {count(push(row, E, h)) == 1n+count(row) : Nat}:
  match row:
    case W0{}:
      {==}
    case W1{e}:
      {==}
    case W2{e, f}:
      {==}
    case W3{e, f, i}:
      Empty.absurd({3n == 4n : Nat}, room)

def line_push(+k: Nat, +C: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: Row, +two: Row, +e: {count(two) == 1n+count(row) : Nat}, +o: Line(k, C, g, 1n+l, a, left, d, row)) -> Line(k, C, g, l, a, left, d, two):
  %Equal.sym(Nat, count(two), 1n+count(row), e) : T.Le(Nat.add(d, Nat.mul(C, k)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.add(Nat.mul(_, Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)))), Nat.add(g, Nat.mul(left, k))))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [d, Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(l, Nat.mul(C, k)), g, Nat.mul(left, k)], (o, Unit{}), {==})

def queue_push(l: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +row: Row, +two: Row, +e: {count(two) == 1n+count(row) : Nat}, +o: Queue(1n, 1n, k, C, E, h, left, a, d, row)) -> Queue(l, 1n, k, C, E, h, left, a, d, two):
  match l:
    case 0n:
      Unit{}
    case 1n+r:
      %Equal.sym(Nat, count(two), 1n+count(row), e) : T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(_, Nat.mul(C, k))), Nat.mul(1n, k)))))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Plus{T.V{6n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.K{0n}}}}}}], [d, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(left, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), k], (o, Unit{}), {==})

law stock_push:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f0: Nat
  for +sz: Sizes(k, C, E, h)
  for +room: Room(row)
  for s: Stock(k, C, E, h, g, 1n+l, a, left, d, row, f0, 1n, 1n)
  Stock(k, C, E, h, g, l, a, left, d, push(row, E, h), f0, 1n, 1n)

def stock_push(k, C, E, h, g, l, a, left, d, row, f0, sz, room, s):
  ((rest, line), (cap, (dues, queue_))) = s
  +queue = {queue_ : Queue(1n, 1n, k, C, E, h, left, a, d, row)}
  +e = {count_push(row, E, h, room) : {count(push(row, E, h)) == 1n+count(row) : Nat}}
  ((rest, line_push(k, C, g, l, a, left, d, row, push(row, E, h), e, line)), (cap, (dues_push(row, a, k, C, E, h, left, d, sz, room, queue, dues), queue_push(l, k, C, E, h, left, a, d, row, push(row, E, h), e, queue))))

# If an item still waits at the inlet, the last one on the belt is not far on it.
def last_of(row: Row) -> Nat:
  match row:
    case W0{}:
      0n
    case W1{e}:
      e
    case W2{e, f}:
      f
    case W3{e, f, i}:
      i

def Waits(l: Nat, +E: Nat, +h: Nat, +row: Row) -> Data:
  match l:
    case 0n:
      Unit
    case 1n+r:
      M.Both(Some_on(row), T.Le(1n+E, Nat.add(last_of(row), h)))

def far_k(+k: Nat, +E: Nat, +e: Nat, +h: Nat, +o: T.Le(1n+E, Nat.add(e, h))) -> T.Le(Nat.add(k, Nat.mul(E, k)), Nat.add(Nat.mul(e, k), Nat.mul(h, k))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}], [k, Nat.mul(E, k), Nat.mul(e, k), Nat.mul(h, k), Nat.mul(Nat.add(e, h), k)], (A.mul_le_mul_r(1n+E, Nat.add(e, h), k, o), (sum_up(k, e, h), Unit{})), {==})

def queue_last(+k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +n: Nat, +e: Nat, +sz: Sizes(k, C, E, h), +far: T.Le(1n+E, Nat.add(e, h)), +o: Due(Nat.add(n, a), k, C, E, h, left, 1n, d, e)) -> T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.add(Nat.mul(C, k), Nat.mul(n, Nat.mul(C, k)))), 0n)))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.V{2n}}}, T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.K{0n}}}}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{6n}, T.V{9n}}}, T.Claim{T.V{9n}, T.Times{1n, T.V{2n}}}, T.Claim{T.V{7n}, T.Plus{T.V{5n}, T.V{4n}}}], [d, Nat.mul(E, k), Nat.mul(C, k), Nat.mul(left, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(n, Nat.mul(C, k)), Nat.mul(e, k), Nat.mul(Nat.add(n, a), Nat.mul(C, k)), k, Nat.mul(h, k)], (o, (far_k(k, E, e, h, far), (gap_c(k, C, E, h, sz), (A.le_of_eq(Nat.mul(Nat.add(n, a), Nat.mul(C, k)), Nat.add(Nat.mul(n, Nat.mul(C, k)), Nat.mul(a, Nat.mul(C, k))), A.add_mul(n, a, Nat.mul(C, k))), Unit{})))), {==})

def queue_settle(l: Nat, row: Row, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +left: Nat, +a: Nat, +d: Nat, +sz: Sizes(k, C, E, h), w: Waits(l, E, h, row), dues: Dues(row, a, k, C, E, h, left, 1n, d)) -> Queue(l, 0n, k, C, E, h, left, a, d, row):
  match l row:
    case 0n row:
      Unit{}
    case 1n+r W0{}:
      (on, far) = w
      Empty.absurd(Queue(1n+r, 0n, k, C, E, h, left, a, d, W0{}), on)
    case 1n+r W1{+e}:
      (on, far) = w
      (some, due) = dues
      queue_last(k, C, E, h, left, a, d, 0n, e, sz, far, due)
    case 1n+r W2{+e, +f}:
      (on, far) = w
      (one, (due, apart)) = dues
      queue_last(k, C, E, h, left, a, d, 1n, f, sz, far, due)
    case 1n+r W3{+e, +f, +i}:
      (on, far) = w
      (one, (two, (due, apart))) = dues
      queue_last(k, C, E, h, left, a, d, 2n, i, sz, far, due)

law stock_settle:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f0: Nat
  for +sz: Sizes(k, C, E, h)
  for +w: Waits(l, E, h, row)
  for s: Stock(k, C, E, h, g, l, a, left, d, row, f0, 1n, 1n)
  Stock(k, C, E, h, g, l, a, left, d, row, f0, 1n, 0n)

def stock_settle(k, C, E, h, g, l, a, left, d, row, f0, sz, w, s):
  ((rest, line), (cap, (dues_, queue))) = s
  +dues = {dues_ : Dues(row, a, k, C, E, h, left, 1n, d)}
  ((rest, line), (cap, (dues, queue_settle(l, row, k, C, E, h, left, a, d, sz, w, dues))))

# The inlet is full: the supply owes nothing, and at most five items wait.
law stock_full:
  for +k: Nat
  for +C: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +r: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +row: Row
  for +f0: Nat
  for +f1: Nat
  for s: Stock(k, C, E, h, g, 5n+r, a, left, d, row, f0, f1, 0n)
  Stock(k, C, E, h, 0n, 5n, a, left, d, row, f0, f1, 0n)

def stock_full(k, C, E, h, g, r, a, left, d, row, f0, f1, s):
  ((rest, line), (cap, (dues, queue_))) = s
  +queue = {queue_ : T.Le(Nat.add(d, Nat.add(Nat.mul(E, k), Nat.mul(C, k))), Nat.add(Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k)), Nat.add(Nat.mul(left, k), Nat.add(Nat.add(Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k))), 0n))))}
  ((rest, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.K{0n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.V{1n}}}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{5n}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{0n}}}}}], [d, Nat.mul(C, k), Nat.mul(a, Nat.mul(C, k)), Nat.mul(count(row), Nat.mul(C, k)), Nat.mul(left, k), Nat.mul(E, k)], (queue, Unit{}), {==})), (cap, (dues, queue)))

# ---- What was done ----

# base: what was asked for up to now. n: crafts that were finished.
def Paid(+k: Nat, +C: Nat, +base: Nat, +left: Nat, +d: Nat, +n: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(left, k)), Nat.add(d, Nat.add(Nat.mul(C, k), Nat.mul(n, Nat.mul(C, k)))))

# n: ticks at work.
def Spent(+k: Nat, +base: Nat, +d: Nat, +n: Nat) -> Data:
  T.Le(base, Nat.add(d, Nat.mul(n, k)))

def paid_on(+k: Nat, +C: Nat, +base: Nat, +left: Nat, +new: Nat, +d: Nat, +v: Nat, +n: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), +o: T.Le(Nat.add(Nat.mul(1n, k), Nat.mul(new, k)), Nat.mul(left, k)), h: Paid(k, C, base, left, d, n)) -> Paid(k, C, base, new, v, n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.Times{1n, T.V{7n}}}}, T.Claim{T.Plus{T.Times{1n, T.V{7n}}, T.V{1n}}, T.V{5n}}], [base, Nat.mul(new, k), v, Nat.mul(C, k), Nat.mul(n, Nat.mul(C, k)), Nat.mul(left, k), d, k], (h, (le, (o, Unit{}))), {==})

def paid_over(+k: Nat, +C: Nat, +base: Nat, +left: Nat, +d: Nat, +v: Nat, +n: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(left, k))), h: Paid(k, C, base, left, d, n)) -> Paid(k, C, base, C, v, 1n+n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{3n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{3n}}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}], [base, Nat.mul(C, k), v, Nat.mul(n, Nat.mul(C, k)), Nat.mul(left, k), d], (h, (le, Unit{})), {==})

def spent_on(+k: Nat, +base: Nat, +d: Nat, +v: Nat, +n: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), h: Spent(k, base, d, n)) -> Spent(k, base, v, 1n+n):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.Times{1n, T.V{2n}}}}], [base, v, k, Nat.mul(n, k), d], (h, (le, Unit{})), {==})

def paid_day(+k: Nat, +C: Nat, +base: Nat, +left: Nat, +d: Nat, +x: Nat, +n: Nat, h: Paid(k, C, base, left, d, n)) -> Paid(k, C, Nat.add(base, x), left, Nat.add(d, x), n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}], [base, x, Nat.mul(left, k), d, Nat.mul(C, k), Nat.mul(n, Nat.mul(C, k))], (h, Unit{}), {==})

def spent_day(+k: Nat, +base: Nat, +d: Nat, +x: Nat, +n: Nat, h: Spent(k, base, d, n)) -> Spent(k, Nat.add(base, x), Nat.add(d, x), n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}], [base, x, d, Nat.mul(n, k)], (h, Unit{}), {==})

# Nothing done, nothing asked.
def stock_start(+k: Nat, +C: Nat, +E: Nat, +h: Nat) -> Stock(k, C, E, h, 0n, 0n, 0n, C, 0n, W0{}, 0n, 0n, 0n):
  (({==}, T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Plus{T.K{0n}, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.K{0n}, T.V{0n}}}}, [], [Nat.mul(C, k)], Unit{}, {==})), (T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}}, [], [Nat.mul(C, k), Nat.mul(E, k)], Unit{}, {==}), (Unit{}, Unit{})))

def cap_end(a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +d: Nat, +o: Cap(a, 0n, k, C, E, h, d)) -> T.Le(d, Nat.add(Nat.mul(2n, Nat.mul(C, k)), Nat.mul(E, k))):
  match a:
    case 0n:
      o
    case 1n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.V{2n}}, T.K{0n}}}], [d, Nat.mul(C, k), Nat.mul(E, k)], (o, Unit{}), {==})

# At the end all that was asked for is done, but for at most 3 C + E ticks of work.
def paid_end(+a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +base: Nat, +left: Nat, +d: Nat, +n: Nat, +cap: Cap(a, 0n, k, C, E, h, d), o: Paid(k, C, base, left, d, n)) -> T.Le(base, Nat.add(Nat.mul(n, Nat.mul(C, k)), Nat.add(Nat.mul(3n, Nat.mul(C, k)), Nat.mul(E, k)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{3n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.V{1n}}}}, T.Claim{T.V{5n}, T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}}], [base, Nat.mul(n, Nat.mul(C, k)), Nat.mul(C, k), Nat.mul(E, k), Nat.mul(left, k), d], (o, (cap_end(a, k, C, E, h, d, cap), Unit{})), {==})

def spent_end(+a: Nat, +k: Nat, +C: Nat, +E: Nat, +h: Nat, +base: Nat, +d: Nat, +n: Nat, +cap: Cap(a, 0n, k, C, E, h, d), o: Spent(k, base, d, n)) -> T.Le(base, Nat.add(Nat.mul(n, k), Nat.add(Nat.mul(3n, Nat.mul(C, k)), Nat.mul(E, k)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{3n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{4n}, T.Plus{T.Times{2n, T.V{2n}}, T.V{3n}}}], [base, Nat.mul(n, k), Nat.mul(C, k), Nat.mul(E, k), d], (o, (cap_end(a, k, C, E, h, d, cap), Unit{})), {==})
