import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Machine.bend as M
import ./Timing.bend as T

# A belt on its visit, once more: Drift.bend follows the deadlines of its items; here are
# the gaps between them, which an update never closes, and how far the newest one is at
# most. Written by explore/gate/gen/groll1.py to groll3.py.

# ---- Bits ----

def and_bit(a: Bool, b: Bool) -> T.Le(M.ones(Bool.and(a, b)), M.ones(a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}


# ---- Rounding from above ----

# Masking makes nothing larger.
def and_word(n: Nat, +x: Word(n), +y: Word(n)) -> T.Le(T.num(n, Word.and(n, x, y)), T.num(n, x)):
  match n:
    case 0n:
      match x y:
        case WNil{} WNil{}:
          {==}
    case 1n++p:
      match x y:
        case WCon{+a, +s} WCon{+b, +t}:
          A.add_le_add(M.ones(Bool.and(a, b)), M.ones(a), Nat.mul(2n, T.num(p, Word.and(p, s, t))), Nat.mul(2n, T.num(p, s)), and_bit(a, b),
            A.mul_le_mul_l(2n, T.num(p, Word.and(p, s, t)), T.num(p, s), and_word(p, s, t)))

def and_most(x: U32, y: U32) -> T.Le(T.val((x .&. y : U32)), T.val(x)):
  match x y:
    case U32{+w} U32{+v}:
      and_word(32n, w, v)

# What near_gain asks of half: 32 at most, and it adds like a number.
def Fit(+half: U32) -> Data:
  M.Both(M.No(T.tall32(half)), M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))))

def v32() -> T.Le(T.val(32), 32n):
  {==}

def Gains(+s: U32, r: U32) -> Data:
  T.Le(T.val(r), Nat.add(T.val(s), 32n))

def near_gain(+s: U32, +half: U32, +ts: M.No(T.tall32(s)), +ok: Fit(half)) ->
    Gains(s, M.nearest(s, half)):
  +th = {D.fst(M.No(T.tall32(half)), M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))), ok) : M.No(T.tall32(half))}
  +o1 = {D.snd(M.No(T.tall32(half)), M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))), ok) : M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32)))}
  +tp = {D.fst(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32)), o1) : M.No(T.tall32((half - 1 : U32)))}
  +o2 = {D.snd(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32)), o1) : M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))}
  +lh = {D.fst(T.Below((half - 1 : U32), half), T.Below(half, 32), o2) : T.Below((half - 1 : U32), half)}
  +h32 = {A.le_trans(T.val(half), T.val(32), 32n, T.le_val(half, 32, D.snd(T.Below((half - 1 : U32), half), T.Below(half, 32), o2)), v32()) : T.Le(T.val(half), 32n)}
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  +t = {M.tie(half, even) : U32}
  +a = {and_most((s + t : U32), U32.not(((half + half : U32) - 1 : U32))) : T.Le(T.val(M.nearest(s, half)), T.val((s + t : U32)))}
  +b = {T.add_most(s, t, ts, T.tie_short(even, half, tp, th)) : T.Le(T.val((s + t : U32)), Nat.add(T.val(s), T.val(t)))}
  +c = {T.le_val(t, half, T.tie_small(even, half, lh)) : T.Le(T.val(t), T.val(half))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{32n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.K{32n}}], [T.val(M.nearest(s, half)), T.val(s), T.val((s + t : U32)), T.val(t), T.val(half)], (a, (b, (c, (h32, Unit{})))), {==})

def gain_past(+s: U32, +top: T.Under(s, 1073741824), +no: M.No(U32.is_lt(s, 1073741824)), -r: U32) -> Gains(s, r):
  Empty.absurd(Gains(s, r), A.false_true(Equal.trans(Bool, False{}, U32.is_lt(s, 1073741824), True{}, Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, no), top)))

def gain_32(b: Bool, +s: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go(2n, s, 32, b)):
  match b:
    case True{}:
      near_gain(s, 32, ts, ({==}, ({==}, ({==}, {==}))))
    case False{}:
      gain_past(s, top, e, M.rounded.go(1n, s, 64, U32.is_lt(s, 2147483648)))

def gain_16(b: Bool, +s: U32, +e: {U32.is_lt(s, 536870912) == b : Bool}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go(3n, s, 16, b)):
  match b:
    case True{}:
      near_gain(s, 16, ts, ({==}, ({==}, ({==}, {==}))))
    case False{}:
      gain_32(U32.is_lt(s, 1073741824), s, {==}, ts, top)

def gain_8(b: Bool, +s: U32, +e: {U32.is_lt(s, 268435456) == b : Bool}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go(4n, s, 8, b)):
  match b:
    case True{}:
      near_gain(s, 8, ts, ({==}, ({==}, ({==}, {==}))))
    case False{}:
      gain_16(U32.is_lt(s, 536870912), s, {==}, ts, top)

def gain_4(b: Bool, +s: U32, +e: {U32.is_lt(s, 134217728) == b : Bool}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go(5n, s, 4, b)):
  match b:
    case True{}:
      near_gain(s, 4, ts, ({==}, ({==}, ({==}, {==}))))
    case False{}:
      gain_8(U32.is_lt(s, 268435456), s, {==}, ts, top)

def gain_2(b: Bool, +s: U32, +e: {U32.is_lt(s, 67108864) == b : Bool}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go(6n, s, 2, b)):
  match b:
    case True{}:
      near_gain(s, 2, ts, ({==}, ({==}, ({==}, {==}))))
    case False{}:
      gain_4(U32.is_lt(s, 134217728), s, {==}, ts, top)

def gain_1(b: Bool, +s: U32, +e: {U32.is_lt(s, 33554432) == b : Bool}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go(7n, s, 1, b)):
  match b:
    case True{}:
      near_gain(s, 1, ts, ({==}, ({==}, ({==}, {==}))))
    case False{}:
      gain_2(U32.is_lt(s, 67108864), s, {==}, ts, top)

def gain_0(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.if(s, b)):
  match b:
    case True{}:
      A.le_add_r(T.val(s), 32n)
    case False{}:
      gain_1(U32.is_lt(s, 33554432), s, {==}, ts, top)

def k30() -> M.No(T.tall32(1073741824)):
  {==}

# Rounding adds at most 32.
def round_gains(+s: U32, +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded(s)):
  gain_0(U32.is_lt(s, 16777216), s, T.small(s, 1073741824, T.lt_le(s, 1073741824, top), k30()), top)

def val_zero() -> T.Le(T.val(0), 0n):
  {==}

def zero_pick(b: Bool, +q: U32, +e: {U32.is_lt(q, 0) == b : Bool}) -> {M.pick(b, M.rounded((0 - q : U32)), 0) == 0 : U32}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({M.rounded((0 - q : U32)) == 0 : U32}, A.false_true(A.le_trans(1n, 1n+T.val(q), 0n, A.zero_le(T.val(q)), A.le_trans(1n+T.val(q), T.val(0), 0n, T.lt_val(q, 0, e), val_zero()))))

def zero_above(+a: U32, +q: U32, +i: {a == 0 : U32}) -> {M.above(a, q) == 0 : U32}:
  %Equal.sym(U32, a, 0, i) : {M.above(_, q) == 0 : U32}
  zero_pick(U32.is_lt(q, 0), q, {==})

# ---- Two items and the gap between them ----

# o, g: one belt and one gap. gg: just short of a gap. An item that isn't past gg
# keeps the entrance shut. pp: just short of two gaps. An item behind one at pp or
# less is held back at gg. qq: no second item is past it.
def Marks(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32) -> Data:
  M.Both({M.one() == o : U32}, M.Both({M.gap() == g : U32}, M.Both(M.Yes(T.capped(gg, gg)), M.Both(M.Yes(T.capped(qq, qq)), M.Both(T.Under(gg, 1073741824), M.Both(T.Under(qq, 1073741824), M.Both(T.Le(Nat.add(T.val(pp), 96n), Nat.add(T.val(gg), T.val(g))), M.Both(T.Le(Nat.add(T.val(o), 96n), Nat.add(T.val(qq), T.val(g))), M.Both(T.Le(Nat.add(T.val(qq), 96n), Nat.add(T.val(gg), T.val(g))), M.Both(T.Le(1n+T.val(gg), T.val(g)), M.Both(T.Below(gg, qq), T.Below(0, gg))))))))))))

def marks_one(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> {M.one() == o : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x0

def marks_gap(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> {M.gap() == g : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x1

def marks_gcap(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> M.Yes(T.capped(gg, gg)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x2

def marks_qcap(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> M.Yes(T.capped(qq, qq)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x3

def marks_gtop(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Under(gg, 1073741824):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x4

def marks_qtop(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Under(qq, 1073741824):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x5

def marks_near(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Le(Nat.add(T.val(pp), 96n), Nat.add(T.val(gg), T.val(g))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x6

def marks_far(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Le(Nat.add(T.val(o), 96n), Nat.add(T.val(qq), T.val(g))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x7

def marks_mid(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Le(Nat.add(T.val(qq), 96n), Nat.add(T.val(gg), T.val(g))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x8

def marks_under(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Le(1n+T.val(gg), T.val(g)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x9

def marks_order(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Below(gg, qq):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x10

def marks_zero(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, all: Marks(o, g, gg, qq, pp)) -> T.Below(0, gg):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x11

# The second item q behind the one at p.
def Spaced(+gg: U32, +qq: U32, +pp: U32, +p: U32, +q: U32) -> Data:
  M.Both(T.Below(q, qq), Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>)

# When an item can come in, the one before the last is near the end. A third item never leaves room.
def Apart(+gg: U32, +qq: U32, +pp: U32, load: M.Load) -> Data:
  match load:
    case M.Empty{}:
      Unit
    case M.One{a, p}:
      Unit
    case M.Two{+a, +p, +b, +q}:
      Spaced(gg, qq, pp, p, q)
    case M.Three{+a, +p, +b, +q, +k, +r}:
      M.Both(Spaced(gg, qq, pp, p, q), T.Below(r, gg))

def under(+x: U32, +y: U32, +z: Nat, +a: T.Below(x, y), +b: T.Le(T.val(y), z)) -> T.Le(T.val(x), z):
  A.le_trans(T.val(x), T.val(y), z, T.le_val(x, y, a), b)

# above(a, b) is at most what b leaves of a, and 32.
def above_top(c: Bool, +a: U32, +b: U32, +ta: T.Below(a, M.one()), +e: {U32.is_lt(b, a) == c : Bool}) -> Either<&2, &2, T.Le(Nat.add(T.val(M.pick(c, M.rounded((a - b : U32)), 0)), T.val(b)), Nat.add(T.val(a), 32n)), M.Both({M.pick(c, M.rounded((a - b : U32)), 0) == 0 : U32}, T.Le(T.val(a), T.val(b)))>:
  match c:
    case True{}:
      +hb = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(b), T.val(a)], (T.lt_val(b, a, e), Unit{}), {==}) : T.Le(T.val(b), T.val(a))}
      +sv = {T.sub_val(a, b, hb) : T.Le(Nat.add(T.val((a - b : U32)), T.val(b)), T.val(a))}
      +in = {T.below_trans((a - b : U32), a, M.one(), T.val_le((a - b : U32), a, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val((a - b : U32)), T.val(a), T.val(b)], (sv, Unit{}), {==})), ta) : T.Below((a - b : U32), M.one())}
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{32n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{32n}}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}], [T.val(M.rounded((a - b : U32))), T.val(b), T.val(a), T.val((a - b : U32))], (round_gains((a - b : U32), T.lt_of((a - b : U32), M.one(), 1073741824, in, D.k8())), (sv, Unit{})), {==})}
    case False{}:
      Inr{({==}, T.nlt_val(b, a, e))}

# What a follower moves: at most up to the gap behind the one ahead, and at most s.
def Move(+q: U32, +ahead: U32, +g: U32, +x: U32) -> Data:
  Either<&2, &2, T.Le(Nat.add(Nat.add(T.val(q), T.val(x)), T.val(g)), Nat.add(T.val(ahead), 64n)), T.Le(T.val(x), 0n)>

def zero_as(+x: U32, +i: {x == 0 : U32}) -> T.Le(T.val(x), 0n):
  %Equal.sym(U32, x, 0, i) : T.Le(T.val(_), 0n)
  val_zero()

def zero_least(+x: U32, +s: U32, +i: {x == 0 : U32}) -> T.Le(T.val(M.lower(x, s)), 0n):
  A.le_trans(T.val(M.lower(x, s)), T.val(x), 0n, T.le_val(M.lower(x, s), x, T.lower_le(x, s, U32.is_lt(s, x), {==})), zero_as(x, i))

def move_two(+q: U32, +ahead: U32, +g: U32, +s: U32,
  +lo: Either<&2, &2, T.Le(Nat.add(T.val(M.above(ahead, g)), T.val(g)), Nat.add(T.val(ahead), 32n)), {M.above(ahead, g) == 0 : U32}>,
  y: Either<&2, &2, T.Le(Nat.add(T.val(M.above(M.above(ahead, g), q)), T.val(q)), Nat.add(T.val(M.above(ahead, g)), 32n)), M.Both({M.above(M.above(ahead, g), q) == 0 : U32}, T.Le(T.val(M.above(ahead, g)), T.val(q)))>) ->
    Move(q, ahead, g, M.lower(M.above(M.above(ahead, g), q), s)):
  match lo y:
    case +w Inr{z}:
      (i, k) = z
      Inr{zero_least(M.above(M.above(ahead, g), q), s, i)}
    case Inl{+k} Inl{+h}:
      Inl{T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.K{64n}}}, [T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.Plus{T.V{5n}, T.K{32n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.Plus{T.V{3n}, T.K{32n}}}, T.Claim{T.V{1n}, T.V{4n}}], [T.val(q), T.val(M.lower(M.above(M.above(ahead, g), q), s)), T.val(g), T.val(ahead), T.val(M.above(M.above(ahead, g), q)), T.val(M.above(ahead, g))], (h, (k, (T.le_val(M.lower(M.above(M.above(ahead, g), q), s), M.above(M.above(ahead, g), q), T.lower_le(M.above(M.above(ahead, g), q), s, U32.is_lt(s, M.above(M.above(ahead, g), q)), {==})), Unit{}))), {==})}
    case Inr{+k} Inl{+h}:
      Inr{zero_least(M.above(M.above(ahead, g), q), s, zero_above(M.above(ahead, g), q, k))}

def first_top(+a: U32, +b: U32, x: Either<&2, &2, T.Le(Nat.add(T.val(M.above(a, b)), T.val(b)), Nat.add(T.val(a), 32n)), M.Both({M.above(a, b) == 0 : U32}, T.Le(T.val(a), T.val(b)))>) ->
    Either<&2, &2, T.Le(Nat.add(T.val(M.above(a, b)), T.val(b)), Nat.add(T.val(a), 32n)), {M.above(a, b) == 0 : U32}>:
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (z, w) = y
      Inr{z}

def move_is(+q: U32, +ahead: U32, +g: U32, +s: U32, +ta: T.Below(ahead, M.one())) -> Move(q, ahead, g, M.lower(M.above(M.above(ahead, g), q), s)):
  move_two(q, ahead, g, s, first_top(ahead, g, above_top(U32.is_lt(g, ahead), ahead, g, ta, {==})),
    above_top(U32.is_lt(q, M.above(ahead, g)), M.above(ahead, g), q, D.above_in(ahead, g, ta), {==}))

# within(lower(r, one)) is at most r.
def cut_top(+r: U32, +x: U32, +h: T.Below(r, x)) -> T.Below(M.within(M.lower(r, M.one())), x):
  T.below_trans(M.within(M.lower(r, M.one())), M.lower(r, M.one()), x, T.within_le(M.lower(r, M.one())), T.below_trans(M.lower(r, M.one()), r, x, T.lower_le(r, M.one(), U32.is_lt(M.one(), r), {==}), h))

def held_end(+q: U32, +m: U32, +x: U32, +cap: M.Yes(T.capped(x, x)), +top: T.Under(x, 1073741824), +h: T.Le(T.val((q + m : U32)), T.val(x))) -> T.Below(M.within(M.lower(M.rounded((q + m : U32)), M.one())), x):
  +le = {T.val_le((q + m : U32), x, h) : T.Below((q + m : U32), x)}
  cut_top(M.rounded((q + m : U32)), x, T.rounded_under((q + m : U32), x, x, le, T.lt_of((q + m : U32), x, 1073741824, le, top), cap))

def held_go(+g: U32, +q: U32, +ahead: U32, +x: U32, +m: U32, +cap: M.Yes(T.capped(x, x)), +top: T.Under(x, 1073741824), +tq: T.Below(q, M.one()), +hq: T.Below(q, x), +room: T.Le(Nat.add(T.val(ahead), 64n), Nat.add(T.val(x), T.val(g))),
  +tm: T.Below(m, M.one()), mv: Move(q, ahead, g, m)) -> T.Below(M.within(M.lower(M.rounded((q + m : U32)), M.one())), x):
  match mv:
    case Inl{+h}:
      held_end(q, m, x, cap, top, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{5n}, T.K{64n}}}, T.Claim{T.Plus{T.V{5n}, T.K{64n}}, T.Plus{T.V{1n}, T.V{4n}}}], [T.val((q + m : U32)), T.val(x), T.val(q), T.val(m), T.val(g), T.val(ahead)], (T.add_most(q, m, T.small(q, M.one(), tq, D.k1()), T.small(m, M.one(), tm, D.k1())), (h, (room, Unit{}))), {==}))
    case Inr{+h}:
      held_end(q, m, x, cap, top, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{0n}}, T.Claim{T.V{2n}, T.V{1n}}], [T.val((q + m : U32)), T.val(x), T.val(q), T.val(m)], (T.add_most(q, m, T.small(q, M.one(), tq, D.k1()), T.small(m, M.one(), tm, D.k1())), (h, (T.le_val(q, x, hq), Unit{}))), {==}))

# So it stays at x or less, if it was, and the one ahead leaves it no more.
def held(+o: U32, +g: U32, +q: U32, +ahead: U32, +s: U32, +x: U32, +i: {M.one() == o : U32}, +j: {M.gap() == g : U32}, +cap: M.Yes(T.capped(x, x)), +top: T.Under(x, 1073741824), +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()),
  +hq: T.Below(q, x), +room: T.Le(Nat.add(T.val(ahead), 64n), Nat.add(T.val(x), T.val(g)))) -> T.Below(M.follow(q, ahead, s, M.one()), x):
  held_go(g, q, ahead, x, M.lower(M.above(M.above(ahead, M.gap()), q), s), cap, top, tq, hq, room, T.below_trans(M.lower(M.above(M.above(ahead, M.gap()), q), s), M.above(M.above(ahead, M.gap()), q), M.one(), T.lower_le(M.above(M.above(ahead, M.gap()), q), s, U32.is_lt(s, M.above(M.above(ahead, M.gap()), q)), {==}), D.above_in(M.above(ahead, M.gap()), q, D.above_in(ahead, M.gap(), ta))),
    (%j : Move(q, ahead, _, M.lower(M.above(M.above(ahead, M.gap()), q), s))
      move_is(q, ahead, M.gap(), s, ta)))

# ---- A visit keeps the gaps ----

def Kept(+gg: U32, +qq: U32, +pp: U32, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      Apart(gg, qq, pp, load)
    case o:
      Empty

def pick_least(b: Bool, +x: U32, +y: U32, +n: Nat, a: T.Le(n, T.val(x)), c: T.Le(n, T.val(y))) -> T.Le(n, T.val(M.pick(b, x, y))):
  match b:
    case True{}:
      a
    case False{}:
      c

# Literals stay folded: M.one() is named o.
def in_one(+o: U32, +p: U32, +i: {M.one() == o : U32}, +tp: T.Below(p, M.one())) -> T.Le(T.val(p), T.val(o)):
  T.le_val(p, o, (%i : T.Below(p, _)
    tp))

def to_one(+o: U32, +i: {M.one() == o : U32}, +n: Nat, +h: T.Le(n, T.val(o))) -> T.Le(n, T.val(M.one())):
  %Equal.sym(U32, M.one(), o, i) : T.Le(n, T.val(_))
  h

# The first item never falls back.
def lead_up(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +p: U32, +n: Nat, +tp: T.Below(p, M.one()), +h: T.Le(n, T.val(p))) -> T.Le(n, T.val(M.lead(p, s, M.one()))):
  +ys = {D.speed_short(o, g, s, v, c, ok) : T.Under(s, 536870912)}
  +a = {D.round_lo(p, s, s, tp, D.below_refl(s), ys, D.speed_cap(o, g, s, v, c, ok)) : T.Le(T.val((p + s : U32)), Nat.add(T.val(M.rounded((p + s : U32))), 32n))}
  +b = {T.add_least(p, s, T.small(p, M.one(), tp, D.k1()), T.small(s, 536870912, T.lt_le(s, 536870912, ys), D.k2())) : T.Le(Nat.add(T.val(p), T.val(s)), T.val((p + s : U32)))}
  +r = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{32n}}}, T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{3n}}, T.Claim{T.Plus{T.V{5n}, T.K{32n}}, T.V{4n}}], [n, T.val(M.rounded((p + s : U32))), T.val(p), T.val((p + s : U32)), T.val(s), v], (h, (a, (b, (D.speed_step(o, g, s, v, c, ok), Unit{})))), {==}) : T.Le(n, T.val(M.rounded((p + s : U32))))}
  +e = {to_one(o, D.speed_one(o, g, s, v, c, ok), n, A.le_trans(n, T.val(p), T.val(o), h, in_one(o, p, D.speed_one(o, g, s, v, c, ok), tp))) : T.Le(n, T.val(M.one()))}
  pick_least(U32.is_lt(M.one(), M.lower(M.rounded((p + s : U32)), M.one())), M.one(), M.lower(M.rounded((p + s : U32)), M.one()), n, e,
    pick_least(U32.is_lt(M.one(), M.rounded((p + s : U32))), M.one(), M.rounded((p + s : U32)), n, e, r))

def space_near(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Marks(o, g, gg, qq, pp), +p: U32, +q: U32, +s: U32, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), +hq: T.Below(q, gg), b: Bool, +e: {U32.is_le(pp, p) == b : Bool}) ->
    Either<&2, &2, T.Below(M.follow(q, p, s, M.one()), gg), T.Le(T.val(pp), T.val(p))>:
  match b:
    case True{}:
      Inr{T.le_val(pp, p, e)}
    case False{}:
      Inl{held(o, g, q, p, s, gg, marks_one(o, g, gg, qq, pp, mk), marks_gap(o, g, gg, qq, pp, mk), marks_gcap(o, g, gg, qq, pp, mk), marks_gtop(o, g, gg, qq, pp, mk), tq, tp, hq, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{64n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.K{96n}}, T.Plus{T.V{1n}, T.V{2n}}}], [T.val(p), T.val(gg), T.val(g), T.val(pp)], (T.nle_val(pp, p, e), (marks_near(o, g, gg, qq, pp, mk), Unit{})), {==}))}

def space_on(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Marks(o, g, gg, qq, pp), +p: U32, +q: U32, +s: U32, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), x: Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>) ->
    Either<&2, &2, T.Below(M.follow(q, p, s, M.one()), gg), T.Le(T.val(pp), T.val(p))>:
  match x:
    case Inl{h}:
      space_near(o, g, gg, qq, pp, mk, p, q, s, tp, tq, h, U32.is_le(pp, p), {==})
    case Inr{h}:
      Inr{h}

def spaced_on(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Marks(o, g, gg, qq, pp), +p: U32, +q: U32, +s: U32, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), x: Spaced(gg, qq, pp, p, q)) -> Spaced(gg, qq, pp, p, M.follow(q, p, s, M.one())):
  (hq, y) = x
  (held(o, g, q, p, s, qq, marks_one(o, g, gg, qq, pp, mk), marks_gap(o, g, gg, qq, pp, mk), marks_qcap(o, g, gg, qq, pp, mk), marks_qtop(o, g, gg, qq, pp, mk), tq, tp, hq, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{64n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.K{96n}}, T.Plus{T.V{1n}, T.V{2n}}}], [T.val(p), T.val(qq), T.val(g), T.val(o)], (in_one(o, p, marks_one(o, g, gg, qq, pp, mk), tp), (marks_far(o, g, gg, qq, pp, mk), Unit{})), {==})),
    space_on(o, g, gg, qq, pp, mk, p, q, s, tp, tq, y))

def third_on(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Marks(o, g, gg, qq, pp), +q: U32, +r: U32, +s: U32, +tq: T.Below(q, M.one()), +tr: T.Below(r, M.one()), +hq: T.Below(q, qq), +hr: T.Below(r, gg)) -> T.Below(M.follow(r, q, s, M.one()), gg):
  held(o, g, r, q, s, gg, marks_one(o, g, gg, qq, pp, mk), marks_gap(o, g, gg, qq, pp, mk), marks_gcap(o, g, gg, qq, pp, mk), marks_gtop(o, g, gg, qq, pp, mk), tr, tq, hr, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{64n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.K{96n}}, T.Plus{T.V{1n}, T.V{2n}}}], [T.val(q), T.val(gg), T.val(g), T.val(qq)], (T.le_val(q, qq, hq), (marks_mid(o, g, gg, qq, pp, mk), Unit{})), {==}))

def lone(gone: Maybe<&2, B.Work>, -gg: U32, -qq: U32, -pp: U32, +a: M.Item, +p: U32, +w: B.Work) -> Kept(gg, qq, pp, B.one.go(gone, a, p, w)):
  match gone:
    case Some{v}:
      Unit{}
    case None{}:
      Unit{}

def kept_two(gone: Maybe<&2, B.Work>, +o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Marks(o, g, gg, qq, pp), +s: U32, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), +x: Spaced(gg, qq, pp, p, q)) ->
    Kept(gg, qq, pp, B.two.go(gone, a, p, b, q, s, M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      lone(B.leave(M.lead(q, s, M.one()), parts, t, ln, b, v), gg, qq, pp, b, M.lead(q, s, M.one()), v)
    case None{}:
      spaced_on(o, g, gg, qq, pp, mk, p, q, s, tp, tq, x)

def kept_three(gone: Maybe<&2, B.Work>, +o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Marks(o, g, gg, qq, pp), +s: U32, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), +tr: T.Below(r, M.one()),
  +x: Spaced(gg, qq, pp, p, q), +hr: T.Below(r, gg)) -> Kept(gg, qq, pp, B.three.go(gone, a, p, b, q, k, r, s, M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      kept_two(B.leave(M.lead(q, s, M.one()), parts, t, ln, b, v), o, g, gg, qq, pp, mk, s, b, M.lead(q, s, M.one()), k, r, parts, t, ln, v, D.cut_in(M.lower(M.rounded((q + s : U32)), M.one())), tr,
        (T.below_trans(r, gg, qq, hr, marks_order(o, g, gg, qq, pp, mk)), Inl{hr}))
    case None{}:
      +y = {spaced_on(o, g, gg, qq, pp, mk, p, q, s, tp, tq, x) : Spaced(gg, qq, pp, p, M.follow(q, p, s, M.one()))}
      (y, third_on(o, g, gg, qq, pp, mk, M.follow(q, p, s, M.one()), r, s, D.cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one())), tr,
        D.fst(T.Below(M.follow(q, p, s, M.one()), qq), Either<&2, &2, T.Below(M.follow(q, p, s, M.one()), gg), T.Le(T.val(pp), T.val(p))>, y), hr))

def lead_space(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +p: U32, +q: U32, +tp: T.Below(p, M.one()), x: Spaced(gg, qq, pp, p, q)) -> Spaced(gg, qq, pp, M.lead(p, s, M.one()), q):
  (hq, y) = x
  match y:
    case Inl{h}:
      (hq, Inl{h})
    case Inr{h}:
      (hq, Inr{lead_up(o, g, s, v, c, ok, p, T.val(pp), tp, h)})

# All positions on the belt.
def Inside(load: M.Load) -> Data:
  match load:
    case M.Empty{}:
      Unit
    case M.One{+a, +p}:
      T.Below(p, M.one())
    case M.Two{+a, +p, +b, +q}:
      M.Both(T.Below(p, M.one()), T.Below(q, M.one()))
    case M.Three{+a, +p, +b, +q, +k, +r}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), T.Below(r, M.one())))

def roll_keeps(load: M.Load, +o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Marks(o, g, gg, qq, pp), +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +nap: Nat, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +ins: Inside(load), +x: Apart(gg, qq, pp, load)) -> Kept(gg, qq, pp, B.roll(load, nap, s, M.one(), parts, t, ln, w)):
  match load:
    case M.Empty{}:
      Unit{}
    case M.One{+a, +p}:
      lone(B.leave(M.lead(p, s, M.one()), parts, t, ln, a, w), gg, qq, pp, a, M.lead(p, s, M.one()), w)
    case M.Two{+a, +p, +b, +q}:
      kept_two(B.leave(M.lead(p, s, M.one()), parts, t, ln, a, w), o, g, gg, qq, pp, mk, s, a, M.lead(p, s, M.one()), b, q, parts, t, ln, w, D.cut_in(M.lower(M.rounded((p + s : U32)), M.one())),
        D.snd(T.Below(p, M.one()), T.Below(q, M.one()), ins), lead_space(o, g, gg, qq, pp, s, v, c, ok, p, q, D.fst(T.Below(p, M.one()), T.Below(q, M.one()), ins), x))
    case M.Three{+a, +p, +b, +q, +k, +r}:
      +i2 = {D.snd(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), T.Below(r, M.one())), ins) : M.Both(T.Below(q, M.one()), T.Below(r, M.one()))}
      kept_three(B.leave(M.lead(p, s, M.one()), parts, t, ln, a, w), o, g, gg, qq, pp, mk, s, a, M.lead(p, s, M.one()), b, q, k, r, parts, t, ln, w, D.cut_in(M.lower(M.rounded((p + s : U32)), M.one())),
        D.fst(T.Below(q, M.one()), T.Below(r, M.one()), i2), D.snd(T.Below(q, M.one()), T.Below(r, M.one()), i2),
        lead_space(o, g, gg, qq, pp, s, v, c, ok, p, q, D.fst(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), T.Below(r, M.one())), ins), D.fst(Spaced(gg, qq, pp, p, q), T.Below(r, gg), x)), D.snd(Spaced(gg, qq, pp, p, q), T.Below(r, gg), x))

# ---- How far the last item can be ----

# Some item is at y or less.
def Young(+y: U32, load: M.Load) -> Data:
  match load:
    case M.Empty{}:
      Empty
    case M.One{+a, +p}:
      T.Below(p, y)
    case M.Two{+a, +p, +b, +q}:
      Either<&2, &2, T.Below(p, y), T.Below(q, y)>
    case M.Three{+a, +p, +b, +q, +k, +r}:
      Either<&2, &2, T.Below(p, y), Either<&2, &2, T.Below(q, y), T.Below(r, y)>>

# A step from y ends at z at most, short of the end.
def Step(+y: U32, +s: U32, +z: U32) -> Data:
  M.Both(M.Yes(T.capped((y + s : U32), z)), M.Both(T.Under((y + s : U32), 1073741824), M.Both(M.No(T.tall32(y)), M.Both(M.No(T.tall32(s)), M.No(U32.is_le(M.one(), z))))))

def step_cap(+y: U32, +s: U32, +z: U32, all: Step(y, s, z)) -> M.Yes(T.capped((y + s : U32), z)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x0

def step_top(+y: U32, +s: U32, +z: U32, all: Step(y, s, z)) -> T.Under((y + s : U32), 1073741824):
  (x0, (x1, (x2, (x3, x4)))) = all
  x1

def step_ty(+y: U32, +s: U32, +z: U32, all: Step(y, s, z)) -> M.No(T.tall32(y)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x2

def step_ts(+y: U32, +s: U32, +z: U32, all: Step(y, s, z)) -> M.No(T.tall32(s)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x3

def step_no(+y: U32, +s: U32, +z: U32, all: Step(y, s, z)) -> M.No(U32.is_le(M.one(), z)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x4


def stepped(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +p: U32, +m: U32, +hp: T.Below(p, y), +hm: T.Below(m, s)) -> T.Below(M.within(M.lower(M.rounded((p + m : U32)), M.one())), z):
  +le = {D.add_le(p, m, y, s, step_ty(y, s, z, st), step_ts(y, s, z, st), hp, hm) : T.Below((p + m : U32), (y + s : U32))}
  cut_top(M.rounded((p + m : U32)), z, T.rounded_under((p + m : U32), (y + s : U32), z, le, T.lt_of((p + m : U32), (y + s : U32), 1073741824, le, step_top(y, s, z, st)), step_cap(y, s, z, st)))

def lead_young(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +p: U32, +hp: T.Below(p, y)) -> T.Below(M.lead(p, s, M.one()), z):
  stepped(y, s, z, st, p, s, hp, D.below_refl(s))

def follow_young(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +q: U32, +ahead: U32, +hq: T.Below(q, y)) -> T.Below(M.follow(q, ahead, s, M.one()), z):
  +a = {M.above(M.above(ahead, M.gap()), q) : U32}
  stepped(y, s, z, st, q, M.lower(a, s), hq, D.lower_right(a, s, U32.is_lt(s, a), {==}))

def short_end(+p: U32, +z: U32, +hp: T.Below(p, z), +no: M.No(U32.is_le(M.one(), z)), b: Bool, +e: {U32.is_le(M.one(), p) == b : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(Equal.trans(Bool, False{}, U32.is_le(M.one(), z), True{}, Equal.sym(Bool, U32.is_le(M.one(), z), False{}, no), T.below_trans(M.one(), p, z, e, hp))))

# Short of the end, nothing leaves.
def stays(+p: U32, +z: U32, +hp: T.Below(p, z), +no: M.No(U32.is_le(M.one(), z)), +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +a: M.Item, +w: B.Work) -> {B.leave(p, parts, t, ln, a, w) == None{} : Maybe<&2, B.Work>}:
  %Equal.sym(Bool, U32.is_le(M.one(), p), False{}, short_end(p, z, hp, no, U32.is_le(M.one(), p), {==})) : {B.exits(_, parts, t, ln, a, w) == None{} : Maybe<&2, B.Work>}
  {==}

def Fresh(+z: U32, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      Young(z, load)
    case o:
      Empty

def fresh_one(+z: U32, +no: M.No(U32.is_le(M.one(), z)), +a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hp: T.Below(p, z)) -> Fresh(z, B.move1(a, p, parts, t, ln, w)):
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, parts, t, ln, a, w), None{}, stays(p, z, hp, no, parts, t, ln, a, w)) : Fresh(z, B.one.go(_, a, p, w))
  hp

def fresh_two_b(gone: Maybe<&2, B.Work>, +y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +hq: T.Below(q, y)) -> Fresh(z, B.two.go(gone, a, p, b, q, s, M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      fresh_one(z, step_no(y, s, z, st), b, M.lead(q, s, M.one()), parts, t, ln, v, lead_young(y, s, z, st, q, hq))
    case None{}:
      Inr{follow_young(y, s, z, st, q, p, hq)}

def fresh_two(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, x: Either<&2, &2, T.Below(p, z), T.Below(q, y)>) -> Fresh(z, B.move2(a, p, b, q, s, M.one(), parts, t, ln, w)):
  match x:
    case Inl{+hp}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(p, parts, t, ln, a, w), None{}, stays(p, z, hp, step_no(y, s, z, st), parts, t, ln, a, w)) : Fresh(z, B.two.go(_, a, p, b, q, s, M.one(), parts, t, ln, w))
      Inl{hp}
    case Inr{+hq}:
      fresh_two_b(B.leave(p, parts, t, ln, a, w), y, s, z, st, a, p, b, q, parts, t, ln, w, hq)

def fresh_three_b(gone: Maybe<&2, B.Work>, +y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, x: Either<&2, &2, T.Below(q, y), T.Below(r, y)>) ->
    Fresh(z, B.three.go(gone, a, p, b, q, k, r, s, M.one(), parts, t, ln, w)):
  match gone x:
    case Some{+v} Inl{+h}:
      fresh_two(y, s, z, st, b, M.lead(q, s, M.one()), k, r, parts, t, ln, v, Inl{lead_young(y, s, z, st, q, h)})
    case Some{+v} Inr{+h}:
      fresh_two(y, s, z, st, b, M.lead(q, s, M.one()), k, r, parts, t, ln, v, Inr{h})
    case None{} Inl{+h}:
      Inr{Inl{follow_young(y, s, z, st, q, p, h)}}
    case None{} Inr{+h}:
      Inr{Inr{follow_young(y, s, z, st, r, M.follow(q, p, s, M.one()), h)}}

def fresh_three(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, x: Either<&2, &2, T.Below(p, z), Either<&2, &2, T.Below(q, y), T.Below(r, y)>>) ->
    Fresh(z, B.move3(a, p, b, q, k, r, s, M.one(), parts, t, ln, w)):
  match x:
    case Inl{+hp}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(p, parts, t, ln, a, w), None{}, stays(p, z, hp, step_no(y, s, z, st), parts, t, ln, a, w)) : Fresh(z, B.three.go(_, a, p, b, q, k, r, s, M.one(), parts, t, ln, w))
      Inl{hp}
    case Inr{h}:
      fresh_three_b(B.leave(p, parts, t, ln, a, w), y, s, z, st, a, p, b, q, k, r, parts, t, ln, w, h)

def first_lead(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +p: U32, -R: Data, x: Either<&2, &2, T.Below(p, y), R>) -> Either<&2, &2, T.Below(M.lead(p, s, M.one()), z), R>:
  match x:
    case Inl{h}:
      Inl{lead_young(y, s, z, st, p, h)}
    case Inr{h}:
      Inr{h}

# After a visit some item is at z or less, and the belt isn't empty.
def roll_fresh(load: M.Load, +y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +nap: Nat, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +x: Young(y, load)) -> Fresh(z, B.roll(load, nap, s, M.one(), parts, t, ln, w)):
  match load:
    case M.Empty{}:
      Empty.absurd(Fresh(z, B.roll(M.Empty{}, nap, s, M.one(), parts, t, ln, w)), x)
    case M.One{+a, +p}:
      fresh_one(z, step_no(y, s, z, st), a, M.lead(p, s, M.one()), parts, t, ln, w, lead_young(y, s, z, st, p, x))
    case M.Two{+a, +p, +b, +q}:
      fresh_two(y, s, z, st, a, M.lead(p, s, M.one()), b, q, parts, t, ln, w, first_lead(y, s, z, st, p, T.Below(q, y), x))
    case M.Three{+a, +p, +b, +q, +k, +r}:
      fresh_three(y, s, z, st, a, M.lead(p, s, M.one()), b, q, k, r, parts, t, ln, w, first_lead(y, s, z, st, p, Either<&2, &2, T.Below(q, y), T.Below(r, y)>, x))

# The entrance is no further than that item.
def young_low(load: M.Load, +y: U32, x: Young(y, load)) -> T.Below(D.lowest(load), y):
  match load x:
    case M.Empty{} z:
      Empty.absurd(T.Below(M.one(), y), z)
    case M.One{+a, +p} z:
      z
    case M.Two{+a, +p, +b, +q} Inl{z}:
      T.below_trans(M.lower(p, q), p, y, T.lower_le(p, q, U32.is_lt(q, p), {==}), z)
    case M.Two{+a, +p, +b, +q} Inr{z}:
      T.below_trans(M.lower(p, q), q, y, D.lower_right(p, q, U32.is_lt(q, p), {==}), z)
    case M.Three{+a, +p, +b, +q, +k, +r} Inl{z}:
      T.below_trans(M.lower(M.lower(p, q), r), M.lower(p, q), y, T.lower_le(M.lower(p, q), r, U32.is_lt(r, M.lower(p, q)), {==}), T.below_trans(M.lower(p, q), p, y, T.lower_le(p, q, U32.is_lt(q, p), {==}), z))
    case M.Three{+a, +p, +b, +q, +k, +r} Inr{Inl{z}}:
      T.below_trans(M.lower(M.lower(p, q), r), M.lower(p, q), y, T.lower_le(M.lower(p, q), r, U32.is_lt(r, M.lower(p, q)), {==}), T.below_trans(M.lower(p, q), q, y, D.lower_right(p, q, U32.is_lt(q, p), {==}), z))
    case M.Three{+a, +p, +b, +q, +k, +r} Inr{Inr{z}}:
      T.below_trans(M.lower(M.lower(p, q), r), r, y, D.lower_right(M.lower(p, q), r, U32.is_lt(r, M.lower(p, q)), {==}), z)

def low_two(b: Bool, +p: U32, +q: U32, +y: U32, x: T.Below(M.pick(b, q, p), y)) -> Either<&2, &2, T.Below(p, y), T.Below(q, y)>:
  match b:
    case True{}:
      Inr{x}
    case False{}:
      Inl{x}

def low_first(-A: Data, -B: Data, -C: Data, x: Either<&2, &2, A, B>) -> Either<&2, &2, A, Either<&2, &2, B, C>>:
  match x:
    case Inl{z}:
      Inl{z}
    case Inr{z}:
      Inr{Inl{z}}

def low_three(+p: U32, +q: U32, +r: U32, +y: U32, x: Either<&2, &2, T.Below(M.lower(p, q), y), T.Below(r, y)>) -> Either<&2, &2, T.Below(p, y), Either<&2, &2, T.Below(q, y), T.Below(r, y)>>:
  match x:
    case Inl{z}:
      low_first(T.Below(p, y), T.Below(q, y), T.Below(r, y), low_two(U32.is_lt(q, p), p, q, y, z))
    case Inr{z}:
      Inr{Inr{z}}

# And some item is there.
def low_young(load: M.Load, +y: U32, +no: M.No(U32.is_le(M.one(), y)), x: T.Below(D.lowest(load), y)) -> Young(y, load):
  match load:
    case M.Empty{}:
      A.false_true(Equal.trans(Bool, False{}, U32.is_le(M.one(), y), True{}, Equal.sym(Bool, U32.is_le(M.one(), y), False{}, no), x))
    case M.One{+a, +p}:
      x
    case M.Two{+a, +p, +b, +q}:
      low_two(U32.is_lt(q, p), p, q, y, x)
    case M.Three{+a, +p, +b, +q, +k, +r}:
      low_three(p, q, r, y, low_two(U32.is_lt(r, M.lower(p, q)), M.lower(p, q), r, y, x))
