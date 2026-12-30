import Base
import ../../model/AnyRuns.bend as Runs
import ../../model/AnyUp.bend as Up
import ../../model/Final.bend as F
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/Table.bend as Tb

# From the claim about the 4x2 to the official law, at the ends of its range.

# 1.5 silicon a second with exactly the coal and sand it uses: one copy.
def full(h: Up.AnyUp(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)))) ->
    Rule.works(F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n}), Tb.design(1n, F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n}), 1n), 1n):
  Runs.row_any(1n, h, F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n}), {==}, {==}, ({==}, {==}))

# 3 a second needs two copies, and three are as good for the law.
def two(h: Up.AnyUp(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)))) ->
    Rule.works(F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), Tb.design(1n, F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), 2n), 2n):
  Runs.row_any(1n, h, F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), {==}, {==}, ({==}, {==}))

def three(h: Up.AnyUp(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)))) ->
    Rule.works(F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), Tb.design(1n, F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), 3n), 3n):
  Runs.row_many(1n, h, F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}), 3n, {==}, {==}, ({==}, {==}), {==})
