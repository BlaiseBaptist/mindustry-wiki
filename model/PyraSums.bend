import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The numbers behind one item of a print: what the makers have fallen behind (lag)
# is at most what the item in the print, the craft and the inlet's credit are worth.
# Written by explore/pyratite/fill.py from explore/pyratite/src_bend.
#
# N: the work asked in a tick. D: a step of work. q: what one item is worth. C: a
# constant. E: the credit of the inlet, at most 5 q. R: the steps left of the craft.
# a: stock. n: items on the belt. w: visits until the belt takes another. u: visits
# the belt still gets in this tick.

def worth(+q: Nat, +C: Nat, +R: Nat, +a: Nat, +n: Nat) -> Nat:
  Nat.add(Nat.mul(a, q), Nat.add(Nat.mul(n, q), Nat.add(R, C)))

def Item(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat) -> Data:
  M.Both(T.Le(lag, Nat.add(worth(q, C, R, a, n), E)),
    M.Both(T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(worth(q, C, R, a, n), Nat.add(Nat.mul(5n, q), Nat.mul(u, N)))),
      T.Le(Nat.mul(w, N), Nat.mul(5n, q))))

# ---- Subtraction ----

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def not_le(d: Nat, t: Nat, h: M.No(Nat.is_le(d, t))) -> T.Le(t, d):
  match d t:
    case +d 0n:
      A.zero_le(d)
    case 0n 1n++t:
      Empty.absurd(T.Le(1n+t, 0n), A.true_false(h))
    case 1n+d 1n+t:
      not_le(d, t, h)

def sub_yes(+t: Nat, +d: Nat, +h: T.Le(d, t)) -> {t == Nat.add(d, Nat.sub(t, d)) : Nat}:
  Equal.sym(Nat, Nat.add(d, Nat.sub(t, d)), t, A.add_sub_of_le(d, t, h))

def sub_no(t: Nat, d: Nat, h: M.No(Nat.is_le(d, t))) -> {Nat.sub(t, d) == 0n : Nat}:
  match t d:
    case +t 0n:
      Empty.absurd({Nat.sub(t, 0n) == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, Nat.is_le(0n, t), False{}, Equal.sym(Bool, Nat.is_le(0n, t), True{}, A.zero_le(t)), h)))
    case 0n 1n+d:
      {==}
    case 1n+t 1n+d:
      sub_no(t, d, h)

def down.at(c: Bool, +t: Nat, +d: Nat, +x: Nat, +e: {Nat.is_le(d, t) == c : Bool}, +h: T.Le(t, Nat.add(d, x))) -> T.Le(Nat.sub(t, d), x):
  match c:
    case True{}:
      +f = {A.le_of_eq(Nat.add(d, Nat.sub(t, d)), t, A.add_sub_of_le(d, t, e)) : T.Le(Nat.add(d, Nat.sub(t, d)), t)}
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{1n}}}], [Nat.sub(t, d), x, d, t], (f, (h, Unit{})), {==})
    case False{}:
      %Equal.sym(Nat, Nat.sub(t, d), 0n, sub_no(t, d, e)) : T.Le(_, x)
      A.zero_le(x)

# lag - d is at most x if lag is at most d + x.
def down(+t: Nat, +d: Nat, +x: Nat, +h: T.Le(t, Nat.add(d, x))) -> T.Le(Nat.sub(t, d), x):
  down.at(Nat.is_le(d, t), t, d, x, {==}, h)

def down2.at(c: Bool, +t: Nat, +d: Nat, +y: Nat, +x: Nat, +e: {Nat.is_le(d, t) == c : Bool}, +h: T.Le(Nat.add(t, y), Nat.add(d, x)), +g: T.Le(y, x)) -> T.Le(Nat.add(Nat.sub(t, d), y), x):
  match c:
    case True{}:
      +f = {A.le_of_eq(Nat.add(d, Nat.sub(t, d)), t, A.add_sub_of_le(d, t, e)) : T.Le(Nat.add(d, Nat.sub(t, d)), t)}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{2n}}}], [Nat.sub(t, d), y, x, d, t], (f, (h, Unit{})), {==})
    case False{}:
      %Equal.sym(Nat, Nat.sub(t, d), 0n, sub_no(t, d, e)) : T.Le(Nat.add(_, y), x)
      g

def down2(+t: Nat, +d: Nat, +y: Nat, +x: Nat, +h: T.Le(Nat.add(t, y), Nat.add(d, x)), +g: T.Le(y, x)) -> T.Le(Nat.add(Nat.sub(t, d), y), x):
  down2.at(Nat.is_le(d, t), t, d, y, x, {==}, h, g)

def up.at(c: Bool, +t: Nat, +d: Nat, +e: {Nat.is_le(d, t) == c : Bool}) -> T.Le(t, Nat.add(Nat.sub(t, d), d)):
  match c:
    case True{}:
      +f = {A.le_of_eq(t, Nat.add(d, Nat.sub(t, d)), sub_yes(t, d, e)) : T.Le(t, Nat.add(d, Nat.sub(t, d)))}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [t, Nat.sub(t, d), d], (f, Unit{}), {==})
    case False{}:
      %Equal.sym(Nat, Nat.sub(t, d), 0n, sub_no(t, d, e)) : T.Le(t, Nat.add(_, d))
      not_le(d, t, e)

def up(+t: Nat, +d: Nat) -> T.Le(t, Nat.add(Nat.sub(t, d), d)):
  up.at(Nat.is_le(d, t), t, d, {==})

# ---- What can happen to an item ----

def item_on.at(w: Nat, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +u: Nat, +i1: T.Le(lag, Nat.add(worth(q, C, R, a, n), E)),
  +i2: T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(worth(q, C, R, a, n), Nat.add(Nat.mul(5n, q), Nat.mul(1n+u, N)))), +i3: T.Le(Nat.mul(w, N), Nat.mul(5n, q)), +e: T.Le(E, Nat.mul(5n, q))) ->
    Item(N, q, C, E, R, a, n, lag, Nat.sub(w, 1n), u):
  match w:
    case 0n:
      (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.Times{5n, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{5n, T.V{5n}}}], [lag, Nat.mul(a, q), Nat.mul(n, q), R, C, q, Nat.mul(u, N), E], (i1, (e, Unit{})), {==}), i3))
    case 1n++v:
      %Equal.sym(Nat, Nat.sub(v, 0n), v, sub_none(v)) : Item(N, q, C, E, R, a, n, lag, _, u)
      (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Times{5n, T.V{6n}}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{8n}, T.V{1n}}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Times{5n, T.V{6n}}, T.Plus{T.V{8n}, T.V{7n}}}}}], [lag, Nat.mul(v, N), Nat.mul(a, q), Nat.mul(n, q), R, C, q, Nat.mul(u, N), N], (i2, Unit{}), {==}),
        T.lin(T.Claim{T.V{0n}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.Times{5n, T.V{1n}}}], [Nat.mul(v, N), q, N], (i3, Unit{}), {==})))

# The belt is visited and nothing leaves.
def item_on(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Item(N, q, C, E, R, a, n, lag, w, 1n+u), +e: T.Le(E, Nat.mul(5n, q))) -> Item(N, q, C, E, R, a, n, lag, Nat.sub(w, 1n), u):
  (+i1, r) = i
  (+i2, +i3) = r
  item_on.at(w, N, q, C, E, R, a, n, lag, u, i1, i2, i3, e)

def moved(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Item(N, q, C, E, R, a, 1n+n, lag, w, u)) -> Item(N, q, C, E, R, 1n+a, n, lag, w, u):
  (+i1, r) = i
  (+i2, +i3) = r
  (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}], [lag, q, Nat.mul(a, q), Nat.mul(n, q), R, C, E], (i1, Unit{}), {==}),
   (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{2n}}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{2n}}, T.V{7n}}}}], [lag, Nat.mul(w, N), q, Nat.mul(a, q), Nat.mul(n, q), R, C, Nat.mul(u, N)], (i2, Unit{}), {==}), i3))

# An item goes from the belt into a maker.
def item_pass(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u), +e: T.Le(E, Nat.mul(5n, q))) ->
    Item(N, q, C, E, R, 1n+a, n, lag, Nat.sub(w, 1n), u):
  moved(N, q, C, E, R, a, n, lag, Nat.sub(w, 1n), u, item_on(N, q, C, E, R, a, 1n+n, lag, w, u, i, e))

# The front item is refused: the maker holds ten.
def item_held(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u),
  +top: Nat, +v: Nat, +most: Nat, +full: T.Le(10n, a), +t: T.Le(lag, Nat.add(top, N)), +vm: T.Le(v, most), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)),
  +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), C))) -> Item(N, q, C, E, R, a, 1n+n, lag, v, u):
  (+i1, r) = i
  +mv = {A.mul_le_mul_r(v, most, N, vm) : T.Le(Nat.mul(v, N), Nat.mul(most, N))}
  +ma = {A.mul_le_mul_r(10n, a, q, full) : T.Le(Nat.mul(10n, q), Nat.mul(a, q))}
  (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{3n}}, T.V{7n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{10n, T.V{3n}}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{8n}}, T.V{9n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}, T.Plus{T.Times{16n, T.V{3n}}, T.V{6n}}}], [lag, Nat.mul(v, N), Nat.mul(a, q), q, Nat.mul(n, q), R, C, Nat.mul(u, N), top, N, Nat.mul(most, N)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{10n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.V{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.V{1n}, T.V{6n}}, T.Claim{T.Times{10n, T.V{2n}}, T.V{3n}}], [lag, Nat.mul(v, N), q, Nat.mul(a, q), top, N, Nat.mul(most, N)], (t, (mv, (ma, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(lag, Nat.mul(v, N)), Nat.mul(10n, q)), Nat.add(Nat.add(Nat.add(Nat.mul(a, q), top), N), Nat.mul(most, N)))}, (h4, Unit{})), {==}),
    A.le_trans(Nat.mul(v, N), Nat.mul(most, N), Nat.mul(5n, q), mv, h5)))

# A step of work. R: the steps left after it.
def item_work(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat,
  +i: Item(N, q, C, E, old, old_a, n, lag, w, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> Item(N, q, C, E, R, a, n, Nat.sub(lag, D), w, u):
  (+i1, r) = i
  (+i2, +i3) = r
  (down(lag, D, Nat.add(worth(q, C, R, a, n), E), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.V{5n}}}}, T.V{6n}}}, T.Claim{T.Plus{T.V{7n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}], [lag, D, Nat.mul(a, q), Nat.mul(n, q), R, C, E, Nat.mul(old_a, q), old], (i1, (g, Unit{})), {==})),
   (down2(lag, D, Nat.mul(w, N), Nat.add(worth(q, C, R, a, n), Nat.add(Nat.mul(5n, q), Nat.mul(u, N))),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.V{8n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{9n}, T.Plus{T.V{4n}, T.Plus{T.V{10n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.V{8n}}}}, T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}], [lag, Nat.mul(w, N), D, Nat.mul(a, q), Nat.mul(n, q), R, C, q, Nat.mul(u, N), Nat.mul(old_a, q), old], (i2, (g, Unit{})), {==}),
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.Times{5n, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Times{5n, T.V{5n}}}], [Nat.mul(w, N), Nat.mul(a, q), Nat.mul(n, q), R, C, q, Nat.mul(u, N)], (i3, Unit{}), {==})),
    i3))

# The maker lacks the item: it isn't far behind.
def item_idle(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Item(N, q, C, E, R, a, n, lag, w, u), +e: T.Le(E, Nat.mul(5n, q)),
  +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hn: T.Le(n, 3n), +hr: T.Le(R, most), +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(a, few, q, ha) : T.Le(Nat.mul(a, q), Nat.mul(few, q))}
  +mn = {A.mul_le_mul_r(n, 3n, q, hn) : T.Le(Nat.mul(n, q), Nat.mul(3n, q))}
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.Times{8n, T.V{3n}}}, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.Times{8n, T.V{3n}}, T.Plus{T.V{5n}, T.V{2n}}}}, T.V{1n}}], [lag, top, C, q, Nat.mul(few, q), most], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{8n, T.V{2n}}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.V{3n}}}, T.Claim{T.V{5n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{6n}, T.V{4n}}], [lag, C, q, Nat.mul(few, q), most, Nat.mul(n, q), R], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Times{5n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{5n, T.V{4n}}}, T.Claim{T.V{6n}, T.V{5n}}], [lag, Nat.mul(n, q), R, C, q, Nat.mul(few, q), Nat.mul(a, q), E], (i1, (e, (ma, Unit{}))), {==}) : T.Le(lag, Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(n, q), R), C), Nat.mul(5n, q)), Nat.mul(few, q)))}, (mn, (hr, Unit{}))), {==}) : T.Le(lag, Nat.add(Nat.add(Nat.add(C, Nat.mul(8n, q)), Nat.mul(few, q)), most))}, (h, Unit{})), {==})
