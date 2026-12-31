import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The sums behind the graphite press with a belt in, without the machine.
# Written by explore/graphite/proof/pre.py from sums.src.
#
# k is one working tick, in a unit that makes everything whole. One coal is 45
# ticks of work, a craft 90.
#   a: coal in the press, n: coal on its belt, l: coal waiting at the inlet.
#   left: ticks the craft has to go at most (90 if there is no craft).
#   e: visits of the belt until its lead item gets in, at most. Then every next
#     one needs 29 at most.
#   d: how far the work is behind what is asked for.
#   g: what the supply still owes, at most one coal.
#   f0, f1: 1 if the press, the belt still has its turn in this tick, else 0.
# The press keeps up because d never gets above 180 ticks (Cap): the work lags
# at most what is in the print and still owed (Line), and before the press
# runs dry, the coal it waits for comes in time (Due).

def Rest(a: Nat, +left: Nat) -> Data:
  match a:
    case 0n:
      {left == 90n : Nat}
    case 1n:
      {left == 90n : Nat}
    case 2n+b:
      Unit

def Line(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n: Nat) -> Data:
  T.Le(Nat.add(d, Nat.mul(90n, k)), Nat.add(Nat.mul(45n, Nat.add(Nat.mul(a, k), Nat.add(Nat.mul(n, k), Nat.mul(l, k)))), Nat.add(g, Nat.mul(left, k))))

def Cap(a: Nat, +f0: Nat, +k: Nat, +d: Nat) -> Data:
  match a:
    case 0n:
      T.Le(d, Nat.mul(180n, k))
    case 1n:
      T.Le(d, Nat.mul(180n, k))
    case 2n+b:
      T.Le(d, Nat.add(Nat.mul(180n, k), Nat.mul(f0, k)))

# m: all the coal on its way, n + l.
def Due(a: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +f1: Nat, +d: Nat) -> Data:
  match a:
    case 0n:
      match m:
        case 0n:
          Unit
        case 1n:
          Unit
        case 2n+r:
          T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(29n, k))), Nat.add(Nat.mul(180n, k), Nat.mul(f1, k)))
    case 1n:
      match m:
        case 0n:
          Unit
        case 1n+r:
          T.Le(Nat.add(d, Nat.mul(e, k)), Nat.add(Nat.mul(180n, k), Nat.mul(f1, k)))
    case 2n:
      match m:
        case 0n:
          Unit
        case 1n:
          Unit
        case 2n+r:
          T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(29n, k))), Nat.add(Nat.mul(180n, k), Nat.add(Nat.mul(left, k), Nat.mul(f1, k))))
    case 3n:
      match m:
        case 0n:
          Unit
        case 1n+r:
          T.Le(Nat.add(d, Nat.mul(e, k)), Nat.add(Nat.mul(180n, k), Nat.add(Nat.mul(left, k), Nat.mul(f1, k))))
    case 4n+b:
      Unit

def Soon(+e: Nat) -> Data:
  M.Both(T.Le(1n, e), T.Le(e, 29n))

def Stock(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat) -> Data:
  M.Both(M.Both(Rest(a, left), T.Le(1n, left)), M.Both(M.Both(Line(k, g, l, a, left, d, n), Cap(a, f0, k, d)), M.Both(Due(a, Nat.add(n, l), k, e, left, f1, d), Soon(e))))

# ---- Small steps ----

def k_e(+k: Nat, +e: Nat, +h: T.Le(1n, e)) -> T.Le(Nat.mul(1n, k), Nat.mul(e, k)):
  A.mul_le_mul_r(1n, e, k, h)

def e_29(+k: Nat, +e: Nat, +h: T.Le(e, 29n)) -> T.Le(Nat.mul(e, k), Nat.mul(29n, k)):
  A.mul_le_mul_r(e, 29n, k, h)

def left_most(+k: Nat, +left: Nat, +h: {left == 90n : Nat}) -> T.Le(Nat.mul(left, k), Nat.mul(90n, k)):
  %Equal.sym(Nat, left, 90n, h) : T.Le(Nat.mul(_, k), Nat.mul(90n, k))
  A.le_refl(Nat.mul(90n, k))

def left_least(+k: Nat, +left: Nat, +h: {left == 90n : Nat}) -> T.Le(Nat.mul(90n, k), Nat.mul(left, k)):
  %Equal.sym(Nat, left, 90n, h) : T.Le(Nat.mul(90n, k), Nat.mul(_, k))
  A.le_refl(Nat.mul(90n, k))

# ---- The belt's turn ----

# The lead item comes a step closer.
def due_slide(a: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +d: Nat, h: Due(a, m, k, 1n+e, left, 1n, d)) -> Due(a, m, k, e, left, 0n, d):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      Unit{}
    case 0n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{2n}, T.K{0n}}}}], [d, Nat.mul(e, k), k], (h, Unit{}), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{2n}, T.K{0n}}}}], [d, Nat.mul(e, k), k], (h, Unit{}), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      Unit{}
    case 2n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.K{0n}}}}}], [d, Nat.mul(e, k), k, Nat.mul(left, k)], (h, Unit{}), {==})
    case 3n 0n:
      Unit{}
    case 3n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.K{0n}}}}}], [d, Nat.mul(e, k), k, Nat.mul(left, k)], (h, Unit{}), {==})
    case 4n+b m:
      Unit{}

law stock_slide:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for s: Stock(k, g, l, a, left, d, n, 1n+e, f0, 1n)
  for +some: T.Le(1n, e)
  Stock(k, g, l, a, left, d, n, e, f0, 0n)

def stock_slide(k, g, l, a, left, d, n, e, f0, s, some):
  (one, ((line, cap), (due, (lo, hi)))) = s
  (one, ((line, cap), (due_slide(a, Nat.add(n, l), k, e, left, d, due), (some, A.le_trans(e, 1n+e, 29n, A.le_succ(e), hi)))))

# The lead item gets in.
def due_give(a: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +f1: Nat, +f0: Nat, +d: Nat, +one: T.Le(1n, e), +few: T.Le(Nat.mul(f1, k), Nat.mul(1n, k)),
  +rest: Rest(a, left), +cap: Cap(a, f0, k, d), h: Due(a, 1n+m, k, e, left, f1, d)) -> Due(1n+a, m, k, 29n, left, 0n, d):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{29n, T.V{1n}}}, T.Plus{T.Times{180n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{29n, T.V{1n}}}}, T.Plus{T.Times{180n, T.V{1n}}, T.V{3n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(e, k), Nat.mul(f1, k)], (h, (k_e(k, e, one), (few, Unit{}))), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n:
      Unit{}
    case 1n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{1n}}}}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{180n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(left, k)], (cap, (left_least(k, left, rest), Unit{})), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{29n, T.V{1n}}}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{29n, T.V{1n}}}}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f1, k)], (h, (k_e(k, e, one), (few, Unit{}))), {==})
    case 3n m:
      Unit{}
    case 4n+b m:
      Unit{}

def rest_give(a: Nat, +left: Nat, h: Rest(a, left)) -> Rest(1n+a, left):
  match a:
    case 0n:
      h
    case 1n:
      Unit{}
    case 2n+b:
      Unit{}

def cap_give(a: Nat, +f0: Nat, +k: Nat, +d: Nat, h: Cap(a, f0, k, d)) -> Cap(1n+a, f0, k, d):
  match a:
    case 0n:
      h
    case 1n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{180n, T.V{1n}}}], [d, k, Nat.mul(f0, k)], (h, Unit{}), {==})
    case 2n+b:
      h

law stock_give:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for +few: T.Le(Nat.mul(f1, k), Nat.mul(1n, k))
  for s: Stock(k, g, l, a, left, d, 1n+n, e, f0, f1)
  Stock(k, g, l, 1n+a, left, d, n, 29n, f0, 0n)

def stock_give(k, g, l, a, left, d, n, e, f0, f1, few, s):
  ((rest_, lf), ((line, cap_), (due, (lo_, hi)))) = s
  +rest = {rest_ : Rest(a, left)}
  +cap = {cap_ : Cap(a, f0, k, d)}
  +lo = {lo_ : T.Le(1n, e)}
  ((rest_give(a, left, rest), lf), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [d, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(left, k)], (line, Unit{}), {==}),
    cap_give(a, f0, k, d, cap)), (due_give(a, Nat.add(n, l), k, e, left, f1, f0, d, lo, few, rest, cap, due), ({==}, {==}))))

# The press is full: nothing is due.
law stock_hold:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for s: Stock(k, g, l, 4n+b, left, d, n, e, f0, f1)
  Stock(k, g, l, 4n+b, left, d, n, 1n, f0, 0n)

def stock_hold(k, g, l, b, left, d, n, e, f0, f1, s):
  (one, (two, (due, so))) = s
  (one, (two, (Unit{}, ({==}, {==}))))

# The belt is empty and nothing waits at the inlet.
def due_zero(a: Nat, +k: Nat, +e: Nat, +left: Nat, +f1: Nat, +d: Nat) -> Due(a, 0n, k, e, left, f1, d):
  match a:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n:
      Unit{}
    case 4n+b:
      Unit{}

def due_dry(+a: Nat, +m: Nat, +k: Nat, +e: Nat, +left: Nat, +f1: Nat, +d: Nat, +z: {m == 0n : Nat}) -> Due(a, m, k, e, left, f1, d):
  %Equal.sym(Nat, m, 0n, z) : Due(a, _, k, e, left, f1, d)
  due_zero(a, k, e, left, f1, d)

law stock_dry:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for +z: {l == 0n : Nat}
  for s: Stock(k, g, l, a, left, d, 0n, e, f0, f1)
  Stock(k, g, l, a, left, d, 0n, e, f0, 0n)

def stock_dry(k, g, l, a, left, d, e, f0, f1, z, s):
  (one, (two, (due, so))) = s
  (one, (two, (due_dry(a, l, k, e, left, 0n, d, z), so)))

# ---- The press's turn ----

def cap_wait(a: Nat, +f0: Nat, +k: Nat, +d: Nat, +few: T.Le(a, 1n), h: Cap(a, f0, k, d)) -> Cap(a, 0n, k, d):
  match a:
    case 0n:
      h
    case 1n:
      h
    case 2n+b:
      Empty.absurd(Cap(2n+b, 0n, k, d), M.clash(few))

# Too little coal for a craft.
law stock_wait:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for +few: T.Le(a, 1n)
  for s: Stock(k, g, l, a, left, d, n, e, f0, f1)
  Stock(k, g, l, a, left, d, n, e, 0n, f1)

def stock_wait(k, g, l, a, left, d, n, e, f0, f1, few, s):
  (one, ((line, cap), rest)) = s
  (one, ((line, cap_wait(a, f0, k, d, few, cap)), rest))

# y off d, or all of it.
def Lessened(+d: Nat, +y: Nat) -> Type:
  &c:Nat -> T.Le(d, Nat.add(c, y)) & (T.Le(Nat.add(c, y), d) | {c == 0n : Nat})

def lessen_if(+d: Nat, +y: Nat, h: {Nat.is_le(y, d) == True{} : Bool} | {Nat.is_lt(d, y) == True{} : Bool}) -> Lessened(d, y):
  match h:
    case Inl{x}:
      +e = {A.add_sub_of_le(y, d, x) : {Nat.add(y, Nat.sub(d, y)) == d : Nat}}
      +s = {Nat.sub(d, y) : Nat}
      +i = {Equal.trans(Nat, Nat.add(s, y), Nat.add(y, s), d, A.add_comm(s, y), e) : {Nat.add(s, y) == d : Nat}}
      (s, (A.le_of_eq(d, Nat.add(s, y), Equal.sym(Nat, Nat.add(s, y), d, i)), Inl{A.le_of_eq(Nat.add(s, y), d, i)}))
    case Inr{x}:
      (0n, (A.lt_le(d, y, x), Inr{{==}}))

def lessen(+d: Nat, +y: Nat) -> Lessened(d, y):
  lessen_if(d, y, A.le_or_gt(y, d))

# A tick of work that doesn't end the craft. In both ways to lessen d.
def due_work(b: Nat, m: Nat, +k: Nat, +e: Nat, +c: Nat, +f1: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(1n, k)), d), h: Due(2n+b, m, k, e, 1n+c, f1, d)) -> Due(2n+b, m, k, e, c, f1, v):
  match b m:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      Unit{}
    case 0n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{2n}}}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}}], [v, Nat.mul(e, k), k, Nat.mul(c, k), Nat.mul(f1, k), d], (le, (h, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{2n}}}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}}], [v, Nat.mul(e, k), k, Nat.mul(c, k), Nat.mul(f1, k), d], (le, (h, Unit{})), {==})
    case 2n+r m:
      Unit{}

# Nothing behind: nothing is due.
def due_none(a: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +f1: Nat, +hi: T.Le(e, 29n)) -> Due(a, m, k, e, left, f1, 0n):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      Unit{}
    case 0n 2n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{29n, T.V{1n}}}}, T.Plus{T.Times{180n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{29n, T.V{1n}}}], [Nat.mul(e, k), k, Nat.mul(f1, k)], (e_29(k, e, hi), Unit{}), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{180n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{29n, T.V{1n}}}], [Nat.mul(e, k), k, Nat.mul(f1, k)], (e_29(k, e, hi), Unit{}), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      Unit{}
    case 2n 2n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{29n, T.V{1n}}}}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{29n, T.V{1n}}}], [Nat.mul(e, k), k, Nat.mul(left, k), Nat.mul(f1, k)], (e_29(k, e, hi), Unit{}), {==})
    case 3n 0n:
      Unit{}
    case 3n 1n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{29n, T.V{1n}}}], [Nat.mul(e, k), k, Nat.mul(left, k), Nat.mul(f1, k)], (e_29(k, e, hi), Unit{}), {==})
    case 4n+b m:
      Unit{}

# The work done in a turn, y, and what is behind after it.
def Worked(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n: Nat, +e: Nat, +f1: Nat, +y: Nat) -> Type:
  &v:Nat -> M.Both(T.Le(d, Nat.add(v, y)), Stock(k, g, l, a, left, v, n, e, 0n, f1))

law stock_work:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f1: Nat
  for +some: T.Le(1n, c)
  for +s: Stock(k, g, l, 2n+b, 1n+c, d, n, e, 1n, f1)
  Worked(k, g, l, 2n+b, c, d, n, e, f1, Nat.mul(1n, k))

def stock_work_at(+k: Nat, +g: Nat, +l: Nat, +b: Nat, +c: Nat, +d: Nat, +n: Nat, +e: Nat, +f1: Nat, +some: T.Le(1n, c),
  x: Lessened(d, Nat.mul(1n, k)), s: Stock(k, g, l, 2n+b, 1n+c, d, n, e, 1n, f1)) -> Worked(k, g, l, 2n+b, c, d, n, e, f1, Nat.mul(1n, k)):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      ((rest, lf), ((line, cap), (due, (lo, hi_)))) = s
      +hi = {hi_ : T.Le(e, 29n)}
      (v, (less, ((Unit{}, some), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{7n}}, T.Claim{T.Plus{T.V{7n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{6n}}}}}], [v, k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(c, k), d], (le, (line, Unit{})), {==}),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [v, k, d], (le, (cap, Unit{})), {==})), (due_work(b, Nat.add(n, l), k, e, c, f1, d, v, le, due), (lo, hi))))))
    case Inr{+z}:
      ((rest, lf), ((line, cap), (due, (lo, hi_)))) = s
      +hi = {hi_ : T.Le(e, 29n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), ((Unit{}, some), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{90n, T.V{0n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, [], [k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(c, k)], Unit{}, {==}),
        T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{180n, T.V{0n}}, T.K{0n}}}, [], [k], Unit{}, {==})), (due_none(2n+b, Nat.add(n, l), k, e, c, f1, hi), (lo, hi))))))

def stock_work(k, g, l, b, c, d, n, e, f1, some, s):
  stock_work_at(k, g, l, b, c, d, n, e, f1, some, lessen(d, Nat.mul(1n, k)), s)

# The turn that ends the craft: all that was left counts as done.
def due_over(b: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +f1: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(left, k)), d), +low: T.Le(v, Nat.mul(180n, k)), +hi: T.Le(e, 29n), h: Due(2n+b, m, k, e, left, f1, d)) ->
    Due(b, m, k, e, 90n, f1, v):
  match b m:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      Unit{}
    case 0n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{4n}, T.V{3n}}}}], [v, Nat.mul(e, k), k, Nat.mul(f1, k), Nat.mul(left, k), d], (le, (h, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{4n}, T.V{3n}}}}], [v, Nat.mul(e, k), k, Nat.mul(f1, k), Nat.mul(left, k), d], (le, (h, Unit{})), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      Unit{}
    case 2n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.Times{90n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{180n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{29n, T.V{2n}}}], [v, Nat.mul(e, k), k, Nat.mul(f1, k)], (low, (e_29(k, e, hi), Unit{})), {==})
    case 3n 0n:
      Unit{}
    case 3n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.Times{90n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{180n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{29n, T.V{2n}}}], [v, Nat.mul(e, k), k, Nat.mul(f1, k)], (low, (e_29(k, e, hi), Unit{})), {==})
    case 4n+r m:
      Unit{}

def rest_new(b: Nat) -> Rest(b, 90n):
  match b:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n+r:
      Unit{}

def cap_new(b: Nat, +k: Nat, +d: Nat, +h: T.Le(d, Nat.mul(180n, k))) -> Cap(b, 0n, k, d):
  match b:
    case 0n:
      h
    case 1n:
      h
    case 2n+r:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.Times{180n, T.V{1n}}}], [d, k], (h, Unit{}), {==})

law stock_over:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f1: Nat
  for +s: Stock(k, g, l, 2n+b, left, d, n, e, 1n, f1)
  Worked(k, g, l, b, 90n, d, n, e, f1, Nat.mul(left, k))

def stock_over_at(+k: Nat, +g: Nat, +l: Nat, +b: Nat, +left: Nat, +d: Nat, +n: Nat, +e: Nat, +f1: Nat,
  x: Lessened(d, Nat.mul(left, k)), s: Stock(k, g, l, 2n+b, left, d, n, e, 1n, f1)) -> Worked(k, g, l, b, 90n, d, n, e, f1, Nat.mul(left, k)):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      ((rest, lf_), ((line, cap_), (due, (lo, hi_)))) = s
      +lf = {lf_ : T.Le(1n, left)}
      +cap = {cap_ : Cap(2n+b, 1n, k, d)}
      +hi = {hi_ : T.Le(e, 29n)}
      +low = {T.lin(T.Claim{T.V{0n}, T.Times{180n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}], [v, k, Nat.mul(left, k), d], (le, (cap, (A.mul_le_mul_r(1n, left, k, lf), Unit{}))), {==}) : T.Le(v, Nat.mul(180n, k))}
      (v, (less, ((rest_new(b), {==}), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Times{90n, T.V{1n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{7n}}, T.Claim{T.Plus{T.V{7n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [v, k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(left, k), d], (le, (line, Unit{})), {==}),
        cap_new(b, k, v, low)), (due_over(b, Nat.add(n, l), k, e, left, f1, d, v, le, low, hi, due), (lo, hi))))))
    case Inr{+z}:
      ((rest, lf_), ((line, cap_), (due, (lo, hi_)))) = s
      +lf = {lf_ : T.Le(1n, left)}
      +cap = {cap_ : Cap(2n+b, 1n, k, d)}
      +hi = {hi_ : T.Le(e, 29n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(left, k)))
        less), ((rest_new(b), {==}), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{90n, T.V{0n}}}, T.Plus{T.Times{45n, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Times{90n, T.V{0n}}}}}, [], [k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g], Unit{}, {==}),
        cap_new(b, k, 0n, A.zero_le(Nat.mul(180n, k)))), (due_none(b, Nat.add(n, l), k, e, 90n, f1, hi), (lo, hi))))))

def stock_over(k, g, l, b, left, d, n, e, f1, s):
  stock_over_at(k, g, l, b, left, d, n, e, f1, lessen(d, Nat.mul(left, k)), s)

# ---- The start of a tick ----

# An item goes from the inlet onto the belt.
law stock_load:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for s: Stock(k, g, 1n+l, a, left, d, n, e, f0, f1)
  Stock(k, g, l, a, left, d, 1n+n, e, f0, f1)

def stock_load(k, g, l, a, left, d, n, e, f0, f1, s):
  (one, ((line, cap), (due, so))) = s
  (one, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [d, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(left, k)], (line, Unit{}), {==}), cap),
    ((%A.add_succ(n, l) : Due(a, _, k, e, left, f1, d)
      due), so)))

# With too little coal on its way the work isn't far behind.
def due_new(a: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +g: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +hi: T.Le(e, 29n), +rest: Rest(a, left),
  +line: T.Le(Nat.add(d, Nat.mul(90n, k)), Nat.add(Nat.mul(45n, Nat.add(Nat.mul(a, k), Nat.mul(m, k))), Nat.add(g, Nat.mul(left, k)))), h: Due(a, m, k, e, left, 0n, d)) -> Due(a, 1n+m, k, e, left, 1n, Nat.add(d, x)):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{3n}}}, T.Plus{T.Times{45n, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.K{0n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Times{90n, T.V{3n}}}, T.Claim{T.V{4n}, T.Times{45n, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{29n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, g, Nat.mul(left, k)], (line, (left_most(k, left, rest), (hg, (e_29(k, e, hi), (hx, Unit{}))))), {==})
    case 0n 2n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k], (h, (hx, Unit{})), {==})
    case 1n 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{3n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Times{90n, T.V{3n}}}, T.Claim{T.V{4n}, T.Times{45n, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{29n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, g, Nat.mul(left, k)], (line, (left_most(k, left, rest), (hg, (e_29(k, e, hi), (hx, Unit{}))))), {==})
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k], (h, (hx, Unit{})), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{3n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{3n}, T.K{0n}}}, T.Plus{T.V{3n}, T.K{0n}}}}, T.Plus{T.V{5n}, T.V{4n}}}}, T.Claim{T.V{5n}, T.Times{45n, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{29n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(left, k), g], (line, (hg, (e_29(k, e, hi), (hx, Unit{})))), {==})
    case 2n 2n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(left, k)], (h, (hx, Unit{})), {==})
    case 3n 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{3n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{3n}, T.Plus{T.V{3n}, T.K{0n}}}}, T.K{0n}}}, T.Plus{T.V{5n}, T.V{4n}}}}, T.Claim{T.V{5n}, T.Times{45n, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{29n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(left, k), g], (line, (hg, (e_29(k, e, hi), (hx, Unit{})))), {==})
    case 3n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(left, k)], (h, (hx, Unit{})), {==})
    case 4n+b m:
      Unit{}

def due_old(a: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), h: Due(a, m, k, e, left, 0n, d)) -> Due(a, m, k, e, left, 1n, Nat.add(d, x)):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      Unit{}
    case 0n 2n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k], (h, (hx, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k], (h, (hx, Unit{})), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      Unit{}
    case 2n 2n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{29n, T.V{3n}}}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(left, k)], (h, (hx, Unit{})), {==})
    case 3n 0n:
      Unit{}
    case 3n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{180n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(left, k)], (h, (hx, Unit{})), {==})
    case 4n+b m:
      Unit{}

def cap_day(a: Nat, m: Nat, +k: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +g: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +lo: T.Le(1n, e), +rest: Rest(a, left),
  +line: T.Le(Nat.add(d, Nat.mul(90n, k)), Nat.add(Nat.mul(45n, Nat.add(Nat.mul(a, k), Nat.mul(m, k))), Nat.add(g, Nat.mul(left, k)))), +cap: Cap(a, 0n, k, d), h: Due(a, m, k, e, left, 0n, d)) -> Cap(a, 1n, k, Nat.add(d, x)):
  match a m:
    case 0n 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{180n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{2n}}}, T.Plus{T.Times{45n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{90n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, g, Nat.mul(left, k)], (line, (left_most(k, left, rest), (hg, (hx, Unit{})))), {==})
    case 0n 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{180n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{2n}}}, T.Plus{T.Times{45n, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{90n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, g, Nat.mul(left, k)], (line, (left_most(k, left, rest), (hg, (hx, Unit{})))), {==})
    case 0n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{180n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{29n, T.V{2n}}}}, T.Plus{T.Times{180n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, Nat.mul(e, k)], (h, (hx, Unit{})), {==})
    case 1n 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{180n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{2n}}}, T.Plus{T.Times{45n, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{90n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, g, Nat.mul(left, k)], (line, (left_most(k, left, rest), (hg, (hx, Unit{})))), {==})
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{180n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Times{180n, T.V{2n}}, T.K{0n}}}, T.Claim{T.Times{1n, T.V{2n}}, T.V{3n}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, Nat.mul(e, k)], (h, (k_e(k, e, lo), (hx, Unit{}))), {==})
    case 2n+b m:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{180n, T.V{2n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==})

# What the supply owes after an item came (b = 1) or not (b = 0).
def Owing(b: Nat, +k: Nat, +x: Nat, +g: Nat, +h: Nat) -> Data:
  T.Le(Nat.add(g, x), Nat.add(h, Nat.mul(45n, Nat.mul(b, k))))

def line_sum(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n: Nat, h: Line(k, g, l, a, left, d, n)) -> T.Le(Nat.add(d, Nat.mul(90n, k)), Nat.add(Nat.mul(45n, Nat.add(Nat.mul(a, k), Nat.mul(Nat.add(n, l), k))), Nat.add(g, Nat.mul(left, k)))):
  %Equal.sym(Nat, Nat.mul(Nat.add(n, l), k), Nat.add(Nat.mul(n, k), Nat.mul(l, k)), A.add_mul(n, l, k)) : T.Le(Nat.add(d, Nat.mul(90n, k)), Nat.add(Nat.mul(45n, Nat.add(Nat.mul(a, k), _)), Nat.add(g, Nat.mul(left, k))))
  h

# A new tick asks for x, at most a tick of work, and b items came.
law stock_day:
  for b: Bool
  for +k: Nat
  for +g: Nat
  for +h: Nat
  for +x: Nat
  for +l: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +hx: T.Le(x, Nat.mul(1n, k))
  for +hg: T.Le(g, Nat.mul(45n, k))
  for +owe: Owing(M.ones(b), k, x, g, h)
  for +s: Stock(k, g, l, a, left, d, n, e, 0n, 0n)
  Stock(k, h, Nat.add(M.ones(b), l), a, left, Nat.add(d, x), n, e, 1n, 1n)

def stock_day(b, k, g, h, x, l, a, left, d, n, e, hx, hg, owe, s):
  match b:
    case True{}:
      ((rest_, lf), ((line_, cap_), (due_, (lo_, hi_)))) = s
      +rest = {rest_ : Rest(a, left)}
      +line = {line_ : Line(k, g, l, a, left, d, n)}
      +cap = {cap_ : Cap(a, 0n, k, d)}
      +due = {due_ : Due(a, Nat.add(n, l), k, e, left, 0n, d)}
      +lo = {lo_ : T.Le(1n, e)}
      +hi = {hi_ : T.Le(e, 29n)}
      +ls = {line_sum(k, g, l, a, left, d, n, line) : T.Le(Nat.add(d, Nat.mul(90n, k)), Nat.add(Nat.mul(45n, Nat.add(Nat.mul(a, k), Nat.mul(Nat.add(n, l), k))), Nat.add(g, Nat.mul(left, k))))}
      +cp = {cap_day(a, Nat.add(n, l), k, e, left, d, x, g, hx, hg, lo, rest, ls, cap, due) : Cap(a, 1n, k, Nat.add(d, x))}
      ((rest, lf), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{90n, T.V{2n}}}, T.Plus{T.Times{45n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{2n}}}, T.Plus{T.Times{45n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{8n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{6n}, T.Times{45n, T.Plus{T.V{2n}, T.K{0n}}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), h, Nat.mul(left, k), g], (line, (owe, Unit{})), {==}), cp),
        ((%Equal.sym(Nat, Nat.add(n, 1n+l), 1n+Nat.add(n, l), A.add_succ(n, l)) : Due(a, _, k, e, left, 1n, Nat.add(d, x))
          due_new(a, Nat.add(n, l), k, e, left, d, x, g, hx, hg, hi, rest, ls, due)), (lo, hi))))
    case False{}:
      ((rest_, lf), ((line_, cap_), (due_, (lo_, hi_)))) = s
      +rest = {rest_ : Rest(a, left)}
      +line = {line_ : Line(k, g, l, a, left, d, n)}
      +cap = {cap_ : Cap(a, 0n, k, d)}
      +due = {due_ : Due(a, Nat.add(n, l), k, e, left, 0n, d)}
      +lo = {lo_ : T.Le(1n, e)}
      +hi = {hi_ : T.Le(e, 29n)}
      +ls = {line_sum(k, g, l, a, left, d, n, line) : T.Le(Nat.add(d, Nat.mul(90n, k)), Nat.add(Nat.mul(45n, Nat.add(Nat.mul(a, k), Nat.mul(Nat.add(n, l), k))), Nat.add(g, Nat.mul(left, k))))}
      +cp = {cap_day(a, Nat.add(n, l), k, e, left, d, x, g, hx, hg, lo, rest, ls, cap, due) : Cap(a, 1n, k, Nat.add(d, x))}
      ((rest, lf), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{90n, T.V{2n}}}, T.Plus{T.Times{45n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{2n}}}, T.Plus{T.Times{45n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{8n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{6n}, T.Times{45n, T.K{0n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), h, Nat.mul(left, k), g], (line, (owe, Unit{})), {==}), cp),
        (due_old(a, Nat.add(n, l), k, e, left, d, x, hx, due), (lo, hi))))

def cap_most(a: Nat, +k: Nat, +d: Nat, h: Cap(a, 1n, k, d)) -> T.Le(d, Nat.add(Nat.mul(180n, k), k)):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{180n, T.V{1n}}}], [d, k], (h, Unit{}), {==})
    case 1n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{180n, T.V{1n}}}], [d, k], (h, Unit{}), {==})
    case 2n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [d, k], (h, Unit{}), {==})

def due_same(a: Nat, m: Nat, r: Nat, +k: Nat, +e: Nat, +left: Nat, +f1: Nat, +d: Nat, h: Due(a, 2n+m, k, e, left, f1, d)) -> Due(a, 2n+r, k, e, left, f1, d):
  match a:
    case 0n:
      h
    case 1n:
      h
    case 2n:
      h
    case 3n:
      h
    case 4n+b:
      Unit{}

# The inlet is full, so the supply owes nothing, and at most five items wait.
law stock_full:
  for +k: Nat
  for +g: Nat
  for +r: Nat
  for +a: Nat
  for +left: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +s: Stock(k, g, 5n+r, a, left, d, 1n+n, e, 1n, 1n)
  Stock(k, 0n, 5n, a, left, d, 1n+n, e, 1n, 1n)

def stock_full(k, g, r, a, left, d, n, e, s):
  ((rest, lf_), ((line, cap_), (due, so))) = s
  +lf = {lf_ : T.Le(1n, left)}
  +cap = {cap_ : Cap(a, 1n, k, d)}
  ((rest, lf), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.Times{45n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.Times{5n, T.V{1n}}}}}, T.Plus{T.K{0n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{180n, T.V{1n}}, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{4n}}], [d, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(left, k)], (cap_most(a, k, d, cap), (A.mul_le_mul_r(1n, left, k, lf), Unit{})), {==}), cap),
    ((%Equal.sym(Nat, Nat.add(n, 5n), 1n+Nat.add(n, 4n), A.add_succ(n, 4n)) : Due(a, 1n+_, k, e, left, 1n, d)
      due_same(a, Nat.add(n, 4n+r), Nat.add(n, 4n), k, e, left, 1n, d,
        (%A.add_succ(n, 4n+r) : Due(a, 1n+_, k, e, left, 1n, d)
          due))), so)))

# ---- What is delivered ----

# base: what was asked for before this tick, with what is asked in it. s: how
# many were sold or are on their way out.
def Paid(+k: Nat, +base: Nat, +left: Nat, +d: Nat, +s: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(left, k)), Nat.add(d, Nat.add(Nat.mul(90n, k), Nat.mul(90n, Nat.mul(s, k)))))

def paid_work(+k: Nat, +base: Nat, +c: Nat, +d: Nat, +v: Nat, +s: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), h: Paid(k, base, 1n+c, d, s)) -> Paid(k, base, c, v, s):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{90n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.Plus{T.V{5n}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{90n, T.V{4n}}}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}], [base, Nat.mul(c, k), v, k, Nat.mul(s, k), d], (h, (le, Unit{})), {==})

def paid_over(+k: Nat, +base: Nat, +left: Nat, +d: Nat, +v: Nat, +s: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(left, k))), h: Paid(k, base, left, d, s)) -> Paid(k, base, 90n, v, 1n+s):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{90n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{90n, T.Plus{T.V{1n}, T.V{3n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{90n, T.V{3n}}}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}], [base, k, v, Nat.mul(s, k), Nat.mul(left, k), d], (h, (le, Unit{})), {==})

def paid_day(+k: Nat, +base: Nat, +left: Nat, +d: Nat, +x: Nat, +s: Nat, h: Paid(k, base, left, d, s)) -> Paid(k, Nat.add(base, x), left, Nat.add(d, x), s):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.Times{90n, T.V{4n}}, T.Times{90n, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Times{90n, T.V{4n}}, T.Times{90n, T.V{5n}}}}}], [base, x, Nat.mul(left, k), d, k, Nat.mul(s, k)], (h, Unit{}), {==})

# Nothing done, nothing asked.
def stock_start(+k: Nat) -> Stock(k, 0n, 0n, 0n, 90n, 0n, 0n, 29n, 0n, 0n):
  (({==}, {==}), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{90n, T.V{0n}}}, T.Plus{T.Times{45n, T.Plus{T.K{0n}, T.Plus{T.K{0n}, T.K{0n}}}}, T.Plus{T.K{0n}, T.Times{90n, T.V{0n}}}}}, [], [k], Unit{}, {==}), A.zero_le(Nat.mul(180n, k))), (Unit{}, ({==}, {==}))))

def paid_start(+k: Nat) -> Paid(k, 0n, 90n, 0n, 0n):
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{90n, T.V{0n}}}, T.Plus{T.K{0n}, T.Plus{T.Times{90n, T.V{0n}}, T.Times{90n, T.K{0n}}}}}, [], [k], Unit{}, {==})

# At the end: all that was asked for, but for at most 270 ticks of work, is out.
def paid_end(a: Nat, +k: Nat, +base: Nat, +left: Nat, +d: Nat, +s: Nat, +cap: Cap(a, 0n, k, d), h: Paid(k, base, left, d, s)) -> T.Le(base, Nat.add(Nat.mul(90n, Nat.mul(s, k)), Nat.mul(270n, k))):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{270n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{90n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Times{180n, T.V{2n}}}], [base, Nat.mul(s, k), k, Nat.mul(left, k), d], (h, (cap, Unit{})), {==})
    case 1n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{270n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{90n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Times{180n, T.V{2n}}}], [base, Nat.mul(s, k), k, Nat.mul(left, k), d], (h, (cap, Unit{})), {==})
    case 2n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{270n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{90n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Plus{T.Times{180n, T.V{2n}}, T.K{0n}}}], [base, Nat.mul(s, k), k, Nat.mul(left, k), d], (h, (cap, Unit{})), {==})
