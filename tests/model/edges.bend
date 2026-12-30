import Base
import ../../model/Edges.bend as Ed
import ../../model/Final.bend as F
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule

# The print of cost 126 with coal at the gate (model/Edges.bend).

def ask(+n: Nat, +p: Nat) -> R.Request:
  R.Request{R.Rate{n, p}, R.Rate{n, p}, R.Rate{Nat.mul(2n, n), p}}

def size() -> {F.area(Ed.print(Ed.gate(Ed.Over{}), M.Sand{}, M.Coal{}, R.Rate{4n, 0n}, R.Rate{2n, 0n})) == 12n : Nat}:
  {==}

# At 2 a second it is legal, and above it isn't.
def at_two() -> {L.legal(Ed.print(Ed.gate(Ed.Over{}), M.Sand{}, M.Coal{}, R.Rate{4n, 0n}, R.Rate{2n, 0n}), ask(2n, 0n)) == True{} : Bool}:
  {==}

def above(w: Rule.works(ask(21n, 9n), Ed.print(Ed.gate(Ed.Over{}), M.Sand{}, M.Coal{}, R.Rate{4n, 0n}, R.Rate{3n, 0n}), 1n)) -> Empty:
  M.clash(Ed.coal_high(Ed.Over{}, ask(21n, 9n), R.Rate{4n, 0n}, R.Rate{3n, 0n}, w))

# 1.55 a second is met by neither gate.
def below(g: Ed.Gate, +r: R.Rate, +t: R.Rate, w: Rule.works(ask(31n, 19n), Ed.print(Ed.gate(g), M.Sand{}, M.Coal{}, r, t), 1n)) -> Empty:
  Ed.coal_low(g, ask(31n, 19n), r, t, ({==}, {==}), w)
