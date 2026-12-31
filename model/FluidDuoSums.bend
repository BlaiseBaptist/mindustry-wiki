import Base
import ./Arith.bend as A
import ./FluidClock.bend as C
import ./FluidDuo.bend as Du
import ./Machine.bend as M
import ./Timing.bend as T

# The balance of two makers behind an overflow gate, in units: k is a tick of work,
# c ticks make a craft. Written by explore/fluids/proof/pre.py from duosums.src.
#
# base: what was asked for. n: the crafts done. a, b: the items in the makers, l: those
# that wait. left, lefu: the ticks the two crafts still take. g: what the supply owes.

# Never more than 23 crafts behind.
def Near(+k: Nat, +c: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat) -> Data:
  T.Le(Nat.add(base, Nat.add(Nat.mul(left, k), Nat.mul(lefu, k))), Nat.add(Nat.mul(n, Nat.mul(c, k)), Nat.mul(23n, Nat.mul(c, k))))

# What was asked for is made, here, or owed.
def Here(+k: Nat, +c: Nat, +base: Nat, +n: Nat, +a: Nat, +b: Nat, +l: Nat, +g: Nat) -> Data:
  T.Le(base, Nat.add(Nat.add(Nat.mul(n, Nat.mul(c, k)), Nat.add(Nat.mul(a, Nat.mul(c, k)), Nat.add(Nat.mul(b, Nat.mul(c, k)), Nat.mul(l, Nat.mul(c, k))))), g))

def Short(+c: Nat, +left: Nat, +lefu: Nat) -> Data:
  M.Both(T.Le(left, c), T.Le(lefu, c))

# ---- The feed ----

def three_in(+a: Nat, +b: Nat, +l: Nat, +c: Nat, +k: Nat) -> {Nat.mul(Nat.add(Nat.add(a, b), l), Nat.mul(c, k)) == Nat.add(Nat.add(Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k))), Nat.mul(l, Nat.mul(c, k))) : Nat}:
  %A.add_mul(a, b, Nat.mul(c, k)) : {Nat.mul(Nat.add(Nat.add(a, b), l), Nat.mul(c, k)) == Nat.add(_, Nat.mul(l, Nat.mul(c, k))) : Nat}
  A.add_mul(Nat.add(a, b), l, Nat.mul(c, k))

law here_fed:
  for +k: Nat
  for +c: Nat
  for +base: Nat
  for +n: Nat
  for +a: Nat
  for +b: Nat
  for +l: Nat
  for +g: Nat
  for +o: Nat
  for +x: Nat
  for +new: Nat
  for +a2: Nat
  for +b2: Nat
  for +l2: Nat
  for +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(o, Nat.mul(c, k))))
  for +same: {Nat.add(Nat.add(a2, b2), l2) == Nat.add(Nat.add(a, b), Nat.add(o, l)) : Nat}
  for +h: Here(k, c, base, n, a, b, l, g)
  Here(k, c, Nat.add(base, x), n, a2, b2, l2, new)

def here_fed(k, c, base, n, a, b, l, g, o, x, new, a2, b2, l2, owe, same, h):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.V{10n}}}, T.Claim{T.Plus{T.V{10n}, T.V{1n}}, T.Plus{T.V{6n}, T.V{11n}}}, T.Claim{T.Plus{T.Plus{T.V{7n}, T.V{8n}}, T.V{12n}}, T.V{13n}}, T.Claim{T.Plus{T.V{11n}, T.V{9n}}, T.V{12n}}, T.Claim{T.V{13n}, T.V{14n}}, T.Claim{T.V{14n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}], [base, x, Nat.mul(n, Nat.mul(c, k)), Nat.mul(a2, Nat.mul(c, k)), Nat.mul(b2, Nat.mul(c, k)), Nat.mul(l2, Nat.mul(c, k)), new, Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k)), Nat.mul(l, Nat.mul(c, k)), g, Nat.mul(o, Nat.mul(c, k)), Nat.mul(Nat.add(o, l), Nat.mul(c, k)), Nat.mul(Nat.add(Nat.add(a, b), Nat.add(o, l)), Nat.mul(c, k)), Nat.mul(Nat.add(Nat.add(a2, b2), l2), Nat.mul(c, k))], (h, (owe, (A.le_of_eq(Nat.add(Nat.add(Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k))), Nat.mul(Nat.add(o, l), Nat.mul(c, k))), Nat.mul(Nat.add(Nat.add(a, b), Nat.add(o, l)), Nat.mul(c, k)), Equal.sym(Nat, Nat.mul(Nat.add(Nat.add(a, b), Nat.add(o, l)), Nat.mul(c, k)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k))), Nat.mul(Nat.add(o, l), Nat.mul(c, k))), three_in(a, b, Nat.add(o, l), c, k))), (A.le_of_eq(Nat.add(Nat.mul(o, Nat.mul(c, k)), Nat.mul(l, Nat.mul(c, k))), Nat.mul(Nat.add(o, l), Nat.mul(c, k)), Equal.sym(Nat, Nat.mul(Nat.add(o, l), Nat.mul(c, k)), Nat.add(Nat.mul(o, Nat.mul(c, k)), Nat.mul(l, Nat.mul(c, k))), A.add_mul(o, l, Nat.mul(c, k)))), (A.mul_le_mul_r(Nat.add(Nat.add(a, b), Nat.add(o, l)), Nat.add(Nat.add(a2, b2), l2), Nat.mul(c, k), A.le_of_eq(Nat.add(Nat.add(a, b), Nat.add(o, l)), Nat.add(Nat.add(a2, b2), l2), Equal.sym(Nat, Nat.add(Nat.add(a2, b2), l2), Nat.add(Nat.add(a, b), Nat.add(o, l)), same))), (A.le_of_eq(Nat.mul(Nat.add(Nat.add(a2, b2), l2), Nat.mul(c, k)), Nat.add(Nat.add(Nat.mul(a2, Nat.mul(c, k)), Nat.mul(b2, Nat.mul(c, k))), Nat.mul(l2, Nat.mul(c, k))), three_in(a2, b2, l2, c, k)), Unit{})))))), {==})

# When five wait both makers are full, so nothing needs to be owed.
law here_full:
  for +k: Nat
  for +c: Nat
  for +base: Nat
  for +n: Nat
  for +x: Nat
  for +left: Nat
  for +lefu: Nat
  for +hx: T.Le(x, Nat.mul(2n, k))
  for +hc: T.Le(k, Nat.mul(c, k))
  for +j: Near(k, c, base, n, left, lefu)
  Here(k, c, Nat.add(base, x), n, 10n, 10n, 5n, 0n)

def here_full(k, c, base, n, x, left, lefu, hx, hc, j):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Times{10n, T.V{3n}}, T.Plus{T.Times{10n, T.V{3n}}, T.Times{5n, T.V{3n}}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{2n}, T.Times{23n, T.V{3n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{6n}}}, T.Claim{T.V{6n}, T.V{3n}}, T.Claim{T.V{6n}, T.V{3n}}], [base, x, Nat.mul(n, Nat.mul(c, k)), Nat.mul(c, k), Nat.mul(left, k), Nat.mul(lefu, k), k], (j, (hx, (hc, (hc, Unit{})))), {==})

# ---- The makers' turns ----

# A maker had its turn: s crafts done, so many items and ticks left.
def Paid(+c: Nat, +a: Nat, +left: Nat, +a2: Nat, +left2: Nat, +s: Nat) -> Data:
  M.Both({Nat.add(s, a2) == a : Nat}, T.Le(left2, c))

# It worked a tick, or had no item, or no power.
def Used(+w: Bool, +c: Nat, +a: Nat, +left: Nat, +left2: Nat, +s: Nat) -> Type:
  T.Le(1n+left2, Nat.add(left, Nat.mul(s, c))) | ({a == 0n : Nat} | {w == False{} : Bool})

def split(+s: Nat, +a2: Nat, +a: Nat, +m: Nat, +e: {Nat.add(s, a2) == a : Nat}) -> T.Le(Nat.mul(a, m), Nat.add(Nat.mul(s, m), Nat.mul(a2, m))):
  %e : T.Le(Nat.mul(_, m), Nat.add(Nat.mul(s, m), Nat.mul(a2, m)))
  A.le_of_eq(Nat.mul(Nat.add(s, a2), m), Nat.add(Nat.mul(s, m), Nat.mul(a2, m)), A.add_mul(s, a2, m))

def made(+s: Nat, +u: Nat, +n: Nat, +c: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(s, Nat.mul(c, k)), Nat.add(Nat.mul(u, Nat.mul(c, k)), Nat.mul(n, Nat.mul(c, k)))), Nat.mul(Nat.add(s, Nat.add(u, n)), Nat.mul(c, k))):
  %A.add_mul(u, n, Nat.mul(c, k)) : T.Le(Nat.add(Nat.mul(s, Nat.mul(c, k)), _), Nat.mul(Nat.add(s, Nat.add(u, n)), Nat.mul(c, k)))
  %A.add_mul(s, Nat.add(u, n), Nat.mul(c, k)) : T.Le(_, Nat.mul(Nat.add(s, Nat.add(u, n)), Nat.mul(c, k)))
  A.le_refl(Nat.mul(Nat.add(s, Nat.add(u, n)), Nat.mul(c, k)))

law here_made:
  for +k: Nat
  for +c: Nat
  for +base: Nat
  for +n: Nat
  for +a: Nat
  for +b: Nat
  for +l: Nat
  for +g: Nat
  for +a2: Nat
  for +b2: Nat
  for +s: Nat
  for +u: Nat
  for +ea: {Nat.add(s, a2) == a : Nat}
  for +eb: {Nat.add(u, b2) == b : Nat}
  for +h: Here(k, c, base, n, a, b, l, g)
  Here(k, c, base, Nat.add(s, Nat.add(u, n)), a2, b2, l, g)

def here_made(k, c, base, n, a, b, l, g, a2, b2, s, u, ea, eb, h):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{4n}}}}, T.V{5n}}}, T.Claim{T.V{7n}, T.Plus{T.V{9n}, T.V{2n}}}, T.Claim{T.V{8n}, T.Plus{T.V{10n}, T.V{3n}}}, T.Claim{T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{6n}}}, T.V{1n}}], [base, Nat.mul(Nat.add(s, Nat.add(u, n)), Nat.mul(c, k)), Nat.mul(a2, Nat.mul(c, k)), Nat.mul(b2, Nat.mul(c, k)), Nat.mul(l, Nat.mul(c, k)), g, Nat.mul(n, Nat.mul(c, k)), Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k)), Nat.mul(s, Nat.mul(c, k)), Nat.mul(u, Nat.mul(c, k))], (h, (split(s, a2, a, Nat.mul(c, k), ea), (split(u, b2, b, Nat.mul(c, k), eb), (made(s, u, n, c, k), Unit{})))), {==})

def ticked(+k: Nat, +c: Nat, +left: Nat, +left2: Nat, +s: Nat, +o: T.Le(1n+left2, Nat.add(left, Nat.mul(s, c)))) -> T.Le(Nat.add(k, Nat.mul(left2, k)), Nat.add(Nat.mul(left, k), Nat.mul(s, Nat.mul(c, k)))):
  %A.mul_assoc(s, c, k) : T.Le(Nat.add(k, Nat.mul(left2, k)), Nat.add(Nat.mul(left, k), _))
  %A.add_mul(left, Nat.mul(s, c), k) : T.Le(Nat.add(k, Nat.mul(left2, k)), _)
  A.mul_le_mul_r(1n+left2, Nat.add(left, Nat.mul(s, c)), k, o)

# Both worked: never further behind.
law near_both:
  for +k: Nat
  for +c: Nat
  for +base: Nat
  for +x: Nat
  for +n: Nat
  for +left: Nat
  for +lefu: Nat
  for +left2: Nat
  for +lefu2: Nat
  for +s: Nat
  for +u: Nat
  for +hx: T.Le(x, Nat.mul(2n, k))
  for +oa: T.Le(1n+left2, Nat.add(left, Nat.mul(s, c)))
  for +ob: T.Le(1n+lefu2, Nat.add(lefu, Nat.mul(u, c)))
  for +j: Near(k, c, base, n, left, lefu)
  Near(k, c, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2)

def near_both(k, c, base, x, n, left, lefu, left2, lefu2, s, u, hx, oa, ob, j):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Times{23n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Plus{T.V{8n}, T.Times{23n, T.V{5n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{9n}}}, T.Claim{T.Plus{T.V{9n}, T.V{2n}}, T.Plus{T.V{6n}, T.V{10n}}}, T.Claim{T.Plus{T.V{9n}, T.V{3n}}, T.Plus{T.V{7n}, T.V{11n}}}, T.Claim{T.Plus{T.V{10n}, T.Plus{T.V{11n}, T.V{8n}}}, T.V{4n}}], [base, x, Nat.mul(left2, k), Nat.mul(lefu2, k), Nat.mul(Nat.add(s, Nat.add(u, n)), Nat.mul(c, k)), Nat.mul(c, k), Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(n, Nat.mul(c, k)), k, Nat.mul(s, Nat.mul(c, k)), Nat.mul(u, Nat.mul(c, k))], (j, (hx, (ticked(k, c, left, left2, s, oa), (ticked(k, c, lefu, lefu2, u, ob), (made(s, u, n, c, k), Unit{}))))), {==})

# At most ten items are here: not far behind either.
law near_few:
  for +k: Nat
  for +c: Nat
  for +base: Nat
  for +n: Nat
  for +a: Nat
  for +b: Nat
  for +l: Nat
  for +g: Nat
  for +left: Nat
  for +lefu: Nat
  for +few: T.Le(Nat.add(Nat.add(a, b), l), 10n)
  for +hg: T.Le(g, Nat.mul(3n, Nat.mul(c, k)))
  for +sh: Short(c, left, lefu)
  for +h: Here(k, c, base, n, a, b, l, g)
  Near(k, c, base, n, left, lefu)

def near_few(k, c, base, n, a, b, l, g, left, lefu, few, hg, sh, h):
  (s1, s2) = sh
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{23n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.V{8n}}}, T.Claim{T.V{8n}, T.Times{3n, T.V{4n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}, T.V{9n}}, T.Claim{T.V{9n}, T.Times{10n, T.V{4n}}}], [base, Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(n, Nat.mul(c, k)), Nat.mul(c, k), Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k)), Nat.mul(l, Nat.mul(c, k)), g, Nat.mul(Nat.add(Nat.add(a, b), l), Nat.mul(c, k))], (h, (hg, (A.mul_le_mul_r(left, c, k, s1), (A.mul_le_mul_r(lefu, c, k, s2), (A.le_of_eq(Nat.add(Nat.add(Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k))), Nat.mul(l, Nat.mul(c, k))), Nat.mul(Nat.add(Nat.add(a, b), l), Nat.mul(c, k)), Equal.sym(Nat, Nat.mul(Nat.add(Nat.add(a, b), l), Nat.mul(c, k)), Nat.add(Nat.add(Nat.mul(a, Nat.mul(c, k)), Nat.mul(b, Nat.mul(c, k))), Nat.mul(l, Nat.mul(c, k))), three_in(a, b, l, c, k))), (A.mul_le_mul_r(Nat.add(Nat.add(a, b), l), 10n, Nat.mul(c, k), few), Unit{})))))), {==})

# The first tick, without power: only this tick was asked for.
def near_first(+k: Nat, +c: Nat, +x: Nat, +n: Nat, +left: Nat, +lefu: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +hc: T.Le(k, Nat.mul(c, k)), +sh: Short(c, left, lefu)) -> Near(k, c, x, n, left, lefu):
  (s1, s2) = sh
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{23n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}, T.Claim{T.V{5n}, T.V{4n}}, T.Claim{T.V{5n}, T.V{4n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{2n}, T.V{4n}}], [x, Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(n, Nat.mul(c, k)), Nat.mul(c, k), k], (hx, (hc, (hc, (A.mul_le_mul_r(left, c, k, s1), (A.mul_le_mul_r(lefu, c, k, s2), Unit{}))))), {==})

def near_start(+k: Nat, +c: Nat) -> Near(k, c, 0n, 0n, c, c):
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{0n}}}, T.Plus{T.K{0n}, T.Times{23n, T.V{0n}}}}, [], [Nat.mul(c, k)], Unit{}, {==})

# At the end.
def near_end(+k: Nat, +c: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat, +j: Near(k, c, base, n, left, lefu)) -> T.Le(base, Nat.add(Nat.mul(n, Nat.mul(c, k)), Nat.add(Nat.mul(3n, Nat.mul(c, k)), Nat.mul(20n, Nat.mul(c, k))))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{3n, T.V{2n}}, T.Times{20n, T.V{2n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{1n}, T.Times{23n, T.V{2n}}}}], [base, Nat.mul(n, Nat.mul(c, k)), Nat.mul(c, k), Nat.mul(left, k), Nat.mul(lefu, k)], (j, Unit{}), {==})
