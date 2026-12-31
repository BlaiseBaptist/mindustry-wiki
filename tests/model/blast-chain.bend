import Base
import ../../model/BlastChainBest.bend as Be
import ../../model/BlastChainBoth.bend as Bo
import ../../model/BlastChainOne.bend as One
import ../../model/GenBest.bend as X
import ../../model/GenCopies.bend as C
import ../../model/Rate.bend as R

# The best answer for 3/4 blast compound a second from coal, lead, sand and spore pods, with
# just what that takes of each: coal and spore pods 3/4, lead and sand 3/2 a second.

def enough() -> +List<R.Rate>:
  [R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 3n}, R.Rate{3n, 3n}]

def three_quarters() -> X.Best(Bo.ask(R.Rate{3n, 3n}, enough()), C.design_of(Be.chain(), Bo.ask(R.Rate{3n, 3n}, enough()), 1n), 1n):
  One.best_chain(R.Rate{3n, 3n}, enough(), {==}, {==}, {==})
