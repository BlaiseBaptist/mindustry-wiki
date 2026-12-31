import Base
import ./Arith.bend as A
import ./GenLinePay.bend as Pa
import ./Machine.bend as M
import ./Timing.bend as T

# The credit of a line of several blocks (explore/genlines/README.md, (5)). Arithmetic only.
#
#   g     the frame's credit, at most five items (h of a head in GenAutoCert)
#   b     the bank: what went over five items while the first block was busy, at most `most`
#   e     the first block's debt, never under rest        s     the stock
#   k     what the makers can use in a tick, and the fall of a debt        u     what they are owed in a tick, at most k
#   q     an item

# No credit and debt are ever more than this together.
def top(+k: Nat, +q: Nat, +rest: Nat, +most: Nat) -> Nat:
  Nat.add(rest, Nat.add(most, Nat.add(Nat.mul(5n, q), k)))

def Held(+k: Nat, +q: Nat, +rest: Nat, +most: Nat, +g: Nat, +b: Nat, +e: Nat) -> Data:
  T.Le(Nat.add(Nat.add(g, b), e), top(k, q, rest, most))

# An item is paid from g, and what g lacks from the bank.
def g_paid(+q: Nat, +g: Nat) -> Nat:
  Nat.sub(g, q)

def b_paid(+q: Nat, +g: Nat, +b: Nat) -> Nat:
  Nat.sub(b, Nat.sub(q, g))

# ---- A tick ----

# The makers are owed u more, and the debt falls.
law earned:
  for +k: Nat
  for +q: Nat
  for +rest: Nat
  for +most: Nat
  for +g: Nat
  for +b: Nat
  for +e: Nat
  for +u: Nat
  for +uk: T.Le(u, k)
  for +five: T.Le(g, Nat.mul(5n, q))
  for +bank: T.Le(b, most)
  for +h: Held(k, q, rest, most, g, b, e)
  Held(k, q, rest, most, Nat.add(g, u), b, Pa.fall(k, rest, e))

def earned(k, q, rest, most, g, b, e, u, uk, five, bank, h):
  +t = {top(k, q, rest, most) : Nat}
  +c = {Nat.add(Nat.add(g, u), b) : Nat}
  +z = {Nat.sub(t, c) : Nat}
  +low = {T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.Times{5n, T.V{5n}}, T.V{6n}}}}},
    [T.Claim{T.V{1n}, T.V{6n}}, T.Claim{T.V{0n}, T.Times{5n, T.V{5n}}}, T.Claim{T.V{2n}, T.V{4n}}], [g, u, b, rest, most, q, k], (uk, (five, (bank, Unit{}))), {==}) : T.Le(Nat.add(c, rest), t)}
  +ct = {A.le_trans(c, Nat.add(c, rest), t, A.le_add_r(c, rest), low) : T.Le(c, t)}
  +up = {Pa.sub_most(c, t) : T.Le(t, Nat.add(z, c))}
  +one = {Pa.max_le(rest, Nat.sub(e, k), z,
    T.lin(T.Claim{T.V{1n}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}], [c, rest, t, z], (low, (up, Unit{})), {==}),
    Pa.sub_low(k, e, z, T.lin(T.Claim{T.V{3n}, T.Plus{T.V{5n}, T.V{6n}}},
      [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{6n}}], [g, u, b, e, t, z, k],
      (h, (up, (uk, Unit{}))), {==}))) : T.Le(Pa.fall(k, rest, e), z)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [c, Pa.fall(k, rest, e), t, z],
    (one, (Pa.back_low(c, t, ct), Unit{})), {==})

# The debt is never more than rest and the stock: a tick, in which the makers use up d.
law owes_less:
  for +k: Nat
  for +rest: Nat
  for +e: Nat
  for +s: Nat
  for +s2: Nat
  for +d: Nat
  for +dk: T.Le(d, k)
  for +used: T.Le(s, Nat.add(s2, d))
  for +h: T.Le(e, Nat.add(rest, s))
  T.Le(Pa.fall(k, rest, e), Nat.add(rest, s2))

def owes_less(k, rest, e, s, s2, d, dk, used, h):
  Pa.max_le(rest, Nat.sub(e, k), Nat.add(rest, s2), A.le_add_r(rest, s2),
    Pa.sub_low(k, e, Nat.add(rest, s2), T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{5n}}},
      [T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [e, rest, s, s2, d, k], (dk, (used, (h, Unit{}))), {==})))

# ---- An item comes in ----

# What is paid is never more than the item: with the item in the stock, stock and credit don't fall.
law no_less:
  for +q: Nat
  for +g: Nat
  for +b: Nat
  T.Le(Nat.add(g, b), Nat.add(Nat.add(g_paid(q, g), b_paid(q, g, b)), q))

def paid_at(q: Nat, g: Nat, +b: Nat) -> T.Le(Nat.add(g, b), Nat.add(Nat.add(Nat.sub(g, q), Nat.sub(b, Nat.sub(q, g))), q)):
  match q g:
    case 0n +g:
      %Equal.sym(Nat, Nat.sub(g, 0n), g, Pa.sub_zero(g)) : T.Le(Nat.add(g, b), Nat.add(Nat.add(_, Nat.sub(b, Nat.sub(0n, g))), 0n))
      %Equal.sym(Nat, Nat.sub(b, 0n), b, Pa.sub_zero(b)) : T.Le(Nat.add(g, b), Nat.add(Nat.add(g, _), 0n))
      A.le_add_r(Nat.add(g, b), 0n)
    case 1n+ +p 0n:
      Pa.sub_most(1n+p, b)
    case 1n+ +p 1n+ +r:
      %Equal.sym(Nat, Nat.add(Nat.add(Nat.sub(r, p), Nat.sub(b, Nat.sub(p, r))), 1n+p), 1n+Nat.add(Nat.add(Nat.sub(r, p), Nat.sub(b, Nat.sub(p, r))), p),
        A.add_succ(Nat.add(Nat.sub(r, p), Nat.sub(b, Nat.sub(p, r))), p)) : T.Le(1n+Nat.add(r, b), _)
      paid_at(p, r, b)

def no_less(q, g, b):
  paid_at(q, g, b)

# Either the item is paid in full, or nothing is left of the credit.
def in_full(q: Nat, g: Nat, +b: Nat, +z: Nat, h: T.Le(Nat.add(g, b), Nat.add(z, q))) -> T.Le(Nat.add(Nat.sub(g, q), Nat.sub(b, Nat.sub(q, g))), z):
  match q g:
    case 0n +g:
      %Equal.sym(Nat, Nat.sub(g, 0n), g, Pa.sub_zero(g)) : T.Le(Nat.add(_, Nat.sub(b, Nat.sub(0n, g))), z)
      %Equal.sym(Nat, Nat.sub(b, 0n), b, Pa.sub_zero(b)) : T.Le(Nat.add(g, _), z)
      %A.add_zero(z) : T.Le(Nat.add(g, b), _)
      h
    case 1n+ +p 0n:
      Pa.sub_low(1n+p, b, z, h)
    case 1n+ +p 1n+ +r:
      in_full(p, r, b, z, (%A.add_succ(z, p) : T.Le(1n+Nat.add(r, b), _)
        h))

# large: rest and the greatest stock with this item in it are within top.
law entered:
  for +k: Nat
  for +q: Nat
  for +rest: Nat
  for +most: Nat
  for +g: Nat
  for +b: Nat
  for +e: Nat
  for +large: T.Le(Nat.add(e, q), top(k, q, rest, most))
  for +h: Held(k, q, rest, most, g, b, e)
  Held(k, q, rest, most, g_paid(q, g), b_paid(q, g, b), Nat.add(e, q))

def entered(k, q, rest, most, g, b, e, large, h):
  +t = {top(k, q, rest, most) : Nat}
  +z = {Nat.sub(t, Nat.add(e, q)) : Nat}
  +c = {Nat.add(g_paid(q, g), b_paid(q, g, b)) : Nat}
  +up = {Pa.sub_most(Nat.add(e, q), t) : T.Le(t, Nat.add(z, Nat.add(e, q)))}
  +one = {in_full(q, g, b, z, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}}],
    [Nat.add(g, b), e, q, t, z], (h, (up, Unit{})), {==})) : T.Le(c, z)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}], [c, Nat.add(e, q), t, z],
    (one, (Pa.back_low(Nat.add(e, q), t, large), Unit{})), {==})

# ---- The first block refuses with more than five items of credit ----

# It is busy: what is over five items goes to the bank, and the bank stays within most.
law banked:
  for +k: Nat
  for +q: Nat
  for +rest: Nat
  for +most: Nat
  for +x: Nat
  for +b: Nat
  for +e: Nat
  for +busy: T.Le(Nat.add(rest, k), e)
  for +h: Held(k, q, rest, most, Nat.add(Nat.mul(5n, q), x), b, e)
  T.Le(Nat.add(b, x), most)

def banked(k, q, rest, most, x, b, e, busy, h):
  T.lin(T.Claim{T.Plus{T.V{5n}, T.V{4n}}, T.V{3n}},
    [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{6n}}, T.Claim{T.Plus{T.Plus{T.Plus{T.Times{5n, T.V{1n}}, T.V{4n}}, T.V{5n}}, T.V{6n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Times{5n, T.V{1n}}, T.V{0n}}}}}],
    [k, q, rest, most, x, b, e], (busy, (h, Unit{})), {==})

# It is at rest, so all behind it is full: the bank is filled up.
law filled:
  for +k: Nat
  for +q: Nat
  for +rest: Nat
  for +most: Nat
  for +g: Nat
  for +e: Nat
  for +still: T.Le(e, Nat.add(rest, k))
  for +five: T.Le(g, Nat.mul(5n, q))
  Held(k, q, rest, most, g, most, e)

def filled(k, q, rest, most, g, e, still, five):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.V{5n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Times{5n, T.V{1n}}, T.V{0n}}}}},
    [T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{0n}}}, T.Claim{T.V{4n}, T.Times{5n, T.V{1n}}}], [k, q, rest, most, g, e], (still, (five, Unit{})), {==})
