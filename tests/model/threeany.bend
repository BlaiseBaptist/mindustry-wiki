import Base
import ../../model/AnySupply.bend as S
import ../../model/AnyUp.bend as Up
import ../../model/Blocks.bend as B
import ../../model/KeepUp.bend as K
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb
import ../../model/ThreeAny.bend as Any
import ../../model/ThreeGood.bend as G

# What model/ThreeAny.bend proves, used and with its edges.

# The claim is about rates up to 4.5 a second, by its number.
def up_to_most() -> Up.AnyUp(G.three(), R.Rate{90n, 19n}):
  Any.three_any()

def at(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

def most() -> R.Rate:
  R.Rate{9n, 1n}

# At exactly 4.5 silicon a second, connected for 11 coal and 11 sand, with 4.5 and 9 guaranteed.
def just_enough(+l: B.Luck) ->
    Up.SteadyAny(K.begin(G.three(), at(11n), at(11n), M.Nominal{}, l), K.begin(G.three(), at(11n), at(11n), M.Float{}, l), most(), S.asked(Tb.made(G.three(), most(), at(9n)))):
  Any.three_any(most(), {==}, {==}, at(11n), at(11n), (({==}, {==}), ({==}, {==})), most(), at(9n), (({==}, {==}), ({==}, {==})), {==}, l)

# Less coal than is used is no such guarantee.
def too_little(h: K.Enough(Tb.base_of(G.three()), most(), at(4n), at(9n))) -> Empty:
  (a, b) = h
  (c, d) = a
  M.clash(c)

# 4.6 a second is above the claim.
def too_much(h: R.Le(R.Rate{46n, 9n}, Tb.rate(90n))) -> Empty:
  M.clash(h)

# The print starts empty: no silicon is counted that was not made.
def starts_empty() -> {S.levels_of(Any.state0()) == [0n, 0n] : +List<Nat>}:
  {==}
