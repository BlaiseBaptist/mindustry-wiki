import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# What an outlet owes its makers, for any recipe: the arithmetic of model/AutoOutlet.bend with
# the craft time and the number of items as variables.
#
#   t  ticks of a craft      c  items it makes      g  5-tick rounds an item takes at the outlet
#   n  items that went out   s  ticks until the outlet is open again
#
# An item counts t and a step of the craft c, so a whole craft of t steps counts as its c items.

# What n items count for on the outlet.
def given(+t: Nat, +g: Nat, +n: Nat) -> Nat:
  Nat.mul(Nat.mul(5n, g), Nat.mul(t, n))

# What waits in a maker: made items, and steps of the craft that are done.
def pot(+t: Nat, +c: Nat, +g: Nat, +made: Nat, +steps: Nat) -> Nat:
  Nat.mul(Nat.mul(5n, g), Nat.add(Nat.mul(t, made), Nat.mul(c, steps)))

def given_more(+t: Nat, +g: Nat, +n: Nat) -> {given(t, g, 1n+n) == Nat.add(Nat.mul(Nat.mul(5n, g), t), given(t, g, n)) : Nat}:
  %Equal.sym(Nat, Nat.mul(t, 1n+n), Nat.add(t, Nat.mul(t, n)), A.mul_succ(t, n)) : {Nat.mul(Nat.mul(5n, g), _) == Nat.add(Nat.mul(Nat.mul(5n, g), t), given(t, g, n)) : Nat}
  A.mul_add(Nat.mul(5n, g), t, Nat.mul(t, n))

# A maker's update: n items went out and at most d steps were done. d is 1, or 2 where a
# float craft ends a tick early.
law paid:
  for +t: Nat
  for +c: Nat
  for +g: Nat
  for +d: Nat
  for +made: Nat
  for +steps: Nat
  for +made2: Nat
  for +steps2: Nat
  for +n: Nat
  for +h: T.Le(Nat.add(Nat.add(Nat.mul(t, made2), Nat.mul(c, steps2)), Nat.mul(t, n)), Nat.add(Nat.mul(c, d), Nat.add(Nat.mul(t, made), Nat.mul(c, steps))))
  T.Le(Nat.add(pot(t, c, g, made2, steps2), given(t, g, n)), Nat.add(Nat.mul(Nat.mul(5n, g), Nat.mul(c, d)), pot(t, c, g, made, steps)))

def paid(t, c, g, d, made, steps, made2, steps2, n, h):
  +u = {Nat.mul(5n, g) : Nat}
  +a = {Nat.add(Nat.mul(t, made2), Nat.mul(c, steps2)) : Nat}
  +b = {Nat.add(Nat.mul(t, made), Nat.mul(c, steps)) : Nat}
  %A.mul_add(u, a, Nat.mul(t, n)) : T.Le(_, Nat.add(Nat.mul(u, Nat.mul(c, d)), Nat.mul(u, b)))
  %A.mul_add(u, Nat.mul(c, d), b) : T.Le(Nat.mul(u, Nat.add(a, Nat.mul(t, n))), _)
  A.mul_le_mul_l(u, Nat.add(a, Nat.mul(t, n)), Nat.add(Nat.mul(c, d), b), h)

# An item goes on: the outlet is shut for a more ticks. p: what waits in its makers, q: what they
# may still add in this tick, z: the bound, x: what went on before in the same update.
law grown:
  for +t: Nat
  for +p: Nat
  for +q: Nat
  for +s: Nat
  for +a: Nat
  for +x: Nat
  for +z: Nat
  for +h: T.Le(Nat.add(Nat.add(p, q), Nat.mul(t, s)), Nat.add(z, x))
  T.Le(Nat.add(Nat.add(p, q), Nat.mul(t, Nat.add(s, a))), Nat.add(z, Nat.add(Nat.mul(t, a), x)))

def grown(t, p, q, s, a, x, z, h):
  %Equal.sym(Nat, Nat.mul(t, Nat.add(s, a)), Nat.add(Nat.mul(t, s), Nat.mul(t, a)), A.mul_add(t, s, a)) : T.Le(Nat.add(Nat.add(p, q), _), Nat.add(z, Nat.add(Nat.mul(t, a), x)))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}},
    [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{5n}, T.V{4n}}}], [p, q, Nat.mul(t, s), Nat.mul(t, a), x, z], (h, Unit{}), {==})

# The maker's update ends: what went on is paid for. vp, vp2: its pot before and after, u: its share.
law settled:
  for +p: Nat
  for +q: Nat
  for +p2: Nat
  for +q2: Nat
  for +w: Nat
  for +x: Nat
  for +vp: Nat
  for +vp2: Nat
  for +u: Nat
  for +z: Nat
  for +a: T.Le(Nat.add(p2, vp), Nat.add(p, vp2))
  for +b: T.Le(Nat.add(q2, u), q)
  for +c: T.Le(Nat.add(vp2, x), Nat.add(u, vp))
  for +h: T.Le(Nat.add(Nat.add(p, q), w), Nat.add(z, x))
  T.Le(Nat.add(Nat.add(p2, q2), w), z)

def settled(p, q, p2, q2, w, x, vp, vp2, u, z, a, b, c, h):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.V{9n}},
    [T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.Plus{T.V{0n}, T.V{7n}}}, T.Claim{T.Plus{T.V{3n}, T.V{8n}}, T.V{1n}}, T.Claim{T.Plus{T.V{7n}, T.V{5n}}, T.Plus{T.V{8n}, T.V{6n}}},
      T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.V{9n}, T.V{5n}}}],
    [p, q, p2, q2, w, x, vp, vp2, u, z], (a, (b, (c, (h, Unit{})))), {==})

# The next tick, while the outlet is shut: it is open a tick sooner, and its makers may add q more.
law next:
  for +t: Nat
  for +p: Nat
  for +q: Nat
  for +s: Nat
  for +z: Nat
  for +fast: T.Le(q, t)
  for +h: T.Le(Nat.add(p, Nat.mul(t, 1n+s)), z)
  T.Le(Nat.add(Nat.add(p, q), Nat.mul(t, s)), z)

def next(t, p, q, s, z, fast, h):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}},
    [T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{3n}}}, T.V{4n}}], [t, p, q, Nat.mul(t, s), z],
    (fast, ((%A.mul_succ(t, s) : T.Le(Nat.add(p, _), z)
      h), Unit{})), {==})
