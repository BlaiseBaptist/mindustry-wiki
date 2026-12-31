import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./WeaverClock.bend as Ck
import ./Timing.bend as T

# The weaver's craft clock, the same for both timings: r steps are left before the
# one that ends the craft. Under Nominal exactly, under Float at least.

def gain(t: M.Timing) -> U32:
  match t:
    case M.Nominal{}:
      1
    case M.Float{}:
      8947849

def full(t: M.Timing) -> U32:
  match t:
    case M.Nominal{}:
      120
    case M.Float{}:
      1073741824

def whole() -> U32:
  1073741824

# The progress with r steps left, for r = 0 to 119.
def marks() -> +List<U32>:
  [119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90,
   89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60,
   59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30,
   29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0]

def nth(xs: +List<U32>, i: Nat) -> U32:
  match xs i:
    case Nil{} i:
      0
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      nth(r, j)

def Left(t: M.Timing, +r: Nat, +p: U32) -> Data:
  match t:
    case M.Nominal{}:
      M.Both(T.Le(r, 119n), {p == nth(marks(), r) : U32})
    case M.Float{}:
      Ck.Ahead(r, p)

# Each mark but the first is one step before the one ahead of it in the list, and that step doesn't end the craft.
def runs(xs: +List<U32>, +x: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+y, +r}:
      (U32.is_lt(M.rounded((y + 1 : U32)), 120) && U32.is_eq(M.lower(M.rounded((y + 1 : U32)), whole()), x)) && runs(r, y)

def size(xs: +List<U32>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      1n+size(r)

def runs_at(xs: +List<U32>, i: Nat, +x: U32, +h: M.Yes(runs(xs, x)), +g: T.Le(1n+i, size(xs))) -> {M.lower(M.rounded((nth(xs, i) + 1 : U32)), whole()) == nth(x <> xs, i) : U32}:
  match xs i:
    case Nil{} +i:
      Empty.absurd({M.lower(M.rounded((0 + 1 : U32)), whole()) == nth([x], i) : U32}, M.clash(g))
    case Con{+y, +r} 0n:
      M.u32_sound(M.lower(M.rounded((y + 1 : U32)), whole()), x, M.right(U32.is_lt(M.rounded((y + 1 : U32)), 120), U32.is_eq(M.lower(M.rounded((y + 1 : U32)), whole()), x),
        M.left(U32.is_lt(M.rounded((y + 1 : U32)), 120) && U32.is_eq(M.lower(M.rounded((y + 1 : U32)), whole()), x), runs(r, y), h)))
    case Con{+y, +r} 1n++j:
      runs_at(r, j, y, M.right(U32.is_lt(M.rounded((y + 1 : U32)), 120) && U32.is_eq(M.lower(M.rounded((y + 1 : U32)), whole()), x), runs(r, y), h), g)

def short_at(xs: +List<U32>, i: Nat, +x: U32, +h: M.Yes(runs(xs, x)), +g: T.Le(1n+i, size(xs))) -> M.Yes(U32.is_lt(M.rounded((nth(xs, i) + 1 : U32)), 120)):
  match xs i:
    case Nil{} +i:
      Empty.absurd(M.Yes(U32.is_lt(M.rounded((0 + 1 : U32)), 120)), M.clash(g))
    case Con{+y, +r} 0n:
      M.left(U32.is_lt(M.rounded((y + 1 : U32)), 120), U32.is_eq(M.lower(M.rounded((y + 1 : U32)), whole()), x),
        M.left(U32.is_lt(M.rounded((y + 1 : U32)), 120) && U32.is_eq(M.lower(M.rounded((y + 1 : U32)), whole()), x), runs(r, y), h))
    case Con{+y, +r} 1n++j:
      short_at(r, j, y, M.right(U32.is_lt(M.rounded((y + 1 : U32)), 120) && U32.is_eq(M.lower(M.rounded((y + 1 : U32)), whole()), x), runs(r, y), h), g)

def tail(xs: +List<U32>) -> +List<U32>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def marks_run() -> M.Yes(runs(tail(marks()), 119)):
  {==}

def after(+t: M.Timing, +p: U32) -> U32:
  M.rounded((p + gain(t) : U32))

# ---- One step, for both timings ----

def none(+x: Nat, +y: Nat, +a: T.Le(1n+y, x), +b: T.Le(1n+x, y)) -> Empty:
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [x, y], (a, (b, Unit{})), {==}))

def cut(+x: U32, c: Bool, +e: {U32.is_lt(whole(), x) == c : Bool}, +h: M.No(c)) -> {M.lower(x, whole()) == x : U32}:
  %Equal.sym(Bool, U32.is_lt(whole(), x), False{}, Equal.trans(Bool, U32.is_lt(whole(), x), c, False{}, e, h)) : {M.pick(_, whole(), x) == x : U32}
  {==}

def whole_no.at(c: Bool, +x: U32, +e: {U32.is_lt(whole(), x) == c : Bool}, +h: T.Under(x, whole())) -> M.No(c):
  match c:
    case False{}:
      {==}
    case True{}:
      +a = {T.lt_val(whole(), x, e) : T.Le(1n+T.val(whole()), T.val(x))}
      +b = {T.lt_val(x, whole(), h) : T.Le(1n+T.val(x), T.val(whole()))}
      Empty.absurd(M.No(True{}), none(T.val(x), T.val(whole()), a, b))

def on_F(+r: Nat, +p: U32, +a: Ck.Ahead(r, p), +e: M.Yes(U32.is_lt(Ck.step(p), 1073741824))) -> Ck.Ahead(A.pred(r), M.lower(Ck.step(p), whole())):
  %Equal.sym(U32, M.lower(Ck.step(p), whole()), Ck.step(p), cut(Ck.step(p), U32.is_lt(whole(), Ck.step(p)), {==}, whole_no.at(U32.is_lt(whole(), Ck.step(p)), Ck.step(p), {==}, e))) : Ck.Ahead(A.pred(r), _)
  Ck.turn_on(r, p, a, e)

def on_N(r: Nat, +p: U32, +h: T.Le(r, 119n), +q: {p == nth(marks(), r) : U32}, +e: M.Yes(U32.is_lt(M.rounded((p + 1 : U32)), 120))) ->
    M.Both(T.Le(1n, r), Left(M.Nominal{}, A.pred(r), M.lower(M.rounded((p + 1 : U32)), whole()))):
  match r:
    case 0n:
      Empty.absurd(M.Both(T.Le(1n, 0n), Left(M.Nominal{}, 0n, M.lower(M.rounded((p + 1 : U32)), whole()))), M.clash((%q : M.Yes(U32.is_lt(M.rounded((_ + 1 : U32)), 120)); e)))
    case 1n++j:
      %Equal.sym(U32, p, nth(tail(marks()), j), q) : M.Both(T.Le(1n, 1n+j), M.Both(T.Le(j, 119n), {M.lower(M.rounded((_ + 1 : U32)), whole()) == nth(marks(), j) : U32}))
      (A.zero_le(j), (A.le_trans(j, 1n+j, 119n, A.le_succ(j), h), runs_at(tail(marks()), j, 119, {==}, h)))

# Under Nominal every step counts.
def Real(t: M.Timing, r: Nat) -> Data:
  match t:
    case M.Nominal{}:
      T.Le(1n, r)
    case M.Float{}:
      Unit

def beat_on(t: M.Timing, +r: Nat, +p: U32, +a: Left(t, r, p), +e: M.Yes(U32.is_lt(after(t, p), full(t)))) -> M.Both(Real(t, r), Left(t, A.pred(r), M.lower(after(t, p), whole()))):
  match t:
    case M.Nominal{}:
      (+h, +q) = a
      on_N(r, p, h, q, e)
    case M.Float{}:
      (Unit{}, on_F(r, p, a, e))

def over_N(r: Nat, +p: U32, +h: T.Le(r, 119n), +q: {p == nth(marks(), r) : U32}, +e: M.No(U32.is_lt(M.rounded((p + 1 : U32)), 120))) ->
    M.Both({r == 0n : Nat}, Left(M.Nominal{}, 119n, M.lower((M.rounded((p + 1 : U32)) - 120 : U32), whole()))):
  match r:
    case 0n:
      %Equal.sym(U32, p, 119, q) : M.Both({0n == 0n : Nat}, Left(M.Nominal{}, 119n, M.lower((M.rounded((_ + 1 : U32)) - 120 : U32), whole())))
      ({==}, ({==}, {==}))
    case 1n++j:
      Empty.absurd(M.Both({1n+j == 0n : Nat}, Left(M.Nominal{}, 119n, M.lower((M.rounded((p + 1 : U32)) - 120 : U32), whole()))),
        A.true_false(Equal.trans(Bool, True{}, U32.is_lt(M.rounded((nth(tail(marks()), j) + 1 : U32)), 120), False{},
          Equal.sym(Bool, U32.is_lt(M.rounded((nth(tail(marks()), j) + 1 : U32)), 120), True{}, short_at(tail(marks()), j, 119, {==}, h)), (%q : M.No(U32.is_lt(M.rounded((_ + 1 : U32)), 120)); e))))

def over_F(+r: Nat, +p: U32, +o: M.Both({r == 0n : Nat}, Ck.Ahead(119n, (Ck.step(p) - 1073741824 : U32)))) ->
    M.Both({r == 0n : Nat}, Ck.Ahead(119n, M.lower((Ck.step(p) - 1073741824 : U32), whole()))):
  (+z, +w) = o
  (+k, +b) = w
  %Equal.sym(U32, M.lower((Ck.step(p) - 1073741824 : U32), whole()), (Ck.step(p) - 1073741824 : U32),
    cut((Ck.step(p) - 1073741824 : U32), U32.is_lt(whole(), (Ck.step(p) - 1073741824 : U32)), {==},
      whole_no.at(U32.is_lt(whole(), (Ck.step(p) - 1073741824 : U32)), (Ck.step(p) - 1073741824 : U32), {==}, T.lt_of((Ck.step(p) - 1073741824 : U32), Ck.lim(119n), 1073741824, b, {==})))) : M.Both({r == 0n : Nat}, Ck.Ahead(119n, _))
  (z, w)

# The step that ends a craft: none were left, and 119 are before the next one.
def beat_over(t: M.Timing, +r: Nat, +p: U32, +a: Left(t, r, p), +e: M.No(U32.is_lt(after(t, p), full(t)))) -> M.Both({r == 0n : Nat}, Left(t, 119n, M.lower((after(t, p) - full(t) : U32), whole()))):
  match t:
    case M.Nominal{}:
      (+h, +q) = a
      over_N(r, p, h, q, e)
    case M.Float{}:
      over_F(r, p, Ck.turn_over(r, p, a, e))

def left_most(t: M.Timing, +r: Nat, +p: U32, +a: Left(t, r, p)) -> T.Le(r, 119n):
  match t:
    case M.Nominal{}:
      (+h, +q) = a
      h
    case M.Float{}:
      (+h, +q) = a
      h
