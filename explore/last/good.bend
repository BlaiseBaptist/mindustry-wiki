import Base
import ../../model/Last.bend as Last
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Table.bend as Table

# The prints of the table with 4 and 5 smelters at 6 and 7.5 silicon a second: 0 means the test lets them through.
def main() -> +List<Nat>:
  [M.ones(Last.refuted(Table.design(4n, R.Request{R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}}, 1n))), M.ones(Last.refuted(Table.design(5n, R.Request{R.Rate{15n, 1n}, R.Rate{15n, 1n}, R.Rate{15n, 0n}}, 1n)))]
