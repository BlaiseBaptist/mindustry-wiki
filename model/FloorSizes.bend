import Base
import ./Arith.bend as A
import ./FloorRoom.bend as R

# The least boxes for 1 to 5 machines by room alone: machines of side s, and
# e tiles for the ports and the power node beside them. For each recipe e has to
# come from its own rules: two tiles hold up to four ports in a corner each, a
# graphite press needs no node. FloorRoom.least turns a line of these tables into
# a law about every print.

# Side 1 (pulverizer), side 2 (press, kiln, mixers, weaver, compressor), side 3.
def one(+n: Nat, +e: Nat, +a: Nat) -> Data:
  R.None_below(a, 0n, n, e)

def two(+n: Nat, +e: Nat, +a: Nat) -> Data:
  R.None_below(a, 1n, n, e)

def three(+n: Nat, +e: Nat, +a: Nat) -> Data:
  R.None_below(a, 2n, n, e)

def one_1() -> two(1n, 1n, 6n):
  {==}

def one_3() -> two(1n, 3n, 8n):
  {==}

def two_1() -> two(2n, 1n, 10n):
  {==}

def two_3() -> two(2n, 3n, 12n):
  {==}

def three_2() -> two(3n, 2n, 14n):
  {==}

def three_3() -> two(3n, 3n, 16n):
  {==}

def four_2() -> two(4n, 2n, 18n):
  {==}

def four_3() -> two(4n, 3n, 20n):
  {==}

def five_2() -> two(5n, 2n, 22n):
  {==}

def five_3() -> two(5n, 3n, 24n):
  {==}

def big_1() -> three(1n, 3n, 12n):
  {==}

def big_2() -> three(2n, 3n, 21n):
  {==}

def small_1() -> one(1n, 3n, 4n):
  {==}

def small_2() -> one(2n, 3n, 5n):
  {==}
