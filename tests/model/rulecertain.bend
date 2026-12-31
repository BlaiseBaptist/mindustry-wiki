import Base
import ../../model/Files.bend as W
import ../../model/Final.bend as F
import ../../model/Rate.bend as R
import ../../model/RuleCertain.bend as C
import ../../model/RuleTop.bend as Top

# The laws for the official rule at the ends of their ranges.

# 1.5 silicon a second, with exactly the coal and sand it uses: one smelter.
def one_full() -> F.Certain(Top.official, F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n})):
  C.certain_one(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n}, ({==}, {==}), {==})

# A tenth of a silicon a second.
def one_least() -> F.Certain(Top.official, F.ask(0n, 9n, R.Rate{11n, 0n}, R.Rate{30n, 0n})):
  C.certain_one(0n, 9n, R.Rate{11n, 0n}, R.Rate{30n, 0n}, ({==}, {==}), {==})

# 1.6 and 3 silicon a second: two smelters.
def two_least() -> F.Certain(Top.official, F.ask(7n, 4n, R.Rate{11n, 0n}, R.Rate{30n, 0n})):
  C.certain_two(7n, 4n, R.Rate{11n, 0n}, R.Rate{30n, 0n}, ({==}, {==}), {==})

def two_full() -> F.Certain(Top.official, F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n})):
  C.certain_two(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}, ({==}, {==}), {==})

# The same answer as a file.
def file_full(+m: W.Measure) -> W.Certain(m, Top.official, F.ask(2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n})):
  C.files_two(m, 2n, 0n, R.Rate{3n, 0n}, R.Rate{6n, 0n}, ({==}, {==}), {==})
