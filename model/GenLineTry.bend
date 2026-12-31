import Base
import ./Arith.bend as A
import ./GenLinePay.bend as Pa
import ./Timing.bend as T

# An item that is due was offered w ticks ago and refused, and the targets were hungry: one of them owed k (1 + lag) then
# (GenLineCalm.all_refuse). d: the largest debt among the targets. If the block tries again within lag ticks, a target owes at least
# a tick all the time: 2 of explore/genlines/README.md. Arithmetic only.
#
# Tries: a router and a junction every tick (GenLineHub.hub_is, GenLineLane.lane_is), the link of a bridge every fourth.

def Owing(+k: Nat, +lag: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.mul(k, 1n+lag), Nat.add(d, Nat.mul(k, w)))

law refused:
  for +k: Nat
  for +lag: Nat
  for +d: Nat
  for +h: T.Le(Nat.mul(k, 1n+lag), d)
  Owing(k, lag, 0n, d)

def refused(k, lag, d, h):
  A.le_trans(Nat.mul(k, 1n+lag), d, Nat.add(d, Nat.mul(k, 0n)), h, A.le_add_r(d, Nat.mul(k, 0n)))

law owing_tick:
  for +k: Nat
  for +lag: Nat
  for +w: Nat
  for +d: Nat
  for +h: Owing(k, lag, w, d)
  Owing(k, lag, 1n+w, Pa.fall(k, 0n, d))

def owing_tick(k, lag, w, d, h):
  %Equal.sym(Nat, Nat.mul(k, 1n+w), Nat.add(k, Nat.mul(k, w)), A.mul_succ(k, w)) : T.Le(Nat.mul(k, 1n+lag), Nat.add(Pa.fall(k, 0n, d), _))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{2n}}],
    [Nat.mul(k, 1n+lag), d, Pa.fall(k, 0n, d), k, Nat.mul(k, w), Nat.sub(d, k)], (h, (Pa.sub_most(k, d), (Pa.le_max_b(0n, Nat.sub(d, k)), Unit{}))), {==})

# A target took an item meanwhile, from this block.
law owing_more:
  for +k: Nat
  for +lag: Nat
  for +w: Nat
  for +d: Nat
  for +d2: Nat
  for +up: T.Le(d, d2)
  for +h: Owing(k, lag, w, d)
  Owing(k, lag, w, d2)

def owing_more(k, lag, w, d, d2, up, h):
  A.le_trans(Nat.mul(k, 1n+lag), Nat.add(d, Nat.mul(k, w)), Nat.add(d2, Nat.mul(k, w)), h, A.add_le_add_r(d, d2, Nat.mul(k, w), up))

law owes:
  for +k: Nat
  for +lag: Nat
  for +w: Nat
  for +d: Nat
  for +soon: T.Le(w, lag)
  for +h: Owing(k, lag, w, d)
  T.Le(k, d)

def owes(k, lag, w, d, soon, h):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}],
    [k, d, Nat.mul(k, lag), Nat.mul(k, w)], ((%A.mul_succ(k, lag) : T.Le(_, Nat.add(d, Nat.mul(k, w)))
      h), (A.mul_le_mul_l(k, w, lag, soon), Unit{})), {==})
