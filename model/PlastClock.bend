import Base
import ./Arith.bend as A
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PressRound.bend as Rd
import ./Timing.bend as T

# The clock of a plastanium compressor: what one working tick does to its progress, for
# both timings. A craft never takes fewer than 60 ticks. Under Nominal it takes 60; with the
# game's floats now and then 61 (once in 69,905 crafts), so there is no bound from above here.
#
# brim(t, j): the most progress with which the next j ticks don't end the craft: a table,
# checked step by step with PressRound (copied from claude/bend2-graphite fb20c37a).
# Written by explore/plast/proof/clock.py; the shape is from graphite's PressClock.bend.

def gain(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      8947849
    case M.Nominal{}:
      1

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      536870912
    case M.Nominal{}:
      60

# The least progress when at most c ticks are left: only under Nominal is there such a bound.
def marks(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      Nil{}
    case M.Nominal{}:
      [60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49,
    48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37,
    36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25,
    24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13,
    12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1,
    0]

def brims(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [536870911, 527923046, 518975206, 510027366, 501079526, 492131686, 483183846, 474236006, 465288166, 456340326, 447392486, 438444646,
    429496806, 420548966, 411601126, 402653286, 393705446, 384757606, 375809766, 366861926, 357914086, 348966246, 340018406, 331070566,
    322122726, 313174886, 304227046, 295279206, 286331366, 277383526, 268435686, 259487846, 250539998, 241592142, 232644286, 223696430,
    214748574, 205800718, 196852862, 187905006, 178957150, 170009294, 161061438, 152113582, 143165726, 134217870, 125270014, 116322162,
    107374314, 98426466, 89478618, 80530770, 71582922, 62635074, 53687224, 44739376, 35791528, 26843680, 17895831, 8947981]
    case M.Nominal{}:
      [59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48,
    47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36,
    35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24,
    23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12,
    11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0]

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

def last(xs: +List<U32>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

# Each entry, one step later, is at most the one before it, and all stay below w.
def stays(xs: +List<U32>, +g: U32, +w: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, +r}:
      ((last(r) || Rd.keeps((head(r) + g : U32), x)) && (U32.is_lt(x, w) && Bool.not(T.tall32(head(r))))) && stays(r, g, w)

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
  +top: T.Under((p + g : U32), 2147483648), +fit: T.Le(2n+j, size(xs)), +h: T.Below(p, at(xs, 1n+j))) ->
    M.Both(T.Below(M.rounded((p + g : U32)), at(xs, j)), T.Under(M.rounded((p + g : U32)), w)):
  match xs j:
    case Nil{} +j:
      Empty.absurd(M.Both(T.Below(M.rounded((p + g : U32)), 0), T.Under(M.rounded((p + g : U32)), w)), M.clash(fit))
    case Con{+x, Nil{}} 0n:
      Empty.absurd(M.Both(T.Below(M.rounded((p + g : U32)), x), T.Under(M.rounded((p + g : U32)), w)), M.clash(fit))
    case Con{+x, Con{+y, +q}} 0n:
      +r = {Con{y, q} : +List<U32>}
      +a = {Rd.keeps((y + g : U32), x) : Bool}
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
      off(r, k, g, w, p, M.right((last(r) || Rd.keeps((head(r) + g : U32), x)) && (U32.is_lt(x, w) && Bool.not(T.tall32(head(r)))), stays(r, g, w), ok), tg, top, fit, h)

# ---- The compressor ----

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

def not_under(+x: U32, +w: U32, +le: T.Below(w, x), b: Bool, +e: {U32.is_lt(x, w) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(w), T.val(x), T.lt_val(x, w, e), T.le_val(w, x, le)))

# A craft that has j + 1 ticks to go before it can end doesn't end in this one.
law later:
  for +t: M.Timing
  for +j: Nat
  for +p: U32
  for +low: T.Under(p, full(t))
  for +fit: T.Le(1n+j, 59n)
  for +h: T.Below(p, brim(t, 1n+j))
  M.Both(T.Below(stepped(t, p), brim(t, j)), T.Under(stepped(t, p), full(t)))

def brims_size(t: M.Timing) -> T.Le(60n, size(brims(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def later(t, j, p, low, fit, h):
  off(brims(t), j, gain(t), full(t), p, stays_ok(t), gain_short(t), sum_in(t, p, low), A.le_trans(2n+j, 60n, size(brims(t)), fit, brims_size(t)), h)

def wrap_top(t: M.Timing) -> M.Yes(Rd.keeps(((full(t) - 1 : U32) + gain(t) : U32), (brim(t, 59n) + full(t) : U32))):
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

def fresh_short(t: M.Timing) -> M.No(T.tall32(brim(t, 59n))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def fresh_low(t: M.Timing) -> T.Under(brim(t, 59n), full(t)):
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
  T.Below((stepped(t, p) - full(t) : U32), brim(t, 59n))

def wrapped(t, p, low, e):
  T.drop_le(stepped(t, p), full(t), brim(t, 59n), fresh_short(t), full_short(t),
    Rd.rounded_upto((p + gain(t) : U32), ((full(t) - 1 : U32) + gain(t) : U32), (brim(t, 59n) + full(t) : U32), last_sum(t, p, low), sum_in(t, p, low), wrap_top(t)), e)

# ---- The cut at a whole craft ----
# The model cuts progress at a whole craft of the floats, 2^29, in both timings.

def cut(+x: U32) -> U32:
  M.lower(x, 536870912)

def pick_low(b: Bool, +x: U32, +w: U32, +m: U32, a: T.Below(m, w), c: T.Below(m, x)) -> T.Below(m, M.pick(b, w, x)):
  match b:
    case True{}:
      a
    case False{}:
      c

def full_whole(t: M.Timing) -> T.Below(full(t), 536870912):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def cut_le(+x: U32) -> T.Below(cut(x), x):
  T.lower_le(x, 536870912, U32.is_lt(536870912, x), {==})

def cut_ge(+m: U32, +x: U32, +a: T.Below(m, 536870912), +c: T.Below(m, x)) -> T.Below(m, cut(x)):
  pick_low(U32.is_lt(536870912, x), x, 536870912, m, a, c)

# ---- One working tick ----

# At least left ticks to go, with the one that ends the craft.
def Ahead(+t: M.Timing, left: Nat, +p: U32) -> Data:
  match left:
    case 0n:
      {1n == 0n : Nat}
    case 1n:
      Unit
    case 2n++j:
      M.Both(T.Below(p, brim(t, 1n+j)), T.Le(1n+j, 59n))

# At least left ticks to go, and under Nominal just left. wait: fewer than left.
def Wound(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32) -> Data:
  M.Both(M.Both(T.Under(p, full(t)), T.Below(mark(t, left), p)), M.Both(Ahead(t, left, p), T.Le(1n+wait, left)))

# What is left after a tick that doesn't end the craft: under Float a craft may take one more.
def less(left: Nat) -> Nat:
  match left:
    case 0n:
      0n
    case 1n:
      1n
    case 2n+j:
      1n+j

def low_of(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32, w: Wound(t, left, wait, p)) -> T.Under(p, full(t)):
  ((a, b), c) = w
  a

def mark_of(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32, w: Wound(t, left, wait, p)) -> T.Below(mark(t, left), p):
  ((a, b), c) = w
  b

def ahead_of(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32, w: Wound(t, left, wait, p)) -> Ahead(t, left, p):
  (a, (b, c)) = w
  b

def wait_of(+t: M.Timing, +left: Nat, +wait: Nat, +p: U32, w: Wound(t, left, wait, p)) -> T.Le(1n+wait, left):
  (a, (b, c)) = w
  c

def pred_less(wait: Nat, +j: Nat, +h: T.Le(1n+wait, 2n+j)) -> T.Le(1n+A.pred(wait), 1n+j):
  match wait:
    case 0n:
      A.zero_le(j)
    case 1n+i:
      h

def none_waits(wait: Nat, +h: T.Le(1n+wait, 1n)) -> T.Le(1n+A.pred(wait), 1n):
  match wait:
    case 0n:
      h
    case 1n+i:
      Empty.absurd(T.Le(1n+i, 1n), M.clash(h))

# A tick that would end a craft with more than one tick to go.
def ends_one(+t: M.Timing, +j: Nat, +p: U32, +low: T.Under(p, full(t)), ahead: Ahead(t, 2n+j, p)) -> M.Yes(U32.is_lt(stepped(t, p), full(t))):
  (+b, +fit) = ahead
  T.second(T.Below(stepped(t, p), brim(t, j)), T.Under(stepped(t, p), full(t)), later(t, j, p, low, fit, b))

def ahead_on(+t: M.Timing, j: Nat, +p: U32, +low: T.Under(p, full(t)), ahead: Ahead(t, 2n+j, p)) -> Ahead(t, 1n+j, cut(stepped(t, p))):
  match j:
    case 0n:
      Unit{}
    case 1n++i:
      (+b, +fit) = ahead
      (T.below_trans(cut(stepped(t, p)), stepped(t, p), brim(t, 1n+i), cut_le(stepped(t, p)), T.first(T.Below(stepped(t, p), brim(t, 1n+i)), T.Under(stepped(t, p), full(t)), later(t, 1n+i, p, low, fit, b))),
        A.le_trans(1n+i, 2n+i, 59n, A.le_succ(1n+i), fit))

def under_cut(+t: M.Timing, +p: U32, +e: M.Yes(U32.is_lt(stepped(t, p), full(t)))) -> T.Under(cut(stepped(t, p)), full(t)):
  T.lt_of(cut(stepped(t, p)), stepped(t, p), full(t), cut_le(stepped(t, p)), e)

def mark_cut(+t: M.Timing, +c: Nat, +p: U32, +low: T.Under(p, full(t)), +h: T.Below(mark(t, 1n+c), p), +e: M.Yes(U32.is_lt(stepped(t, p), full(t)))) -> T.Below(mark(t, c), cut(stepped(t, p))):
  +n = {nearer(t, c, p, low, h) : T.Below(mark(t, c), stepped(t, p))}
  cut_ge(mark(t, c), stepped(t, p), T.below_trans(mark(t, c), stepped(t, p), 536870912, n,
    T.below_trans(stepped(t, p), full(t), 536870912, T.lt_le(stepped(t, p), full(t), e), full_whole(t))), n)

# Under Nominal a craft with one tick left ends in it.
def last_nominal(+p: U32, +low: T.Under(p, 60), +h: T.Below(mark(M.Nominal{}, 1n), p)) -> M.No(U32.is_lt(stepped(M.Nominal{}, p), 60)):
  not_under(stepped(M.Nominal{}, p), 60, nearer(M.Nominal{}, 0n, p, low, h), U32.is_lt(stepped(M.Nominal{}, p), 60), {==})

def last_on(t: M.Timing, +p: U32, +low: T.Under(p, full(t)), +h: T.Below(mark(t, 1n), p), +e: M.Yes(U32.is_lt(stepped(t, p), full(t)))) -> M.Both({t == M.Float{} : M.Timing}, T.Below(mark(t, 1n), cut(stepped(t, p)))):
  match t:
    case M.Float{}:
      ({==}, zero_least(cut(stepped(M.Float{}, p))))
    case M.Nominal{}:
      Empty.absurd(M.Both({M.Nominal{} == M.Float{} : M.Timing}, T.Below(mark(M.Nominal{}, 1n), cut(stepped(M.Nominal{}, p)))),
        M.clash(Equal.trans(Bool, False{}, U32.is_lt(stepped(M.Nominal{}, p), 60), True{}, Equal.sym(Bool, U32.is_lt(stepped(M.Nominal{}, p), 60), False{}, last_nominal(p, low, h)), e)))

# A tick that doesn't end the craft. With one tick to go that happens under Float only.
def Went(+t: M.Timing, left: Nat, +wait: Nat, +p: U32) -> Data:
  match left:
    case 0n:
      {1n == 0n : Nat}
    case 1n:
      M.Both({t == M.Float{} : M.Timing}, Wound(t, 1n, A.pred(wait), cut(stepped(t, p))))
    case 2n++j:
      Wound(t, 1n+j, A.pred(wait), cut(stepped(t, p)))

law wound_on:
  for +t: M.Timing
  for left: Nat
  for +wait: Nat
  for +p: U32
  for +w: Wound(t, left, wait, p)
  for +e: M.Yes(U32.is_lt(stepped(t, p), full(t)))
  Went(t, left, wait, p)

def wound_on(t, left, wait, p, w, e):
  match left:
    case 0n:
      +low = {low_of(t, 0n, wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 0n, wait, p, w) : T.Below(mark(t, 0n), p)}
      +b = {ahead_of(t, 0n, wait, p, w) : Ahead(t, 0n, p)}
      +c = {wait_of(t, 0n, wait, p, w) : T.Le(1n+wait, 0n)}
      b
    case 1n:
      +low = {low_of(t, 1n, wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 1n, wait, p, w) : T.Below(mark(t, 1n), p)}
      +b = {ahead_of(t, 1n, wait, p, w) : Ahead(t, 1n, p)}
      +c = {wait_of(t, 1n, wait, p, w) : T.Le(1n+wait, 1n)}
      +l = {last_on(t, p, low, h, e) : M.Both({t == M.Float{} : M.Timing}, T.Below(mark(t, 1n), cut(stepped(t, p))))}
      (T.first({t == M.Float{} : M.Timing}, T.Below(mark(t, 1n), cut(stepped(t, p))), l),
        ((under_cut(t, p, e), T.second({t == M.Float{} : M.Timing}, T.Below(mark(t, 1n), cut(stepped(t, p))), l)), (Unit{}, none_waits(wait, c))))
    case 2n++j:
      +low = {low_of(t, 2n+j, wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 2n+j, wait, p, w) : T.Below(mark(t, 2n+j), p)}
      +b = {ahead_of(t, 2n+j, wait, p, w) : Ahead(t, 2n+j, p)}
      +c = {wait_of(t, 2n+j, wait, p, w) : T.Le(1n+wait, 2n+j)}
      ((under_cut(t, p, e), mark_cut(t, 1n+j, p, low, h, e)), (ahead_on(t, j, p, low, b), pred_less(wait, j, c)))

# A tick that ends it: it had one tick to go, and the next craft has 60, not over for 40.
law wound_over:
  for +t: M.Timing
  for left: Nat
  for +wait: Nat
  for +p: U32
  for +w: Wound(t, left, wait, p)
  for +e: M.No(U32.is_lt(stepped(t, p), full(t)))
  M.Both({left == 1n : Nat}, Wound(t, 60n, 40n, cut((stepped(t, p) - full(t) : U32))))

def begun(t: M.Timing, +x: U32) -> T.Below(mark(t, 60n), x):
  match t:
    case M.Float{}:
      zero_least(x)
    case M.Nominal{}:
      zero_least(x)

def wound_over(t, left, wait, p, w, e):
  match left:
    case 0n:
      +low = {low_of(t, 0n, wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 0n, wait, p, w) : T.Below(mark(t, 0n), p)}
      +b = {ahead_of(t, 0n, wait, p, w) : Ahead(t, 0n, p)}
      +c = {wait_of(t, 0n, wait, p, w) : T.Le(1n+wait, 0n)}
      Empty.absurd(M.Both({0n == 1n : Nat}, Wound(t, 60n, 40n, cut((stepped(t, p) - full(t) : U32)))), M.clash(c))
    case 1n:
      +low = {low_of(t, 1n, wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 1n, wait, p, w) : T.Below(mark(t, 1n), p)}
      +b = {ahead_of(t, 1n, wait, p, w) : Ahead(t, 1n, p)}
      +c = {wait_of(t, 1n, wait, p, w) : T.Le(1n+wait, 1n)}
      +x = {(stepped(t, p) - full(t) : U32) : U32}
      +bx = {T.below_trans(cut(x), x, brim(t, 59n), cut_le(x), wrapped(t, p, low, e)) : T.Below(cut(x), brim(t, 59n))}
      ({==}, ((T.lt_of(cut(x), brim(t, 59n), full(t), bx, fresh_low(t)), begun(t, cut(x))), ((bx, {==}), {==})))
    case 2n++j:
      +low = {low_of(t, 2n+j, wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 2n+j, wait, p, w) : T.Below(mark(t, 2n+j), p)}
      +b = {ahead_of(t, 2n+j, wait, p, w) : Ahead(t, 2n+j, p)}
      +c = {wait_of(t, 2n+j, wait, p, w) : T.Le(1n+wait, 2n+j)}
      Empty.absurd(M.Both({2n+j == 1n : Nat}, Wound(t, 60n, 40n, cut((stepped(t, p) - full(t) : U32)))),
        M.clash(Equal.trans(Bool, False{}, U32.is_lt(stepped(t, p), full(t)), True{}, Equal.sym(Bool, U32.is_lt(stepped(t, p), full(t)), False{}, e), ends_one(t, j, p, low, b))))

# With a tick of wait left the craft doesn't end.
law calm_on:
  for +t: M.Timing
  for left: Nat
  for +wait: Nat
  for +p: U32
  for +w: Wound(t, left, 1n+wait, p)
  M.Yes(U32.is_lt(stepped(t, p), full(t)))

def calm_on(t, left, wait, p, w):
  match left:
    case 0n:
      +low = {low_of(t, 0n, 1n+wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 0n, 1n+wait, p, w) : T.Below(mark(t, 0n), p)}
      +b = {ahead_of(t, 0n, 1n+wait, p, w) : Ahead(t, 0n, p)}
      +c = {wait_of(t, 0n, 1n+wait, p, w) : T.Le(1n+1n+wait, 0n)}
      Empty.absurd(M.Yes(U32.is_lt(stepped(t, p), full(t))), M.clash(c))
    case 1n:
      +low = {low_of(t, 1n, 1n+wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 1n, 1n+wait, p, w) : T.Below(mark(t, 1n), p)}
      +b = {ahead_of(t, 1n, 1n+wait, p, w) : Ahead(t, 1n, p)}
      +c = {wait_of(t, 1n, 1n+wait, p, w) : T.Le(1n+1n+wait, 1n)}
      Empty.absurd(M.Yes(U32.is_lt(stepped(t, p), full(t))), M.clash(c))
    case 2n++j:
      +low = {low_of(t, 2n+j, 1n+wait, p, w) : T.Under(p, full(t))}
      +h = {mark_of(t, 2n+j, 1n+wait, p, w) : T.Below(mark(t, 2n+j), p)}
      +b = {ahead_of(t, 2n+j, 1n+wait, p, w) : Ahead(t, 2n+j, p)}
      +c = {wait_of(t, 2n+j, 1n+wait, p, w) : T.Le(1n+1n+wait, 2n+j)}
      ends_one(t, j, p, low, b)

# The start: nothing done yet.
def wound_start(t: M.Timing) -> Wound(t, 60n, 0n, 0):
  match t:
    case M.Float{}:
      (({==}, {==}), (({==}, {==}), {==}))
    case M.Nominal{}:
      (({==}, {==}), (({==}, {==}), {==}))

# ---- What the law counts as work (GenLaw.paced) ----

# The compressor's progress went from p to q in one full step.
def worked(+p: U32, +q: U32) -> Nat:
  M.ones(U32.is_eq(q, GL.paced(8947849, 536870912, p)))

def self_same(+x: U32) -> {M.ones(U32.is_eq(x, x)) == 1n : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), U32.is_eq(x, x), True{}, M.u32_same(x))

def paced_on(+p: U32, +e: M.Yes(U32.is_lt(stepped(M.Float{}, p), 536870912))) -> {GL.paced(8947849, 536870912, p) == cut(stepped(M.Float{}, p)) : U32}:
  %Equal.sym(Bool, U32.is_lt(stepped(M.Float{}, p), 536870912), True{}, e) : {M.lower(M.pick(_, stepped(M.Float{}, p), (stepped(M.Float{}, p) - 536870912 : U32)), 536870912) == cut(stepped(M.Float{}, p)) : U32}
  {==}

def paced_over(+p: U32, +e: M.No(U32.is_lt(stepped(M.Float{}, p), 536870912))) -> {GL.paced(8947849, 536870912, p) == cut((stepped(M.Float{}, p) - 536870912 : U32)) : U32}:
  %Equal.sym(Bool, U32.is_lt(stepped(M.Float{}, p), 536870912), False{}, e) : {M.lower(M.pick(_, stepped(M.Float{}, p), (stepped(M.Float{}, p) - 536870912 : U32)), 536870912) == cut((stepped(M.Float{}, p) - 536870912 : U32)) : U32}
  {==}

def one_step(+p: U32, +q: U32, +e: {GL.paced(8947849, 536870912, p) == q : U32}) -> {worked(p, q) == 1n : Nat}:
  %Equal.sym(U32, GL.paced(8947849, 536870912, p), q, e) : {M.ones(U32.is_eq(q, _)) == 1n : Nat}
  self_same(q)
