import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The arithmetic of a line of several blocks (explore/genlines/README.md). Nothing here is about real blocks.
#
#   k     how much the debts fall in a tick     q      an item's worth
#   debt  of a block: k less each tick, down to rest; q more for each item that comes in
#   lag   k times the ticks a block needs from "a target is open" to "it has room again"
#   room  how many more items the block can hold
#
# Between a block v and a block w it hands to:  debt_w + lag_v <= debt_v + q room_v, and rest_w + lag_v = rest_v.

def Tied(+q: Nat, +lag: Nat, +v: Nat, +room: Nat, +w: Nat) -> Data:
  T.Le(Nat.add(w, lag), Nat.add(v, Nat.mul(q, room)))

# A tick for a debt: k less, but not under rest. fell: it was that high.
def fall(+k: Nat, +rest: Nat, +debt: Nat) -> Nat:
  Nat.max(rest, Nat.sub(debt, k))

# ---- Subtraction and the larger of two ----

def le_max_a(a: Nat, b: Nat) -> T.Le(a, Nat.max(a, b)):
  match a b:
    case 0n +b:
      A.zero_le(b)
    case 1n+ +p 0n:
      A.le_refl(1n+p)
    case 1n+p 1n+r:
      le_max_a(p, r)

def le_max_b(a: Nat, b: Nat) -> T.Le(b, Nat.max(a, b)):
  match a b:
    case 0n +b:
      A.le_refl(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+r:
      le_max_b(p, r)

def max_le(a: Nat, b: Nat, c: Nat, x: T.Le(a, c), y: T.Le(b, c)) -> T.Le(Nat.max(a, b), c):
  match a b c:
    case 0n b c:
      y
    case 1n+p 0n c:
      x
    case 1n+p 1n+r 0n:
      x
    case 1n+p 1n+r 1n+s:
      max_le(p, r, s, x, y)

def sub_zero(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_most(k: Nat, a: Nat) -> T.Le(a, Nat.add(Nat.sub(a, k), k)):
  match k a:
    case 0n +a:
      %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : T.Le(a, Nat.add(_, 0n))
      A.le_add_r(a, 0n)
    case 1n+ +p 0n:
      {==}
    case 1n+ +p 1n+ +r:
      %Equal.sym(Nat, Nat.add(Nat.sub(r, p), 1n+p), 1n+Nat.add(Nat.sub(r, p), p), A.add_succ(Nat.sub(r, p), p)) : T.Le(1n+r, _)
      sub_most(p, r)

def sub_low(k: Nat, a: Nat, +b: Nat, h: T.Le(a, Nat.add(b, k))) -> T.Le(Nat.sub(a, k), b):
  match k a:
    case 0n +a:
      %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : T.Le(_, b)
      %A.add_zero(b) : T.Le(a, _)
      h
    case 1n+p 0n:
      A.zero_le(b)
    case 1n+ +p 1n+ +r:
      sub_low(p, r, b, (%A.add_succ(b, p) : T.Le(1n+r, _)
        h))

def back_low(lag: Nat, top: Nat, h: T.Le(lag, top)) -> T.Le(Nat.add(Nat.sub(top, lag), lag), top):
  match lag top:
    case 0n +top:
      %Equal.sym(Nat, Nat.sub(top, 0n), top, sub_zero(top)) : T.Le(Nat.add(_, 0n), top)
      %Equal.sym(Nat, Nat.add(top, 0n), top, A.add_zero(top)) : T.Le(_, top)
      A.le_refl(top)
    case 1n+p 0n:
      h
    case 1n+ +p 1n+ +r:
      %Equal.sym(Nat, Nat.add(Nat.sub(r, p), 1n+p), 1n+Nat.add(Nat.sub(r, p), p), A.add_succ(Nat.sub(r, p), p)) : T.Le(_, 1n+r)
      back_low(p, r, h)

# ---- The ties hold on ----

# An item comes in: one place less, q more to pay.
law came:
  for +q: Nat
  for +lag: Nat
  for +v: Nat
  for +room: Nat
  for +w: Nat
  for +h: Tied(q, lag, v, 1n+room, w)
  Tied(q, lag, Nat.add(v, q), room, w)

def came(q, lag, v, room, w, h):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}], [w, lag, v, q, Nat.mul(q, room)],
    ((%A.mul_succ(q, room) : T.Le(Nat.add(w, lag), Nat.add(v, _))
      h), Unit{}), {==})

# An item goes on from v to w.
law went:
  for +q: Nat
  for +lag: Nat
  for +v: Nat
  for +room: Nat
  for +w: Nat
  for +h: Tied(q, lag, v, room, w)
  Tied(q, lag, v, 1n+room, Nat.add(w, q))

def went(q, lag, v, room, w, h):
  %Equal.sym(Nat, Nat.mul(q, 1n+room), Nat.add(q, Nat.mul(q, room)), A.mul_succ(q, room)) : T.Le(Nat.add(Nat.add(w, q), lag), Nat.add(v, _))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}], [w, lag, v, q, Nat.mul(q, room)], (h, Unit{}), {==})

# An item goes on from v to another target than w.
law aside:
  for +q: Nat
  for +lag: Nat
  for +v: Nat
  for +room: Nat
  for +w: Nat
  for +h: Tied(q, lag, v, room, w)
  Tied(q, lag, v, 1n+room, w)

def aside(q, lag, v, room, w, h):
  %Equal.sym(Nat, Nat.mul(q, 1n+room), Nat.add(q, Nat.mul(q, room)), A.mul_succ(q, room)) : T.Le(Nat.add(w, lag), Nat.add(v, _))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}], [w, lag, v, q, Nat.mul(q, room)], (h, Unit{}), {==})

def fall_low(+k: Nat, +rest: Nat, +w: Nat, +lag: Nat, +top: Nat, +a: T.Le(Nat.add(rest, lag), top), +b: T.Le(Nat.add(w, lag), Nat.add(top, k)), +c: T.Le(lag, top)) ->
  T.Le(Nat.add(fall(k, rest, w), lag), top):
  +z = {Nat.sub(top, lag) : Nat}
  +up = {sub_most(lag, top) : T.Le(top, Nat.add(z, lag))}
  +one = {max_le(rest, Nat.sub(w, k), z,
    T.lin(T.Claim{T.V{0n}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}], [rest, lag, top, z], (a, (up, Unit{})), {==}),
    sub_low(k, w, z, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}], [w, lag, top, z, k], (b, (up, Unit{})), {==}))) :
      T.Le(fall(k, rest, w), z)}
  +back = {back_low(lag, top, c) : T.Le(Nat.add(z, lag), top)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}], [fall(k, rest, w), lag, top, z], (one, (back, Unit{})), {==})

# A tick: both debts fall, each down to its own rest.
law ticked:
  for +k: Nat
  for +q: Nat
  for +lag: Nat
  for +rv: Nat
  for +rw: Nat
  for +v: Nat
  for +room: Nat
  for +w: Nat
  for +r: T.Le(Nat.add(rw, lag), rv)
  for +h: Tied(q, lag, v, room, w)
  Tied(q, lag, fall(k, rv, v), room, fall(k, rw, w))

def ticked(k, q, lag, rv, rw, v, room, w, r, h):
  +f = {fall(k, rv, v) : Nat}
  +y = {Nat.mul(q, room) : Nat}
  +low = {le_max_a(rv, Nat.sub(v, k)) : T.Le(rv, f)}
  +less = {le_max_b(rv, Nat.sub(v, k)) : T.Le(Nat.sub(v, k), f)}
  fall_low(k, rw, w, lag, Nat.add(f, y),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}], [rw, lag, rv, f, y], (r, (low, Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}},
      [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{6n}, T.V{5n}}}, T.Claim{T.V{6n}, T.V{3n}}],
      [w, lag, v, f, y, k, Nat.sub(v, k)], (h, (sub_most(k, v), (less, Unit{}))), {==}),
    T.lin(T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}], [rw, lag, rv, f, y], (r, (low, Unit{})), {==}))

# A full block at rest: what it hands to is at rest too, or under x if it was x over it.
law quiet:
  for +q: Nat
  for +lag: Nat
  for +rv: Nat
  for +rw: Nat
  for +v: Nat
  for +w: Nat
  for +x: Nat
  for +r: T.Le(rv, Nat.add(rw, lag))
  for +at: T.Le(v, Nat.add(rv, x))
  for +h: Tied(q, lag, v, 0n, w)
  T.Le(w, Nat.add(rw, x))

def quiet(q, lag, rv, rw, v, w, x, r, at, h):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}},
    [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}], [w, lag, v, rv, rw, x],
    (r, (at, ((%A.mul_zero(q) : T.Le(Nat.add(w, lag), Nat.add(v, _))
      h), Unit{}))), {==})
