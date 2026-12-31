import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressRound.bend as Rd
import ./Timing.bend as T

# The clock of a graphite press: what one working tick does to its progress, for
# both timings. A craft never takes more than 90 ticks, and one that has just
# begun is not over for 40 ticks.
#
# mark(t, c): the least progress when at most c ticks are left.
# brim(t, j): the most progress when at least j ticks more don't end the craft.
# Both are tables, checked step by step with PressRound.
#
# The general lemmas (on, off) hold for any maker; only the tables are the press's.
# Written by explore/graphite/proof/clock.py.

def gain(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      11930465
    case M.Nominal{}:
      1

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      1073741824
    case M.Nominal{}:
      90

def marks(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [1073743232, 1061812736, 1049882240, 1037951744, 1026021248, 1014090752, 1002160256, 990229760, 978299264, 966368768, 954438272, 942507776,
    930577280, 918646784, 906716288, 894785792, 882855296, 870924800, 858994304, 847063808, 835133312, 823202816, 811272320, 799341824,
    787411328, 775480832, 763550336, 751619840, 739689344, 727758848, 715828352, 703897856, 691967360, 680036864, 668106368, 656175872,
    644245376, 632314880, 620384384, 608453888, 596523392, 584592896, 572662400, 560731904, 548801408, 536870912, 524940448, 513009984,
    501079520, 489149056, 477218592, 465288128, 453357664, 441427200, 429496736, 417566272, 405635808, 393705344, 381774880, 369844416,
    357913952, 345983488, 334053024, 322122560, 310192096, 298261632, 286331168, 274400704, 262470224, 250539760, 238609296, 226678832,
    214748368, 202817904, 190887440, 178956976, 167026512, 155096048, 143165584, 131235112, 119304648, 107374184, 95443720, 83513256,
    71582792, 59652324, 47721860, 35791396, 23860930, 11930465, 0]
    case M.Nominal{}:
      [90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79,
    78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67,
    66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55,
    54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43,
    42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31,
    30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19,
    18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7,
    6, 5, 4, 3, 2, 1, 0]

def brims(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [489149088, 477218624, 465288160, 453357696, 441427232, 429496768, 417566304, 405635840, 393705376, 381774912, 369844448, 357913984,
    345983520, 334053056, 322122592, 310192128, 298261664, 286331200, 274400736, 262470256, 250539792, 238609328, 226678864, 214748400,
    202817936, 190887472, 178957008, 167026544, 155096080, 143165616, 131235144, 119304680, 107374216, 95443752, 83513288, 71582824,
    59652356, 47721892, 35791428, 23860962, 11930496]
    case M.Nominal{}:
      [41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30,
    29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18,
    17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6,
    5, 4, 3, 2, 1]

def at(xs: +List<U32>, i: Nat) -> U32:
  match xs i:
    case Nil{} _:
      0
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+k:
      at(r, k)

def mark(+t: M.Timing, +c: Nat) -> U32:
  at(marks(t), c)

def brim(+t: M.Timing, +j: Nat) -> U32:
  at(brims(t), j)

def stepped(+t: M.Timing, +p: U32) -> U32:
  M.rounded((p + gain(t) : U32))

# ---- For any table ----

def head(xs: +List<U32>) -> U32:
  match xs:
    case Nil{}:
      0
    case Con{x, r}:
      x

# Each entry, one step later, is at least the one before it in the list.
def climbs(xs: +List<U32>, +g: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, +r}:
      Rd.reaches((head(r) + g : U32), x) && climbs(r, g)

# Each entry, one step later, is at most the one before it, and all stay below w.
def stays(xs: +List<U32>, +g: U32, +w: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, +r}:
      (Rd.keeps((head(r) + g : U32), x) && (U32.is_lt(x, w) && Bool.not(T.tall32(head(r))))) && stays(r, g, w)

def head_at(xs: +List<U32>) -> {head(xs) == at(xs, 0n) : U32}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      {==}

def nought() -> T.Le(T.val(0), 0n):
  {==}

def least_of(+z: U32, +x: U32, +e: T.Le(T.val(z), 0n)) -> T.Below(z, x):
  T.val_le(z, x, A.le_trans(T.val(z), 0n, T.val(x), e, A.zero_le(T.val(x))))

def zero_least(+x: U32) -> T.Below(0, x):
  least_of(0, x, nought())

def on(xs: +List<U32>, c: Nat, +g: U32, +p: U32, +ok: M.Yes(climbs(xs, g)), +tp: M.No(T.tall32(p)), +tg: M.No(T.tall32(g)),
  +top: T.Under((p + g : U32), 2147483648), +h: T.Below(at(xs, 1n+c), p)) -> T.Below(at(xs, c), M.rounded((p + g : U32))):
  match xs c:
    case Nil{} +c:
      zero_least(M.rounded((p + g : U32)))
    case Con{+x, +r} 0n:
      +k = {(%Equal.sym(U32, head(r), at(r, 0n), head_at(r)) : T.Below(_, p)
        h) : T.Below(head(r), p)}
      Rd.rounded_over((p + g : U32), (head(r) + g : U32), x, T.shift_le(head(r), p, g, tp, tg, k), top,
        M.left(Rd.reaches((head(r) + g : U32), x), climbs(r, g), ok))
    case Con{+x, +r} 1n++k:
      on(r, k, g, p, M.right(Rd.reaches((head(r) + g : U32), x), climbs(r, g), ok), tp, tg, top, h)

def size(xs: +List<U32>) -> Nat:
  T.size_of(xs)

def off(xs: +List<U32>, j: Nat, +g: U32, +w: U32, +p: U32, +ok: M.Yes(stays(xs, g, w)), +tg: M.No(T.tall32(g)),
  +top: T.Under((p + g : U32), 2147483648), +fit: T.Le(1n+j, size(xs)), +h: T.Below(p, at(xs, 1n+j))) ->
    M.Both(T.Below(M.rounded((p + g : U32)), at(xs, j)), T.Under(M.rounded((p + g : U32)), w)):
  match xs j:
    case Nil{} +j:
      Empty.absurd(M.Both(T.Below(M.rounded((p + g : U32)), 0), T.Under(M.rounded((p + g : U32)), w)), M.clash(fit))
    case Con{+x, +r} 0n:
      +a = {Rd.keeps((head(r) + g : U32), x) : Bool}
      +b = {U32.is_lt(x, w) : Bool}
      +d = {Bool.not(T.tall32(head(r))) : Bool}
      +here = {M.left(a && (b && d), stays(r, g, w), ok) : M.Yes(a && (b && d))}
      +rest = {M.right(a, b && d, here) : M.Yes(b && d)}
      +k = {(%Equal.sym(U32, head(r), at(r, 0n), head_at(r)) : T.Below(p, _)
        h) : T.Below(p, head(r))}
      +le = {Rd.rounded_upto((p + g : U32), (head(r) + g : U32), x, T.shift_le(p, head(r), g, T.not_no(T.tall32(head(r)), M.right(b, d, rest)), tg, k), top,
        M.left(a, b && d, here)) : T.Below(M.rounded((p + g : U32)), x)}
      (le, T.lt_of(M.rounded((p + g : U32)), x, w, le, M.left(b, d, rest)))
    case Con{+x, +r} 1n++k:
      off(r, k, g, w, p, M.right(Rd.keeps((head(r) + g : U32), x) && (U32.is_lt(x, w) && Bool.not(T.tall32(head(r)))), stays(r, g, w), ok), tg, top, fit, h)

# ---- The press ----

def climbs_ok(t: M.Timing) -> M.Yes(climbs(marks(t), gain(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def stays_ok(t: M.Timing) -> M.Yes(stays(brims(t), gain(t), full(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def gain_short(t: M.Timing) -> M.No(T.tall32(gain(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def last_short(t: M.Timing) -> M.No(T.tall32((full(t) - 1 : U32))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def last_top(t: M.Timing) -> T.Under(((full(t) - 1 : U32) + gain(t) : U32), 2147483648):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def last_in(+t: M.Timing, +p: U32, +low: T.Under(p, full(t))) -> T.Below(p, (full(t) - 1 : U32)):
  T.lt_down(p, full(t), low)

def last_sum(+t: M.Timing, +p: U32, +low: T.Under(p, full(t))) -> T.Below((p + gain(t) : U32), ((full(t) - 1 : U32) + gain(t) : U32)):
  T.shift_le(p, (full(t) - 1 : U32), gain(t), last_short(t), gain_short(t), last_in(t, p, low))

def sum_in(+t: M.Timing, +p: U32, +low: T.Under(p, full(t))) -> T.Under((p + gain(t) : U32), 2147483648):
  T.lt_of((p + gain(t) : U32), ((full(t) - 1 : U32) + gain(t) : U32), 2147483648, last_sum(t, p, low), last_top(t))

# A working tick takes one off the most that is left.
law nearer:
  for +t: M.Timing
  for +c: Nat
  for +p: U32
  for +low: T.Under(p, full(t))
  for +h: T.Below(mark(t, 1n+c), p)
  T.Below(mark(t, c), stepped(t, p))

def nearer(t, c, p, low, h):
  on(marks(t), c, gain(t), p, climbs_ok(t), T.small(p, (full(t) - 1 : U32), last_in(t, p, low), last_short(t)), gain_short(t), sum_in(t, p, low), h)

def marks_end(t: M.Timing) -> T.Below(full(t), mark(t, 0n)):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def not_under(+x: U32, +w: U32, +le: T.Below(w, x), b: Bool, +e: {U32.is_lt(x, w) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(w), T.val(x), T.lt_val(x, w, e), T.le_val(w, x, le)))

# So a craft with one tick left ends in it.
def due(+t: M.Timing, +p: U32, +low: T.Under(p, full(t)), +h: T.Below(mark(t, 1n), p)) -> M.No(U32.is_lt(stepped(t, p), full(t))):
  not_under(stepped(t, p), full(t), T.below_trans(full(t), mark(t, 0n), stepped(t, p), marks_end(t), nearer(t, 0n, p, low, h)), U32.is_lt(stepped(t, p), full(t)), {==})

# A craft that has j + 1 ticks to go before it can end doesn't end in this one.
law later:
  for +t: M.Timing
  for +j: Nat
  for +p: U32
  for +low: T.Under(p, full(t))
  for +fit: T.Le(1n+j, 40n)
  for +h: T.Below(p, brim(t, 1n+j))
  M.Both(T.Below(stepped(t, p), brim(t, j)), T.Under(stepped(t, p), full(t)))

def brims_size(t: M.Timing) -> T.Le(40n, size(brims(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def later(t, j, p, low, fit, h):
  off(brims(t), j, gain(t), full(t), p, stays_ok(t), gain_short(t), sum_in(t, p, low), A.le_trans(1n+j, 40n, size(brims(t)), fit, brims_size(t)), h)

def wrap_top(t: M.Timing) -> M.Yes(Rd.keeps(((full(t) - 1 : U32) + gain(t) : U32), (brim(t, 40n) + full(t) : U32))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def full_short(t: M.Timing) -> M.No(T.tall32(full(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def fresh_short(t: M.Timing) -> M.No(T.tall32(brim(t, 40n))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def fresh_low(t: M.Timing) -> T.Under(brim(t, 40n), full(t)):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# What is left over when a craft ends.
law wrapped:
  for +t: M.Timing
  for +p: U32
  for +low: T.Under(p, full(t))
  for +e: M.No(U32.is_lt(stepped(t, p), full(t)))
  T.Below((stepped(t, p) - full(t) : U32), brim(t, 40n))

def wrapped(t, p, low, e):
  T.drop_le(stepped(t, p), full(t), brim(t, 40n), fresh_short(t), full_short(t),
    Rd.rounded_upto((p + gain(t) : U32), ((full(t) - 1 : U32) + gain(t) : U32), (brim(t, 40n) + full(t) : U32), last_sum(t, p, low), sum_in(t, p, low), wrap_top(t)), e)

# ---- The cut at a whole craft ----
# The model cuts progress at whole = 2^30, in both timings.

def cut(+x: U32) -> U32:
  M.lower(x, 1073741824)

def pick_low(b: Bool, +x: U32, +w: U32, +m: U32, a: T.Below(m, w), c: T.Below(m, x)) -> T.Below(m, M.pick(b, w, x)):
  match b:
    case True{}:
      a
    case False{}:
      c

def full_whole(t: M.Timing) -> T.Below(full(t), 1073741824):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def cut_le(+x: U32) -> T.Below(cut(x), x):
  T.lower_le(x, 1073741824, U32.is_lt(1073741824, x), {==})

def cut_ge(+m: U32, +x: U32, +a: T.Below(m, 1073741824), +c: T.Below(m, x)) -> T.Below(m, cut(x)):
  pick_low(U32.is_lt(1073741824, x), x, 1073741824, m, a, c)

# ---- One working tick ----

# The next wait ticks don't end the craft.
def Calm(+t: M.Timing, wait: Nat, +p: U32) -> Data:
  match wait:
    case 0n:
      Unit
    case 1n++j:
      M.Both(T.Below(p, brim(t, 1n+j)), T.Le(1n+j, 40n))

# At most left ticks are to go, and the next wait of them don't end the craft.
def Wound(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32) -> Data:
  M.Both(M.Both(T.Under(p, full(t)), T.Below(mark(t, left), p)), Calm(t, wait, p))

def low_of(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32, w: Wound(t, left, wait, p)) -> T.Under(p, full(t)):
  ((a, b), c) = w
  a

def mark_of(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32, w: Wound(t, left, wait, p)) -> T.Below(mark(t, left), p):
  ((a, b), c) = w
  b

def calm_of(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32, w: Wound(t, left, wait, p)) -> Calm(t, wait, p):
  ((a, b), c) = w
  c

def calmer(+t: M.Timing, wait: Nat, +p: U32, +low: T.Under(p, full(t)), h: Calm(t, wait, p)) -> Calm(t, A.pred(wait), cut(stepped(t, p))):
  match wait:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n++j:
      (+b, +fit) = h
      +n = {later(t, 1n+j, p, low, fit, b) : M.Both(T.Below(stepped(t, p), brim(t, 1n+j)), T.Under(stepped(t, p), full(t)))}
      (T.below_trans(cut(stepped(t, p)), stepped(t, p), brim(t, 1n+j), cut_le(stepped(t, p)), T.first(T.Below(stepped(t, p), brim(t, 1n+j)), T.Under(stepped(t, p), full(t)), n)),
        A.le_trans(1n+j, 2n+j, 40n, A.le_succ(1n+j), fit))

def still_left(c: Nat, +t: M.Timing, +p: U32, +low: T.Under(p, full(t)), +h: T.Below(mark(t, 1n+c), p), +e: M.Yes(U32.is_lt(stepped(t, p), full(t)))) -> T.Le(1n, c):
  match c:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(Equal.trans(Bool, False{}, U32.is_lt(stepped(t, p), full(t)), True{},
        Equal.sym(Bool, U32.is_lt(stepped(t, p), full(t)), False{}, due(t, p, low, h)), e)))
    case 1n+k:
      A.zero_le(k)

# A tick that doesn't end the craft.
law wound_on:
  for +t: M.Timing
  for +c: Nat
  for +wait: Nat
  for +p: U32
  for +w: Wound(t, 1n+c, wait, p)
  for +e: M.Yes(U32.is_lt(stepped(t, p), full(t)))
  M.Both(T.Le(1n, c), Wound(t, c, A.pred(wait), cut(stepped(t, p))))

def wound_on(t, c, wait, p, w, e):
  +low = {low_of(t, 1n+c, wait, p, w) : T.Under(p, full(t))}
  +h = {mark_of(t, 1n+c, wait, p, w) : T.Below(mark(t, 1n+c), p)}
  +n = {nearer(t, c, p, low, h) : T.Below(mark(t, c), stepped(t, p))}
  (still_left(c, t, p, low, h, e),
    ((T.lt_of(cut(stepped(t, p)), stepped(t, p), full(t), cut_le(stepped(t, p)), e),
      cut_ge(mark(t, c), stepped(t, p), T.below_trans(mark(t, c), stepped(t, p), 1073741824, n,
        T.below_trans(stepped(t, p), full(t), 1073741824, T.lt_le(stepped(t, p), full(t), e), full_whole(t))), n)),
      calmer(t, wait, p, low, calm_of(t, 1n+c, wait, p, w))))

# A tick that ends it: the next craft has 90 ticks to go at most, and 40 at least.
law wound_over:
  for +t: M.Timing
  for +left: Nat
  for +wait: Nat
  for +p: U32
  for +w: Wound(t, left, wait, p)
  for +e: M.No(U32.is_lt(stepped(t, p), full(t)))
  Wound(t, 90n, 40n, cut((stepped(t, p) - full(t) : U32)))

def begun(t: M.Timing, +x: U32) -> T.Below(mark(t, 90n), x):
  match t:
    case M.Float{}:
      zero_least(x)
    case M.Nominal{}:
      zero_least(x)

def wound_over(t, left, wait, p, w, e):
  +low = {low_of(t, left, wait, p, w) : T.Under(p, full(t))}
  +x = {(stepped(t, p) - full(t) : U32) : U32}
  +b = {T.below_trans(cut(x), x, brim(t, 40n), cut_le(x), wrapped(t, p, low, e)) : T.Below(cut(x), brim(t, 40n))}
  ((T.lt_of(cut(x), brim(t, 40n), full(t), b, fresh_low(t)), begun(t, cut(x))), (b, {==}))

# With a tick of wait left the craft doesn't end.
law calm_on:
  for +t: M.Timing
  for +left: Nat
  for +wait: Nat
  for +p: U32
  for +w: Wound(t, left, 1n+wait, p)
  M.Yes(U32.is_lt(stepped(t, p), full(t)))

def calm_at(+t: M.Timing, +wait: Nat, +p: U32, +low: T.Under(p, full(t)), h: Calm(t, 1n+wait, p)) -> M.Yes(U32.is_lt(stepped(t, p), full(t))):
  (+b, +fit) = h
  T.second(T.Below(stepped(t, p), brim(t, wait)), T.Under(stepped(t, p), full(t)), later(t, wait, p, low, fit, b))

def calm_on(t, left, wait, p, w):
  calm_at(t, wait, p, low_of(t, left, 1n+wait, p, w), calm_of(t, left, 1n+wait, p, w))

# The start: nothing done yet.
def wound_start(t: M.Timing) -> Wound(t, 90n, 0n, 0):
  match t:
    case M.Float{}:
      (({==}, {==}), Unit{})
    case M.Nominal{}:
      (({==}, {==}), Unit{})
