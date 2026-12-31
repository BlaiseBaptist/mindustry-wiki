import Base
import ./Arith.bend as A
import ./GenLinePay.bend as Pa
import ./Machine.bend as M
import ./Timing.bend as T

# From the targets of a block to the block (explore/genlines/README.md, 1, 2 and 5). Arithmetic only: what a real block does in a tick
# comes in as an argument of the laws.
#
#   lack  what a maker, or a block and all behind it, lacks to be full        loss  what it may lack and still count as full, 0 for a maker
#   debt  of a block, 0 for a maker

type Goal is Data:
  Goal{lack: Nat, loss: Nat, debt: Nat}

def lacks(gs: +List<Goal>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{Goal{lack, loss, debt}, r}:
      Nat.add(lack, lacks(r))

def losses(gs: +List<Goal>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{Goal{lack, loss, debt}, r}:
      Nat.add(loss, losses(r))

def most(gs: +List<Goal>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{Goal{lack, loss, debt}, r}:
      Nat.max(debt, most(r))

def OneOf(-X: Data, -Y: Data) -> Data:
  Either<&2, &2, X, Y>

# A target that refuses: it has a debt of up (GenLineServe.full_owes), or it is as good as full. A maker that refuses is full.
def Refuse(gs: +List<Goal>, +up: Nat) -> Data:
  match gs:
    case Nil{}:
      Unit
    case Con{Goal{+lack, +loss, +debt}, r}:
      M.Both(OneOf(T.Le(up, debt), T.Le(lack, loss)), Refuse(r, up))

# ---- All targets refuse ----

def refuse_one(+up: Nat, +lack: Nat, +loss: Nat, +debt: Nat, +d: Nat, +x: Nat, +y: Nat, one: OneOf(T.Le(up, debt), T.Le(lack, loss)), rest: OneOf(T.Le(up, d), T.Le(x, y))) ->
    OneOf(T.Le(up, Nat.max(debt, d)), T.Le(Nat.add(lack, x), Nat.add(loss, y))):
  match one rest:
    case Inl{+a} rest:
      Inl{A.le_trans(up, debt, Nat.max(debt, d), a, Pa.le_max_a(debt, d))}
    case Inr{+a} Inl{+b}:
      Inl{A.le_trans(up, d, Nat.max(debt, d), b, Pa.le_max_b(debt, d))}
    case Inr{+a} Inr{+b}:
      Inr{A.add_le_add(lack, loss, x, y, a, b)}

# Then one of them has a debt that lasts, or together they lack no more than their losses: they aren't hungry.
law all_refuse:
  for gs: +List<Goal>
  for +up: Nat
  for h: Refuse(gs, up)
  OneOf(T.Le(up, most(gs)), T.Le(lacks(gs), losses(gs)))

def all_refuse(gs, up, h):
  match gs:
    case Nil{}:
      Inr{A.zero_le(0n)}
    case Con{Goal{+lack, +loss, +debt}, +r}:
      (one, rest) = h
      refuse_one(up, lack, loss, debt, most(r), lacks(r), losses(r), one, all_refuse(r, up, rest))

# ---- While the block is slow ----

# a ticks later: the m makers behind it did at most a step each in a tick. So its targets become hungry only after more than n ticks.
law slow:
  for +m: Nat
  for +x: Nat
  for +y: Nat
  for +x2: Nat
  for +a: Nat
  for +n: Nat
  for +an: T.Le(a, n)
  for +used: T.Le(x2, Nat.add(x, Nat.mul(m, a)))
  for +h: T.Le(x, y)
  T.Le(x2, Nat.add(y, Nat.mul(m, n)))

def slow(m, x, y, x2, a, n, an, used, h):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{3n}, T.V{1n}}],
    [x2, y, Nat.mul(m, n), x, Nat.mul(m, a)], (used, (A.mul_le_mul_l(m, a, n, an), (h, Unit{}))), {==})

# The debt of the target lasts: a ticks later it is still k.
def later(a: Nat, +k: Nat, +d: Nat) -> Nat:
  match a:
    case 0n:
      d
    case 1n+p:
      later(p, k, Pa.fall(k, 0n, d))

law lasting:
  for a: Nat
  for +k: Nat
  for +x: Nat
  for +d: Nat
  for +h: T.Le(Nat.add(Nat.mul(k, a), x), d)
  T.Le(x, later(a, k, d))

def lasting(a, k, x, d, h):
  match a:
    case 0n:
      A.le_trans(x, Nat.add(Nat.mul(k, 0n), x), d, A.le_add_l(Nat.mul(k, 0n), x), h)
    case 1n+ +p:
      lasting(p, k, x, Pa.fall(k, 0n, d), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}},
        [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{5n}, T.V{2n}}}, T.Claim{T.V{5n}, T.V{4n}}],
        [Nat.mul(k, p), x, k, d, Pa.fall(k, 0n, d), Nat.sub(d, k)],
        ((%A.mul_succ(k, p) : T.Le(Nat.add(_, x), d)
          h), (Pa.sub_most(k, d), (Pa.le_max_b(0n, Nat.sub(d, k)), Unit{}))), {==}))

# ---- The first block ----

# It refuses, so it is full, and its targets aren't hungry: all of the line lacks at most its loss.
law line_full:
  for gs: +List<Goal>
  for +m: Nat
  for +lag: Nat
  for +own: Nat
  for +full: {own == 0n : Nat}
  for +calm: T.Le(lacks(gs), Nat.add(losses(gs), Nat.mul(m, 1n+lag)))
  T.Le(Nat.add(own, lacks(gs)), Nat.add(losses(gs), Nat.mul(m, 1n+lag)))

def line_full(gs, m, lag, own, full, calm):
  %Equal.sym(Nat, own, 0n, full) : T.Le(Nat.add(_, lacks(gs)), Nat.add(losses(gs), Nat.mul(m, 1n+lag)))
  calm
