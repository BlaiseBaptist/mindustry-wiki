import Base
import ../../model/AnySupply.bend as S
import ../../model/AnyUp.bend as Up
import ../../model/Blocks.bend as B
import ../../model/GateAny.bend as Any
import ../../model/GatePrint.bend as Gp
import ../../model/KeepUp.bend as K
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb

# What model/GateAny.bend proves, used and with its edges.

def at(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# At exactly 2 silicon a second, connected for 4 coal and 4 sand, with 2 and 4 guaranteed.
def at_most(+l: B.Luck) ->
    Up.SteadyAny(K.begin(Gp.two(), at(4n), at(4n), M.Nominal{}, l), K.begin(Gp.two(), at(4n), at(4n), M.Float{}, l), at(2n), S.asked(Tb.made(Gp.two(), at(2n), at(4n)))):
  Any.gate_any(at(2n), {==}, {==}, {==}, at(4n), at(4n), (({==}, {==}), ({==}, {==})), at(2n), at(4n), (({==}, {==}), ({==}, {==})), {==}, l)

# At exactly 30/19, with no more than it uses.
def at_least(+l: B.Luck) ->
    Up.SteadyAny(K.begin(Gp.two(), R.Rate{30n, 18n}, R.Rate{60n, 18n}, M.Nominal{}, l), K.begin(Gp.two(), R.Rate{30n, 18n}, R.Rate{60n, 18n}, M.Float{}, l), R.Rate{30n, 18n}, S.asked(Tb.made(Gp.two(), R.Rate{30n, 18n}, R.Rate{60n, 18n}))):
  Any.gate_any(R.Rate{30n, 18n}, {==}, {==}, {==}, R.Rate{30n, 18n}, R.Rate{60n, 18n}, (({==}, {==}), ({==}, {==})), R.Rate{30n, 18n}, R.Rate{60n, 18n}, (({==}, {==}), ({==}, {==})), {==}, l)

# Less coal than is used is no such guarantee.
def too_little(h: K.Enough(Tb.base_of(Gp.two()), at(2n), at(1n), at(4n))) -> Empty:
  (a, b) = h
  (c, d) = a
  M.clash(c)

# 3/2 a second is below the claim, 2.1 above it.
def too_slow(h: R.Le(Gp.least(), R.Rate{3n, 1n})) -> Empty:
  M.clash(h)

def too_much(h: R.Le(R.Rate{21n, 9n}, Gp.most())) -> Empty:
  M.clash(h)

# The print starts empty.
def starts_empty() -> {S.levels_of(Any.state0()) == [0n, 0n] : +List<Nat>}:
  {==}
