import Base
import ./Arith.bend as A
import ./ChainBeat.bend as Be
import ./ChainBits.bend as Lo
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraSums.bend as Su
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

def meet_clash(+x: U32, +w: U32, +p: U32, +e: {x == w : U32}, +a: T.Below(x, p), +c: T.Under(p, w)) -> Empty:
  T.apart(T.val(x), T.val(p), T.lt_val(p, x, (%Equal.sym(U32, x, w, e) : T.Under(p, _); c)), T.le_val(x, p, a))

def forty_is() -> M.Yes(U32.is_eq(Be.after(40n, 1, 0), 40)):
  {==}

def forty_clash(+p: U32, h: Be.Between(1, 40, 40n, p)) -> Empty:
  (a, r) = h
  (b, c) = r
  meet_clash(Be.after(40n, 1, 0), 40, p, M.u32_sound(Be.after(40n, 1, 0), 40, forty_is()), a, c)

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

def row_none(n: Nat, +tm: M.Timing, +v: Nat, +w: Nat, h: Row(tm, v, w, n), +z: T.Le(n, 0n)) -> {v == w : Nat}:
  match n:
    case 0n:
      h
    case 1n++k:
      Empty.absurd({v == w : Nat}, M.clash(z))

def gap_end(+n: Nat, +s: Nat, +v: Nat, +e: {n == Nat.add(s, v) : Nat}) -> {Nat.add(v, 1n+s) == 1n+n : Nat}:
  %Equal.sym(Nat, n, Nat.add(s, v), e) : {Nat.add(v, 1n+s) == 1n+_ : Nat}
  A.add_comm(v, 1n+s)

# A craft of the pulverizer has ended, after s steps before this one.
def row_end(+tm: M.Timing, +k: Nat, +v: Nat, +w: Nat, +s: Nat, +n: Nat, +p: U32, +e: {n == Nat.add(s, w) : Nat}, +a: T.Le(40n, 1n+s), +h: Be.Timed(tm, Rs.pulverizer_in_metaglass_from_scrap(), 1n, s, p), r: Row(tm, v, w, k)) -> Row(tm, v, 1n+n, 1n+k):
  %gap_end(n, s, w, e) : Row(tm, v, _, 1n+k)
  row_more(k, tm, v, w, 1n+s, a, gap_most(tm, s, p, h), r)

# The counts of what waits (y) and what the next machine holds (e).
def row_give(+tm: M.Timing, +v: Nat, +w: Nat, +y: Nat, +e: Nat, r: Row(tm, v, w, 1n+Nat.add(y, e))) -> Row(tm, v, w, Nat.add(y, 1n+e)):
  %Equal.sym(Nat, Nat.add(y, 1n+e), 1n+Nat.add(y, e), A.add_succ(y, e)) : Row(tm, v, w, _)
  r

def row_use(e: Nat, +tm: M.Timing, +v: Nat, +w: Nat, +y: Nat, +h: T.Le(1n, e), r: Row(tm, v, w, Nat.add(y, e))) -> Row(tm, v, w, 1n+Nat.add(y, Nat.sub(e, 1n))):
  match e:
    case 0n:
      Empty.absurd(Row(tm, v, w, 1n+Nat.add(y, 0n)), M.clash(h))
    case 1n++k:
      %Equal.sym(Nat, Nat.sub(k, 0n), k, sub_flat(k)) : Row(tm, v, w, 1n+Nat.add(y, _))
      %A.add_succ(y, k) : Row(tm, v, w, _)
      r

# ---- What is left, and the work ----

def sub_most(m: Nat, s: Nat) -> T.Le(Nat.sub(m, s), m):
  match m s:
    case 0n 0n:
      {==}
    case 0n 1n+z:
      {==}
    case 1n++k 0n:
      A.le_refl(1n+k)
    case 1n++k 1n++z:
      A.le_trans(Nat.sub(k, z), k, 1n+k, sub_most(k, z), A.le_succ(k))

def left_most(+m: Nat, +s: Nat, +r: Nat, +e: {r == Nat.sub(m, s) : Nat}) -> T.Le(r, m):
  %Equal.sym(Nat, r, Nat.sub(m, s), e) : T.Le(_, m)
  sub_most(m, s)

def sub_some(m: Nat, s: Nat, h: T.Le(1n+s, m)) -> T.Le(1n, Nat.sub(m, s)):
  match m s:
    case 0n s:
      Empty.absurd(T.Le(1n, Nat.sub(0n, s)), M.clash(h))
    case 1n++k 0n:
      A.zero_le(k)
    case 1n++k 1n++z:
      sub_some(k, z, h)

def left_some(+m: Nat, +s: Nat, +r: Nat, +e: {r == Nat.sub(m, s) : Nat}, +h: T.Le(1n+s, m)) -> T.Le(1n, r):
  %Equal.sym(Nat, r, Nat.sub(m, s), e) : T.Le(1n, _)
  sub_some(m, s, h)

# One item of the store is used: its work, q, is at most D. R: what the machine still works on.
def pay(a: Nat, +q: Nat, +D: Nat, +h: T.Le(1n, a), +g: T.Le(q, D)) -> T.Le(Nat.mul(a, q), Nat.add(D, Nat.mul(Nat.sub(a, 1n), q))):
  match a:
    case 0n:
      Empty.absurd(T.Le(0n, Nat.add(D, 0n)), M.clash(h))
    case 1n++k:
      %Equal.sym(Nat, Nat.sub(k, 0n), k, sub_flat(k)) : T.Le(Nat.add(q, Nat.mul(k, q)), Nat.add(D, Nat.mul(_, q)))
      A.add_le_add_r(q, D, Nat.mul(k, q), g)

# For the pulverizer: this step's work and the 39 to come.
def pay_steps(+a: Nat, +q: Nat, +J: Nat, +h: T.Le(1n, a), +g: T.Le(q, Nat.mul(40n, J))) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(0n, J)), Nat.add(J, Nat.add(Nat.mul(Nat.sub(a, 1n), q), Nat.mul(39n, J)))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Times{39n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.V{2n}}}], [Nat.mul(a, q), J, Nat.mul(Nat.sub(a, 1n), q)], (pay(a, q, Nat.mul(40n, J), h, g), Unit{}), {==})

def pay_all(+a: Nat, +q: Nat, +D: Nat, +h: T.Le(1n, a), +g: T.Le(q, D)) -> T.Le(Nat.add(Nat.mul(a, q), 0n), Nat.add(D, Nat.add(Nat.mul(Nat.sub(a, 1n), q), 0n))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [Nat.mul(a, q), D, Nat.mul(Nat.sub(a, 1n), q)], (pay(a, q, D, h, g), Unit{}), {==})

# ---- How far the second machine is behind, with the steps of its craft ----
#
# l: how far, c: steps left at most, top: the most of both together, m: the most while it stands still.

def top_rest(+l: Nat, +c: Nat, +J: Nat, +N: Nat, +m: Nat, +top: Nat, +most: Nat, +h: T.Le(l, m), +cm: T.Le(c, most), +f: T.Le(Nat.add(m, Nat.mul(most, J)), top)) -> T.Le(Nat.add(l, Nat.mul(c, J)), Nat.add(top, Nat.mul(0n, N))):
  +k = {A.mul_le_mul_r(c, most, J, cm) : T.Le(Nat.mul(c, J), Nat.mul(most, J))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}], [l, Nat.mul(c, J), top, m, Nat.mul(most, J)], (h, (k, (f, Unit{}))), {==})

def top_step(+l: Nat, c: Nat, +J: Nat, +N: Nat, +top: Nat, +h: T.Le(Nat.add(l, Nat.mul(c, J)), Nat.add(top, Nat.mul(1n, N))), +c1: T.Le(1n, c), +f: T.Le(N, J)) -> T.Le(Nat.add(l, Nat.mul(A.pred(c), J)), Nat.add(top, Nat.mul(0n, N))):
  match c:
    case 0n:
      Empty.absurd(T.Le(Nat.add(l, 0n), Nat.add(top, 0n)), M.clash(c1))
    case 1n++k:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Claim{T.V{4n}, T.V{3n}}], [l, Nat.mul(k, J), top, J, N], (h, (f, Unit{})), {==})

# It ends a craft: d less behind, and steps of its next one.
def top_over(+l: Nat, c: Nat, +l2: Nat, +J: Nat, +N: Nat, +m: Nat, +top: Nat, +d: Nat, +most: Nat, +h: T.Le(Nat.add(l, Nat.mul(c, J)), Nat.add(top, Nat.mul(1n, N))), +c1: T.Le(1n, c), +f: T.Le(N, J), +g: T.Le(l2, Nat.sub(l, d)), +k1: T.Le(Nat.mul(most, J), d), +f2: T.Le(Nat.add(m, Nat.mul(most, J)), top)) ->
    T.Le(Nat.add(l2, Nat.mul(most, J)), Nat.add(top, Nat.mul(0n, N))):
  match c:
    case 0n:
      Empty.absurd(T.Le(Nat.add(l2, Nat.mul(most, J)), Nat.add(top, 0n)), M.clash(c1))
    case 1n++k:
      +a = {Su.down2(l, d, Nat.mul(most, J), top, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{3n}, T.Plus{T.V{6n}, T.K{0n}}}}, T.Claim{T.V{6n}, T.V{4n}}, T.Claim{T.V{1n}, T.V{2n}}], [l, Nat.mul(most, J), d, top, J, Nat.mul(k, J), N], (h, (f, (k1, Unit{}))), {==}), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{1n}}], [Nat.mul(most, J), top, m], (f2, Unit{}), {==})) : T.Le(Nat.add(Nat.sub(l, d), Nat.mul(most, J)), top)}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}], [l2, Nat.mul(most, J), top, Nat.sub(l, d)], (g, (a, Unit{})), {==})
