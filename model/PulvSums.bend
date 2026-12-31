import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./Timing.bend as T

# The sums behind one pulverizer fed through a sorter, without the machine.
# Written by explore/pulver/proof/pre.py from sums.src, after PressSums of
# claude/bend2-graphite.
#
# k is one working tick, in a unit that makes everything whole. One scrap is a
# craft, 40 ticks of work.
#   a: scrap in the pulverizer, n: scrap on its belt, l: scrap waiting at the inlet.
#   w: the craft doesn't end in the next w ticks (39 if there is no craft).
#   e: visits of the belt until its lead item gets in, at most. Then every next
#     one needs 29 at most.
#   d: how far the work is behind what is asked for.
#   g: what the supply still owes, at most one scrap.
#   f0, f1: 1 if the pulverizer, the belt still has its turn in this tick, else 0.
# d never gets above 80 ticks (Cap): the work lags at most what is in the print
# and still owed (Line), and before the pulverizer runs dry, the scrap it waits
# for comes in time (Due).


def Rest(a: Nat, +w: Nat) -> Data:
  match a:
    case 0n:
      {w == 39n : Nat}
    case 1n+b:
      Unit

def Line(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat) -> Data:
  T.Le(Nat.add(d, Nat.mul(39n, k)), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.add(Nat.mul(n, k), Nat.mul(l, k)))), Nat.add(g, Nat.mul(w, k))))

def Cap(a: Nat, +f0: Nat, +k: Nat, +d: Nat) -> Data:
  match a:
    case 0n:
      T.Le(d, Nat.mul(80n, k))
    case 1n+b:
      T.Le(d, Nat.add(Nat.mul(80n, k), Nat.mul(f0, k)))

# m: all the scrap on its way, n + l.
def Due(a: Nat, m: Nat, +k: Nat, +e: Nat, +w: Nat, +f1: Nat, +d: Nat) -> Data:
  match a:
    case 0n:
      match m:
        case 0n:
          Unit
        case 1n+r:
          T.Le(Nat.add(d, Nat.mul(e, k)), Nat.add(Nat.mul(80n, k), Nat.mul(f1, k)))
    case 1n:
      match m:
        case 0n:
          Unit
        case 1n+r:
          T.Le(Nat.add(d, Nat.mul(e, k)), Nat.add(Nat.mul(80n, k), Nat.add(Nat.mul(w, k), Nat.mul(f1, k))))
    case 2n+b:
      Unit

def Soon(+e: Nat) -> Data:
  M.Both(T.Le(1n, e), T.Le(e, 29n))

def Stock(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat) -> Data:
  M.Both(Rest(a, w), M.Both(M.Both(Line(k, g, l, a, w, d, n), Cap(a, f0, k, d)), M.Both(Due(a, Nat.add(n, l), k, e, w, f1, d), Soon(e))))

# ---- Small steps ----

def k_e(+k: Nat, +e: Nat, +h: T.Le(1n, e)) -> T.Le(Nat.mul(1n, k), Nat.mul(e, k)):
  A.mul_le_mul_r(1n, e, k, h)

def e_29(+k: Nat, +e: Nat, +h: T.Le(e, 29n)) -> T.Le(Nat.mul(e, k), Nat.mul(29n, k)):
  A.mul_le_mul_r(e, 29n, k, h)

def w_most(+k: Nat, +w: Nat, +h: {w == 39n : Nat}) -> T.Le(Nat.mul(w, k), Nat.mul(39n, k)):
  %Equal.sym(Nat, w, 39n, h) : T.Le(Nat.mul(_, k), Nat.mul(39n, k))
  A.le_refl(Nat.mul(39n, k))

def w_least(+k: Nat, +w: Nat, +h: {w == 39n : Nat}) -> T.Le(Nat.mul(39n, k), Nat.mul(w, k)):
  %Equal.sym(Nat, w, 39n, h) : T.Le(Nat.mul(39n, k), Nat.mul(_, k))
  A.le_refl(Nat.mul(39n, k))

# ---- The belt's turn ----

# The lead item comes a step closer.
def due_slide(a: Nat, m: Nat, +k: Nat, +e: Nat, +w: Nat, +d: Nat, h: Due(a, m, k, 1n+e, w, 1n, d)) -> Due(a, m, k, e, w, 0n, d):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{2n}, T.K{0n}}}}], [d, Nat.mul(e, k), k], (h, Unit{}), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.K{0n}}}}}], [d, Nat.mul(e, k), k, Nat.mul(w, k)], (h, Unit{}), {==})
    case 2n+b m:
      Unit{}

law stock_slide:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for s: Stock(k, g, l, a, w, d, n, 1n+e, f0, 1n)
  for +some: T.Le(1n, e)
  Stock(k, g, l, a, w, d, n, e, f0, 0n)

def stock_slide(k, g, l, a, w, d, n, e, f0, s, some):
  (one, (two, (due, (lo, hi)))) = s
  (one, (two, (due_slide(a, Nat.add(n, l), k, e, w, d, due), (some, A.le_trans(e, 1n+e, 29n, A.le_succ(e), hi)))))

# The lead item gets in.
def due_give(a: Nat, m: Nat, +k: Nat, +w: Nat, +f0: Nat, +d: Nat, +rest: Rest(a, w), +cap: Cap(a, f0, k, d)) -> Due(1n+a, m, k, 29n, w, 0n, d):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{29n, T.V{1n}}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}, T.Claim{T.Times{39n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(w, k)], (cap, (w_least(k, w, rest), Unit{})), {==})
    case 1n+b m:
      Unit{}

def cap_give(a: Nat, +f0: Nat, +k: Nat, +d: Nat, h: Cap(a, f0, k, d)) -> Cap(1n+a, f0, k, d):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}], [d, k, Nat.mul(f0, k)], (h, Unit{}), {==})
    case 1n+b:
      h

law stock_give:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for s: Stock(k, g, l, a, w, d, 1n+n, e, f0, f1)
  Stock(k, g, l, 1n+a, w, d, n, 29n, f0, 0n)

def stock_give(k, g, l, a, w, d, n, e, f0, f1, s):
  (rest_, ((line, cap_), more)) = s
  +rest = {rest_ : Rest(a, w)}
  +cap = {cap_ : Cap(a, f0, k, d)}
  (Unit{}, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [d, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(w, k)], (line, Unit{}), {==}),
    cap_give(a, f0, k, d, cap)), (due_give(a, Nat.add(n, l), k, w, f0, d, rest, cap), ({==}, {==}))))

# The pulverizer is full: nothing is due.
law stock_hold:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for s: Stock(k, g, l, 2n+b, w, d, n, e, f0, f1)
  Stock(k, g, l, 2n+b, w, d, n, 1n, f0, 0n)

def stock_hold(k, g, l, b, w, d, n, e, f0, f1, s):
  (one, (two, more)) = s
  (one, (two, (Unit{}, ({==}, {==}))))

# The belt is empty and nothing waits at the inlet.
def due_zero(a: Nat, +k: Nat, +e: Nat, +w: Nat, +f1: Nat, +d: Nat) -> Due(a, 0n, k, e, w, f1, d):
  match a:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n+b:
      Unit{}

def due_dry(+a: Nat, +m: Nat, +k: Nat, +e: Nat, +w: Nat, +f1: Nat, +d: Nat, +z: {m == 0n : Nat}) -> Due(a, m, k, e, w, f1, d):
  %Equal.sym(Nat, m, 0n, z) : Due(a, _, k, e, w, f1, d)
  due_zero(a, k, e, w, f1, d)

law stock_dry:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for +f2: Nat
  for +z: {l == 0n : Nat}
  for s: Stock(k, g, l, a, w, d, 0n, e, f0, f1)
  Stock(k, g, l, a, w, d, 0n, e, f0, f2)

def stock_dry(k, g, l, a, w, d, e, f0, f1, f2, z, s):
  (one, (two, (due, so))) = s
  (one, (two, (due_dry(a, l, k, e, w, f2, d, z), so)))

# ---- The pulverizer's turn ----

def cap_low(a: Nat, +f0: Nat, +k: Nat, +d: Nat, +low: T.Le(d, Nat.mul(80n, k))) -> Cap(a, f0, k, d):
  match a:
    case 0n:
      low
    case 1n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}], [d, k, Nat.mul(f0, k)], (low, Unit{}), {==})

# No work in this turn: no scrap, or no power yet in the first tick.
law stock_wait:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for +low: T.Le(d, Nat.mul(80n, k))
  for s: Stock(k, g, l, a, w, d, n, e, f0, f1)
  Stock(k, g, l, a, w, d, n, e, 0n, f1)

def stock_wait(k, g, l, a, w, d, n, e, f0, f1, low, s):
  (one, ((line, cap), more)) = s
  (one, ((line, cap_low(a, 0n, k, d, low)), more))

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

# w goes down by one, but not below 0.
def w_down(w: Nat, +k: Nat) -> T.Le(Nat.mul(w, k), Nat.add(Nat.mul(A.pred(w), k), Nat.mul(1n, k))):
  match w:
    case 0n:
      A.zero_le(Nat.add(Nat.mul(0n, k), Nat.mul(1n, k)))
    case 1n++c:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.Times{1n, T.V{0n}}}}, [], [k, Nat.mul(c, k)], Unit{}, {==})

# A tick of work inside a craft.
def due_work(b: Nat, m: Nat, +k: Nat, +e: Nat, +w: Nat, +f1: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(1n, k)), d), h: Due(1n+b, m, k, e, w, f1, d)) -> Due(1n+b, m, k, e, A.pred(w), f1, v):
  match b m:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{2n}}}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{6n}, T.V{4n}}}}, T.Claim{T.V{6n}, T.Plus{T.V{3n}, T.Times{1n, T.V{2n}}}}], [v, Nat.mul(e, k), k, Nat.mul(A.pred(w), k), Nat.mul(f1, k), d, Nat.mul(w, k)], (le, (h, (w_down(w, k), Unit{}))), {==})
    case 1n+r m:
      Unit{}

# Nothing behind: nothing is due.
def due_none(a: Nat, m: Nat, +k: Nat, +e: Nat, +w: Nat, +f1: Nat, +hi: T.Le(e, 29n)) -> Due(a, m, k, e, w, f1, 0n):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{80n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{29n, T.V{1n}}}], [Nat.mul(e, k), k, Nat.mul(f1, k)], (e_29(k, e, hi), Unit{}), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{29n, T.V{1n}}}], [Nat.mul(e, k), k, Nat.mul(w, k), Nat.mul(f1, k)], (e_29(k, e, hi), Unit{}), {==})
    case 2n+b m:
      Unit{}

# After a tick of work: at most that tick is off what is behind.
def Worked(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f1: Nat) -> Type:
  &v:Nat -> M.Both(T.Le(d, Nat.add(v, Nat.mul(1n, k))), Stock(k, g, l, a, w, v, n, e, 0n, f1))

law stock_work:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f1: Nat
  for s: Stock(k, g, l, 1n+b, w, d, n, e, 1n, f1)
  Worked(k, g, l, 1n+b, A.pred(w), d, n, e, f1)

def stock_work_at(+k: Nat, +g: Nat, +l: Nat, +b: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f1: Nat,
  x: Lessened(d, Nat.mul(1n, k)), s: Stock(k, g, l, 1n+b, w, d, n, e, 1n, f1)) -> Worked(k, g, l, 1n+b, A.pred(w), d, n, e, f1):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      (rest, ((line, cap), (due, so))) = s
      (v, (less, (Unit{}, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{7n}}, T.Claim{T.Plus{T.V{7n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{8n}}}}, T.Claim{T.V{8n}, T.Plus{T.V{6n}, T.Times{1n, T.V{1n}}}}], [v, k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(A.pred(w), k), d, Nat.mul(w, k)], (le, (line, (w_down(w, k), Unit{}))), {==}),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [v, k, d], (le, (cap, Unit{})), {==})), (due_work(b, Nat.add(n, l), k, e, w, f1, d, v, le, due), so)))))
    case Inr{+z}:
      (rest, (two, (due, (lo, hi_)))) = s
      +hi = {hi_ : T.Le(e, 29n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), (Unit{}, ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{39n, T.V{0n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, [], [k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(A.pred(w), k)], Unit{}, {==}),
        T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{80n, T.V{0n}}, T.K{0n}}}, [], [k], Unit{}, {==})), (due_none(1n+b, Nat.add(n, l), k, e, A.pred(w), f1, hi), (lo, hi))))))

def stock_work(k, g, l, b, w, d, n, e, f1, s):
  stock_work_at(k, g, l, b, w, d, n, e, f1, lessen(d, Nat.mul(1n, k)), s)

# The tick that ends the craft: no more ticks were sure to follow.
def due_over(b: Nat, m: Nat, +k: Nat, +e: Nat, +f1: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(1n, k)), d), +low: T.Le(v, Nat.mul(80n, k)), +hi: T.Le(e, 29n), h: Due(1n+b, m, k, e, 0n, f1, d)) ->
    Due(b, m, k, e, 39n, f1, v):
  match b m:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{2n}}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.K{0n}, T.V{3n}}}}], [v, Nat.mul(e, k), k, Nat.mul(f1, k), d], (le, (h, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.Times{39n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{29n, T.V{2n}}}], [v, Nat.mul(e, k), k, Nat.mul(f1, k)], (low, (e_29(k, e, hi), Unit{})), {==})
    case 2n+r m:
      Unit{}

def rest_new(b: Nat) -> Rest(b, 39n):
  match b:
    case 0n:
      {==}
    case 1n+r:
      Unit{}

law stock_over:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +b: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f1: Nat
  for s: Stock(k, g, l, 1n+b, 0n, d, n, e, 1n, f1)
  Worked(k, g, l, b, 39n, d, n, e, f1)

def stock_over_at(+k: Nat, +g: Nat, +l: Nat, +b: Nat, +d: Nat, +n: Nat, +e: Nat, +f1: Nat,
  x: Lessened(d, Nat.mul(1n, k)), s: Stock(k, g, l, 1n+b, 0n, d, n, e, 1n, f1)) -> Worked(k, g, l, b, 39n, d, n, e, f1):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      (rest, ((line, cap_), (due, (lo, hi_)))) = s
      +cap = {cap_ : Cap(1n+b, 1n, k, d)}
      +hi = {hi_ : T.Le(e, 29n)}
      +low = {T.lin(T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [v, k, d], (le, (cap, Unit{})), {==}) : T.Le(v, Nat.mul(80n, k))}
      (v, (less, (rest_new(b), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Times{39n, T.V{1n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.K{0n}}}}], [v, k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g, d], (le, (line, Unit{})), {==}),
        cap_low(b, 0n, k, v, low)), (due_over(b, Nat.add(n, l), k, e, f1, d, v, le, low, hi, due), (lo, hi))))))
    case Inr{+z}:
      (rest, (two, (due, (lo, hi_)))) = s
      +hi = {hi_ : T.Le(e, 29n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), (rest_new(b), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{39n, T.V{0n}}}, T.Plus{T.Times{40n, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Times{39n, T.V{0n}}}}}, [], [k, Nat.mul(b, k), Nat.mul(n, k), Nat.mul(l, k), g], Unit{}, {==}),
        cap_low(b, 0n, k, 0n, A.zero_le(Nat.mul(80n, k)))), (due_none(b, Nat.add(n, l), k, e, 39n, f1, hi), (lo, hi))))))

def stock_over(k, g, l, b, d, n, e, f1, s):
  stock_over_at(k, g, l, b, d, n, e, f1, lessen(d, Nat.mul(1n, k)), s)

# ---- The start of a tick ----

# An item goes from the inlet onto the belt.
law stock_load:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +f0: Nat
  for +f1: Nat
  for s: Stock(k, g, 1n+l, a, w, d, n, e, f0, f1)
  Stock(k, g, l, a, w, d, 1n+n, e, f0, f1)

def stock_load(k, g, l, a, w, d, n, e, f0, f1, s):
  (one, ((line, cap), (due, so))) = s
  (one, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [d, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), g, Nat.mul(w, k)], (line, Unit{}), {==}), cap),
    ((%A.add_succ(n, l) : Due(a, _, k, e, w, f1, d)
      due), so)))

# With no scrap on its way the work isn't far behind.
def due_new(a: Nat, m: Nat, +k: Nat, +e: Nat, +w: Nat, +d: Nat, +x: Nat, +g: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +hi: T.Le(e, 29n), +rest: Rest(a, w),
  +line: T.Le(Nat.add(d, Nat.mul(39n, k)), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.mul(m, k))), Nat.add(g, Nat.mul(w, k)))), h: Due(a, m, k, e, w, 0n, d)) -> Due(a, 1n+m, k, e, w, 1n, Nat.add(d, x)):
  match a m:
    case 0n 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{3n}}}, T.Plus{T.Times{40n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Times{39n, T.V{3n}}}, T.Claim{T.V{4n}, T.Times{40n, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{29n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, g, Nat.mul(w, k)], (line, (w_most(k, w, rest), (hg, (e_29(k, e, hi), (hx, Unit{}))))), {==})
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k], (h, (hx, Unit{})), {==})
    case 1n 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{3n}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.V{5n}, T.V{4n}}}}, T.Claim{T.V{5n}, T.Times{40n, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{29n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(w, k), g], (line, (hg, (e_29(k, e, hi), (hx, Unit{})))), {==})
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(w, k)], (h, (hx, Unit{})), {==})
    case 2n+b m:
      Unit{}

def due_old(a: Nat, m: Nat, +k: Nat, +e: Nat, +w: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), h: Due(a, m, k, e, w, 0n, d)) -> Due(a, m, k, e, w, 1n, Nat.add(d, x)):
  match a m:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k], (h, (hx, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{3n}}}], [d, x, Nat.mul(e, k), k, Nat.mul(w, k)], (h, (hx, Unit{})), {==})
    case 2n+b m:
      Unit{}

def cap_day(a: Nat, m: Nat, +k: Nat, +e: Nat, +w: Nat, +d: Nat, +x: Nat, +g: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +lo: T.Le(1n, e), +rest: Rest(a, w),
  +line: T.Le(Nat.add(d, Nat.mul(39n, k)), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.mul(m, k))), Nat.add(g, Nat.mul(w, k)))), +cap: Cap(a, 0n, k, d), h: Due(a, m, k, e, w, 0n, d)) -> Cap(a, 1n, k, Nat.add(d, x)):
  match a m:
    case 0n 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{80n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{39n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{40n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, g, Nat.mul(w, k)], (line, (w_most(k, w, rest), (hg, (hx, Unit{})))), {==})
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{80n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Times{80n, T.V{2n}}, T.K{0n}}}, T.Claim{T.Times{1n, T.V{2n}}, T.V{3n}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, Nat.mul(e, k)], (h, (k_e(k, e, lo), (hx, Unit{}))), {==})
    case 1n+b m:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==})

# What the supply owes after an item came (b = 1) or not (b = 0).
def Owing(b: Nat, +k: Nat, +x: Nat, +g: Nat, +h: Nat) -> Data:
  T.Le(Nat.add(g, x), Nat.add(h, Nat.mul(40n, Nat.mul(b, k))))

def line_sum(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, h: Line(k, g, l, a, w, d, n)) -> T.Le(Nat.add(d, Nat.mul(39n, k)), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.mul(Nat.add(n, l), k))), Nat.add(g, Nat.mul(w, k)))):
  %Equal.sym(Nat, Nat.mul(Nat.add(n, l), k), Nat.add(Nat.mul(n, k), Nat.mul(l, k)), A.add_mul(n, l, k)) : T.Le(Nat.add(d, Nat.mul(39n, k)), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), _)), Nat.add(g, Nat.mul(w, k))))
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
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +hx: T.Le(x, Nat.mul(1n, k))
  for +hg: T.Le(g, Nat.mul(40n, k))
  for +owe: Owing(M.ones(b), k, x, g, h)
  for +s: Stock(k, g, l, a, w, d, n, e, 0n, 0n)
  Stock(k, h, Nat.add(M.ones(b), l), a, w, Nat.add(d, x), n, e, 1n, 1n)

def stock_day(b, k, g, h, x, l, a, w, d, n, e, hx, hg, owe, s):
  match b:
    case True{}:
      (rest_, ((line_, cap_), (due_, (lo_, hi_)))) = s
      +rest = {rest_ : Rest(a, w)}
      +line = {line_ : Line(k, g, l, a, w, d, n)}
      +cap = {cap_ : Cap(a, 0n, k, d)}
      +due = {due_ : Due(a, Nat.add(n, l), k, e, w, 0n, d)}
      +lo = {lo_ : T.Le(1n, e)}
      +hi = {hi_ : T.Le(e, 29n)}
      +ls = {line_sum(k, g, l, a, w, d, n, line) : T.Le(Nat.add(d, Nat.mul(39n, k)), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.mul(Nat.add(n, l), k))), Nat.add(g, Nat.mul(w, k))))}
      +cp = {cap_day(a, Nat.add(n, l), k, e, w, d, x, g, hx, hg, lo, rest, ls, cap, due) : Cap(a, 1n, k, Nat.add(d, x))}
      (rest, ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{8n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{6n}, T.Times{40n, T.Plus{T.V{2n}, T.K{0n}}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), h, Nat.mul(w, k), g], (line, (owe, Unit{})), {==}), cp),
        ((%Equal.sym(Nat, Nat.add(n, 1n+l), 1n+Nat.add(n, l), A.add_succ(n, l)) : Due(a, _, k, e, w, 1n, Nat.add(d, x))
          due_new(a, Nat.add(n, l), k, e, w, d, x, g, hx, hg, hi, rest, ls, due)), (lo, hi))))
    case False{}:
      (rest_, ((line_, cap_), (due_, (lo_, hi_)))) = s
      +rest = {rest_ : Rest(a, w)}
      +line = {line_ : Line(k, g, l, a, w, d, n)}
      +cap = {cap_ : Cap(a, 0n, k, d)}
      +due = {due_ : Due(a, Nat.add(n, l), k, e, w, 0n, d)}
      +lo = {lo_ : T.Le(1n, e)}
      +hi = {hi_ : T.Le(e, 29n)}
      +ls = {line_sum(k, g, l, a, w, d, n, line) : T.Le(Nat.add(d, Nat.mul(39n, k)), Nat.add(Nat.mul(40n, Nat.add(Nat.mul(a, k), Nat.mul(Nat.add(n, l), k))), Nat.add(g, Nat.mul(w, k))))}
      +cp = {cap_day(a, Nat.add(n, l), k, e, w, d, x, g, hx, hg, lo, rest, ls, cap, due) : Cap(a, 1n, k, Nat.add(d, x))}
      (rest, ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{2n}}}, T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{8n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{6n}, T.Times{40n, T.K{0n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(l, k), h, Nat.mul(w, k), g], (line, (owe, Unit{})), {==}), cp),
        (due_old(a, Nat.add(n, l), k, e, w, d, x, hx, due), (lo, hi))))

def cap_most(a: Nat, +k: Nat, +d: Nat, h: Cap(a, 1n, k, d)) -> T.Le(d, Nat.add(Nat.mul(80n, k), k)):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}], [d, k], (h, Unit{}), {==})
    case 1n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [d, k], (h, Unit{}), {==})

def due_same(a: Nat, m: Nat, r: Nat, +k: Nat, +e: Nat, +w: Nat, +f1: Nat, +d: Nat, h: Due(a, 1n+m, k, e, w, f1, d)) -> Due(a, 1n+r, k, e, w, f1, d):
  match a:
    case 0n:
      h
    case 1n:
      h
    case 2n+b:
      Unit{}

# The inlet is full, so the supply owes nothing, and at most five items wait.
law stock_full:
  for +k: Nat
  for +g: Nat
  for +r: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +n: Nat
  for +e: Nat
  for +s: Stock(k, g, 5n+r, a, w, d, 1n+n, e, 1n, 1n)
  Stock(k, 0n, 5n, a, w, d, 1n+n, e, 1n, 1n)

def stock_full(k, g, r, a, w, d, n, e, s):
  (rest, ((line, cap_), (due, so))) = s
  +cap = {cap_ : Cap(a, 1n, k, d)}
  (rest, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{39n, T.V{1n}}}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.Times{5n, T.V{1n}}}}}, T.Plus{T.K{0n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.V{1n}}}], [d, k, Nat.mul(a, k), Nat.mul(n, k), Nat.mul(w, k)], (cap_most(a, k, d, cap), Unit{}), {==}), cap),
    (due_same(a, Nat.add(n, 5n+r), Nat.add(n, 5n), k, e, w, 1n, d, due), so)))

# ---- What is done ----

# base: what was asked for so far. got: the working ticks so far.
def Done(+k: Nat, +base: Nat, +got: Nat, +d: Nat) -> Data:
  T.Le(base, Nat.add(Nat.mul(got, k), d))

def done_work(+k: Nat, +base: Nat, +got: Nat, +d: Nat, +v: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), h: Done(k, base, got, d)) -> Done(k, base, 1n+got, v):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.Times{1n, T.V{1n}}}}], [base, k, Nat.mul(got, k), v, d], (h, (le, Unit{})), {==})

def done_day(+k: Nat, +base: Nat, +got: Nat, +d: Nat, +x: Nat, h: Done(k, base, got, d)) -> Done(k, Nat.add(base, x), got, Nat.add(d, x)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}], [base, x, Nat.mul(got, k), d], (h, Unit{}), {==})

# Under Nominal timing 40 working ticks make a sand. s: the sand made so far.
def Tally(t: M.Timing, +got: Nat, +left: Nat, +s: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(got, left), Nat.add(40n, Nat.mul(40n, s)))

def tally_work(t: M.Timing, +got: Nat, +c: Nat, +s: Nat, h: Tally(t, got, 1n+c, s)) -> Tally(t, 1n+got, c, s):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{40n}, T.Times{40n, T.V{2n}}}}], [got, c, s], (h, Unit{}), {==})

def tally_over(t: M.Timing, +got: Nat, +left: Nat, +s: Nat, +lf: T.Le(1n, left), h: Tally(t, got, left, s)) -> Tally(t, 1n+got, C.ticks(t), 1n+s):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{40n}}, T.Plus{T.K{40n}, T.Times{40n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{1n}}}}, T.Claim{T.K{1n}, T.V{2n}}], [got, s, left], (h, (lf, Unit{})), {==})

# Nothing done, nothing asked.
def stock_start(+k: Nat) -> Stock(k, 0n, 0n, 0n, 39n, 0n, 0n, 29n, 0n, 0n):
  ({==}, ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{39n, T.V{0n}}}, T.Plus{T.Times{40n, T.Plus{T.K{0n}, T.Plus{T.K{0n}, T.K{0n}}}}, T.Plus{T.K{0n}, T.Times{39n, T.V{0n}}}}}, [], [k], Unit{}, {==}), A.zero_le(Nat.mul(80n, k))), (Unit{}, ({==}, {==}))))

def done_start(+k: Nat) -> Done(k, 0n, 0n, 0n):
  {==}

def tally_start(t: M.Timing) -> Tally(t, 0n, C.ticks(t), 0n):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      {==}

# At the end: all that was asked for, but for 80 ticks, is done.
def done_end(a: Nat, +k: Nat, +base: Nat, +got: Nat, +d: Nat, +cap: Cap(a, 0n, k, d), h: Done(k, base, got, d)) -> T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(80n, k))):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{80n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{80n, T.V{2n}}}], [base, Nat.mul(got, k), k, d], (h, (cap, Unit{})), {==})
    case 1n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{80n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.Times{80n, T.V{2n}}, T.K{0n}}}], [base, Nat.mul(got, k), k, d], (h, (cap, Unit{})), {==})
