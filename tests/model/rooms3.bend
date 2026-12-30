import Base
import ../../model/Final.bend as F
import ../../model/Rate.bend as R
import ../../model/Rooms3.bend as R3
import ../../model/Top.bend as Top

# The Rooms of model/Rooms3.bend, out of any proof of the size limits.
def three(big: Top.From(61n, 18n)) -> Top.Rooms(F.ask(8n, 1n, R.Rate{9n, 1n}, R.Rate{9n, 0n})):
  R3.three_from(big, 8n, 1n, R.Rate{9n, 1n}, R.Rate{9n, 0n}, {==})

def four(big: Top.From(91n, 24n)) -> Top.Rooms(F.ask(5n, 0n, R.Rate{6n, 0n}, R.Rate{12n, 0n})):
  R3.four_from(big, 5n, 0n, R.Rate{6n, 0n}, R.Rate{12n, 0n}, {==})

def five(big: Top.From(121n, 28n)) -> Top.Rooms(F.ask(14n, 1n, R.Rate{15n, 1n}, R.Rate{15n, 0n})):
  R3.five_from(big, 14n, 1n, R.Rate{15n, 1n}, R.Rate{15n, 0n}, {==})

def main() -> Unit:
  Unit{}
