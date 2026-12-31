import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The craft clock of a phase weaver in the game's 32-bit floats: 120 steps of
# 1f / 120, in units of 2^-30. A craft never takes fewer than 120 steps, and
# what is left over at its end never makes the next one shorter. Timing.bend has
# the same for the smelter's 40 steps. Written by explore/phase/gen_clock.py.

def Below(a: U32, b: U32) -> Data:
  T.Below(a, b)

# A whole craft.
def full() -> U32:
  1073741824

def step(p: U32) -> U32:
  M.rounded((p + 8947849 : U32))

# lim(r) for r = 1, .. 119: the most progress with which r more steps are needed
# before the one that ends the craft. lim(0) is 1073741823, just short of a craft.
def lims() -> +List<U32>:
  [1064793942, 1055846102, 1046898262, 1037950422, 1029002582, 1020054742, 1011106902, 1002159062,
    993211222, 984263382, 975315542, 966367702, 957419862, 948472022, 939524182, 930576342,
    921628502, 912680662, 903732822, 894784982, 885837142, 876889302, 867941462, 858993622,
    850045782, 841097942, 832150102, 823202262, 814254422, 805306582, 796358742, 787410902,
    778463062, 769515222, 760567382, 751619542, 742671702, 733723862, 724776022, 715828182,
    706880342, 697932502, 688984662, 680036822, 671088982, 662141142, 653193302, 644245462,
    635297622, 626349782, 617401942, 608454102, 599506262, 590558422, 581610582, 572662742,
    563714902, 554767062, 545819222, 536871382, 527923542, 518975686, 510027846, 501080006,
    492132166, 483184326, 474236486, 465288646, 456340806, 447392966, 438445126, 429497286,
    420549446, 411601606, 402653766, 393705926, 384758086, 375810246, 366862406, 357914566,
    348966726, 340018886, 331071046, 322123206, 313175366, 304227526, 295279686, 286331846,
    277384006, 268436166, 259488326, 250540478, 241592622, 232644766, 223696910, 214749054,
    205801198, 196853342, 187905486, 178957630, 170009774, 161061918, 152114062, 143166206,
    134218350, 125270494, 116322642, 107374794, 98426946, 89479098, 80531250, 71583402,
    62635554, 53687704, 44739856, 35792008, 26844160, 17896311, 8948461]

def sane(+x: U32) -> Bool:
  Bool.not(T.tall32(x)) && (U32.is_lt(x, 1073741824) && U32.is_lt((x + 8947849 : U32), 1073741824))

# Every entry, one step later, is at most the entry before it.
def climbs(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      sane(x) && (T.capped((x + 8947849 : U32), low) && climbs(rest, x))

def lim(r: Nat) -> U32:
  T.lim_at(r, 1073741823, lims())

def lims_climb() -> {climbs(lims(), 1073741823) == True{} : Bool}:
  {==}

def lim_climb(r: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(climbs(xs, low)), +fit: T.Le(1n+r, T.size_of(xs))) ->
    M.Both(M.Yes(sane(T.lim_at(1n+r, low, xs))), M.Yes(T.capped((T.lim_at(1n+r, low, xs) + 8947849 : U32), T.lim_at(r, low, xs)))):
  match r:
    case 0n:
      match xs:
        case Nil{}:
          Empty.absurd(M.Both(M.Yes(sane(low)), M.Yes(T.capped((low + 8947849 : U32), low))), M.clash(fit))
        case Con{+x, +rest}:
          (M.left(sane(x), T.capped((x + 8947849 : U32), low) && climbs(rest, x), ok),
            M.left(T.capped((x + 8947849 : U32), low), climbs(rest, x),
              M.right(sane(x), T.capped((x + 8947849 : U32), low) && climbs(rest, x), ok)))
    case 1n++p:
      match xs:
        case Nil{}:
          Empty.absurd(M.Both(M.Yes(sane(low)), M.Yes(T.capped((low + 8947849 : U32), low))), M.clash(fit))
        case Con{+x, +rest}:
          lim_climb(p, x, rest, M.right(T.capped((x + 8947849 : U32), low), climbs(rest, x),
            M.right(sane(x), T.capped((x + 8947849 : U32), low) && climbs(rest, x), ok)), fit)

def lim_sane(+r: Nat, +n: T.Le(1n+r, 119n)) -> M.Yes(sane(lim(1n+r))):
  T.first(M.Yes(sane(lim(1n+r))), M.Yes(T.capped((lim(1n+r) + 8947849 : U32), lim(r))), lim_climb(r, 1073741823, lims(), lims_climb(), n))

def lim_cap(+r: Nat, +n: T.Le(1n+r, 119n)) -> M.Yes(T.capped((lim(1n+r) + 8947849 : U32), lim(r))):
  T.second(M.Yes(sane(lim(1n+r))), M.Yes(T.capped((lim(1n+r) + 8947849 : U32), lim(r))), lim_climb(r, 1073741823, lims(), lims_climb(), n))

# At least r more steps are needed before the one that ends the craft.
def Ahead(+r: Nat, p: U32) -> Data:
  M.Both(T.Le(r, 119n), Below(p, lim(r)))

# ---- One step ----

def sane1(+x: U32, +s: M.Yes(sane(x))) -> M.No(T.tall32(x)):
  T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_lt(x, 1073741824) && U32.is_lt((x + 8947849 : U32), 1073741824), s))

def sane2(+x: U32, +s: M.Yes(sane(x))) -> T.Under(x, 1073741824):
  M.left(U32.is_lt(x, 1073741824), U32.is_lt((x + 8947849 : U32), 1073741824),
    M.right(Bool.not(T.tall32(x)), U32.is_lt(x, 1073741824) && U32.is_lt((x + 8947849 : U32), 1073741824), s))

def sane3(+x: U32, +s: M.Yes(sane(x))) -> T.Under((x + 8947849 : U32), 1073741824):
  M.right(U32.is_lt(x, 1073741824), U32.is_lt((x + 8947849 : U32), 1073741824),
    M.right(Bool.not(T.tall32(x)), U32.is_lt(x, 1073741824) && U32.is_lt((x + 8947849 : U32), 1073741824), s))

def tick_to(+p: U32, +x: U32, +L: U32, +s: M.Yes(sane(x)), +le: Below(p, x), +ok: M.Yes(T.capped((x + 8947849 : U32), L))) ->
    Below(step(p), L):
  +qy = T.shift_le(p, x, 8947849, sane1(x, s), {==}, le)
  T.rounded_under((p + 8947849 : U32), (x + 8947849 : U32), L, qy, T.lt_of((p + 8947849 : U32), (x + 8947849 : U32), 1073741824, qy, sane3(x, s)), ok)

# ---- The step that ends a craft ----

def high_no(+s: U32, +lo: U32, +hi: U32, +no: M.No(U32.is_lt(s, hi)), +c: Below(lo, hi), b: Bool, e: {U32.is_lt(s, lo) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(hi), T.val(s), A.le_trans(1n+T.val(s), T.val(lo), T.val(hi), T.lt_val(s, lo, e), T.le_val(lo, hi, c)), T.nlt_val(s, hi, no)))

def near64(+s: U32, +t: U32, +ts: M.No(T.tall32(s)), +tt: M.No(T.tall32(t)), +le: Below(s, t), +x: U32, +h: Below(((t + 64 : U32) .&. U32{T.high(32n, 7n)} : U32), x)) -> Below(M.nearest(s, 64), x):
  T.val_le(M.nearest(s, 64), x, A.le_trans(T.val(M.nearest(s, 64)), T.val(((t + 64 : U32) .&. U32{T.high(32n, 7n)} : U32)), T.val(x),
    T.near_hi(s, 64, 7n, U32.is_zero((s .&. (64 + 64 : U32) : U32)), t, ts, tt, {==}, {==}, {==}, {==}, le),
    T.le_val(((t + 64 : U32) .&. U32{T.high(32n, 7n)} : U32), x, h)))

# s: the sum before rounding, from a whole craft up to one step more.
def big_round(+s: U32, +le: Below(s, 1082689672), +no: M.No(U32.is_lt(s, 1073741824))) -> Below(M.rounded(s), 1082689664):
  %Equal.sym(Bool, U32.is_lt(s, 16777216), False{}, high_no(s, 16777216, 1073741824, no, {==}, U32.is_lt(s, 16777216), {==})) : Below(M.rounded.if(s, _), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 33554432), False{}, high_no(s, 33554432, 1073741824, no, {==}, U32.is_lt(s, 33554432), {==})) : Below(M.rounded.go(7n, s, 1, _), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 67108864), False{}, high_no(s, 67108864, 1073741824, no, {==}, U32.is_lt(s, 67108864), {==})) : Below(M.rounded.go(6n, s, 2, _), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 134217728), False{}, high_no(s, 134217728, 1073741824, no, {==}, U32.is_lt(s, 134217728), {==})) : Below(M.rounded.go(5n, s, 4, _), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 268435456), False{}, high_no(s, 268435456, 1073741824, no, {==}, U32.is_lt(s, 268435456), {==})) : Below(M.rounded.go(4n, s, 8, _), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 536870912), False{}, high_no(s, 536870912, 1073741824, no, {==}, U32.is_lt(s, 536870912), {==})) : Below(M.rounded.go(3n, s, 16, _), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, high_no(s, 1073741824, 1073741824, no, {==}, U32.is_lt(s, 1073741824), {==})) : Below(M.rounded.go(2n, s, 32, _), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, no) : Below(M.rounded.go(1n, s, 64, U32.is_lt(s, (32 * 67108864 : U32))), 1082689664)
  %Equal.sym(Bool, U32.is_lt(s, 2147483648), True{}, T.lt_of(s, 1082689672, 2147483648, le, {==})) : Below(M.rounded.go(1n, s, 64, _), 1082689664)
  near64(s, 1082689672, T.small(s, 1082689672, le, {==}), {==}, le, 1082689664, {==})

def any_round(b: Bool, +s: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +le: Below(s, 1082689672)) -> Below(M.rounded(s), 1082689664):
  match b:
    case True{}:
      T.rounded_under(s, 1073741823, 1082689664, T.lt_down(s, 1073741824, e), e, {==})
    case False{}:
      big_round(s, le, e)

# ---- The clock ----

# A step that doesn't end the craft.
def turn_on(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.Yes(U32.is_lt(step(p), 1073741824))) -> Ahead(A.pred(r), step(p)):
  match r:
    case 0n:
      ({==}, T.lt_down(step(p), 1073741824, e))
    case 1n++q:
      +le = T.second(T.Le(1n+q, 119n), Below(p, lim(1n+q)), a)
      +n = T.first(T.Le(1n+q, 119n), Below(p, lim(1n+q)), a)
      (A.le_trans(q, 1n+q, 119n, A.le_succ(q), n), tick_to(p, lim(1n+q), lim(q), lim_sane(q, n), le, lim_cap(q, n)))

def lim_under(r: Nat, +n: T.Le(r, 119n)) -> T.Under(lim(r), 1073741824):
  match r:
    case 0n:
      {==}
    case 1n++q:
      sane2(lim(1n+q), lim_sane(q, n))

# The step that ends it: only at r = 0, and the next craft needs 119 first.
def turn_over(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.No(U32.is_lt(step(p), 1073741824))) ->
    M.Both({r == 0n : Nat}, Ahead(119n, (step(p) - 1073741824 : U32))):
  match r:
    case 0n:
      +le = T.second(T.Le(0n, 119n), Below(p, 1073741823), a)
      +big = {any_round(U32.is_lt((p + 8947849 : U32), 1073741824), (p + 8947849 : U32), {==}, T.shift_le(p, 1073741823, 8947849, {==}, {==}, le)) : Below(step(p), 1082689664)}
      ({==}, ({==}, T.below_trans((step(p) - 1073741824 : U32), 8947840, lim(119n), T.drop_le(step(p), 1073741824, 8947840, {==}, {==}, big, e), {==})))
    case 1n++q:
      +le = T.second(T.Le(1n+q, 119n), Below(p, lim(1n+q)), a)
      +n = T.first(T.Le(1n+q, 119n), Below(p, lim(1n+q)), a)
      Empty.absurd(M.Both({1n+q == 0n : Nat}, Ahead(119n, (step(p) - 1073741824 : U32))),
        T.lt_false(step(p), 1073741824, lim(q), tick_to(p, lim(1n+q), lim(q), lim_sane(q, n), le, lim_cap(q, n)), lim_under(q, A.le_trans(q, 1n+q, 119n, A.le_succ(q), n)), e))
