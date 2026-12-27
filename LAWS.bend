import Base
import ./Objective.bend as Objective
import ./Optimize.bend as Opt
import ./Generate.bend as G

# One algorithm for all requests, not a certificate checker. The request r
# is a runtime input, so one compiled program serves them all; P and query
# are fixed at compile time but must handle every request. The other inputs
# contain feasibility evidence only: no optimum, shortlist or search trace.
# A legal seed guarantees the search must return a deployment. Withholding
# and returning an unproved seed are not alternatives to constructing it.
law generate:
  for ~R: Data
  for ~P: R -> Nat -> Nat -> Type
  for ~query: @r:R -> @a:Nat -> @c:Nat -> G.decide(P(r, a, c))
  for +r: R
  for -placed: +List<U32> -> Type
  for -serves: R -> +List<U32> -> Nat -> Type
  for w: +List<U32> -> Nat
  for h: +List<U32> -> Nat
  for items: +List<U32> -> Nat
  for same: {P(r) == (a => c => Opt.feasible(R, r, placed, serves, w, h, items, a, c)) : Nat -> Nat -> Type}
  for +area: Nat
  for +cost: Nat
  for seed: P(r, area, cost)
  for caps: G.limits(area, P(r), 0n)
  exs bytes: +List<U32>
  exs copies: Nat
  Objective.is_minimal(R, r, x => Opt.legal(placed, w, h, x), serves, w, h, items, bytes, copies)
