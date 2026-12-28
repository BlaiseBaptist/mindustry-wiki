import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Supply.bend as Supply
import ./Timing.bend as T

# How much silicon a print can hand out, for every block, timing and luck.
#
# One budget is followed through a tick. It weighs every item in the print,
# what has left, and the turns the smelters still have in this tick. No block
# raises it, and the feeds raise it by exactly what they bring. The weights
# are chosen five ways (Weight):
#   OfCoal, OfSand   coal or sand, inside silicon too: 1 coal and 2 sand each;
#   OfSilicon        40 for each silicon, and how far each smelter's craft is,
#                    0 to 39, which one powered update moves by at most 1;
#   OfBad            smelters whose progress is past a full craft: there are none;
#   OfTurn           turns of powered smelters, used and unused: at most one
#                    each per tick.

def U32_lt_no(b: Bool, +a: U32, +c: U32, e: {U32.is_lt(a, c) == b : Bool}, h: T.Le(1n+T.val(a), T.val(c))) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), T.apart(T.val(c), T.val(a), h, T.nlt_val(a, c, e)))

def U32_lt(+a: U32, +c: U32, h: T.Le(1n+T.val(a), T.val(c))) -> T.Under(a, c):
  U32_lt_no(U32.is_lt(a, c), a, c, {==}, h)

# ---- How far a craft is ----

def unit_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      1

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      M.one()
    case M.Nominal{}:
      40

# What a craft leaves over is at most this.
def rest_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      0

# The most progress a smelter can have 0, 1, .. 38 updates after a craft. Each
# is the one before, an update later, rounded as the game's floats are; leaps
# checks that they are at least that. Written out, because the kernel would
# compute the nested roundings many times over.
def marks(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [13421773, 26843546, 40265320, 53687092, 67108864, 80530640, 93952416, 107374192, 120795968, 134217744,
        147639520, 161061296, 174483072, 187904848, 201326624, 214748400, 228170176, 241591952, 255013728, 268435488,
        281857248, 295279008, 308700768, 322122528, 335544288, 348966048, 362387808, 375809568, 389231328, 402653088,
        416074848, 429496608, 442918368, 456340128, 469761888, 483183648, 496605408, 510027168, 523448928]
    case M.Nominal{}:
      [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
        30, 31, 32, 33, 34, 35, 36, 37, 38]

# How many marks p is past.
def past(ms: +List<U32>, +p: U32) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{m, r}:
      Nat.add(M.ones(U32.is_lt(m, p)), past(r, p))

def Fine(+t: M.Timing, p: U32) -> Data:
  M.Yes(U32.is_lt(p, full_of(t)))

def ones_if(+a: Bool, +b: Bool, h: M.Yes(a) -> M.Yes(b)) -> T.Le(M.ones(a), M.ones(b)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(h({==})))
    case False{} b:
      A.zero_le(M.ones(b))

def lt_below(+a: U32, +b: U32, +c: U32, x: T.Under(a, b), y: T.Below(b, c)) -> T.Under(a, c):
  U32_lt(a, c, A.le_trans(1n+T.val(a), T.val(b), T.val(c), T.lt_val(a, b, x), T.le_val(b, c, y)))

def below_lt(+a: U32, +b: U32, +c: U32, x: T.Below(a, b), y: T.Under(b, c)) -> T.Under(a, c):
  U32_lt(a, c, A.le_trans(1n+T.val(a), 1n+T.val(b), T.val(c), T.le_val(a, b, x), T.lt_val(b, c, y)))

def past_mono(ms: +List<U32>, +p: U32, +q: U32, +le: T.Below(p, q)) -> T.Le(past(ms, p), past(ms, q)):
  match ms:
    case Nil{}:
      {==}
    case Con{+m, +r}:
      A.add_le_add(M.ones(U32.is_lt(m, p)), M.ones(U32.is_lt(m, q)), past(r, p), past(r, q),
        ones_if(U32.is_lt(m, p), U32.is_lt(m, q), e => lt_below(m, p, q, e, le)), past_mono(r, p, q, le))

# Whatever is at most m is at most n an update later: a finite check.
def leap(+m: U32, +n: U32, +g: U32) -> Bool:
  Bool.not(T.tall32(m)) && (Bool.not(T.tall32(g)) && (U32.is_lt((m + g : U32), 1073741824) && T.capped((m + g : U32), n)))

def leap_ok(+m: U32, +n: U32, +g: U32, +p: U32, +ok: M.Yes(leap(m, n, g)), +le: T.Below(p, m)) ->
    T.Below(M.rounded((p + g : U32)), n):
  +a = {Bool.not(T.tall32(m)) : Bool}
  +b = {Bool.not(T.tall32(g)) : Bool}
  +c = {U32.is_lt((m + g : U32), 1073741824) : Bool}
  +d = {T.capped((m + g : U32), n) : Bool}
  +r1 = {M.right(a, b && (c && d), ok) : M.Yes(b && (c && d))}
  +r2 = {M.right(b, c && d, r1) : M.Yes(c && d)}
  +up = T.shift_le(p, m, g, T.not_no(T.tall32(m), M.left(a, b && (c && d), ok)),
    T.not_no(T.tall32(g), M.left(b, c && d, r1)), le)
  T.rounded_under((p + g : U32), (m + g : U32), n, up,
    below_lt((p + g : U32), (m + g : U32), 1073741824, up, M.left(c, d, r2)), M.right(c, d, r2))

def swapped(b: Bool, +p: U32, +m: U32, e: {U32.is_lt(m, p) == b : Bool}, no: T.Below(p, m) -> Empty) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), no(T.val_le(p, m, T.nlt_val(m, p, e))))

def crossed(+q: U32, +n: U32, x: T.Under(n, q), y: T.Below(q, n)) -> Empty:
  T.apart(T.val(q), T.val(n), T.lt_val(n, q, x), T.le_val(q, n, y))

# Past n now, so past m before.
def leap_back(+m: U32, +n: U32, +g: U32, +p: U32, +ok: M.Yes(leap(m, n, g)),
  +e: M.Yes(U32.is_lt(n, M.rounded((p + g : U32))))) -> M.Yes(U32.is_lt(m, p)):
  swapped(U32.is_lt(m, p), p, m, {==}, le => crossed(M.rounded((p + g : U32)), n, e, leap_ok(m, n, g, p, ok, le)))

def leaps(ms: +List<U32>, +m: U32, +g: U32) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{+n, r}:
      leap(m, n, g) && leaps(r, n, g)

def leaps_ok(ms: +List<U32>, +m: U32, +g: U32, +p: U32, +ok: M.Yes(leaps(ms, m, g))) ->
    T.Le(past(ms, M.rounded((p + g : U32))), past(Con{m, ms}, p)):
  match ms:
    case Nil{}:
      A.zero_le(past(Con{m, Nil{}}, p))
    case Con{+n, +r}:
      A.add_le_add(M.ones(U32.is_lt(n, M.rounded((p + g : U32)))), M.ones(U32.is_lt(m, p)),
        past(r, M.rounded((p + g : U32))), past(Con{n, r}, p),
        ones_if(U32.is_lt(n, M.rounded((p + g : U32))), U32.is_lt(m, p),
          +e => leap_back(m, n, g, p, M.left(leap(m, n, g), leaps(r, n, g), ok), e)),
        leaps_ok(r, n, g, p, M.right(leap(m, n, g), leaps(r, n, g), ok)))

def ones_most(b: Bool) -> T.Le(M.ones(b), 1n):
  T.bit_le(b)

def steps_go(+m: U32, +ms: +List<U32>, +g: U32, +p: U32, +ok: M.Yes(leaps(ms, m, g))) ->
    T.Le(past(Con{m, ms}, M.rounded((p + g : U32))), 1n+past(Con{m, ms}, p)):
  A.add_le_add(M.ones(U32.is_lt(m, M.rounded((p + g : U32)))), 1n, past(ms, M.rounded((p + g : U32))),
    past(Con{m, ms}, p), ones_most(U32.is_lt(m, M.rounded((p + g : U32)))), leaps_ok(ms, m, g, p, ok))

# From none of the marks does one update finish a craft.
def shorts(ms: +List<U32>, +n: U32, +g: U32) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{m, r}:
      leap(m, n, g) && shorts(r, n, g)

def size_of(ms: +List<U32>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{m, r}:
      1n+size_of(r)

def one_of(b: Bool, e: M.Yes(b)) -> T.Le(1n, M.ones(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(e))

def shorts_ok(ms: +List<U32>, +n: U32, +g: U32, +p: U32, +ok: M.Yes(shorts(ms, n, g)),
  +e: M.Yes(U32.is_lt(n, M.rounded((p + g : U32))))) -> T.Le(size_of(ms), past(ms, p)):
  match ms:
    case Nil{}:
      {==}
    case Con{+m, +r}:
      A.add_le_add(1n, M.ones(U32.is_lt(m, p)), size_of(r), past(r, p),
        one_of(U32.is_lt(m, p), leap_back(m, n, g, p, M.left(leap(m, n, g), shorts(r, n, g), ok), e)),
        shorts_ok(r, n, g, p, M.right(leap(m, n, g), shorts(r, n, g), ok), e))

def pick_most(b: Bool, +x: U32, +y: U32, e: {U32.is_lt(y, x) == b : Bool}) -> T.Below(M.pick(b, y, x), x):
  match b:
    case True{}:
      T.lt_le(y, x, e)
    case False{}:
      T.val_le(x, x, A.le_refl(T.val(x)))

def within_most(+x: U32) -> T.Below(M.within(x), x):
  pick_most(U32.is_lt(M.one(), x), x, M.one(), {==})

def tail_of(ms: +List<U32>) -> +List<U32>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{m, r}:
      r

def step_marks_at(t: M.Timing, +p: U32) ->
    T.Le(past(marks(t), M.rounded((p + unit_of(t) : U32))), 1n+past(marks(t), p)):
  match t:
    case M.Float{}:
      steps_go(rest_of(M.Float{}), tail_of(marks(M.Float{})), unit_of(M.Float{}), p, {==})
    case M.Nominal{}:
      steps_go(rest_of(M.Nominal{}), tail_of(marks(M.Nominal{})), unit_of(M.Nominal{}), p, {==})

def rest_marks(t: M.Timing) -> T.Le(past(marks(t), rest_of(t)), 0n):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def rest_fine(t: M.Timing) -> Fine(t, rest_of(t)):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# full - 1
def last_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      536870911
    case M.Nominal{}:
      39

def last_pred(t: M.Timing) -> {last_of(t) == (full_of(t) - 1 : U32) : U32}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def last_under(t: M.Timing) -> T.Under(last_of(t), full_of(t)):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def all_short(t: M.Timing) -> M.Yes(shorts(marks(t), last_of(t), unit_of(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def count_marks(t: M.Timing) -> T.Le(39n, size_of(marks(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def last_leap(t: M.Timing) -> M.Yes(leap(last_of(t), (rest_of(t) + full_of(t) : U32), unit_of(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def short_consts(t: M.Timing) -> M.Both(M.No(T.tall32(rest_of(t))), M.No(T.tall32(full_of(t)))):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

def past_last(+t: M.Timing, +q: U32, +no: M.No(U32.is_lt(q, full_of(t)))) -> M.Yes(U32.is_lt(last_of(t), q)):
  lt_below(last_of(t), full_of(t), q, last_under(t), T.val_le(full_of(t), q, T.nlt_val(q, full_of(t), no)))

def all_marks(+t: M.Timing, +p: U32, +no: M.No(U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)))) ->
    T.Le(39n, past(marks(t), p)):
  A.le_trans(39n, size_of(marks(t)), past(marks(t), p), count_marks(t),
    shorts_ok(marks(t), last_of(t), unit_of(t), p, all_short(t), past_last(t, M.rounded((p + unit_of(t) : U32)), no)))

def fine_last(+t: M.Timing, +p: U32, +fine: Fine(t, p)) -> T.Below(p, last_of(t)):
  %Equal.sym(U32, last_of(t), (full_of(t) - 1 : U32), last_pred(t)) : T.Below(p, _)
  T.lt_down(p, full_of(t), fine)

def left_over(+t: M.Timing, +p: U32, +fine: Fine(t, p),
  +no: M.No(U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)))) ->
    T.Below(M.within((M.rounded((p + unit_of(t) : U32)) - full_of(t) : U32)), rest_of(t)):
  +q = {M.rounded((p + unit_of(t) : U32)) : U32}
  T.below_trans(M.within((q - full_of(t) : U32)), (q - full_of(t) : U32), rest_of(t), within_most((q - full_of(t) : U32)),
    T.drop_le(q, full_of(t), rest_of(t),
      T.first(M.No(T.tall32(rest_of(t))), M.No(T.tall32(full_of(t))), short_consts(t)),
      T.second(M.No(T.tall32(rest_of(t))), M.No(T.tall32(full_of(t))), short_consts(t)),
      leap_ok(last_of(t), (rest_of(t) + full_of(t) : U32), unit_of(t), p, last_leap(t), fine_last(t, p, fine)), no))

# An update that does not finish the craft passes at most one more mark.
def step_marks(+t: M.Timing, +p: U32) ->
    T.Le(past(marks(t), M.within(M.rounded((p + unit_of(t) : U32)))), 1n+past(marks(t), p)):
  A.le_trans(past(marks(t), M.within(M.rounded((p + unit_of(t) : U32)))), past(marks(t), M.rounded((p + unit_of(t) : U32))),
    1n+past(marks(t), p),
    past_mono(marks(t), M.within(M.rounded((p + unit_of(t) : U32))), M.rounded((p + unit_of(t) : U32)),
      within_most(M.rounded((p + unit_of(t) : U32)))), step_marks_at(t, p))

# One that finishes it started past all 39, and leaves progress past none.
def craft_marks(+t: M.Timing, +p: U32, +fine: Fine(t, p),
  +no: M.No(U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)))) ->
    T.Le(Nat.add(39n, past(marks(t), M.within((M.rounded((p + unit_of(t) : U32)) - full_of(t) : U32)))), past(marks(t), p)):
  +q = {M.rounded((p + unit_of(t) : U32)) : U32}
  +r = {(q - full_of(t) : U32) : U32}
  +a = {left_over(t, p, fine, no) : T.Below(M.within(r), rest_of(t))}
  T.lin(T.Claim{T.Plus{T.K{39n}, T.V{0n}}, T.V{1n}},
    [T.Claim{T.V{0n}, T.V{2n}},
     T.Claim{T.V{2n}, T.K{0n}},
     T.Claim{T.K{39n}, T.V{1n}}],
    [past(marks(t), M.within(r)),
     past(marks(t), p),
     past(marks(t), rest_of(t))],
    (past_mono(marks(t), M.within(r), rest_of(t), a), (rest_marks(t), (all_marks(t, p, no), Unit{}))), {==})

def step_fine(+t: M.Timing, +p: U32, +yes: M.Yes(U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)))) ->
    Fine(t, M.within(M.rounded((p + unit_of(t) : U32)))):
  below_lt(M.within(M.rounded((p + unit_of(t) : U32))), M.rounded((p + unit_of(t) : U32)), full_of(t),
    within_most(M.rounded((p + unit_of(t) : U32))), yes)

def craft_fine(+t: M.Timing, +p: U32, +fine: Fine(t, p),
  +no: M.No(U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)))) ->
    Fine(t, M.within((M.rounded((p + unit_of(t) : U32)) - full_of(t) : U32))):
  below_lt(M.within((M.rounded((p + unit_of(t) : U32)) - full_of(t) : U32)), rest_of(t), full_of(t),
    left_over(t, p, fine, no), rest_fine(t))

# ---- The five weights ----

type Weight is Data:
  OfCoal{}
  OfSand{}
  OfSilicon{}
  OfBad{}
  OfTurn{}

# t is the timing of the run.
type Side is Data:
  Side{t: M.Timing, kind: Weight}

def time_of(g: Side) -> M.Timing:
  match g:
    case Side{t, k}:
      t

def item_weight(k: Weight, i: M.Item) -> Nat:
  match k i:
    case OfCoal{} M.Coal{}:
      1n
    case OfCoal{} M.Sand{}:
      0n
    case OfCoal{} M.Silicon{}:
      1n
    case OfSand{} M.Coal{}:
      0n
    case OfSand{} M.Sand{}:
      1n
    case OfSand{} M.Silicon{}:
      2n
    case OfSilicon{} M.Coal{}:
      0n
    case OfSilicon{} M.Sand{}:
      0n
    case OfSilicon{} M.Silicon{}:
      40n
    case OfBad{} i:
      0n
    case OfTurn{} i:
      0n

def iw(g: Side, i: M.Item) -> Nat:
  match g:
    case Side{t, k}:
      item_weight(k, i)

# How far a craft is.
def craft_weight(k: Weight, +t: M.Timing, +p: U32) -> Nat:
  match k:
    case OfSilicon{}:
      past(marks(t), p)
    case OfBad{}:
      M.ones(Bool.not(U32.is_lt(p, full_of(t))))
    case o:
      0n

def rk(g: Side, +p: U32) -> Nat:
  match g:
    case Side{+t, k}:
      craft_weight(k, t, p)

# A powered smelter's turn before it is taken, once it is taken, and what
# taking it may add elsewhere.
def turn_todo(k: Weight) -> Nat:
  match k:
    case OfSilicon{}:
      1n
    case OfTurn{}:
      1n
    case o:
      0n

def turn_done(k: Weight) -> Nat:
  match k:
    case OfTurn{}:
      1n
    case o:
      0n

def turn_gain(k: Weight) -> Nat:
  match k:
    case OfSilicon{}:
      1n
    case o:
      0n

def todo_w(g: Side) -> Nat:
  match g:
    case Side{t, k}:
      turn_todo(k)

def done_w(g: Side) -> Nat:
  match g:
    case Side{t, k}:
      turn_done(k)

def gain_w(g: Side) -> Nat:
  match g:
    case Side{t, k}:
      turn_gain(k)

# ---- The weight of what a block holds ----

def lw(+g: Side, l: M.Load) -> Nat:
  match l:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      iw(g, a)
    case M.Two{a, p, b, q}:
      Nat.add(iw(g, a), iw(g, b))
    case M.Three{a, p, b, q, c, r}:
      Nat.add(iw(g, a), Nat.add(iw(g, b), iw(g, c)))

def pw(+g: Side, q: +List<B.Parcel>) -> Nat:
  match q:
    case Nil{}:
      0n
    case Con{B.Parcel{i, age}, r}:
      Nat.add(iw(g, i), pw(g, r))

def hw(+g: Side, i: Maybe<&2, M.Item>) -> Nat:
  match i:
    case None{}:
      0n
    case Some{i}:
      iw(g, i)

# a sand, b coal and c silicon.
def three(+g: Side, a: Nat, b: Nat, c: Nat) -> Nat:
  Nat.add(Nat.mul(a, iw(g, M.Sand{})), Nat.add(Nat.mul(b, iw(g, M.Coal{})), Nat.mul(c, iw(g, M.Silicon{}))))

def most(+g: Side) -> Nat:
  Nat.add(iw(g, M.Sand{}), Nat.add(iw(g, M.Coal{}), iw(g, M.Silicon{})))

def kindw(+g: Side, i: Maybe<&2, M.Item>) -> Nat:
  match i:
    case None{}:
      most(g)
    case Some{i}:
      iw(g, i)

# A stack that isn't marked full is empty in every run. Weighing it as if it
# were of the heaviest kind saves proving that.
def stackw(+g: Side, full: Bool, last: Maybe<&2, M.Item>, count: Nat) -> Nat:
  match full:
    case True{}:
      Nat.mul(count, kindw(g, last))
    case False{}:
      Nat.mul(count, most(g))

def cw(+g: Side, c: B.Cell) -> Nat:
  match c:
    case B.Belt{load, low, nap}:
      lw(g, load)
    case B.Smelt{coal, sand, made, progress, turn}:
      Nat.add(three(g, sand, coal, made), rk(g, progress))
    case B.Held{item, from, gate, age, sand, coal, silicon}:
      hw(g, item)
    case B.Lanes{seen, e, n, w, s}:
      Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))))
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      Nat.add(three(g, sand, coal, silicon), pw(g, buffer))
    case B.Flips{e, n, w, s}:
      0n
    case B.Lift{timer, last, partners}:
      0n
    case B.Tray{last, count, full, cool, warm, turn}:
      stackw(g, full, last, count)
    case B.Still{}:
      0n

def cwm(+g: Side, c: Maybe<&2, B.Cell>) -> Nat:
  match c:
    case None{}:
      0n
    case Some{x}:
      cw(g, x)

# ---- Taking an item in ----

# The new cell weighs at most the old one and the item.
def Recv(+g: Side, got: Maybe<&2, B.Cell>, k: Nat, old: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{r}:
      T.Le(cw(g, r), Nat.add(k, old))

def push_ok(+g: Side, l: M.Load, +item: M.Item, +y: U32, +low: U32) ->
    Recv(g, B.belted(M.push(l, item, y), low), iw(g, item), lw(g, l)):
  match l:
    case M.Empty{}:
      A.le_add_r(iw(g, item), 0n)
    case M.One{+a, +p}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}},
    [],
    [iw(g, a),
     iw(g, item)],
    Unit{}, {==})
    case M.Two{+a, +p, +b, +q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}},
    [],
    [iw(g, a),
     iw(g, b),
     iw(g, item)],
    Unit{}, {==})
    case M.Three{a, p, b, q, c, r}:
      Unit{}

def belt_in_ok(+g: Side, free: Bool, l: M.Load, +item: M.Item, +y: U32, +low: U32) ->
    Recv(g, B.belt_in(free, l, item, y, low), iw(g, item), lw(g, l)):
  match free:
    case True{}:
      push_ok(g, l, item, y, low)
    case False{}:
      Unit{}

def belt_take_ok(+g: Side, e: M.Exit, +armored: Bool, +belt: Bool, l: M.Load, +item: M.Item, +low: U32) ->
    Recv(g, B.belt_take(e, armored, belt, l, item, low), iw(g, item), lw(g, l)):
  match e:
    case M.Into{k, +side}:
      belt_in_ok(g, M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), l, item, M.entry(side), low)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def guard_ok(+g: Side, ok: Bool, +c: B.Cell, +k: Nat, +old: Nat, h: T.Le(cw(g, c), Nat.add(k, old))) ->
    Recv(g, B.guard(ok, c), k, old):
  match ok:
    case True{}:
      h
    case False{}:
      Unit{}

def three_sand(+g: Side, +a: Nat, +b: Nat, +c: Nat, +x: Nat) ->
    T.Le(Nat.add(three(g, 1n+a, b, c), x), Nat.add(iw(g, M.Sand{}), Nat.add(three(g, a, b, c), x))):
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}}},
    [],
    [iw(g, M.Sand{}),
     Nat.mul(a, iw(g, M.Sand{})),
     Nat.mul(b, iw(g, M.Coal{})),
     Nat.mul(c, iw(g, M.Silicon{})),
     x],
    Unit{}, {==})

def three_coal(+g: Side, +a: Nat, +b: Nat, +c: Nat, +x: Nat) ->
    T.Le(Nat.add(three(g, a, 1n+b, c), x), Nat.add(iw(g, M.Coal{}), Nat.add(three(g, a, b, c), x))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}}, T.V{4n}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}}},
    [],
    [iw(g, M.Coal{}),
     Nat.mul(a, iw(g, M.Sand{})),
     Nat.mul(b, iw(g, M.Coal{})),
     Nat.mul(c, iw(g, M.Silicon{})),
     x],
    Unit{}, {==})

def three_silicon(+g: Side, +a: Nat, +b: Nat, +c: Nat, +x: Nat) ->
    T.Le(Nat.add(three(g, a, b, 1n+c), x), Nat.add(iw(g, M.Silicon{}), Nat.add(three(g, a, b, c), x))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}}},
    [],
    [iw(g, M.Silicon{}),
     Nat.mul(a, iw(g, M.Sand{})),
     Nat.mul(b, iw(g, M.Coal{})),
     Nat.mul(c, iw(g, M.Silicon{})),
     x],
    Unit{}, {==})

def oven_take_ok(+g: Side, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, item: M.Item) ->
    Recv(g, B.oven_take(coal, sand, made, progress, turn, item), iw(g, item),
      Nat.add(three(g, sand, coal, made), rk(g, progress))):
  match item:
    case M.Coal{}:
      guard_ok(g, Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, iw(g, M.Coal{}),
        Nat.add(three(g, sand, coal, made), rk(g, progress)), three_coal(g, sand, coal, made, rk(g, progress)))
    case M.Sand{}:
      guard_ok(g, Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, iw(g, M.Sand{}),
        Nat.add(three(g, sand, coal, made), rk(g, progress)), three_sand(g, sand, coal, made, rk(g, progress)))
    case M.Silicon{}:
      Unit{}

def hub_take_ok(+g: Side, held: Maybe<&2, M.Item>, +f: B.From, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) ->
    Recv(g, B.hub_take(held, f, item, sand, coal, silicon), iw(g, item), hw(g, held)):
  match held:
    case None{}:
      A.le_add_r(iw(g, item), 0n)
    case Some{i}:
      Unit{}

def add_ok(+g: Side, q: +List<B.Parcel>, +item: M.Item, +age: Nat) ->
    T.Le(pw(g, B.add(q, item, age)), Nat.add(iw(g, item), pw(g, q))):
  match q:
    case Nil{}:
      A.le_refl(Nat.add(iw(g, item), 0n))
    case Con{B.Parcel{+j, +a}, +r}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [iw(g, j),
     pw(g, B.add(r, item, age)),
     iw(g, item),
     pw(g, r)],
    (add_ok(g, r, item, age), Unit{}), {==})

def cross_take_ok(+g: Side, +near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>,
  +s: +List<B.Parcel>, dir: Game.Rot, +item: M.Item, +tock: Bool) ->
    Recv(g, B.cross_take(near, seen, e, n, w, s, dir, item, tock), iw(g, item),
      Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))))):
  match dir:
    case Game.East{}:
      guard_ok(g, B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{1n}}}],
    [pw(g, B.add(e, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, e, item, B.fresh_age(seen, tock)), Unit{}), {==}))
    case Game.North{}:
      guard_ok(g, B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{2n}}}],
    [pw(g, B.add(n, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, n, item, B.fresh_age(seen, tock)), Unit{}), {==}))
    case Game.West{}:
      guard_ok(g, B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{3n}}}],
    [pw(g, B.add(w, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, w, item, B.fresh_age(seen, tock)), Unit{}), {==}))
    case Game.South{}:
      guard_ok(g, B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{4n}}}],
    [pw(g, B.add(s, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, s, item, B.fresh_age(seen, tock)), Unit{}), {==}))

def stock_add_ok(+g: Side, item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat,
  +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) ->
    T.Le(cw(g, B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)),
      Nat.add(iw(g, item), Nat.add(three(g, sand, coal, silicon), pw(g, buffer)))):
  match item:
    case M.Sand{}:
      three_sand(g, sand, coal, silicon, pw(g, buffer))
    case M.Coal{}:
      three_coal(g, sand, coal, silicon, pw(g, buffer))
    case M.Silicon{}:
      three_silicon(g, sand, coal, silicon, pw(g, buffer))

def iw_most(+g: Side, i: M.Item) -> T.Le(iw(g, i), most(g)):
  match i:
    case M.Sand{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}},
    [],
    [iw(g, M.Sand{}),
     iw(g, M.Coal{}),
     iw(g, M.Silicon{})],
    Unit{}, {==})
    case M.Coal{}:
      T.lin(T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}},
    [],
    [iw(g, M.Sand{}),
     iw(g, M.Coal{}),
     iw(g, M.Silicon{})],
    Unit{}, {==})
    case M.Silicon{}:
      T.lin(T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}},
    [],
    [iw(g, M.Sand{}),
     iw(g, M.Coal{}),
     iw(g, M.Silicon{})],
    Unit{}, {==})

def kindw_most(+g: Side, i: Maybe<&2, M.Item>) -> T.Le(kindw(g, i), most(g)):
  match i:
    case None{}:
      A.le_refl(most(g))
    case Some{i}:
      iw_most(g, i)

# Marked full or not, a stack weighs at least its items.
def stackw_least(+g: Side, full: Bool, +last: Maybe<&2, M.Item>, +count: Nat) ->
    T.Le(Nat.mul(count, kindw(g, last)), stackw(g, full, last, count)):
  match full:
    case True{}:
      A.le_refl(Nat.mul(count, kindw(g, last)))
    case False{}:
      A.mul_le_mul_l(count, kindw(g, last), most(g), kindw_most(g, last))

def is_item_weight(+g: Side, last: Maybe<&2, M.Item>, +item: M.Item, e: M.Yes(B.is_item(last, item))) ->
    {kindw(g, last) == iw(g, item) : Nat}:
  match last:
    case None{}:
      Empty.absurd({most(g) == iw(g, item) : Nat}, M.clash(e))
    case Some{+i}:
      Equal.cong(M.Item, Nat, x => iw(g, x), i, item, M.item_sound(i, item, e))

def same_kind(+g: Side, empty: Bool, same: Bool, +last: Maybe<&2, M.Item>, +item: M.Item, +count: Nat, +old: Nat,
  +a: {Nat.is_eq(count, 0n) == empty : Bool}, +b: {B.is_item(last, item) == same : Bool}, ok: M.Yes(empty || same),
  +h: T.Le(Nat.mul(count, kindw(g, last)), old)) -> T.Le(Nat.mul(count, iw(g, item)), old):
  match empty same:
    case True{} s:
      %Equal.sym(Nat, count, 0n, M.nat_sound(count, 0n, a)) : T.Le(Nat.mul(_, iw(g, item)), old)
      A.zero_le(old)
    case False{} True{}:
      %is_item_weight(g, last, item, b) : T.Le(Nat.mul(count, _), old)
      h
    case False{} False{}:
      Empty.absurd(T.Le(Nat.mul(count, iw(g, item)), old), M.clash(ok))

def tray_in_ok(+g: Side, ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +old: Nat,
  h: M.Yes(ok) -> T.Le(Nat.mul(count, iw(g, item)), old)) ->
    Recv(g, B.tray_in(ok, item, count, cool, warm, turn), iw(g, item), old):
  match ok:
    case True{}:
      A.add_le_add_l(iw(g, item), Nat.mul(count, iw(g, item)), old, h({==}))
    case False{}:
      Unit{}

def tray_take_ok(+g: Side, +dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool,
  +cool: Nat, +warm: Nat, +turn: Nat, +f: B.From, +item: M.Item) ->
    Recv(g, B.tray_take(dock, front, last, count, cool, warm, turn, f, item), iw(g, item), stackw(g, full, last, count)):
  +a = {B.loads(dock) : Bool}
  +b = {Nat.is_eq(warm, 0n) : Bool}
  +c = {Nat.is_eq(count, 0n) || B.is_item(last, item) : Bool}
  +d = {Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))) : Bool}
  tray_in_ok(g, a && (b && (c && d)), item, count, cool, warm, turn, stackw(g, full, last, count),
    ok => same_kind(g, Nat.is_eq(count, 0n), B.is_item(last, item), last, item, count, stackw(g, full, last, count), {==}, {==},
      M.left(c, d, M.right(b, c && d, M.right(a, b && (c && d), ok))), stackw_least(g, full, last, count)))

# acceptItem and handleItem of every block that holds items.
def take_ok(+g: Side, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) ->
    Recv(g, B.take(part, cell, dir, f, item, tock), iw(g, item), cwm(g, cell)):
  match part:
    case None{}:
      Unit{}
    case Some{B.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, +low, nap}}:
          belt_take_ok(g, M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low)
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, n, w, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Oven{powered, gain, full, near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
          oven_take_ok(g, coal, sand, made, progress, turn, item)
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, n, w, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Hub{near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, +sand, +coal, +silicon}}:
          hub_take_ok(g, held, f, item, sand, coal, silicon)
        case Some{B.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, n, w, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Cross{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{+seen, +e, +n, +w, +s}}:
          cross_take_ok(g, near, seen, e, n, w, s, dir, item, tock)
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, n, w, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Span{phase, powered, +to, open, near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}}:
          guard_ok(g, Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)),
            B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had), iw(g, item),
            Nat.add(three(g, sand, coal, silicon), pw(g, buffer)),
            stock_add_ok(g, item, sand, coal, silicon, tk, turn, buffer, count, had))
        case Some{B.Flips{e, n, w, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Gate{kind, set, near}}:
      Unit{}
    case Some{B.Lifter{set, unit, full}}:
      Unit{}
    case Some{B.Stack{+dock, +front, near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, n, w, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          tray_take_ok(g, dock, front, last, count, full, cool, warm, turn, f, item)
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Sink{}}:
      Unit{}
    case Some{B.Fixed{}}:
      Unit{}

# ---- The budget ----

def oven_on(p: Maybe<&2, B.Part>) -> Nat:
  match p:
    case Some{B.Oven{powered, gain, full, near}}:
      M.ones(powered)
    case o:
      0n

def turns(+k: Nat, +ps: +List<B.Part>, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{i, r}:
      Nat.add(Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))), turns(k, ps, r))

def tot(+g: Side, cells: +List<B.Cell>) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      Nat.add(cw(g, c), tot(g, t))

# All cells but the i-th.
def ex(+g: Side, cells: +List<B.Cell>, i: Nat) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      match i:
        case 0n:
          tot(g, t)
        case 1n+j:
          Nat.add(cw(g, c), ex(g, t, j))

# All cells, but not the one that is being updated.
def keep(+g: Side, h: Maybe<&2, Nat>, cells: +List<B.Cell>) -> Nat:
  match h:
    case None{}:
      tot(g, cells)
    case Some{i}:
      ex(g, cells, i)

def bud(+g: Side, +ps: +List<B.Part>, h: Maybe<&2, Nat>, w: B.Work) -> Nat:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(Nat.mul(sold, iw(g, M.Silicon{})), Nat.add(keep(g, h, cells),
        Nat.add(turns(todo_w(g), ps, todo), turns(done_w(g), ps, done))))

# ---- One cell changed ----

def tot_set(+g: Side, xs: +List<B.Cell>, +j: Nat, +r: B.Cell, +k: Nat,
  +hyp: T.Le(cw(g, r), Nat.add(k, cwm(g, List.get(&2, B.Cell, xs, j))))) ->
    T.Le(tot(g, List.set(&2, B.Cell, xs, j, r)), Nat.add(k, tot(g, xs))):
  match xs j:
    case Nil{} _:
      A.zero_le(Nat.add(k, 0n))
    case Con{+x, +t} 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [cw(g, r),
     tot(g, t),
     k,
     cw(g, x)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 1n+i:
      T.lin(T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}],
    [tot(g, List.set(&2, B.Cell, t, i, r)),
     tot(g, t),
     k,
     cw(g, x)],
    (tot_set(g, t, i, r, k, hyp), Unit{}), {==})

def ex_set(+g: Side, xs: +List<B.Cell>, +i: Nat, +j: Nat, +r: B.Cell, +k: Nat,
  +hyp: T.Le(cw(g, r), Nat.add(k, cwm(g, List.get(&2, B.Cell, xs, j))))) ->
    T.Le(ex(g, List.set(&2, B.Cell, xs, j, r), i), Nat.add(k, ex(g, xs, i))):
  match xs i j:
    case Nil{} _ _:
      A.zero_le(Nat.add(k, 0n))
    case Con{+x, +t} 0n 0n:
      A.le_add_l(k, tot(g, t))
    case Con{+x, +t} 0n 1n+j:
      tot_set(g, t, j, r, k, hyp)
    case Con{+x, +t} 1n+i 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [cw(g, r),
     ex(g, t, i),
     k,
     cw(g, x)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 1n+i 1n+j:
      T.lin(T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}],
    [ex(g, List.set(&2, B.Cell, t, j, r), i),
     ex(g, t, i),
     k,
     cw(g, x)],
    (ex_set(g, t, i, j, r, k, hyp), Unit{}), {==})

def keep_set(+g: Side, h: Maybe<&2, Nat>, +xs: +List<B.Cell>, +j: Nat, +r: B.Cell, +k: Nat,
  +hyp: T.Le(cw(g, r), Nat.add(k, cwm(g, List.get(&2, B.Cell, xs, j))))) ->
    T.Le(keep(g, h, List.set(&2, B.Cell, xs, j, r)), Nat.add(k, keep(g, h, xs))):
  match h:
    case None{}:
      tot_set(g, xs, j, r, k, hyp)
    case Some{+i}:
      ex_set(g, xs, i, j, r, k, hyp)

# The i-th cell and the others.
def parted(+g: Side, xs: +List<B.Cell>, +i: Nat) ->
    T.Le(Nat.add(cwm(g, List.get(&2, B.Cell, xs, i)), ex(g, xs, i)), tot(g, xs)):
  match xs i:
    case Nil{} _:
      {==}
    case Con{+x, +t} 0n:
      A.le_refl(Nat.add(cw(g, x), tot(g, t)))
    case Con{+x, +t} 1n+i:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}],
    [cwm(g, List.get(&2, B.Cell, t, i)),
     cw(g, x),
     ex(g, t, i),
     tot(g, t)],
    (parted(g, t, i), Unit{}), {==})

def refill(+g: Side, xs: +List<B.Cell>, +i: Nat, +c: B.Cell) ->
    T.Le(tot(g, List.set(&2, B.Cell, xs, i, c)), Nat.add(cw(g, c), ex(g, xs, i))):
  match xs i:
    case Nil{} _:
      A.zero_le(Nat.add(cw(g, c), 0n))
    case Con{+x, +t} 0n:
      A.le_refl(Nat.add(cw(g, c), tot(g, t)))
    case Con{+x, +t} 1n+i:
      T.lin(T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}],
    [tot(g, List.set(&2, B.Cell, t, i, c)),
     cw(g, x),
     ex(g, t, i),
     cw(g, c)],
    (refill(g, t, i, c), Unit{}), {==})

# ---- Handing over ----

def turns_end(+k: Nat, +ps: +List<B.Part>, xs: +List<Nat>, +i: Nat) ->
    T.Le(turns(k, ps, List.append(&2, Nat, xs, [i])), Nat.add(Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))), turns(k, ps, xs))):
  match xs:
    case Nil{}:
      A.le_refl(Nat.add(Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))), 0n))
    case Con{+j, +r}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [Nat.mul(k, oven_on(List.get(&2, B.Part, ps, j))),
     turns(k, ps, List.append(&2, Nat, r, [i])),
     Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))),
     turns(k, ps, r)],
    (turns_end(k, ps, r, i), Unit{}), {==})

# Only belts sleep, so what wakes up brings no smelter's turn.
def Sleepy(got: Maybe<&2, B.Cell>, woke: Bool, n: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{c}:
      match woke:
        case True{}:
          {n == 0n : Nat}
        case False{}:
          Unit

def waking_ok(+k: Nat, +ps: +List<B.Part>, woke: Bool, +i: Nat, +todo: +List<Nat>, -c: B.Cell,
  z: Sleepy(Some{c}, woke, oven_on(List.get(&2, B.Part, ps, i)))) ->
    T.Le(turns(k, ps, M.wake(woke, i, todo)), turns(k, ps, todo)):
  match woke:
    case True{}:
      +zero = {Equal.trans(Nat, Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))), Nat.mul(k, 0n), 0n,
        Equal.cong(Nat, Nat, x => Nat.mul(k, x), oven_on(List.get(&2, B.Part, ps, i)), 0n, z), A.mul_zero(k)) :
        {Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))) == 0n : Nat}}
      T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}},
     T.Claim{T.V{2n}, T.K{0n}}],
    [turns(k, ps, List.append(&2, Nat, todo, [i])),
     turns(k, ps, todo),
     Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i)))],
    (turns_end(k, ps, todo, i), (A.le_of_eq(Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))), 0n, zero), Unit{})), {==})
    case False{}:
      A.le_refl(turns(k, ps, todo))

def put_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +i: Nat, +c: B.Cell, +woke: Bool, w: B.Work, +k: Nat,
  +hyp: T.Le(cw(g, c), Nat.add(k, cwm(g, B.cell_at(B.cells_of(w), Some{i})))),
  z: Sleepy(Some{c}, woke, oven_on(List.get(&2, B.Part, ps, i)))) ->
    T.Le(bud(g, ps, h, B.put(i, c, woke, w)), Nat.add(k, bud(g, ps, h, w))):
  match w:
    case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{3n}}}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}},
     T.Claim{T.V{2n}, T.V{6n}}],
    [Nat.mul(sold, iw(g, M.Silicon{})),
     keep(g, h, List.set(&2, B.Cell, cells, i, c)),
     turns(todo_w(g), ps, M.wake(woke, i, todo)),
     turns(done_w(g), ps, done),
     k,
     keep(g, h, cells),
     turns(todo_w(g), ps, todo)],
    (keep_set(g, h, cells, i, c, k, hyp), (waking_ok(todo_w(g), ps, woke, i, todo, c, z), Unit{})), {==})

def lose_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, w: B.Work, +k: Nat) ->
    T.Le(bud(g, ps, h, B.lose(w)), Nat.add(k, bud(g, ps, h, w))):
  match w:
    case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      A.le_add_l(k, bud(g, ps, h, B.Work{cells, done, todo, sold, wrong, lost}))

def stored_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, B.Cell>, +woke: Bool, me: Maybe<&2, Nat>,
  +w: B.Work, +k: Nat, +rec: Recv(g, got, k, cwm(g, B.cell_at(B.cells_of(w), me))),
  z: Sleepy(got, woke, oven_on(B.part_at(ps, me)))) ->
    T.Le(bud(g, ps, h, B.stored(got, woke, me, w)), Nat.add(k, bud(g, ps, h, w))):
  match got:
    case None{}:
      lose_ok(g, ps, h, w, k)
    case Some{+c}:
      match me:
        case None{}:
          lose_ok(g, ps, h, w, k)
        case Some{+i}:
          put_ok(g, ps, h, i, c, woke, w, k, rec, z)

def ship_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, item: M.Item, w: B.Work) ->
    T.Le(bud(g, ps, h, B.ship(item, w)), Nat.add(iw(g, item), bud(g, ps, h, w))):
  match item w:
    case M.Silicon{} B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}},
    [],
    [iw(g, M.Silicon{}),
     Nat.mul(sold, iw(g, M.Silicon{})),
     Nat.add(keep(g, h, cells), Nat.add(turns(todo_w(g), ps, todo), turns(done_w(g), ps, done)))],
    Unit{}, {==})
    case M.Coal{} B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      A.le_add_l(iw(g, M.Coal{}), bud(g, ps, h, B.Work{cells, done, todo, sold, wrong, lost}))
    case M.Sand{} B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      A.le_add_l(iw(g, M.Sand{}), bud(g, ps, h, B.Work{cells, done, todo, sold, wrong, lost}))

def free_wake(got: Maybe<&2, B.Cell>, woke: Bool) -> Sleepy(got, woke, 0n):
  match got:
    case None{}:
      Unit{}
    case Some{c}:
      match woke:
        case True{}:
          {==}
        case False{}:
          Unit{}

def no_wake(got: Maybe<&2, B.Cell>, -n: Nat) -> Sleepy(got, False{}, n):
  match got:
    case None{}:
      Unit{}
    case Some{c}:
      Unit{}

def take_sleepy(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) ->
    Sleepy(B.take(part, cell, dir, f, item, tock), B.asleep(cell), oven_on(part)):
  match part:
    case None{}:
      Unit{}
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{+load, +low, +nap}}:
          free_wake(B.take(Some{B.Track{speed, armored, rot, front, aligned}}, Some{B.Belt{load, low, nap}}, dir, f, item, tock), Nat.is_eq(nap, 60n))
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
          no_wake(B.take(Some{B.Oven{powered, gain, full, near}}, Some{B.Smelt{coal, sand, made, progress, turn}}, dir, f, item, tock), oven_on(Some{B.Oven{powered, gain, full, near}}))
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Hub{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}}:
          no_wake(B.take(Some{B.Hub{near}}, Some{B.Held{held, from, gate, age, sand, coal, silicon}}, dir, f, item, tock), oven_on(Some{B.Hub{near}}))
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Cross{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{+seen, +e0, +n0, +w3, +s0}}:
          no_wake(B.take(Some{B.Cross{near}}, Some{B.Lanes{seen, e0, n0, w3, s0}}, dir, f, item, tock), oven_on(Some{B.Cross{near}}))
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}}:
          no_wake(B.take(Some{B.Span{phase, powered, to, open, near}}, Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, dir, f, item, tock), oven_on(Some{B.Span{phase, powered, to, open, near}}))
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Gate{+kind, +set, +near}}:
      Unit{}
    case Some{B.Lifter{+set, +unit, +full}}:
      Unit{}
    case Some{B.Stack{+dock, +front, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          no_wake(B.take(Some{B.Stack{dock, front, near}}, Some{B.Tray{last, count, full, cool, warm, turn}}, dir, f, item, tock), oven_on(Some{B.Stack{dock, front, near}}))
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Sink{}}:
      Unit{}
    case Some{B.Fixed{}}:
      Unit{}

def toggle_ok(+g: Side, f: B.Sides, d: Game.Rot) -> T.Le(cw(g, B.toggle(f, d)), 0n):
  match f:
    case B.Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def flip_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: B.Work) ->
    T.Le(bud(g, ps, h, B.flip(me, p, f, w)), bud(g, ps, h, w)):
  match p:
    case B.Stay{}:
      A.le_refl(bud(g, ps, h, w))
    case B.Go{turn, x}:
      match x:
        case None{}:
          A.le_refl(bud(g, ps, h, w))
        case Some{+d}:
          stored_ok(g, ps, h, Some{B.toggle(f, d)}, False{}, me, w, 0n,
            A.le_trans(cw(g, B.toggle(f, d)), 0n, cwm(g, B.cell_at(B.cells_of(w), me)), toggle_ok(g, f, d),
              A.zero_le(cwm(g, B.cell_at(B.cells_of(w), me)))), Unit{})

# Where a sorter or gate sends the item, as hand computes it.
def picked(+p: Nat, +ps: +List<B.Part>, +me: Maybe<&2, Nat>, +kind: B.Valve, set: Maybe<&2, M.Item>, +near: B.Four,
  +e: Bool, +n: Bool, +w2: Bool, +s: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> B.Pick:
  B.plan(kind, B.straight(kind, set, item), dir,
    B.accepts(p, ps, B.cells_of(w), B.pick4(near, dir), B.part_at(ps, B.pick4(near, dir)),
      B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
    B.accepts(p, ps, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(ps, B.pick4(near, B.right(dir))),
      B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
    B.accepts(p, ps, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(ps, B.pick4(near, B.left(dir))),
      B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item),
    B.Sides{e, n, w2, s})

# A block that takes the item in itself.
def plain_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>,
  +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  +ep: {part == B.part_at(ps, me) : Maybe<&2, B.Part>}, +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    T.Le(bud(g, ps, h, B.stored(B.take(part, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)),
      Nat.add(iw(g, item), bud(g, ps, h, w))):
  stored_ok(g, ps, h, B.take(part, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, iw(g, item),
    (%ec : Recv(g, B.take(part, cell, dir, f, item, B.tock_of(t)), iw(g, item), cwm(g, _))
     take_ok(g, part, cell, dir, f, item, B.tock_of(t))),
    (%ep : Sleepy(B.take(part, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), oven_on(_))
     take_sleepy(part, cell, dir, f, item, B.tock_of(t))))

# Handing an item over raises the budget by the item at most.
def hand_ok(fuel: Nat, +g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>,
  +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  +ep: {part == B.part_at(ps, me) : Maybe<&2, B.Part>}, +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    T.Le(bud(g, ps, h, B.hand(fuel, ps, t, me, part, cell, dir, f, item, w)), Nat.add(iw(g, item), bud(g, ps, h, w))):
  match fuel:
    case 0n:
      lose_ok(g, ps, h, w, iw(g, item))
    case 1n++p:
      match part:
        case None{}:
          plain_ok(g, ps, h, t, me, None{}, cell, dir, f, item, w, ep, ec)
        case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
          plain_ok(g, ps, h, t, me, Some{B.Track{speed, armored, rot, front, aligned}}, cell, dir, f, item, w, ep, ec)
        case Some{B.Oven{+powered, +gain, +full, +near}}:
          plain_ok(g, ps, h, t, me, Some{B.Oven{powered, gain, full, near}}, cell, dir, f, item, w, ep, ec)
        case Some{B.Hub{+near}}:
          plain_ok(g, ps, h, t, me, Some{B.Hub{near}}, cell, dir, f, item, w, ep, ec)
        case Some{B.Cross{+near}}:
          plain_ok(g, ps, h, t, me, Some{B.Cross{near}}, cell, dir, f, item, w, ep, ec)
        case Some{B.Span{+phase, +powered, +to, +open, +near}}:
          plain_ok(g, ps, h, t, me, Some{B.Span{phase, powered, to, open, near}}, cell, dir, f, item, w, ep, ec)
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case None{}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Belt{load, low, nap}}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Smelt{coal, sand, made, progress, turn}}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Lanes{seen, e0, n0, w3, s0}}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +pick = {picked(p, ps, me, kind, set, near, e, n, w2, s, dir, f, item, w) : B.Pick}
              +v = {B.flip(me, pick, B.Sides{e, n, w2, s}, w) : B.Work}
              A.le_trans(bud(g, ps, h, B.hand(p, ps, t, B.target(near, pick), B.part_at(ps, B.target(near, pick)),
                  B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v)),
                Nat.add(iw(g, item), bud(g, ps, h, v)), Nat.add(iw(g, item), bud(g, ps, h, w)),
                hand_ok(p, g, ps, h, t, B.target(near, pick), B.part_at(ps, B.target(near, pick)),
                  B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v, {==}, {==}),
                A.add_le_add_l(iw(g, item), bud(g, ps, h, v), bud(g, ps, h, w), flip_ok(g, ps, h, me, pick, B.Sides{e, n, w2, s}, w)))
            case Some{B.Lift{timer, last, partners}}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Tray{last, count, full, cool, warm, turn}}:
              lose_ok(g, ps, h, w, iw(g, item))
            case Some{B.Still{}}:
              lose_ok(g, ps, h, w, iw(g, item))
        case Some{B.Lifter{+set, +unit, +full}}:
          plain_ok(g, ps, h, t, me, Some{B.Lifter{set, unit, full}}, cell, dir, f, item, w, ep, ec)
        case Some{B.Stack{+dock, +front, +near}}:
          plain_ok(g, ps, h, t, me, Some{B.Stack{dock, front, near}}, cell, dir, f, item, w, ep, ec)
        case Some{B.Sink{}}:
          ship_ok(g, ps, h, item, w)
        case Some{B.Fixed{}}:
          plain_ok(g, ps, h, t, me, Some{B.Fixed{}}, cell, dir, f, item, w, ep, ec)

def Off(+g: Side, +ps: +List<B.Part>, h: Maybe<&2, Nat>, got: Maybe<&2, B.Work>, k: Nat, base: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{v}:
      T.Le(bud(g, ps, h, v), Nat.add(k, base))

def sent_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, ok: Bool, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +item: M.Item, +w: B.Work) ->
    Off(g, ps, h, B.sent(ok, ps, t, to, dir, f, item, w), iw(g, item), bud(g, ps, h, w)):
  match ok:
    case True{}:
      hand_ok(3n, g, ps, h, t, to, B.part_at(ps, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, {==}, {==})
    case False{}:
      Unit{}

def give_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +item: M.Item, +w: B.Work) ->
    Off(g, ps, h, B.give(ps, t, to, dir, f, item, w), iw(g, item), bud(g, ps, h, w)):
  sent_ok(g, ps, h, B.accepts(3n, ps, B.cells_of(w), to, B.part_at(ps, to), B.cell_at(B.cells_of(w), to), dir, f, item),
    t, to, dir, f, item, w)

# ---- Belts ----

# What an update leaves, in the block and elsewhere, weighs at most b.
def Moves(+g: Side, +ps: +List<B.Part>, h: Maybe<&2, Nat>, r: B.Moved, b: Nat) -> Data:
  match r:
    case B.Moved{c, w}:
      T.Le(Nat.add(cw(g, c), bud(g, ps, h, w)), b)

def moves_le(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, r: B.Moved, +b1: Nat, +b2: Nat, ok: Moves(g, ps, h, r, b1),
  le: T.Le(b1, b2)) -> Moves(g, ps, h, r, b2):
  match r:
    case B.Moved{+c, +w}:
      A.le_trans(Nat.add(cw(g, c), bud(g, ps, h, w)), b1, b2, ok, le)

def stay(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +c: B.Cell, +w: B.Work) ->
    Moves(g, ps, h, B.Moved{c, w}, Nat.add(cw(g, c), bud(g, ps, h, w))):
  A.le_refl(Nat.add(cw(g, c), bud(g, ps, h, w)))

def exits_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, end: Bool, +t: B.Tick, ln: B.Lane, +item: M.Item, +w: B.Work) ->
    Off(g, ps, h, B.exits(end, ps, t, ln, item, w), iw(g, item), bud(g, ps, h, w)):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_ok(g, ps, h, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      Unit{}

def one_go_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work,
  sent: Off(g, ps, h, gone, iw(g, a), bud(g, ps, h, w))) ->
    Moves(g, ps, h, B.one.go(gone, a, p, w), Nat.add(iw(g, a), bud(g, ps, h, w))):
  match gone:
    case Some{v}:
      sent
    case None{}:
      A.le_refl(Nat.add(iw(g, a), bud(g, ps, h, w)))

def move1_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +a: M.Item, +p: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work) ->
    Moves(g, ps, h, B.move1(a, p, ps, t, ln, w), Nat.add(iw(g, a), bud(g, ps, h, w))):
  one_go_ok(g, ps, h, B.leave(p, ps, t, ln, a, w), a, p, w, exits_ok(g, ps, h, U32.is_le(M.one(), p), t, ln, a, w))

def two_go_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item,
  +q: U32, +speed: U32, +lim: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work, +sent: Off(g, ps, h, gone, iw(g, a), bud(g, ps, h, w))) ->
    Moves(g, ps, h, B.two.go(gone, a, p, b, q, speed, lim, ps, t, ln, w), Nat.add(Nat.add(iw(g, a), iw(g, b)), bud(g, ps, h, w))):
  match gone:
    case Some{+v}:
      moves_le(g, ps, h, B.move1(b, M.lead(q, speed, lim), ps, t, ln, v), Nat.add(iw(g, b), bud(g, ps, h, v)),
        Nat.add(Nat.add(iw(g, a), iw(g, b)), bud(g, ps, h, w)), move1_ok(g, ps, h, b, M.lead(q, speed, lim), t, ln, v),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}},
    [T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}],
    [iw(g, a),
     iw(g, b),
     bud(g, ps, h, v),
     bud(g, ps, h, w)],
    (sent, Unit{}), {==}))
    case None{}:
      A.le_refl(Nat.add(Nat.add(iw(g, a), iw(g, b)), bud(g, ps, h, w)))

def move2_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32,
  +lim: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work) ->
    Moves(g, ps, h, B.move2(a, p, b, q, speed, lim, ps, t, ln, w), Nat.add(Nat.add(iw(g, a), iw(g, b)), bud(g, ps, h, w))):
  two_go_ok(g, ps, h, B.leave(p, ps, t, ln, a, w), a, p, b, q, speed, lim, t, ln, w,
    exits_ok(g, ps, h, U32.is_le(M.one(), p), t, ln, a, w))

def three_go_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item,
  +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +sent: Off(g, ps, h, gone, iw(g, a), bud(g, ps, h, w))) ->
    Moves(g, ps, h, B.three.go(gone, a, p, b, q, c, r, speed, lim, ps, t, ln, w),
      Nat.add(Nat.add(iw(g, a), Nat.add(iw(g, b), iw(g, c))), bud(g, ps, h, w))):
  match gone:
    case Some{+v}:
      moves_le(g, ps, h, B.move2(b, M.lead(q, speed, lim), c, r, speed, lim, ps, t, ln, v),
        Nat.add(Nat.add(iw(g, b), iw(g, c)), bud(g, ps, h, v)),
        Nat.add(Nat.add(iw(g, a), Nat.add(iw(g, b), iw(g, c))), bud(g, ps, h, w)),
        move2_ok(g, ps, h, b, M.lead(q, speed, lim), c, r, speed, lim, t, ln, v),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{4n}}},
    [T.Claim{T.V{3n}, T.Plus{T.V{0n}, T.V{4n}}}],
    [iw(g, a),
     iw(g, b),
     iw(g, c),
     bud(g, ps, h, v),
     bud(g, ps, h, w)],
    (sent, Unit{}), {==}))
    case None{}:
      A.le_refl(Nat.add(Nat.add(iw(g, a), Nat.add(iw(g, b), iw(g, c))), bud(g, ps, h, w)))

def move3_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32,
  +speed: U32, +lim: U32, +t: B.Tick, +ln: B.Lane, +w: B.Work) ->
    Moves(g, ps, h, B.move3(a, p, b, q, c, r, speed, lim, ps, t, ln, w),
      Nat.add(Nat.add(iw(g, a), Nat.add(iw(g, b), iw(g, c))), bud(g, ps, h, w))):
  three_go_ok(g, ps, h, B.leave(p, ps, t, ln, a, w), a, p, b, q, c, r, speed, lim, t, ln, w,
    exits_ok(g, ps, h, U32.is_le(M.one(), p), t, ln, a, w))

def roll_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +t: B.Tick,
  +ln: B.Lane, +w: B.Work) ->
    Moves(g, ps, h, B.roll(load, nap, speed, lim, ps, t, ln, w), Nat.add(lw(g, load), bud(g, ps, h, w))):
  match load:
    case M.Empty{}:
      A.le_refl(bud(g, ps, h, w))
    case M.One{+a, +p}:
      move1_ok(g, ps, h, a, M.lead(p, speed, lim), t, ln, w)
    case M.Two{+a, +p, +b, +q}:
      move2_ok(g, ps, h, a, M.lead(p, speed, lim), b, q, speed, lim, t, ln, w)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(g, ps, h, a, M.lead(p, speed, lim), b, q, c, r, speed, lim, t, ln, w)

# ---- Offering to the neighbours in turn ----

def offers(o: B.Offer, item: M.Item) -> Bool:
  match o item:
    case B.Offer{sand, coal, silicon, open, skip} M.Sand{}:
      sand
    case B.Offer{sand, coal, silicon, open, skip} M.Coal{}:
      coal
    case B.Offer{sand, coal, silicon, open, skip} M.Silicon{}:
      silicon

def Wanted(o: B.Offer, i: Maybe<&2, M.Item>) -> Data:
  match i:
    case None{}:
      Unit
    case Some{i}:
      M.Yes(offers(o, i))

def Seen(o: B.Offer, x: Maybe<&2, B.Found>) -> Data:
  match x:
    case None{}:
      Unit
    case Some{B.Found{k, to, dir, item}}:
      M.Yes(offers(o, item))

def first3_ok(-o: B.Offer, a: Bool, b: Bool, c: Bool, ha: M.Yes(a) -> M.Yes(offers(o, M.Sand{})),
  hb: M.Yes(b) -> M.Yes(offers(o, M.Coal{})), hc: M.Yes(c) -> M.Yes(offers(o, M.Silicon{}))) -> Wanted(o, B.first3(a, b, c)):
  match a b c:
    case True{} y z:
      ha({==})
    case False{} True{} z:
      hb({==})
    case False{} False{} True{}:
      hc({==})
    case False{} False{} False{}:
      Unit{}

def middle_of(+a: Bool, +b: Bool, +c: Bool, e: M.Yes(a && (b && c))) -> M.Yes(b):
  M.left(b, c, M.right(a, b && c, e))

def wants_ok(+ps: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, o: B.Offer, way: B.Way) ->
    Wanted(o, B.wants(ps, cells, f, o, way)):
  match o:
    case B.Offer{+sand, +coal, +silicon, +open, +skip}:
      match way:
        case B.Way{+to, +dir}:
          +ok = {B.bit(open, dir) && Bool.not(B.skipped(skip, to)) : Bool}
          +a = {B.accepts(3n, ps, cells, Some{to}, List.get(&2, B.Part, ps, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{}) : Bool}
          +b = {B.accepts(3n, ps, cells, Some{to}, List.get(&2, B.Part, ps, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{}) : Bool}
          +c = {B.accepts(3n, ps, cells, Some{to}, List.get(&2, B.Part, ps, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}) : Bool}
          first3_ok(B.Offer{sand, coal, silicon, open, skip}, ok && (sand && a), ok && (coal && b), ok && (silicon && c),
            e => middle_of(ok, sand, a, e), e => middle_of(ok, coal, b, e), e => middle_of(ok, silicon, c, e))

def due_ok(now: Bool, +ps: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way) ->
    Wanted(o, B.due(now, ps, cells, f, o, way)):
  match now:
    case True{}:
      wants_ok(ps, cells, f, o, way)
    case False{}:
      Unit{}

def found_ok(-o: B.Offer, item: Maybe<&2, M.Item>, way: B.Way, +k: Nat, rest: Unit -> Maybe<&2, B.Found>,
  ok: Wanted(o, item), next: @u:Unit -> Seen(o, rest(u))) -> Seen(o, B.found(item, way, k, rest)):
  match item:
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          ok
    case None{}:
      next(Unit{})

def seek_ok(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +ps: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From,
  +o: B.Offer) -> Seen(o, B.seek(ways, k, turn, late, ps, cells, f, o)):
  match ways:
    case Nil{}:
      Unit{}
    case Con{+way, +rest}:
      found_ok(o, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ps, cells, f, o, way), way, k,
        u => B.seek(rest, 1n+k, turn, late, ps, cells, f, o),
        due_ok(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ps, cells, f, o, way),
        u => seek_ok(rest, 1n+k, turn, late, ps, cells, f, o))

def or_early_ok(got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +ps: +List<B.Part>, +cells: +List<B.Cell>,
  +f: B.From, +o: B.Offer, ok: Seen(o, got)) -> Seen(o, B.or_early(got, ways, turn, ps, cells, f, o)):
  match got:
    case Some{x}:
      ok
    case None{}:
      seek_ok(ways, 0n, turn, False{}, ps, cells, f, o)

def scan_ok(+ways: +List<B.Way>, +turn: Nat, +ps: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    Seen(o, B.scan(ways, turn, ps, cells, f, o)):
  or_early_ok(B.seek(ways, 0n, turn, True{}, ps, cells, f, o), ways, turn, ps, cells, f, o,
    seek_ok(ways, 0n, turn, True{}, ps, cells, f, o))

# The item that went was on offer, and the budget rose by it at most.
def SentOk(+g: Side, +ps: +List<B.Part>, h: Maybe<&2, Nat>, o: B.Offer, out: Maybe<&2, B.Sent>, base: Nat) -> Data:
  match out:
    case None{}:
      Unit
    case Some{B.Sent{k, +item, v}}:
      M.Both(M.Yes(offers(o, item)), T.Le(bud(g, ps, h, v), Nat.add(iw(g, item), base)))

def emit_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, -o: B.Offer, got: Maybe<&2, B.Found>, +t: B.Tick, +f: B.From,
  +w: B.Work, ok: Seen(o, got)) -> SentOk(g, ps, h, o, B.emit(got, ps, t, f, w), bud(g, ps, h, w)):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, +to, +dir, +item}}:
      (ok, hand_ok(3n, g, ps, h, t, Some{to}, List.get(&2, B.Part, ps, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f,
        item, w, {==}, {==}))

def unload_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat,
  +o: B.Offer, +w: B.Work) -> SentOk(g, ps, h, o, B.unload(ps, t, me, near, turn, o, w), bud(g, ps, h, w)):
  emit_ok(g, ps, h, o, B.scan(near, turn, ps, B.cells_of(w), B.plain(me), o), t, B.plain(me), w,
    scan_ok(near, turn, ps, B.cells_of(w), B.plain(me), o))

def only_ok(i: M.Item, -skip: Maybe<&2, Nat>, item: M.Item, e: M.Yes(offers(B.only(i, skip), item))) -> {item == i : M.Item}:
  match i item:
    case M.Sand{} M.Sand{}:
      {==}
    case M.Sand{} M.Coal{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item}, M.clash(e))
    case M.Sand{} M.Silicon{}:
      Empty.absurd({M.Silicon{} == M.Sand{} : M.Item}, M.clash(e))
    case M.Coal{} M.Sand{}:
      Empty.absurd({M.Sand{} == M.Coal{} : M.Item}, M.clash(e))
    case M.Coal{} M.Coal{}:
      {==}
    case M.Coal{} M.Silicon{}:
      Empty.absurd({M.Silicon{} == M.Coal{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Sand{}:
      Empty.absurd({M.Sand{} == M.Silicon{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Coal{}:
      Empty.absurd({M.Coal{} == M.Silicon{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Silicon{}:
      {==}

# ---- Smelters ----

def zero_bad(+t: M.Timing, +p: U32, fine: Fine(t, p)) -> {M.ones(Bool.not(U32.is_lt(p, full_of(t)))) == 0n : Nat}:
  %Equal.sym(Bool, U32.is_lt(p, full_of(t)), True{}, fine) : {M.ones(Bool.not(_)) == 0n : Nat}
  {==}

def bad_le(+t: M.Timing, +q: U32, +x: Nat, fine: Fine(t, q)) -> T.Le(M.ones(Bool.not(U32.is_lt(q, full_of(t)))), x):
  %Equal.sym(Nat, M.ones(Bool.not(U32.is_lt(q, full_of(t)))), 0n, zero_bad(t, q, fine)) : T.Le(_, x)
  A.zero_le(x)

# An update that doesn't finish the craft.
def warmer(+t: M.Timing, k: Weight, +p: U32, +yes: M.Yes(U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)))) ->
    T.Le(rk(Side{t, k}, M.within(M.rounded((p + unit_of(t) : U32)))), Nat.add(gain_w(Side{t, k}), rk(Side{t, k}, p))):
  match k:
    case OfSilicon{}:
      step_marks(t, p)
    case OfBad{}:
      bad_le(t, M.within(M.rounded((p + unit_of(t) : U32))), M.ones(Bool.not(U32.is_lt(p, full_of(t)))), step_fine(t, p, yes))
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}
    case OfTurn{}:
      {==}

# One that does: a silicon for a coal, two sand and the craft's 39 marks.
def finished(+t: M.Timing, k: Weight, +p: U32, +fine: Fine(t, p),
  +no: M.No(U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)))) ->
    T.Le(Nat.add(iw(Side{t, k}, M.Silicon{}), rk(Side{t, k}, M.within((M.rounded((p + unit_of(t) : U32)) - full_of(t) : U32)))),
      Nat.add(Nat.add(iw(Side{t, k}, M.Coal{}), Nat.add(iw(Side{t, k}, M.Sand{}), iw(Side{t, k}, M.Sand{}))),
        Nat.add(gain_w(Side{t, k}), rk(Side{t, k}, p)))):
  match k:
    case OfSilicon{}:
      craft_marks(t, p, fine, no)
    case OfBad{}:
      bad_le(t, M.within((M.rounded((p + unit_of(t) : U32)) - full_of(t) : U32)), M.ones(Bool.not(U32.is_lt(p, full_of(t)))),
        craft_fine(t, p, fine, no))
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}
    case OfTurn{}:
      {==}

# What a sent silicon leaves: the rest of the smelter, and the work.
def silicon_sent(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +item: M.Item, +v: B.Work, +base: Nat,
  e: M.Both(M.Yes(offers(B.silicon_only(), item)), T.Le(bud(g, ps, h, v), Nat.add(iw(g, item), base)))) ->
    T.Le(bud(g, ps, h, v), Nat.add(iw(g, M.Silicon{}), base)):
  (a, b) = e
  %only_ok(M.Silicon{}, None{}, item, a) : T.Le(bud(g, ps, h, v), Nat.add(iw(g, _), base))
  b

def crafted_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, out: Maybe<&2, B.Sent>, +c: Nat, +s: Nat, +m: Nat, +p: U32,
  +turn: Nat, +w: B.Work, +sent: SentOk(g, ps, h, B.silicon_only(), out, bud(g, ps, h, w))) ->
    Moves(g, ps, h, B.crafted(out, c, s, m, p, turn, w),
      Nat.add(Nat.add(three(g, s, c, m), Nat.add(iw(g, M.Silicon{}), rk(g, p))), bud(g, ps, h, w))):
  match out:
    case Some{B.Sent{k, +item, +v}}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.V{4n}}},
    [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}],
    [three(g, s, c, m),
     rk(g, p),
     iw(g, M.Silicon{}),
     bud(g, ps, h, v),
     bud(g, ps, h, w)],
    (silicon_sent(g, ps, h, item, v, bud(g, ps, h, w), sent), Unit{}), {==})
    case None{}:
      T.lin(T.Claim{T.Plus{T.V{4n}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.V{3n}}},
    [T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}}],
    [three(g, s, c, m),
     rk(g, p),
     iw(g, M.Silicon{}),
     bud(g, ps, h, w),
     Nat.add(three(g, s, c, 1n+m), rk(g, p))],
    (three_silicon(g, s, c, m, rk(g, p)), Unit{}), {==})

def dumped_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, out: Maybe<&2, B.Sent>, +c: Nat, +s: Nat, +m: Nat, +p: U32,
  +turn: Nat, +w: B.Work, +sent: SentOk(g, ps, h, B.silicon_only(), out, bud(g, ps, h, w))) ->
    Moves(g, ps, h, B.dumped(out, c, s, m, p, turn, w),
      Nat.add(Nat.add(three(g, s, c, 1n+m), rk(g, p)), bud(g, ps, h, w))):
  match out:
    case Some{B.Sent{k, +item, +v}}:
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{2n}}}}, T.V{3n}}, T.V{6n}}},
    [T.Claim{T.V{5n}, T.Plus{T.V{4n}, T.V{6n}}}],
    [Nat.mul(s, iw(g, M.Sand{})),
     Nat.mul(c, iw(g, M.Coal{})),
     Nat.mul(m, iw(g, M.Silicon{})),
     rk(g, p),
     iw(g, M.Silicon{}),
     bud(g, ps, h, v),
     bud(g, ps, h, w)],
    (silicon_sent(g, ps, h, item, v, bud(g, ps, h, w), sent), Unit{}), {==})
    case None{}:
      A.le_refl(Nat.add(Nat.add(three(g, s, c, 1n+m), rk(g, p)), bud(g, ps, h, w)))

def heat_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32,
  +turn: Nat, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +fine: Fine(t, p),
  +e: {U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)) == unfinished : Bool}) ->
    Moves(Side{t, k}, ps, h, B.heat(unfinished, c, s, m, M.rounded((p + unit_of(t) : U32)), full_of(t), turn, ps, tk, me, near, w),
      Nat.add(gain_w(Side{t, k}), Nat.add(Nat.add(three(Side{t, k}, 2n+s, 1n+c, m), rk(Side{t, k}, p)), bud(Side{t, k}, ps, h, w)))):
  match unfinished:
    case True{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [three(Side{t, k}, 2n+s, 1n+c, m),
     rk(Side{t, k}, M.within(M.rounded((p + unit_of(t) : U32)))),
     gain_w(Side{t, k}),
     rk(Side{t, k}, p),
     bud(Side{t, k}, ps, h, w)],
    (warmer(t, k, p, e), Unit{}), {==})
    case False{}:
      +z = {M.within((M.rounded((p + unit_of(t) : U32)) - full_of(t) : U32)) : U32}
      moves_le(Side{t, k}, ps, h, B.crafted(B.unload(ps, tk, me, near, turn, B.silicon_only(), w), c, s, m, z, turn, w),
        Nat.add(Nat.add(three(Side{t, k}, s, c, m), Nat.add(iw(Side{t, k}, M.Silicon{}), rk(Side{t, k}, z))), bud(Side{t, k}, ps, h, w)),
        Nat.add(gain_w(Side{t, k}), Nat.add(Nat.add(three(Side{t, k}, 2n+s, 1n+c, m), rk(Side{t, k}, p)), bud(Side{t, k}, ps, h, w))),
        crafted_ok(Side{t, k}, ps, h, B.unload(ps, tk, me, near, turn, B.silicon_only(), w), c, s, m, z, turn, w,
          unload_ok(Side{t, k}, ps, h, tk, me, near, turn, B.silicon_only(), w)),
        T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{7n}, T.Plus{T.V{7n}, T.V{0n}}}, T.Plus{T.Plus{T.V{8n}, T.V{1n}}, T.V{2n}}}, T.V{9n}}, T.V{5n}}}},
    [T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.Plus{T.V{8n}, T.Plus{T.V{7n}, T.V{7n}}}, T.Plus{T.V{6n}, T.V{9n}}}}],
    [Nat.mul(s, iw(Side{t, k}, M.Sand{})),
     Nat.mul(c, iw(Side{t, k}, M.Coal{})),
     Nat.mul(m, iw(Side{t, k}, M.Silicon{})),
     iw(Side{t, k}, M.Silicon{}),
     rk(Side{t, k}, z),
     bud(Side{t, k}, ps, h, w),
     gain_w(Side{t, k}),
     iw(Side{t, k}, M.Sand{}),
     iw(Side{t, k}, M.Coal{}),
     rk(Side{t, k}, p)],
    (finished(t, k, p, fine, e), Unit{}), {==}))

# A smelter that can't work changes nothing.
def idle_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +c: B.Cell, +w: B.Work, +n: Nat) ->
    Moves(g, ps, h, B.Moved{c, w}, Nat.add(n, Nat.add(cw(g, c), bud(g, ps, h, w)))):
  A.le_add_l(n, Nat.add(cw(g, c), bud(g, ps, h, w)))

def cook_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, ready: Bool, coal: Nat, sand: Nat, +made: Nat, +p: U32,
  +turn: Nat, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +fine: Fine(t, p)) ->
    Moves(Side{t, k}, ps, h, B.cook(ready, coal, sand, made, p, turn, unit_of(t), full_of(t), ps, tk, me, near, w),
      Nat.add(Nat.mul(M.ones(ready), gain_w(Side{t, k})),
        Nat.add(Nat.add(three(Side{t, k}, sand, coal, made), rk(Side{t, k}, p)), bud(Side{t, k}, ps, h, w)))):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      %Equal.sym(Nat, Nat.mul(1n, gain_w(Side{t, k})), gain_w(Side{t, k}), A.one_mul(gain_w(Side{t, k}))) :
        Moves(Side{t, k}, ps, h, B.cook(True{}, 1n+c, 2n+s, made, p, turn, unit_of(t), full_of(t), ps, tk, me, near, w),
          Nat.add(_, Nat.add(Nat.add(three(Side{t, k}, 2n+s, 1n+c, made), rk(Side{t, k}, p)), bud(Side{t, k}, ps, h, w))))
      heat_ok(t, k, ps, h, U32.is_lt(M.rounded((p + unit_of(t) : U32)), full_of(t)), c, s, made, p, turn, tk, me, near, w, fine, {==})
    case True{} 1n++c 1n:
      idle_ok(Side{t, k}, ps, h, B.Smelt{1n+c, 1n, made, p, turn}, w, Nat.mul(1n, gain_w(Side{t, k})))
    case True{} 1n++c 0n:
      idle_ok(Side{t, k}, ps, h, B.Smelt{1n+c, 0n, made, p, turn}, w, Nat.mul(1n, gain_w(Side{t, k})))
    case True{} 0n +s:
      idle_ok(Side{t, k}, ps, h, B.Smelt{0n, s, made, p, turn}, w, Nat.mul(1n, gain_w(Side{t, k})))
    case False{} +c +s:
      idle_ok(Side{t, k}, ps, h, B.Smelt{c, s, made, p, turn}, w, 0n)

def dump_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, fire: Bool, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved,
  +b: Nat, ok: Moves(g, ps, h, r, b)) -> Moves(g, ps, h, B.dump(fire, ps, tk, me, near, r), b):
  match fire:
    case False{}:
      ok
    case True{}:
      match r:
        case B.Moved{B.Smelt{+coal, +sand, 1n++made, +p, +turn}, +w}:
          moves_le(g, ps, h, B.dumped(B.unload(ps, tk, me, near, turn, B.silicon_only(), w), coal, sand, made, p, turn, w),
            Nat.add(Nat.add(three(g, sand, coal, 1n+made), rk(g, p)), bud(g, ps, h, w)), b,
            dumped_ok(g, ps, h, B.unload(ps, tk, me, near, turn, B.silicon_only(), w), coal, sand, made, p, turn, w,
              unload_ok(g, ps, h, tk, me, near, turn, B.silicon_only(), w)), ok)
        case B.Moved{B.Smelt{coal, sand, 0n, p, turn}, w}:
          ok
        case B.Moved{B.Belt{load, low, nap}, w}:
          ok
        case B.Moved{B.Held{held, from, gate, age, sand, coal, silicon}, w}:
          ok
        case B.Moved{B.Lanes{seen, e0, n0, w3, s0}, w}:
          ok
        case B.Moved{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}, w}:
          ok
        case B.Moved{B.Flips{e0, n0, w3, s0}, w}:
          ok
        case B.Moved{B.Lift{timer, last, partners}, w}:
          ok
        case B.Moved{B.Tray{last, count, full, cool, warm, turn}, w}:
          ok
        case B.Moved{B.Still{}, w}:
          ok

# ---- Routers and distributors ----

def emptied_ok(+g: Side, item: M.Item, -k: Nat, -sand: Nat, -coal: Nat, -silicon: Nat) ->
    T.Le(cw(g, B.emptied(item, k, sand, coal, silicon)), 0n):
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def hub_send_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, go: Bool, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat,
  +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) ->
    Moves(g, ps, h, B.hub_send(go, ps, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w),
      Nat.add(iw(g, item), bud(g, ps, h, w))):
  match go:
    case True{}:
      +v = {B.hand(3n, ps, t, Some{to}, List.get(&2, B.Part, ps, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w) : B.Work}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.V{0n}, T.K{0n}},
     T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [cw(g, B.emptied(item, 1n+k, sand, coal, silicon)),
     bud(g, ps, h, v),
     iw(g, item),
     bud(g, ps, h, w)],
    (emptied_ok(g, item, 1n+k, sand, coal, silicon), (hand_ok(3n, g, ps, h, t, Some{to}, List.get(&2, B.Part, ps, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, {==}, {==}), Unit{})), {==})
    case False{}:
      A.le_refl(Nat.add(iw(g, item), bud(g, ps, h, w)))

def hub_go_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, B.Found>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat,
  +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work) ->
    Moves(g, ps, h, B.hub_go(got, ps, t, me, item, from, gate, age, sand, coal, silicon, w), Nat.add(iw(g, item), bud(g, ps, h, w))):
  match got:
    case None{}:
      A.le_refl(Nat.add(iw(g, item), bud(g, ps, h, w)))
    case Some{B.Found{+k, +to, +dir, it}}:
      hub_send_ok(g, ps, h, Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, ps, to))), t, me, item, from, gate, age,
        sand, coal, silicon, k, to, dir, w)

def hub_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat,
  +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    Moves(g, ps, h, B.hub(held, from, gate, age, sand, coal, silicon, ps, t, me, near, w), Nat.add(hw(g, held), bud(g, ps, h, w))):
  match held:
    case None{}:
      A.le_refl(bud(g, ps, h, w))
    case Some{+i}:
      hub_go_ok(g, ps, h, B.scan(near, B.cycle(i, sand, coal, silicon), ps, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))),
        t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

# ---- Junctions ----

def PassOk(+g: Side, +ps: +List<B.Part>, h: Maybe<&2, Nat>, x: B.Passed, b: Nat) -> Data:
  match x:
    case B.Passed{rest, w}:
      T.Le(Nat.add(pw(g, rest), bud(g, ps, h, w)), b)

def ripe_give_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, ripe: Bool, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) ->
    Off(g, ps, h, B.ripe_give(ripe, ps, t, to, dir, f, item, w), iw(g, item), bud(g, ps, h, w)):
  match ripe:
    case True{}:
      give_ok(g, ps, h, t, to, dir, f, item, w)
    case False{}:
      Unit{}

def lane_go_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work,
  +sent: Off(g, ps, h, got, iw(g, item), bud(g, ps, h, w))) ->
    PassOk(g, ps, h, B.lane_go(got, item, age, rest, w), Nat.add(Nat.add(iw(g, item), pw(g, rest)), bud(g, ps, h, w))):
  match got:
    case Some{+v}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [pw(g, rest),
     bud(g, ps, h, v),
     iw(g, item),
     bud(g, ps, h, w)],
    (sent, Unit{}), {==})
    case None{}:
      A.le_refl(Nat.add(Nat.add(iw(g, item), pw(g, rest)), bud(g, ps, h, w)))

def lane_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, q: +List<B.Parcel>, +wait: Nat, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work) ->
    PassOk(g, ps, h, B.lane(q, wait, ps, t, to, dir, f, w), Nat.add(pw(g, q), bud(g, ps, h, w))):
  match q:
    case Nil{}:
      A.le_refl(bud(g, ps, h, w))
    case Con{B.Parcel{+item, +age}, +rest}:
      lane_go_ok(g, ps, h, B.ripe_give(Nat.is_le(wait, age), ps, t, to, dir, f, item, w), item, age, rest, w,
        ripe_give_ok(g, ps, h, Nat.is_le(wait, age), t, to, dir, f, item, w))

def older_ok(+g: Side, q: +List<B.Parcel>, +cap: Nat) -> T.Le(pw(g, B.older(q, cap)), pw(g, q)):
  match q:
    case Nil{}:
      {==}
    case Con{B.Parcel{+item, +age}, +rest}:
      A.add_le_add_l(iw(g, item), pw(g, B.older(rest, cap)), pw(g, rest), older_ok(g, rest, cap))

def cross_s_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, x: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) -> Moves(g, ps, h, B.cross_s(x, e, n, w, t), Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, n), pw(g, w))), b)):
  match x:
    case B.Passed{+s, +v}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{9n}}},
    [T.Claim{T.V{0n}, T.V{5n}},
     T.Claim{T.V{1n}, T.V{6n}},
     T.Claim{T.V{2n}, T.V{7n}},
     T.Claim{T.V{3n}, T.V{8n}},
     T.Claim{T.Plus{T.V{8n}, T.V{4n}}, T.V{9n}}],
    [pw(g, B.older(e, 26n)),
     pw(g, B.older(n, 26n)),
     pw(g, B.older(w, 26n)),
     pw(g, B.older(s, 26n)),
     bud(g, ps, h, v),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     b],
    (older_ok(g, e, 26n), (older_ok(g, n, 26n), (older_ok(g, w, 26n), (older_ok(g, s, 26n), (ok, Unit{}))))), {==})

def cross_w_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, x: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) ->
    Moves(g, ps, h, B.cross_w(x, e, n, s, ps, t, me, near), Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, n), pw(g, s))), b)):
  match x:
    case B.Passed{+w, +v}:
      +y = {B.lane(s, 26n, ps, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v) : B.Passed}
      moves_le(g, ps, h, B.cross_s(y, e, n, w, t), Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, n), pw(g, w))), Nat.add(pw(g, s), bud(g, ps, h, v))),
        Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, n), pw(g, s))), b),
        cross_s_ok(g, ps, h, y, e, n, w, t, Nat.add(pw(g, s), bud(g, ps, h, v)),
          lane_ok(g, ps, h, s, 26n, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v)),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}],
    [pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==}))

def cross_n_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, x: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) ->
    Moves(g, ps, h, B.cross_n(x, e, w, s, ps, t, me, near), Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, w), pw(g, s))), b)):
  match x:
    case B.Passed{+n, +v}:
      +y = {B.lane(w, 26n, ps, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v) : B.Passed}
      moves_le(g, ps, h, B.cross_w(y, e, n, s, ps, t, me, near), Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, n), pw(g, s))), Nat.add(pw(g, w), bud(g, ps, h, v))),
        Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, w), pw(g, s))), b),
        cross_w_ok(g, ps, h, y, e, n, s, t, me, near, Nat.add(pw(g, w), bud(g, ps, h, v)),
          lane_ok(g, ps, h, w, 26n, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v)),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}],
    [pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==}))

def cross_e_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, x: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) ->
    Moves(g, ps, h, B.cross_e(x, n, w, s, ps, t, me, near), Nat.add(Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))), b)):
  match x:
    case B.Passed{+e, +v}:
      +y = {B.lane(n, 26n, ps, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v) : B.Passed}
      moves_le(g, ps, h, B.cross_n(y, e, w, s, ps, t, me, near), Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, w), pw(g, s))), Nat.add(pw(g, n), bud(g, ps, h, v))),
        Nat.add(Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))), b),
        cross_n_ok(g, ps, h, y, e, w, s, t, me, near, Nat.add(pw(g, n), bud(g, ps, h, v)),
          lane_ok(g, ps, h, n, 26n, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v)),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{5n}}],
    [pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==}))

def cross_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work) ->
    Moves(g, ps, h, B.cross(e, n, w, s, ps, t, me, near, v),
      Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))), bud(g, ps, h, v))):
  +y = {B.lane(e, 26n, ps, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v) : B.Passed}
  moves_le(g, ps, h, B.cross_e(y, n, w, s, ps, t, me, near), Nat.add(Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))), Nat.add(pw(g, e), bud(g, ps, h, v))),
    Nat.add(Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))), bud(g, ps, h, v)),
    cross_e_ok(g, ps, h, y, n, w, s, t, me, near, Nat.add(pw(g, e), bud(g, ps, h, v)),
      lane_ok(g, ps, h, e, 26n, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v)),
    T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}},
    [],
    [pw(g, e),
     Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))),
     bud(g, ps, h, v)],
    Unit{}, {==}))

# ---- Bridges and phase conveyors ----

def TakenOk(+g: Side, x: B.Taken, b: Nat) -> Data:
  match x:
    case B.Taken{item, sand, coal, silicon, take}:
      T.Le(Nat.add(hw(g, item), three(g, sand, coal, silicon)), b)

def out_sand(+g: Side, +a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.add(iw(g, M.Sand{}), three(g, a, b, c)), three(g, 1n+a, b, c)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}},
    [],
    [iw(g, M.Sand{}),
     Nat.mul(a, iw(g, M.Sand{})),
     Nat.add(Nat.mul(b, iw(g, M.Coal{})), Nat.mul(c, iw(g, M.Silicon{})))],
    Unit{}, {==})

def out_coal(+g: Side, +a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.add(iw(g, M.Coal{}), three(g, a, b, c)), three(g, a, 1n+b, c)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}}},
    [],
    [iw(g, M.Coal{}),
     Nat.mul(a, iw(g, M.Sand{})),
     Nat.mul(b, iw(g, M.Coal{})),
     Nat.mul(c, iw(g, M.Silicon{}))],
    Unit{}, {==})

def out_silicon(+g: Side, +a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.add(iw(g, M.Silicon{}), three(g, a, b, c)), three(g, a, b, 1n+c)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}},
    [],
    [iw(g, M.Silicon{}),
     Nat.mul(a, iw(g, M.Sand{})),
     Nat.mul(b, iw(g, M.Coal{})),
     Nat.mul(c, iw(g, M.Silicon{}))],
    Unit{}, {==})

def take_sand_ok(+g: Side, sand: Nat, coal: Nat, silicon: Nat) -> TakenOk(g, B.take_sand(sand, coal, silicon), three(g, sand, coal, silicon)):
  match sand coal silicon:
    case 1n++p +c +s:
      out_sand(g, p, c, s)
    case 0n 1n++p +s:
      out_coal(g, 0n, p, s)
    case 0n 0n 1n++p:
      out_silicon(g, 0n, 0n, p)
    case 0n 0n 0n:
      {==}

def take_coal_ok(+g: Side, coal: Nat, silicon: Nat, sand: Nat) -> TakenOk(g, B.take_coal(coal, silicon, sand), three(g, sand, coal, silicon)):
  match coal silicon sand:
    case 1n++p +s +a:
      out_coal(g, a, p, s)
    case 0n 1n++p +a:
      out_silicon(g, a, 0n, p)
    case 0n 0n 1n++p:
      out_sand(g, p, 0n, 0n)
    case 0n 0n 0n:
      {==}

def take_silicon_ok(+g: Side, silicon: Nat, sand: Nat, coal: Nat) -> TakenOk(g, B.take_silicon(silicon, sand, coal), three(g, sand, coal, silicon)):
  match silicon sand coal:
    case 1n++p +a +c:
      out_silicon(g, a, c, p)
    case 0n 1n++p +c:
      out_sand(g, p, c, 0n)
    case 0n 0n 1n++p:
      out_coal(g, 0n, p, 0n)
    case 0n 0n 0n:
      {==}

def take3_ok(+g: Side, take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> TakenOk(g, B.take3(take, sand, coal, silicon), three(g, sand, coal, silicon)):
  match take:
    case M.Sand{}:
      take_sand_ok(g, sand, coal, silicon)
    case M.Coal{}:
      take_coal_ok(g, coal, silicon, sand)
    case M.Silicon{}:
      take_silicon_ok(g, silicon, sand, coal)

def room_take_ok(+g: Side, room: Bool, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) ->
    TakenOk(g, B.room_take(room, take, sand, coal, silicon), three(g, sand, coal, silicon)):
  match room:
    case True{}:
      take3_ok(g, take, sand, coal, silicon)
    case False{}:
      A.le_refl(three(g, sand, coal, silicon))

def pushed_ok(+g: Side, item: Maybe<&2, M.Item>, +buffer: +List<B.Parcel>) -> T.Le(pw(g, B.pushed(item, buffer)), Nat.add(hw(g, item), pw(g, buffer))):
  match item:
    case Some{+i}:
      add_ok(g, buffer, i, 0n)
    case None{}:
      A.le_refl(pw(g, buffer))

def bridge_out_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, beat: Bool, +q: +List<B.Parcel>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) ->
    PassOk(g, ps, h, B.bridge_out(beat, q, ps, t, me, to, dir, w), Nat.add(pw(g, q), bud(g, ps, h, w))):
  match beat:
    case True{}:
      lane_ok(g, ps, h, q, 74n, t, Some{to}, dir, B.linked(me), w)
    case False{}:
      A.le_refl(Nat.add(pw(g, q), bud(g, ps, h, w)))

def bridge_done_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, x: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +b: Nat, +ok: PassOk(g, ps, h, x, b)) ->
    Moves(g, ps, h, B.bridge_done(x, sand, coal, silicon, take, turn), Nat.add(three(g, sand, coal, silicon), b)):
  match x:
    case B.Passed{+rest, +v}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}],
    [three(g, sand, coal, silicon),
     pw(g, rest),
     bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==})

def bridge_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, x: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +b: Nat,
  +ok: TakenOk(g, x, b)) -> Moves(g, ps, h, B.bridge(x, buffer, turn, ps, t, me, to, dir, w), Nat.add(Nat.add(b, pw(g, buffer)), bud(g, ps, h, w))):
  match x:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      +q = {B.pushed(item, buffer) : +List<B.Parcel>}
      +y = {B.bridge_out(B.beat_of(t), q, ps, t, me, to, dir, w) : B.Passed}
      moves_le(g, ps, h, B.bridge_done(y, sand, coal, silicon, take, turn),
        Nat.add(three(g, sand, coal, silicon), Nat.add(pw(g, q), bud(g, ps, h, w))), Nat.add(Nat.add(b, pw(g, buffer)), bud(g, ps, h, w)),
        bridge_done_ok(g, ps, h, y, sand, coal, silicon, take, turn, Nat.add(pw(g, q), bud(g, ps, h, w)),
          bridge_out_ok(g, ps, h, B.beat_of(t), q, t, me, to, dir, w)),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{4n}}},
     T.Claim{T.Plus{T.V{5n}, T.V{0n}}, T.V{3n}}],
    [three(g, sand, coal, silicon),
     pw(g, q),
     bud(g, ps, h, w),
     b,
     pw(g, buffer),
     hw(g, item)],
    (pushed_ok(g, item, buffer), (ok, Unit{})), {==}))

def phase_back_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work,
  +sent: Off(g, ps, h, got, iw(g, i), bud(g, ps, h, w))) ->
    Moves(g, ps, h, B.phase_back(got, i, sand, coal, silicon, take, turn, count, w),
      Nat.add(Nat.add(iw(g, i), three(g, sand, coal, silicon)), bud(g, ps, h, w))):
  match got:
    case Some{+v}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [three(g, sand, coal, silicon),
     bud(g, ps, h, v),
     iw(g, i),
     bud(g, ps, h, w)],
    (sent, Unit{}), {==})
    case None{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}],
    [cw(g, B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})),
     bud(g, ps, h, w),
     iw(g, i),
     three(g, sand, coal, silicon)],
    (stock_add_ok(g, i, sand, coal, silicon, take, turn, Nil{}, count, True{}), Unit{}), {==})

def phase_sent_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, x: B.Taken, +count: Nat, +turn: Nat, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +b: Nat, +ok: TakenOk(g, x, b)) ->
    Moves(g, ps, h, B.phase_sent(x, count, turn, ps, t, me, to, dir, w), Nat.add(b, bud(g, ps, h, w))):
  match x:
    case B.Taken{item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{1n}}},
    [T.Claim{T.V{0n}, T.V{2n}}],
    [three(g, sand, coal, silicon),
     bud(g, ps, h, w),
     b],
    (ok, Unit{}), {==})
        case Some{+i}:
          moves_le(g, ps, h, B.phase_back(B.give(ps, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w),
            Nat.add(Nat.add(iw(g, i), three(g, sand, coal, silicon)), bud(g, ps, h, w)), Nat.add(b, bud(g, ps, h, w)),
            phase_back_ok(g, ps, h, B.give(ps, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w,
              give_ok(g, ps, h, t, Some{to}, dir, B.linked(me), i, w)),
            A.add_le_add_r(Nat.add(iw(g, i), three(g, sand, coal, silicon)), b, bud(g, ps, h, w), ok))

def phase_go_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +t: B.Tick, +me: Nat, +to: Nat,
  +dir: Game.Rot, +w: B.Work) ->
    Moves(g, ps, h, B.phase_go(now, count, take, sand, coal, silicon, turn, ps, t, me, to, dir, w), Nat.add(three(g, sand, coal, silicon), bud(g, ps, h, w))):
  match now:
    case False{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{1n}}},
    [],
    [three(g, sand, coal, silicon),
     bud(g, ps, h, w)],
    Unit{}, {==})
    case True{}:
      phase_sent_ok(g, ps, h, B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, t, me, to, dir, w, three(g, sand, coal, silicon),
        take3_ok(g, take, sand, coal, silicon))

def add_right(+i: Nat, +a: Nat, +b: Nat, +x: Nat, +ok: T.Le(Nat.add(i, a), b)) -> T.Le(Nat.add(i, Nat.add(a, x)), Nat.add(b, x)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}],
    [i,
     a,
     b,
     x],
    (ok, Unit{}), {==})

def stock_less_ok(+g: Side, item: M.Item, sand: Nat, coal: Nat, silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat,
  -open: B.Sides, e: M.Yes(offers(B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}, item))) ->
    T.Le(Nat.add(iw(g, item), cw(g, B.stock_less(item, sand, coal, silicon, take, turn, buffer, count))), Nat.add(three(g, sand, coal, silicon), pw(g, buffer))):
  match item sand coal silicon:
    case M.Sand{} 0n +b +c:
      Empty.absurd(T.Le(Nat.add(iw(g, M.Sand{}), cw(g, B.stock_less(M.Sand{}, 0n, b, c, take, turn, buffer, count))), Nat.add(three(g, 0n, b, c), pw(g, buffer))), M.clash(e))
    case M.Sand{} 1n +b +c:
      add_right(iw(g, M.Sand{}), three(g, 0n, b, c), three(g, 1n, b, c), pw(g, buffer), out_sand(g, 0n, b, c))
    case M.Sand{} 2n++p +b +c:
      add_right(iw(g, M.Sand{}), three(g, 1n+p, b, c), three(g, 2n+p, b, c), pw(g, buffer), out_sand(g, 1n+p, b, c))
    case M.Coal{} +a 0n +c:
      Empty.absurd(T.Le(Nat.add(iw(g, M.Coal{}), cw(g, B.stock_less(M.Coal{}, a, 0n, c, take, turn, buffer, count))), Nat.add(three(g, a, 0n, c), pw(g, buffer))), M.clash(e))
    case M.Coal{} +a 1n +c:
      add_right(iw(g, M.Coal{}), three(g, a, 0n, c), three(g, a, 1n, c), pw(g, buffer), out_coal(g, a, 0n, c))
    case M.Coal{} +a 2n++p +c:
      add_right(iw(g, M.Coal{}), three(g, a, 1n+p, c), three(g, a, 2n+p, c), pw(g, buffer), out_coal(g, a, 1n+p, c))
    case M.Silicon{} +a +b 0n:
      Empty.absurd(T.Le(Nat.add(iw(g, M.Silicon{}), cw(g, B.stock_less(M.Silicon{}, a, b, 0n, take, turn, buffer, count))), Nat.add(three(g, a, b, 0n), pw(g, buffer))), M.clash(e))
    case M.Silicon{} +a +b 1n:
      add_right(iw(g, M.Silicon{}), three(g, a, b, 0n), three(g, a, b, 1n), pw(g, buffer), out_silicon(g, a, b, 0n))
    case M.Silicon{} +a +b 2n++p:
      add_right(iw(g, M.Silicon{}), three(g, a, b, 1n+p), three(g, a, b, 2n+p), pw(g, buffer), out_silicon(g, a, b, 1n+p))

def out_go_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat,
  -open: B.Sides, +w: B.Work, ok: SentOk(g, ps, h, B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}, got, bud(g, ps, h, w))) ->
    Moves(g, ps, h, B.out_go(got, sand, coal, silicon, take, turn, buffer, count, w),
      Nat.add(Nat.add(three(g, sand, coal, silicon), pw(g, buffer)), bud(g, ps, h, w))):
  match got:
    case None{}:
      A.le_refl(Nat.add(Nat.add(three(g, sand, coal, silicon), pw(g, buffer)), bud(g, ps, h, w)))
    case Some{B.Sent{+k, +item, +v}}:
      (+a, +b) = ok
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{2n}},
     T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}],
    [cw(g, B.stock_less(item, sand, coal, silicon, take, k, buffer, count)),
     bud(g, ps, h, v),
     Nat.add(three(g, sand, coal, silicon), pw(g, buffer)),
     bud(g, ps, h, w),
     iw(g, item)],
    (stock_less_ok(g, item, sand, coal, silicon, take, k, buffer, count, open, a), (b, Unit{})), {==})

def span_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat,
  +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +t: B.Tick, +me: Nat, +w: B.Work) ->
    Moves(g, ps, h, B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, ps, t, me, w),
      Nat.add(Nat.add(three(g, sand, coal, silicon), pw(g, buffer)), bud(g, ps, h, w))):
  match to:
    case None{}:
      +o = {B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}} : B.Offer}
      +x = {B.scan(near, turn, ps, B.cells_of(w), B.plain(me), o) : Maybe<&2, B.Found>}
      out_go_ok(g, ps, h, B.emit(x, ps, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, open, w,
        emit_ok(g, ps, h, o, x, t, B.plain(me), w, scan_ok(near, turn, ps, B.cells_of(w), B.plain(me), o)))
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          moves_le(g, ps, h, B.bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, ps, t, me, k, d, w),
            Nat.add(Nat.add(three(g, sand, coal, silicon), pw(g, B.older(buffer, 74n))), bud(g, ps, h, w)),
            Nat.add(Nat.add(three(g, sand, coal, silicon), pw(g, buffer)), bud(g, ps, h, w)),
            bridge_ok(g, ps, h, B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, t, me, k, d, w,
              three(g, sand, coal, silicon), room_take_ok(g, Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon)),
            T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}},
    [T.Claim{T.V{1n}, T.V{3n}}],
    [three(g, sand, coal, silicon),
     pw(g, B.older(buffer, 74n)),
     bud(g, ps, h, w),
     pw(g, buffer)],
    (older_ok(g, buffer, 74n), Unit{}), {==}))
        case True{}:
          +n = {Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}
          moves_le(g, ps, h, B.phase_go(Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, ps, t, me, k, d, w),
            Nat.add(three(g, sand, coal, silicon), bud(g, ps, h, w)), Nat.add(Nat.add(three(g, sand, coal, silicon), pw(g, buffer)), bud(g, ps, h, w)),
            phase_go_ok(g, ps, h, Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, t, me, k, d, w),
            T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}},
    [],
    [three(g, sand, coal, silicon),
     bud(g, ps, h, w),
     pw(g, buffer)],
    Unit{}, {==}))

# ---- Unloaders ----

# An unloader takes the item from its source after it has handed it on, so
# the source must still hold one then.
def holds(k: M.Item, c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Smelt{coal, sand, made, progress, turn}}:
      Bool.not(Nat.is_eq(B.pick3(k, sand, coal, made), 0n))
    case Some{B.Tray{last, count, full, cool, warm, turn}}:
      B.is_item(last, k) && Bool.not(Nat.is_eq(count, 0n))
    case o:
      False{}

def at(+cells: +List<B.Cell>, i: Nat) -> Maybe<&2, B.Cell>:
  List.get(&2, B.Cell, cells, i)

def GotHolds(k: M.Item, got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{c}:
      M.Yes(holds(k, Some{c}))

def guard_holds(k: M.Item, ok: Bool, -c: B.Cell, e: M.Yes(holds(k, Some{c}))) -> GotHolds(k, B.guard(ok, c)):
  match ok:
    case True{}:
      e
    case False{}:
      Unit{}

def oven_holds(+coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, item: M.Item, k: M.Item,
  e: M.Yes(Bool.not(Nat.is_eq(B.pick3(k, sand, coal, made), 0n)))) -> GotHolds(k, B.oven_take(coal, sand, made, p, turn, item)):
  match item k:
    case M.Sand{} M.Sand{}:
      guard_holds(M.Sand{}, Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, p, turn}, {==})
    case M.Sand{} M.Coal{}:
      guard_holds(M.Coal{}, Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, p, turn}, e)
    case M.Sand{} M.Silicon{}:
      guard_holds(M.Silicon{}, Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, p, turn}, e)
    case M.Coal{} M.Sand{}:
      guard_holds(M.Sand{}, Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, p, turn}, e)
    case M.Coal{} M.Coal{}:
      guard_holds(M.Coal{}, Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, p, turn}, {==})
    case M.Coal{} M.Silicon{}:
      guard_holds(M.Silicon{}, Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, p, turn}, e)
    case M.Silicon{} M.Sand{}:
      Unit{}
    case M.Silicon{} M.Coal{}:
      Unit{}
    case M.Silicon{} M.Silicon{}:
      Unit{}

def tray_in_holds(+k: M.Item, ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat,
  h: M.Yes(ok) -> M.Yes(M.same_item(item, k))) -> GotHolds(k, B.tray_in(ok, item, count, cool, warm, turn)):
  match ok:
    case True{}:
      M.joined(M.same_item(item, k), True{}, h({==}), {==})
    case False{}:
      Unit{}

def same_last(+k: M.Item, last: Maybe<&2, M.Item>, +item: M.Item, empty: Bool, a: M.Yes(B.is_item(last, k)), b: M.Yes(Bool.not(empty)),
  c: M.Yes(empty || B.is_item(last, item))) -> M.Yes(M.same_item(item, k)):
  match last:
    case None{}:
      Empty.absurd(M.Yes(M.same_item(item, k)), M.clash(a))
    case Some{+i}:
      match empty:
        case True{}:
          Empty.absurd(M.Yes(M.same_item(item, k)), M.clash(b))
        case False{}:
          %M.item_sound(i, item, c) : M.Yes(M.same_item(_, k))
          a

def tray_holds(+k: M.Item, +dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat,
  +f: B.From, +item: M.Item, +e: M.Yes(B.is_item(last, k) && Bool.not(Nat.is_eq(count, 0n)))) ->
    GotHolds(k, B.tray_take(dock, front, last, count, cool, warm, turn, f, item)):
  +a = {B.loads(dock) : Bool}
  +b = {Nat.is_eq(warm, 0n) : Bool}
  +c = {Nat.is_eq(count, 0n) || B.is_item(last, item) : Bool}
  +d = {Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))) : Bool}
  tray_in_holds(k, a && (b && (c && d)), item, count, cool, warm, turn, ok =>
    same_last(k, last, item, Nat.is_eq(count, 0n), M.left(B.is_item(last, k), Bool.not(Nat.is_eq(count, 0n)), e),
      M.right(B.is_item(last, k), Bool.not(Nat.is_eq(count, 0n)), e), M.left(c, d, M.right(b, c && d, M.right(a, b && (c && d), ok)))))

def take_holds(+k: M.Item, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool,
  +e: M.Yes(holds(k, cell))) -> GotHolds(k, B.take(part, cell, dir, f, item, tock)):
  match part:
    case None{}:
      Unit{}
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{+load, +low, +nap}}:
          Empty.absurd(GotHolds(k, B.take(Some{B.Track{speed, armored, rot, front, aligned}}, Some{B.Belt{load, low, nap}}, dir, f, item, tock)), M.clash(e))
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
          oven_holds(coal, sand, made, progress, turn, item, k, e)
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Hub{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}}:
          Empty.absurd(GotHolds(k, B.take(Some{B.Hub{near}}, Some{B.Held{held, from, gate, age, sand, coal, silicon}}, dir, f, item, tock)), M.clash(e))
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Cross{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{+seen, +e0, +n0, +w3, +s0}}:
          Empty.absurd(GotHolds(k, B.take(Some{B.Cross{near}}, Some{B.Lanes{seen, e0, n0, w3, s0}}, dir, f, item, tock)), M.clash(e))
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}}:
          Empty.absurd(GotHolds(k, B.take(Some{B.Span{phase, powered, to, open, near}}, Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, dir, f, item, tock)), M.clash(e))
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Gate{+kind, +set, +near}}:
      Unit{}
    case Some{B.Lifter{+set, +unit, +full}}:
      Unit{}
    case Some{B.Stack{+dock, +front, +near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e0, n0, w3, s0}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          tray_holds(k, dock, front, last, count, cool, warm, turn, f, item, e)
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Sink{}}:
      Unit{}
    case Some{B.Fixed{}}:
      Unit{}

def set_holds(xs: +List<B.Cell>, +i: Nat, +c: B.Cell, +j: Nat, +k: M.Item,
  hyp: M.Yes(holds(k, at(xs, i))) -> M.Yes(holds(k, Some{c})), +e: M.Yes(holds(k, at(xs, j)))) ->
    M.Yes(holds(k, at(List.set(&2, B.Cell, xs, i, c), j))):
  match xs i j:
    case Nil{} _ _:
      e
    case Con{x, t} 0n 0n:
      hyp(e)
    case Con{x, t} 0n 1n+j:
      e
    case Con{x, t} 1n+i 0n:
      e
    case Con{x, +t} 1n++i 1n++j:
      set_holds(t, i, c, j, k, hyp, e)

def lose_holds(w: B.Work, +j: Nat, +k: M.Item, e: M.Yes(holds(k, at(B.cells_of(w), j)))) -> M.Yes(holds(k, at(B.cells_of(B.lose(w)), j))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      e

def put_holds(+i: Nat, +c: B.Cell, -woke: Bool, w: B.Work, +j: Nat, +k: M.Item,
  hyp: M.Yes(holds(k, at(B.cells_of(w), i))) -> M.Yes(holds(k, Some{c})), +e: M.Yes(holds(k, at(B.cells_of(w), j)))) ->
    M.Yes(holds(k, at(B.cells_of(B.put(i, c, woke, w)), j))):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      set_holds(cells, i, c, j, k, hyp, e)

def stored_holds(got: Maybe<&2, B.Cell>, -woke: Bool, me: Maybe<&2, Nat>, +w: B.Work, +j: Nat, +k: M.Item,
  hyp: M.Yes(holds(k, B.cell_at(B.cells_of(w), me))) -> GotHolds(k, got), +e: M.Yes(holds(k, at(B.cells_of(w), j)))) ->
    M.Yes(holds(k, at(B.cells_of(B.stored(got, woke, me, w)), j))):
  match got:
    case None{}:
      lose_holds(w, j, k, e)
    case Some{+c}:
      match me:
        case None{}:
          lose_holds(w, j, k, e)
        case Some{+i}:
          put_holds(i, c, woke, w, j, k, hyp, e)

def ship_holds(item: M.Item, w: B.Work, +j: Nat, +k: M.Item, e: M.Yes(holds(k, at(B.cells_of(w), j)))) ->
    M.Yes(holds(k, at(B.cells_of(B.ship(item, w)), j))):
  match item w:
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      e
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      e
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      e

def flip_holds(+me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: B.Work, +j: Nat, +k: M.Item,
  no: M.Yes(holds(k, B.cell_at(B.cells_of(w), me))) -> Empty, +e: M.Yes(holds(k, at(B.cells_of(w), j)))) ->
    M.Yes(holds(k, at(B.cells_of(B.flip(me, p, f, w)), j))):
  match p:
    case B.Stay{}:
      e
    case B.Go{turn, x}:
      match x:
        case None{}:
          e
        case Some{+d}:
          stored_holds(Some{B.toggle(f, d)}, False{}, me, w, j, k,
            z => Empty.absurd(GotHolds(k, Some{B.toggle(f, d)}), no(z)), e)

def plain_holds(+t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From,
  +item: M.Item, +w: B.Work, +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}, +j: Nat, +k: M.Item,
  +e: M.Yes(holds(k, at(B.cells_of(w), j)))) ->
    M.Yes(holds(k, at(B.cells_of(B.stored(B.take(part, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w)), j))):
  stored_holds(B.take(part, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, j, k,
    z => take_holds(k, part, cell, dir, f, item, B.tock_of(t),
      (%Equal.sym(Maybe<&2, B.Cell>, cell, B.cell_at(B.cells_of(w), me), ec) : M.Yes(holds(k, _))
       z)), e)

# Handing over takes nothing out of any smelter or stack.
def hand_holds(fuel: Nat, +ps: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>,
  +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}, +j: Nat, +k: M.Item,
  +e: M.Yes(holds(k, at(B.cells_of(w), j)))) -> M.Yes(holds(k, at(B.cells_of(B.hand(fuel, ps, t, me, part, cell, dir, f, item, w)), j))):
  match fuel:
    case 0n:
      lose_holds(w, j, k, e)
    case 1n++p:
      match part:
        case None{}:
          plain_holds(t, me, None{}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
          plain_holds(t, me, Some{B.Track{speed, armored, rot, front, aligned}}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Oven{+powered, +gain, +full, +near}}:
          plain_holds(t, me, Some{B.Oven{powered, gain, full, near}}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Hub{+near}}:
          plain_holds(t, me, Some{B.Hub{near}}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Cross{+near}}:
          plain_holds(t, me, Some{B.Cross{near}}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Span{+phase, +powered, +to, +open, +near}}:
          plain_holds(t, me, Some{B.Span{phase, powered, to, open, near}}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case None{}:
              lose_holds(w, j, k, e)
            case Some{B.Belt{load, low, nap}}:
              lose_holds(w, j, k, e)
            case Some{B.Smelt{coal, sand, made, progress, turn}}:
              lose_holds(w, j, k, e)
            case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
              lose_holds(w, j, k, e)
            case Some{B.Lanes{seen, e0, n0, w3, s0}}:
              lose_holds(w, j, k, e)
            case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
              lose_holds(w, j, k, e)
            case Some{B.Flips{+e1, +n1, +w1, +s1}}:
              +pick = {picked(p, ps, me, kind, set, near, e1, n1, w1, s1, dir, f, item, w) : B.Pick}
              +v = {B.flip(me, pick, B.Sides{e1, n1, w1, s1}, w) : B.Work}
              hand_holds(p, ps, t, B.target(near, pick), B.part_at(ps, B.target(near, pick)), B.cell_at(B.cells_of(v), B.target(near, pick)),
                B.heading(pick, dir), B.onward(me, kind, f), item, v, {==}, j, k,
                flip_holds(me, pick, B.Sides{e1, n1, w1, s1}, w, j, k, z => M.clash(
                  (%Equal.sym(Maybe<&2, B.Cell>, Some{B.Flips{e1, n1, w1, s1}}, B.cell_at(B.cells_of(w), me), ec) : M.Yes(holds(k, _))
                   z)), e))
            case Some{B.Lift{timer, last, partners}}:
              lose_holds(w, j, k, e)
            case Some{B.Tray{last, count, full, cool, warm, turn}}:
              lose_holds(w, j, k, e)
            case Some{B.Still{}}:
              lose_holds(w, j, k, e)
        case Some{B.Lifter{+set, +unit, +full}}:
          plain_holds(t, me, Some{B.Lifter{set, unit, full}}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Stack{+dock, +front, +near}}:
          plain_holds(t, me, Some{B.Stack{dock, front, near}}, cell, dir, f, item, w, ec, j, k, e)
        case Some{B.Sink{}}:
          ship_holds(item, w, j, k, e)
        case Some{B.Fixed{}}:
          plain_holds(t, me, Some{B.Fixed{}}, cell, dir, f, item, w, ec, j, k, e)

def WorkHolds(got: Maybe<&2, B.Work>, j: Nat, k: M.Item) -> Data:
  match got:
    case None{}:
      Unit
    case Some{v}:
      M.Yes(holds(k, at(B.cells_of(v), j)))

def sent_holds(ok: Bool, +ps: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  +j: Nat, +k: M.Item, +e: M.Yes(holds(k, at(B.cells_of(w), j)))) -> WorkHolds(B.sent(ok, ps, t, to, dir, f, item, w), j, k):
  match ok:
    case True{}:
      hand_holds(3n, ps, t, to, B.part_at(ps, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, {==}, j, k, e)
    case False{}:
      Unit{}

# ---- Taking an item out ----

def tot_drop(+g: Side, xs: +List<B.Cell>, +j: Nat, +r: B.Cell, +k: Nat, +hyp: T.Le(Nat.add(k, cw(g, r)), cwm(g, at(xs, j)))) ->
    T.Le(Nat.add(k, tot(g, List.set(&2, B.Cell, xs, j, r))), tot(g, xs)):
  match xs j:
    case Nil{} _:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}],
    [k,
     cw(g, r)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{2n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}],
    [k,
     cw(g, r),
     tot(g, t),
     cw(g, x)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 1n++i:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.Plus{T.V{3n}, T.V{2n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}],
    [k,
     tot(g, List.set(&2, B.Cell, t, i, r)),
     tot(g, t),
     cw(g, x)],
    (tot_drop(g, t, i, r, k, hyp), Unit{}), {==})

def ex_drop(+g: Side, xs: +List<B.Cell>, +i: Nat, +j: Nat, +r: B.Cell, +k: Nat, +hyp: T.Le(Nat.add(k, cw(g, r)), cwm(g, at(xs, j))),
  ne: M.No(Nat.is_eq(i, j))) -> T.Le(Nat.add(k, ex(g, List.set(&2, B.Cell, xs, j, r), i)), ex(g, xs, i)):
  match xs i j:
    case Nil{} _ _:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}],
    [k,
     cw(g, r)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 0n 0n:
      Empty.absurd(T.Le(Nat.add(k, tot(g, t)), tot(g, t)), A.true_false(ne))
    case Con{+x, +t} 0n 1n++j:
      tot_drop(g, t, j, r, k, hyp)
    case Con{+x, +t} 1n++i 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{2n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}],
    [k,
     cw(g, r),
     ex(g, t, i),
     cw(g, x)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 1n++i 1n++j:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.Plus{T.V{3n}, T.V{2n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}],
    [k,
     ex(g, List.set(&2, B.Cell, t, j, r), i),
     ex(g, t, i),
     cw(g, x)],
    (ex_drop(g, t, i, j, r, k, hyp, ne), Unit{}), {==})

def Less(+g: Side, got: Maybe<&2, B.Cell>, k: Nat, old: Nat) -> Data:
  match got:
    case None{}:
      M.Yes(False{})
    case Some{r}:
      T.Le(Nat.add(k, cw(g, r)), old)

def less_tray(+g: Side, +last: Maybe<&2, M.Item>, count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +item: M.Item,
  +e: M.Yes(B.is_item(last, item) && Bool.not(Nat.is_eq(count, 0n)))) ->
    Less(g, B.less_one(Some{B.Tray{last, count, full, cool, warm, turn}}, item), iw(g, item), stackw(g, full, last, count)):
  match count:
    case 0n:
      Empty.absurd(Less(g, B.less_one(Some{B.Tray{last, 0n, full, cool, warm, turn}}, item), iw(g, item), stackw(g, full, last, 0n)),
        M.clash(M.right(B.is_item(last, item), False{}, e)))
    case 1n:
      %is_item_weight(g, last, item, M.left(B.is_item(last, item), True{}, e)) : T.Le(Nat.add(_, 0n), stackw(g, full, last, 1n))
      stackw_least(g, full, last, 1n)
    case 2n++p:
      %is_item_weight(g, last, item, M.left(B.is_item(last, item), True{}, e)) :
        T.Le(Nat.add(_, Nat.mul(1n+p, kindw(g, last))), stackw(g, full, last, 2n+p))
      stackw_least(g, full, last, 2n+p)

def less_smelt(+g: Side, item: M.Item, coal: Nat, sand: Nat, made: Nat, +p: U32, +turn: Nat,
  e: M.Yes(Bool.not(Nat.is_eq(B.pick3(item, sand, coal, made), 0n)))) ->
    Less(g, B.less_one(Some{B.Smelt{coal, sand, made, p, turn}}, item), iw(g, item), Nat.add(three(g, sand, coal, made), rk(g, p))):
  match item coal sand made:
    case M.Coal{} 0n +s +m:
      Empty.absurd(Less(g, B.less_one(Some{B.Smelt{0n, s, m, p, turn}}, M.Coal{}), iw(g, M.Coal{}), Nat.add(three(g, s, 0n, m), rk(g, p))), M.clash(e))
    case M.Coal{} 1n +s +m:
      add_right(iw(g, M.Coal{}), three(g, s, 0n, m), three(g, s, 1n, m), rk(g, p), out_coal(g, s, 0n, m))
    case M.Coal{} 2n++q +s +m:
      add_right(iw(g, M.Coal{}), three(g, s, 1n+q, m), three(g, s, 2n+q, m), rk(g, p), out_coal(g, s, 1n+q, m))
    case M.Sand{} +c 0n +m:
      Empty.absurd(Less(g, B.less_one(Some{B.Smelt{c, 0n, m, p, turn}}, M.Sand{}), iw(g, M.Sand{}), Nat.add(three(g, 0n, c, m), rk(g, p))), M.clash(e))
    case M.Sand{} +c 1n +m:
      add_right(iw(g, M.Sand{}), three(g, 0n, c, m), three(g, 1n, c, m), rk(g, p), out_sand(g, 0n, c, m))
    case M.Sand{} +c 2n++q +m:
      add_right(iw(g, M.Sand{}), three(g, 1n+q, c, m), three(g, 2n+q, c, m), rk(g, p), out_sand(g, 1n+q, c, m))
    case M.Silicon{} +c +s 0n:
      Empty.absurd(Less(g, B.less_one(Some{B.Smelt{c, s, 0n, p, turn}}, M.Silicon{}), iw(g, M.Silicon{}), Nat.add(three(g, s, c, 0n), rk(g, p))), M.clash(e))
    case M.Silicon{} +c +s 1n:
      add_right(iw(g, M.Silicon{}), three(g, s, c, 0n), three(g, s, c, 1n), rk(g, p), out_silicon(g, s, c, 0n))
    case M.Silicon{} +c +s 2n++q:
      add_right(iw(g, M.Silicon{}), three(g, s, c, 1n+q), three(g, s, c, 2n+q), rk(g, p), out_silicon(g, s, c, 1n+q))

def less_ok(+g: Side, c: Maybe<&2, B.Cell>, +item: M.Item, +e: M.Yes(holds(item, c))) -> Less(g, B.less_one(c, item), iw(g, item), cwm(g, c)):
  match c:
    case None{}:
      e
    case Some{B.Smelt{+coal, +sand, +made, +p, +turn}}:
      less_smelt(g, item, coal, sand, made, p, turn, e)
    case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
      less_tray(g, last, count, full, cool, warm, turn, item, e)
    case Some{B.Belt{load, low, nap}}:
      e
    case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
      e
    case Some{B.Lanes{seen, e0, n0, w3, s0}}:
      e
    case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
      e
    case Some{B.Flips{e0, n0, w3, s0}}:
      e
    case Some{B.Lift{timer, last, partners}}:
      e
    case Some{B.Still{}}:
      e

def put_less(+g: Side, +ps: +List<B.Part>, +me: Nat, +i: Nat, +c: B.Cell, w: B.Work, +k: Nat,
  +hyp: T.Le(Nat.add(k, cw(g, c)), cwm(g, at(B.cells_of(w), i))), ne: M.No(Nat.is_eq(me, i))) ->
    T.Le(Nat.add(k, bud(g, ps, Some{me}, B.put(i, c, False{}, w))), bud(g, ps, Some{me}, w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}],
    [k,
     Nat.mul(sold, iw(g, M.Silicon{})),
     ex(g, List.set(&2, B.Cell, cells, i, c), me),
     Nat.add(turns(todo_w(g), ps, todo), turns(done_w(g), ps, done)),
     ex(g, cells, me)],
    (ex_drop(g, cells, me, i, c, k, hyp, ne), Unit{}), {==})

def stored_less(+g: Side, +ps: +List<B.Part>, +me: Nat, got: Maybe<&2, B.Cell>, +i: Nat, +w: B.Work, +k: Nat,
  +hyp: Less(g, got, k, cwm(g, at(B.cells_of(w), i))), ne: M.No(Nat.is_eq(me, i))) ->
    T.Le(Nat.add(k, bud(g, ps, Some{me}, B.stored(got, False{}, Some{i}, w))), bud(g, ps, Some{me}, w)):
  match got:
    case None{}:
      Empty.absurd(T.Le(Nat.add(k, bud(g, ps, Some{me}, B.lose(w))), bud(g, ps, Some{me}, w)), M.clash(hyp))
    case Some{+c}:
      put_less(g, ps, me, i, c, w, k, hyp, ne)

# ---- What an unloader has seen of its neighbours ----

def imp(a: Bool, b: Bool) -> Bool:
  Bool.not(a) || b

def imp_same(a: Bool) -> M.Yes(imp(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def stack_gives(l: Bool, m: Bool, +count: Nat) ->
    M.Yes(imp(Bool.not(l) && Bool.not(Nat.is_eq(B.count_if(m, count), 0n)), m && Bool.not(Nat.is_eq(count, 0n)))):
  match l m:
    case True{} m:
      {==}
    case False{} True{}:
      imp_same(Bool.not(Nat.is_eq(count, 0n)))
    case False{} False{}:
      {==}

def cell_gives(c: Maybe<&2, B.Cell>, +item: M.Item) -> M.Yes(imp(B.gives(c, item), holds(item, c))):
  match c:
    case Some{B.Smelt{coal, sand, made, progress, turn}}:
      imp_same(Bool.not(Nat.is_eq(B.pick3(item, sand, coal, made), 0n)))
    case None{}:
      {==}
    case Some{B.Belt{load, low, nap}}:
      {==}
    case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
      {==}
    case Some{B.Lanes{seen, e0, n0, w3, s0}}:
      {==}
    case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
      {==}
    case Some{B.Flips{e0, n0, w3, s0}}:
      {==}
    case Some{B.Lift{timer, last, partners}}:
      {==}
    case Some{B.Tray{last, count, full, cool, warm, turn}}:
      {==}
    case Some{B.Still{}}:
      {==}

def gives_holds(p: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +item: M.Item) -> M.Yes(imp(B.gives_at(p, c, item), holds(item, c))):
  match p:
    case None{}:
      cell_gives(c, item)
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      cell_gives(c, item)
    case Some{B.Oven{powered, gain, full, near}}:
      cell_gives(c, item)
    case Some{B.Hub{near}}:
      cell_gives(c, item)
    case Some{B.Cross{near}}:
      cell_gives(c, item)
    case Some{B.Span{phase, powered, to, open, near}}:
      cell_gives(c, item)
    case Some{B.Gate{kind, set, near}}:
      cell_gives(c, item)
    case Some{B.Lifter{set, unit, full}}:
      cell_gives(c, item)
    case Some{B.Stack{dock, front, near}}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{load, low, nap}}:
          {==}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          {==}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          {==}
        case Some{B.Lanes{seen, e0, n0, w3, s0}}:
          {==}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          {==}
        case Some{B.Flips{e0, n0, w3, s0}}:
          {==}
        case Some{B.Lift{timer, last, partners}}:
          {==}
        case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          stack_gives(B.loads(dock), B.is_item(last, item), count)
        case Some{B.Still{}}:
          {==}
    case Some{B.Sink{}}:
      cell_gives(c, item)
    case Some{B.Fixed{}}:
      cell_gives(c, item)

# Every neighbour marked as giving the item holds one.
def Marked(+cells: +List<B.Cell>, +item: M.Item, ss: +List<B.Stat>) -> Data:
  match ss:
    case Nil{}:
      Unit
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      M.Both(M.Yes(imp(gives, holds(item, at(cells, to)))), Marked(cells, item, r))

def stats_ok(qs: +List<B.Partner>, +ps: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) ->
    Marked(cells, item, B.stats(qs, ps, cells, me, item)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{B.Partner{+to, dir, used}, r}:
      (gives_holds(List.get(&2, B.Part, ps, to), List.get(&2, B.Cell, cells, to), item), stats_ok(r, ps, cells, me, item))

def bump_ok(+cells: +List<B.Cell>, +item: M.Item, ss: +List<B.Stat>, ok: Marked(cells, item, ss)) -> Marked(cells, item, B.bump(ss)):
  match ss:
    case Nil{}:
      Unit{}
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      (a, b) = ok
      (a, bump_ok(cells, item, r, b))

def marked_head(+cells: +List<B.Cell>, +item: M.Item, s: B.Stat, -r: +List<B.Stat>, a: Marked(cells, item, s <> r)) -> Marked(cells, item, [s]):
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      (p, q) = a
      (p, Unit{})

def marked_rest(+cells: +List<B.Cell>, +item: M.Item, s: B.Stat, -r: +List<B.Stat>, a: Marked(cells, item, s <> r)) -> Marked(cells, item, r):
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      (p, q) = a
      q

def ins_ok(+cells: +List<B.Cell>, +item: M.Item, x: B.Stat, e: B.Stat, yes: Bool, r: +List<B.Stat>, more: Unit -> +List<B.Stat>,
  a: Marked(cells, item, [x]), b: Marked(cells, item, e <> r), c: Marked(cells, item, [x]) -> Marked(cells, item, more(Unit{}))) ->
    Marked(cells, item, B.ins(yes, x, e, r, more)):
  match x:
    case B.Stat{t1, d1, u1, l1, g1, k1}:
      match e:
        case B.Stat{t2, d2, u2, l2, g2, k2}:
          match yes:
            case True{}:
              (p, q) = a
              (p, b)
            case False{}:
              (p, q) = b
              (p, c(a))

def insert_ok(sorted: +List<B.Stat>, +cells: +List<B.Cell>, +item: M.Item, +x: B.Stat, +a: Marked(cells, item, [x]), +b: Marked(cells, item, sorted)) ->
    Marked(cells, item, B.insert(x, sorted)):
  match sorted:
    case Nil{}:
      a
    case Con{+e, +r}:
      ins_ok(cells, item, x, e, B.before(x, e), r, u => B.insert(x, r), a, b, a2 => insert_ok(r, cells, item, x, a, marked_rest(cells, item, e, r, b)))

def sort_ok(ss: +List<B.Stat>, +acc: +List<B.Stat>, +cells: +List<B.Cell>, +item: M.Item, +a: Marked(cells, item, ss), +b: Marked(cells, item, acc)) ->
    Marked(cells, item, B.sort(ss, acc)):
  match ss:
    case Nil{}:
      b
    case Con{+s, +r}:
      sort_ok(r, B.insert(s, acc), cells, item, marked_rest(cells, item, s, r, a), insert_ok(acc, cells, item, s, marked_head(cells, item, s, r, a), b))

def StatHolds(+cells: +List<B.Cell>, +item: M.Item, s: Maybe<&2, B.Stat>) -> Data:
  match s:
    case None{}:
      Unit
    case Some{B.Stat{to, dir, used, load, gives, takes}}:
      M.Yes(holds(item, at(cells, to)))

def given(gives: Bool, -b: Bool, e: M.Yes(gives), p: M.Yes(imp(gives, b))) -> M.Yes(b):
  match gives:
    case True{}:
      p
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(e))

def last_if_ok(+cells: +List<B.Cell>, +item: M.Item, later: Maybe<&2, B.Stat>, yes: Bool, s: B.Stat, a: StatHolds(cells, item, later),
  b: Marked(cells, item, [s]), e: {B.gives_of(s) == yes : Bool}) -> StatHolds(cells, item, B.last_if(later, yes, s)):
  match later yes:
    case Some{x} _:
      a
    case None{} True{}:
      match s:
        case B.Stat{to, dir, used, load, +gives, takes}:
          (p, q) = b
          given(gives, holds(item, at(cells, to)), e, p)
    case None{} False{}:
      Unit{}

def last_giver_ok(ss: +List<B.Stat>, +cells: +List<B.Cell>, +item: M.Item, +a: Marked(cells, item, ss)) -> StatHolds(cells, item, B.last_giver(ss)):
  match ss:
    case Nil{}:
      Unit{}
    case Con{+s, +r}:
      last_if_ok(cells, item, B.last_giver(r), B.gives_of(s), s, last_giver_ok(r, cells, item, marked_rest(cells, item, s, r, a)),
        marked_head(cells, item, s, r, a), {==})

def ChosenOk(+cells: +List<B.Cell>, x: Maybe<&2, B.Chosen>) -> Data:
  match x:
    case None{}:
      Unit
    case Some{B.Chosen{+item, ss}}:
      Marked(cells, item, ss)

def chosen_ok(+cells: +List<B.Cell>, yes: Bool, +item: M.Item, ss: +List<B.Stat>, a: Marked(cells, item, ss)) -> ChosenOk(cells, B.chosen(yes, item, ss)):
  match yes:
    case True{}:
      a
    case False{}:
      Unit{}

def try_ok(+qs: +List<B.Partner>, +ps: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> ChosenOk(cells, B.try(qs, ps, cells, me, item)):
  chosen_ok(cells, B.distinct(B.stats(qs, ps, cells, me, item), False{}, False{}), item, B.stats(qs, ps, cells, me, item), stats_ok(qs, ps, cells, me, item))

def or_try_ok(+cells: +List<B.Cell>, a: Maybe<&2, B.Chosen>, b: Unit -> Maybe<&2, B.Chosen>, x: ChosenOk(cells, a), y: @u:Unit -> ChosenOk(cells, b(u))) ->
    ChosenOk(cells, B.or_try(a, b)):
  match a:
    case Some{c}:
      x
    case None{}:
      y(Unit{})

def choose_ok(set: Maybe<&2, M.Item>, +last: M.Item, +qs: +List<B.Partner>, +ps: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    ChosenOk(cells, B.choose(set, last, qs, ps, cells, me)):
  match set:
    case Some{+item}:
      try_ok(qs, ps, cells, me, item)
    case None{}:
      or_try_ok(cells, B.try(qs, ps, cells, me, B.after_item(last)),
        u => B.or_try(B.try(qs, ps, cells, me, B.after_item(B.after_item(last))), v => B.try(qs, ps, cells, me, last)),
        try_ok(qs, ps, cells, me, B.after_item(last)),
        u => or_try_ok(cells, B.try(qs, ps, cells, me, B.after_item(B.after_item(last))), v => B.try(qs, ps, cells, me, last),
          try_ok(qs, ps, cells, me, B.after_item(B.after_item(last))), v => try_ok(qs, ps, cells, me, last)))

# ---- One move of an unloader ----

# The unloader's own cell holds nothing, so it isn't its own source.
def not_self(b: Bool, +cells: +List<B.Cell>, +me: Nat, +i: Nat, +item: M.Item, +empty: M.No(holds(item, at(cells, me))), +e: M.Yes(holds(item, at(cells, i))),
  +q: {Nat.is_eq(me, i) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), A.true_false(Equal.trans(Bool, True{}, holds(item, at(cells, me)), False{},
        (%Equal.sym(Nat, me, i, M.nat_sound(me, i, q)) : {True{} == holds(item, at(cells, _)) : Bool}
         Equal.sym(Bool, holds(item, at(cells, i)), True{}, e)), empty)))

def lifted_ok(+g: Side, +ps: +List<B.Part>, +me: Nat, got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work,
  +sent: Off(g, ps, Some{me}, got, iw(g, item), bud(g, ps, Some{me}, w)), +e: WorkHolds(got, from, item), +ne: M.No(Nat.is_eq(me, from))) ->
    Moves(g, ps, Some{me}, B.lifted(got, from, to, item, sorted, now, full, w), bud(g, ps, Some{me}, w)):
  match got:
    case None{}:
      lose_ok(g, ps, Some{me}, w, 0n)
    case Some{+v}:
      T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{1n}}},
     T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}],
    [bud(g, ps, Some{me}, B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v)),
     bud(g, ps, Some{me}, w),
     iw(g, item),
     bud(g, ps, Some{me}, v)],
    (sent, (stored_less(g, ps, me, B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), from, v, iw(g, item), less_ok(g, B.cell_at(B.cells_of(v), Some{from}), item, e), ne), Unit{})), {==})

def moving_ok(+g: Side, +ps: +List<B.Part>, +me: Nat, yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +t: B.Tick, +w: B.Work,
  +e: M.Yes(holds(item, at(B.cells_of(w), from))), +empty: M.No(holds(item, at(B.cells_of(w), me)))) ->
    Moves(g, ps, Some{me}, B.moving(yes, to, dir, from, item, sorted, now, full, ps, t, me, w), bud(g, ps, Some{me}, w)):
  match yes:
    case True{}:
      lifted_ok(g, ps, me, B.give(ps, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w,
        give_ok(g, ps, Some{me}, t, Some{to}, dir, B.plain(me), item, w),
        sent_holds(B.accepts(3n, ps, B.cells_of(w), Some{to}, B.part_at(ps, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(me), item),
          ps, t, Some{to}, dir, B.plain(me), item, w, from, item, e),
        not_self(Nat.is_eq(me, from), B.cells_of(w), me, from, item, empty, e, {==}))
    case False{}:
      A.le_refl(bud(g, ps, Some{me}, w))

def move_ok(+g: Side, +ps: +List<B.Part>, +me: Nat, to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +t: B.Tick, +w: B.Work,
  +e: StatHolds(B.cells_of(w), item, from), +empty: M.No(holds(item, at(B.cells_of(w), me)))) ->
    Moves(g, ps, Some{me}, B.move(to, from, item, sorted, now, full, ps, t, me, w), bud(g, ps, Some{me}, w)):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_ok(g, ps, me, Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, t, w, e, empty)
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      A.le_refl(bud(g, ps, Some{me}, w))
    case None{} f:
      A.le_refl(bud(g, ps, Some{me}, w))

def act_ok(+g: Side, +ps: +List<B.Part>, +me: Nat, c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +qs: +List<B.Partner>, +t: B.Tick, +w: B.Work,
  +a: ChosenOk(B.cells_of(w), c), empty: @i:M.Item -> M.No(holds(i, at(B.cells_of(w), me)))) ->
    Moves(g, ps, Some{me}, B.act(c, now, full, last, qs, ps, t, me, w), bud(g, ps, Some{me}, w)):
  match c:
    case None{}:
      A.le_refl(bud(g, ps, Some{me}, w))
    case Some{B.Chosen{+item, +ss}}:
      +sorted = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      move_ok(g, ps, me, B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, t, w,
        last_giver_ok(sorted, B.cells_of(w), item, sort_ok(B.bump(ss), Nil{}, B.cells_of(w), item, bump_ok(B.cells_of(w), item, ss, a), Unit{})),
        empty(item))

def lifting_ok(+g: Side, +ps: +List<B.Part>, +me: Nat, few: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +qs: +List<B.Partner>, +t: B.Tick,
  +w: B.Work, empty: @i:M.Item -> M.No(holds(i, at(B.cells_of(w), me)))) ->
    Moves(g, ps, Some{me}, B.lifting(few, wait, set, timer, now, full, last, qs, ps, t, me, w), bud(g, ps, Some{me}, w)):
  match few wait:
    case True{} _:
      A.le_refl(bud(g, ps, Some{me}, w))
    case False{} True{}:
      A.le_refl(bud(g, ps, Some{me}, w))
    case False{} False{}:
      act_ok(g, ps, me, B.choose(set, last, qs, ps, B.cells_of(w), me), now, full, last, qs, t, w, choose_ok(set, last, qs, ps, B.cells_of(w), me), empty)

# ---- Plastanium conveyors ----

def nothing_offered(item: M.Item, e: M.Yes(offers(B.tray_offer(None{}), item))) -> Empty:
  match item:
    case M.Sand{}:
      M.clash(e)
    case M.Coal{}:
      M.clash(e)
    case M.Silicon{}:
      M.clash(e)

def tray_item(+g: Side, last: Maybe<&2, M.Item>, +item: M.Item, e: M.Yes(offers(B.tray_offer(last), item))) -> {kindw(g, last) == iw(g, item) : Nat}:
  match last:
    case None{}:
      Empty.absurd({most(g) == iw(g, item) : Nat}, nothing_offered(item, e))
    case Some{+i}:
      Equal.cong(M.Item, Nat, x => iw(g, x), i, item, Equal.sym(M.Item, item, i, only_ok(i, None{}, item, e)))

def sub_one(q: Nat) -> {Nat.sub(1n+q, 1n) == q : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+p:
      {==}

def tray_done_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, done: Bool, +k: Nat, +v: B.Work, more: Nat -> B.Work -> B.Moved, +b: Nat, a: T.Le(bud(g, ps, h, v), b),
  next: Moves(g, ps, h, more(k, v), b)) ->
    Moves(g, ps, h, B.tray_done(done, k, v, more), b):
  match done:
    case True{}:
      a
    case False{}:
      next

def poured_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, out: Maybe<&2, B.Sent>, +last: Maybe<&2, M.Item>, +p: Nat, +turn: Nat, +w: B.Work, more: Nat -> B.Work -> B.Moved,
  sent: SentOk(g, ps, h, B.tray_offer(last), out, bud(g, ps, h, w)),
  next: @+k:Nat -> @+v:B.Work -> T.Le(Nat.add(Nat.mul(p, kindw(g, last)), bud(g, ps, h, v)), Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w))) ->
    Moves(g, ps, h, more(k, v), Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w)))) ->
    Moves(g, ps, h, B.poured(out, last, 1n+p, turn, w, more), Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w))):
  match out:
    case None{}:
      A.le_refl(Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w)))
    case Some{B.Sent{+k, +item, +v}}:
      (+a, +b) = sent
      +e = {A.le_of_eq(iw(g, item), kindw(g, last), Equal.sym(Nat, kindw(g, last), iw(g, item), tray_item(g, last, item, a))) :
        T.Le(iw(g, item), kindw(g, last))}
      +d = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}},
     T.Claim{T.V{4n}, T.V{2n}}],
    [Nat.mul(p, kindw(g, last)),
     bud(g, ps, h, v),
     kindw(g, last),
     bud(g, ps, h, w),
     iw(g, item)],
    (b, (e, Unit{})), {==}) : T.Le(Nat.add(Nat.mul(p, kindw(g, last)), bud(g, ps, h, v)), Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w)))}
      tray_done_ok(g, ps, h, Nat.is_eq(1n+p, 1n), k, v, more, Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w)),
        A.le_trans(bud(g, ps, h, v), Nat.add(Nat.mul(p, kindw(g, last)), bud(g, ps, h, v)), Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w)),
          A.le_add_l(Nat.mul(p, kindw(g, last)), bud(g, ps, h, v)), d),
        next(k, v, d))

def pour_ok(n: Nat, +g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +turn: Nat, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    Moves(g, ps, h, B.pour_out(n, last, n, turn, ps, t, i, near, w), Nat.add(Nat.mul(n, kindw(g, last)), bud(g, ps, h, w))):
  match n:
    case 0n:
      A.le_refl(bud(g, ps, h, w))
    case 1n++p:
      poured_ok(g, ps, h, B.unload(ps, t, i, near, turn, B.tray_offer(last), w), last, p, turn, w,
        k => v => B.pour_out(p, last, Nat.sub(1n+p, 1n), k, ps, t, i, near, v),
        unload_ok(g, ps, h, t, i, near, turn, B.tray_offer(last), w),
        +k => +v => le => (%Equal.sym(Nat, Nat.sub(1n+p, 1n), p, sub_one(p)) :
            Moves(g, ps, h, B.pour_out(p, last, _, k, ps, t, i, near, v), Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w)))
          moves_le(g, ps, h, B.pour_out(p, last, p, k, ps, t, i, near, v), Nat.add(Nat.mul(p, kindw(g, last)), bud(g, ps, h, v)), Nat.add(Nat.mul(1n+p, kindw(g, last)), bud(g, ps, h, w)),
            pour_ok(p, g, ps, h, last, k, t, i, near, v), le)))

def stack_on(+g: Side, +last: Maybe<&2, M.Item>, +a: Nat, +b: Nat) ->
    T.Le(Nat.mul(Nat.add(a, b), kindw(g, last)), Nat.add(Nat.mul(b, kindw(g, last)), Nat.mul(a, most(g)))):
  %Equal.sym(Nat, Nat.mul(Nat.add(a, b), kindw(g, last)), Nat.add(Nat.mul(a, kindw(g, last)), Nat.mul(b, kindw(g, last))),
    A.add_mul(a, b, kindw(g, last))) : T.Le(_, Nat.add(Nat.mul(b, kindw(g, last)), Nat.mul(a, most(g))))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.V{0n}, T.V{2n}}],
    [Nat.mul(a, kindw(g, last)),
     Nat.mul(b, kindw(g, last)),
     Nat.mul(a, most(g))],
    (A.mul_le_mul_l(a, kindw(g, last), most(g), kindw_most(g, last)), Unit{}), {==})

def pass_to_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, front: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +last1: Maybe<&2, M.Item>, +amount: Nat,
  +warm1: Nat, +turn1: Nat, +w: B.Work, +ec: {cell == B.cell_at(B.cells_of(w), front) : Maybe<&2, B.Cell>}) ->
    Moves(g, ps, h, B.pass_to(front, part, cell, last1, amount, warm1, turn1, w), Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w))):
  match front:
    case None{}:
      A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
    case Some{+k}:
      match part:
        case None{}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Track{speed, armored, rot, front, aligned}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Oven{powered, gain, full, near}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Hub{near}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Cross{near}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Span{phase, powered, to, open, near}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Gate{kind, set, near}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Lifter{set, unit, full}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Stack{dock, front, near}}:
          match cell:
            case None{}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Belt{load, low, nap}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Smelt{coal, sand, made, progress, turn}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Lanes{seen, e0, n0, w3, s0}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Flips{e0, n0, w3, s0}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Lift{timer, last, partners}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
            case Some{B.Tray{+l2, +c2, full2, +cool2, +warm2, +t2}}:
              match full2:
                case True{}:
                  A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
                case False{}:
                  put_ok(g, ps, h, k, B.Tray{last1, Nat.add(c2, amount), True{}, 16n, 0n, t2}, False{}, w, Nat.mul(amount, kindw(g, last1)),
                    (%ec : T.Le(Nat.mul(Nat.add(c2, amount), kindw(g, last1)), Nat.add(Nat.mul(amount, kindw(g, last1)), cwm(g, _)))
                     stack_on(g, last1, c2, amount)), Unit{})
            case Some{B.Still{}}:
              A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Sink{}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))
        case Some{B.Fixed{}}:
          A.le_refl(Nat.add(Nat.mul(amount, kindw(g, last1)), bud(g, ps, h, w)))

def pass_on_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work) ->
    Moves(g, ps, h, B.pass_on(go, front, last, count, warm, turn, ps, w), Nat.add(Nat.mul(count, kindw(g, last)), bud(g, ps, h, w))):
  match go:
    case False{}:
      A.le_refl(Nat.add(Nat.mul(count, kindw(g, last)), bud(g, ps, h, w)))
    case True{}:
      pass_to_ok(g, ps, h, front, B.part_at(ps, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, {==})

def hauling_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat,
  +cool: Nat, +warm: Nat, +turn: Nat, +t: B.Tick, +i: Nat, +w: B.Work) ->
    Moves(g, ps, h, B.hauling(go, dock, front, near, last, count, True{}, cool, warm, turn, ps, t, i, w), Nat.add(Nat.mul(count, kindw(g, last)), bud(g, ps, h, w))):
  match go:
    case False{}:
      A.le_refl(Nat.add(Nat.mul(count, kindw(g, last)), bud(g, ps, h, w)))
    case True{}:
      match dock:
        case B.Unloads{}:
          pour_ok(count, g, ps, h, last, turn, t, i, near, w)
        case B.Loads{}:
          pass_on_ok(g, ps, h, Nat.is_lt(9n, count), front, last, count, warm, turn, w)
        case B.Hauls{}:
          pass_on_ok(g, ps, h, True{}, front, last, count, warm, turn, w)

def haul_ok(+g: Side, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, full: Bool,
  +cool: Nat, +warm: Nat, +turn: Nat, +t: B.Tick, +i: Nat, +w: B.Work) ->
    Moves(g, ps, h, B.haul(dock, front, near, last, count, full, cool, warm, turn, ps, t, i, w), Nat.add(stackw(g, full, last, count), bud(g, ps, h, w))):
  match full:
    case True{}:
      hauling_ok(g, ps, h, Nat.is_eq(cool, 0n), dock, front, near, last, count, cool, warm, turn, t, i, w)
    case False{}:
      A.le_refl(Nat.add(Nat.mul(count, most(g)), bud(g, ps, h, w)))

# ---- Every update ----

# The smelters run at the timing's speed.
def GearedPart(+t: M.Timing, p: Maybe<&2, B.Part>) -> Data:
  match p:
    case Some{B.Oven{on, gain, full, near}}:
      M.Both({unit_of(t) == gain : U32}, {full_of(t) == full : U32})
    case o:
      Unit

def Geared(+t: M.Timing, ps: +List<B.Part>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{p, r}:
      M.Both(GearedPart(t, Some{p}), Geared(t, r))

def geared_at(+t: M.Timing, ps: +List<B.Part>, i: Nat, e: Geared(t, ps)) -> GearedPart(t, List.get(&2, B.Part, ps, i)):
  match ps i:
    case Nil{} _:
      Unit{}
    case Con{p, r} 0n:
      (a, b) = e
      a
    case Con{p, r} 1n+j:
      (a, b) = e
      geared_at(t, r, j, b)

def FineCell(+t: M.Timing, c: B.Cell) -> Data:
  match c:
    case B.Smelt{coal, sand, made, +p, turn}:
      Fine(t, p)
    case o:
      Unit

def no_bad(b: Bool, h: T.Le(M.ones(Bool.not(b)), 0n)) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      h

def fine_cell(+t: M.Timing, c: B.Cell, +hyp: T.Le(cw(Side{t, OfBad{}}, c), 0n)) -> FineCell(t, c):
  match c:
    case B.Smelt{+coal, +sand, +made, +p, +turn}:
      no_bad(U32.is_lt(p, full_of(t)), A.le_trans(rk(Side{t, OfBad{}}, p),
        Nat.add(three(Side{t, OfBad{}}, sand, coal, made), rk(Side{t, OfBad{}}, p)), 0n,
        A.le_add_l(three(Side{t, OfBad{}}, sand, coal, made), rk(Side{t, OfBad{}}, p)), hyp))
    case B.Belt{load, low, nap}:
      Unit{}
    case B.Held{held, from, gate, age, sand, coal, silicon}:
      Unit{}
    case B.Lanes{seen, e0, n0, w3, s0}:
      Unit{}
    case B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}:
      Unit{}
    case B.Flips{e0, n0, w3, s0}:
      Unit{}
    case B.Lift{timer, last, partners}:
      Unit{}
    case B.Tray{last, count, full, cool, warm, turn}:
      Unit{}
    case B.Still{}:
      Unit{}

def ones_and(a: Bool, b: Bool) -> T.Le(M.ones(a && b), M.ones(a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def oven_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, +h: Maybe<&2, Nat>, +on: Bool, gain: U32, full: U32, +near: +List<B.Way>,
  +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +tk: B.Tick, +i: Nat, +w: B.Work, e1: {unit_of(t) == gain : U32}, e2: {full_of(t) == full : U32},
  +fine: Fine(t, p)) ->
    Moves(Side{t, k}, ps, h, B.dump(B.fire_of(tk), ps, tk, i, near, B.cook(on && (B.warm_of(tk) && Nat.is_lt(made, 10n)), coal, sand, made, p, turn, gain, full,
      ps, tk, i, near, w)), Nat.add(Nat.mul(M.ones(on), gain_w(Side{t, k})),
        Nat.add(Nat.add(three(Side{t, k}, sand, coal, made), rk(Side{t, k}, p)), bud(Side{t, k}, ps, h, w)))):
  +q = {B.warm_of(tk) && Nat.is_lt(made, 10n) : Bool}
  +x = {Nat.add(Nat.add(three(Side{t, k}, sand, coal, made), rk(Side{t, k}, p)), bud(Side{t, k}, ps, h, w)) : Nat}
  %e1 : Moves(Side{t, k}, ps, h, B.dump(B.fire_of(tk), ps, tk, i, near, B.cook(on && q, coal, sand, made, p, turn, _, full, ps, tk, i, near, w)),
    Nat.add(Nat.mul(M.ones(on), gain_w(Side{t, k})), x))
  %e2 : Moves(Side{t, k}, ps, h, B.dump(B.fire_of(tk), ps, tk, i, near, B.cook(on && q, coal, sand, made, p, turn, unit_of(t), _, ps, tk, i, near, w)),
    Nat.add(Nat.mul(M.ones(on), gain_w(Side{t, k})), x))
  dump_ok(Side{t, k}, ps, h, B.fire_of(tk), tk, i, near, B.cook(on && q, coal, sand, made, p, turn, unit_of(t), full_of(t), ps, tk, i, near, w),
    Nat.add(Nat.mul(M.ones(on), gain_w(Side{t, k})), x),
    moves_le(Side{t, k}, ps, h, B.cook(on && q, coal, sand, made, p, turn, unit_of(t), full_of(t), ps, tk, i, near, w),
      Nat.add(Nat.mul(M.ones(on && q), gain_w(Side{t, k})), x), Nat.add(Nat.mul(M.ones(on), gain_w(Side{t, k})), x),
      cook_ok(t, k, ps, h, on && q, coal, sand, made, p, turn, tk, i, near, w, fine),
      A.add_le_add_r(Nat.mul(M.ones(on && q), gain_w(Side{t, k})), Nat.mul(M.ones(on), gain_w(Side{t, k})), x,
        A.mul_le_mul_r(M.ones(on && q), M.ones(on), gain_w(Side{t, k}), ones_and(on, q)))))

def lift_empty(-timer: U32, -last: M.Item, -qs: +List<B.Partner>, +w: B.Work, +me: Nat,
  e: {Some{B.Lift{timer, last, qs}} == at(B.cells_of(w), me) : Maybe<&2, B.Cell>}, +i: M.Item) -> M.No(holds(i, at(B.cells_of(w), me))):
  %e : M.No(holds(i, _))
  {==}

# One update of any block: what it holds and what is elsewhere weighs no more
# afterwards, but for one mark of a powered smelter's craft.
def update_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, +me: Nat, part: Maybe<&2, B.Part>, c: B.Cell, +tk: B.Tick, +w: B.Work,
  geared: GearedPart(t, part), +fine: FineCell(t, c), +ec: {Some{c} == at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    Moves(Side{t, k}, ps, Some{me}, B.update(part, c, ps, tk, me, w),
      Nat.add(Nat.mul(oven_on(part), gain_w(Side{t, k})), Nat.add(cw(Side{t, k}, c), bud(Side{t, k}, ps, Some{me}, w)))):
  match part:
    case None{}:
      A.le_refl(Nat.add(cw(Side{t, k}, c), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          roll_ok(Side{t, k}, ps, Some{me}, load, nap, speed, B.limit(aligned, front, B.cells_of(w)), tk, B.Lane{me, front, rot}, w)
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Smelt{coal, sand, made, progress, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Held{held, from, gate, age, sand, coal, silicon}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lanes{+seen, +e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lanes{seen, e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Stock{+sand, +coal, +silicon, +tk0, +turn, +buffer, +count, +had}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Stock{sand, coal, silicon, tk0, turn, buffer, count, had}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Flips{+e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Flips{e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lift{+timer, +last, +partners}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lift{timer, last, partners}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Tray{last, count, full, cool, warm, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Still{}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Still{}), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Belt{load, low, nap}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          (a, b) = geared
          oven_ok(t, k, ps, Some{me}, powered, gain, full, near, coal, sand, made, progress, turn, tk, me, w, a, b, fine)
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Held{held, from, gate, age, sand, coal, silicon}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
        case B.Lanes{+seen, +e0, +n0, +w3, +s0}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Lanes{seen, e0, n0, w3, s0}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
        case B.Stock{+sand, +coal, +silicon, +tk0, +turn, +buffer, +count, +had}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Stock{sand, coal, silicon, tk0, turn, buffer, count, had}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
        case B.Flips{+e0, +n0, +w3, +s0}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Flips{e0, n0, w3, s0}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
        case B.Lift{+timer, +last, +partners}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Lift{timer, last, partners}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Tray{last, count, full, cool, warm, turn}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
        case B.Still{}:
          idle_ok(Side{t, k}, ps, Some{me}, B.Still{}, w, Nat.mul(M.ones(powered), gain_w(Side{t, k})))
    case Some{B.Hub{+near}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Belt{load, low, nap}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Smelt{coal, sand, made, progress, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          hub_ok(Side{t, k}, ps, Some{me}, held, from, gate, age, sand, coal, silicon, tk, me, near, w)
        case B.Lanes{+seen, +e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lanes{seen, e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Stock{+sand, +coal, +silicon, +tk0, +turn, +buffer, +count, +had}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Stock{sand, coal, silicon, tk0, turn, buffer, count, had}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Flips{+e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Flips{e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lift{+timer, +last, +partners}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lift{timer, last, partners}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Tray{last, count, full, cool, warm, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Still{}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Still{}), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Cross{+near}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Belt{load, low, nap}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Smelt{coal, sand, made, progress, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Held{held, from, gate, age, sand, coal, silicon}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lanes{+seen, +e0, +n0, +w3, +s0}:
          cross_ok(Side{t, k}, ps, Some{me}, e0, n0, w3, s0, tk, me, near, w)
        case B.Stock{+sand, +coal, +silicon, +tk0, +turn, +buffer, +count, +had}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Stock{sand, coal, silicon, tk0, turn, buffer, count, had}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Flips{+e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Flips{e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lift{+timer, +last, +partners}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lift{timer, last, partners}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Tray{last, count, full, cool, warm, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Still{}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Still{}), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Belt{load, low, nap}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Smelt{coal, sand, made, progress, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Held{held, from, gate, age, sand, coal, silicon}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lanes{+seen, +e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lanes{seen, e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Stock{+sand, +coal, +silicon, +tk0, +turn, +buffer, +count, +had}:
          span_ok(Side{t, k}, ps, Some{me}, to, phase, powered, open, near, sand, coal, silicon, tk0, turn, buffer, count, had, tk, me, w)
        case B.Flips{+e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Flips{e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lift{+timer, +last, +partners}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lift{timer, last, partners}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Tray{last, count, full, cool, warm, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Still{}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Still{}), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Gate{+kind, +set, +near}}:
      A.le_refl(Nat.add(cw(Side{t, k}, c), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Lifter{+set, +unit, +full}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Belt{load, low, nap}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Smelt{coal, sand, made, progress, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Held{held, from, gate, age, sand, coal, silicon}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lanes{+seen, +e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lanes{seen, e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Stock{+sand, +coal, +silicon, +tk0, +turn, +buffer, +count, +had}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Stock{sand, coal, silicon, tk0, turn, buffer, count, had}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Flips{+e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Flips{e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lift{+timer, +last, +partners}:
          lifting_ok(Side{t, k}, ps, me, Nat.is_lt(List.length(&2, B.Partner, partners), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, partners, tk, w, i => lift_empty(timer, last, partners, w, me, ec, i))
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Tray{last, count, full, cool, warm, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Still{}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Still{}), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Stack{+dock, +front, +near}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Belt{load, low, nap}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Smelt{coal, sand, made, progress, turn}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Held{held, from, gate, age, sand, coal, silicon}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lanes{+seen, +e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lanes{seen, e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Stock{+sand, +coal, +silicon, +tk0, +turn, +buffer, +count, +had}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Stock{sand, coal, silicon, tk0, turn, buffer, count, had}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Flips{+e0, +n0, +w3, +s0}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Flips{e0, n0, w3, s0}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Lift{+timer, +last, +partners}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Lift{timer, last, partners}), bud(Side{t, k}, ps, Some{me}, w)))
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          haul_ok(Side{t, k}, ps, Some{me}, dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, tk, me, w)
        case B.Still{}:
          A.le_refl(Nat.add(cw(Side{t, k}, B.Still{}), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Sink{}}:
      A.le_refl(Nat.add(cw(Side{t, k}, c), bud(Side{t, k}, ps, Some{me}, w)))
    case Some{B.Fixed{}}:
      A.le_refl(Nat.add(cw(Side{t, k}, c), bud(Side{t, k}, ps, Some{me}, w)))

# ---- One update in the round ----

def reversed(+k: Nat, +ps: +List<B.Part>, xs: +List<Nat>, +acc: +List<Nat>) ->
    {turns(k, ps, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(turns(k, ps, xs), turns(k, ps, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +a = {Nat.mul(k, oven_on(List.get(&2, B.Part, ps, x))) : Nat}
      Equal.trans(Nat, turns(k, ps, List.reverse.go(&2, Nat, r, x <> acc)), Nat.add(turns(k, ps, r), Nat.add(a, turns(k, ps, acc))),
        Nat.add(Nat.add(a, turns(k, ps, r)), turns(k, ps, acc)), reversed(k, ps, r, x <> acc),
        Equal.trans(Nat, Nat.add(turns(k, ps, r), Nat.add(a, turns(k, ps, acc))), Nat.add(a, Nat.add(turns(k, ps, r), turns(k, ps, acc))),
          Nat.add(Nat.add(a, turns(k, ps, r)), turns(k, ps, acc)), A.add_left_comm(turns(k, ps, r), a, turns(k, ps, acc)),
          Equal.sym(Nat, Nat.add(Nat.add(a, turns(k, ps, r)), turns(k, ps, acc)), Nat.add(a, Nat.add(turns(k, ps, r), turns(k, ps, acc))),
            A.add_assoc(a, turns(k, ps, r), turns(k, ps, acc)))))

def swapped_go(+k: Nat, +ps: +List<B.Part>, xs: +List<Nat>, +i: Nat, +acc: +List<Nat>) ->
    T.Le(turns(k, ps, M.swap.go(xs, i, acc)), Nat.add(Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))), Nat.add(turns(k, ps, xs), turns(k, ps, acc)))):
  match xs:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{0n}, T.V{2n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}],
    [Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))),
     turns(k, ps, List.reverse(&2, Nat, acc)),
     turns(k, ps, acc)],
    (A.le_of_eq(turns(k, ps, List.reverse(&2, Nat, acc)), Nat.add(turns(k, ps, acc), 0n), reversed(k, ps, acc, Nil{})), Unit{}), {==})
    case Con{+x, +r}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}}}],
    [turns(k, ps, M.swap.go(r, x, i <> acc)),
     Nat.mul(k, oven_on(List.get(&2, B.Part, ps, i))),
     Nat.mul(k, oven_on(List.get(&2, B.Part, ps, x))),
     turns(k, ps, r),
     turns(k, ps, acc)],
    (swapped_go(k, ps, r, x, i <> acc), Unit{}), {==})

def swapped_turns(+k: Nat, +ps: +List<B.Part>, xs: +List<Nat>) -> T.Le(turns(k, ps, M.swap(xs)), turns(k, ps, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}],
    [turns(k, ps, M.swap.go(r, x, Nil{})),
     Nat.mul(k, oven_on(List.get(&2, B.Part, ps, x))),
     turns(k, ps, r)],
    (swapped_go(k, ps, r, x, Nil{}), Unit{}), {==})

def requeue_ok(+g: Side, +ps: +List<B.Part>, gone: Bool, +c: B.Cell, +i: Nat, w: B.Work, +b: Nat,
  +ok: T.Le(Nat.add(cw(g, c), bud(g, ps, Some{i}, w)), b)) ->
    T.Le(bud(g, ps, None{}, B.requeue(gone, c, i, w)), Nat.add(Nat.mul(done_w(g), oven_on(List.get(&2, B.Part, ps, i))), b)):
  match gone:
    case True{}:
      match w:
        case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{6n}, T.V{7n}}},
     T.Claim{T.V{2n}, T.V{8n}},
     T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{3n}}}}}, T.V{5n}}],
    [Nat.mul(sold, iw(g, M.Silicon{})),
     tot(g, List.set(&2, B.Cell, cells, i, c)),
     turns(todo_w(g), ps, M.swap(todo)),
     turns(done_w(g), ps, done),
     Nat.mul(done_w(g), oven_on(List.get(&2, B.Part, ps, i))),
     b,
     cw(g, c),
     ex(g, cells, i),
     turns(todo_w(g), ps, todo)],
    (refill(g, cells, i, c), (swapped_turns(todo_w(g), ps, todo), (ok, Unit{}))), {==})
    case False{}:
      match w:
        case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{3n}, T.V{5n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{6n}, T.V{7n}}},
     T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.V{4n}}}}}, T.V{5n}}],
    [Nat.mul(sold, iw(g, M.Silicon{})),
     tot(g, List.set(&2, B.Cell, cells, i, c)),
     turns(todo_w(g), ps, todo),
     Nat.mul(done_w(g), oven_on(List.get(&2, B.Part, ps, i))),
     turns(done_w(g), ps, done),
     b,
     cw(g, c),
     ex(g, cells, i)],
    (refill(g, cells, i, c), (ok, Unit{})), {==})

def settle_ok(+g: Side, +ps: +List<B.Part>, +i: Nat, r: B.Moved, +b: Nat, ok: Moves(g, ps, Some{i}, r, b)) ->
    T.Le(bud(g, ps, None{}, B.settle(i, r)), Nat.add(Nat.mul(done_w(g), oven_on(List.get(&2, B.Part, ps, i))), b)):
  match r:
    case B.Moved{+c, +w}:
      requeue_ok(g, ps, B.cell_asleep(c), c, i, w, b, ok)

# A turn pays for the mark it may add.
def turn_pays(t: M.Timing, k: Weight, +n: Nat) ->
    T.Le(Nat.add(Nat.mul(done_w(Side{t, k}), n), Nat.mul(n, gain_w(Side{t, k}))), Nat.mul(todo_w(Side{t, k}), n)):
  match k:
    case OfCoal{}:
      A.le_of_eq(Nat.mul(n, 0n), 0n, A.mul_zero(n))
    case OfSand{}:
      A.le_of_eq(Nat.mul(n, 0n), 0n, A.mul_zero(n))
    case OfBad{}:
      A.le_of_eq(Nat.mul(n, 0n), 0n, A.mul_zero(n))
    case OfSilicon{}:
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : T.Le(_, Nat.mul(1n, n))
      A.le_add_r(n, 0n)
    case OfTurn{}:
      %Equal.sym(Nat, Nat.mul(n, 0n), 0n, A.mul_zero(n)) : T.Le(Nat.add(Nat.mul(1n, n), _), Nat.mul(1n, n))
      A.le_of_eq(Nat.add(Nat.mul(1n, n), 0n), Nat.mul(1n, n), A.add_zero(Nat.mul(1n, n)))

def visit_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, cell: Maybe<&2, B.Cell>, +i: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>,
  +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, geared: GearedPart(t, List.get(&2, B.Part, ps, i)),
  +ec: {cell == at(cells, i) : Maybe<&2, B.Cell>}, +bad: T.Le(cwm(Side{t, OfBad{}}, at(cells, i)), 0n)) ->
    T.Le(bud(Side{t, k}, ps, None{}, B.visit(cell, List.get(&2, B.Part, ps, i), ps, tk, i, B.Work{cells, done, rest, sold, wrong, lost})),
      bud(Side{t, k}, ps, None{}, B.Work{cells, done, i <> rest, sold, wrong, lost})):
  match cell:
    case None{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.V{4n}}}}},
    [T.Claim{T.Plus{T.V{3n}, T.V{6n}}, T.V{5n}}],
    [Nat.mul(sold, iw(Side{t, k}, M.Silicon{})),
     tot(Side{t, k}, cells),
     turns(todo_w(Side{t, k}), ps, rest),
     Nat.mul(done_w(Side{t, k}), oven_on(List.get(&2, B.Part, ps, i))),
     turns(done_w(Side{t, k}), ps, done),
     Nat.mul(todo_w(Side{t, k}), oven_on(List.get(&2, B.Part, ps, i))),
     Nat.mul(oven_on(List.get(&2, B.Part, ps, i)), gain_w(Side{t, k}))],
    (turn_pays(t, k, oven_on(List.get(&2, B.Part, ps, i))), Unit{}), {==})
    case Some{+c}:
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +r = {B.update(List.get(&2, B.Part, ps, i), c, ps, tk, i, w) : B.Moved}
      +f = {fine_cell(t, c, (%Equal.sym(Maybe<&2, B.Cell>, Some{c}, at(cells, i), ec) : T.Le(cwm(Side{t, OfBad{}}, _), 0n)
        bad)) : FineCell(t, c)}
      +v = {(%Equal.sym(Maybe<&2, B.Cell>, Some{c}, at(cells, i), ec) : T.Le(Nat.add(cwm(Side{t, k}, _), ex(Side{t, k}, cells, i)), tot(Side{t, k}, cells))
        parted(Side{t, k}, cells, i)) : T.Le(Nat.add(cw(Side{t, k}, c), ex(Side{t, k}, cells, i)), tot(Side{t, k}, cells))}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{1n}, T.Plus{T.V{9n}, T.Plus{T.V{4n}, T.V{5n}}}}}}}},
     T.Claim{T.Plus{T.V{6n}, T.V{7n}}, T.V{3n}},
     T.Claim{T.Plus{T.V{8n}, T.V{9n}}, T.V{2n}}],
    [bud(Side{t, k}, ps, None{}, B.settle(i, r)),
     Nat.mul(sold, iw(Side{t, k}, M.Silicon{})),
     tot(Side{t, k}, cells),
     Nat.mul(todo_w(Side{t, k}), oven_on(List.get(&2, B.Part, ps, i))),
     turns(todo_w(Side{t, k}), ps, rest),
     turns(done_w(Side{t, k}), ps, done),
     Nat.mul(done_w(Side{t, k}), oven_on(List.get(&2, B.Part, ps, i))),
     Nat.mul(oven_on(List.get(&2, B.Part, ps, i)), gain_w(Side{t, k})),
     cw(Side{t, k}, c),
     ex(Side{t, k}, cells, i)],
    (settle_ok(Side{t, k}, ps, i, r, Nat.add(Nat.mul(oven_on(List.get(&2, B.Part, ps, i)), gain_w(Side{t, k})), Nat.add(cw(Side{t, k}, c), bud(Side{t, k}, ps, Some{i}, w))), update_ok(t, k, ps, i, List.get(&2, B.Part, ps, i), c, tk, w, geared, f, ec)), (turn_pays(t, k, oven_on(List.get(&2, B.Part, ps, i))), (v, Unit{}))), {==})

def first_fine(+t: M.Timing, +ps: +List<B.Part>, +i: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, -wrong: Bool, -lost: Bool,
  +bad: T.Le(bud(Side{t, OfBad{}}, ps, None{}, B.Work{cells, done, todo, sold, wrong, lost}), 0n)) -> T.Le(cwm(Side{t, OfBad{}}, at(cells, i)), 0n):
  T.lin(T.Claim{T.V{0n}, T.K{0n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}},
     T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.K{0n}}],
    [cwm(Side{t, OfBad{}}, at(cells, i)),
     ex(Side{t, OfBad{}}, cells, i),
     tot(Side{t, OfBad{}}, cells),
     Nat.mul(sold, iw(Side{t, OfBad{}}, M.Silicon{})),
     Nat.add(turns(todo_w(Side{t, OfBad{}}), ps, todo), turns(done_w(Side{t, OfBad{}}), ps, done))],
    (parted(Side{t, OfBad{}}, cells, i), (bad, Unit{})), {==})

# A whole round of updates.
def run_ok(fuel: Nat, +t: M.Timing, +k: Weight, +ps: +List<B.Part>, +tk: B.Tick, w: B.Work, +geared: Geared(t, ps),
  +bad: T.Le(bud(Side{t, OfBad{}}, ps, None{}, w), 0n)) -> T.Le(bud(Side{t, k}, ps, None{}, B.run(fuel, ps, tk, w)), bud(Side{t, k}, ps, None{}, w)):
  match fuel:
    case 0n:
      match w:
        case B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
          A.le_refl(bud(Side{t, k}, ps, None{}, B.Work{cells, done, Nil{}, sold, wrong, lost}))
        case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          A.le_refl(bud(Side{t, k}, ps, None{}, B.Work{cells, done, i <> rest, sold, wrong, lost}))
    case 1n++f:
      match w:
        case B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
          A.le_refl(bud(Side{t, k}, ps, None{}, B.Work{cells, done, Nil{}, sold, wrong, lost}))
        case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          +v = {B.visit(at(cells, i), List.get(&2, B.Part, ps, i), ps, tk, i, B.Work{cells, done, rest, sold, wrong, lost}) : B.Work}
          +first = {first_fine(t, ps, i, cells, done, i <> rest, sold, wrong, lost, bad) : T.Le(cwm(Side{t, OfBad{}}, at(cells, i)), 0n)}
          A.le_trans(bud(Side{t, k}, ps, None{}, B.run(f, ps, tk, v)), bud(Side{t, k}, ps, None{}, v),
            bud(Side{t, k}, ps, None{}, B.Work{cells, done, i <> rest, sold, wrong, lost}),
            run_ok(f, t, k, ps, tk, v, geared, A.le_trans(bud(Side{t, OfBad{}}, ps, None{}, v),
              bud(Side{t, OfBad{}}, ps, None{}, B.Work{cells, done, i <> rest, sold, wrong, lost}), 0n,
              visit_ok(t, OfBad{}, ps, at(cells, i), i, tk, cells, done, rest, sold, wrong, lost, geared_at(t, ps, i, geared), {==}, first), bad)),
            visit_ok(t, k, ps, at(cells, i), i, tk, cells, done, rest, sold, wrong, lost, geared_at(t, ps, i, geared), {==}, first))

# ---- Feeding ----

# What b coal and c sand weigh.
def inputs(+g: Side, b: Nat, c: Nat) -> Nat:
  Nat.add(Nat.mul(b, iw(g, M.Coal{})), Nat.mul(c, iw(g, M.Sand{})))

# The feeds bring coal and sand only.
def Clean(fs: +List<B.Feed>) -> Data:
  match fs:
    case Nil{}:
      Unit
    case Con{B.Feed{entry, dir, back, item, rate}, r}:
      M.Both(M.Yes(B.is_input(item)), Clean(r))

def FillOk(+g: Side, +ps: +List<B.Part>, item: M.Item, f: B.Fill, base: Nat) -> Data:
  match f:
    case B.Fill{level, count, w}:
      T.Le(bud(g, ps, None{}, w), Nat.add(Nat.mul(count, iw(g, item)), base))

def fed_ok(+g: Side, +ps: +List<B.Part>, took: Maybe<&2, B.Work>, -level: Nat, -unit: Nat, +count: Nat, +w: B.Work, +item: M.Item,
  +base: Nat, +sent: Off(g, ps, None{}, took, iw(g, item), bud(g, ps, None{}, w)),
  +ok: T.Le(bud(g, ps, None{}, w), Nat.add(Nat.mul(count, iw(g, item)), base))) ->
    FillOk(g, ps, item, B.fed(took, level, unit, count, w), base):
  match took:
    case Some{+v}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{4n}}},
     T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [bud(g, ps, None{}, v),
     iw(g, item),
     Nat.mul(count, iw(g, item)),
     base,
     bud(g, ps, None{}, w)],
    (sent, (ok, Unit{})), {==})
    case None{}:
      ok

def fill_go_ok(n: Nat, +g: Side, +ps: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item,
  f: B.Fill, +base: Nat, ok: FillOk(g, ps, item, f, base)) -> FillOk(g, ps, item, B.fill.go(n, ps, t, entry, dir, back, unit, item, f), base):
  match n:
    case 0n:
      ok
    case 1n++p:
      match f:
        case B.Fill{+level, +count, +w}:
          +x = {B.ripe_give(Nat.is_le(unit, level), ps, t, entry, dir, B.supply(back), item, w) : Maybe<&2, B.Work>}
          fill_go_ok(p, g, ps, t, entry, dir, back, unit, item, B.fed(x, level, unit, count, w), base,
            fed_ok(g, ps, x, level, unit, count, w, item, base,
              ripe_give_ok(g, ps, None{}, Nat.is_le(unit, level), t, entry, dir, B.supply(back), item, w), ok))

def capped_ok(+g: Side, +ps: +List<B.Part>, -unit: Nat, f: B.Fill, -item: M.Item, -base: Nat, ok: FillOk(g, ps, item, f, base)) ->
    FillOk(g, ps, item, B.capped(unit, f), base):
  match f:
    case B.Fill{level, count, w}:
      ok

def fill_ok(+g: Side, +ps: +List<B.Part>, f: B.Feed, +t: B.Tick, +level: Nat, +w: B.Work) ->
    FillOk(g, ps, B.item_of(f), B.fill(f, ps, t, level, w), bud(g, ps, None{}, w)):
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      +f0 = {B.Fill{Nat.add(Rate.num(rate), level), 0n, w} : B.Fill}
      capped_ok(g, ps, Rate.den(rate), B.fill.go(6n, ps, t, entry, dir, back, Rate.den(rate), item, f0), item, bud(g, ps, None{}, w),
        fill_go_ok(6n, g, ps, t, entry, dir, back, Rate.den(rate), item, f0, bud(g, ps, None{}, w), A.le_refl(bud(g, ps, None{}, w))))

def PourOk(+g: Side, +ps: +List<B.Part>, p: B.Pour, base: Nat) -> Data:
  match p:
    case B.Pour{levels, coal, sand, w}:
      T.Le(bud(g, ps, None{}, w), Nat.add(inputs(g, coal, sand), base))

def plus_mul(+a: Nat, b: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(a, k), Nat.mul(b, k)), Nat.mul(P.plus(a, b), k)):
  match b:
    case 0n:
      A.le_of_eq(Nat.add(Nat.mul(a, k), 0n), Nat.mul(a, k), A.add_zero(Nat.mul(a, k)))
    case 1n++p:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}],
    [Nat.mul(a, k),
     k,
     Nat.mul(p, k),
     Nat.mul(P.plus(a, p), k)],
    (plus_mul(a, p, k), Unit{}), {==})

def absorb_ok(+g: Side, +ps: +List<B.Part>, f: B.Fill, acc: B.Pour, item: M.Item, +base: Nat, e: M.Yes(B.is_input(item)),
  +got: FillOk(g, ps, item, f, bud(g, ps, None{}, B.work_of(acc))), +ok: PourOk(g, ps, acc, base)) ->
    PourOk(g, ps, B.absorb(f, acc, item), base):
  match f:
    case B.Fill{level, +count, +w}:
      match acc:
        case B.Pour{levels, +coal, +sand, +old}:
          match item:
            case M.Coal{}:
              T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{6n}}},
     T.Claim{T.V{6n}, T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}},
     T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{1n}}],
    [bud(g, ps, None{}, w),
     Nat.mul(P.plus(count, coal), iw(g, M.Coal{})),
     Nat.mul(sand, iw(g, M.Sand{})),
     base,
     Nat.mul(count, iw(g, M.Coal{})),
     Nat.mul(coal, iw(g, M.Coal{})),
     bud(g, ps, None{}, old)],
    (got, (ok, (plus_mul(count, coal, iw(g, M.Coal{})), Unit{}))), {==})
            case M.Sand{}:
              T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{6n}}},
     T.Claim{T.V{6n}, T.Plus{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}},
     T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{2n}}],
    [bud(g, ps, None{}, w),
     Nat.mul(coal, iw(g, M.Coal{})),
     Nat.mul(P.plus(count, sand), iw(g, M.Sand{})),
     base,
     Nat.mul(count, iw(g, M.Sand{})),
     Nat.mul(sand, iw(g, M.Sand{})),
     bud(g, ps, None{}, old)],
    (got, (ok, (plus_mul(count, sand, iw(g, M.Sand{})), Unit{}))), {==})
            case M.Silicon{}:
              Empty.absurd(T.Le(bud(g, ps, None{}, w), Nat.add(inputs(g, coal, sand), base)), M.clash(e))

def feeds_ok(fs: +List<B.Feed>, +g: Side, +ps: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +base: Nat, clean: Clean(fs),
  +ok: PourOk(g, ps, acc, base)) -> PourOk(g, ps, B.pour(fs, ps, t, levels, acc), base):
  match fs:
    case Nil{}:
      ok
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +r}:
      (a, b) = clean
      +f = {B.Feed{entry, dir, back, item, rate} : B.Feed}
      +x = {B.fill(f, ps, t, P.head0(levels), B.work_of(acc)) : B.Fill}
      feeds_ok(r, g, ps, t, P.tail0(levels), B.absorb(x, acc, item), base, b,
        absorb_ok(g, ps, x, acc, item, base, a, fill_ok(g, ps, f, t, P.head0(levels), B.work_of(acc)), ok))

# ---- A whole tick ----

# What a state weighs, with the turns of the smelters that count in it.
def cells_held(+g: Side, +ps: +List<B.Part>, +k: Nat, s: B.State) -> Nat:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      Nat.add(tot(g, cells), turns(k, ps, order))

def AfterOk(+g: Side, +ps: +List<B.Part>, r: B.After, x: Nat) -> Data:
  match r:
    case B.After{s, M.Report{a, b, c}}:
      T.Le(Nat.add(Nat.mul(a, iw(g, M.Silicon{})), cells_held(g, ps, done_w(g), s)), Nat.add(inputs(g, b, c), x))

def deliver_le(f: Bool, +sold: Nat, +k: Nat) -> T.Le(Nat.mul(M.deliver(f, sold), k), Nat.mul(sold, k)):
  match f:
    case True{}:
      A.zero_le(Nat.mul(sold, k))
    case False{}:
      A.le_refl(Nat.mul(sold, k))

def done_le(t: M.Timing, k: Weight, +n: Nat) -> T.Le(Nat.mul(done_w(Side{t, k}), n), Nat.mul(todo_w(Side{t, k}), n)):
  match k:
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}
    case OfBad{}:
      {==}
    case OfSilicon{}:
      A.zero_le(Nat.mul(1n, n))
    case OfTurn{}:
      A.le_refl(Nat.mul(1n, n))

def turns_done(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, xs: +List<Nat>) -> T.Le(turns(done_w(Side{t, k}), ps, xs), turns(todo_w(Side{t, k}), ps, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      A.add_le_add(Nat.mul(done_w(Side{t, k}), oven_on(List.get(&2, B.Part, ps, x))), Nat.mul(todo_w(Side{t, k}), oven_on(List.get(&2, B.Part, ps, x))),
        turns(done_w(Side{t, k}), ps, r), turns(todo_w(Side{t, k}), ps, r), done_le(t, k, oven_on(List.get(&2, B.Part, ps, x))), turns_done(t, k, ps, r))

def close_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, +feeds: +List<B.Feed>, p: B.Pour, +clock: Nat, +fault: Bool, +x: Nat, +ok: PourOk(Side{t, k}, ps, p, x)) ->
    AfterOk(Side{t, k}, ps, B.close(p, clock, fault), x):
  match p:
    case B.Pour{levels, +coal, +sand, w}:
      match w:
        case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          +f = {fault || (lost || wrong) : Bool}
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}},
    [T.Claim{T.V{0n}, T.V{5n}},
     T.Claim{T.V{2n}, T.Plus{T.V{6n}, T.V{7n}}},
     T.Claim{T.V{7n}, T.V{8n}},
     T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.V{6n}}}}, T.Plus{T.V{3n}, T.V{4n}}}],
    [Nat.mul(M.deliver(f, sold), iw(Side{t, k}, M.Silicon{})),
     tot(Side{t, k}, cells),
     turns(done_w(Side{t, k}), ps, List.reverse.go(&2, Nat, done, todo)),
     inputs(Side{t, k}, coal, sand),
     x,
     Nat.mul(sold, iw(Side{t, k}, M.Silicon{})),
     turns(done_w(Side{t, k}), ps, done),
     turns(done_w(Side{t, k}), ps, todo),
     turns(todo_w(Side{t, k}), ps, todo)],
    (deliver_le(f, sold, iw(Side{t, k}, M.Silicon{})), (A.le_of_eq(turns(done_w(Side{t, k}), ps, List.reverse.go(&2, Nat, done, todo)), Nat.add(turns(done_w(Side{t, k}), ps, done), turns(done_w(Side{t, k}), ps, todo)), reversed(done_w(Side{t, k}), ps, done, todo)), (turns_done(t, k, ps, todo), (ok, Unit{})))), {==})

def no_inputs(-t: M.Timing, +b: Nat, +c: Nat) -> {inputs(Side{t, OfBad{}}, b, c) == 0n : Nat}:
  %Equal.sym(Nat, Nat.mul(b, 0n), 0n, A.mul_zero(b)) : {Nat.add(_, Nat.mul(c, 0n)) == 0n : Nat}
  A.mul_zero(c)

def poured_bad(+t: M.Timing, +ps: +List<B.Part>, p: B.Pour, +x: Nat, +none: T.Le(x, 0n), +ok: PourOk(Side{t, OfBad{}}, ps, p, x)) ->
    T.Le(bud(Side{t, OfBad{}}, ps, None{}, B.work_of(p)), 0n):
  match p:
    case B.Pour{levels, +coal, +sand, +w}:
      T.lin(T.Claim{T.V{0n}, T.K{0n}},
    [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
     T.Claim{T.V{2n}, T.K{0n}},
     T.Claim{T.V{1n}, T.K{0n}}],
    [bud(Side{t, OfBad{}}, ps, None{}, w),
     inputs(Side{t, OfBad{}}, coal, sand),
     x],
    (ok, (none, (A.le_of_eq(inputs(Side{t, OfBad{}}, coal, sand), 0n, no_inputs(t, coal, sand)), Unit{}))), {==})

def ran_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, +tk: B.Tick, p: B.Pour, +x: Nat, +geared: Geared(t, ps),
  +bad: T.Le(bud(Side{t, OfBad{}}, ps, None{}, B.work_of(p)), 0n), +ok: PourOk(Side{t, k}, ps, p, x)) -> PourOk(Side{t, k}, ps, B.ran(ps, tk, p), x):
  match p:
    case B.Pour{levels, +coal, +sand, +w}:
      A.le_trans(bud(Side{t, k}, ps, None{}, B.run(Nat.mul(4n, List.length(&2, B.Part, ps)), ps, tk, w)), bud(Side{t, k}, ps, None{}, w),
        Nat.add(inputs(Side{t, k}, coal, sand), x), run_ok(Nat.mul(4n, List.length(&2, B.Part, ps)), t, k, ps, tk, w, geared, bad), ok)

def begin_ok(+g: Side, +ps: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>) ->
    PourOk(g, ps, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, Nat.add(tot(g, cells), turns(todo_w(g), ps, order))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.V{0n}, T.V{1n}}},
    [],
    [tot(g, cells),
     turns(todo_w(g), ps, order)],
    Unit{}, {==})

# One tick, from any state whose smelters' progress is below a full craft.
def tick_ok(+t: M.Timing, +k: Weight, +ps: +List<B.Part>, +feeds: +List<B.Feed>, s: B.State, +geared: Geared(t, ps), +clean: Clean(feeds),
  +bad: T.Le(cells_held(Side{t, OfBad{}}, ps, 0n, s), 0n)) ->
    AfterOk(Side{t, k}, ps, B.tick(B.Plant{ps, feeds}, s), cells_held(Side{t, k}, ps, todo_w(Side{t, k}), s)):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +now = {B.later(clock) : Nat}
      +tk = {B.tick_of(now, warm) : B.Tick}
      +p0 = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      +p1 = {B.pour(feeds, ps, tk, levels, p0) : B.Pour}
      +xb = {Nat.add(tot(Side{t, OfBad{}}, cells), turns(0n, ps, order)) : Nat}
      +xk = {Nat.add(tot(Side{t, k}, cells), turns(todo_w(Side{t, k}), ps, order)) : Nat}
      close_ok(t, k, ps, feeds, B.ran(ps, tk, p1), now, fault, xk,
        ran_ok(t, k, ps, tk, p1, xk, geared,
          poured_bad(t, ps, p1, xb, bad, feeds_ok(feeds, Side{t, OfBad{}}, ps, tk, levels, p0, xb, clean, begin_ok(Side{t, OfBad{}}, ps, cells, order))),
          feeds_ok(feeds, Side{t, k}, ps, tk, levels, p0, xk, clean, begin_ok(Side{t, k}, ps, cells, order))))

# ---- Any number of ticks ----

# What every state of a run has: p bounds the powered smelters.
def Good(+t: M.Timing, p: Nat, x: B.Live) -> Data:
  match x:
    case B.Live{B.Plant{+ps, +feeds}, +s}:
      M.Both(M.Both(Geared(t, ps), Clean(feeds)),
        M.Both(T.Le(cells_held(Side{t, OfBad{}}, ps, 0n, s), 0n), T.Le(cells_held(Side{t, OfTurn{}}, ps, 1n, s), p)))

def held(+g: Side, x: B.Live) -> Nat:
  match x:
    case B.Live{B.Plant{+ps, feeds}, s}:
      cells_held(g, ps, done_w(g), s)

def turns_paid(+t: M.Timing, +ps: +List<B.Part>, s: B.State, k: Weight, +p: Nat, +most: T.Le(cells_held(Side{t, OfTurn{}}, ps, 1n, s), p)) ->
    T.Le(cells_held(Side{t, k}, ps, todo_w(Side{t, k}), s), Nat.add(Nat.mul(gain_w(Side{t, k}), p), cells_held(Side{t, k}, ps, done_w(Side{t, k}), s))):
  match s:
    case B.State{+cells, +order, levels, clock, warm, fault}:
      match k:
        case OfCoal{}:
          A.le_refl(Nat.add(tot(Side{t, OfCoal{}}, cells), turns(0n, ps, order)))
        case OfSand{}:
          A.le_refl(Nat.add(tot(Side{t, OfSand{}}, cells), turns(0n, ps, order)))
        case OfBad{}:
          A.le_refl(Nat.add(tot(Side{t, OfBad{}}, cells), turns(0n, ps, order)))
        case OfTurn{}:
          A.le_refl(Nat.add(tot(Side{t, OfTurn{}}, cells), turns(1n, ps, order)))
        case OfSilicon{}:
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.V{0n}, T.V{3n}}}},
    [T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}],
    [tot(Side{t, OfSilicon{}}, cells),
     turns(1n, ps, order),
     p,
     turns(0n, ps, order),
     tot(Side{t, OfTurn{}}, cells)],
    (most, Unit{}), {==})

def after_ok(+g: Side, +ps: +List<B.Part>, -feeds: +List<B.Feed>, r: B.After, +x: Nat, +y: Nat, +ok: AfterOk(g, ps, r, x), +le: T.Le(x, y)) ->
    T.Le(Nat.add(Nat.mul(M.silicon_in(B.report_of(r)), iw(g, M.Silicon{})), held(g, B.after(B.Plant{ps, feeds}, r))),
      Nat.add(inputs(g, M.coal_in(B.report_of(r)), M.sand_in(B.report_of(r))), y)):
  match r:
    case B.After{+s, M.Report{+a, +b, +c}}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}},
     T.Claim{T.V{4n}, T.V{3n}}],
    [Nat.mul(a, iw(g, M.Silicon{})),
     cells_held(g, ps, done_w(g), s),
     inputs(g, b, c),
     y,
     x],
    (ok, (le, Unit{})), {==})

def good_after(+t: M.Timing, +ps: +List<B.Part>, +feeds: +List<B.Feed>, r: B.After, +x: Nat, +y: Nat, +p: Nat, geared: Geared(t, ps), clean: Clean(feeds),
  +none: T.Le(x, 0n), +most: T.Le(y, p), +bad: AfterOk(Side{t, OfBad{}}, ps, r, x), +turn: AfterOk(Side{t, OfTurn{}}, ps, r, y)) -> Good(t, p, B.after(B.Plant{ps, feeds}, r)):
  match r:
    case B.After{+s, M.Report{+a, +b, +c}}:
      ((geared, clean), (
        T.lin(T.Claim{T.V{1n}, T.K{0n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
     T.Claim{T.V{3n}, T.K{0n}},
     T.Claim{T.V{2n}, T.K{0n}}],
    [Nat.mul(a, 0n),
     cells_held(Side{t, OfBad{}}, ps, 0n, s),
     inputs(Side{t, OfBad{}}, b, c),
     x],
    (bad, (none, (A.le_of_eq(inputs(Side{t, OfBad{}}, b, c), 0n, no_inputs(t, b, c)), Unit{}))), {==}),
        T.lin(T.Claim{T.V{1n}, T.V{4n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
     T.Claim{T.V{3n}, T.V{4n}},
     T.Claim{T.V{2n}, T.K{0n}}],
    [Nat.mul(a, 0n),
     cells_held(Side{t, OfTurn{}}, ps, 1n, s),
     inputs(Side{t, OfTurn{}}, b, c),
     y,
     p],
    (turn, (most, (A.le_of_eq(inputs(Side{t, OfTurn{}}, b, c), 0n, no_inputs(t, b, c)), Unit{}))), {==})))

def step_good_in(+t: M.Timing, +p: Nat, +ps: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, a: M.Both(Geared(t, ps), Clean(feeds)),
  b: M.Both(T.Le(cells_held(Side{t, OfBad{}}, ps, 0n, s), 0n), T.Le(cells_held(Side{t, OfTurn{}}, ps, 1n, s), p))) -> Good(t, p, B.step(B.Live{B.Plant{ps, feeds}, s})):
  (+geared, +clean) = a
  (+bad, +most) = b
  good_after(t, ps, feeds, B.tick(B.Plant{ps, feeds}, s), cells_held(Side{t, OfBad{}}, ps, 0n, s), cells_held(Side{t, OfTurn{}}, ps, 1n, s), p, geared, clean, bad, most,
    tick_ok(t, OfBad{}, ps, feeds, s, geared, clean, bad), tick_ok(t, OfTurn{}, ps, feeds, s, geared, clean, bad))

def step_good(+t: M.Timing, +p: Nat, x: B.Live, good: Good(t, p, x)) -> Good(t, p, B.step(x)):
  match x:
    case B.Live{B.Plant{+ps, +feeds}, +s}:
      (a, b) = good
      step_good_in(t, p, ps, feeds, s, a, b)

def step_ledger_in(+t: M.Timing, +k: Weight, +p: Nat, +ps: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, a: M.Both(Geared(t, ps), Clean(feeds)),
  b: M.Both(T.Le(cells_held(Side{t, OfBad{}}, ps, 0n, s), 0n), T.Le(cells_held(Side{t, OfTurn{}}, ps, 1n, s), p))) -> T.Le(Nat.add(Nat.mul(B.silicon(B.Live{B.Plant{ps, feeds}, s}), iw(Side{t, k}, M.Silicon{})), held(Side{t, k}, B.step(B.Live{B.Plant{ps, feeds}, s}))),
      Nat.add(inputs(Side{t, k}, B.coal(B.Live{B.Plant{ps, feeds}, s}), B.sand(B.Live{B.Plant{ps, feeds}, s})), Nat.add(Nat.mul(gain_w(Side{t, k}), p), held(Side{t, k}, B.Live{B.Plant{ps, feeds}, s})))):
  (+geared, +clean) = a
  (+bad, +most) = b
  after_ok(Side{t, k}, ps, feeds, B.tick(B.Plant{ps, feeds}, s), cells_held(Side{t, k}, ps, todo_w(Side{t, k}), s),
    Nat.add(Nat.mul(gain_w(Side{t, k}), p), cells_held(Side{t, k}, ps, done_w(Side{t, k}), s)),
    tick_ok(t, k, ps, feeds, s, geared, clean, bad), turns_paid(t, ps, s, k, p, most))

def step_ledger(+t: M.Timing, +k: Weight, +p: Nat, x: B.Live, good: Good(t, p, x)) ->
    T.Le(Nat.add(Nat.mul(B.silicon(x), iw(Side{t, k}, M.Silicon{})), held(Side{t, k}, B.step(x))),
      Nat.add(inputs(Side{t, k}, B.coal(x), B.sand(x)), Nat.add(Nat.mul(gain_w(Side{t, k}), p), held(Side{t, k}, x)))):
  match x:
    case B.Live{B.Plant{+ps, +feeds}, +s}:
      (a, b) = good
      step_ledger_in(t, k, p, ps, feeds, s, a, b)

def made_s(n: Nat, x: B.Live) -> Nat:
  C.made(~B.Live, ~B.step, ~B.silicon, n, x)

def made_c(n: Nat, x: B.Live) -> Nat:
  C.made(~B.Live, ~B.step, ~B.coal, n, x)

def made_a(n: Nat, x: B.Live) -> Nat:
  C.made(~B.Live, ~B.step, ~B.sand, n, x)

def split_le(+a: Nat, +b: Nat, +k: Nat) -> T.Le(Nat.mul(Nat.add(a, b), k), Nat.add(Nat.mul(a, k), Nat.mul(b, k))):
  A.le_of_eq(Nat.mul(Nat.add(a, b), k), Nat.add(Nat.mul(a, k), Nat.mul(b, k)), A.add_mul(a, b, k))

def join_le(+a: Nat, +b: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(a, k), Nat.mul(b, k)), Nat.mul(Nat.add(a, b), k)):
  A.le_of_eq(Nat.add(Nat.mul(a, k), Nat.mul(b, k)), Nat.mul(Nat.add(a, b), k),
    Equal.sym(Nat, Nat.mul(Nat.add(a, b), k), Nat.add(Nat.mul(a, k), Nat.mul(b, k)), A.add_mul(a, b, k)))

# What n ticks deliver, against what they take in and the smelters' marks.
def ledger(n: Nat, +t: M.Timing, +k: Weight, +p: Nat, +x: B.Live, +good: Good(t, p, x)) ->
    T.Le(Nat.mul(made_s(n, x), iw(Side{t, k}, M.Silicon{})),
      Nat.add(inputs(Side{t, k}, made_c(n, x), made_a(n, x)), Nat.add(Nat.mul(n, Nat.mul(gain_w(Side{t, k}), p)), held(Side{t, k}, x)))):
  match n:
    case 0n:
      A.zero_le(Nat.add(inputs(Side{t, k}, 0n, 0n), Nat.add(0n, held(Side{t, k}, x))))
    case 1n++m:
      +y = {B.step(x) : B.Live}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{7n}, T.V{8n}}},
     T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.V{1n}},
     T.Claim{T.Plus{T.V{11n}, T.V{12n}}, T.V{2n}},
     T.Claim{T.Plus{T.V{7n}, T.V{6n}}, T.Plus{T.Plus{T.V{9n}, T.V{11n}}, T.Plus{T.V{3n}, T.V{5n}}}},
     T.Claim{T.V{8n}, T.Plus{T.Plus{T.V{10n}, T.V{12n}}, T.Plus{T.V{4n}, T.V{6n}}}}],
    [Nat.mul(Nat.add(B.silicon(x), made_s(m, y)), iw(Side{t, k}, M.Silicon{})),
     Nat.mul(Nat.add(B.coal(x), made_c(m, y)), iw(Side{t, k}, M.Coal{})),
     Nat.mul(Nat.add(B.sand(x), made_a(m, y)), iw(Side{t, k}, M.Sand{})),
     Nat.mul(gain_w(Side{t, k}), p),
     Nat.mul(m, Nat.mul(gain_w(Side{t, k}), p)),
     held(Side{t, k}, x),
     held(Side{t, k}, y),
     Nat.mul(B.silicon(x), iw(Side{t, k}, M.Silicon{})),
     Nat.mul(made_s(m, y), iw(Side{t, k}, M.Silicon{})),
     Nat.mul(B.coal(x), iw(Side{t, k}, M.Coal{})),
     Nat.mul(made_c(m, y), iw(Side{t, k}, M.Coal{})),
     Nat.mul(B.sand(x), iw(Side{t, k}, M.Sand{})),
     Nat.mul(made_a(m, y), iw(Side{t, k}, M.Sand{}))],
    (split_le(B.silicon(x), made_s(m, y), iw(Side{t, k}, M.Silicon{})), (join_le(B.coal(x), made_c(m, y), iw(Side{t, k}, M.Coal{})), (join_le(B.sand(x), made_a(m, y), iw(Side{t, k}, M.Sand{})), (step_ledger(t, k, p, x, good), (ledger(m, t, k, p, y, step_good(t, p, x, good)), Unit{}))))), {==})

# ---- Powered smelters ----

def ovens(ps: +List<B.Part>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{p, r}:
      Nat.add(oven_on(Some{p}), ovens(r))

def parts_in(m: B.Plant) -> +List<B.Part>:
  match m:
    case B.Plant{ps, feeds}:
      ps

def feeds_in(m: B.Plant) -> +List<B.Feed>:
  match m:
    case B.Plant{ps, feeds}:
      feeds

def ovens_of(+d: B.Design) -> Nat:
  ovens(parts_in(B.compile(B.job(d))))

# Smelters of a design that have power: the only ones that can craft.
def lit_ovens(ps: +List<B.Part>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{B.Oven{True{}, gain, full, near}, r}:
      1n+lit_ovens(r)
    case Con{p, r}:
      lit_ovens(r)

def lit_plant(p: B.Plant) -> Nat:
  match p:
    case B.Plant{parts, feeds}:
      lit_ovens(parts)

def powered(d: B.Design) -> Nat:
  +e = d
  lit_plant(B.compile(B.job(e)))

def lit_same(ps: +List<B.Part>) -> {ovens(ps) == lit_ovens(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Track{speed, armored, rot, front, aligned}, r}:
      lit_same(r)
    case Con{B.Oven{True{}, gain, full, near}, r}:
      Equal.cong(Nat, Nat, x => 1n+x, ovens(r), lit_ovens(r), lit_same(r))
    case Con{B.Oven{False{}, gain, full, near}, r}:
      lit_same(r)
    case Con{B.Hub{near}, r}:
      lit_same(r)
    case Con{B.Cross{near}, r}:
      lit_same(r)
    case Con{B.Span{phase, powered, to, open, ways}, r}:
      lit_same(r)
    case Con{B.Gate{kind, set, near}, r}:
      lit_same(r)
    case Con{B.Lifter{set, unit, full}, r}:
      lit_same(r)
    case Con{B.Stack{dock, front, near}, r}:
      lit_same(r)
    case Con{B.Sink{}, r}:
      lit_same(r)
    case Con{B.Fixed{}, r}:
      lit_same(r)

def plant_same(m: B.Plant) -> {ovens(parts_in(m)) == lit_plant(m) : Nat}:
  match m:
    case B.Plant{ps, feeds}:
      lit_same(ps)

def is_smelter(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case o:
      False{}

def part_on(b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, timing: M.Timing, +places: +List<B.Tile>, +i: Nat, on: Bool, +ws: +List<B.Way>) ->
    {oven_on(Some{B.part_of(b, rot, item, t, timing, places, i, on, ws)}) == M.ones(is_smelter(b) && on) : Nat}:
  match b:
    case B.Smelter{}:
      match timing:
        case M.Float{}:
          {==}
        case M.Nominal{}:
          {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      match timing:
        case M.Float{}:
          {==}
        case M.Nominal{}:
          {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def part_geared(b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, timing: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) ->
    GearedPart(timing, Some{B.part_of(b, rot, item, t, timing, places, i, on, ws)}):
  match b:
    case B.Smelter{}:
      match timing:
        case M.Float{}:
          ({==}, {==})
        case M.Nominal{}:
          ({==}, {==})
    case B.Node{}:
      Unit{}
    case B.Conveyor{}:
      Unit{}
    case B.Titanium{}:
      Unit{}
    case B.Armored{}:
      Unit{}
    case B.Plastanium{}:
      Unit{}
    case B.Junction{}:
      Unit{}
    case B.Bridge{}:
      Unit{}
    case B.Phase{}:
      Unit{}
    case B.Sorter{}:
      Unit{}
    case B.Inverted{}:
      Unit{}
    case B.Router{}:
      Unit{}
    case B.Distributor{}:
      Unit{}
    case B.Overflow{}:
      Unit{}
    case B.Underflow{}:
      Unit{}
    case B.Unloader{}:
      match timing:
        case M.Float{}:
          Unit{}
        case M.Nominal{}:
          Unit{}
    case B.Driver{}:
      Unit{}
    case B.Void{}:
      Unit{}

# The count read off the site, where neither timing nor luck appears. The
# plastanium conveyors replace their parts last.
def lit(+any: Bool, ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(Nat.mul(M.ones(Bool.not(any && B.is_tray(places, Some{k}))), M.ones(is_smelter(B.block_of(t)) && B.bool_at(on, k))),
        lit(any, r, 1n+k, places, on))

def one_time(n: Nat) -> {n == Nat.mul(1n, n) : Nat}:
  Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n))

def same_sum(+a: Nat, +b: Nat, +c: Nat, +d: Nat, e: {a == b : Nat}, f: {c == d : Nat}) -> {Nat.add(a, c) == Nat.add(b, d) : Nat}:
  Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(b, d), Equal.cong(Nat, Nat, x => Nat.add(x, c), a, b, e),
    Equal.cong(Nat, Nat, x => Nat.add(b, x), c, d, f))

def parts_lit(ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +t: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    {ovens(B.parts(ts, k, places, t, on, orders)) == lit(False{}, ts, k, places, on) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +p = {B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x))) : B.Part}
      +n = {M.ones(is_smelter(B.block_of(x)) && B.bool_at(on, k)) : Nat}
      same_sum(oven_on(Some{p}), Nat.mul(1n, n), ovens(B.parts(r, 1n+k, places, t, on, orders)), lit(False{}, r, 1n+k, places, on),
        Equal.trans(Nat, oven_on(Some{p}), n, Nat.mul(1n, n),
          part_on(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x))), one_time(n)),
        parts_lit(r, 1n+k, places, t, on, orders))

def stacked_on(tray: Bool, +p: B.Part, -dock: B.Dock, -front: Maybe<&2, Nat>, -ws: +List<B.Way>, +n: Nat, e: {oven_on(Some{p}) == n : Nat}) ->
    {oven_on(Some{B.stacked(tray, p, dock, front, ws)}) == Nat.mul(M.ones(Bool.not(tray)), n) : Nat}:
  match tray:
    case True{}:
      {==}
    case False{}:
      Equal.trans(Nat, oven_on(Some{p}), n, Nat.mul(1n, n), e, one_time(n))

def stacks_lit(ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +t: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>, +rings: +List<B.Ring>, +ds: +List<B.Dock>) ->
    {ovens(B.stacks(B.parts(ts, k, places, t, on, orders), k, places, rings, ds)) == lit(True{}, ts, k, places, on) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +p = {B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x))) : B.Part}
      +n = {M.ones(is_smelter(B.block_of(x)) && B.bool_at(on, k)) : Nat}
      +q = {B.stacked(B.is_tray(places, Some{k}), p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k})), B.ring_at(rings, k)) : B.Part}
      same_sum(oven_on(Some{q}), Nat.mul(M.ones(Bool.not(B.is_tray(places, Some{k}))), n),
        ovens(B.stacks(B.parts(r, 1n+k, places, t, on, orders), 1n+k, places, rings, ds)), lit(True{}, r, 1n+k, places, on),
        stacked_on(B.is_tray(places, Some{k}), p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k})), B.ring_at(rings, k), n,
          part_on(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x)))),
        stacks_lit(r, 1n+k, places, t, on, orders, rings, ds))

def trays_lit(any: Bool, +places: +List<B.Tile>, +t: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    {ovens(B.trays(any, B.parts(places, 0n, places, t, on, orders), places, orders)) == lit(any, places, 0n, places, on) : Nat}:
  match any:
    case False{}:
      parts_lit(places, 0n, places, t, on, orders)
    case True{}:
      stacks_lit(places, 0n, places, t, on, orders, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders)))

def lit_site(s: B.Site) -> Nat:
  match s:
    case B.Site{+places, feeds, nodes, own}:
      lit(B.has_tray(places), places, 0n, places, B.power(places, nodes, own))

def plant_lit(s: B.Site, +t: M.Timing, l: B.Luck) -> {ovens(parts_in(B.plant_of(s, t, l))) == lit_site(s) : Nat}:
  match s:
    case B.Site{+places, feeds, +nodes, +own}:
      match l:
        case B.Luck{+orders, used}:
          trays_lit(B.has_tray(places), places, t, B.power(places, nodes, own), orders)

# Neither the timing nor the luck changes which smelters have power.
law powered_always:
  for +d: B.Design
  for +t: M.Timing
  for +l: B.Luck
  {ovens(parts_in(B.compile(B.Job{d, t, l}))) == powered(d) : Nat}

def powered_always(d, t, l):
  Equal.trans(Nat, ovens(parts_in(B.plant_of(B.site(d), t, l))), ovens_of(d), powered(d),
    Equal.trans(Nat, ovens(parts_in(B.plant_of(B.site(d), t, l))), lit_site(B.site(d)), ovens(parts_in(B.plant_of(B.site(d), M.Nominal{}, B.no_luck()))),
      plant_lit(B.site(d), t, l),
      Equal.sym(Nat, ovens(parts_in(B.plant_of(B.site(d), M.Nominal{}, B.no_luck()))), lit_site(B.site(d)), plant_lit(B.site(d), M.Nominal{}, B.no_luck()))),
    plant_same(B.compile(B.job(d))))

# ---- The start ----

def parts_geared(ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +t: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    Geared(t, B.parts(ts, k, places, t, on, orders)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (part_geared(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(places, 0n, x))),
        parts_geared(r, 1n+k, places, t, on, orders))

def stacked_geared(+t: M.Timing, tray: Bool, -p: B.Part, -dock: B.Dock, -front: Maybe<&2, Nat>, -ws: +List<B.Way>, e: GearedPart(t, Some{p})) ->
    GearedPart(t, Some{B.stacked(tray, p, dock, front, ws)}):
  match tray:
    case True{}:
      Unit{}
    case False{}:
      e

def stacks_geared(+t: M.Timing, ps: +List<B.Part>, +k: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>, e: Geared(t, ps)) ->
    Geared(t, B.stacks(ps, k, places, rings, ds)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{p, r}:
      (a, b) = e
      (stacked_geared(t, B.is_tray(places, Some{k}), p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), B.rot_at(places, Some{k})), B.ring_at(rings, k), a),
        stacks_geared(t, r, 1n+k, places, rings, ds, b))

def trays_geared(+t: M.Timing, any: Bool, +ps: +List<B.Part>, +places: +List<B.Tile>, +orders: +List<B.Row>, e: Geared(t, ps)) ->
    Geared(t, B.trays(any, ps, places, orders)):
  match any:
    case False{}:
      e
    case True{}:
      stacks_geared(t, ps, 0n, places, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders)), e)

def smelt_none(t: M.Timing, k: Weight) -> T.Le(cw(Side{t, k}, B.Smelt{0n, 0n, 0n, 0, 0n}), 0n):
  match t k:
    case M.Float{} OfCoal{}:
      {==}
    case M.Float{} OfSand{}:
      {==}
    case M.Float{} OfSilicon{}:
      {==}
    case M.Float{} OfBad{}:
      {==}
    case M.Float{} OfTurn{}:
      {==}
    case M.Nominal{} OfCoal{}:
      {==}
    case M.Nominal{} OfSand{}:
      {==}
    case M.Nominal{} OfSilicon{}:
      {==}
    case M.Nominal{} OfBad{}:
      {==}
    case M.Nominal{} OfTurn{}:
      {==}

def fresh_none(t: M.Timing, k: Weight, b: B.Block, rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>) -> T.Le(cw(Side{t, k}, B.fresh(b, rot, ws, used)), 0n):
  match b:
    case B.Smelter{}:
      smelt_none(t, k)
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      match rot:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}
    case B.Inverted{}:
      match rot:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      match rot:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}
    case B.Underflow{}:
      match rot:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def cells_none(+t: M.Timing, +k: Weight, ts: +List<B.Tile>, +j: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) ->
    T.Le(tot(Side{t, k}, B.cells(ts, j, places, orders, used)), 0n):
  match ts:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      A.add_le_add(cw(Side{t, k}, B.fresh(B.block_of(x), B.rot_of(x), B.permute(B.row_at(orders, j), B.near(places, 0n, x)), B.row_at(used, j))), 0n,
        tot(Side{t, k}, B.cells(r, 1n+j, places, orders, used)), 0n,
        fresh_none(t, k, B.block_of(x), B.rot_of(x), B.permute(B.row_at(orders, j), B.near(places, 0n, x)), B.row_at(used, j)),
        cells_none(t, k, r, 1n+j, places, orders, used))

def turns_none(+ps: +List<B.Part>, xs: +List<Nat>) -> T.Le(turns(0n, ps, xs), 0n):
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      turns_none(ps, r)

def rest_from(ps: +List<B.Part>, k: Nat) -> +List<B.Part>:
  match ps k:
    case Nil{} _:
      Nil{}
    case Con{p, r} 0n:
      p <> r
    case Con{p, r} 1n+j:
      rest_from(r, j)

def head_and_rest(+p: B.Part, r: +List<B.Part>) -> T.Le(Nat.add(oven_on(Some{p}), ovens(rest_from(r, 0n))), Nat.add(oven_on(Some{p}), ovens(r))):
  match r:
    case Nil{}:
      A.le_refl(Nat.add(oven_on(Some{p}), 0n))
    case Con{+q, +t}:
      A.le_refl(Nat.add(oven_on(Some{p}), Nat.add(oven_on(Some{q}), ovens(t))))

def one_more(ps: +List<B.Part>, +k: Nat) -> T.Le(Nat.add(oven_on(List.get(&2, B.Part, ps, k)), ovens(rest_from(ps, 1n+k))), ovens(rest_from(ps, k))):
  match ps k:
    case Nil{} _:
      {==}
    case Con{+p, +r} 0n:
      head_and_rest(p, r)
    case Con{p, +r} 1n++j:
      one_more(r, j)

def cons_turn(yes: Bool, +ps: +List<B.Part>, +k: Nat, +xs: +List<Nat>) ->
    T.Le(turns(1n, ps, B.cons_nat(yes, k, xs)), Nat.add(oven_on(List.get(&2, B.Part, ps, k)), turns(1n, ps, xs))):
  match yes:
    case True{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{1n}}},
    [],
    [oven_on(List.get(&2, B.Part, ps, k)),
     turns(1n, ps, xs)],
    Unit{}, {==})
    case False{}:
      A.le_add_l(oven_on(List.get(&2, B.Part, ps, k)), turns(1n, ps, xs))

# Each smelter has one turn a tick.
def order_turns(ts: +List<B.Tile>, +k: Nat, +ps: +List<B.Part>) -> T.Le(turns(1n, ps, B.order(ts, k)), ovens(rest_from(ps, k))):
  match ts:
    case Nil{}:
      A.zero_le(ovens(rest_from(ps, k)))
    case Con{+x, +r}:
      T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}},
     T.Claim{T.V{3n}, T.V{4n}},
     T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{1n}}],
    [turns(1n, ps, B.cons_nat(B.updates(B.block_of(x)), k, B.order(r, 1n+k))),
     ovens(rest_from(ps, k)),
     oven_on(List.get(&2, B.Part, ps, k)),
     turns(1n, ps, B.order(r, 1n+k)),
     ovens(rest_from(ps, 1n+k))],
    (cons_turn(B.updates(B.block_of(x)), ps, k, B.order(r, 1n+k)), (order_turns(r, 1n+k, ps), (one_more(ps, k), Unit{}))), {==})

def from_start(ps: +List<B.Part>) -> {ovens(rest_from(ps, 0n)) == ovens(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, r}:
      {==}

# ---- What the feeds bring ----

def CleanLeads(ls: +List<B.Lead>) -> Data:
  match ls:
    case Nil{}:
      Unit
    case Con{l, r}:
      M.Both(M.Yes(B.is_input(B.lead_item(l))), CleanLeads(r))

def keep_clean(yes: Bool, l: B.Lead, r: +List<B.Lead>, a: M.Yes(B.is_input(B.lead_item(l))), b: CleanLeads(r)) -> CleanLeads(B.keep(yes, l, r)):
  match yes:
    case True{}:
      (a, b)
    case False{}:
      b

def group_clean(ls: +List<B.Lead>, +item: M.Item, +want: Bool, e: CleanLeads(ls)) -> CleanLeads(B.group(ls, item, want)):
  match ls:
    case Nil{}:
      Unit{}
    case Con{+l, +r}:
      (a, b) = e
      keep_clean(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), l, B.group(r, item, want), a, group_clean(r, item, want, b))

def append_clean(xs: +List<B.Lead>, -ys: +List<B.Lead>, a: CleanLeads(xs), b: CleanLeads(ys)) -> CleanLeads(List.append(&2, B.Lead, xs, ys)):
  match xs:
    case Nil{}:
      b
    case Con{l, r}:
      (c, d) = a
      (c, append_clean(r, ys, d, b))

def grouped_clean(+ls: +List<B.Lead>, +e: CleanLeads(ls)) -> CleanLeads(B.grouped(ls)):
  append_clean(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}),
    group_clean(ls, B.first_item(ls), True{}, e), group_clean(ls, B.first_item(ls), False{}, e))

def feeds_clean(ls: +List<B.Lead>, +k: Nat, e: CleanLeads(ls)) -> Clean(B.feeds_of(ls, k)):
  match ls:
    case Nil{}:
      Unit{}
    case Con{B.Lead{item, entry, at, dir, rate}, r}:
      (a, b) = e
      (a, feeds_clean(r, 1n+k, b))

def lead_in(l: B.Led) -> B.Lead:
  match l:
    case B.Led{extra, lead, own}:
      lead

def led_item(e: B.Entry, -s: Maybe<&2, B.Spot>, -k: Nat, -x: Nat, -y: Nat, -from: Game.Rot, -item: M.Item, -rate: Rate.Rate) ->
    {B.lead_item(lead_in(B.led(e, s, k, x, y, from, item, rate))) == item : M.Item}:
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{b}:
      {==}
    case B.Beamed{b}:
      {==}

def join_clean(l: B.Led, -k: Nat, rest: B.Leads, a: M.Yes(B.is_input(B.lead_item(lead_in(l)))), b: CleanLeads(B.leads_of(rest))) ->
    CleanLeads(B.leads_of(B.join(l, k, rest))):
  match l:
    case B.Led{extra, lead, own}:
      match rest:
        case B.Leads{es, ls, gs}:
          (a, b)

def CleanInlets(ins: +List<P.Inlet>) -> Data:
  match ins:
    case Nil{}:
      Unit
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      M.Both(M.Yes(B.is_input(item)), CleanInlets(r))

def leads_clean(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +k: Nat, e: CleanInlets(ins)) -> CleanLeads(B.leads_of(B.leads(ins, tiles, k))):
  match ins:
    case Nil{}:
      Unit{}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      (a, b) = e
      +s = {B.find(tiles, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      +l = {B.led(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate) : B.Led}
      join_clean(l, k, B.leads(r, tiles, B.next(l, k)),
        (%Equal.sym(M.Item, B.lead_item(lead_in(l)), item, led_item(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate)) : M.Yes(B.is_input(_))
         a), leads_clean(r, tiles, B.next(l, k), b))

def inlet_clean(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate,
  e: M.Yes(B.inlet_at(s, b, x, y, from, item, rate))) -> M.Yes(B.is_input(item)):
  match s:
    case None{}:
      Empty.absurd(M.Yes(B.is_input(item)), M.clash(e))
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      +r = {Rate.is_le(rate, B.carries(blk)) : Bool}
      M.left(B.is_input(item), r, M.right(B.looks_out(b, x, y, from), B.is_input(item) && r,
        M.right(B.is_port(blk), B.looks_out(b, x, y, from) && (B.is_input(item) && r), e)))

def inlets_clean(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +b: B.Bounds, +e: M.Yes(B.inlets_ok(ins, tiles, b))) -> CleanInlets(ins):
  match ins:
    case Nil{}:
      Unit{}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +a = {B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, from, item, rate) : Bool}
      (inlet_clean(B.find(tiles, 0n, x, y), b, x, y, from, item, rate, M.left(a, B.inlets_ok(r, tiles, b), e)),
        inlets_clean(r, tiles, b, M.right(a, B.inlets_ok(r, tiles, b), e)))

def inlets_in(d: B.Design) -> +List<P.Inlet>:
  match d:
    case B.Design{layout, ins, outs, grid}:
      ins

def second_of(a: Bool, b: Bool, -c: Bool, e: M.Yes(a && (b && c))) -> M.Yes(c):
  M.right(b, c, M.right(a, b && c, e))

def ports_clean(d: B.Design, q: Rate.Request, +e: M.Yes(B.ports_ok(d, q))) -> CleanInlets(inlets_in(d)):
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      match q:
        case Rate.Request{wanted, +cb, +sb}:
          +b = {B.bounds(tiles) : B.Bounds}
          +rest = {B.outlets_ok(outs, tiles, b) && (Rate.is_le(P.total(ins, M.Coal{}), cb) && (Rate.is_le(P.total(ins, M.Sand{}), sb) &&
            (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) &&
            (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))) : Bool}
          +mid = {B.inlets_ok(ins, tiles, b) && rest : Bool}
          inlets_clean(ins, tiles, b, M.left(B.inlets_ok(ins, tiles, b), rest,
            M.right(B.some_outlet(outs), mid, M.right(Nat.is_lt(0n, B.smelters(tiles)), B.some_outlet(outs) && mid,
              M.right(B.box_ok(b), Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(outs) && mid), e)))))

def legal_clean(+d: B.Design, +q: Rate.Request, e: M.Yes(B.legal(d, q))) -> CleanInlets(inlets_in(d)):
  ports_clean(d, q, M.right(B.placed(d), B.ports_ok(d, q), e))

def feeds_at(s: B.Site) -> +List<B.Feed>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      feeds

def site_clean(d: B.Design, e: CleanInlets(inlets_in(d))) -> Clean(feeds_at(B.site(d))):
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      +ts = {B.shift(tiles) : +List<B.Tile>}
      +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
      feeds_clean(B.grouped(B.leads_of(ld)), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(B.drains(outs, ts))))),
        grouped_clean(B.leads_of(ld), leads_clean(ins, ts, B.tlen(ts), e)))

# ---- The first state ----

def start_good(s: B.Site, +t: M.Timing, l: B.Luck, -fault: Bool, clean: Clean(feeds_at(s))) ->
    Good(t, ovens(parts_in(B.plant_of(s, t, l))), B.Live{B.plant_of(s, t, l), B.start(s, l, fault)}):
  match s:
    case B.Site{+places, +feeds, +nodes, +own}:
      match l:
        case B.Luck{+orders, +used}:
          +on = {B.power(places, nodes, own) : +List<Bool>}
          +qs = {B.parts(places, 0n, places, t, on, orders) : +List<B.Part>}
          +ps = {B.trays(B.has_tray(places), qs, places, orders) : +List<B.Part>}
          +cs = {B.cells(places, 0n, places, orders, used) : +List<B.Cell>}
          +os = {B.order(places, 0n) : +List<Nat>}
          ((trays_geared(t, B.has_tray(places), qs, places, orders, parts_geared(places, 0n, places, t, on, orders)), clean),
            (A.add_le_add(tot(Side{t, OfBad{}}, cs), 0n, turns(0n, ps, os), 0n, cells_none(t, OfBad{}, places, 0n, places, orders, used), turns_none(ps, os)),
             A.add_le_add(tot(Side{t, OfTurn{}}, cs), 0n, turns(1n, ps, os), ovens(ps), cells_none(t, OfTurn{}, places, 0n, places, orders, used),
               (%from_start(ps) : T.Le(turns(1n, ps, os), _)
                order_turns(places, 0n, ps)))))

# A print holds nothing at the start.
def start_none(s: B.Site, +t: M.Timing, +k: Weight, l: B.Luck, -fault: Bool, ok: {done_w(Side{t, k}) == 0n : Nat}) ->
    T.Le(held(Side{t, k}, B.Live{B.plant_of(s, t, l), B.start(s, l, fault)}), 0n):
  match s:
    case B.Site{+places, +feeds, +nodes, +own}:
      match l:
        case B.Luck{+orders, +used}:
          +ps = {B.trays(B.has_tray(places), B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), places, orders) : +List<B.Part>}
          +cs = {B.cells(places, 0n, places, orders, used) : +List<B.Cell>}
          +os = {B.order(places, 0n) : +List<Nat>}
          %Equal.sym(Nat, done_w(Side{t, k}), 0n, ok) : T.Le(Nat.add(tot(Side{t, k}, cs), turns(_, ps, os)), 0n)
          A.add_le_add(tot(Side{t, k}, cs), 0n, turns(0n, ps, os), 0n, cells_none(t, k, places, 0n, places, orders, used), turns_none(ps, os))

# ---- What no design can do ----

# What n ticks from the start deliver, take in and allow.
def from_start_ok(+d: B.Design, +t: M.Timing, +l: B.Luck, +k: Weight, +n: Nat, clean: CleanInlets(inlets_in(d)), +ok: {done_w(Side{t, k}) == 0n : Nat}) ->
    T.Le(Nat.mul(made_s(n, B.init(B.Job{d, t, l})), iw(Side{t, k}, M.Silicon{})),
      Nat.add(inputs(Side{t, k}, made_c(n, B.init(B.Job{d, t, l})), made_a(n, B.init(B.Job{d, t, l}))), Nat.mul(n, Nat.mul(gain_w(Side{t, k}), powered(d))))):
  +x = {B.init(B.Job{d, t, l}) : B.Live}
  +f = {Bool.not(B.placed(d)) || B.dock_short(B.site(d), l) : Bool}
  +good = {(%powered_always(d, t, l) : Good(t, _, x)
    start_good(B.site(d), t, l, f, site_clean(d, clean))) : Good(t, powered(d), x)}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}},
     T.Claim{T.V{3n}, T.K{0n}}],
    [Nat.mul(made_s(n, x), iw(Side{t, k}, M.Silicon{})),
     inputs(Side{t, k}, made_c(n, x), made_a(n, x)),
     Nat.mul(n, Nat.mul(gain_w(Side{t, k}), powered(d))),
     held(Side{t, k}, x)],
    (ledger(n, t, k, powered(d), x, good), (start_none(B.site(d), t, k, l, f, ok), Unit{})), {==})

# Under either timing, with any luck: 40 ticks of a powered smelter for each
# silicon handed out. Nothing is lost to a constant.
law throughput:
  for +d: B.Design
  for +t: M.Timing
  for +l: B.Luck
  for +n: Nat
  for clean: CleanInlets(inlets_in(d))
  T.Le(Nat.mul(made_s(n, B.init(B.Job{d, t, l})), 40n), Nat.mul(n, powered(d)))

def throughput(d, t, l, n, clean):
  +x = {B.init(B.Job{d, t, l}) : B.Live}
  T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}},
     T.Claim{T.V{3n}, T.K{0n}},
     T.Claim{T.V{4n}, T.K{0n}},
     T.Claim{T.V{2n}, T.V{1n}}],
    [Nat.mul(made_s(n, x), 40n),
     Nat.mul(n, powered(d)),
     Nat.mul(n, Nat.mul(1n, powered(d))),
     Nat.mul(made_c(n, x), 0n),
     Nat.mul(made_a(n, x), 0n)],
    (from_start_ok(d, t, l, OfSilicon{}, n, clean, {==}), (A.le_of_eq(Nat.mul(made_c(n, x), 0n), 0n, A.mul_zero(made_c(n, x))), (A.le_of_eq(Nat.mul(made_a(n, x), 0n), 0n, A.mul_zero(made_a(n, x))), (A.mul_le_mul_l(n, Nat.mul(1n, powered(d)), powered(d), A.le_of_eq(Nat.mul(1n, powered(d)), powered(d), A.one_mul(powered(d)))), Unit{})))), {==})

# The same for a legal design.
law throughput_legal:
  for +d: B.Design
  for +q: Rate.Request
  for legal: M.Yes(B.legal(d, q))
  for +t: M.Timing
  for +l: B.Luck
  for +n: Nat
  T.Le(Nat.mul(made_s(n, B.init(B.Job{d, t, l})), 40n), Nat.mul(n, powered(d)))

def throughput_legal(d, q, legal, t, l, n):
  throughput(d, t, l, n, legal_clean(d, q, legal))

# Each silicon handed out took a coal in.
law coal_used:
  for +d: B.Design
  for +t: M.Timing
  for +l: B.Luck
  for +n: Nat
  for clean: CleanInlets(inlets_in(d))
  T.Le(made_s(n, B.init(B.Job{d, t, l})), made_c(n, B.init(B.Job{d, t, l})))

def coal_used(d, t, l, n, clean):
  +x = {B.init(B.Job{d, t, l}) : B.Live}
  T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}},
     T.Claim{T.V{0n}, T.V{2n}},
     T.Claim{T.V{3n}, T.V{1n}},
     T.Claim{T.V{4n}, T.K{0n}},
     T.Claim{T.V{5n}, T.K{0n}}],
    [made_s(n, x),
     made_c(n, x),
     Nat.mul(made_s(n, x), 1n),
     Nat.mul(made_c(n, x), 1n),
     Nat.mul(made_a(n, x), 0n),
     Nat.mul(n, 0n)],
    (from_start_ok(d, t, l, OfCoal{}, n, clean, {==}), (A.le_of_eq(made_s(n, x), Nat.mul(made_s(n, x), 1n), Equal.sym(Nat, Nat.mul(made_s(n, x), 1n), made_s(n, x), A.mul_one(made_s(n, x)))), (A.le_of_eq(Nat.mul(made_c(n, x), 1n), made_c(n, x), A.mul_one(made_c(n, x))), (A.le_of_eq(Nat.mul(made_a(n, x), 0n), 0n, A.mul_zero(made_a(n, x))), (A.le_of_eq(Nat.mul(n, 0n), 0n, A.mul_zero(n)), Unit{}))))), {==})

# And two sand.
law sand_used:
  for +d: B.Design
  for +t: M.Timing
  for +l: B.Luck
  for +n: Nat
  for clean: CleanInlets(inlets_in(d))
  T.Le(Nat.mul(2n, made_s(n, B.init(B.Job{d, t, l}))), made_a(n, B.init(B.Job{d, t, l})))

def sand_used(d, t, l, n, clean):
  +x = {B.init(B.Job{d, t, l}) : B.Live}
  T.lin(T.Claim{T.V{0n}, T.V{1n}},
    [T.Claim{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}},
     T.Claim{T.V{0n}, T.V{2n}},
     T.Claim{T.V{4n}, T.V{1n}},
     T.Claim{T.V{3n}, T.K{0n}},
     T.Claim{T.V{5n}, T.K{0n}}],
    [Nat.mul(2n, made_s(n, x)),
     made_a(n, x),
     Nat.mul(made_s(n, x), 2n),
     Nat.mul(made_c(n, x), 0n),
     Nat.mul(made_a(n, x), 1n),
     Nat.mul(n, 0n)],
    (from_start_ok(d, t, l, OfSand{}, n, clean, {==}), (A.le_of_eq(Nat.mul(2n, made_s(n, x)), Nat.mul(made_s(n, x), 2n), A.mul_comm(2n, made_s(n, x))), (A.le_of_eq(Nat.mul(made_a(n, x), 1n), made_a(n, x), A.mul_one(made_a(n, x))), (A.le_of_eq(Nat.mul(made_c(n, x), 0n), 0n, A.mul_zero(made_c(n, x))), (A.le_of_eq(Nat.mul(n, 0n), 0n, A.mul_zero(n)), Unit{}))))), {==})

# ---- From runs to requests ----

# The text of model/Best.bend and model/Final.bend.
def wanted(q: Rate.Request) -> Rate.Rate:
  match q:
    case Rate.Request{w, c, s}:
      w

def Wants(q: Rate.Request) -> Data:
  M.Yes(Nat.is_lt(0n, Rate.num(wanted(q))))

# n smelters, each crafting once per 40 ticks, can make what q wants per tick:
# num * 40 <= n * den, with num / den = Rate.per_tick(wanted).
def Enough(+q: Rate.Request, n: Nat) -> Data:
  M.Yes(Nat.is_le(Nat.mul(Rate.num(Rate.per_tick(wanted(q))), 40n), Nat.mul(n, Rate.den(Rate.per_tick(wanted(q))))))

def swap_last(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(Nat.mul(a, b), c) == Nat.mul(Nat.mul(a, c), b) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, c), b), A.mul_assoc(a, b, c),
    Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(a, Nat.mul(c, b)), Nat.mul(Nat.mul(a, c), b),
      Equal.cong(Nat, Nat, x => Nat.mul(a, x), Nat.mul(b, c), Nat.mul(c, b), A.mul_comm(b, c)),
      Equal.sym(Nat, Nat.mul(Nat.mul(a, c), b), Nat.mul(a, Nat.mul(c, b)), A.mul_assoc(a, c, b))))

# num t <= e made + c and made z <= t p give (num z) t <= (e p) t + c z.
def keeps_up(+num: Nat, +e: Nat, +made: Nat, +c: Nat, +t: Nat, +p: Nat, +z: Nat, +h: T.Le(Nat.mul(num, t), Nat.add(Nat.mul(e, made), c)),
  +g: T.Le(Nat.mul(made, z), Nat.mul(t, p))) -> T.Le(Nat.mul(Nat.mul(num, z), t), Nat.add(Nat.mul(Nat.mul(e, p), t), Nat.mul(c, z))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.V{0n}, T.V{3n}},
     T.Claim{T.V{3n}, T.V{4n}},
     T.Claim{T.V{4n}, T.Plus{T.V{5n}, T.V{2n}}},
     T.Claim{T.V{5n}, T.V{6n}},
     T.Claim{T.V{6n}, T.V{7n}},
     T.Claim{T.V{7n}, T.V{8n}},
     T.Claim{T.V{8n}, T.V{1n}}],
    [Nat.mul(Nat.mul(num, z), t),
     Nat.mul(Nat.mul(e, p), t),
     Nat.mul(c, z),
     Nat.mul(Nat.mul(num, t), z),
     Nat.mul(Nat.add(Nat.mul(e, made), c), z),
     Nat.mul(Nat.mul(e, made), z),
     Nat.mul(e, Nat.mul(made, z)),
     Nat.mul(e, Nat.mul(t, p)),
     Nat.mul(Nat.mul(e, t), p)],
    (A.le_of_eq(Nat.mul(Nat.mul(num, z), t), Nat.mul(Nat.mul(num, t), z), swap_last(num, z, t)), (A.mul_le_mul_r(Nat.mul(num, t), Nat.add(Nat.mul(e, made), c), z, h), (split_le(Nat.mul(e, made), c, z), (A.le_of_eq(Nat.mul(Nat.mul(e, made), z), Nat.mul(e, Nat.mul(made, z)), A.mul_assoc(e, made, z)), (A.mul_le_mul_l(e, Nat.mul(made, z), Nat.mul(t, p), g), (A.le_of_eq(Nat.mul(e, Nat.mul(t, p)), Nat.mul(Nat.mul(e, t), p), Equal.sym(Nat, Nat.mul(Nat.mul(e, t), p), Nat.mul(e, Nat.mul(t, p)), A.mul_assoc(e, t, p))), (A.le_of_eq(Nat.mul(Nat.mul(e, t), p), Nat.mul(Nat.mul(e, p), t), swap_last(e, t, p)), Unit{}))))))), {==})

# (den n) p = (n p) den.
def copies_first(+den: Nat, +n: Nat, +p: Nat) -> {Nat.mul(Nat.mul(den, n), p) == Nat.mul(Nat.mul(n, p), den) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(den, n), p), Nat.mul(den, Nat.mul(n, p)), Nat.mul(Nat.mul(n, p), den), A.mul_assoc(den, n, p), A.mul_comm(den, Nat.mul(n, p)))

def enough_at(+num: Nat, +den: Nat, +n: Nat, +d: B.Design, +t: M.Timing, +l: B.Luck, clean: CleanInlets(inlets_in(d)),
  runs: C.sustained(~B.Live, ~B.step, ~B.silicon, num, Nat.mul(den, n), B.init(B.Job{d, t, l}))) ->
    T.Le(Nat.mul(num, 40n), Nat.mul(Nat.mul(n, powered(d)), den)):
  (+c, all) = runs
  +s = {1n+Nat.mul(c, 40n) : Nat}
  +e = {Nat.mul(den, n) : Nat}
  +m = {made_s(s, B.init(B.Job{d, t, l})) : Nat}
  %copies_first(den, n, powered(d)) : T.Le(Nat.mul(num, 40n), _)
  Supply.slope(Nat.mul(num, 40n), Nat.mul(e, powered(d)), Nat.mul(c, 40n), s, A.le_refl(s),
    keeps_up(num, e, m, c, s, powered(d), 40n, A.le_of_covers(Nat.mul(num, s), Nat.add(Nat.mul(e, m), c), all(s)), throughput(d, t, l, s, clean)))

def yield_serves(q: Rate.Request, +d: B.Design, +n: Nat, legal: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), serves: B.serves(B.job(d), q, n)) ->
    Enough(q, Nat.mul(n, powered(d))):
  match q:
    case Rate.Request{+w, +c, +s}:
      (del, rest) = serves
      enough_at(Rate.num(Rate.per_tick(w)), Rate.den(Rate.per_tick(w)), n, d, M.Nominal{}, B.no_luck(),
        legal_clean(d, M.split(Rate.Request{w, c, s}, Nat.sub(n, 1n)), legal),
        Service.one_delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(w), B.init(B.job(d)), n, del))

def ran_nominal(+q: Rate.Request, +d: B.Design, +n: Nat, both: B.serves(B.job(d), q, n) &
  T.busy_on(~B.Live, ~B.step, ~L.dial, B.init(B.Job{d, M.Float{}, B.no_luck()}), q, n)) -> B.serves(B.job(d), q, n):
  (serves, busy) = both
  serves

def yield_first(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works1(q, d, n)) -> Enough(q, Nat.mul(n, powered(d))):
  (legal, runs) = w
  yield_serves(q, d, n, legal, ran_nominal(q, d, n, runs(B.no_luck())))

# Model/Final.bend's Yield. It also holds for q that want nothing and for n = 0.
law yield:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for wants: Wants(q)
  for some: M.Yes(Nat.is_lt(0n, n))
  for works: L.works(q, d, n)
  Enough(q, Nat.mul(n, powered(d)))

def yield(q, d, n, wants, some, works):
  yield_first(q, d, n, L.works_works1(q, d, n, works))

# ---- Coal and sand ----

def rates_at(+a: Nat, +p: Nat, +b: Nat, +q: Nat, +d: Nat, +r: Nat, +n: Nat, +e: B.Design, +w: M.Timing, +l: B.Luck, +clean: CleanInlets(inlets_in(e)),
  del: C.sustained(~B.Live, ~B.step, ~B.silicon, a, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), n), B.init(B.Job{e, w, l})),
  dc: C.bounded(~B.Live, ~B.step, ~B.coal, b, Nat.mul(1n+Nat.add(q, Nat.mul(59n, 1n+q)), n), B.init(B.Job{e, w, l})),
  ds: C.bounded(~B.Live, ~B.step, ~B.sand, d, Nat.mul(1n+Nat.add(r, Nat.mul(59n, 1n+r)), n), B.init(B.Job{e, w, l}))) ->
    Supply.Fits(Rate.Request{Rate.Rate{a, p}, Rate.Rate{b, q}, Rate.Rate{d, r}}):
  (+c1, all1) = del
  (+c2, all2) = dc
  (+c3, all3) = ds
  +x = {B.init(B.Job{e, w, l}) : B.Live}
  +e1 = {Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
  +e2 = {Nat.add(q, Nat.mul(59n, 1n+q)) : Nat}
  +e3 = {Nat.add(r, Nat.mul(59n, 1n+r)) : Nat}
  +kc = {Nat.add(Nat.mul(1n+e2, c1), Nat.mul(1n+e1, c2)) : Nat}
  +ks = {Nat.add(Nat.mul(1n+e3, Nat.mul(2n, c1)), Nat.mul(1n+e1, c3)) : Nat}
  +t = {1n+Nat.add(kc, ks) : Nat}
  +si = {made_s(t, x) : Nat}
  +co = {made_c(t, x) : Nat}
  +sa = {made_a(t, x) : Nat}
  +h1 = {A.le_of_covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(1n+e1, n), si), c1), all1(t)) :
    T.Le(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(1n+e1, n), si), c1))}
  (Supply.per_tick_back(Rate.Rate{a, p}, Rate.Rate{b, q},
     Supply.slope(Nat.mul(a, 1n+e2), Nat.mul(b, 1n+e1), kc, t, A.le_add_r(kc, ks),
       Supply.outpaces(a, 1n+e1, b, 1n+e2, n, si, co, c1, c2, t, h1,
         A.le_of_covers(Nat.mul(Nat.mul(1n+e2, n), co), Nat.add(Nat.mul(b, t), c2), all2(t)),
         coal_used(e, w, l, t, clean)))),
   Supply.per_tick_back(Rate.Rate{Nat.mul(2n, a), p}, Rate.Rate{d, r},
     Supply.slope(Nat.mul(Nat.mul(2n, a), 1n+e3), Nat.mul(d, 1n+e1), ks, t, A.le_add_l(kc, ks),
       Supply.outpaces(Nat.mul(2n, a), 1n+e1, d, 1n+e3, n, Nat.mul(2n, si), sa, Nat.mul(2n, c1), c3, t,
         Supply.doubled(a, Nat.mul(1n+e1, n), si, c1, t, h1),
         A.le_of_covers(Nat.mul(Nat.mul(1n+e3, n), sa), Nat.add(Nat.mul(d, t), c3), all3(t)),
         sand_used(e, w, l, t, clean)))))

def fits_serves(q: Rate.Request, +d: B.Design, +n: Nat, clean: CleanInlets(inlets_in(d)), serves: B.serves(B.job(d), q, n)) -> Supply.Fits(q):
  match q:
    case Rate.Request{Rate.Rate{+a, +p}, Rate.Rate{+b, +c}, Rate.Rate{+e, +r}}:
      (del, rest) = serves
      (dc, ds) = rest
      +x = {B.init(B.job(d)) : B.Live}
      rates_at(a, p, b, c, e, r, n, d, M.Nominal{}, B.no_luck(), clean,
        Service.one_delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(Rate.Rate{a, p}), x, n, del),
        Service.one_draws(~B.Live, ~B.step, ~B.coal, Rate.per_tick(Rate.Rate{b, c}), x, n, dc),
        Service.one_draws(~B.Live, ~B.step, ~B.sand, Rate.per_tick(Rate.Rate{e, r}), x, n, ds))

def thrift_first(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works1(q, d, n)) -> Supply.Fits(q):
  (legal, runs) = w
  fits_serves(q, d, n, legal_clean(d, M.split(q, Nat.sub(n, 1n)), legal), ran_nominal(q, d, n, runs(B.no_luck())))

# Model/Final.bend's Thrift: the wanted rate is at most the coal budget, and
# twice it at most the sand budget.
law thrift:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for works: L.works(q, d, n)
  Supply.Fits(q)

def thrift(q, d, n, works):
  thrift_first(q, d, n, L.works_works1(q, d, n, works))

# No design in any number of copies serves q.
def Refuted(+q: Rate.Request) -> Type:
  @d:B.Design -> @n:Nat -> L.works(q, d, n) -> Empty

law starved:
  for +q: Rate.Request
  for short: Supply.Short(q)
  Refuted(q)

def starved(q, short):
  +d => +n => works => Supply.clash(q, short, thrift(q, d, n, works))

def pick(b1: Bool, b2: Bool, +w: Rate.Rate, +c: Rate.Rate, +s: Rate.Rate, e1: {Rate.is_le(w, c) == b1 : Bool},
  e2: {Rate.is_le(Rate.scale(2n, w), s) == b2 : Bool}) -> Supply.Fits(Rate.Request{w, c, s}) | Refuted(Rate.Request{w, c, s}):
  match b1 b2:
    case True{} True{}:
      Inl{(e1, e2)}
    case False{} _:
      Inr{starved(Rate.Request{w, c, s}, Inl{e1})}
    case True{} False{}:
      Inr{starved(Rate.Request{w, c, s}, Inr{e2})}

# Computed: the budgets are big enough, or no design serves q.
def possible(+q: Rate.Request) -> Supply.Fits(q) | Refuted(q):
  match q:
    case Rate.Request{+w, +c, +s}:
      pick(Rate.is_le(w, c), Rate.is_le(Rate.scale(2n, w), s), w, c, s, {==}, {==})

# ---- A smelter without power ----

# It neither crafts nor uses anything.
law unlit:
  for coal: Nat
  for sand: Nat
  for made: Nat
  for +p: U32
  for turn: Nat
  for gain: U32
  for full: U32
  for ps: +List<B.Part>
  for t: B.Tick
  for i: Nat
  for near: +List<B.Way>
  for w: B.Work
  {B.cook(False{}, coal, sand, made, p, turn, gain, full, ps, t, i, near, w) == B.Moved{B.Smelt{coal, sand, made, p, turn}, w} : B.Moved}

def unlit(coal, sand, made, p, turn, gain, full, ps, t, i, near, w):
  {==}

# Other supply rates leave the items as they are, so throughput holds for
# what the outside may offer too (Law.supplied).
def refit_clean(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, e: CleanInlets(ins)) -> CleanInlets(L.refit(ins, rs)):
  match ins rs:
    case Nil{} _:
      Unit{}
    case Con{i, rest} Nil{}:
      e
    case Con{P.Inlet{x, y, from, item, old}, rest} Con{r, more}:
      (a, b) = e
      (a, refit_clean(rest, more, b))

def supplied_clean(d: B.Design, rs: +List<Rate.Rate>, e: CleanInlets(inlets_in(d))) -> CleanInlets(inlets_in(L.supplied(d, rs))):
  match d:
    case B.Design{layout, ins, outs, grid}:
      refit_clean(ins, rs, e)
