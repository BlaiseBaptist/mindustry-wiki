import Base
import ../../model/AnyRuns.bend as Runs
import ../../model/Final.bend as F
import ../../model/Machine.bend as M
import ../../model/OneAny.bend as One
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as Tb
import ../../model/Yield.bend as Y

# From the claim about a print to the official law. The requests stay variables,
# so that the kernel need not unfold a whole print.

# The 4x2, with its claim proved: every request that fits, in the table's number of copies.
def four(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q)) -> Rule.works(q, Tb.design(1n, q, Tb.copies(1n, q)), Tb.copies(1n, q)):
  Runs.row_any(1n, One.one_any(), q, {==}, want, fit)

# In any number of copies that makes enough.
def more(+q: R.Request, +n: Nat, +want: Y.Wants(q), fit: Supply.Fits(q), +enough: Tb.Covers(q, Nat.mul(n, Tb.units_at(1n)))) ->
    Rule.works(q, Tb.design(1n, q, n), n):
  Runs.row_many(1n, One.one_any(), q, n, {==}, want, fit, enough)

# 1.5 silicon a second is one copy of it, 3 a second are two; three are enough as well, one is not.
def one_copy() -> {Tb.copies(1n, F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n})) == 1n : Nat}:
  {==}

def two_copies() -> {Tb.copies(1n, F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n})) == 2n : Nat}:
  {==}

def three_do() -> Tb.Covers(F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), Nat.mul(3n, Tb.units_at(1n))):
  {==}

def one_short(h: Tb.Covers(F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), Nat.mul(1n, Tb.units_at(1n)))) -> Empty:
  M.clash(h)
