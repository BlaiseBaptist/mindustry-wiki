import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Machine.bend as M
import ./SixByFourCoal.bend as Co
import ./Timing.bend as T

# The sand line of the 6x4 print: the outside feeds the phase conveyor 11 (up to
# 10 items), which sends one every second tick to 2 (up to 10 more), which hands
# one a tick to the smelters. Why the feed throws nothing away unless the print
# is full of sand.
#
# An item is 20 ticks of work, q = 20 m in the units of the credit. x, y, g, h,
# owed and m are those of SixByFourCoal.bend. n: the sand in 2, k: that in 11.
# c: 1 if 11 sends at its next update, 0 if at the one after. u, v: 1 as long as
# 2 and 11 are still to be updated in this tick.

def q_of(+m: Nat) -> Nat:
  Nat.mul(m, 20n)

# Ticks after this one until 11 sends.
def wait(v: Nat, c: Nat) -> Nat:
  match v c:
    case 0n 0n:
      2n
    case 0n 1n+d:
      1n
    case 1n+w 0n:
      1n
    case 1n+w 1n+d:
      0n

def Fed(+z: Nat, +owed: Nat, +q: Nat, +g: Nat, +x: Nat, +k: Nat, +w: Nat) -> Data:
  Co.OneOf(T.Le(k, 9n), Co.OneOf(T.Le(Nat.add(g, Nat.mul(w, owed)), Nat.mul(5n, q)), T.Le(Nat.add(1176n, Nat.add(z, Nat.mul(4n, w))), x)))

# 2 is not full, or 11 needn't send soon, or all is full. From one tick to the next.
def Room(+x: Nat, +n: Nat, +k: Nat, +c: Nat) -> Data:
  Co.OneOf(T.Le(n, 9n), Co.OneOf(T.Le(c, 0n), T.Le(Nat.add(1000n, Nat.mul(20n, k)), Nat.add(x, 4n))))

# In a tick.
def Space(+y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat) -> Data:
  Co.OneOf(T.Le(n, 9n), Co.OneOf(T.Le(Nat.add(c, v), 0n), Co.OneOf(M.Both(T.Le(1n, u), T.Le(Nat.add(c, v), 1n)),
    Co.OneOf(M.Both(T.Le(1n, c), M.Both(T.Le(1n, v), T.Le(Nat.add(1000n, Nat.mul(20n, k)), Nat.add(y, 4n)))), T.Le(Nat.add(1000n, Nat.mul(20n, k)), y)))))

def Tops(+n: Nat, +k: Nat, +c: Nat) -> Data:
  M.Both(T.Le(n, 10n), M.Both(T.Le(k, 10n), T.Le(c, 1n)))

def Rest(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat) -> Data:
  M.Both(T.Le(g, Nat.mul(5n, q_of(m))), M.Both(Tops(n, k, c), M.Both(Fed(1n, owed, q_of(m), g, x, k, wait(0n, c)), Room(x, n, k, c))))

def Flow(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat) -> Data:
  Co.OneOf(T.Le(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h)), T.Le(Nat.mul(m, Nat.add(1276n, 5n)), Nat.add(Nat.mul(m, y), h)))

def Going(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat) -> Data:
  M.Both(M.Both(T.Le(h, Nat.mul(5n, q_of(m))), Flow(m, owed, a, h, y)), M.Both(Tops(n, k, c), M.Both(Fed(5n, owed, q_of(m), h, y, k, wait(v, c)), Space(y, n, k, c, u, v))))

def twenty(+m: Nat) -> T.Le(Nat.mul(20n, m), q_of(m)):
  %A.mul_comm(m, 20n) : T.Le(_, Nat.mul(m, 20n))
  A.le_refl(Nat.mul(m, 20n))

# ---- The feed ----

# Little is left of the credit.
def small(+m: Nat, +owed: Nat, +h: Nat, w: Nat, +asked: T.Le(owed, Nat.mul(4n, m)), +w2: T.Le(w, 2n), +less: T.Le(Nat.add(h, owed), Nat.add(Nat.mul(4n, q_of(m)), Nat.mul(8n, m))), +tw: T.Le(Nat.mul(20n, m), q_of(m))) ->
    T.Le(Nat.add(h, Nat.mul(w, owed)), Nat.mul(5n, q_of(m))):
  match w:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{8n, T.V{3n}}}}, T.Claim{T.Times{20n, T.V{3n}}, T.V{1n}}],
        [h, q_of(m), owed, m], (less, (tw, Unit{})), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.K{0n}}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{8n, T.V{3n}}}}, T.Claim{T.Times{20n, T.V{3n}}, T.V{1n}}],
        [h, q_of(m), owed, m], (less, (tw, Unit{})), {==})
    case 2n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{8n, T.V{3n}}}}, T.Claim{T.Times{20n, T.V{3n}}, T.V{1n}}, T.Claim{T.V{2n}, T.Times{4n, T.V{3n}}}],
        [h, q_of(m), owed, m], (less, (tw, (asked, Unit{}))), {==})
    case 3n+z:
      Empty.absurd(T.Le(Nat.add(h, Nat.mul(3n+z, owed)), Nat.mul(5n, q_of(m))), A.false_true(w2))

def wait_two(v: Nat, c: Nat) -> T.Le(wait(v, c), 2n):
  match v c:
    case 0n 0n:
      {==}
    case 0n 1n+d:
      {==}
    case 1n+w 0n:
      {==}
    case 1n+w 1n+d:
      {==}

def all_small(+m: Nat, +owed: Nat, +h: Nat, +y: Nat, +k: Nat, +c: Nat, +asked: T.Le(owed, Nat.mul(4n, m)), +less: T.Le(Nat.add(h, owed), Nat.add(Nat.mul(4n, q_of(m)), Nat.mul(8n, m)))) ->
    Fed(5n, owed, q_of(m), h, y, k, wait(1n, c)):
  Inr{Inl{small(m, owed, h, wait(1n, c), asked, wait_two(1n, c), less, twenty(m))}}

# The credit h below an item.
def under_item(+m: Nat, +owed: Nat, +h: Nat, +asked: T.Le(owed, Nat.mul(4n, m)), +less: T.Le(h, q_of(m))) -> T.Le(Nat.add(h, owed), Nat.add(Nat.mul(4n, q_of(m)), Nat.mul(8n, m))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.Times{4n, T.V{3n}}}],
    [h, owed, q_of(m), m], (less, (asked, Unit{})), {==})

# An item came in, though the credit was up to five items.
def paid_one(+m: Nat, +owed: Nat, +g: Nat, +h: Nat, +j: Nat, +asked: T.Le(owed, Nat.mul(4n, m)), +g5: T.Le(g, Nat.mul(5n, q_of(m))), +pay: T.Le(Nat.add(h, Nat.mul(1n+j, q_of(m))), Nat.add(g, owed))) ->
    T.Le(Nat.add(h, owed), Nat.add(Nat.mul(4n, q_of(m)), Nat.mul(8n, m))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{8n, T.V{3n}}}},
    [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{1n}}}, T.Claim{T.V{5n}, T.Times{5n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{4n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{4n, T.V{3n}}}],
    [h, owed, q_of(m), m, Nat.mul(j, q_of(m)), g], (pay, (g5, (asked, (asked, Unit{})))), {==})

def waited(+m: Nat, +owed: Nat, +g: Nat, +h: Nat, +x: Nat, +k: Nat, c: Nat, +c1: T.Le(c, 1n), +pay: T.Le(Nat.add(h, 0n), Nat.add(g, owed)), f: Fed(1n, owed, q_of(m), g, x, k, wait(0n, c))) ->
    Fed(5n, owed, q_of(m), h, x, k, wait(1n, c)):
  match c f:
    case c Inl{u}:
      Inl{u}
    case 0n Inr{Inl{u}}:
      Inr{Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.V{2n}}],
        [h, owed, Nat.mul(5n, q_of(m)), g], (pay, (u, Unit{})), {==})}}
    case 0n Inr{Inr{u}}:
      Inr{Inr{u}}
    case 1n Inr{Inl{u}}:
      Inr{Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{2n}}],
        [h, owed, Nat.mul(5n, q_of(m)), g], (pay, (u, Unit{})), {==})}}
    case 1n Inr{Inr{u}}:
      Inr{Inr{u}}
    case 2n+d f:
      Empty.absurd(Fed(5n, owed, q_of(m), h, x, k, wait(1n, 2n+d)), A.false_true(c1))

# Nothing came in, for 11 is full: one tick of waiting less.
def wait_on(+m: Nat, +owed: Nat, +g: Nat, +h: Nat, +x: Nat, +k: Nat, c: Nat, +c1: T.Le(c, 1n), +pay: T.Le(Nat.add(h, 0n), Nat.add(g, owed)), f: Fed(1n, owed, q_of(m), g, x, k, wait(0n, c))) ->
    Fed(5n, owed, q_of(m), h, Nat.add(x, 0n), k, wait(1n, c)):
  %Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x)) : Fed(5n, owed, q_of(m), h, _, k, wait(1n, c))
  waited(m, owed, g, h, x, k, c, c1, pay, f)

def space_new(+x: Nat, +n: Nat, +k: Nat, +j: Nat, c: Nat, +c1: T.Le(c, 1n), r: Room(x, n, k, c)) -> Space(Nat.add(x, Nat.mul(j, 20n)), n, Nat.add(k, j), c, 1n, 1n):
  match c r:
    case c Inl{u}:
      Inl{u}
    case 0n Inr{r2}:
      Inr{Inr{Inl{({==}, {==})}}}
    case 1n Inr{Inl{u}}:
      Empty.absurd(Space(Nat.add(x, Nat.mul(j, 20n)), n, Nat.add(k, j), 1n, 1n, 1n), A.false_true(u))
    case 1n Inr{Inr{+u}}:
      +tj = {(%A.mul_comm(j, 20n) : T.Le(_, Nat.mul(j, 20n))
          A.le_refl(Nat.mul(j, 20n))) : T.Le(Nat.mul(20n, j), Nat.mul(j, 20n))}
      Inr{Inr{Inr{Inl{({==}, ({==}, T.lin(T.Claim{T.Plus{T.K{1000n}, T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{4n}}},
        [T.Claim{T.Plus{T.K{1000n}, T.Times{20n, T.V{0n}}}, T.Plus{T.V{2n}, T.K{4n}}}, T.Claim{T.Times{20n, T.V{1n}}, T.V{3n}}], [k, j, x, Nat.mul(j, 20n)], (u, (tj, Unit{})), {==})))}}}}
    case 2n+d r:
      Empty.absurd(Space(Nat.add(x, Nat.mul(j, 20n)), n, Nat.add(k, j), 2n+d, 1n, 1n), A.false_true(c1))

def never(+a: Nat, +b: Nat, +l: T.Le(a, b), +h: T.Le(1n+b, a)) -> Empty:
  T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}], [a, b], (l, (h, Unit{})), {==}))

def tops_k(+n: Nat, +k: Nat, +c: Nat, t: Tops(n, k, c)) -> T.Le(k, 10n):
  (a, b) = t
  (d, e) = b
  d

def tops_n(+n: Nat, +k: Nat, +c: Nat, t: Tops(n, k, c)) -> T.Le(n, 10n):
  (a, b) = t
  a

def tops_c(+n: Nat, +k: Nat, +c: Nat, t: Tops(n, k, c)) -> T.Le(c, 1n):
  (a, b) = t
  (d, e) = b
  e

# What the feed threw away it could spare: the print is full.
def over_flow(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +x: Nat, +hq: {h == Nat.mul(5n, q_of(m)) : Nat}, +big: T.Le(1181n, x)) -> Flow(m, owed, a, h, Nat.add(x, 0n)):
  %Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x)) : Flow(m, owed, a, h, _)
  %Equal.sym(Nat, h, Nat.mul(5n, q_of(m)), hq) : Flow(m, owed, a, _, x)
  Inr{(%Co.spread(m, x, 5n, 20n) : T.Le(Nat.mul(m, 1281n), _)
    A.mul_le_mul_l(m, 1281n, Nat.add(x, 100n), T.lin(T.Claim{T.K{1281n}, T.Plus{T.V{0n}, T.K{100n}}}, [T.Claim{T.K{1181n}, T.V{0n}}], [x], (big, Unit{}), {==})))}

# And stays full for the ticks to wait.
def over_wait(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +k: Nat, c: Nat, +full: T.Le(10n, k), +lost: T.Le(1n+Nat.add(Nat.mul(5n, q_of(m)), 0n), Nat.add(g, owed)), f: Fed(1n, owed, q_of(m), g, x, k, wait(0n, c))) ->
    T.Le(Nat.add(1176n, Nat.add(5n, Nat.mul(4n, wait(1n, c)))), x):
  match c f:
    case +c Inl{u}:
      Empty.absurd(T.Le(Nat.add(1176n, Nat.add(5n, Nat.mul(4n, wait(1n, c)))), x), never(k, 9n, u, full))
    case 0n Inr{Inl{u}}:
      Empty.absurd(T.Le(1185n, x), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.V{0n}}],
        [Nat.mul(5n, q_of(m)), g, owed], (lost, (u, Unit{})), {==})))
    case 0n Inr{Inr{u}}:
      u
    case 1n+d Inr{Inl{u}}:
      Empty.absurd(T.Le(1181n, x), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}, T.V{0n}}],
        [Nat.mul(5n, q_of(m)), g, owed], (lost, (u, Unit{})), {==})))
    case 1n+d Inr{Inr{u}}:
      u

# h is no more than an item, or 11 is full.
def fed_exact(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat, j: Nat, +h: Nat, +asked: T.Le(owed, Nat.mul(4n, m)), +g5: T.Le(g, Nat.mul(5n, q_of(m))), +c1: T.Le(c, 1n), +f: Fed(1n, owed, q_of(m), g, x, k, wait(0n, c)),
  out: {h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(j, q_of(m))), Nat.add(g, owed)), end: T.Le(1n+h, q_of(m)) | T.Le(10n, Nat.add(k, j))) -> Fed(5n, owed, q_of(m), h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), wait(1n, c)):
  match j out end:
    case +j out Inl{+u}:
      all_small(m, owed, h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), c, asked, under_item(m, owed, h, asked, A.le_trans(h, 1n+h, q_of(m), A.le_succ(h), u)))
    case +j Inl{+z} Inr{u}:
      all_small(m, owed, h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), c, asked, under_item(m, owed, h, asked, (%Equal.sym(Nat, h, 0n, z) : T.Le(_, q_of(m))
        A.zero_le(q_of(m)))))
    case 0n Inr{+pay} Inr{u}:
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : Fed(5n, owed, q_of(m), h, Nat.add(x, 0n), _, wait(1n, c))
      wait_on(m, owed, g, h, x, k, c, c1, pay, f)
    case 1n++i Inr{+pay} Inr{u}:
      all_small(m, owed, h, Nat.add(x, Nat.mul(1n+i, 20n)), Nat.add(k, 1n+i), c, asked, paid_one(m, owed, g, h, i, asked, g5, pay))

def fed_over(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat, j: Nat, +h: Nat, +asked: T.Le(owed, Nat.mul(4n, m)), +one: T.Le(1n, m), +g5: T.Le(g, Nat.mul(5n, q_of(m))), +h5: T.Le(h, Nat.mul(5n, q_of(m))),
  +f: Fed(1n, owed, q_of(m), g, x, k, wait(0n, c)), +hq: {h == Nat.mul(5n, q_of(m)) : Nat}, +lost: T.Le(1n+Nat.add(Nat.mul(5n, q_of(m)), Nat.mul(j, q_of(m))), Nat.add(g, owed)), +shut: T.Le(10n, Nat.add(k, j))) ->
    M.Both(Flow(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(j, 20n))), Fed(5n, owed, q_of(m), h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), wait(1n, c))):
  match j:
    case 0n:
      +kk = {(%A.add_zero(k) : T.Le(10n, _)
          shut) : T.Le(10n, k)}
      +ow = {over_wait(m, owed, g, x, k, c, kk, lost, f) : T.Le(Nat.add(1176n, Nat.add(5n, Nat.mul(4n, wait(1n, c)))), x)}
      +big = {T.lin(T.Claim{T.K{1181n}, T.V{0n}}, [T.Claim{T.Plus{T.K{1176n}, T.Plus{T.K{5n}, T.V{1n}}}, T.V{0n}}], [x, Nat.mul(4n, wait(1n, c))], (ow, Unit{}), {==}) : T.Le(1181n, x)}
      (over_flow(m, owed, Nat.add(Nat.mul(m, x), g), h, x, hq, big), Inr{Inr{(%Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x)) : T.Le(Nat.add(1176n, Nat.add(5n, Nat.mul(4n, wait(1n, c)))), _)
        ow)}})
    case 1n++i:
      +tw = {twenty(m) : T.Le(Nat.mul(20n, m), q_of(m))}
      Empty.absurd(M.Both(Flow(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(1n+i, 20n))), Fed(5n, owed, q_of(m), h, Nat.add(x, Nat.mul(1n+i, 20n)), Nat.add(k, 1n+i), wait(1n, c))),
        T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{0n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{5n, T.V{0n}}}, T.Claim{T.V{3n}, T.Times{4n, T.V{4n}}}, T.Claim{T.Times{20n, T.V{4n}}, T.V{0n}}],
          [q_of(m), Nat.mul(i, q_of(m)), g, owed, m], (lost, (g5, (asked, (tw, Unit{})))), {==})))

def fed_how(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat, +j: Nat, +h: Nat, +one: T.Le(1n, m), +asked: T.Le(owed, Nat.mul(4n, m)), +g5: T.Le(g, Nat.mul(5n, q_of(m))), +t: Tops(n, k, c),
  +f: Fed(1n, owed, q_of(m), g, x, k, wait(0n, c)), +h5: T.Le(h, Nat.mul(5n, q_of(m))), +tt: Tops(n, Nat.add(k, j), c), +sp: Space(Nat.add(x, Nat.mul(j, 20n)), n, Nat.add(k, j), c, 1n, 1n),
  how: (T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(j, q_of(m)))) &
        (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(j, q_of(m))), Nat.add(g, owed))) & (T.Le(1n+h, q_of(m)) | T.Le(10n, Nat.add(k, j))))) |
      ({h == Nat.mul(5n, q_of(m)) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q_of(m)), Nat.mul(j, q_of(m))), Nat.add(g, owed)) & T.Le(10n, Nat.add(k, j))))) ->
    Going(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(j, 20n)), n, Nat.add(k, j), c, 1n, 1n):
  match how:
    case Inl{y}:
      (in, z) = y
      (out, end) = z
      ((h5, Inl{Co.flows(m, owed, 20n, g, x, j, h, in)}), (tt, (fed_exact(m, owed, g, x, n, k, c, j, h, asked, g5, tops_c(n, k, c, t), f, out, end), sp)))
    case Inr{y}:
      (hq, z) = y
      (lost, shut) = z
      +fo = {fed_over(m, owed, g, x, n, k, c, j, h, asked, one, g5, h5, f, hq, lost, shut) :
        M.Both(Flow(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(j, 20n))), Fed(5n, owed, q_of(m), h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), wait(1n, c)))}
      +fl = {M.fst(Flow(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(j, 20n))), Fed(5n, owed, q_of(m), h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), wait(1n, c)), fo) : Flow(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(j, 20n)))}
      +fd = {M.snd(Flow(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(j, 20n))), Fed(5n, owed, q_of(m), h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), wait(1n, c)), fo) : Fed(5n, owed, q_of(m), h, Nat.add(x, Nat.mul(j, 20n)), Nat.add(k, j), wait(1n, c))}
      ((h5, fl), (tt, (fd, sp)))

law sand_fed:
  for +m: Nat
  for +owed: Nat
  for +g: Nat
  for +x: Nat
  for +n: Nat
  for +k: Nat
  for +c: Nat
  for +j: Nat
  for +h: Nat
  for +one: T.Le(1n, m)
  for +asked: T.Le(owed, Nat.mul(4n, m))
  for +rest: Rest(m, owed, g, x, n, k, c)
  for +top: T.Le(Nat.add(k, j), 10n)
  for came: Arr.Arrival(g, owed, q_of(m), j, h, T.Le(10n, Nat.add(k, j)))
  Going(m, owed, Nat.add(Nat.mul(m, x), g), h, Nat.add(x, Nat.mul(j, 20n)), n, Nat.add(k, j), c, 1n, 1n)

def rest_top(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat, r: Rest(m, owed, g, x, n, k, c)) -> T.Le(g, Nat.mul(5n, q_of(m))):
  (a, r1) = r
  a

def rest_tops(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat, r: Rest(m, owed, g, x, n, k, c)) -> Tops(n, k, c):
  (a, r1) = r
  (t, r2) = r1
  t

def rest_fed(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat, r: Rest(m, owed, g, x, n, k, c)) -> Fed(1n, owed, q_of(m), g, x, k, wait(0n, c)):
  (a, r1) = r
  (t, r2) = r1
  (f, s) = r2
  f

def rest_room(+m: Nat, +owed: Nat, +g: Nat, +x: Nat, +n: Nat, +k: Nat, +c: Nat, r: Rest(m, owed, g, x, n, k, c)) -> Room(x, n, k, c):
  (a, r1) = r
  (t, r2) = r1
  (f, s) = r2
  s

def sand_fed(m, owed, g, x, n, k, c, j, h, one, asked, rest, top, came):
  (+h5, how) = came
  +t = {rest_tops(m, owed, g, x, n, k, c, rest) : Tops(n, k, c)}
  fed_how(m, owed, g, x, n, k, c, j, h, one, asked, rest_top(m, owed, g, x, n, k, c, rest), t, rest_fed(m, owed, g, x, n, k, c, rest), h5,
    (tops_n(n, k, c, t), (top, tops_c(n, k, c, t))), space_new(x, n, k, j, c, tops_c(n, k, c, t), rest_room(m, owed, g, x, n, k, c, rest)), how)

# ---- The updates ----

# 11 has another tick to wait.
def later_fed(+owed: Nat, +q: Nat, +h: Nat, +y: Nat, +k: Nat, f: Fed(5n, owed, q, h, y, k, wait(1n, 0n))) -> Fed(5n, owed, q, h, y, k, wait(0n, 1n)):
  f

def later_space(+y: Nat, +n: Nat, +k: Nat, u: Nat, +u1: T.Le(u, 1n), s: Space(y, n, k, 0n, u, 1n)) -> Space(y, n, k, 1n, u, 0n):
  match u s:
    case u Inl{a}:
      Inl{a}
    case 0n Inr{Inl{a}}:
      Empty.absurd(Space(y, n, k, 1n, 0n, 0n), A.false_true(a))
    case 0n Inr{Inr{Inl{a}}}:
      (b, c) = a
      Empty.absurd(Space(y, n, k, 1n, 0n, 0n), A.false_true(b))
    case 0n Inr{Inr{Inr{Inl{a}}}}:
      (b, c) = a
      Empty.absurd(Space(y, n, k, 1n, 0n, 0n), A.false_true(b))
    case 0n Inr{Inr{Inr{Inr{a}}}}:
      Inr{Inr{Inr{Inr{a}}}}
    case 1n+w Inr{s2}:
      Inr{Inr{Inl{(A.zero_le(w), {==})}}}

def sand_waits(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +u: Nat, +u1: T.Le(u, 1n), g: Going(m, owed, a, h, y, n, k, 0n, u, 1n)) ->
    Going(m, owed, a, h, y, n, k, 1n, u, 0n):
  (top, r1) = g
  (+t, r2) = r1
  (f, s) = r2
  (top, ((tops_n(n, k, 0n, t), (tops_k(n, k, 0n, t), {==})), (later_fed(owed, q_of(m), h, y, k, f), later_space(y, n, k, u, u1, s))))

# In the first tick there is no power yet: 11 does not even count.
def sand_cold(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +u: Nat, +few: T.Le(k, 9n), g: Going(m, owed, a, h, y, n, k, 0n, u, 1n)) ->
    Going(m, owed, a, h, y, n, k, 0n, u, 0n):
  (top, r1) = g
  (+t, r2) = r1
  (top, (t, (Inl{few}, Inr{Inl{{==}}})))

# 11 sends one to 2.
def sand_sent(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat, +open: T.Le(n, 9n), g: Going(m, owed, a, h, y, n, 1n+k, c, u, v)) ->
    Going(m, owed, a, h, y, 1n+n, k, 0n, u, 0n):
  (top, r1) = g
  (+t, r2) = r1
  +kt = {tops_k(n, 1n+k, c, t) : T.Le(1n+k, 10n)}
  (top, ((open, (A.le_trans(k, 1n+k, 10n, A.le_succ(k), kt), {==})), (Inl{kt}, Inr{Inl{{==}}})))

# 11 is empty.
def sand_empty(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +c: Nat, +u: Nat, +v: Nat, g: Going(m, owed, a, h, y, n, 0n, c, u, v)) ->
    Going(m, owed, a, h, y, n, 0n, 0n, u, 0n):
  (top, r1) = g
  (+t, r2) = r1
  (top, ((tops_n(n, 0n, c, t), ({==}, {==})), (Inl{{==}}, Inr{Inl{{==}}})))

# 2 takes none: it is full, and so are the smelters.
def full_fed(+owed: Nat, +q: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +full: T.Le(10n, n), +c1: T.Le(1n, c), +more: T.Le(10n, k), s: Space(y, n, k, c, u, 1n)) -> T.Le(1189n, y):
  match s:
    case Inl{a}:
      Empty.absurd(T.Le(1189n, y), never(n, 9n, a, full))
    case Inr{Inl{a}}:
      Empty.absurd(T.Le(1189n, y), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{0n}}], [c], (a, Unit{}), {==})))
    case Inr{Inr{Inl{a}}}:
      (b, d) = a
      Empty.absurd(T.Le(1189n, y), T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, T.Claim{T.K{1n}, T.V{0n}}], [c], (d, (c1, Unit{})), {==})))
    case Inr{Inr{Inr{Inl{a}}}}:
      (b, d) = a
      (e, f) = d
      T.lin(T.Claim{T.K{1189n}, T.V{0n}}, [T.Claim{T.Plus{T.K{1000n}, T.Times{20n, T.V{1n}}}, T.Plus{T.V{0n}, T.K{4n}}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}],
        [y, k], (f, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, Unit{}))))))))))))))))))))), {==})
    case Inr{Inr{Inr{Inr{a}}}}:
      T.lin(T.Claim{T.K{1189n}, T.V{0n}}, [T.Claim{T.Plus{T.K{1000n}, T.Times{20n, T.V{1n}}}, T.V{0n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{1n}}],
        [y, k], (a, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, (more, Unit{}))))))))))))))))))))), {==})

def refused_fed(b: Bool, +owed: Nat, +q: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +full: T.Le(10n, n), +c1: T.Le(1n, c), +s: Space(y, n, k, c, u, 1n), +e: {Nat.is_le(k, 9n) == b : Bool}) -> Fed(5n, owed, q, h, y, k, 2n):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      Inr{Inr{full_fed(owed, q, h, y, n, k, c, u, full, c1, A.succ_le_of_lt(9n, k, A.lt_of_le_false(k, 9n, e)), s)}}

def sand_refused(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +full: T.Le(10n, n), +c1: T.Le(1n, c), g: Going(m, owed, a, h, y, n, k, c, u, 1n)) ->
    Going(m, owed, a, h, y, n, k, 0n, u, 0n):
  (top, r1) = g
  (+t, r2) = r1
  (f, s) = r2
  (top, ((tops_n(n, k, c, t), (tops_k(n, k, c, t), {==})), (refused_fed(Nat.is_le(k, 9n), owed, q_of(m), h, y, n, k, c, u, full, c1, s, {==}), Inr{Inl{{==}}})))

# 2 gives one to a smelter.
def sand_out(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat, g: Going(m, owed, a, h, y, 1n+n, k, c, u, v)) ->
    Going(m, owed, a, h, y, n, k, c, 0n, v):
  (top, r1) = g
  (+t, r2) = r1
  (f, s) = r2
  +nt = {tops_n(1n+n, k, c, t) : T.Le(1n+n, 10n)}
  (top, ((A.le_trans(n, 1n+n, 10n, A.le_succ(n), nt), (tops_k(1n+n, k, c, t), tops_c(1n+n, k, c, t))), (f, Inl{nt})))

# 2 is empty.
def sand_none(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat, g: Going(m, owed, a, h, y, 0n, k, c, u, v)) ->
    Going(m, owed, a, h, y, 0n, k, c, 0n, v):
  (top, r1) = g
  (+t, r2) = r1
  (f, s) = r2
  (top, (t, (f, Inl{{==}})))

# No smelter takes one: they hold 40.
def stuck_space(b: Bool, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +v: Nat, +much: T.Le(Nat.mul(20n, Nat.add(40n, Nat.add(n, k))), y), +e: {Nat.is_le(n, 9n) == b : Bool}) -> Space(y, n, k, c, 0n, v):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      +n10 = {A.succ_le_of_lt(9n, n, A.lt_of_le_false(n, 9n, e)) : T.Le(10n, n)}
      +t = {A.mul_le_mul_l(20n, 10n, n, n10) : T.Le(200n, Nat.mul(20n, n))}
      Inr{Inr{Inr{Inr{T.lin(T.Claim{T.Plus{T.K{1000n}, T.Times{20n, T.V{0n}}}, T.V{1n}}, [T.Claim{T.K{200n}, T.Times{20n, T.V{2n}}}, T.Claim{T.Times{20n, T.Plus{T.K{40n}, T.Plus{T.V{2n}, T.V{0n}}}}, T.V{1n}}],
        [k, y, n], (t, (much, Unit{})), {==})}}}}

def sand_stuck(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat, +much: T.Le(Nat.mul(20n, Nat.add(40n, Nat.add(n, k))), y), g: Going(m, owed, a, h, y, n, k, c, u, v)) ->
    Going(m, owed, a, h, y, n, k, c, 0n, v):
  (top, r1) = g
  (+t, r2) = r1
  (f, s) = r2
  (top, (t, (f, stuck_space(Nat.is_le(n, 9n), y, n, k, c, v, much, {==}))))

# ---- y may grow, and the end of the tick ----

def fed_grows(+z: Nat, +owed: Nat, +q: Nat, +h: Nat, +y: Nat, +y2: Nat, +k: Nat, +w: Nat, +le: T.Le(y, y2), f: Fed(z, owed, q, h, y, k, w)) -> Fed(z, owed, q, h, y2, k, w):
  match f:
    case Inl{a}:
      Inl{a}
    case Inr{Inl{a}}:
      Inr{Inl{a}}
    case Inr{Inr{a}}:
      Inr{Inr{A.le_trans(Nat.add(1176n, Nat.add(z, Nat.mul(4n, w))), y, y2, a, le)}}

def space_grows(+y: Nat, +y2: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat, +le: T.Le(y, y2), s: Space(y, n, k, c, u, v)) -> Space(y2, n, k, c, u, v):
  match s:
    case Inl{a}:
      Inl{a}
    case Inr{Inl{a}}:
      Inr{Inl{a}}
    case Inr{Inr{Inl{a}}}:
      Inr{Inr{Inl{a}}}
    case Inr{Inr{Inr{Inl{a}}}}:
      (b, d) = a
      (e, f) = d
      Inr{Inr{Inr{Inl{(b, (e, A.le_trans(Nat.add(1000n, Nat.mul(20n, k)), Nat.add(y, 4n), Nat.add(y2, 4n), f, A.add_le_add_r(y, y2, 4n, le))))}}}}
    case Inr{Inr{Inr{Inr{a}}}}:
      Inr{Inr{Inr{Inr{A.le_trans(Nat.add(1000n, Nat.mul(20n, k)), y, y2, a, le)}}}}

def flow_grows(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +mz: T.Le(Nat.mul(m, y), Nat.mul(m, y2)), f: Flow(m, owed, a, h, y)) -> Flow(m, owed, a, h, y2):
  match f:
    case Inl{u}:
      Inl{A.le_trans(Nat.add(a, owed), Nat.add(Nat.mul(m, y), h), Nat.add(Nat.mul(m, y2), h), u, A.add_le_add_r(Nat.mul(m, y), Nat.mul(m, y2), h, mz))}
    case Inr{u}:
      Inr{A.le_trans(Nat.mul(m, 1281n), Nat.add(Nat.mul(m, y), h), Nat.add(Nat.mul(m, y2), h), u, A.add_le_add_r(Nat.mul(m, y), Nat.mul(m, y2), h, mz))}

def sand_grows(+m: Nat, +owed: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +n: Nat, +k: Nat, +c: Nat, +u: Nat, +v: Nat, +le: T.Le(y, y2), g: Going(m, owed, a, h, y, n, k, c, u, v)) ->
    Going(m, owed, a, h, y2, n, k, c, u, v):
  (top, r1) = g
  (h5, fl) = top
  (t, r2) = r1
  (f, s) = r2
  ((h5, flow_grows(m, owed, a, h, y, y2, A.mul_le_mul_l(m, y, y2, le), fl)), (t, (fed_grows(5n, owed, q_of(m), h, y, y2, k, wait(v, c), le, f), space_grows(y, y2, n, k, c, u, v, le, s))))

def fed_end(+owed: Nat, +q: Nat, +h: Nat, +y: Nat, +x: Nat, +w: Nat, +k: Nat, +c: Nat, +few: T.Le(w, 4n), +le: T.Le(y, Nat.add(x, w)), f: Fed(5n, owed, q, h, y, k, c)) -> Fed(1n, owed, q, h, x, k, c):
  match f:
    case Inl{a}:
      Inl{a}
    case Inr{Inl{a}}:
      Inr{Inl{a}}
    case Inr{Inr{a}}:
      Inr{Inr{T.lin(T.Claim{T.Plus{T.K{1176n}, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, [T.Claim{T.Plus{T.K{1176n}, T.Plus{T.K{5n}, T.V{0n}}}, T.V{2n}}, T.Claim{T.V{3n}, T.K{4n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}],
        [Nat.mul(4n, c), x, y, w], (a, (few, (le, Unit{}))), {==})}}

def room_end(+y: Nat, +x: Nat, +w: Nat, +n: Nat, +k: Nat, +c: Nat, +few: T.Le(w, 4n), +le: T.Le(y, Nat.add(x, w)), s: Space(y, n, k, c, 0n, 0n)) -> Room(x, n, k, c):
  match s:
    case Inl{a}:
      Inl{a}
    case Inr{Inl{a}}:
      Inr{Inl{(%A.add_zero(c) : T.Le(_, 0n)
        a)}}
    case Inr{Inr{Inl{a}}}:
      (b, d) = a
      Empty.absurd(Room(x, n, k, c), A.false_true(b))
    case Inr{Inr{Inr{Inl{a}}}}:
      (b, d) = a
      (e, f) = d
      Empty.absurd(Room(x, n, k, c), A.false_true(e))
    case Inr{Inr{Inr{Inr{a}}}}:
      Inr{Inr{T.lin(T.Claim{T.Plus{T.K{1000n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{4n}}}, [T.Claim{T.Plus{T.K{1000n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.K{4n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}],
        [Nat.mul(20n, k), x, y, w], (a, (few, (le, Unit{}))), {==})}}

law sand_ends:
  for +m: Nat
  for +owed: Nat
  for +a: Nat
  for +h: Nat
  for +y: Nat
  for +x: Nat
  for +w: Nat
  for +n: Nat
  for +k: Nat
  for +c: Nat
  for +one: T.Le(1n, m)
  for +few: T.Le(w, 4n)
  for +le: T.Le(y, Nat.add(x, w))
  for g: Going(m, owed, a, h, y, n, k, c, 0n, 0n)
  Rest(m, owed, h, x, n, k, c) & Co.Line(m, owed, 1276n, a, h, x, w)

def sand_ends(m, owed, a, h, y, x, w, n, k, c, one, few, le, g):
  (top, r1) = g
  (+h5, fl) = top
  (t, r2) = r1
  (f, s) = r2
  ((h5, (t, (fed_end(owed, q_of(m), h, y, x, w, k, wait(0n, c), few, le, f), room_end(y, x, w, n, k, c, few, le, s)))),
    Co.line_go(m, owed, 1276n, a, h, y, x, w, one, few, le, fl))

# A print that holds little of the item is far from full.
def sand_start(+m: Nat, +owed: Nat, +x: Nat) -> Rest(m, owed, 0n, x, 0n, 0n, 0n):
  (A.zero_le(Nat.mul(5n, q_of(m))), (({==}, ({==}, {==})), (Inl{{==}}, Inl{{==}})))
