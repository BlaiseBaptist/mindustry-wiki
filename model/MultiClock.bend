import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressRound.bend as Rd
import ./Timing.bend as T

# The clock of a multi-press: what one working tick does to its progress, for
# both timings. A craft never takes more than 30 ticks, and one that has just
# begun is not over for 28 ticks (in floats one in some 93,000 takes 29).
#
# mark(t, c): the least progress when at most c ticks are left.
# brim(t, j): the most progress when at least j ticks more don't end the craft.
# As PressClock.bend, with other tables. Written by explore/multi/clock.py.

def gain(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      17895698
    case M.Nominal{}:
      1

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      536870912
    case M.Nominal{}:
      30

def marks(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [536871104, 518975424, 501079712, 483184000, 465288288, 447392576, 429496864, 411601152, 393705440, 375809728, 357914016, 340018304,
    322122592, 304226880, 286331168, 268435456, 250539760, 232644064, 214748368, 196852672, 178956976, 161061280, 143165584, 125269880,
    107374184, 89478488, 71582792, 53687092, 35791396, 17895698, 0]
    case M.Nominal{}:
      [30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19,
    18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7,
    6, 5, 4, 3, 2, 1, 0]

def brims(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [518975424, 501079712, 483184000, 465288288, 447392576, 429496864, 411601152, 393705440, 375809728, 357914016, 340018304, 322122592,
    304226880, 286331168, 268435456, 250539760, 232644064, 214748368, 196852672, 178956976, 161061280, 143165584, 125269880, 107374184,
    89478488, 71582792, 53687096, 35791396, 17895698]
    case M.Nominal{}:
      [29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18,
    17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6,
    5, 4, 3, 2, 1]

def mark(+t: M.Timing, +c: Nat) -> U32:
  C.at(marks(t), c)

def brim(+t: M.Timing, +j: Nat) -> U32:
  C.at(brims(t), j)

def stepped(+t: M.Timing, +p: U32) -> U32:
  M.rounded((p + gain(t) : U32))

# ---- The press ----

def climbs_ok(t: M.Timing) -> M.Yes(C.climbs(marks(t), gain(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def stays_ok(t: M.Timing) -> M.Yes(C.stays(brims(t), gain(t), full(t))):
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
  C.on(marks(t), c, gain(t), p, climbs_ok(t), T.small(p, (full(t) - 1 : U32), last_in(t, p, low), last_short(t)), gain_short(t), sum_in(t, p, low), h)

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
  for +fit: T.Le(1n+j, 28n)
  for +h: T.Below(p, brim(t, 1n+j))
  M.Both(T.Below(stepped(t, p), brim(t, j)), T.Under(stepped(t, p), full(t)))

def brims_size(t: M.Timing) -> T.Le(28n, C.size(brims(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def later(t, j, p, low, fit, h):
  C.off(brims(t), j, gain(t), full(t), p, stays_ok(t), gain_short(t), sum_in(t, p, low), A.le_trans(1n+j, 28n, C.size(brims(t)), fit, brims_size(t)), h)

def wrap_top(t: M.Timing) -> M.Yes(Rd.keeps(((full(t) - 1 : U32) + gain(t) : U32), (brim(t, 28n) + full(t) : U32))):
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

def fresh_short(t: M.Timing) -> M.No(T.tall32(brim(t, 28n))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def fresh_low(t: M.Timing) -> T.Under(brim(t, 28n), full(t)):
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
  T.Below((stepped(t, p) - full(t) : U32), brim(t, 28n))

def wrapped(t, p, low, e):
  T.drop_le(stepped(t, p), full(t), brim(t, 28n), fresh_short(t), full_short(t),
    Rd.rounded_upto((p + gain(t) : U32), ((full(t) - 1 : U32) + gain(t) : U32), (brim(t, 28n) + full(t) : U32), last_sum(t, p, low), sum_in(t, p, low), wrap_top(t)), e)

# ---- The cut at a whole craft ----
# The model cuts progress at whole = 2^29, in both timings.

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

# The next wait ticks don't end the craft.
def Calm(+t: M.Timing, wait: Nat, +p: U32) -> Data:
  match wait:
    case 0n:
      Unit
    case 1n++j:
      M.Both(T.Below(p, brim(t, 1n+j)), T.Le(1n+j, 28n))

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
        A.le_trans(1n+j, 2n+j, 28n, A.le_succ(1n+j), fit))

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
      cut_ge(mark(t, c), stepped(t, p), T.below_trans(mark(t, c), stepped(t, p), 536870912, n,
        T.below_trans(stepped(t, p), full(t), 536870912, T.lt_le(stepped(t, p), full(t), e), full_whole(t))), n)),
      calmer(t, wait, p, low, calm_of(t, 1n+c, wait, p, w))))

# A tick that ends it: the next craft has 30 ticks to go at most, and 28 at least.
law wound_over:
  for +t: M.Timing
  for +left: Nat
  for +wait: Nat
  for +p: U32
  for +w: Wound(t, left, wait, p)
  for +e: M.No(U32.is_lt(stepped(t, p), full(t)))
  Wound(t, 30n, 28n, cut((stepped(t, p) - full(t) : U32)))

def begun(t: M.Timing, +x: U32) -> T.Below(mark(t, 30n), x):
  match t:
    case M.Float{}:
      C.zero_least(x)
    case M.Nominal{}:
      C.zero_least(x)

def wound_over(t, left, wait, p, w, e):
  +low = {low_of(t, left, wait, p, w) : T.Under(p, full(t))}
  +x = {(stepped(t, p) - full(t) : U32) : U32}
  +b = {T.below_trans(cut(x), x, brim(t, 28n), cut_le(x), wrapped(t, p, low, e)) : T.Below(cut(x), brim(t, 28n))}
  ((T.lt_of(cut(x), brim(t, 28n), full(t), b, fresh_low(t)), begun(t, cut(x))), (b, {==}))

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
def wound_start(t: M.Timing) -> Wound(t, 30n, 0n, 0):
  match t:
    case M.Float{}:
      (({==}, {==}), Unit{})
    case M.Nominal{}:
      (({==}, {==}), Unit{})
