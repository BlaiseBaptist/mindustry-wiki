import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressSums.bend as S
import ./Timing.bend as T

# The sums behind one press of two that share a coal belt through a sorter, without
# the machine. Written by explore/graphite/proof/share.py and pre.py.
#
# k is one working tick, in a unit that makes everything whole. One coal is 45
# ticks of work, a craft 90.
#   a: coal in the press. s: coal on its way that will be for this press.
#   q: 1 if the first coal on the way is for the other press, else 0. They take turns.
#   h: 1 if the next coal to arrive will be for this press, else 0.
#   left: ticks the craft has to go at most (90 if there is no craft).
#   e: visits of the belt until its lead item gets in, at most; 13 for the whole belt.
#   d: how far the work is behind what is asked for.
#   g: what the supply still owes both, twice as much a tick as one press asks; at most one coal.
#   u, f: 1 if the press, the belt still has its turn in this tick, else 0.
# As in PressSums: the work lags at most what is in the print and still owed (Line),
# and before the press runs dry, the coal it waits for comes in time (Due). So d
# never gets above 120 ticks (Cap).


def Line(+k: Nat, +g: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(2n, d), Nat.mul(180n, k)), Nat.add(Nat.mul(90n, Nat.add(Nat.mul(a, k), Nat.mul(s, k))), Nat.add(Nat.mul(2n, Nat.mul(left, k)), Nat.add(g, Nat.mul(45n, Nat.mul(h, k))))))

def Cap(a: Nat, +k: Nat, +u: Nat, +d: Nat) -> Data:
  match a:
    case 0n:
      T.Le(d, Nat.mul(120n, k))
    case 1n:
      T.Le(d, Nat.mul(120n, k))
    case 2n+b:
      T.Le(d, Nat.add(Nat.mul(120n, k), Nat.mul(u, k)))

def Due(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat) -> Data:
  match a s:
    case 0n 0n:
      Unit
    case 0n 1n:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))
    case 0n 2n+r:
      M.Both(T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k))), T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k))))
    case 1n 0n:
      Unit
    case 1n 1n:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))
    case 1n 2n+r:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))
    case 2n 0n:
      Unit
    case 2n 1n:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))
    case 2n 2n+r:
      M.Both(T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k)))), T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k)))))
    case 3n 0n:
      Unit
    case 3n 1n:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))
    case 3n 2n+r:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))
    case 4n+b s:
      Unit

# e, q and h are small.
def Tail(+q: Nat, +h: Nat, +e: Nat) -> Data:
  M.Both(M.Both(T.Le(1n, e), T.Le(e, 13n)), M.Both(T.Le(q, 1n), T.Le(h, 1n)))

def Share(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat) -> Data:
  M.Both(M.Both(S.Rest(a, left), T.Le(1n, left)), M.Both(M.Both(Line(k, g, h, s, a, left, d), Cap(a, k, u, d)), M.Both(Due(a, s, k, q, e, left, f, d), Tail(q, h, e))))

# ---- Small steps ----

def halve_if(+x: Nat, +y: Nat, +h: T.Le(Nat.mul(2n, x), Nat.mul(2n, y)), or: {Nat.is_le(x, y) == True{} : Bool} | {Nat.is_lt(y, x) == True{} : Bool}) -> T.Le(x, y):
  match or:
    case Inl{e}:
      e
    case Inr{e}:
      +gt = {A.succ_le_of_lt(y, x, e) : T.Le(1n+y, x)}
      Empty.absurd(T.Le(x, y), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{1n}}, T.Times{2n, T.V{0n}}}], [y, x], (gt, (gt, (h, Unit{}))), {==})))

def halve(+x: Nat, +y: Nat, +h: T.Le(Nat.mul(2n, x), Nat.mul(2n, y))) -> T.Le(x, y):
  halve_if(x, y, h, A.le_or_gt(x, y))

def k_e(+k: Nat, +e: Nat, +h: T.Le(1n, e)) -> T.Le(Nat.mul(1n, k), Nat.mul(e, k)):
  A.mul_le_mul_r(1n, e, k, h)

def e_13(+k: Nat, +e: Nat, +h: T.Le(e, 13n)) -> T.Le(Nat.mul(e, k), Nat.mul(13n, k)):
  A.mul_le_mul_r(e, 13n, k, h)

def few_k(+k: Nat, +u: Nat, +h: T.Le(u, 1n)) -> T.Le(Nat.mul(u, k), Nat.mul(1n, k)):
  A.mul_le_mul_r(u, 1n, k, h)

def q_13(+k: Nat, +q: Nat, +h: T.Le(q, 1n)) -> T.Le(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(13n, k)):
  A.mul_le_mul_l(13n, Nat.mul(q, k), k, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{1n}}}], [Nat.mul(q, k), k], (few_k(k, q, h), Unit{}), {==}))

def h_45(+k: Nat, +h: Nat, +le: T.Le(h, 1n)) -> T.Le(Nat.mul(45n, Nat.mul(h, k)), Nat.mul(45n, k)):
  A.mul_le_mul_l(45n, Nat.mul(h, k), k, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{1n}}}], [Nat.mul(h, k), k], (few_k(k, h, le), Unit{}), {==}))

# ---- The belt's turn ----

def due_slide(a: Nat, s: Nat, +k: Nat, +q: Nat, +i: Nat, +left: Nat, +d: Nat, h: Due(a, s, k, q, 1n+i, left, 1n, d)) -> Due(a, s, k, q, i, left, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(k, 0n)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k], (x1, Unit{}), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(k, 0n)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(k, 0n)))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k], (x1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{26n, T.V{3n}}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k], (x1, Unit{}), {==}))
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(k, 0n)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k], (x1, Unit{}), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(k, 0n)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k], (x1, Unit{}), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.add(k, 0n))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, Unit{}), {==})
    case 2n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.add(k, 0n))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.add(k, 0n))))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{26n, T.V{3n}}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, Unit{}), {==}))
    case 3n 0n:
      Unit{}
    case 3n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.add(k, 0n))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, Unit{}), {==})
    case 3n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.add(k, Nat.mul(i, k)), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.add(k, 0n))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, Unit{}), {==})
    case 4n+b s:
      Unit{}

# The lead coal was for this press, and the next is for the other.
def due_mine(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +u: Nat, +f: Nat, +d: Nat, +few: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +usual: T.Le(Nat.mul(u, k), Nat.mul(1n, k)), +e1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), +q13: T.Le(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(13n, k)),
  +rest: S.Rest(a, left), +cap: Cap(a, k, u, d), h: Due(a, 1n+s, k, 0n, e, left, f, d)) -> Due(1n+a, s, k, 1n, 13n, left, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, 0n))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, 0n), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, 0n))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, 0n), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, 0n))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(left, k)], (cap, (S.left_least(k, left, rest), Unit{})), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, 0n))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(left, k)], (cap, (S.left_least(k, left, rest), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Plus{T.Times{13n, T.Times{1n, T.V{1n}}}, T.Times{26n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(left, k)], (cap, (S.left_least(k, left, rest), Unit{})), {==}))
    case 2n 0n:
      Unit{}
    case 2n 1n:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, 0n))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, 0n), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 2n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, 0n))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, 0n), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 3n 0n:
      Unit{}
    case 3n 1n:
      Unit{}
    case 3n 2n+r:
      Unit{}
    case 4n+b s:
      Unit{}

# The other press is full, so this one gets its coal, and the turn doesn't change.
def due_more(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +u: Nat, +f: Nat, +d: Nat, +few: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +usual: T.Le(Nat.mul(u, k), Nat.mul(1n, k)), +e1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), +q13: T.Le(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(13n, k)),
  +rest: S.Rest(a, left), +cap: Cap(a, k, u, d), h: Due(a, s, k, q, e, left, f, d)) -> Due(1n+a, s, k, q, 13n, left, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (S.left_least(k, left, rest), Unit{}))), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (S.left_least(k, left, rest), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{26n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (S.left_least(k, left, rest), Unit{}))), {==}))
    case 2n 0n:
      Unit{}
    case 2n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 2n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 3n 0n:
      Unit{}
    case 3n 1n:
      Unit{}
    case 3n 2n+r:
      Unit{}
    case 4n+b s:
      Unit{}

# The same, with one less on its way.
def due_next(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +u: Nat, +f: Nat, +d: Nat, +few: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +usual: T.Le(Nat.mul(u, k), Nat.mul(1n, k)), +e1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), +q13: T.Le(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(13n, k)),
  +rest: S.Rest(a, left), +cap: Cap(a, k, u, d), h: Due(a, 1n+s, k, q, e, left, f, d)) -> Due(1n+a, s, k, q, 13n, left, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (S.left_least(k, left, rest), Unit{}))), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (S.left_least(k, left, rest), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{26n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (S.left_least(k, left, rest), Unit{}))), {==}))
    case 2n 0n:
      Unit{}
    case 2n 1n:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 2n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{3n}, T.V{5n}}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(q, k), Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==})
    case 3n 0n:
      Unit{}
    case 3n 1n:
      Unit{}
    case 3n 2n+r:
      Unit{}
    case 4n+b s:
      Unit{}

# The other press got the lead coal: the next is for this one.
def due_other(a: Nat, s: Nat, +k: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat, +few: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +e1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), h: Due(a, s, k, 1n, e, left, f, d)) -> Due(a, s, k, 0n, 13n, left, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(71n, k), Nat.mul(f, k)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(1n, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Plus{T.Times{13n, T.K{0n}}, T.Times{26n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==}))
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(120n, k), Nat.mul(f, k)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==})
    case 2n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(1n, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Plus{T.Times{13n, T.K{0n}}, T.Times{26n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{71n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, Unit{})), {==}))
    case 3n 0n:
      Unit{}
    case 3n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==})
    case 3n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(1n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.K{0n}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.Times{1n, T.V{1n}}}}}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(left, k), Nat.mul(e, k), Nat.mul(f, k)], (x1, (few, (e1, Unit{}))), {==})
    case 4n+b s:
      Unit{}

# ---- The press's turn ----

# A tick of work that doesn't end the craft. x: a + 2.
# A tick of work that doesn't end the craft.
def due_work(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +c: Nat, +f: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(1n, k)), d), h: Due(2n+a, s, k, q, e, 1n+c, f, d)) -> Due(2n+a, s, k, q, e, c, f, v):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.add(k, Nat.mul(c, k)), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{6n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(c, k), Nat.mul(f, k), d], (x1, (le, Unit{})), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.add(k, Nat.mul(c, k)), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.add(k, Nat.mul(c, k)), Nat.mul(f, k))))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{6n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(c, k), Nat.mul(f, k), d], (x1, (le, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{26n, T.V{3n}}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{6n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(c, k), Nat.mul(f, k), d], (x1, (le, Unit{})), {==}))
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.add(k, Nat.mul(c, k)), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{6n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(c, k), Nat.mul(f, k), d], (x1, (le, Unit{})), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.add(k, Nat.mul(c, k)), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{6n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(c, k), Nat.mul(f, k), d], (x1, (le, Unit{})), {==})
    case 2n+b s:
      Unit{}

# The turn that ends the craft: all that was left counts as done.
def due_over(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(left, k)), d), +low: T.Le(v, Nat.mul(120n, k)), +e13: T.Le(Nat.mul(e, k), Nat.mul(13n, k)), +q13: T.Le(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(13n, k)), h: Due(2n+a, s, k, q, e, left, f, d)) -> Due(a, s, k, q, e, 90n, f, v):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{6n}, T.V{4n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k), d, Nat.mul(left, k)], (x1, (le, Unit{})), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{6n}, T.V{4n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k), d, Nat.mul(left, k)], (x1, (le, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{26n, T.V{3n}}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.V{6n}, T.V{4n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k), d, Nat.mul(left, k)], (x1, (le, Unit{})), {==}))
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{6n}, T.V{4n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k), d, Nat.mul(left, k)], (x1, (le, Unit{})), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), Nat.mul(f, k))))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.V{6n}, T.V{4n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k), d, Nat.mul(left, k)], (x1, (le, Unit{})), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.Times{90n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.Times{13n, T.V{2n}}, T.Times{13n, T.V{3n}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (low, (e13, (q13, Unit{}))), {==})
    case 2n 2n+r:
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{71n, T.V{3n}}, T.Plus{T.Times{90n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.Times{13n, T.V{2n}}, T.Times{13n, T.V{3n}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (low, (e13, (q13, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{26n, T.V{3n}}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.Times{90n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.Times{13n, T.V{2n}}, T.Times{13n, T.V{3n}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (low, (e13, (q13, Unit{}))), {==}))
    case 3n 0n:
      Unit{}
    case 3n 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.Times{90n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.Times{13n, T.V{2n}}, T.Times{13n, T.V{3n}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (low, (e13, (q13, Unit{}))), {==})
    case 3n 2n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.Times{90n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.Times{13n, T.V{2n}}, T.Times{13n, T.V{3n}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (low, (e13, (q13, Unit{}))), {==})
    case 4n+b s:
      Unit{}

# Nothing behind: nothing is due.
def due_none(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +e13: T.Le(Nat.mul(e, k), Nat.mul(13n, k)), +q13: T.Le(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(13n, k))) -> Due(a, s, k, q, e, left, f, 0n):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{71n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (e13, (q13, Unit{})), {==})
    case 0n 2n+r:
      (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{71n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (e13, (q13, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{26n, T.V{2n}}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (e13, (q13, Unit{})), {==}))
    case 1n 0n:
      Unit{}
    case 1n 1n:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (e13, (q13, Unit{})), {==})
    case 1n 2n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (e13, (q13, Unit{})), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{71n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k), Nat.mul(f, k)], (e13, (q13, Unit{})), {==})
    case 2n 2n+r:
      (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{71n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k), Nat.mul(f, k)], (e13, (q13, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{26n, T.V{2n}}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k), Nat.mul(f, k)], (e13, (q13, Unit{})), {==}))
    case 3n 0n:
      Unit{}
    case 3n 1n:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k), Nat.mul(f, k)], (e13, (q13, Unit{})), {==})
    case 3n 2n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k), Nat.mul(f, k)], (e13, (q13, Unit{})), {==})
    case 4n+b s:
      Unit{}

# ---- The start of a tick ----

# What a tick more behind changes, if no coal came or it is for the other press.
def due_old(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), h: Due(a, s, k, q, e, left, 0n, d)) -> Due(a, s, k, q, e, left, 1n, Nat.add(d, x)):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==})
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), 0n))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{13n, T.V{3n}}, T.Times{26n, T.V{4n}}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==}))
    case 1n 0n:
      Unit{}
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==})
    case 2n 0n:
      Unit{}
    case 2n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), 0n)))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==})
    case 2n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), 0n)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), 0n)))}
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{13n, T.V{3n}}, T.Times{26n, T.V{4n}}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==}))
    case 3n 0n:
      Unit{}
    case 3n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), 0n)))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==})
    case 3n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), 0n)))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==})
    case 4n+b s:
      Unit{}

# One more coal is on its way for this press: with little on its way before, the work isn't far behind.
def due_new(a: Nat, s: Nat, +k: Nat, +g: Nat, +q: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +e13: T.Le(Nat.mul(e, k), Nat.mul(13n, k)), +q13: T.Le(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(13n, k)),
  +rest: S.Rest(a, left), +line: Line(k, g, 1n, s, a, left, d), h: Due(a, s, k, q, e, left, 0n, d)) -> Due(a, 1n+s, k, q, e, left, 1n, Nat.add(d, x)):
  match a s:
    case 0n 0n:
      +b = {halve(d, Nat.mul(45n, k), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Times{45n, T.V{1n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{45n, T.Times{1n, T.V{1n}}}}}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}], [d, k, Nat.mul(left, k), g], (line, (hg, (S.left_most(k, left, rest), (S.left_most(k, left, rest), Unit{})))), {==})) : T.Le(d, Nat.mul(45n, k))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.Times{13n, T.V{3n}}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{0n}, T.Times{45n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (hx, (e13, (q13, (b, Unit{})))), {==})
    case 0n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), 0n))}
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{13n, T.V{3n}}, T.Times{26n, T.V{4n}}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==}))
    case 0n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), 0n))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{13n, T.V{3n}}, T.Times{26n, T.V{4n}}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==}))
    case 1n 0n:
      +b = {halve(d, Nat.mul(90n, k), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Times{90n, T.V{1n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{45n, T.Times{1n, T.V{1n}}}}}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}], [d, k, Nat.mul(left, k), g], (line, (hg, (S.left_most(k, left, rest), (S.left_most(k, left, rest), Unit{})))), {==})) : T.Le(d, Nat.mul(90n, k))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.Times{13n, T.V{3n}}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{0n}, T.Times{90n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (hx, (e13, (q13, (b, Unit{})))), {==})
    case 1n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==})
    case 1n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (x1, (hx, Unit{})), {==})
    case 2n 0n:
      +b = {halve(d, Nat.add(Nat.mul(45n, k), Nat.mul(left, k)), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Plus{T.Times{45n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.K{0n}}}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{45n, T.Times{1n, T.V{1n}}}}}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{1n}}}], [d, k, Nat.mul(left, k), g], (line, (hg, Unit{})), {==})) : T.Le(d, Nat.add(Nat.mul(45n, k), Nat.mul(left, k)))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.Times{13n, T.V{3n}}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{0n}, T.Plus{T.Times{45n, T.V{4n}}, T.V{5n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (hx, (e13, (q13, (b, Unit{})))), {==})
    case 2n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), 0n)))}
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{13n, T.V{3n}}, T.Times{26n, T.V{4n}}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==}))
    case 2n 2n+r:
      (x_, y_) = h
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), Nat.add(Nat.mul(left, k), 0n)))}
      +x2 = {y_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.add(Nat.mul(13n, Nat.mul(q, k)), Nat.mul(26n, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), 0n)))}
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{13n, T.V{3n}}, T.Times{26n, T.V{4n}}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{71n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==}))
    case 3n 0n:
      +b = {halve(d, Nat.add(Nat.mul(90n, k), Nat.mul(left, k)), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Plus{T.Times{90n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{45n, T.Times{1n, T.V{1n}}}}}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{1n}}}], [d, k, Nat.mul(left, k), g], (line, (hg, Unit{})), {==})) : T.Le(d, Nat.add(Nat.mul(90n, k), Nat.mul(left, k)))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.Times{13n, T.V{3n}}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{4n}}, T.V{5n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (hx, (e13, (q13, (b, Unit{})))), {==})
    case 3n 1n:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), 0n)))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==})
    case 3n 2n+r:
      +x1 = {h : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), Nat.add(Nat.mul(left, k), 0n)))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{120n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(left, k)], (x1, (hx, Unit{})), {==})
    case 4n+b s:
      Unit{}

def cap_day(a: Nat, s: Nat, +k: Nat, +g: Nat, +h: Nat, +q: Nat, +e: Nat, +left: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +h45: T.Le(Nat.mul(45n, Nat.mul(h, k)), Nat.mul(45n, k)), +e1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)),
  +rest: S.Rest(a, left), +line: Line(k, g, h, s, a, left, d), +cap: Cap(a, k, 0n, d), t: Due(a, s, k, q, e, left, 0n, d)) -> Cap(a, k, 1n, Nat.add(d, x)):
  match a s:
    case 0n 0n:
      +b = {halve(d, Nat.mul(45n, k), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Times{45n, T.V{1n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{45n, T.V{4n}}}}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}, T.Claim{T.Times{45n, T.V{4n}}, T.Times{45n, T.V{1n}}}], [d, k, Nat.mul(left, k), g, Nat.mul(h, k)], (line, (hg, (S.left_most(k, left, rest), (S.left_most(k, left, rest), (h45, Unit{}))))), {==})) : T.Le(d, Nat.mul(45n, k))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, [T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{45n, T.V{2n}}}], [d, x, k], (hx, (b, Unit{})), {==})
    case 0n 1n:
      +x1 = {t : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{4n}}}}, T.Plus{T.Times{71n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, Nat.mul(e, k), Nat.mul(q, k)], (x1, (hx, Unit{})), {==})
    case 0n 2n+r:
      (x_, y_) = t
      +x1 = {x_ : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(71n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{4n}}}}, T.Plus{T.Times{71n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, Nat.mul(e, k), Nat.mul(q, k)], (x1, (hx, Unit{})), {==})
    case 1n 0n:
      +b = {halve(d, Nat.mul(90n, k), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Times{90n, T.V{1n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{45n, T.V{4n}}}}}}, T.Claim{T.V{3n}, T.Times{45n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{90n, T.V{1n}}}, T.Claim{T.Times{45n, T.V{4n}}, T.Times{45n, T.V{1n}}}], [d, k, Nat.mul(left, k), g, Nat.mul(h, k)], (line, (hg, (S.left_most(k, left, rest), (S.left_most(k, left, rest), (h45, Unit{}))))), {==})) : T.Le(d, Nat.mul(90n, k))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, [T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{90n, T.V{2n}}}], [d, x, k], (hx, (b, Unit{})), {==})
    case 1n 1n:
      +x1 = {t : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{4n}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}, T.Claim{T.Times{1n, T.V{2n}}, T.V{3n}}], [d, x, k, Nat.mul(e, k), Nat.mul(q, k)], (x1, (hx, (e1, Unit{}))), {==})
    case 1n 2n+r:
      +x1 = {t : T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(120n, k), 0n))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{4n}}}}, T.Plus{T.Times{120n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}, T.Claim{T.Times{1n, T.V{2n}}, T.V{3n}}], [d, x, k, Nat.mul(e, k), Nat.mul(q, k)], (x1, (hx, (e1, Unit{}))), {==})
    case 2n+b s:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{120n, T.V{2n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==})

def due_same(a: Nat, z: Nat, +r: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat, h: Due(a, 2n+z, k, q, e, left, f, d)) -> Due(a, 2n+r, k, q, e, left, f, d):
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

def cap_give(a: Nat, +k: Nat, +u: Nat, +d: Nat, h: Cap(a, k, u, d)) -> Cap(1n+a, k, u, d):
  match a:
    case 0n:
      h
    case 1n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}], [d, k, Nat.mul(u, k)], (h, Unit{}), {==})
    case 2n+b:
      h

# ---- The laws: the belt's turn ----


# The lead coal comes a step closer.
def slide(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +i: Nat, +u: Nat, +some: T.Le(1n, i), st: Share(k, g, q, h, s, a, left, d, 1n+i, u, 1n)) ->
    Share(k, g, q, h, s, a, left, d, i, u, 0n):
  (one, (two, (due, ((lo, hi), more)))) = st
  (one, (two, (due_slide(a, s, k, q, i, left, d, due), ((some, A.le_trans(i, 1n+i, 13n, A.le_succ(i), hi)), more))))

# Nothing on its way: the belt's turn changes nothing.
def due_dry(a: Nat, +k: Nat, +q: Nat, +e: Nat, +left: Nat, +f: Nat, +d: Nat) -> Due(a, 0n, k, q, e, left, f, d):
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

def dry(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, st: Share(k, g, q, h, 0n, a, left, d, e, u, f)) ->
    Share(k, g, q, h, 0n, a, left, d, e, u, 0n):
  (one, (two, (due, more))) = st
  (one, (two, (due_dry(a, k, q, e, left, 0n, d), more)))

# The lead coal gets into this press.
def mine(+k: Nat, +g: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +fu: T.Le(u, 1n), +ff: T.Le(f, 1n), st: Share(k, g, 0n, h, 1n+s, a, left, d, e, u, f)) ->
    Share(k, g, 1n, h, s, 1n+a, left, d, 13n, u, 0n):
  ((rest_, lf), ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, left)}
  +cap = {cap_ : Cap(a, k, u, d)}
  ((S.rest_give(a, left, rest), lf), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{45n, T.V{6n}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{45n, T.V{6n}}}}}}], [d, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(left, k), g, Nat.mul(h, k)], (line_, Unit{}), {==}), cap_give(a, k, u, d, cap)),
    (due_mine(a, s, k, 0n, e, left, u, f, d, few_k(k, f, ff), few_k(k, u, fu), k_e(k, e, lo_), q_13(k, 0n, ql_), rest, cap, due_), (({==}, {==}), ({==}, hl_)))))

# It gets one that was for the other, full press. How many are for this one is the same.
def more(+k: Nat, +g: Nat, +q: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +fu: T.Le(u, 1n), +ff: T.Le(f, 1n), st: Share(k, g, q, 1n, s, a, left, d, e, u, f)) ->
    Share(k, g, q, 0n, s, 1n+a, left, d, 13n, u, 0n):
  ((rest_, lf), ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, left)}
  +cap = {cap_ : Cap(a, k, u, d)}
  +ql = {ql_ : T.Le(q, 1n)}
  ((S.rest_give(a, left, rest), lf), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{45n, T.Plus{T.V{1n}, T.K{0n}}}}}}}], [d, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(left, k), g], (line_, Unit{}), {==}), cap_give(a, k, u, d, cap)),
    (due_more(a, s, k, q, e, left, u, f, d, few_k(k, f, ff), few_k(k, u, fu), k_e(k, e, lo_), q_13(k, q, ql), rest, cap, due_), (({==}, {==}), (ql, {==})))))

# The same, with one less.
def next(+k: Nat, +g: Nat, +q: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +fu: T.Le(u, 1n), +ff: T.Le(f, 1n), st: Share(k, g, q, 0n, 1n+s, a, left, d, e, u, f)) ->
    Share(k, g, q, 1n, s, 1n+a, left, d, 13n, u, 0n):
  ((rest_, lf), ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, left)}
  +cap = {cap_ : Cap(a, k, u, d)}
  +ql = {ql_ : T.Le(q, 1n)}
  ((S.rest_give(a, left, rest), lf), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{45n, T.Plus{T.V{1n}, T.K{0n}}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}}], [d, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(left, k), g], (line_, Unit{}), {==}), cap_give(a, k, u, d, cap)),
    (due_next(a, s, k, q, e, left, u, f, d, few_k(k, f, ff), few_k(k, u, fu), k_e(k, e, lo_), q_13(k, q, ql), rest, cap, due_), (({==}, {==}), (ql, {==})))))

# The other press got it, as it was its turn.
def other(+k: Nat, +g: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +ff: T.Le(f, 1n), st: Share(k, g, 1n, h, s, a, left, d, e, u, f)) ->
    Share(k, g, 0n, h, s, a, left, d, 13n, u, 0n):
  (one, (two, (due, ((lo, hi), (ql, hl))))) = st
  (one, (two, (due_other(a, s, k, e, left, f, d, few_k(k, f, ff), k_e(k, e, lo), due), (({==}, {==}), ({==}, hl)))))

# A full press doesn't care what is on its way.
def full(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +q2: Nat, +h2: Nat, +s2: Nat, +e2: Nat, +f2: Nat, +fu: T.Le(u, 1n), +tail: Tail(q2, h2, e2),
  st: Share(k, g, q, h, s, 10n+b, left, d, e, u, f)) -> Share(k, g, q2, h2, s2, 10n+b, left, d, e2, u, f2):
  (one, ((line, cap_), more)) = st
  +cap = {cap_ : Cap(10n+b, k, u, d)}
  (one, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}}}}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{45n, T.V{6n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{1n}}, T.V{7n}}}, T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{1n}}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{7n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(b, k), Nat.mul(s2, k), Nat.mul(left, k), g, Nat.mul(h2, k), Nat.mul(u, k)], (cap, (cap, (few_k(k, u, fu), (few_k(k, u, fu), Unit{})))), {==}), cap), (Unit{}, tail)))

# ---- The press's turn ----

def cap_wait(a: Nat, +k: Nat, +u: Nat, +d: Nat, +few: T.Le(a, 1n), h: Cap(a, k, u, d)) -> Cap(a, k, 0n, d):
  match a:
    case 0n:
      h
    case 1n:
      h
    case 2n+b:
      Empty.absurd(Cap(2n+b, k, 0n, d), M.clash(few))

# Too little coal for a craft.
def waits(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +few: T.Le(a, 1n), st: Share(k, g, q, h, s, a, left, d, e, u, f)) ->
    Share(k, g, q, h, s, a, left, d, e, 0n, f):
  (one, ((line, cap), more)) = st
  (one, ((line, cap_wait(a, k, u, d, few, cap)), more))

# The work done in a turn, y, and what is behind after it.
def Worked(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +f: Nat, +y: Nat) -> Type:
  &v:Nat -> M.Both(T.Le(d, Nat.add(v, y)), Share(k, g, q, h, s, a, left, v, e, 0n, f))

def works_at(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +some: T.Le(1n, c), x: S.Lessened(d, Nat.mul(1n, k)), st: Share(k, g, q, h, s, 2n+b, 1n+c, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, 2n+b, c, d, e, f, Nat.mul(1n, k)):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      ((rest, lf), ((line, cap), (due, more))) = st
      (v, (less, ((Unit{}, some), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{45n, T.V{6n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{7n}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{7n}}, T.Claim{T.Plus{T.Times{2n, T.V{7n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}}, T.Plus{T.Times{2n, T.Plus{T.V{1n}, T.V{4n}}}, T.Plus{T.V{5n}, T.Times{45n, T.V{6n}}}}}}], [v, k, Nat.mul(b, k), Nat.mul(s, k), Nat.mul(c, k), g, Nat.mul(h, k), d], (le, (le, (line, Unit{}))), {==}),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [v, k, d], (le, (cap, Unit{})), {==})), (due_work(b, s, k, q, e, c, f, d, v, le, due), more)))))
    case Inr{+z}:
      ((rest, lf), ((line, cap), (due, ((lo, hi_), (ql_, hl))))) = st
      +hi = {hi_ : T.Le(e, 13n)}
      +ql = {ql_ : T.Le(q, 1n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), ((Unit{}, some), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{180n, T.V{0n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}}, T.Plus{T.Times{2n, T.V{3n}}, T.Plus{T.V{4n}, T.Times{45n, T.V{5n}}}}}}, [], [k, Nat.mul(b, k), Nat.mul(s, k), Nat.mul(c, k), g, Nat.mul(h, k)], Unit{}, {==}), T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{120n, T.V{0n}}, T.K{0n}}}, [], [k], Unit{}, {==})),
          (due_none(2n+b, s, k, q, e, c, f, e_13(k, e, hi), q_13(k, q, ql)), ((lo, hi), (ql, hl)))))))

# A tick of work that doesn't end the craft.
def works(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +some: T.Le(1n, c), st: Share(k, g, q, h, s, 2n+b, 1n+c, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, 2n+b, c, d, e, f, Nat.mul(1n, k)):
  works_at(k, g, q, h, s, b, c, d, e, f, some, S.lessen(d, Nat.mul(1n, k)), st)

def cap_new(b: Nat, +k: Nat, +d: Nat, +h: T.Le(d, Nat.mul(120n, k))) -> Cap(b, k, 0n, d):
  match b:
    case 0n:
      h
    case 1n:
      h
    case 2n+r:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}], [d, k], (h, Unit{}), {==})

def ends_at(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +left: Nat, +d: Nat, +e: Nat, +f: Nat, x: S.Lessened(d, Nat.mul(left, k)), st: Share(k, g, q, h, s, 2n+b, left, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, b, 90n, d, e, f, Nat.mul(left, k)):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      ((rest, lf_), ((line, cap_), (due, ((lo, hi_), (ql_, hl))))) = st
      +lf = {lf_ : T.Le(1n, left)}
      +cap = {cap_ : Cap(2n+b, k, 1n, d)}
      +hi = {hi_ : T.Le(e, 13n)}
      +ql = {ql_ : T.Le(q, 1n)}
      +low = {T.lin(T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}], [v, k, Nat.mul(left, k), d], (le, (cap, (A.mul_le_mul_r(1n, left, k, lf), Unit{}))), {==}) : T.Le(v, Nat.mul(120n, k))}
      (v, (less, ((S.rest_new(b), {==}), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{2n, T.Times{90n, T.V{1n}}}, T.Plus{T.V{4n}, T.Times{45n, T.V{5n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{7n}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{7n}}, T.Claim{T.Plus{T.Times{2n, T.V{7n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{6n}}, T.Plus{T.V{4n}, T.Times{45n, T.V{5n}}}}}}], [v, k, Nat.mul(b, k), Nat.mul(s, k), g, Nat.mul(h, k), Nat.mul(left, k), d], (le, (le, (line, Unit{}))), {==}),
        cap_new(b, k, v, low)), (due_over(b, s, k, q, e, left, f, d, v, le, low, e_13(k, e, hi), q_13(k, q, ql), due), ((lo, hi), (ql, hl)))))))
    case Inr{+z}:
      ((rest, lf_), ((line, cap_), (due, ((lo, hi_), (ql_, hl))))) = st
      +hi = {hi_ : T.Le(e, 13n)}
      +ql = {ql_ : T.Le(q, 1n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(left, k)))
        less), ((S.rest_new(b), {==}), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{180n, T.V{0n}}}, T.Plus{T.Times{90n, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{2n, T.Times{90n, T.V{0n}}}, T.Plus{T.V{3n}, T.Times{45n, T.V{4n}}}}}}, [], [k, Nat.mul(b, k), Nat.mul(s, k), g, Nat.mul(h, k)], Unit{}, {==}), cap_new(b, k, 0n, A.zero_le(Nat.mul(120n, k)))),
          (due_none(b, s, k, q, e, 90n, f, e_13(k, e, hi), q_13(k, q, ql)), ((lo, hi), (ql, hl)))))))

# The turn that ends the craft.
def ends(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +left: Nat, +d: Nat, +e: Nat, +f: Nat, st: Share(k, g, q, h, s, 2n+b, left, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, b, 90n, d, e, f, Nat.mul(left, k)):
  ends_at(k, g, q, h, s, b, left, d, e, f, S.lessen(d, Nat.mul(left, k)), st)

# ---- The start of a tick ----

# Each press asks for x, at most a tick of work, so the supply owes 2x more. No coal came.
def quiet(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), g2), st: Share(k, g, q, h, s, a, left, d, e, 0n, 0n)) ->
    Share(k, g2, q, h, s, a, left, Nat.add(d, x), e, 1n, 1n):
  ((rest_, lf), ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, left)}
  +line = {line_ : Line(k, g, h, s, a, left, d)}
  +due = {due_ : Due(a, s, k, q, e, left, 0n, d)}
  +lo = {lo_ : T.Le(1n, e)}
  +hl = {hl_ : T.Le(h, 1n)}
  ((rest, lf), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{180n, T.V{2n}}}, T.Plus{T.Times{90n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{6n}, T.Times{45n, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{2n}}}, T.Plus{T.Times{90n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{8n}, T.Times{45n, T.V{7n}}}}}}, T.Claim{T.Plus{T.V{8n}, T.Times{2n, T.V{1n}}}, T.V{6n}}], [d, x, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(left, k), g2, Nat.mul(h, k), g], (line, (owe, Unit{})), {==}),
    cap_day(a, s, k, g, h, q, e, left, d, x, hx, hg, h_45(k, h, hl), k_e(k, e, lo), rest, line, cap_, due)), (due_old(a, s, k, q, e, left, d, x, hx, due), ((lo, hi_), (ql_, hl)))))

# A coal came, for this press.
def came(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +q: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(g2, Nat.mul(45n, k))), st: Share(k, g, q, 1n, s, a, left, d, e, 0n, 0n)) ->
    Share(k, g2, q, 0n, 1n+s, a, left, Nat.add(d, x), e, 1n, 1n):
  ((rest_, lf), ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, left)}
  +line = {line_ : Line(k, g, 1n, s, a, left, d)}
  +due = {due_ : Due(a, s, k, q, e, left, 0n, d)}
  +lo = {lo_ : T.Le(1n, e)}
  +hi = {hi_ : T.Le(e, 13n)}
  +ql = {ql_ : T.Le(q, 1n)}
  ((rest, lf), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{180n, T.V{2n}}}, T.Plus{T.Times{90n, T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{6n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{2n}}}, T.Plus{T.Times{90n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{7n}, T.Times{45n, T.Plus{T.V{2n}, T.K{0n}}}}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{6n}, T.Times{45n, T.V{2n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(left, k), g2, g], (line, (owe, Unit{})), {==}),
    cap_day(a, s, k, g, 1n, q, e, left, d, x, hx, hg, h_45(k, 1n, {==}), k_e(k, e, lo), rest, line, cap_, due)),
    (due_new(a, s, k, g, q, e, left, d, x, hx, hg, e_13(k, e, hi), q_13(k, q, ql), rest, line, due), ((lo, hi), (ql, {==})))))

# A coal came, for the other press.
def passed(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +q: Nat, +s: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(g2, Nat.mul(45n, k))), st: Share(k, g, q, 0n, s, a, left, d, e, 0n, 0n)) ->
    Share(k, g2, q, 1n, s, a, left, Nat.add(d, x), e, 1n, 1n):
  ((rest_, lf), ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, left)}
  +line = {line_ : Line(k, g, 0n, s, a, left, d)}
  +due = {due_ : Due(a, s, k, q, e, left, 0n, d)}
  +lo = {lo_ : T.Le(1n, e)}
  ((rest, lf), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{180n, T.V{2n}}}, T.Plus{T.Times{90n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{6n}, T.Times{45n, T.Plus{T.V{2n}, T.K{0n}}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{2n}}}, T.Plus{T.Times{90n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{7n}, T.K{0n}}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{6n}, T.Times{45n, T.V{2n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(left, k), g2, g], (line, (owe, Unit{})), {==}),
    cap_day(a, s, k, g, 0n, q, e, left, d, x, hx, hg, h_45(k, 0n, {==}), k_e(k, e, lo), rest, line, cap_, due)), (due_old(a, s, k, q, e, left, d, x, hx, due), ((lo, hi_), (ql_, {==})))))

def brim_line(a: Nat, +k: Nat, +h2: Nat, +r2: Nat, +left: Nat, +d: Nat, +rest: S.Rest(a, left), +cap: Cap(a, k, 1n, d)) -> Line(k, 0n, h2, 3n+r2, a, left, d):
  match a:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}, T.Plus{T.Times{2n, T.V{3n}}, T.Plus{T.K{0n}, T.Times{45n, T.V{4n}}}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(r2, k), Nat.mul(left, k), Nat.mul(h2, k)], (cap, (cap, (S.left_least(k, left, rest), (S.left_least(k, left, rest), Unit{})))), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}, T.Plus{T.Times{2n, T.V{3n}}, T.Plus{T.K{0n}, T.Times{45n, T.V{4n}}}}}}, [T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{90n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(r2, k), Nat.mul(left, k), Nat.mul(h2, k)], (cap, (cap, (S.left_least(k, left, rest), (S.left_least(k, left, rest), Unit{})))), {==})
    case 2n+b:
      T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{180n, T.V{1n}}}, T.Plus{T.Times{90n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{3n}}}}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.K{0n}, T.Times{45n, T.V{5n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.V{0n}, T.Plus{T.Times{120n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [d, k, Nat.mul(b, k), Nat.mul(r2, k), Nat.mul(left, k), Nat.mul(h2, k)], (cap, (cap, Unit{})), {==})

# The inlet is full, so the supply owes nothing. Three or more stay on their way.
def brim(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +r: Nat, +h2: Nat, +r2: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +hl2: T.Le(h2, 1n), st: Share(k, g, q, h, 3n+r, a, left, d, e, 1n, 1n)) ->
    Share(k, 0n, q, h2, 3n+r2, a, left, d, e, 1n, 1n):
  ((rest_, lf), ((line, cap_), (due, (so, (ql, hl))))) = st
  +rest = {rest_ : S.Rest(a, left)}
  +cap = {cap_ : Cap(a, k, 1n, d)}
  ((rest, lf), ((brim_line(a, k, h2, r2, left, d, rest, cap), cap), (due_same(a, 1n+r, 1n+r2, k, q, e, left, 1n, d, due), (so, (ql, hl2)))))

# Nothing done, nothing asked.
def begins(+k: Nat, +q: Nat, +h: Nat, +ql: T.Le(q, 1n), +hl: T.Le(h, 1n)) -> Share(k, 0n, q, h, 0n, 0n, 90n, 0n, 13n, 0n, 0n):
  (({==}, {==}), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{180n, T.V{0n}}}, T.Plus{T.Times{90n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{2n, T.Times{90n, T.V{0n}}}, T.Plus{T.K{0n}, T.Times{45n, T.V{1n}}}}}}, [], [k, Nat.mul(h, k)], Unit{}, {==}), A.zero_le(Nat.mul(120n, k))), (Unit{}, (({==}, {==}), (ql, hl)))))

