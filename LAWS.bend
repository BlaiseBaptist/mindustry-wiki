import Base
import ./Objective.bend as Objective
import ./Optimize.bend as Opt
import ./Generate.bend as G

# The order. A deployment is (a, n, c): n copies of a print of a tiles,
# costing c items in all. Objective.no_worse compares the placement score
# a * n * 1.2^(n-1) exactly, then copies, then total cost.

law score_spec:
  for +a: Nat
  for +n: Nat
  for +m: Nat
  {Objective.weight(a, n, m) ==
    Nat.mul(Nat.mul(Nat.mul(a, n), Nat.pow(6n, Nat.sub(n, 1n))), Nat.pow(5n, Nat.sub(m, 1n))) : Nat}

law order_refl:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  Objective.no_worse(a, n, c, a, n, c)

law order_trans:
  for +a1: Nat
  for +n1: Nat
  for +c1: Nat
  for +a2: Nat
  for +n2: Nat
  for +c2: Nat
  for +a3: Nat
  for +n3: Nat
  for +c3: Nat
  for x: Objective.no_worse(a1, n1, c1, a2, n2, c2)
  for y: Objective.no_worse(a2, n2, c2, a3, n3, c3)
  Objective.no_worse(a1, n1, c1, a3, n3, c3)

law order_total:
  for +a: Nat
  for +n: Nat
  for +c: Nat
  for +b: Nat
  for +m: Nat
  for +d: Nat
  Objective.no_worse(a, n, c, b, m, d) | Objective.no_worse(b, m, d, a, n, c)

# One more copy of the same print is strictly worse, whatever either costs.
law extra_copy:
  for +a: Nat
  for +n: Nat
  for c: Nat
  for d: Nat
  Objective.better(a, n, c, a, 1n+n, d)

# tests/port/PORT.md: two copies of 40 tiles beat one of 100 tiles, which
# beats two copies of 50 tiles, whatever they cost.
law two_of_40_beat_one_of_100:
  for c: Nat
  for d: Nat
  Objective.better(40n, 2n, c, 100n, 1n, d)

law one_of_100_beats_two_of_50:
  for c: Nat
  for d: Nat
  Objective.better(100n, 1n, c, 50n, 2n, d)

# One algorithm for all requests, not a certificate checker. The request r is a
# runtime input, so one compiled program serves them all; P and query are fixed
# at compile time but must handle every request. P(r, a, n, c) holds when n
# copies of a print of a tiles serve r at total cost c. The other inputs contain
# feasibility evidence only: no optimum, shortlist or search trace. A legal
# seed guarantees the search must return a deployment, and bounds it: every
# deployment no worse than the seed has at most span(area, count) tiles per
# copy and copies (Objective.bound), so caps holds an inclusive cost ceiling
# for each such cell. Withholding and returning an unproved seed are not
# alternatives to constructing it.
law generate:
  for ~R: Data
  for ~P: R -> Nat -> Nat -> Nat -> Type
  for ~query: @r:R -> @a:Nat -> @n:Nat -> @c:Nat -> G.decide(P(r, a, n, c))
  for +r: R
  for -placed: +List<U32> -> Type
  for -serves: R -> +List<U32> -> Nat -> Type
  for w: +List<U32> -> Nat
  for h: +List<U32> -> Nat
  for items: +List<U32> -> Nat
  for same: {P(r) == (a => n => c => Opt.feasible(R, r, placed, serves, w, h, items, a, n, c)) :
    Nat -> Nat -> Nat -> Type}
  for +area: Nat
  for +count: Nat
  for +cost: Nat
  for seed: P(r, area, count, cost)
  for caps: G.limits(Objective.span(area, count), Objective.span(area, count), P(r))
  exs bytes: +List<U32>
  exs copies: Nat
  Objective.is_minimal(R, r, x => Opt.legal(placed, w, h, x), serves, w, h, items, bytes, copies)
