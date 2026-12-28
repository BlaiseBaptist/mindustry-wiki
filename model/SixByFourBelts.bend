import Base
import ./Arith.bend as A
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# The numbers of the 6x4 print's belts. The checker would unfold a position as a
# natural number one by one, so every sum is done on the 32-bit words.

# n words of size v and one of size w come to at most h.
def steps(n: Nat, +v: U32, +w: U32) -> U32:
  match n:
    case 0n:
      w
    case 1n++k:
      (v + steps(k, v, w) : U32)

def plain(n: Nat, +v: U32, +w: U32) -> Bool:
  match n:
    case 0n:
      Bool.not(T.tall32(w))
    case 1n++k:
      Bool.not(T.tall32(steps(k, v, w))) && plain(k, v, w)

def not_yes(b: Bool, h: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), A.false_true(h))
    case False{}:
      {==}

def steps_on(+k: Nat, +v: U32, +w: U32, +x: U32, +lo: T.Le(Nat.add(T.val(v), T.val(x)), T.val((v + x : U32))), +hi: T.Le(T.val((v + x : U32)), Nat.add(T.val(v), T.val(x))),
  h: M.Both(T.Le(Nat.add(Nat.mul(k, T.val(v)), T.val(w)), T.val(x)), T.Le(T.val(x), Nat.add(Nat.mul(k, T.val(v)), T.val(w))))) ->
    M.Both(T.Le(Nat.add(Nat.mul(1n+k, T.val(v)), T.val(w)), T.val((v + x : U32))), T.Le(T.val((v + x : U32)), Nat.add(Nat.mul(1n+k, T.val(v)), T.val(w)))):
  (a, b) = h
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{4n}}, T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{3n}}],
      [T.val(v), Nat.mul(k, T.val(v)), T.val(w), T.val((v + x : U32)), T.val(x)], (a, (lo, Unit{})), {==}),
    T.lin(T.Claim{T.V{3n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.V{0n}, T.V{4n}}}],
      [T.val(v), Nat.mul(k, T.val(v)), T.val(w), T.val((v + x : U32)), T.val(x)], (b, (hi, Unit{})), {==}))

# n v + w = the word.
def steps_is(n: Nat, +v: U32, +w: U32, +tv: M.No(T.tall32(v)), +ok: M.Yes(plain(n, v, w))) ->
    M.Both(T.Le(Nat.add(Nat.mul(n, T.val(v)), T.val(w)), T.val(steps(n, v, w))), T.Le(T.val(steps(n, v, w)), Nat.add(Nat.mul(n, T.val(v)), T.val(w)))):
  match n:
    case 0n:
      (A.le_refl(T.val(w)), A.le_refl(T.val(w)))
    case 1n++k:
      +x = {steps(k, v, w) : U32}
      +tx = {not_yes(T.tall32(x), M.left(Bool.not(T.tall32(x)), plain(k, v, w), ok)) : M.No(T.tall32(x))}
      steps_on(k, v, w, x, T.add_least(v, x, tv, tx), T.add_most(v, x, tv, tx), steps_is(k, v, w, tv, M.right(Bool.not(T.tall32(x)), plain(k, v, w), ok)))

# n v + w <= h, and the other way round.
def fits(+n: Nat, +v: U32, +w: U32, +h: U32, +tv: M.No(T.tall32(v)), +ok: M.Yes(plain(n, v, w)), +le: T.Below(steps(n, v, w), h)) -> T.Le(Nat.add(Nat.mul(n, T.val(v)), T.val(w)), T.val(h)):
  A.le_trans(Nat.add(Nat.mul(n, T.val(v)), T.val(w)), T.val(steps(n, v, w)), T.val(h),
    M.fst(T.Le(Nat.add(Nat.mul(n, T.val(v)), T.val(w)), T.val(steps(n, v, w))), T.Le(T.val(steps(n, v, w)), Nat.add(Nat.mul(n, T.val(v)), T.val(w))), steps_is(n, v, w, tv, ok)),
    T.le_val(steps(n, v, w), h, le))

def covers(+n: Nat, +v: U32, +w: U32, +h: U32, +tv: M.No(T.tall32(v)), +ok: M.Yes(plain(n, v, w)), +le: T.Below(h, steps(n, v, w))) -> T.Le(T.val(h), Nat.add(Nat.mul(n, T.val(v)), T.val(w))):
  A.le_trans(T.val(h), T.val(steps(n, v, w)), Nat.add(Nat.mul(n, T.val(v)), T.val(w)), T.le_val(h, steps(n, v, w), le),
    M.snd(T.Le(Nat.add(Nat.mul(n, T.val(v)), T.val(w)), T.val(steps(n, v, w))), T.Le(T.val(steps(n, v, w)), Nat.add(Nat.mul(n, T.val(v)), T.val(w))), steps_is(n, v, w, tv, ok)))

# A step of the conveyors and of the armored conveyor, less what rounding may take.
def slow_step() -> U32:
  18790450

def fast_step() -> U32:
  43003328

def is_32() -> {T.val(32) == 32n : Nat}:
  {==}

def is_96() -> {T.val(96) == 96n : Nat}:
  {==}

def is_0() -> {T.val(0) == 0n : Nat}:
  {==}

def step_and_32(+v: U32, +s: U32, +tv: M.No(T.tall32(v)), +e: {(v + 32 : U32) == s : U32}) -> T.Le(Nat.add(T.val(v), 32n), T.val(s)):
  %e : T.Le(Nat.add(T.val(v), 32n), T.val(_))
  %is_32() : T.Le(Nat.add(T.val(v), _), T.val((v + 32 : U32)))
  T.add_least(v, 32, tv, {==})

def gap_and_96(+n: Nat, +v: U32, +g: U32, +tv: M.No(T.tall32(v)), +tg: M.No(T.tall32(g)), +ok: M.Yes(plain(n, v, 0)), +le: T.Below((g + 96 : U32), steps(n, v, 0))) -> T.Le(Nat.add(T.val(g), 96n), Nat.mul(n, T.val(v))):
  A.le_trans(Nat.add(T.val(g), 96n), T.val((g + 96 : U32)), Nat.mul(n, T.val(v)), (%is_96() : T.Le(Nat.add(T.val(g), _), T.val((g + 96 : U32)))
      T.add_least(g, 96, tg, {==})),
    (%A.add_zero(Nat.mul(n, T.val(v))) : T.Le(T.val((g + 96 : U32)), _)
      %is_0() : T.Le(T.val((g + 96 : U32)), Nat.add(Nat.mul(n, T.val(v)), _))
      covers(n, v, 0, (g + 96 : U32), tv, ok, le)))

def all_of(+n: Nat, +v: U32, +o: U32, +tv: M.No(T.tall32(v)), +ok: M.Yes(plain(n, v, 0)), +le: T.Below(o, steps(n, v, 0))) -> T.Le(T.val(o), Nat.mul(n, T.val(v))):
  %A.add_zero(Nat.mul(n, T.val(v))) : T.Le(T.val(o), _)
  %is_0() : T.Le(T.val(o), Nat.add(Nat.mul(n, T.val(v)), _))
  covers(n, v, 0, o, tv, ok, le)

def speed_of(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +a: {M.one() == o : U32}, +b: {M.gap() == g : U32}, +d: T.Under(s, 536870912), +e: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +f: T.Le(Nat.add(v, 32n), T.val(s)), +h: T.Le(Nat.add(T.val(g), 96n), Nat.mul(c, v))) -> Dr.Speed(o, g, s, v, c):
  ((a, b), ((d, e), (f, h)))

def wide_of(+o: U32, +v: Nat, +c: Nat, +j: Nat, +a: T.Le(T.val(o), Nat.mul(1n+j, v)), +b: T.Le(c, j)) -> Dr.Wide(o, v, c, j):
  (a, b)

def slow_speed() -> Dr.Speed(M.one(), M.gap(), 18790482, T.val(slow_step()), 12n):
  speed_of(M.one(), M.gap(), 18790482, T.val(slow_step()), 12n, {==}, {==}, {==}, {==}, step_and_32(slow_step(), 18790482, {==}, {==}), gap_and_96(12n, slow_step(), M.gap(), {==}, {==}, {==}, {==}))

def fast_speed() -> Dr.Speed(M.one(), M.gap(), 43003360, T.val(fast_step()), 5n):
  speed_of(M.one(), M.gap(), 43003360, T.val(fast_step()), 5n, {==}, {==}, {==}, {==}, step_and_32(fast_step(), 43003360, {==}, {==}), gap_and_96(5n, fast_step(), M.gap(), {==}, {==}, {==}, {==}))

def slow_wide() -> Dr.Wide(M.one(), T.val(slow_step()), 12n, 28n):
  wide_of(M.one(), T.val(slow_step()), 12n, 28n, all_of(29n, slow_step(), M.one(), {==}, {==}, {==}), {==})

def fast_wide() -> Dr.Wide(M.one(), T.val(fast_step()), 5n, 12n):
  wide_of(M.one(), T.val(fast_step()), 5n, 12n, all_of(13n, fast_step(), M.one(), {==}, {==}, {==}), {==})

# Where a belt is open: from behind up to 17 (conveyor) or 7 (armored) visits
# from the end, from the side up to 8. A new item starts at 0 from behind and in
# the middle from the side.
def slow_back() -> T.Le(Nat.add(Nat.mul(17n, T.val(slow_step())), T.val(M.gap())), T.val(M.one())):
  fits(17n, slow_step(), M.gap(), M.one(), {==}, {==}, {==})

def one_more(+n: Nat, +v: Nat, +w: U32, +o: Nat, +tw: M.No(T.tall32(w)), +h: T.Le(Nat.add(Nat.mul(n, v), T.val((w + 1 : U32))), o)) -> T.Le(Nat.add(Nat.mul(n, v), 1n+T.val(w)), o):
  +l = {T.add_least(w, 1, tw, {==}) : T.Le(Nat.add(T.val(w), T.val(1)), T.val((w + 1 : U32)))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.V{3n}}], [Nat.mul(n, v), T.val(w), o, T.val((w + 1 : U32))], (h, (l, Unit{})), {==})

def slow_side() -> T.Le(Nat.add(Nat.mul(8n, T.val(slow_step())), 1n+T.val(M.side_gap())), T.val(M.one())):
  one_more(8n, T.val(slow_step()), M.side_gap(), T.val(M.one()), {==}, fits(8n, slow_step(), (M.side_gap() + 1 : U32), M.one(), {==}, {==}, {==}))

def slow_middle() -> T.Le(T.val(M.one()), Nat.add(Nat.mul(15n, T.val(slow_step())), T.val(M.middle()))):
  covers(15n, slow_step(), M.middle(), M.one(), {==}, {==}, {==})

def fast_back() -> T.Le(Nat.add(Nat.mul(7n, T.val(fast_step())), T.val(M.gap())), T.val(M.one())):
  fits(7n, fast_step(), M.gap(), M.one(), {==}, {==}, {==})
