import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./GenBlocks.bend as G
import ./RandLaw.bend as L
import ./Rate.bend as R
import ./Timing.bend as T

# From "gives all it draws" to a rate. RandLaw's law says nothing about how often an item
# is drawn. Here: if in some run the wanted item made up the share a/b of the draws, up to
# d draws, then that share of the full rate came out, up to a constant that depends on a, b,
# d and the print but not on the length of the run.
#
# For separators and disassemblers the game draws each item with a fixed chance p = a/b, so
# that d grows more slowly than any fixed part of the run (the law of large numbers). That
# is about chance and stays outside.

def covered(a: Nat, b: Nat, h: I.covers(a, b)) -> T.Le(a, b):
  match a b:
    case 0n b:
      A.zero_le(b)
    case 1n+a 0n:
      Empty.absurd(T.Le(1n+a, 0n), h)
    case 1n+a 1n+b:
      covered(a, b, h)

# x up to c is m times y, and y up to e is z.
def step(+x: Nat, +m: Nat, +y: Nat, +c: Nat, +z: Nat, +e: Nat, +h: T.Le(x, Nat.add(Nat.mul(m, y), c)), +g: T.Le(y, Nat.add(z, e))) -> T.Le(x, Nat.add(Nat.mul(m, z), Nat.add(Nat.mul(m, e), c))):
  %A.add_assoc(Nat.mul(m, z), Nat.mul(m, e), c) : T.Le(x, _)
  %A.mul_add(m, z, e) : T.Le(x, Nat.add(_, c))
  A.le_trans(x, Nat.add(Nat.mul(m, y), c), Nat.add(Nat.mul(m, Nat.add(z, e)), c), h,
    A.add_le_add_r(Nat.mul(m, y), Nat.mul(m, Nat.add(z, e)), c, A.mul_le_mul_l(m, y, Nat.add(z, e), g)))

# a times x up to a times c is m times (a times y).
def scaled(+a: Nat, +x: Nat, +m: Nat, +y: Nat, +c: Nat, +h: T.Le(x, Nat.add(Nat.mul(m, y), c))) -> T.Le(Nat.mul(a, x), Nat.add(Nat.mul(m, Nat.mul(a, y)), Nat.mul(a, c))):
  %A.mul_assoc(m, a, y) : T.Le(Nat.mul(a, x), Nat.add(_, Nat.mul(a, c)))
  %A.mul_comm(a, m) : T.Le(Nat.mul(a, x), Nat.add(Nat.mul(_, y), Nat.mul(a, c)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, m), y), Nat.mul(a, Nat.mul(m, y)), A.mul_assoc(a, m, y)) : T.Le(Nat.mul(a, x), Nat.add(_, Nat.mul(a, c)))
  %A.mul_add(a, Nat.mul(m, y), c) : T.Le(Nat.mul(a, x), _)
  A.mul_le_mul_l(a, x, Nat.add(Nat.mul(m, y), c), h)

def regroup(+x: Nat, +m: Nat, +n: Nat, +y: Nat, +c: Nat, h: T.Le(x, Nat.add(Nat.mul(m, Nat.mul(n, y)), c))) -> T.Le(x, Nat.add(Nat.mul(Nat.mul(m, n), y), c)):
  %Equal.sym(Nat, Nat.mul(Nat.mul(m, n), y), Nat.mul(m, Nat.mul(n, y)), A.mul_assoc(m, n, y)) : T.Le(x, Nat.add(_, c))
  h

# The ticks of work of a craft times the crafts, times the rest.
def full(+r: R.Rate, +n: Nat, +k: Nat) -> Nat:
  Nat.mul(Nat.mul(R.den(r), n), k)

# How far the item may be behind.
def slack(+r: R.Rate, +n: Nat, +k: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> Nat:
  Nat.add(Nat.mul(Nat.mul(full(r, n, k), b), c), Nat.add(Nat.mul(full(r, n, k), d), Nat.mul(a, Nat.add(Nat.mul(Nat.mul(R.den(r), n), e), c))))

# The run w does work at the rate r and gives what it draws (the law, for this run). crafts
# is how many crafts it had; a craft takes k ticks of work, and at most e ticks went into
# crafts that didn't end. i was drawn at least a/b times that often, up to d. Then
#   a * num(r) * ticks  <=  den(r) * n * k * b * (what came out of i)  +  slack.
# For a separator k = 35, and r = 1 at full speed: a/b crafts' worth of i every 35 ticks.
law mean:
  for +r: R.Rate
  for +n: Nat
  for +c: Nat
  for +w: +List<L.Day>
  for +t: L.Tally
  for +i: Nat
  for +k: Nat
  for +crafts: Nat
  for +a: Nat
  for +b: Nat
  for +d: Nat
  for +e: Nat
  for behind: L.Behind(r, n, c, w, t)
  for +worked: T.Le(L.work_of(t), Nat.add(Nat.mul(k, crafts), e))
  for +luck: T.Le(Nat.mul(a, crafts), Nat.add(Nat.mul(b, G.nth0(L.made_of(t), i)), d))
  T.Le(Nat.mul(a, Nat.mul(R.num(r), L.days(w))), Nat.add(Nat.mul(Nat.mul(full(r, n, k), b), G.nth0(L.gave_of(t), i)), slack(r, n, k, a, b, c, d, e)))

def mean(r, n, c, w, t, i, k, crafts, a, b, d, e, behind, worked, luck):
  (work, more) = behind
  (gives, clean) = more
  +x = {Nat.mul(R.num(r), L.days(w)) : Nat}
  +m = {Nat.mul(R.den(r), n) : Nat}
  +c1 = {Nat.add(Nat.mul(m, e), c) : Nat}
  +h1 = {regroup(x, R.den(r), n, L.work_of(t), c, covered(x, Nat.add(Nat.mul(R.den(r), Nat.mul(n, L.work_of(t))), c), work)) : T.Le(x, Nat.add(Nat.mul(m, L.work_of(t)), c))}
  +h2 = {regroup(x, m, k, crafts, c1, step(x, m, L.work_of(t), c, Nat.mul(k, crafts), e, h1, worked)) : T.Le(x, Nat.add(Nat.mul(full(r, n, k), crafts), c1))}
  +h3 = {scaled(a, x, full(r, n, k), crafts, c1, h2) : T.Le(Nat.mul(a, x), Nat.add(Nat.mul(full(r, n, k), Nat.mul(a, crafts)), Nat.mul(a, c1)))}
  +made = {G.nth0(L.made_of(t), i) : Nat}
  +c2 = {Nat.add(Nat.mul(full(r, n, k), d), Nat.mul(a, c1)) : Nat}
  +h4 = {regroup(Nat.mul(a, x), full(r, n, k), b, made, c2, step(Nat.mul(a, x), full(r, n, k), Nat.mul(a, crafts), Nat.mul(a, c1), Nat.mul(b, made), d, h3, luck)) : T.Le(Nat.mul(a, x), Nat.add(Nat.mul(Nat.mul(full(r, n, k), b), made), c2))}
  step(Nat.mul(a, x), Nat.mul(full(r, n, k), b), made, c2, G.nth0(L.gave_of(t), i), c, h4, covered(made, Nat.add(G.nth0(L.gave_of(t), i), c), gives(i)))
