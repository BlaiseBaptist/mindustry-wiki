import Base
import ../../model/Best.bend as B
import ../../model/Bound.bend as Bound
import ../../model/Rate.bend as R

# Checked by --verdict.

# Bound.one_oven fills Best.best's OneOven argument; the seed and the trial
# bound stay parameters.
law answered:
  for seed: B.Seed()
  for bound: B.TrialBound()
  for +q: R.Request
  B.Answer(q) | B.Unserved(q)

def answered(seed, bound, q):
  B.best(Bound.one_oven_law(), seed, bound, q)

# The law itself, at exactly the type Best.OneOven().
def one_oven() -> B.OneOven():
  Bound.one_oven_law()
