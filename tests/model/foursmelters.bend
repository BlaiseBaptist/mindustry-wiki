import Base
import ../../model/AnySupply.bend as S
import ../../model/AnyUp.bend as Up
import ../../model/Blocks.bend as B
import ../../model/FourPrint.bend as Pr
import ../../model/FourSmelters.bend as Four
import ../../model/KeepUp.bend as K
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb

# What model/FourSmelters.bend proves, used and with its edges.

# The claim is about rates up to 6 a second, by its number.
def up_to_most() -> Up.AnyUp(Pr.four(), R.Rate{120n, 19n}):
  Four.four_any()

def at(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# At exactly 6 silicon a second, connected for 6 coal and 12 sand, with as much guaranteed.
def just_enough(+l: B.Luck) ->
    Up.SteadyAny(K.begin(Pr.four(), at(6n), at(12n), M.Nominal{}, l), K.begin(Pr.four(), at(6n), at(12n), M.Float{}, l), at(6n), S.asked(Tb.made(Pr.four(), at(6n), at(12n)))):
  Four.four_any(at(6n), {==}, {==}, at(6n), at(12n), (({==}, {==}), ({==}, {==})), at(6n), at(12n), (({==}, {==}), ({==}, {==})), {==}, l)

# Below it, connected for more than the inlets guarantee.
def uneven(+l: B.Luck) ->
    Up.SteadyAny(K.begin(Pr.four(), at(11n), at(12n), M.Nominal{}, l), K.begin(Pr.four(), at(11n), at(12n), M.Float{}, l), at(5n), S.asked(Tb.made(Pr.four(), at(5n), at(11n)))):
  Four.four_any(at(5n), {==}, {==}, at(11n), at(12n), (({==}, {==}), ({==}, {==})), at(5n), at(11n), (({==}, {==}), ({==}, {==})), {==}, l)

# Less sand than is used is no such guarantee.
def too_little(h: K.Enough(Tb.base_of(Pr.four()), at(6n), at(6n), at(11n))) -> Empty:
  (a, b) = h
  (c, d) = a
  M.clash(d)

# 6.1 a second is above the claim.
def too_much(h: R.Le(R.Rate{61n, 9n}, Tb.rate(120n))) -> Empty:
  M.clash(h)

# The print starts empty.
def starts_empty() -> {S.levels_of(Four.state0()) == [0n, 0n] : +List<Nat>}:
  {==}
