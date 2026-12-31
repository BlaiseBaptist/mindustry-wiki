import Base
import ./Arith.bend as A
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidSums.bend as F
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidTick.bend as Tk
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# From one evening to the next for the two makers of FluidDuo: the state, what is true
# of it, and its balance. Written by explore/fluids/proof/pre.py from duoday.src.

type St is Data:
  St{a: Nat, b: Nat, p: U32, q: U32, r: P.Ride, low: U32, n4: Nat, n5: Nat, tl: Du.Tail}

# left, lefu: the ticks the crafts still take. n: the crafts done. row: the deadlines.
type Gh is Data:
  Gh{left: Nat, lefu: Nat, n: Nat, row: F.Row}

def state(+z: C.Brew, x: St, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case St{+a, +b, +p, +q, +r, +low, +n4, +n5, +tl}:
      G.State{Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5), 0n <> 1n <> Du.list(tl), [l], clock, warm, False{}}

# In the first tick nothing was asked for before.
def Cold(w: Bool, +base: Nat) -> Data:
  match w:
    case True{}:
      Unit
    case False{}:
      {base == 0n : Nat}

# The parts of what is true, each by itself.
def Sums(+z: C.Brew, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +n: Nat, +row: F.Row) -> Data:
  M.Both(M.Both(S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), S.Here(Nat.mul(C.span(z), k), base, Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))), g)), S.Enter(l, k, Nat.mul(C.span(z), k), base, S.on(row, Nat.add(Nat.add(a, b), n)), E))

def Road(+z: C.Brew, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +n: Nat, +row: F.Row) -> Data:
  M.Both(M.Both(S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), P.Rides(o1, v, r, row, low))

def Ovens(+z: C.Brew, +w: Bool, +l: Nat, +base: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +n: Nat, +row: F.Row) -> Data:
  M.Both(M.Both(M.Both(S.Short(C.span(z), left, lefu), M.Both(C.Wound(z, left, p), C.Wound(z, lefu, q))), M.Both(T.Le(a, 10n), T.Le(b, 10n))), M.Both(M.Both(Cold(w, base), T.Le(l, 5n)), Du.Awake(tl, P.nap1(r, n4))))

def Good(+z: C.Brew, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +w: Bool, x: St, y: Gh) -> Data:
  match x y:
    case St{+a, +b, +p, +q, +r, +low, +n4, +n5, +tl} Gh{+left, +lefu, +n, +row}:
      M.Both(Sums(z, o1, v, E, h, k, g, l, base, a, b, p, q, r, low, n4, tl, left, lefu, n, row), M.Both(Road(z, o1, v, E, h, k, base, a, b, p, q, r, low, n4, tl, left, lefu, n, row), Ovens(z, w, l, base, a, b, p, q, r, low, n4, tl, left, lefu, n, row)))

# ---- After the feed: what waits is cut to five ----

def Cut(+k: Nat, +qq: Nat, +base: Nat, +on: Nat, +E: Nat, +l: Nat, +new: Nat) -> Type:
  &lv:Nat -> {Nat.min(l, 5n) == lv : Nat} & M.Both(M.Both(S.Here(qq, base, Nat.add(lv, on), Tk.kept(Nat.is_le(5n, lv), new)), S.Enter(lv, k, qq, base, on, E)), T.Le(lv, 5n))

def cut(l: Nat, +k: Nat, +qq: Nat, +base: Nat, +on: Nat, +E: Nat, +h: Nat, +new: Nat, +sz: S.Sizes(k, qq, E, h), +here: S.Here(qq, base, Nat.add(l, on), new), +en: S.Enter(l, k, qq, base, on, E)) -> Cut(k, qq, base, on, E, l, new):
  match l:
    case 0n:
      (0n, ({==}, ((here, en), {==})))
    case 1n:
      (1n, ({==}, ((here, en), {==})))
    case 2n:
      (2n, ({==}, ((here, en), {==})))
    case 3n:
      (3n, ({==}, ((here, en), {==})))
    case 4n:
      (4n, ({==}, ((here, en), {==})))
    case 5n++i:
      (5n, (Tk.cap_five(i), ((S.here_five(k, qq, base, on, E, h, sz, en), en), {==})))

def owed_least(+g: Nat, +x: Nat, +o: Nat) -> T.Le(Nat.add(g, x), Nat.add(Nat.add(g, x), o)):
  A.le_add_r(Nat.add(g, x), o)

def owed_few(+g: Nat, +x: Nat, +k: Nat, +qq: Nat, +hg: T.Le(g, qq), +hx: T.Le(x, Nat.mul(2n, k)), +hk: T.Le(Nat.mul(20n, k), qq)) -> T.Le(Nat.add(g, x), Nat.mul(2n, qq)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.Times{2n, T.V{3n}}}, T.Claim{T.Times{20n, T.V{3n}}, T.V{2n}}], [g, x, qq, k], (hg, (hx, (hk, Unit{}))), {==})

# ---- The makers' turns ----

def part_le(+s: Nat, +a2: Nat, +a: Nat, +e: {Nat.add(s, a2) == a : Nat}) -> T.Le(a2, a):
  %e : T.Le(a2, _)
  A.le_add_l(s, a2)

# What is made was in the makers: together it is the same.
def same_tot(+a: Nat, +b: Nat, +n: Nat, +a2: Nat, +b2: Nat, +s: Nat, +u: Nat, +ea: {Nat.add(s, a2) == a : Nat}, +eb: {Nat.add(u, b2) == b : Nat}) -> {Nat.add(Nat.add(a2, b2), Nat.add(s, Nat.add(u, n))) == Nat.add(Nat.add(a, b), n) : Nat}:
  %ea : {Nat.add(Nat.add(a2, b2), Nat.add(s, Nat.add(u, n))) == Nat.add(Nat.add(_, b), n) : Nat}
  %eb : {Nat.add(Nat.add(a2, b2), Nat.add(s, Nat.add(u, n))) == Nat.add(Nat.add(Nat.add(s, a2), _), n) : Nat}
  A.le_antisym(Nat.add(Nat.add(a2, b2), Nat.add(s, Nat.add(u, n))), Nat.add(Nat.add(Nat.add(s, a2), Nat.add(u, b2)), n),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Plus{T.V{3n}, T.V{1n}}}, T.V{4n}}}, [], [a2, b2, s, u, n], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}}}, [], [s, a2, u, b2, n], Unit{}, {==}))

def on_most(row: F.Row, +t: Nat) -> T.Le(S.on(row, t), Nat.add(3n, t)):
  match row:
    case F.W0{}:
      A.le_add_l(3n, t)
    case F.W1{e}:
      A.le_add_l(2n, t)
    case F.W2{e, f}:
      A.le_add_l(1n, t)
    case F.W3{e, f, i}:
      A.le_refl(t)

# One maker is empty: at most 20 items are on site.
def few_go(+row: F.Row, +a: Nat, +b: Nat, +n: Nat, +l: Nat, +s: Nat, +u: Nat, +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +six: T.Le(l, 6n), none: {a == 0n : Nat} | {b == 0n : Nat}) -> T.Le(Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))), Nat.add(20n, Nat.add(s, Nat.add(u, n)))):
  match none:
    case Inl{e}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{20n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{0n}, T.K{6n}}, T.Claim{T.V{1n}, T.Plus{T.K{3n}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{4n}}}}, T.Claim{T.V{5n}, T.K{0n}}, T.Claim{T.V{6n}, T.K{10n}}], [l, S.on(row, Nat.add(Nat.add(a, b), n)), s, u, n, a, b], (six, (on_most(row, Nat.add(Nat.add(a, b), n)), (A.le_of_eq(a, 0n, e), (lb, Unit{})))), {==})
    case Inr{e}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{20n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{0n}, T.K{6n}}, T.Claim{T.V{1n}, T.Plus{T.K{3n}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{4n}}}}, T.Claim{T.V{6n}, T.K{0n}}, T.Claim{T.V{5n}, T.K{10n}}], [l, S.on(row, Nat.add(Nat.add(a, b), n)), s, u, n, a, b], (six, (on_most(row, Nat.add(Nat.add(a, b), n)), (A.le_of_eq(b, 0n, e), (la, Unit{})))), {==})

def few_here(+row: F.Row, +a: Nat, +b: Nat, +n: Nat, +l: Nat, +all: Nat, +s: Nat, +u: Nat, +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +six: T.Le(l, 6n), +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}, none: {a == 0n : Nat} | {b == 0n : Nat}) -> T.Le(all, Nat.add(20n, Nat.add(s, Nat.add(u, n)))):
  %cnt : T.Le(_, Nat.add(20n, Nat.add(s, Nat.add(u, n))))
  few_go(row, a, b, n, l, s, u, la, lb, six, none)

def here_more(+qq: Nat, +base: Nat, +all: Nat, +al2: Nat, +g: Nat, +o: T.Le(all, al2), +here: S.Here(qq, base, all, g)) -> S.Here(qq, base, al2, g):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [base, Nat.mul(al2, qq), g, Nat.mul(all, qq)], (here, (A.mul_le_mul_r(all, al2, qq, o), Unit{})), {==})

def near_cold(+w: Bool, +e: {w == False{} : Bool}, +k: Nat, +c: Nat, +base: Nat, +x: Nat, +n2: Nat, +left2: Nat, +lefu2: Nat, +cold: Cold(w, base), +hx: T.Le(x, Nat.mul(2n, k)), +hk: T.Le(Nat.mul(20n, k), Nat.mul(c, k)), +sh: S.Short(c, left2, lefu2)) ->
    S.Near(k, Nat.mul(c, k), Nat.add(base, x), n2, left2, lefu2):
  %Equal.sym(Nat, base, 0n, (%e : Cold(_, base); cold)) : S.Near(k, Nat.mul(c, k), Nat.add(_, x), n2, left2, lefu2)
  S.near_first(k, c, Nat.mul(c, k), x, n2, left2, lefu2, {==}, hx, hk, sh)

law near_day:
  for +w: Bool
  for +k: Nat
  for +c: Nat
  for +base: Nat
  for +x: Nat
  for +n: Nat
  for +a: Nat
  for +b: Nat
  for +left: Nat
  for +lefu: Nat
  for +left2: Nat
  for +lefu2: Nat
  for +s: Nat
  for +u: Nat
  for +l: Nat
  for +all: Nat
  for +g: Nat
  for +row: F.Row
  for +la: T.Le(a, 10n)
  for +lb: T.Le(b, 10n)
  for +six: T.Le(l, 6n)
  for +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}
  for +hg: T.Le(g, Nat.mul(2n, Nat.mul(c, k)))
  for +hx: T.Le(x, Nat.mul(2n, k))
  for +hk: T.Le(Nat.mul(20n, k), Nat.mul(c, k))
  for +sh: S.Short(c, left2, lefu2)
  for +cold: Cold(w, base)
  for +j: S.Near(k, Nat.mul(c, k), base, n, left, lefu)
  for +here: S.Here(Nat.mul(c, k), Nat.add(base, x), all, g)
  for ua: S.Used(w, c, a, left, left2, s)
  for ub: S.Used(w, c, b, lefu, lefu2, u)
  S.Near(k, Nat.mul(c, k), Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2)

def near_day(w, k, c, base, x, n, a, b, left, lefu, left2, lefu2, s, u, l, all, g, row, la, lb, six, cnt, hg, hx, hk, sh, cold, j, here, ua, ub):
  match ua ub:
    case Inl{oa} Inl{ob}:
      S.near_both(k, c, Nat.mul(c, k), base, x, n, left, lefu, left2, lefu2, s, u, {==}, hx, oa, ob, j)
    case Inr{Inl{e}} ub:
      S.near_few(k, c, Nat.mul(c, k), Nat.add(base, x), Nat.add(s, Nat.add(u, n)), 20n, g, left2, lefu2, {==}, {==}, hg, sh, here_more(Nat.mul(c, k), Nat.add(base, x), all, Nat.add(20n, Nat.add(s, Nat.add(u, n))), g, few_here(row, a, b, n, l, all, s, u, la, lb, six, cnt, Inl{e}), here))
    case Inr{Inr{e}} ub:
      near_cold(w, e, k, c, base, x, Nat.add(s, Nat.add(u, n)), left2, lefu2, cold, hx, hk, sh)
    case Inl{oa} Inr{Inl{e}}:
      S.near_few(k, c, Nat.mul(c, k), Nat.add(base, x), Nat.add(s, Nat.add(u, n)), 20n, g, left2, lefu2, {==}, {==}, hg, sh, here_more(Nat.mul(c, k), Nat.add(base, x), all, Nat.add(20n, Nat.add(s, Nat.add(u, n))), g, few_here(row, a, b, n, l, all, s, u, la, lb, six, cnt, Inr{e}), here))
    case Inl{oa} Inr{Inr{e}}:
      near_cold(w, e, k, c, base, x, Nat.add(s, Nat.add(u, n)), left2, lefu2, cold, hx, hk, sh)
