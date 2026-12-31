import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The craft clock of a surge smelter in the game's 32-bit floats: 75 steps of
# 1f / 75, in units of 2^-29. A craft never takes fewer than 75 steps, and
# what is left over at its end never makes the next one shorter. Timing.bend has
# the same for the silicon smelter's 40 steps. Written by explore/surge/gen/gen_clock.py.

def Below(a: U32, b: U32) -> Data:
  T.Below(a, b)

# A whole craft.
def full() -> U32:
  536870912

def step(p: U32) -> U32:
  M.rounded((p + 7158279 : U32))

# lim(r) for r = 1, .. 74: the most progress with which r more steps are needed
# before the one that ends the craft. lim(0) is 536870911, just short of a craft.
def lims() -> +List<U32>:
  [529712616, 522554344, 515396072, 508237800, 501079528, 493921256, 486762984, 479604712,
    472446440, 465288168, 458129896, 450971624, 443813352, 436655080, 429496808, 422338536,
    415180264, 408021992, 400863720, 393705448, 386547176, 379388904, 372230632, 365072360,
    357914088, 350755816, 343597544, 336439272, 329281000, 322122728, 314964456, 307806184,
    300647912, 293489640, 286331368, 279173096, 272014824, 264856552, 257698272, 250540000,
    243381728, 236223456, 229065184, 221906912, 214748640, 207590368, 200432096, 193273824,
    186115552, 178957280, 171799008, 164640736, 157482464, 150324192, 143165920, 136007648,
    128849376, 121691100, 114532820, 107374540, 100216260, 93057980, 85899700, 78741420,
    71583140, 64424860, 57266582, 50108302, 42950022, 35791742, 28633462, 21475183,
    14316903, 7158624]

def sane(+x: U32) -> Bool:
  Bool.not(T.tall32(x)) && (U32.is_lt(x, 536870912) && U32.is_lt((x + 7158279 : U32), 536870912))

# Every entry, one step later, is at most the entry before it.
def climbs(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      sane(x) && (T.capped((x + 7158279 : U32), low) && climbs(rest, x))

def lim(r: Nat) -> U32:
  T.lim_at(r, 536870911, lims())

def lims_climb() -> {climbs(lims(), 536870911) == True{} : Bool}:
  {==}

def lim_climb(r: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(climbs(xs, low)), +fit: T.Le(1n+r, T.size_of(xs))) ->
    M.Both(M.Yes(sane(T.lim_at(1n+r, low, xs))), M.Yes(T.capped((T.lim_at(1n+r, low, xs) + 7158279 : U32), T.lim_at(r, low, xs)))):
  match r:
    case 0n:
      match xs:
        case Nil{}:
          Empty.absurd(M.Both(M.Yes(sane(low)), M.Yes(T.capped((low + 7158279 : U32), low))), M.clash(fit))
        case Con{+x, +rest}:
          (M.left(sane(x), T.capped((x + 7158279 : U32), low) && climbs(rest, x), ok),
            M.left(T.capped((x + 7158279 : U32), low), climbs(rest, x),
              M.right(sane(x), T.capped((x + 7158279 : U32), low) && climbs(rest, x), ok)))
    case 1n++p:
      match xs:
        case Nil{}:
          Empty.absurd(M.Both(M.Yes(sane(low)), M.Yes(T.capped((low + 7158279 : U32), low))), M.clash(fit))
        case Con{+x, +rest}:
          lim_climb(p, x, rest, M.right(T.capped((x + 7158279 : U32), low), climbs(rest, x),
            M.right(sane(x), T.capped((x + 7158279 : U32), low) && climbs(rest, x), ok)), fit)

def lim_sane(+r: Nat, +n: T.Le(1n+r, 74n)) -> M.Yes(sane(lim(1n+r))):
  T.first(M.Yes(sane(lim(1n+r))), M.Yes(T.capped((lim(1n+r) + 7158279 : U32), lim(r))), lim_climb(r, 536870911, lims(), lims_climb(), n))

def lim_cap(+r: Nat, +n: T.Le(1n+r, 74n)) -> M.Yes(T.capped((lim(1n+r) + 7158279 : U32), lim(r))):
  T.second(M.Yes(sane(lim(1n+r))), M.Yes(T.capped((lim(1n+r) + 7158279 : U32), lim(r))), lim_climb(r, 536870911, lims(), lims_climb(), n))

# At least r more steps are needed before the one that ends the craft.
def Ahead(+r: Nat, p: U32) -> Data:
  M.Both(T.Le(r, 74n), Below(p, lim(r)))

# ---- One step ----

def sane1(+x: U32, +s: M.Yes(sane(x))) -> M.No(T.tall32(x)):
  T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_lt(x, 536870912) && U32.is_lt((x + 7158279 : U32), 536870912), s))

def sane2(+x: U32, +s: M.Yes(sane(x))) -> T.Under(x, 536870912):
  M.left(U32.is_lt(x, 536870912), U32.is_lt((x + 7158279 : U32), 536870912),
    M.right(Bool.not(T.tall32(x)), U32.is_lt(x, 536870912) && U32.is_lt((x + 7158279 : U32), 536870912), s))

def sane3(+x: U32, +s: M.Yes(sane(x))) -> T.Under((x + 7158279 : U32), 536870912):
  M.right(U32.is_lt(x, 536870912), U32.is_lt((x + 7158279 : U32), 536870912),
    M.right(Bool.not(T.tall32(x)), U32.is_lt(x, 536870912) && U32.is_lt((x + 7158279 : U32), 536870912), s))

def tick_to(+p: U32, +x: U32, +L: U32, +s: M.Yes(sane(x)), +le: Below(p, x), +ok: M.Yes(T.capped((x + 7158279 : U32), L))) ->
    Below(step(p), L):
  +qy = T.shift_le(p, x, 7158279, sane1(x, s), {==}, le)
  T.rounded_under((p + 7158279 : U32), (x + 7158279 : U32), L, qy, T.lt_of((p + 7158279 : U32), 536870911, 1073741824, T.lt_down((p + 7158279 : U32), 536870912, T.lt_of((p + 7158279 : U32), (x + 7158279 : U32), 536870912, qy, sane3(x, s))), {==}), ok)

# ---- The step that ends a craft ----

def high_no(+s: U32, +lo: U32, +hi: U32, +no: M.No(U32.is_lt(s, hi)), +c: Below(lo, hi), b: Bool, e: {U32.is_lt(s, lo) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(hi), T.val(s), A.le_trans(1n+T.val(s), T.val(lo), T.val(hi), T.lt_val(s, lo, e), T.le_val(lo, hi, c)), T.nlt_val(s, hi, no)))

def near64(+s: U32, +t: U32, +ts: M.No(T.tall32(s)), +tt: M.No(T.tall32(t)), +le: Below(s, t), +x: U32, +h: Below(((t + 32 : U32) .&. U32{T.high(32n, 6n)} : U32), x)) -> Below(M.nearest(s, 32), x):
  T.val_le(M.nearest(s, 32), x, A.le_trans(T.val(M.nearest(s, 32)), T.val(((t + 32 : U32) .&. U32{T.high(32n, 6n)} : U32)), T.val(x),
    T.near_hi(s, 32, 6n, U32.is_zero((s .&. (32 + 32 : U32) : U32)), t, ts, tt, {==}, {==}, {==}, {==}, le),
    T.le_val(((t + 32 : U32) .&. U32{T.high(32n, 6n)} : U32), x, h)))

# s: the sum before rounding, from a whole craft up to one step more.
def big_round(+s: U32, +le: Below(s, 544029190), +no: M.No(U32.is_lt(s, 536870912))) -> Below(M.rounded(s), 544029184):
  %Equal.sym(Bool, U32.is_lt(s, 16777216), False{}, high_no(s, 16777216, 536870912, no, {==}, U32.is_lt(s, 16777216), {==})) : Below(M.rounded.if(s, _), 544029184)
  %Equal.sym(Bool, U32.is_lt(s, 33554432), False{}, high_no(s, 33554432, 536870912, no, {==}, U32.is_lt(s, 33554432), {==})) : Below(M.rounded.go(7n, s, 1, _), 544029184)
  %Equal.sym(Bool, U32.is_lt(s, 67108864), False{}, high_no(s, 67108864, 536870912, no, {==}, U32.is_lt(s, 67108864), {==})) : Below(M.rounded.go(6n, s, 2, _), 544029184)
  %Equal.sym(Bool, U32.is_lt(s, 134217728), False{}, high_no(s, 134217728, 536870912, no, {==}, U32.is_lt(s, 134217728), {==})) : Below(M.rounded.go(5n, s, 4, _), 544029184)
  %Equal.sym(Bool, U32.is_lt(s, 268435456), False{}, high_no(s, 268435456, 536870912, no, {==}, U32.is_lt(s, 268435456), {==})) : Below(M.rounded.go(4n, s, 8, _), 544029184)
  %Equal.sym(Bool, U32.is_lt(s, 536870912), False{}, high_no(s, 536870912, 536870912, no, {==}, U32.is_lt(s, 536870912), {==})) : Below(M.rounded.go(3n, s, 16, _), 544029184)
  %Equal.sym(Bool, U32.is_lt(s, 1073741824), True{}, T.lt_of(s, 544029190, 1073741824, le, {==})) : Below(M.rounded.go(2n, s, 32, _), 544029184)
  near64(s, 544029190, T.small(s, 544029190, le, {==}), {==}, le, 544029184, {==})

def any_round(b: Bool, +s: U32, +e: {U32.is_lt(s, 536870912) == b : Bool}, +le: Below(s, 544029190)) -> Below(M.rounded(s), 544029184):
  match b:
    case True{}:
      T.rounded_under(s, 536870911, 544029184, T.lt_down(s, 536870912, e), T.lt_of(s, 536870911, 1073741824, T.lt_down(s, 536870912, e), {==}), {==})
    case False{}:
      big_round(s, le, e)

# ---- The clock ----

# A step that doesn't end the craft.
def turn_on(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.Yes(U32.is_lt(step(p), 536870912))) -> Ahead(A.pred(r), step(p)):
  match r:
    case 0n:
      ({==}, T.lt_down(step(p), 536870912, e))
    case 1n++q:
      +le = T.second(T.Le(1n+q, 74n), Below(p, lim(1n+q)), a)
      +n = T.first(T.Le(1n+q, 74n), Below(p, lim(1n+q)), a)
      (A.le_trans(q, 1n+q, 74n, A.le_succ(q), n), tick_to(p, lim(1n+q), lim(q), lim_sane(q, n), le, lim_cap(q, n)))

def lim_under(r: Nat, +n: T.Le(r, 74n)) -> T.Under(lim(r), 536870912):
  match r:
    case 0n:
      {==}
    case 1n++q:
      sane2(lim(1n+q), lim_sane(q, n))

# The step that ends it: only at r = 0, and the next craft needs 74 first.
def turn_over(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.No(U32.is_lt(step(p), 536870912))) ->
    M.Both({r == 0n : Nat}, Ahead(74n, (step(p) - 536870912 : U32))):
  match r:
    case 0n:
      +le = T.second(T.Le(0n, 74n), Below(p, 536870911), a)
      +big = {any_round(U32.is_lt((p + 7158279 : U32), 536870912), (p + 7158279 : U32), {==}, T.shift_le(p, 536870911, 7158279, {==}, {==}, le)) : Below(step(p), 544029184)}
      ({==}, ({==}, T.below_trans((step(p) - 536870912 : U32), 7158272, lim(74n), T.drop_le(step(p), 536870912, 7158272, {==}, {==}, big, e), {==})))
    case 1n++q:
      +le = T.second(T.Le(1n+q, 74n), Below(p, lim(1n+q)), a)
      +n = T.first(T.Le(1n+q, 74n), Below(p, lim(1n+q)), a)
      Empty.absurd(M.Both({1n+q == 0n : Nat}, Ahead(74n, (step(p) - 536870912 : U32))),
        T.lt_false(step(p), 536870912, lim(q), tick_to(p, lim(1n+q), lim(q), lim_sane(q, n), le, lim_cap(q, n)), lim_under(q, A.le_trans(q, 1n+q, 74n, A.le_succ(q), n)), e))
