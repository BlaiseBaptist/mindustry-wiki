import Base
import ./Arith.bend as A
import ./ChainBeat.bend as Be
import ./ChainBits.bend as Lo
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./Timing.bend as T

# The steps of a craft, for any maker that passes ChainBeat's clock_ok, and the steps between two
# items of a pulverizer: 40 under Nominal, 40 or 41 under Float.

# The progress after a tick with a step, as GenBlocks writes it: the craft goes on, or it ends.
def on(+tm: M.Timing, +mk: G.Maker, +p: U32) -> U32:
  M.lower(Be.next(tm, mk, p), G.whole_of(mk))

def over(+tm: M.Timing, +mk: G.Maker, +p: U32) -> U32:
  M.lower((Be.next(tm, mk, p) - Be.full(tm, mk) : U32), G.whole_of(mk))

def Step(+tm: M.Timing, +mk: G.Maker, +late: Nat, +s: Nat, +p: U32, +q: U32) -> Data:
  M.Both(Be.Timed(tm, mk, late, s, q), {q == Be.moved(True{}, tm, mk, p) : U32})

def as_step(+tm: M.Timing, +mk: G.Maker, +late: Nat, +s: Nat, +p: U32, +x: U32, +l: U32, +h: Be.Timed(tm, mk, late, s, x), +e: {l == x : U32}, +m: {Be.moved(True{}, tm, mk, p) == x : U32}) -> Step(tm, mk, late, s, p, l):
  ((%Equal.sym(U32, l, x, e) : Be.Timed(tm, mk, late, s, _); h), Equal.trans(U32, l, x, Be.moved(True{}, tm, mk, p), e, Equal.sym(U32, Be.moved(True{}, tm, mk, p), x, m)))

def goes_step(+tm: M.Timing, +mk: G.Maker, +late: Nat, +s: Nat, +p: U32, g: M.Both(Be.Timed(tm, mk, late, 1n+s, Be.next(tm, mk, p)), M.Both({on(tm, mk, p) == Be.next(tm, mk, p) : U32}, {Be.moved(True{}, tm, mk, p) == Be.next(tm, mk, p) : U32}))) -> Step(tm, mk, late, 1n+s, p, on(tm, mk, p)):
  (h, em) = g
  (e, m) = em
  as_step(tm, mk, late, 1n+s, p, Be.next(tm, mk, p), on(tm, mk, p), h, e, m)

# One more step of the craft.
def goes(+tm: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +s: Nat, +p: U32, +ok: M.Yes(Be.clock_ok(mk, short, late)), +h: Be.Timed(tm, mk, late, s, p), +lt: {U32.is_lt(Be.next(tm, mk, p), Be.full(tm, mk)) == True{} : Bool}) ->
    Step(tm, mk, late, 1n+s, p, on(tm, mk, p)):
  goes_step(tm, mk, late, s, p, Be.goes(tm, mk, short, late, s, p, ok, h, lt))

def ends_step(+tm: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +s: Nat, +p: U32, g: M.Both(M.Both(Be.Timed(tm, mk, late, 0n, (Be.next(tm, mk, p) - Be.full(tm, mk) : U32)), T.Le(Be.pace(mk, short), 1n+s)), M.Both({over(tm, mk, p) == (Be.next(tm, mk, p) - Be.full(tm, mk) : U32) : U32}, {Be.moved(True{}, tm, mk, p) == (Be.next(tm, mk, p) - Be.full(tm, mk) : U32) : U32}))) -> M.Both(Step(tm, mk, late, 0n, p, over(tm, mk, p)), T.Le(Be.pace(mk, short), 1n+s)):
  (hl, em) = g
  (h, l) = hl
  (e, m) = em
  (as_step(tm, mk, late, 0n, p, (Be.next(tm, mk, p) - Be.full(tm, mk) : U32), over(tm, mk, p), h, e, m), l)

# The step that ends it: it had the least steps at least.
def ends(+tm: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +s: Nat, +p: U32, +ok: M.Yes(Be.clock_ok(mk, short, late)), +h: Be.Timed(tm, mk, late, s, p), +no: {U32.is_lt(Be.next(tm, mk, p), Be.full(tm, mk)) == False{} : Bool}) ->
    M.Both(Step(tm, mk, late, 0n, p, over(tm, mk, p)), T.Le(Be.pace(mk, short), 1n+s)):
  ends_step(tm, mk, short, late, s, p, Be.ends(tm, mk, short, late, s, p, ok, h, no))

def timed_most(+tm: M.Timing, +mk: G.Maker, +late: Nat, +s: Nat, +p: U32, h: Be.Timed(tm, mk, late, s, p)) -> T.Le(1n+s, Nat.add(late, G.ticks_of(mk))):
  (a, b) = h
  b

# ---- Steps left ----

def sub_flat(k: Nat) -> {Nat.sub(k, 0n) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def sub_step(m: Nat, s: Nat) -> {Nat.sub(m, 1n+s) == A.pred(Nat.sub(m, s)) : Nat}:
  match m s:
    case 0n 0n:
      {==}
    case 0n 1n+z:
      {==}
    case 1n+k 0n:
      sub_flat(k)
    case 1n+k 1n+z:
      sub_step(k, z)

def sub_done(m: Nat, s: Nat, h: T.Le(m, s)) -> {Nat.sub(m, s) == 0n : Nat}:
  match m s:
    case 0n 0n:
      {==}
    case 0n 1n+z:
      {==}
    case 1n+k 0n:
      Empty.absurd({1n+k == 0n : Nat}, M.clash(h))
    case 1n+k 1n+z:
      sub_done(k, z, h)

def left_on(+m: Nat, +s: Nat, +r: Nat, +e: {r == Nat.sub(m, s) : Nat}) -> {A.pred(r) == Nat.sub(m, 1n+s) : Nat}:
  %Equal.sym(Nat, r, Nat.sub(m, s), e) : {A.pred(_) == Nat.sub(m, 1n+s) : Nat}
  Equal.sym(Nat, Nat.sub(m, 1n+s), A.pred(Nat.sub(m, s)), sub_step(m, s))

def left_none(+m: Nat, +s: Nat, +r: Nat, +e: {r == Nat.sub(m, s) : Nat}, +h: T.Le(m, s)) -> {r == 0n : Nat}:
  Equal.trans(Nat, r, Nat.sub(m, s), 0n, e, sub_done(m, s, h))

# ---- What a maker did in this tick ----

# u: 1 while its visit is to come. wk: its steps in this tick. p0: its progress before the tick.
def Did(u: Nat, wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, +mk: G.Maker) -> Data:
  match u:
    case 1n+k:
      M.Both({wk == 0n : Nat}, {p == p0 : U32})
    case 0n:
      match wk:
        case 0n:
          Unit
        case 1n+k:
          M.Both({k == 0n : Nat}, {p == Be.moved(True{}, tm, mk, p0) : U32})

def did_none(wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, +mk: G.Maker, d: Did(1n, wk, p, p0, tm, mk)) -> Did(0n, wk, p, p0, tm, mk):
  (z, e) = d
  %Equal.sym(Nat, wk, 0n, z) : Did(0n, _, p, p0, tm, mk)
  Unit{}

def did_step(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, +mk: G.Maker, +q: U32, d: Did(1n, wk, p, p0, tm, mk), +m: {q == Be.moved(True{}, tm, mk, p) : U32}) -> Did(0n, 1n, q, p0, tm, mk):
  (z, e) = d
  ({==}, (%e : {q == Be.moved(True{}, tm, mk, _) : U32}; m))

def count_on(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, +mk: G.Maker, +n: Nat, +n0: Nat, h: Did(1n, wk, p, p0, tm, mk), c: {n == Nat.add(wk, n0) : Nat}) -> {1n+n == Nat.add(1n, n0) : Nat}:
  (+z, r) = h
  Equal.cong(Nat, Nat, x => 1n+x, n, n0, (%z : {n == Nat.add(_, n0) : Nat}; c))

# ---- The pulverizer's items ----

# The most steps between two of them.
def most(tm: M.Timing) -> Nat:
  match tm:
    case M.Nominal{}:
      40n
    case M.Float{}:
      41n

def forty_clash(+p: U32, h: Be.Between(1, 40, 40n, p)) -> Empty:
  (a, r) = h
  (b, c) = r
  T.apart(T.val(40), T.val(p), T.lt_val(p, 40, c), T.le_val(40, p, a))

def forty_no(+s: Nat, +p: U32, +e: {s == 40n : Nat}, +h: Be.Between(1, 40, s, p)) -> T.Le(1n+s, 40n):
  Empty.absurd(T.Le(1n+s, 40n), forty_clash(p, (%e : Be.Between(1, 40, _, p); h)))

def eq_nat(a: Nat, b: Nat, e: {Nat.is_eq(a, b) == True{} : Bool}) -> {a == b : Nat}:
  A.eq_of_is_eq(a, b, e)

def forty(b: Bool, +s: Nat, +p: U32, +e: {Nat.is_eq(s, 40n) == b : Bool}, +l: T.Le(s, 40n), +h: Be.Between(1, 40, s, p)) -> T.Le(1n+s, 40n):
  match b:
    case False{}:
      Lo.below(s, 40n, l, e)
    case True{}:
      forty_no(s, p, eq_nat(s, 40n, e), h)

def gap_most(tm: M.Timing, +s: Nat, +p: U32, +h: Be.Timed(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, s, p)) -> T.Le(1n+s, most(tm)):
  match tm:
    case M.Float{}:
      timed_most(M.Float{}, Rs.pulverizer_in_metaglass_from_scrap(), 1n, s, p, h)
    case M.Nominal{}:
      forty(Nat.is_eq(s, 40n), s, p, {==}, timed_most(M.Nominal{}, Rs.pulverizer_in_metaglass_from_scrap(), 1n, s, p, h), M.fst(Be.Between(1, 40, s, p), T.Le(1n+s, 41n), h))

# n items made and not used: v, w: P's steps when the last used one and the last one were ready.
def Row(+tm: M.Timing, +v: Nat, +w: Nat, n: Nat) -> Data:
  match n:
    case 0n:
      {v == w : Nat}
    case 1n+k:
      Sigma<&2, &2, Nat, g => M.Both(M.Both(T.Le(40n, g), T.Le(g, most(tm))), Row(tm, Nat.add(v, g), w, k))>

# One more is ready.
def row_more(n: Nat, +tm: M.Timing, +v: Nat, +w: Nat, +g: Nat, +a: T.Le(40n, g), +b: T.Le(g, most(tm)), h: Row(tm, v, w, n)) -> Row(tm, v, Nat.add(w, g), 1n+n):
  match n:
    case 0n:
      (g, ((a, b), (%h : {Nat.add(v, g) == Nat.add(_, g) : Nat}; {==})))
    case 1n+k:
      (+z, r) = h
      (c, d) = r
      (z, (c, row_more(k, tm, Nat.add(v, z), w, g, a, b, d)))

def row_long_one(+k: Nat, +tm: M.Timing, +v: Nat, +w: Nat, +z: Nat, c: M.Both(T.Le(40n, z), T.Le(z, most(tm))), +h: T.Le(Nat.add(Nat.mul(k, 40n), Nat.add(v, z)), w)) -> T.Le(Nat.add(Nat.mul(1n+k, 40n), v), w):
  (+a, b) = c
  T.lin(T.Claim{T.Plus{T.Plus{T.K{40n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.V{2n}}, T.Claim{T.K{40n}, T.V{3n}}], [Nat.mul(k, 40n), v, w, z], (h, (a, Unit{})), {==})

# n of them took 40 steps each at least.
def row_long(n: Nat, +tm: M.Timing, +v: Nat, +w: Nat, h: Row(tm, v, w, n)) -> T.Le(Nat.add(Nat.mul(n, 40n), v), w):
  match n:
    case 0n:
      A.le_of_eq(v, w, h)
    case 1n++k:
      (+z, r) = h
      (c, d) = r
      row_long_one(k, tm, v, w, z, c, row_long(k, tm, Nat.add(v, z), w, d))
