import Base
import ../../model/Best.bend as B
import ../../model/Least.bend as L
import ../../model/Machine.bend as M
import ../../model/Place.bend as P
import ../../model/Rate.bend as R

# Checked by --verdict.

# The 4x2 print passes the trial, and meets the bound exactly: 8 tiles, 66 items.
def oven_trial() -> L.Yes(M.trial(B.oven())):
  {==}

def oven_bound() -> L.Yes(Nat.is_le(8n, Nat.mul(P.w(B.oven()), P.h(B.oven())))) & L.Yes(Nat.is_le(66n, P.items(B.oven()))):
  L.bound()(B.oven(), oven_trial())

def oven_exact() -> {(Nat.mul(P.w(B.oven()), P.h(B.oven())), P.items(B.oven())) == (8n, 66n) : Nat & Nat}:
  {==}

# The theorem with the proved bound; the other two facts stay parameters.
def best(one_oven: B.OneOven(), seed: B.Seed(), +q: R.Request) -> B.Answer(q) | B.Unserved(q):
  B.best(one_oven, seed, L.bound(), q)
