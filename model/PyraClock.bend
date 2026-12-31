import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The craft clock of a pyratite mixer in the game's 32-bit floats: 80 steps of
# 1f / 80, in units of 2^-30. A craft never takes fewer than 80 steps, and
# what is left over at its end never makes the next one shorter. Timing.bend has
# the same for the smelter's 40 steps. Written by explore/pyratite/gen_clock.py.

def Below(a: U32, b: U32) -> Data:
  T.Below(a, b)

# A whole craft.
def full() -> U32:
  1073741824

def step(p: U32) -> U32:
  M.rounded((p + 13421773 : U32))

# lim(r) for r = 1, .. 79: the most progress with which r more steps are needed
# before the one that ends the craft. lim(0) is 1073741823, just short of a craft.
def lims() -> +List<U32>:
  [1060320018, 1046898258, 1033476498, 1020054738, 1006632978, 993211218, 979789458, 966367698,
    952945938, 939524178, 926102418, 912680658, 899258898, 885837138, 872415378, 858993618,
    845571858, 832150098, 818728338, 805306578, 791884818, 778463058, 765041298, 751619538,
    738197778, 724776018, 711354258, 697932498, 684510738, 671088978, 657667218, 644245458,
    630823698, 617401938, 603980178, 590558418, 577136658, 563714898, 550293138, 536871378,
    523449618, 510027842, 496606082, 483184322, 469762562, 456340802, 442919042, 429497282,
    416075522, 402653762, 389232002, 375810242, 362388482, 348966722, 335544962, 322123202,
    308701442, 295279682, 281857922, 268436162, 255014402, 241592634, 228170858, 214749082,
    201327306, 187905530, 174483754, 161061978, 147640202, 134218426, 120796650, 107374878,
    93953102, 80531326, 67109550, 53687774, 40266000, 26844228, 13422455]

def sane(+x: U32) -> Bool:
  Bool.not(T.tall32(x)) && (U32.is_lt(x, 1073741824) && U32.is_lt((x + 13421773 : U32), 1073741824))

# Every entry, one step later, is at most the entry before it.
def climbs(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      sane(x) && (T.capped((x + 13421773 : U32), low) && climbs(rest, x))

def lim(r: Nat) -> U32:
  T.lim_at(r, 1073741823, lims())

def lims_climb() -> {climbs(lims(), 1073741823) == True{} : Bool}:
  {==}

def lim_climb(r: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(climbs(xs, low)), +fit: T.Le(1n+r, T.size_of(xs))) ->
    M.Both(M.Yes(sane(T.lim_at(1n+r, low, xs))), M.Yes(T.capped((T.lim_at(1n+r, low, xs) + 13421773 : U32), T.lim_at(r, low, xs)))):
  match r:
    case 0n:
      match xs:
        case Nil{}:
          Empty.absurd(M.Both(M.Yes(sane(low)), M.Yes(T.capped((low + 13421773 : U32), low))), M.clash(fit))
        case Con{+x, +rest}:
          (M.left(sane(x), T.capped((x + 13421773 : U32), low) && climbs(rest, x), ok),
            M.left(T.capped((x + 13421773 : U32), low), climbs(rest, x),
              M.right(sane(x), T.capped((x + 13421773 : U32), low) && climbs(rest, x), ok)))
    case 1n++p:
      match xs:
        case Nil{}:
          Empty.absurd(M.Both(M.Yes(sane(low)), M.Yes(T.capped((low + 13421773 : U32), low))), M.clash(fit))
        case Con{+x, +rest}:
          lim_climb(p, x, rest, M.right(T.capped((x + 13421773 : U32), low), climbs(rest, x),
            M.right(sane(x), T.capped((x + 13421773 : U32), low) && climbs(rest, x), ok)), fit)

def lim_sane(+r: Nat, +n: T.Le(1n+r, 79n)) -> M.Yes(sane(lim(1n+r))):
  T.first(M.Yes(sane(lim(1n+r))), M.Yes(T.capped((lim(1n+r) + 13421773 : U32), lim(r))), lim_climb(r, 1073741823, lims(), lims_climb(), n))

def lim_cap(+r: Nat, +n: T.Le(1n+r, 79n)) -> M.Yes(T.capped((lim(1n+r) + 13421773 : U32), lim(r))):
  T.second(M.Yes(sane(lim(1n+r))), M.Yes(T.capped((lim(1n+r) + 13421773 : U32), lim(r))), lim_climb(r, 1073741823, lims(), lims_climb(), n))

# At least r more steps are needed before the one that ends the craft.
def Ahead(+r: Nat, p: U32) -> Data:
  M.Both(T.Le(r, 79n), Below(p, lim(r)))

# ---- One step ----

def sane1(+x: U32, +s: M.Yes(sane(x))) -> M.No(T.tall32(x)):
  T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_lt(x, 1073741824) && U32.is_lt((x + 13421773 : U32), 1073741824), s))

def sane2(+x: U32, +s: M.Yes(sane(x))) -> T.Under(x, 1073741824):
  M.left(U32.is_lt(x, 1073741824), U32.is_lt((x + 13421773 : U32), 1073741824),
    M.right(Bool.not(T.tall32(x)), U32.is_lt(x, 1073741824) && U32.is_lt((x + 13421773 : U32), 1073741824), s))

def sane3(+x: U32, +s: M.Yes(sane(x))) -> T.Under((x + 13421773 : U32), 1073741824):
  M.right(U32.is_lt(x, 1073741824), U32.is_lt((x + 13421773 : U32), 1073741824),
    M.right(Bool.not(T.tall32(x)), U32.is_lt(x, 1073741824) && U32.is_lt((x + 13421773 : U32), 1073741824), s))

def tick_to(+p: U32, +x: U32, +L: U32, +s: M.Yes(sane(x)), +le: Below(p, x), +ok: M.Yes(T.capped((x + 13421773 : U32), L))) ->
    Below(step(p), L):
  +qy = T.shift_le(p, x, 13421773, sane1(x, s), {==}, le)
  T.rounded_under((p + 13421773 : U32), (x + 13421773 : U32), L, qy, T.lt_of((p + 13421773 : U32), (x + 13421773 : U32), 1073741824, qy, sane3(x, s)), ok)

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
def big_round(+s: U32, +le: Below(s, 1087163596), +no: M.No(U32.is_lt(s, 1073741824))) -> Below(M.rounded(s), 1087163648):
  %Equal.sym(Bool, U32.is_lt(s, 16777216), False{}, high_no(s, 16777216, 1073741824, no, {==}, U32.is_lt(s, 16777216), {==})) : Below(M.rounded.if(s, _), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 33554432), False{}, high_no(s, 33554432, 1073741824, no, {==}, U32.is_lt(s, 33554432), {==})) : Below(M.rounded.go(7n, s, 1, _), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 67108864), False{}, high_no(s, 67108864, 1073741824, no, {==}, U32.is_lt(s, 67108864), {==})) : Below(M.rounded.go(6n, s, 2, _), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 134217728), False{}, high_no(s, 134217728, 1073741824, no, {==}, U32.is_lt(s, 134217728), {==})) : Below(M.rounded.go(5n, s, 4, _), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 268435456), False{}, high_no(s, 268435456, 1073741824, no, {==}, U32.is_lt(s, 268435456), {==})) : Below(M.rounded.go(4n, s, 8, _), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 536870912), False{}, high_no(s, 536870912, 1073741824, no, {==}, U32.is_lt(s, 536870912), {==})) : Below(M.rounded.go(3n, s, 16, _), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, high_no(s, 1073741824, 1073741824, no, {==}, U32.is_lt(s, 1073741824), {==})) : Below(M.rounded.go(2n, s, 32, _), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, no) : Below(M.rounded.go(1n, s, 64, U32.is_lt(s, (32 * 67108864 : U32))), 1087163648)
  %Equal.sym(Bool, U32.is_lt(s, 2147483648), True{}, T.lt_of(s, 1087163596, 2147483648, le, {==})) : Below(M.rounded.go(1n, s, 64, _), 1087163648)
  near64(s, 1087163596, T.small(s, 1087163596, le, {==}), {==}, le, 1087163648, {==})

def any_round(b: Bool, +s: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +le: Below(s, 1087163596)) -> Below(M.rounded(s), 1087163648):
  match b:
    case True{}:
      T.rounded_under(s, 1073741823, 1087163648, T.lt_down(s, 1073741824, e), e, {==})
    case False{}:
      big_round(s, le, e)

# ---- The clock ----

# A step that doesn't end the craft.
def turn_on(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.Yes(U32.is_lt(step(p), 1073741824))) -> Ahead(A.pred(r), step(p)):
  match r:
    case 0n:
      ({==}, T.lt_down(step(p), 1073741824, e))
    case 1n++q:
      +le = T.second(T.Le(1n+q, 79n), Below(p, lim(1n+q)), a)
      +n = T.first(T.Le(1n+q, 79n), Below(p, lim(1n+q)), a)
      (A.le_trans(q, 1n+q, 79n, A.le_succ(q), n), tick_to(p, lim(1n+q), lim(q), lim_sane(q, n), le, lim_cap(q, n)))

def lim_under(r: Nat, +n: T.Le(r, 79n)) -> T.Under(lim(r), 1073741824):
  match r:
    case 0n:
      {==}
    case 1n++q:
      sane2(lim(1n+q), lim_sane(q, n))

# The step that ends it: only at r = 0, and the next craft needs 79 first.
def turn_over(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.No(U32.is_lt(step(p), 1073741824))) ->
    M.Both({r == 0n : Nat}, Ahead(79n, (step(p) - 1073741824 : U32))):
  match r:
    case 0n:
      +le = T.second(T.Le(0n, 79n), Below(p, 1073741823), a)
      +big = {any_round(U32.is_lt((p + 13421773 : U32), 1073741824), (p + 13421773 : U32), {==}, T.shift_le(p, 1073741823, 13421773, {==}, {==}, le)) : Below(step(p), 1087163648)}
      ({==}, ({==}, T.below_trans((step(p) - 1073741824 : U32), 13421824, lim(79n), T.drop_le(step(p), 1073741824, 13421824, {==}, {==}, big, e), {==})))
    case 1n++q:
      +le = T.second(T.Le(1n+q, 79n), Below(p, lim(1n+q)), a)
      +n = T.first(T.Le(1n+q, 79n), Below(p, lim(1n+q)), a)
      Empty.absurd(M.Both({1n+q == 0n : Nat}, Ahead(79n, (step(p) - 1073741824 : U32))),
        T.lt_false(step(p), 1073741824, lim(q), tick_to(p, lim(1n+q), lim(q), lim_sane(q, n), le, lim_cap(q, n)), lim_under(q, A.le_trans(q, 1n+q, 79n, A.le_succ(q), n)), e))
