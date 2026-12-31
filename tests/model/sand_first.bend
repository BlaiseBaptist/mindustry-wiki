import Base
import ../../model/Auto.bend as Au
import ../../model/SandPrints.bend as Sp
import ../../model/SandRule.bend as Sr
import ../../model/SandSure.bend as Ss

# The certificate check with the sand inlet listed first: what it takes and what it refuses.

# The 2x6: its outside belts get each other's numbers, 7 for coal and 6 for sand.
def takes() -> {Ss.ok(Sr.back(Sp.two()), Sp.back_two(), [3n], 7n, True{}, 6n, True{}, 2n, 7n) == True{} : Bool}:
  {==}

# Not with the numbers of the file's order.
def old_numbers() -> {Ss.ok(Sr.back(Sp.two()), Sp.ks_two(), [3n], 6n, True{}, 7n, True{}, 2n, 7n) == False{} : Bool}:
  {==}

# Not the print with its coal inlet first.
def wrong_print() -> {Ss.ok(Sr.print(Sp.two()), Sp.ks_two(), [3n], 6n, True{}, 7n, True{}, 2n, 7n) == False{} : Bool}:
  {==}

# Auto's own check wants coal first: it refuses the turned print, whichever numbers it is given.
def auto_refuses() -> {Au.ok(Sr.back(Sp.two()), Sp.back_two(), [3n], 7n, True{}, 6n, True{}, 2n, 7n) == False{} : Bool}:
  {==}

# Three smelters are too many for the certificate of two.
def too_many() -> {Ss.ok(Sr.back(Sp.two()), Sp.back_two(), [3n], 7n, True{}, 6n, True{}, 3n, 7n) == False{} : Bool}:
  {==}
