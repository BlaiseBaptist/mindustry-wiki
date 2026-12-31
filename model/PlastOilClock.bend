import Base
import ./Arith.bend as A
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressRound.bend as Rd
import ./Timing.bend as T

# The clock of the spore press beside a plastanium compressor, for both timings: Oil with
# the game's 32-bit floats, Even with a tick as 1 of 20. A craft never takes more than 20
# ticks.
#
# mark(z, c): the least progress when at most c ticks are left.
# brim(z, j): the most progress when at least j ticks more don't end the craft.
# The lemmas on any table are PressClock's. Written by explore/plastoil/join/clock.py.

type Brew is Data:
  Oil{}
  Even{}

# Are its ticks counted, not its crafts?
def by_tick(z: Brew) -> Bool:
  match z:
    case Oil{}:
      False{}
    case Even{}:
      False{}

def gain(z: Brew) -> U32:
  match z:
    case Oil{}:
      26843546
    case Even{}:
      1

def full(z: Brew) -> U32:
  match z:
    case Oil{}:
      536870912
    case Even{}:
      20

# craftTime.
def span(z: Brew) -> Nat:
  match z:
    case Oil{}:
      20n
    case Even{}:
      20n

def soon(z: Brew) -> Nat:
  match z:
    case Oil{}:
      1n
    case Even{}:
      1n

def marks(z: Brew) -> +List<U32>:
  match z:
    case Oil{}:
      [536870976, 510027456, 483183904, 456340352, 429496800, 402653248, 375809696, 348966144, 322122592, 295279040, 268435488, 241591936,
    214748384, 187904832, 161061280, 134217728, 107374184, 80530640, 53687092, 26843546, 0]
    case Even{}:
      [20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9,
    8, 7, 6, 5, 4, 3, 2, 1, 0]

def brims(z: Brew) -> +List<U32>:
  match z:
    case Oil{}:
      [53687092, 26843546]
    case Even{}:
      [2, 1]

def mark(+z: Brew, +c: Nat) -> U32:
  C.at(marks(z), c)

def brim(+z: Brew, +j: Nat) -> U32:
  C.at(brims(z), j)

def stepped(+z: Brew, +p: U32) -> U32:
  M.rounded((p + gain(z) : U32))

# The model cuts progress at a whole craft of the floats, 2^29, in both timings.
def whole(+z: Brew) -> U32:
  536870912

def full_whole(z: Brew) -> T.Below(full(z), whole(z)):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}
    case Even{}:
      {==}

def cut(+z: Brew, +x: U32) -> U32:
  M.lower(x, whole(z))


def climbs_ok(z: Brew) -> M.Yes(C.climbs(marks(z), gain(z))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def stays_ok(z: Brew) -> M.Yes(C.stays(brims(z), gain(z), full(z))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def gain_short(z: Brew) -> M.No(T.tall32(gain(z))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def last_short(z: Brew) -> M.No(T.tall32((full(z) - 1 : U32))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def last_top(z: Brew) -> T.Under(((full(z) - 1 : U32) + gain(z) : U32), 2147483648):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def brims_fit(z: Brew) -> T.Le(1n+soon(z), C.size(brims(z))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def wrap_top(z: Brew) -> M.Yes(Rd.keeps(((full(z) - 1 : U32) + gain(z) : U32), (brim(z, soon(z)) + full(z) : U32))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def full_short(z: Brew) -> M.No(T.tall32(full(z))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def fresh_short(z: Brew) -> M.No(T.tall32(brim(z, soon(z)))):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def fresh_low(z: Brew) -> T.Under(brim(z, soon(z)), full(z)):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def last_in(+z: Brew, +p: U32, +low: T.Under(p, full(z))) -> T.Below(p, (full(z) - 1 : U32)):
  T.lt_down(p, full(z), low)

def last_sum(+z: Brew, +p: U32, +low: T.Under(p, full(z))) -> T.Below((p + gain(z) : U32), ((full(z) - 1 : U32) + gain(z) : U32)):
  T.shift_le(p, (full(z) - 1 : U32), gain(z), last_short(z), gain_short(z), last_in(z, p, low))

def sum_in(+z: Brew, +p: U32, +low: T.Under(p, full(z))) -> T.Under((p + gain(z) : U32), 2147483648):
  T.lt_of((p + gain(z) : U32), ((full(z) - 1 : U32) + gain(z) : U32), 2147483648, last_sum(z, p, low), last_top(z))

# A working tick takes one off the most that is left.
def nearer(+z: Brew, +c: Nat, +p: U32, +low: T.Under(p, full(z)), +h: T.Below(mark(z, 1n+c), p)) -> T.Below(mark(z, c), stepped(z, p)):
  C.on(marks(z), c, gain(z), p, climbs_ok(z), T.small(p, (full(z) - 1 : U32), last_in(z, p, low), last_short(z)), gain_short(z), sum_in(z, p, low), h)

# A craft that has j + 1 ticks to go before it can end doesn't end in this one.
def later(+z: Brew, +j: Nat, +p: U32, +low: T.Under(p, full(z)), +fit: T.Le(1n+j, soon(z)), +h: T.Below(p, brim(z, 1n+j))) -> M.Both(T.Below(stepped(z, p), brim(z, j)), T.Under(stepped(z, p), full(z))):
  C.off(brims(z), j, gain(z), full(z), p, stays_ok(z), gain_short(z), sum_in(z, p, low), A.le_trans(1n+j, soon(z), C.size(brims(z)), fit, A.le_trans(soon(z), 1n+soon(z), C.size(brims(z)), A.le_succ(soon(z)), brims_fit(z))), h)

# What is left over when a craft ends.
def wrapped(+z: Brew, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z)))) -> T.Below((stepped(z, p) - full(z) : U32), brim(z, soon(z))):
  T.drop_le(stepped(z, p), full(z), brim(z, soon(z)), fresh_short(z), full_short(z),
    Rd.rounded_upto((p + gain(z) : U32), ((full(z) - 1 : U32) + gain(z) : U32), (brim(z, soon(z)) + full(z) : U32), last_sum(z, p, low), sum_in(z, p, low), wrap_top(z)), e)

def cut_le(+z: Brew, +x: U32) -> T.Below(cut(z, x), x):
  T.lower_le(x, whole(z), U32.is_lt(whole(z), x), {==})

def cut_ge(+z: Brew, +m: U32, +x: U32, +a: T.Below(m, full(z)), +c: T.Below(m, x)) -> T.Below(m, cut(z, x)):
  C.pick_low(U32.is_lt(whole(z), x), x, whole(z), m, T.below_trans(m, full(z), whole(z), a, full_whole(z)), c)

# ---- What is known of a craft ----

# j more working ticks don't end it.
def Calm(+z: Brew, j: Nat, +p: U32) -> Data:
  match j:
    case 0n:
      Unit
    case 1n++i:
      M.Both(T.Below(p, brim(z, 1n+i)), T.Le(1n+i, soon(z)))

# left: the most ticks it still takes, or for the mixer the least.
def Left(t: Bool, +z: Brew, +left: Nat, +p: U32) -> Data:
  match t:
    case False{}:
      M.Both(T.Le(1n, left), T.Below(mark(z, left), p))
    case True{}:
      Calm(z, A.pred(left), p)

def Wound(+z: Brew, +left: Nat, +p: U32) -> Data:
  M.Both(T.Under(p, full(z)), Left(by_tick(z), z, left, p))

def low_of(+z: Brew, +left: Nat, +p: U32, w: Wound(z, left, p)) -> T.Under(p, full(z)):
  (a, b) = w
  a

# A tick that doesn't end the craft: new ticks to go.
def Went(t: Bool, +left: Nat, +new: Nat) -> Data:
  match t:
    case False{}:
      {1n+new == left : Nat}
    case True{}:
      T.Le(left, 1n+new)

def went_most(t: Bool, +left: Nat, +new: Nat, h: Went(t, left, new)) -> T.Le(left, 1n+new):
  match t:
    case False{}:
      %h : T.Le(_, 1n+new)
      A.le_refl(new)
    case True{}:
      h

def pred_most(e: Nat) -> T.Le(e, 1n+A.pred(e)):
  match e:
    case 0n:
      {==}
    case 1n+x:
      A.le_refl(x)

def not_under(+x: U32, +w: U32, +le: T.Below(w, x), b: Bool, +e: {U32.is_lt(x, w) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(w), T.val(x), T.lt_val(x, w, e), T.le_val(w, x, le)))

# The melter and the press: with one tick left the craft ends in it.
def ends_full(z: Brew, +m: {by_tick(z) == False{} : Bool}) -> T.Below(full(z), mark(z, 0n)):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def still_left(c: Nat, +z: Brew, +m: {by_tick(z) == False{} : Bool}, +p: U32, +low: T.Under(p, full(z)), +h: T.Below(mark(z, 1n+c), p), +e: M.Yes(U32.is_lt(stepped(z, p), full(z)))) -> T.Le(1n, c):
  match c:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(Equal.trans(Bool, False{}, U32.is_lt(stepped(z, p), full(z)), True{},
        Equal.sym(Bool, U32.is_lt(stepped(z, p), full(z)), False{}, not_under(stepped(z, p), full(z), T.below_trans(full(z), mark(z, 0n), stepped(z, p), ends_full(z, m), nearer(z, 0n, p, low, h)), U32.is_lt(stepped(z, p), full(z)), {==})), e)))
    case 1n+k:
      A.zero_le(k)

def calmer(+z: Brew, j: Nat, +p: U32, +low: T.Under(p, full(z)), h: Calm(z, j, p)) -> Calm(z, A.pred(j), cut(z, stepped(z, p))):
  match j:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n++i:
      (+b, +fit) = h
      +n = {later(z, 1n+i, p, low, fit, b) : M.Both(T.Below(stepped(z, p), brim(z, 1n+i)), T.Under(stepped(z, p), full(z)))}
      (T.below_trans(cut(z, stepped(z, p)), stepped(z, p), brim(z, 1n+i), cut_le(z, stepped(z, p)), T.first(T.Below(stepped(z, p), brim(z, 1n+i)), T.Under(stepped(z, p), full(z)), n)),
        A.le_trans(1n+i, 2n+i, soon(z), A.le_succ(1n+i), fit))

def left_on(t: Bool, left: Nat, +z: Brew, +m: {by_tick(z) == t : Bool}, +p: U32, +low: T.Under(p, full(z)), +e: M.Yes(U32.is_lt(stepped(z, p), full(z))), h: Left(t, z, left, p)) ->
    M.Both(Went(t, left, A.pred(left)), Left(t, z, A.pred(left), cut(z, stepped(z, p)))):
  match t left:
    case False{} 0n:
      (o, b) = h
      Empty.absurd(M.Both({1n == 0n : Nat}, Left(False{}, z, 0n, cut(z, stepped(z, p)))), M.clash(o))
    case False{} 1n++c:
      (o, +b) = h
      +n = {nearer(z, c, p, low, b) : T.Below(mark(z, c), stepped(z, p))}
      ({==}, (still_left(c, z, m, p, low, b, e), cut_ge(z, mark(z, c), stepped(z, p), T.below_trans(mark(z, c), stepped(z, p), full(z), n, T.lt_le(stepped(z, p), full(z), e)), n)))
    case True{} +left:
      (pred_most(left), calmer(z, A.pred(left), p, low, h))

def went_on(+z: Brew, +left: Nat, +p: U32, a: T.Under(cut(z, stepped(z, p)), full(z)), b: M.Both(Went(by_tick(z), left, A.pred(left)), Left(by_tick(z), z, A.pred(left), cut(z, stepped(z, p))))) ->
    M.Both(Went(by_tick(z), left, A.pred(left)), Wound(z, A.pred(left), cut(z, stepped(z, p)))):
  (x, y) = b
  (x, (a, y))

law wound_on:
  for +z: Brew
  for +left: Nat
  for +p: U32
  for +w: Wound(z, left, p)
  for +e: M.Yes(U32.is_lt(stepped(z, p), full(z)))
  M.Both(Went(by_tick(z), left, A.pred(left)), Wound(z, A.pred(left), cut(z, stepped(z, p))))

def wound_on(z, left, p, w, e):
  (+low, h) = w
  went_on(z, left, p, T.lt_of(cut(z, stepped(z, p)), stepped(z, p), full(z), cut_le(z, stepped(z, p)), e), left_on(by_tick(z), left, z, {==}, p, low, e, h))

# A tick that ends it. y: the ticks of work that counts for.
def Ends(t: Bool, +left: Nat) -> Nat:
  match t:
    case False{}:
      left
    case True{}:
      1n

def calm_ends(+z: Brew, j: Nat, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z))), h: Calm(z, j, p)) -> {j == 0n : Nat}:
  match j:
    case 0n:
      {==}
    case 1n++i:
      (b, fit) = h
      Empty.absurd({1n+i == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(stepped(z, p), full(z)), False{},
        Equal.sym(Bool, U32.is_lt(stepped(z, p), full(z)), True{}, T.second(T.Below(stepped(z, p), brim(z, i)), T.Under(stepped(z, p), full(z)), later(z, i, p, low, fit, b))), e)))

def pred_one(left: Nat, h: {A.pred(left) == 0n : Nat}) -> T.Le(left, 1n):
  match left:
    case 0n:
      {==}
    case 1n+x:
      %Equal.sym(Nat, x, 0n, h) : T.Le(1n+_, 1n)
      {==}

def left_ends(t: Bool, +left: Nat, +z: Brew, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z))), h: Left(t, z, left, p)) -> M.Both(T.Le(left, Ends(t, left)), T.Le(1n, Ends(t, left))):
  match t:
    case False{}:
      (o, b) = h
      (A.le_refl(left), o)
    case True{}:
      (pred_one(left, calm_ends(z, A.pred(left), p, low, e, h)), {==})

def begun(z: Brew, +x: U32, +b: T.Below(x, brim(z, soon(z)))) -> Left(by_tick(z), z, span(z), x):
  match z:
    case Oil{}:
      ({==}, C.zero_least(x))
    case Even{}:
      ({==}, C.zero_least(x))

law wound_over:
  for +z: Brew
  for +left: Nat
  for +p: U32
  for +w: Wound(z, left, p)
  for +e: M.No(U32.is_lt(stepped(z, p), full(z)))
  M.Both(M.Both(T.Le(left, Ends(by_tick(z), left)), T.Le(1n, Ends(by_tick(z), left))), Wound(z, span(z), cut(z, (stepped(z, p) - full(z) : U32))))

def fresh_in(+z: Brew, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z)))) -> T.Below(cut(z, (stepped(z, p) - full(z) : U32)), brim(z, soon(z))):
  T.below_trans(cut(z, (stepped(z, p) - full(z) : U32)), (stepped(z, p) - full(z) : U32), brim(z, soon(z)), cut_le(z, (stepped(z, p) - full(z) : U32)), wrapped(z, p, low, e))

def wound_over(z, left, p, w, e):
  (+low, h) = w
  +b = {fresh_in(z, p, low, e) : T.Below(cut(z, (stepped(z, p) - full(z) : U32)), brim(z, soon(z)))}
  (left_ends(by_tick(z), left, z, p, low, e, h), (T.lt_of(cut(z, (stepped(z, p) - full(z) : U32)), brim(z, soon(z)), full(z), b, fresh_low(z)), begun(z, cut(z, (stepped(z, p) - full(z) : U32)), b)))

def soon_some(z: Brew) -> T.Le(1n, soon(z)):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def fresh_go(j: Nat, +z: Brew, +p: U32, +low: T.Under(p, full(z)), +some: T.Le(1n, j), +e: {soon(z) == j : Nat}, +h: T.Below(p, brim(z, j))) -> M.Yes(U32.is_lt(stepped(z, p), full(z))):
  match j:
    case 0n:
      Empty.absurd(M.Yes(U32.is_lt(stepped(z, p), full(z))), M.clash(some))
    case 1n++i:
      T.second(T.Below(stepped(z, p), brim(z, i)), T.Under(stepped(z, p), full(z)), later(z, i, p, low, A.le_of_eq(1n+i, soon(z), Equal.sym(Nat, soon(z), 1n+i, e)), h))

# From no more than what is left over at the start, one tick never ends a craft.
def fresh_calm(+z: Brew, +p: U32, +low: T.Under(p, full(z)), +h: T.Below(p, brim(z, soon(z)))) -> M.Yes(U32.is_lt(stepped(z, p), full(z))):
  fresh_go(soon(z), z, p, low, soon_some(z), {==}, h)

# When a craft ends the progress falls.
law falls:
  for +z: Brew
  for +p: U32
  for +low: T.Under(p, full(z))
  for +e: M.No(U32.is_lt(stepped(z, p), full(z)))
  M.Yes(U32.is_lt(cut(z, (stepped(z, p) - full(z) : U32)), p))

def falls_if(b: Bool, +z: Brew, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z))), +eb: {U32.is_le(p, brim(z, soon(z))) == b : Bool}) -> M.Yes(U32.is_lt(cut(z, (stepped(z, p) - full(z) : U32)), p)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(U32.is_lt(cut(z, (stepped(z, p) - full(z) : U32)), p)), A.true_false(Equal.trans(Bool, True{}, U32.is_lt(stepped(z, p), full(z)), False{},
        Equal.sym(Bool, U32.is_lt(stepped(z, p), full(z)), True{}, fresh_calm(z, p, low, eb)), e)))
    case False{}:
      T.val_lt(cut(z, (stepped(z, p) - full(z) : U32)), p, A.le_trans(1n+T.val(cut(z, (stepped(z, p) - full(z) : U32))), 1n+T.val(brim(z, soon(z))), T.val(p),
        T.le_val(cut(z, (stepped(z, p) - full(z) : U32)), brim(z, soon(z)), fresh_in(z, p, low, e)), T.nle_val(p, brim(z, soon(z)), eb)))

def falls(z, p, low, e):
  falls_if(U32.is_le(p, brim(z, soon(z))), z, p, low, e, {==})

# The start: nothing done yet.
def wound_start(z: Brew) -> Wound(z, span(z), 0):
  match z:
    case Oil{}:
      ({==}, ({==}, {==}))
    case Even{}:
      ({==}, ({==}, {==}))

# ---- As the law sees a tick of work ----

# A full step from p to x.
def one_step(+z: Brew, +p: U32, +x: U32) -> Bool:
  U32.is_eq(x, M.lower(M.pick(U32.is_lt(stepped(z, p), full(z)), stepped(z, p), (stepped(z, p) - full(z) : U32)), whole(z)))
