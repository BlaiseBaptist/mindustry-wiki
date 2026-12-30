import Base
import ../../model/AnyUp.bend as Up
import ../../model/Final.bend as F
import ../../model/FiveBelt.bend as Five
import ../../model/FourPrint.bend as Four
import ../../model/ManyCopies.bend as Many
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/Table.bend as X
import ../../model/ThreeGood.bend as Three

# The laws in use at their largest rates, and the sizes at which one print loses
# to the copies: the last size that wins and the first that doesn't.

def at_twelve() -> Rule.works(R.Request{R.Rate{12n, 0n}, R.Rate{12n, 0n}, R.Rate{24n, 0n}},
    X.design_of(Four.four(), R.Request{R.Rate{12n, 0n}, R.Rate{12n, 0n}, R.Rate{24n, 0n}}, 2n), 2n):
  Many.two_sixfours(R.Rate{12n, 0n}, R.Rate{12n, 0n}, R.Rate{24n, 0n}, {==}, {==}, {==}, {==})

def at_thirteen_half() -> Rule.works(R.Request{R.Rate{27n, 1n}, R.Rate{14n, 0n}, R.Rate{27n, 0n}},
    X.design_of(Three.three(), R.Request{R.Rate{27n, 1n}, R.Rate{14n, 0n}, R.Rate{27n, 0n}}, 3n), 3n):
  Many.three_sixthrees(R.Rate{27n, 1n}, R.Rate{14n, 0n}, R.Rate{27n, 0n}, {==}, {==}, {==}, {==})

def at_fifteen(five: Up.AnyUp(Five.five(), X.rate(150n))) -> Rule.works(R.Request{R.Rate{15n, 0n}, R.Rate{15n, 0n}, R.Rate{30n, 0n}},
    X.design_of(Five.five(), R.Request{R.Rate{15n, 0n}, R.Rate{15n, 0n}, R.Rate{30n, 0n}}, 2n), 2n):
  Many.two_sevenfours(five, R.Rate{15n, 0n}, R.Rate{15n, 0n}, R.Rate{30n, 0n}, {==}, {==}, {==}, {==})

def wins_57() -> {F.wins(F.Plan{57n, 1n}, F.Plan{24n, 2n}) == True{} : Bool}:
  {==}

def loses_58() -> {F.wins(F.Plan{58n, 1n}, F.Plan{24n, 2n}) == False{} : Bool}:
  {==}

def wins_67() -> {F.wins(F.Plan{67n, 1n}, F.Plan{28n, 2n}) == True{} : Bool}:
  {==}

def loses_68() -> {F.wins(F.Plan{68n, 1n}, F.Plan{28n, 2n}) == False{} : Bool}:
  {==}

def wins_77() -> {F.wins(F.Plan{77n, 1n}, F.Plan{18n, 3n}) == True{} : Bool}:
  {==}

def loses_78() -> {F.wins(F.Plan{78n, 1n}, F.Plan{18n, 3n}) == False{} : Bool}:
  {==}

def wins_103() -> {F.wins(F.Plan{103n, 1n}, F.Plan{24n, 3n}) == True{} : Bool}:
  {==}

def loses_104() -> {F.wins(F.Plan{104n, 1n}, F.Plan{24n, 3n}) == False{} : Bool}:
  {==}
