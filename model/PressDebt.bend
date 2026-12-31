import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressSift.bend as S
import ./PressSums3.bend as Z
import ./PressState3.bend as St
import ./Timing.bend as T

# What the three presses owe, less the work of a turn: n ticks of work, k each.
# Written by explore/graphite/proof/pre.py from debt.src.

def unsure(b: Bool, h: S.Yes(b || False{})) -> S.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      h

# x less n, but not below 0, said in the way the bounds of PressSums3 ask for.
def Less(+x: Nat, +n: Nat, +s: Nat) -> Data:
  S.Yes(Nat.is_le(s, 0n) || (Nat.is_le(Nat.add(s, n), x) || False{}))

def less_up(b: Bool, +s: Nat, +n: Nat, +x: Nat, h: S.Yes(b || (Nat.is_le(Nat.add(s, n), x) || False{}))) -> S.Yes(b || (Nat.is_le(Nat.add(s, 1n+n), 1n+x) || False{})):
  match b:
    case True{}:
      {==}
    case False{}:
      +it = {unsure(Nat.is_le(Nat.add(s, n), x), h) : T.Le(Nat.add(s, n), x)}
      Z.sure(Nat.is_le(Nat.add(s, 1n+n), 1n+x), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [s, n, x], (it, Unit{}), {==}))

def less_all(b: Bool, +x: Nat) -> S.Yes(b || (Nat.is_le(Nat.add(x, 0n), x) || False{})):
  match b:
    case True{}:
      {==}
    case False{}:
      Z.sure(Nat.is_le(Nat.add(x, 0n), x), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [T.Claim{T.V{0n}, T.V{0n}}], [x], (A.le_refl(x), Unit{}), {==}))

def less(x: Nat, n: Nat) -> Less(x, n, Nat.sub(x, n)):
  match x n:
    case 0n 0n:
      {==}
    case 0n 1n+m:
      {==}
    case 1n++p 0n:
      less_all(Nat.is_le(1n+p, 0n), 1n+p)
    case 1n++p 1n++m:
      less_up(Nat.is_le(Nat.sub(p, m), 0n), Nat.sub(p, m), m, p, less(p, m))

def most(x: Nat, n: Nat) -> T.Le(x, Nat.add(Nat.sub(x, n), n)):
  match x n:
    case 0n 0n:
      {==}
    case 0n 1n++m:
      {==}
    case 1n++p 0n:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{0n}}], [p], (A.le_refl(p), Unit{}), {==})
    case 1n++p 1n++m:
      +it = {most(p, m) : T.Le(p, Nat.add(Nat.sub(p, m), m))}
      +s = {Nat.sub(p, m) : Nat}
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [p, s, m], (it, Unit{}), {==})

# The debt stays under y ticks of work, and what the supply owes.
def under_if(b: Bool, +k: Nat, +g: Nat, +d: Nat, +y: Nat, +n: Nat, +s: Nat, +low: {Nat.is_le(s, 0n) == b : Bool}, h: S.Yes(b || (Nat.is_le(Nat.add(s, Nat.mul(n, k)), d) || False{})), +top: T.Le(d, Nat.add(Nat.mul(y, k), g))) -> T.Le(s, Nat.add(Nat.mul(Nat.sub(y, n), k), g)):
  match b:
    case True{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [s, Nat.mul(Nat.sub(y, n), k), g], (low, Unit{}), {==})
    case False{}:
      +it = {unsure(Nat.is_le(Nat.add(s, Nat.mul(n, k)), d), h) : T.Le(Nat.add(s, Nat.mul(n, k)), d)}
      +more = {(%A.add_mul(Nat.sub(y, n), n, k) : T.Le(Nat.mul(y, k), _); A.mul_le_mul_r(y, Nat.add(Nat.sub(y, n), n), k, most(y, n))) : T.Le(Nat.mul(y, k), Nat.add(Nat.mul(Nat.sub(y, n), k), Nat.mul(n, k)))}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{5n}, T.V{2n}}}, T.Claim{T.V{5n}, T.Plus{T.V{1n}, T.V{3n}}}], [s, Nat.mul(Nat.sub(y, n), k), g, Nat.mul(n, k), d, Nat.mul(y, k)], (it, (top, (more, Unit{}))), {==})

def under(+k: Nat, +g: Nat, +d: Nat, +y: Nat, +n: Nat, +top: T.Le(d, Nat.add(Nat.mul(y, k), g))) -> T.Le(Nat.sub(d, Nat.mul(n, k)), Nat.add(Nat.mul(Nat.sub(y, n), k), g)):
  under_if(Nat.is_le(Nat.sub(d, Nat.mul(n, k)), 0n), k, g, d, y, n, Nat.sub(d, Nat.mul(n, k)), {==}, less(d, Nat.mul(n, k)), top)

def Debts(+k: Nat, +g: Nat, +base: Nat, +left: Nat, +d: Nat, +c: Nat, +yy: Nat, +vv: Nat) -> Data:
  M.Both(St.Paid3(k, base, left, d, c), M.Both(T.Le(d, Nat.mul(yy, k)), T.Le(d, Nat.add(Nat.mul(vv, k), g))))

def capped(+k: Nat, +d: Nat, +yy: Nat, +n: Nat, +top: T.Le(d, Nat.mul(yy, k))) -> T.Le(Nat.sub(d, Nat.mul(n, k)), Nat.mul(Nat.sub(yy, n), k)):
  +it = {under(k, 0n, d, yy, n, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [d, Nat.mul(yy, k)], (top, Unit{}), {==})) : T.Le(Nat.sub(d, Nat.mul(n, k)), Nat.add(Nat.mul(Nat.sub(yy, n), k), 0n))}
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [Nat.sub(d, Nat.mul(n, k)), Nat.mul(Nat.sub(yy, n), k)], (it, Unit{}), {==})

# A tick of work. left: what the three crafts have left, o: after it.
def works(+k: Nat, +g: Nat, +base: Nat, +left: Nat, +o: Nat, +d: Nat, +c: Nat, +yy: Nat, +vv: Nat, +n: Nat, +sum: T.Le(Nat.add(o, n), left), h: Debts(k, g, base, left, d, c, yy, vv)) ->
    Debts(k, g, base, o, Nat.sub(d, Nat.mul(n, k)), c, Nat.sub(yy, n), Nat.sub(vv, n)):
  (paid_, (cap, line)) = h
  +paid = {paid_ : St.Paid3(k, base, left, d, c)}
  +le = {(%A.add_mul(o, n, k) : T.Le(_, Nat.mul(left, k)); A.mul_le_mul_r(Nat.add(o, n), left, k, sum)) : T.Le(Nat.add(Nat.mul(o, k), Nat.mul(n, k)), Nat.mul(left, k))}
  +all = {most(d, Nat.mul(n, k)) : T.Le(d, Nat.add(Nat.sub(d, Nat.mul(n, k)), Nat.mul(n, k)))}
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{270n, T.V{3n}}, T.Times{90n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.Times{270n, T.V{3n}}, T.Times{90n, T.V{4n}}}}}, T.Claim{T.Plus{T.V{1n}, T.V{7n}}, T.V{5n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}], [base, Nat.mul(o, k), Nat.sub(d, Nat.mul(n, k)), k, Nat.mul(c, k), Nat.mul(left, k), d, Nat.mul(n, k)], (paid, (le, (all, Unit{}))), {==}),
    (capped(k, d, yy, n, cap), under(k, g, d, vv, n, line)))

# The end of a craft with n ticks left, and the next one begins: 90 more are asked, and one craft more is over.
def ends(+k: Nat, +g: Nat, +base: Nat, +left: Nat, +o: Nat, +d: Nat, +c: Nat, +yy: Nat, +vv: Nat, +n: Nat, +sum: T.Le(o, Nat.add(left, 90n)), +sum2: T.Le(Nat.add(o, n), Nat.add(left, 90n)), h: Debts(k, g, base, left, d, c, yy, vv)) ->
    Debts(k, g, base, o, Nat.sub(d, Nat.mul(n, k)), 1n+c, Nat.sub(yy, n), Nat.sub(vv, n)):
  (paid_, (cap, line)) = h
  +paid = {paid_ : St.Paid3(k, base, left, d, c)}
  +up = {A.mul_le_mul_r(Nat.add(o, n), Nat.add(left, 90n), k, sum2) : T.Le(Nat.mul(Nat.add(o, n), k), Nat.mul(Nat.add(left, 90n), k))}
  +le = {(%A.add_mul(o, n, k) : T.Le(_, Nat.add(Nat.mul(left, k), Nat.mul(90n, k))); (%A.add_mul(left, 90n, k) : T.Le(Nat.mul(Nat.add(o, n), k), _); up)) : T.Le(Nat.add(Nat.mul(o, k), Nat.mul(n, k)), Nat.add(Nat.mul(left, k), Nat.mul(90n, k)))}
  +all = {most(d, Nat.mul(n, k)) : T.Le(d, Nat.add(Nat.sub(d, Nat.mul(n, k)), Nat.mul(n, k)))}
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{270n, T.V{3n}}, T.Times{90n, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.Times{270n, T.V{3n}}, T.Times{90n, T.V{4n}}}}}, T.Claim{T.Plus{T.V{1n}, T.V{7n}}, T.Plus{T.V{5n}, T.Times{90n, T.V{3n}}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}], [base, Nat.mul(o, k), Nat.sub(d, Nat.mul(n, k)), k, Nat.mul(c, k), Nat.mul(left, k), d, Nat.mul(n, k)], (paid, (le, (all, Unit{}))), {==}),
    (capped(k, d, yy, n, cap), under(k, g, d, vv, n, line)))

# ---- One less ----

def most_one(+x: Nat) -> T.Le(x, 1n+Nat.sub(x, 1n)):
  %A.add_comm(Nat.sub(x, 1n), 1n) : T.Le(x, _)
  most(x, 1n)

def less_one(+x: Nat) -> S.Yes(Nat.is_le(Nat.sub(x, 1n), 0n) || (Nat.is_le(1n+Nat.sub(x, 1n), x) || False{})):
  %A.add_comm(Nat.sub(x, 1n), 1n) : S.Yes(Nat.is_le(Nat.sub(x, 1n), 0n) || (Nat.is_le(_, x) || False{}))
  less(x, 1n)

def pred_most(w: Nat) -> T.Le(w, 1n+A.pred(w)):
  match w:
    case 0n:
      {==}
    case 1n++i:
      A.le_refl(i)

def pred_less_up(b: Bool, +i: Nat) -> S.Yes(b || (Nat.is_le(1n+i, 1n+i) || False{})):
  match b:
    case True{}:
      {==}
    case False{}:
      Z.sure(Nat.is_le(i, i), A.le_refl(i))

def pred_less(w: Nat) -> S.Yes(Nat.is_le(A.pred(w), 0n) || (Nat.is_le(1n+A.pred(w), w) || False{})):
  match w:
    case 0n:
      {==}
    case 1n++i:
      pred_less_up(Nat.is_le(i, 0n), i)
