import Base
import ./Arith.bend as A
import ./FluidSums.bend as F
import ./Machine.bend as M
import ./Timing.bend as T

# The balance of two makers behind an overflow gate and of the belt that feeds them, in
# units: k is a tick of one maker's work, q a craft's work (or an item).
# Written by explore/fluids/proof/pre.py from duosums.src.
#
# base: what was asked for. n: the crafts done. tot: those and the items in the makers.
# cnt: the items on the belt, l: those that wait. left, lefu: the ticks the two crafts
# still take. g: what the supply owes. Each item on the belt has a deadline e, in turns
# of the belt; E turns are enough for the whole belt, h for the gap between two items.

# ---- The sizes ----

def Sizes(+k: Nat, +q: Nat, +E: Nat, +h: Nat) -> Data:
  M.Both(M.Both(T.Le(Nat.mul(20n, k), q), T.Le(Nat.mul(h, Nat.mul(2n, k)), q)), M.Both(M.Both(T.Le(Nat.mul(E, Nat.mul(2n, k)), Nat.mul(2n, q)), T.Le(q, Nat.mul(E, Nat.mul(2n, k)))), T.Le(1n, h)))

def tick_q(+k: Nat, +q: Nat, +E: Nat, +h: Nat, s: Sizes(k, q, E, h)) -> T.Le(Nat.mul(20n, k), q):
  ((a, b), ((c, d), e)) = s
  a

def gap_q(+k: Nat, +q: Nat, +E: Nat, +h: Nat, s: Sizes(k, q, E, h)) -> T.Le(Nat.mul(h, Nat.mul(2n, k)), q):
  ((a, b), ((c, d), e)) = s
  b

def far_q(+k: Nat, +q: Nat, +E: Nat, +h: Nat, s: Sizes(k, q, E, h)) -> T.Le(Nat.mul(E, Nat.mul(2n, k)), Nat.mul(2n, q)):
  ((a, b), ((c, d), e)) = s
  c

def q_far(+k: Nat, +q: Nat, +E: Nat, +h: Nat, s: Sizes(k, q, E, h)) -> T.Le(q, Nat.mul(E, Nat.mul(2n, k))):
  ((a, b), ((c, d), e)) = s
  d

def some_h(+k: Nat, +q: Nat, +E: Nat, +h: Nat, s: Sizes(k, q, E, h)) -> T.Le(1n, h):
  ((a, b), ((c, d), e)) = s
  e

# ---- What is true all the time ----

# Never more than 24 crafts behind.
def Near(+k: Nat, +q: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat) -> Data:
  T.Le(Nat.add(base, Nat.add(Nat.mul(left, k), Nat.mul(lefu, k))), Nat.add(Nat.mul(n, q), Nat.mul(24n, q)))

# What was asked for is made, here, or owed.
def Here(+q: Nat, +base: Nat, +all: Nat, +g: Nat) -> Data:
  T.Le(base, Nat.add(Nat.mul(all, q), g))

def Short(+c: Nat, +left: Nat, +lefu: Nat) -> Data:
  M.Both(T.Le(left, c), T.Le(lefu, c))

# An item with tot before it gets in within e turns, and until then not too much is asked.
def Due(+k: Nat, +q: Nat, +base: Nat, +tot: Nat, +e: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(e, Nat.mul(2n, k))), Nat.add(Nat.mul(tot, q), Nat.mul(6n, q)))

def Dues(row: F.Row, +k: Nat, +q: Nat, +base: Nat, +tot: Nat) -> Data:
  match row:
    case F.W0{}:
      Unit
    case F.W1{e}:
      Due(k, q, base, tot, e)
    case F.W2{e, f}:
      M.Both(Due(k, q, base, tot, e), Due(k, q, base, 1n+tot, f))
    case F.W3{e, f, i}:
      M.Both(Due(k, q, base, tot, e), M.Both(Due(k, q, base, 1n+tot, f), Due(k, q, base, 2n+tot, i)))

# The deadlines are h apart at least, and none is over.
def Spaced(row: F.Row, +h: Nat) -> Data:
  match row:
    case F.W0{}:
      Unit
    case F.W1{e}:
      T.Le(1n, e)
    case F.W2{+e, +f}:
      M.Both(T.Le(1n, e), T.Le(Nat.add(e, h), f))
    case F.W3{+e, +f, +i}:
      M.Both(T.Le(1n, e), M.Both(T.Le(Nat.add(e, h), f), T.Le(Nat.add(f, h), i)))

# All that is on the way: the items of the belt after tot.
def on(row: F.Row, +tot: Nat) -> Nat:
  match row:
    case F.W0{}:
      tot
    case F.W1{e}:
      1n+tot
    case F.W2{e, f}:
      2n+tot
    case F.W3{e, f, i}:
      3n+tot

# There is time for one more to ride the whole belt; asked only while some wait.
def Enter(l: Nat, +k: Nat, +q: Nat, +base: Nat, +tot: Nat, +E: Nat) -> Data:
  match l:
    case 0n:
      Unit
    case 1n+r:
      Due(k, q, base, tot, E)

# ---- Deadlines ----

def due_pick(b: Bool, +x: Nat, +y: Nat, +k: Nat, +q: Nat, +base: Nat, +tot: Nat, ox: Due(k, q, base, tot, x), oy: Due(k, q, base, tot, y)) -> Due(k, q, base, tot, F.pick(b, x, y)):
  match b:
    case True{}:
      oy
    case False{}:
      ox

def due_later(+x: Nat, +y: Nat, +k: Nat, +q: Nat, +base: Nat, +tot: Nat, ox: Due(k, q, base, tot, x), oy: Due(k, q, base, tot, y)) -> Due(k, q, base, tot, F.later(x, y)):
  due_pick(Nat.is_le(x, y), x, y, k, q, base, tot, ox, oy)

def due_step(+k: Nat, +q: Nat, +base: Nat, +x: Nat, +tot: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +o: Due(k, q, base, tot, 1n+e)) -> Due(k, q, Nat.add(base, x), tot, e):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Times{6n, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{2n, T.V{5n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{6n, T.V{4n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{5n}}}], [base, x, Nat.mul(e, Nat.mul(2n, k)), Nat.mul(tot, q), q, k], (o, (hx, Unit{})), {==})

# A turn passed, and x was asked for in it.
def due_pred(e: Nat, +k: Nat, +q: Nat, +base: Nat, +x: Nat, +tot: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +some: T.Le(1n, e), +o: Due(k, q, base, tot, e)) -> Due(k, q, Nat.add(base, x), tot, A.pred(e)):
  match e:
    case 0n:
      Empty.absurd(Due(k, q, Nat.add(base, x), tot, 0n), M.clash(some))
    case 1n++f:
      due_step(k, q, base, x, tot, f, hx, o)

# The next item has h turns more: in that time less than an item is asked for.
def due_next(+k: Nat, +q: Nat, +base: Nat, +tot: Nat, +e: Nat, +h: Nat, +hh: T.Le(Nat.mul(h, Nat.mul(2n, k)), q), +o: Due(k, q, base, tot, e)) -> Due(k, q, base, 1n+tot, Nat.add(e, h)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Times{6n, T.V{2n}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{3n}, T.Times{6n, T.V{2n}}}}, T.Claim{T.V{5n}, T.V{2n}}], [base, Nat.mul(Nat.add(e, h), Nat.mul(2n, k)), q, Nat.mul(tot, q), Nat.mul(e, Nat.mul(2n, k)), Nat.mul(h, Nat.mul(2n, k))], (A.le_of_eq(Nat.mul(Nat.add(e, h), Nat.mul(2n, k)), Nat.add(Nat.mul(e, Nat.mul(2n, k)), Nat.mul(h, Nat.mul(2n, k))), A.add_mul(e, h, Nat.mul(2n, k))), (o, (hh, Unit{}))), {==})

def due_moved(+f: Nat, +e2: Nat, +k: Nat, +q: Nat, +base: Nat, +x: Nat, +tot: Nat, +h: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +hh: T.Le(Nat.mul(h, Nat.mul(2n, k)), q), +some: T.Le(1n, f), +o: Due(k, q, base, 1n+tot, f), +o2: Due(k, q, Nat.add(base, x), tot, e2)) -> Due(k, q, Nat.add(base, x), 1n+tot, F.moved(f, e2, h)):
  due_later(A.pred(f), Nat.add(e2, h), k, q, Nat.add(base, x), 1n+tot, due_pred(f, k, q, base, x, 1n+tot, hx, some, o), due_next(k, q, Nat.add(base, x), tot, e2, h, hh, o2))

# After a turn of the belt in which its first item stays, on its way still.
def dues_slide(row: F.Row, +k: Nat, +q: Nat, +base: Nat, +x: Nat, +tot: Nat, +E: Nat, +h: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +sz: Sizes(k, q, E, h), +sp: Spaced(row, h), +o: Dues(row, k, q, base, tot)) -> Dues(F.slide(row, h), k, q, Nat.add(base, x), tot):
  match row:
    case F.W0{}:
      Unit{}
    case F.W1{+e}:
      due_pred(e, k, q, base, x, tot, hx, sp, o)
    case F.W2{+e, +f}:
      (+some, +ap) = sp
      (+o1, +o2) = o
      +d1 = {due_pred(e, k, q, base, x, tot, hx, some, o1) : Due(k, q, Nat.add(base, x), tot, A.pred(e))}
      (d1, due_moved(f, A.pred(e), k, q, base, x, tot, h, hx, gap_q(k, q, E, h, sz), F.after_one(e, h, f, some, ap), o2, d1))
    case F.W3{+e, +f, +i}:
      (+some, more) = sp
      (+ap, +ap2) = more
      (+o1, rest) = o
      (+o2, +o3) = rest
      +hh = {gap_q(k, q, E, h, sz) : T.Le(Nat.mul(h, Nat.mul(2n, k)), q)}
      +sf = {F.after_one(e, h, f, some, ap) : T.Le(1n, f)}
      +d1 = {due_pred(e, k, q, base, x, tot, hx, some, o1) : Due(k, q, Nat.add(base, x), tot, A.pred(e))}
      +d2 = {due_moved(f, A.pred(e), k, q, base, x, tot, h, hx, hh, sf, o2, d1) : Due(k, q, Nat.add(base, x), 1n+tot, F.moved(f, A.pred(e), h))}
      (d1, (d2, due_moved(i, F.moved(f, A.pred(e), h), k, q, base, x, 1n+tot, h, hx, hh, F.after_one(f, h, i, sf, ap2), o3, d2)))

def spaced_slide(row: F.Row, +h: Nat, stay: T.Le(1n, A.pred(F.first_of(row)))) -> Spaced(F.slide(row, h), h):
  match row:
    case F.W0{}:
      Unit{}
    case F.W1{+e}:
      stay
    case F.W2{+e, +f}:
      (stay, F.later_r(A.pred(f), Nat.add(A.pred(e), h)))
    case F.W3{+e, +f, +i}:
      (stay, (F.later_r(A.pred(f), Nat.add(A.pred(e), h)), F.later_r(A.pred(i), Nat.add(F.moved(f, A.pred(e), h), h))))

# Both makers are full: all deadlines anew.
def dues_anew(row: F.Row, +k: Nat, +q: Nat, +base: Nat, +tot: Nat, +E: Nat, +h: Nat, +sz: Sizes(k, q, E, h), +o: Due(k, q, base, tot, E)) -> Dues(F.anew(row, E, h), k, q, base, tot):
  match row:
    case F.W0{}:
      Unit{}
    case F.W1{e}:
      o
    case F.W2{e, f}:
      (o, due_next(k, q, base, tot, E, h, gap_q(k, q, E, h, sz), o))
    case F.W3{e, f, i}:
      +d2 = {due_next(k, q, base, tot, E, h, gap_q(k, q, E, h, sz), o) : Due(k, q, base, 1n+tot, Nat.add(E, h))}
      (o, (d2, due_next(k, q, base, 1n+tot, Nat.add(E, h), h, gap_q(k, q, E, h, sz), d2)))

def spaced_anew(row: F.Row, +E: Nat, +h: Nat, +some: T.Le(1n, E)) -> Spaced(F.anew(row, E, h), h):
  match row:
    case F.W0{}:
      Unit{}
    case F.W1{e}:
      some
    case F.W2{e, f}:
      (some, A.le_refl(Nat.add(E, h)))
    case F.W3{e, f, i}:
      (some, (A.le_refl(Nat.add(E, h)), A.le_refl(Nat.add(Nat.add(E, h), h))))

# With both makers full the balance leaves that much time.
def due_full(+k: Nat, +q: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat, +E: Nat, +h: Nat, +sz: Sizes(k, q, E, h), +j: Near(k, q, base, n, left, lefu)) -> Due(k, q, base, Nat.add(20n, n), E):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{6n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{6n}, T.Times{24n, T.V{3n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{3n}}}, T.Claim{T.Plus{T.Times{20n, T.V{3n}}, T.V{6n}}, T.V{2n}}], [base, Nat.mul(E, Nat.mul(2n, k)), Nat.mul(Nat.add(20n, n), q), q, Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(n, q)], (j, (far_q(k, q, E, h, sz), (A.le_of_eq(Nat.add(Nat.mul(20n, q), Nat.mul(n, q)), Nat.mul(Nat.add(20n, n), q), Equal.sym(Nat, Nat.mul(Nat.add(20n, n), q), Nat.add(Nat.mul(20n, q), Nat.mul(n, q)), A.add_mul(20n, n, q))), Unit{}))), {==})

def dues_push(row: F.Row, +k: Nat, +q: Nat, +base: Nat, +tot: Nat, +E: Nat, +h: Nat, +sz: Sizes(k, q, E, h), room: F.Room(row), +o: Due(k, q, base, on(row, tot), E), ds: Dues(row, k, q, base, tot)) -> Dues(F.push(row, E, h), k, q, base, tot):
  match row:
    case F.W0{}:
      o
    case F.W1{+e}:
      +d = {ds : Due(k, q, base, tot, e)}
      (d, due_later(E, Nat.add(e, h), k, q, base, 1n+tot, o, due_next(k, q, base, tot, e, h, gap_q(k, q, E, h, sz), d)))
    case F.W2{+e, +f}:
      (d1, d2_) = ds
      +d2 = {d2_ : Due(k, q, base, 1n+tot, f)}
      (d1, (d2, due_later(E, Nat.add(f, h), k, q, base, 2n+tot, o, due_next(k, q, base, 1n+tot, f, h, gap_q(k, q, E, h, sz), d2))))
    case F.W3{e, f, i}:
      Empty.absurd(Dues(F.push(F.W3{e, f, i}, E, h), k, q, base, tot), room)

def spaced_push(row: F.Row, +E: Nat, +h: Nat, room: F.Room(row), +some: T.Le(1n, E), sp: Spaced(row, h)) -> Spaced(F.push(row, E, h), h):
  match row:
    case F.W0{}:
      some
    case F.W1{+e}:
      (sp, F.later_r(E, Nat.add(e, h)))
    case F.W2{+e, +f}:
      (s1, s2) = sp
      (s1, (s2, F.later_r(E, Nat.add(f, h))))
    case F.W3{e, f, i}:
      Empty.absurd(Spaced(F.push(F.W3{e, f, i}, E, h), h), room)

def on_push(row: F.Row, +tot: Nat, +E: Nat, +h: Nat, room: F.Room(row)) -> {on(F.push(row, E, h), tot) == 1n+on(row, tot) : Nat}:
  match row:
    case F.W0{}:
      {==}
    case F.W1{e}:
      {==}
    case F.W2{e, f}:
      {==}
    case F.W3{e, f, i}:
      Empty.absurd({3n+tot == 4n+tot : Nat}, room)

def on_kept(row: F.Row, +tot: Nat, +h: Nat) -> {on(F.slide(row, h), tot) == on(row, tot) : Nat}:
  match row:
    case F.W0{}:
      {==}
    case F.W1{e}:
      {==}
    case F.W2{e, f}:
      {==}
    case F.W3{e, f, i}:
      {==}

def on_anew(row: F.Row, +tot: Nat, +E: Nat, +h: Nat) -> {on(F.anew(row, E, h), tot) == on(row, tot) : Nat}:
  match row:
    case F.W0{}:
      {==}
    case F.W1{e}:
      {==}
    case F.W2{e, f}:
      {==}
    case F.W3{e, f, i}:
      {==}

# More is on site: more time.
def due_more(+k: Nat, +q: Nat, +base: Nat, +tot: Nat, +e: Nat, +o: Due(k, q, base, tot, e)) -> Due(k, q, base, 1n+tot, e):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Times{6n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.Times{6n, T.V{2n}}}}], [base, Nat.mul(e, Nat.mul(2n, k)), q, Nat.mul(tot, q)], (o, Unit{}), {==})

# ---- What has to wait ----

# The last item has just come on the belt: there will be time for the next.
def due_wait(+k: Nat, +q: Nat, +base: Nat, +x: Nat, +tot: Nat, +f: Nat, +E: Nat, +h: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +sz: Sizes(k, q, E, h), +far: T.Le(1n+E, Nat.add(f, h)), +o: Due(k, q, base, tot, f)) -> Due(k, q, Nat.add(base, x), 1n+tot, E):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{6n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{4n}, T.Times{6n, T.V{3n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{6n}}}, T.Claim{T.V{7n}, T.V{3n}}, T.Claim{T.Plus{T.Times{2n, T.V{6n}}, T.V{2n}}, T.V{8n}}, T.Claim{T.V{8n}, T.Plus{T.V{5n}, T.V{7n}}}], [base, x, Nat.mul(E, Nat.mul(2n, k)), q, Nat.mul(tot, q), Nat.mul(f, Nat.mul(2n, k)), k, Nat.mul(h, Nat.mul(2n, k)), Nat.mul(Nat.add(f, h), Nat.mul(2n, k))], (o, (hx, (gap_q(k, q, E, h, sz), (A.mul_le_mul_r(1n+E, Nat.add(f, h), Nat.mul(2n, k), far), (A.le_of_eq(Nat.mul(Nat.add(f, h), Nat.mul(2n, k)), Nat.add(Nat.mul(f, Nat.mul(2n, k)), Nat.mul(h, Nat.mul(2n, k))), A.add_mul(f, h, Nat.mul(2n, k))), Unit{}))))), {==})

def enter_wait(l: Nat, row: F.Row, +k: Nat, +q: Nat, +base: Nat, +x: Nat, +tot: Nat, +E: Nat, +h: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +sz: Sizes(k, q, E, h), w: F.Waits(l, E, h, row), ds: Dues(row, k, q, base, tot)) -> Enter(l, k, q, Nat.add(base, x), on(row, tot), E):
  match l row:
    case 0n row:
      Unit{}
    case 1n+r F.W0{}:
      (no, far) = w
      Empty.absurd(Due(k, q, Nat.add(base, x), tot, E), no)
    case 1n+r F.W1{+e}:
      (yes, far) = w
      due_wait(k, q, base, x, tot, e, E, h, hx, sz, far, ds)
    case 1n+r F.W2{+e, +f}:
      (yes, far) = w
      (d1, d2) = ds
      due_wait(k, q, base, x, 1n+tot, f, E, h, hx, sz, far, d2)
    case 1n+r F.W3{+e, +f, +i}:
      (yes, far) = w
      (d1, (d2, d3)) = ds
      due_wait(k, q, base, x, 2n+tot, i, E, h, hx, sz, far, d3)

# If nobody waits there is time too: what is owed is less than an item.
def enter_all(l: Nat, +k: Nat, +q: Nat, +base: Nat, +tot: Nat, +g: Nat, +E: Nat, +h: Nat, +sz: Sizes(k, q, E, h), +hg: T.Le(g, q), +here: Here(q, base, Nat.add(l, tot), g), en: Enter(l, k, q, base, tot, E)) -> Due(k, q, base, tot, E):
  match l:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{6n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}, T.Claim{T.V{1n}, T.Times{2n, T.V{3n}}}], [base, Nat.mul(E, Nat.mul(2n, k)), Nat.mul(tot, q), q, g], (here, (hg, (far_q(k, q, E, h, sz), Unit{}))), {==})
    case 1n+r:
      en

# Five wait: nothing needs to be owed.
def here_five(+k: Nat, +q: Nat, +base: Nat, +tot: Nat, +E: Nat, +h: Nat, +sz: Sizes(k, q, E, h), +o: Due(k, q, base, tot, E)) -> Here(q, base, 5n+tot, 0n):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.Times{6n, T.V{1n}}}}, T.Claim{T.V{1n}, T.V{3n}}], [base, q, Nat.mul(tot, q), Nat.mul(E, Nat.mul(2n, k))], (o, (q_far(k, q, E, h, sz), Unit{})), {==})

# ---- The feed ----

def here_fed(+q: Nat, +base: Nat, +all: Nat, +g: Nat, +o: Nat, +x: Nat, +new: Nat, +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(o, q))), +h: Here(q, base, all, g)) -> Here(q, Nat.add(base, x), Nat.add(o, all), new):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{6n}}}, T.Claim{T.Plus{T.V{6n}, T.V{4n}}, T.V{2n}}], [base, x, Nat.mul(Nat.add(o, all), q), new, Nat.mul(all, q), g, Nat.mul(o, q)], (h, (owe, (A.le_of_eq(Nat.add(Nat.mul(o, q), Nat.mul(all, q)), Nat.mul(Nat.add(o, all), q), Equal.sym(Nat, Nat.mul(Nat.add(o, all), q), Nat.add(Nat.mul(o, q), Nat.mul(all, q)), A.add_mul(o, all, q))), Unit{}))), {==})

# ---- The makers' turns ----

# It worked a tick, or had no item, or no power. s: the crafts done.
def Used(+w: Bool, +c: Nat, +a: Nat, +left: Nat, +left2: Nat, +s: Nat) -> Type:
  T.Le(1n+left2, Nat.add(left, Nat.mul(s, c))) | ({a == 0n : Nat} | {w == False{} : Bool})

def made(+s: Nat, +u: Nat, +n: Nat, +q: Nat) -> T.Le(Nat.add(Nat.mul(s, q), Nat.add(Nat.mul(u, q), Nat.mul(n, q))), Nat.mul(Nat.add(s, Nat.add(u, n)), q)):
  %A.add_mul(u, n, q) : T.Le(Nat.add(Nat.mul(s, q), _), Nat.mul(Nat.add(s, Nat.add(u, n)), q))
  %A.add_mul(s, Nat.add(u, n), q) : T.Le(_, Nat.mul(Nat.add(s, Nat.add(u, n)), q))
  A.le_refl(Nat.mul(Nat.add(s, Nat.add(u, n)), q))

def ticked(+k: Nat, +c: Nat, +q: Nat, +cq: {Nat.mul(c, k) == q : Nat}, +left: Nat, +left2: Nat, +s: Nat, +o: T.Le(1n+left2, Nat.add(left, Nat.mul(s, c)))) -> T.Le(Nat.add(k, Nat.mul(left2, k)), Nat.add(Nat.mul(left, k), Nat.mul(s, q))):
  %cq : T.Le(Nat.add(k, Nat.mul(left2, k)), Nat.add(Nat.mul(left, k), Nat.mul(s, _)))
  %A.mul_assoc(s, c, k) : T.Le(Nat.add(k, Nat.mul(left2, k)), Nat.add(Nat.mul(left, k), _))
  %A.add_mul(left, Nat.mul(s, c), k) : T.Le(Nat.add(k, Nat.mul(left2, k)), _)
  A.mul_le_mul_r(1n+left2, Nat.add(left, Nat.mul(s, c)), k, o)

# Both worked: no further behind.
law near_both:
  for +k: Nat
  for +c: Nat
  for +q: Nat
  for +base: Nat
  for +x: Nat
  for +n: Nat
  for +left: Nat
  for +lefu: Nat
  for +left2: Nat
  for +lefu2: Nat
  for +s: Nat
  for +u: Nat
  for +cq: {Nat.mul(c, k) == q : Nat}
  for +hx: T.Le(x, Nat.mul(2n, k))
  for +oa: T.Le(1n+left2, Nat.add(left, Nat.mul(s, c)))
  for +ob: T.Le(1n+lefu2, Nat.add(lefu, Nat.mul(u, c)))
  for +j: Near(k, q, base, n, left, lefu)
  Near(k, q, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2)

def near_both(k, c, q, base, x, n, left, lefu, left2, lefu2, s, u, cq, hx, oa, ob, j):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Times{24n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Plus{T.V{8n}, T.Times{24n, T.V{5n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{9n}}}, T.Claim{T.Plus{T.V{9n}, T.V{2n}}, T.Plus{T.V{6n}, T.V{10n}}}, T.Claim{T.Plus{T.V{9n}, T.V{3n}}, T.Plus{T.V{7n}, T.V{11n}}}, T.Claim{T.Plus{T.V{10n}, T.Plus{T.V{11n}, T.V{8n}}}, T.V{4n}}], [base, x, Nat.mul(left2, k), Nat.mul(lefu2, k), Nat.mul(Nat.add(s, Nat.add(u, n)), q), q, Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(n, q), k, Nat.mul(s, q), Nat.mul(u, q)], (j, (hx, (ticked(k, c, q, cq, left, left2, s, oa), (ticked(k, c, q, cq, lefu, lefu2, u, ob), (made(s, u, n, q), Unit{}))))), {==})

def short_q(+c: Nat, +k: Nat, +q: Nat, +left: Nat, +cq: {Nat.mul(c, k) == q : Nat}, +o: T.Le(left, c)) -> T.Le(Nat.mul(left, k), q):
  %cq : T.Le(Nat.mul(left, k), _)
  A.mul_le_mul_r(left, c, k, o)

# At most 20 items are here: not far behind either.
def near_few(+k: Nat, +c: Nat, +q: Nat, +base: Nat, +n: Nat, +few: Nat, +g: Nat, +left: Nat, +lefu: Nat, +cq: {Nat.mul(c, k) == q : Nat}, +hf: T.Le(few, 20n), +hg: T.Le(g, Nat.mul(2n, q)), +sh: Short(c, left, lefu), +h: Here(q, base, Nat.add(few, n), g)) -> Near(k, q, base, n, left, lefu):
  (s1, s2) = sh
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{24n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Times{2n, T.V{4n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.V{5n}, T.Plus{T.V{7n}, T.V{3n}}}, T.Claim{T.V{7n}, T.Times{20n, T.V{4n}}}], [base, Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(n, q), q, Nat.mul(Nat.add(few, n), q), g, Nat.mul(few, q)], (h, (hg, (short_q(c, k, q, left, cq, s1), (short_q(c, k, q, lefu, cq, s2), (A.le_of_eq(Nat.mul(Nat.add(few, n), q), Nat.add(Nat.mul(few, q), Nat.mul(n, q)), A.add_mul(few, n, q)), (A.mul_le_mul_r(few, 20n, q, hf), Unit{})))))), {==})

# The first tick, without power: only this tick was asked for.
def near_first(+k: Nat, +c: Nat, +q: Nat, +x: Nat, +n: Nat, +left: Nat, +lefu: Nat, +cq: {Nat.mul(c, k) == q : Nat}, +hx: T.Le(x, Nat.mul(2n, k)), +hk: T.Le(Nat.mul(20n, k), q), +sh: Short(c, left, lefu)) -> Near(k, q, x, n, left, lefu):
  (s1, s2) = sh
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{24n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}, T.Claim{T.Times{20n, T.V{5n}}, T.V{4n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{2n}, T.V{4n}}], [x, Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(n, q), q, k], (hx, (hk, (short_q(c, k, q, left, cq, s1), (short_q(c, k, q, lefu, cq, s2), Unit{})))), {==})

def near_start(+k: Nat, +c: Nat, +q: Nat, +cq: {Nat.mul(c, k) == q : Nat}) -> Near(k, q, 0n, 0n, c, c):
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{0n}}}, T.Plus{T.K{0n}, T.Times{24n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(c, k), q], (A.le_of_eq(Nat.mul(c, k), q, cq), (A.le_of_eq(Nat.mul(c, k), q, cq), Unit{})), {==})

# At the end.
def near_end(+k: Nat, +q: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat, +j: Near(k, q, base, n, left, lefu)) -> T.Le(base, Nat.add(Nat.mul(n, q), Nat.add(Nat.mul(4n, q), Nat.mul(20n, q)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{20n, T.V{2n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{1n}, T.Times{24n, T.V{2n}}}}], [base, Nat.mul(n, q), q, Nat.mul(left, k), Nat.mul(lefu, k)], (j, Unit{}), {==})
