import Base
import ../../model/Arith.bend as A
import ../../model/Law.bend as L
import ../../model/Rate.bend as R
import ../../model/RowRuns.bend as Rows
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as Tb
import ../../model/Yield.bend as Y

# At the row's full rate, and at one that needs more copies.
def full() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def full_runs() -> Tb.Runs(2n, full()):
  Rows.runs_two(full(), {==}, ({==}, {==}))

def full_copies() -> {Tb.copies(2n, full()) == 1n : Nat}:
  {==}

def ten() -> R.Request:
  R.Request{R.Rate{10n, 0n}, R.Rate{11n, 0n}, R.Rate{25n, 0n}}

def ten_runs() -> Tb.Runs(2n, ten()):
  Rows.runs_two(ten(), {==}, ({==}, {==}))

def ten_copies() -> {Tb.copies(2n, ten()) == 4n : Nat}:
  {==}

# Runs is Law's runs and keeps of the table's design, for every request.
def said_in_full(+q: R.Request, h: Tb.Runs(2n, q)) ->
    L.runs(L.Filed{}, q, Tb.design(2n, q, Tb.copies(2n, q)), Tb.copies(2n, q)) &
      L.keeps(L.Filed{}, q, Tb.design(2n, q, Tb.copies(2n, q)), Tb.copies(2n, q)):
  h

# Nothing is said of a request without the sand it needs, or for nothing.
def short() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{5n, 0n}}

def short_no_fit(h: Supply.Fits(short())) -> Empty:
  (a, b) = h
  A.false_true(b)

def nothing_not_wanted(h: Y.Wants(R.Request{R.Rate{0n, 0n}, R.Rate{3n, 0n}, R.Rate{5n, 0n}})) -> Empty:
  A.false_true(h)

def main() -> Unit:
  Unit{}
