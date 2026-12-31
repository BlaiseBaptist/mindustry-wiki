import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The numbers of a tick, for one item of any recipe: nothing is lost but what went into work, or the line has plenty.
#
# m b: brim. u: what a tick of work takes from the stock, times m. v: the most one turn of a maker takes, u or 2 u: a craft
# that is a tick short takes two at its end. a: work, c a step. Where a craft may take a tick more, a is c for each tick
# worked; else it is T an item of the goal and c a step of a craft. y: makers whose turn is still to come.
# explore/genphase/turns.py tests what a turn does to s and a.

# All that was used went into work, or the line has plenty.
def Shown(+c: Nat, +u: Nat, +v: Nat, +mb: Nat, +s0: Nat, +a0: Nat, +s: Nat, +a: Nat, +y: Nat) -> Data:
  St.OneOf(T.Le(Nat.add(Nat.mul(c, s0), Nat.mul(u, a0)), Nat.add(Nat.mul(c, s), Nat.mul(u, a))), T.Le(Nat.add(mb, Nat.mul(v, y)), s))

def shown_new(+c: Nat, +u: Nat, +v: Nat, +mb: Nat, +s0: Nat, +a0: Nat, +y: Nat) -> Shown(c, u, v, mb, s0, a0, s0, a0, y):
  Inl{A.le_refl(Nat.add(Nat.mul(c, s0), Nat.mul(u, a0)))}

# ---- A maker's turn ----

def plenty(+mb: Nat, +v: Nat, +s: Nat, +s2: Nat, +y: Nat, +le: T.Le(s, Nat.add(s2, v)), +x: T.Le(Nat.add(mb, Nat.mul(v, 1n+y)), s)) -> T.Le(Nat.add(mb, Nat.mul(v, y)), s2):
  +z = {(%A.mul_succ(v, y) : T.Le(Nat.add(mb, _), s)
    x) : T.Le(Nat.add(mb, Nat.add(v, Nat.mul(v, y))), s)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}], [mb, Nat.mul(v, y), s, s2, v], (z, (le, Unit{})), {==})

law shown_make:
  for +c: Nat
  for +u: Nat
  for +v: Nat
  for +mb: Nat
  for +s0: Nat
  for +a0: Nat
  for +s: Nat
  for +a: Nat
  for +y: Nat
  for +s2: Nat
  for +a2: Nat
  for +y2: Nat
  for +ey: {y == 1n+y2 : Nat}
  for +used: T.Le(Nat.add(Nat.mul(c, s), Nat.mul(u, a)), Nat.add(Nat.mul(c, s2), Nat.mul(u, a2)))
  for +most: T.Le(s, Nat.add(s2, v))
  for h: Shown(c, u, v, mb, s0, a0, s, a, y)
  Shown(c, u, v, mb, s0, a0, s2, a2, y2)

def shown_make(c, u, v, mb, s0, a0, s, a, y, s2, a2, y2, ey, used, most, h):
  match h:
    case Inl{x}:
      Inl{A.le_trans(Nat.add(Nat.mul(c, s0), Nat.mul(u, a0)), Nat.add(Nat.mul(c, s), Nat.mul(u, a)), Nat.add(Nat.mul(c, s2), Nat.mul(u, a2)), x, used)}
    case Inr{+x}:
      Inr{plenty(mb, v, s, s2, y2, most, (%ey : T.Le(Nat.add(mb, Nat.mul(v, _)), s)
        x))}

# ---- Any other block's turn ----

# Nothing changes in the line, or it turns out to have plenty.
def Line(+v: Nat, +mb: Nat, +s: Nat, +s2: Nat, +y: Nat) -> Data:
  M.Both(T.Le(s2, s), St.OneOf({s2 == s : Nat}, T.Le(Nat.add(mb, Nat.mul(v, y)), s2)))

def line_none(+v: Nat, +mb: Nat, +s: Nat, +s2: Nat, +y: Nat, +e: {s2 == s : Nat}) -> Line(v, mb, s, s2, y):
  (A.le_of_eq(s2, s, e), Inl{e})

def line_low(+v: Nat, +mb: Nat, +s: Nat, +s2: Nat, +y: Nat, l: Line(v, mb, s, s2, y)) -> T.Le(s2, s):
  (a, b) = l
  a

def shown_line(+c: Nat, +u: Nat, +v: Nat, +mb: Nat, +s0: Nat, +a0: Nat, +s: Nat, +a: Nat, +y: Nat, +s2: Nat, +a2: Nat, +more: T.Le(a, a2), ei: St.OneOf({s2 == s : Nat}, T.Le(Nat.add(mb, Nat.mul(v, y)), s2)), h: Shown(c, u, v, mb, s0, a0, s, a, y)) -> Shown(c, u, v, mb, s0, a0, s2, a2, y):
  match ei h:
    case Inl{e} Inl{x}:
      %Equal.sym(Nat, s2, s, e) : Shown(c, u, v, mb, s0, a0, _, a2, y)
      Inl{A.le_trans(Nat.add(Nat.mul(c, s0), Nat.mul(u, a0)), Nat.add(Nat.mul(c, s), Nat.mul(u, a)), Nat.add(Nat.mul(c, s), Nat.mul(u, a2)), x,
        A.add_le_add(Nat.mul(c, s), Nat.mul(c, s), Nat.mul(u, a), Nat.mul(u, a2), A.le_refl(Nat.mul(c, s)), A.mul_le_mul_l(u, a, a2, more)))}
    case Inl{e} Inr{x}:
      %Equal.sym(Nat, s2, s, e) : Shown(c, u, v, mb, s0, a0, _, a2, y)
      Inr{x}
    case Inr{x} h2:
      Inr{x}

law shown_on:
  for +c: Nat
  for +u: Nat
  for +v: Nat
  for +mb: Nat
  for +s0: Nat
  for +a0: Nat
  for +s: Nat
  for +a: Nat
  for +y: Nat
  for +s2: Nat
  for +a2: Nat
  for +y2: Nat
  for +ey: {y2 == y : Nat}
  for +more: T.Le(a, a2)
  for l: Line(v, mb, s, s2, y)
  for h: Shown(c, u, v, mb, s0, a0, s, a, y)
  Shown(c, u, v, mb, s0, a0, s2, a2, y2)

def shown_on(c, u, v, mb, s0, a0, s, a, y, s2, a2, y2, ey, more, l, h):
  (le, ei) = l
  %Equal.sym(Nat, y2, y, ey) : Shown(c, u, v, mb, s0, a0, s2, a2, _)
  shown_line(c, u, v, mb, s0, a0, s, a, y, s2, a2, more, ei, h)

# ---- Work ----

# Work is c at least for each maker that worked. a0: before the tick.
def Paid(+c: Nat, +a0: Nat, +a: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(a0, Nat.mul(c, d)), a)

def paid_new(+c: Nat, +a0: Nat) -> Paid(c, a0, a0, 0n):
  A.le_of_eq(Nat.add(a0, Nat.mul(c, 0n)), a0, (%Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : {Nat.add(a0, _) == a0 : Nat}
    A.add_zero(a0)))

# n: 1 if this maker worked.
def paid_make(+c: Nat, +a0: Nat, +a: Nat, +a2: Nat, +d: Nat, +n: Nat, +did: T.Le(Nat.add(a, Nat.mul(c, n)), a2), +h: Paid(c, a0, a, d)) -> Paid(c, a0, a2, Nat.add(d, n)):
  %Equal.sym(Nat, Nat.mul(c, Nat.add(d, n)), Nat.add(Nat.mul(c, d), Nat.mul(c, n)), A.mul_add(c, d, n)) : T.Le(Nat.add(a0, _), a2)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{4n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.V{4n}}], [a0, Nat.mul(c, d), Nat.mul(c, n), a, a2], (h, (did, Unit{})), {==})

def paid_on(+c: Nat, +a0: Nat, +a: Nat, +a2: Nat, +d: Nat, +d2: Nat, +ed: {d2 == d : Nat}, +more: T.Le(a, a2), +h: Paid(c, a0, a, d)) -> Paid(c, a0, a2, d2):
  %Equal.sym(Nat, d2, d, ed) : Paid(c, a0, a2, _)
  A.le_trans(Nat.add(a0, Nat.mul(c, d)), a, a2, h, more)

# ---- Why a maker stood still ----

# d worked, y are still to come. Lack: an item is short, whatever that is; it stays short while the stock falls.
def Why(+k: Nat, +warm: Bool, +y: Nat, +d: Nat, -Lack: Data) -> Data:
  St.OneOf({Nat.add(d, y) == k : Nat}, St.OneOf({warm == False{} : Bool}, Lack))

def why_new(+k: Nat, +warm: Bool, -Lack: Data) -> Why(k, warm, k, 0n, Lack):
  Inl{{==}}

def why_keep(+warm: Bool, -L1: Data, -L2: Data, keep: L1 -> L2, h: St.OneOf({warm == False{} : Bool}, L1)) -> St.OneOf({warm == False{} : Bool}, L2):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{keep(x)}

def why_make(+k: Nat, +warm: Bool, +y: Nat, +y2: Nat, +d: Nat, +b: Bool, -L1: Data, -L2: Data, +ey: {y == 1n+y2 : Nat}, keep: L1 -> L2, did: St.OneOf({b == True{} : Bool}, St.OneOf({warm == False{} : Bool}, L1)), h: Why(k, warm, y, d, L1)) -> Why(k, warm, y2, Nat.add(d, M.ones(b)), L2):
  match did h:
    case Inl{+x} Inl{+z}:
      Inl{(%Equal.sym(Bool, b, True{}, x) : {Nat.add(Nat.add(d, M.ones(_)), y2) == k : Nat}
        Equal.trans(Nat, Nat.add(Nat.add(d, 1n), y2), Nat.add(d, 1n+y2), k, A.add_assoc(d, 1n, y2), (%ey : {Nat.add(d, _) == k : Nat}
          z)))}
    case Inr{x} Inl{z}:
      Inr{why_keep(warm, L1, L2, keep, x)}
    case Inl{x} Inr{z}:
      Inr{why_keep(warm, L1, L2, keep, z)}
    case Inr{x} Inr{z}:
      Inr{why_keep(warm, L1, L2, keep, z)}

def why_low(+k: Nat, +warm: Bool, +y: Nat, +d: Nat, -L1: Data, -L2: Data, keep: L1 -> L2, h: Why(k, warm, y, d, L1)) -> Why(k, warm, y, d, L2):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{why_keep(warm, L1, L2, keep, x)}

def why_on(+k: Nat, +warm: Bool, +y: Nat, +y2: Nat, +d: Nat, +d2: Nat, -L1: Data, -L2: Data, +ey: {y2 == y : Nat}, +ed: {d2 == d : Nat}, keep: L1 -> L2, h: Why(k, warm, y, d, L1)) -> Why(k, warm, y2, d2, L2):
  %Equal.sym(Nat, y2, y, ey) : Why(k, warm, _, d2, L2)
  %Equal.sym(Nat, d2, d, ed) : Why(k, warm, y, _, L2)
  why_low(k, warm, y, d, L1, L2, keep, h)
