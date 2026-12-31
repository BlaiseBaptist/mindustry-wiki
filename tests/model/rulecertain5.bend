import Base
import ../../model/AnyUp.bend as Up
import ../../model/FiveBelt.bend as Five
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/RuleCertain5.bend as C
import ../../model/RuleNamed.bend as N
import ../../model/Table.bend as X
import ../../model/Tight.bend as Tight

# The 7x4 at 15/2 silicon a second and at 61/10, with what is still open as arguments.

def full(claim: Up.AnyUp(Five.five(), X.rate(150n)), tight: Tight.NoTight()) ->
    N.Best(R.Request{R.Rate{15n, 1n}, R.Rate{15n, 1n}, R.Rate{15n, 0n}}, C.seven_by_four(R.Rate{15n, 1n}), 28n, 1n):
  C.best_7x4(claim, tight, R.Rate{15n, 1n}, R.Rate{15n, 1n}, R.Rate{15n, 0n}, {==}, {==}, {==}, {==})

def least(claim: Up.AnyUp(Five.five(), X.rate(150n)), tight: Tight.NoTight()) ->
    N.Best(R.Request{R.Rate{61n, 9n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}}, C.seven_by_four(R.Rate{61n, 9n}), 28n, 1n):
  C.best_7x4(claim, tight, R.Rate{61n, 9n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}, {==}, {==}, {==}, {==})

# 6 is not more than 6.
def not_more(h: N.More(R.Rate{12n, 1n}, R.Rate{6n, 0n})) -> Empty:
  M.clash(Equal.sym(Bool, True{}, False{}, h))
