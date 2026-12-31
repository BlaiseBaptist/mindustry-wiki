import Base
import ../../model/AnySupply.bend as S
import ../../model/AnyUp.bend as AU
import ../../model/Blocks.bend as B
import ../../model/KeepUp.bend as K
import ../../model/Machine.bend as M
import ../../model/OneAny.bend as O
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb

# The law under its full name, with nothing left to assume.
def whole() -> AU.AnyUp(Tb.chosen(1n), Tb.rate(Tb.units_at(1n))):
  O.one_any()

# 1.5 silicon a second, connected for and guaranteed exactly the coal and sand it uses.
def full(+l: B.Luck) -> AU.SteadyAny(K.begin(Tb.chosen(1n), R.Rate{3n, 1n}, R.Rate{3n, 0n}, M.Nominal{}, l), K.begin(Tb.chosen(1n), R.Rate{3n, 1n}, R.Rate{3n, 0n}, M.Float{}, l),
  R.Rate{3n, 1n}, S.asked(Tb.made(Tb.chosen(1n), R.Rate{3n, 1n}, R.Rate{3n, 0n}))):
  O.one_any(R.Rate{3n, 1n}, {==}, {==}, R.Rate{3n, 1n}, R.Rate{3n, 0n}, (({==}, {==}), ({==}, {==})), R.Rate{3n, 1n}, R.Rate{3n, 0n}, (({==}, {==}), ({==}, {==})), {==}, l)

# A tenth of a silicon a second, connected for more than is guaranteed.
def least(+l: B.Luck) -> AU.SteadyAny(K.begin(Tb.chosen(1n), R.Rate{4n, 0n}, R.Rate{4n, 0n}, M.Nominal{}, l), K.begin(Tb.chosen(1n), R.Rate{4n, 0n}, R.Rate{4n, 0n}, M.Float{}, l),
  R.Rate{1n, 9n}, S.asked(Tb.made(Tb.chosen(1n), R.Rate{1n, 9n}, R.Rate{2n, 9n}))):
  O.one_any(R.Rate{1n, 9n}, {==}, {==}, R.Rate{4n, 0n}, R.Rate{4n, 0n}, (({==}, {==}), ({==}, {==})), R.Rate{1n, 9n}, R.Rate{2n, 9n}, (({==}, {==}), ({==}, {==})), {==}, l)
