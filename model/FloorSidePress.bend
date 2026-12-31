import Base
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# The size limit for machines 2x2 without power, one item from outside.
# Written by explore/floor/recipes.py; press_table is the list for 1 to 12 machines.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def press_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([6n, 10n, 16n, 20n, 24n, 30n, 36n], 1n, False{}, m)

def press_1() -> T.Clean(T.Job{1n, False{}, 2n, False{}}, 1n, 6n):
  {==}

def press_2() -> T.Clean(T.Job{1n, False{}, 2n, False{}}, 2n, 10n):
  {==}

def press_3() -> T.Clean(T.Job{1n, False{}, 2n, False{}}, 3n, 16n):
  {==}

def press_4() -> T.Clean(T.Job{1n, False{}, 2n, False{}}, 4n, 20n):
  {==}

def press_5() -> T.Clean(T.Job{1n, False{}, 2n, False{}}, 5n, 24n):
  {==}

def press_6() -> T.Clean(T.Job{1n, False{}, 2n, False{}}, 6n, 30n):
  {==}

def press_7() -> T.Clean(T.Job{1n, False{}, 2n, False{}}, 7n, 36n):
  {==}

def press_from_7() -> Yes(Ta.scanned([36n], T.Job{1n, False{}, 2n, False{}}, 7n)):
  Rows.row_add(36n, [], T.Job{1n, False{}, 2n, False{}}, 7n, press_7(), Rows.no_row(T.Job{1n, False{}, 2n, False{}}, 8n))

def press_from_6() -> Yes(Ta.scanned([30n, 36n], T.Job{1n, False{}, 2n, False{}}, 6n)):
  Rows.row_add(30n, [36n], T.Job{1n, False{}, 2n, False{}}, 6n, press_6(), press_from_7())

def press_from_5() -> Yes(Ta.scanned([24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 5n)):
  Rows.row_add(24n, [30n, 36n], T.Job{1n, False{}, 2n, False{}}, 5n, press_5(), press_from_6())

def press_from_4() -> Yes(Ta.scanned([20n, 24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 4n)):
  Rows.row_add(20n, [24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 4n, press_4(), press_from_5())

def press_from_3() -> Yes(Ta.scanned([16n, 20n, 24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 3n)):
  Rows.row_add(16n, [20n, 24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 3n, press_3(), press_from_4())

def press_from_2() -> Yes(Ta.scanned([10n, 16n, 20n, 24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 2n)):
  Rows.row_add(10n, [16n, 20n, 24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 2n, press_2(), press_from_3())

def press_from_1() -> Yes(Ta.scanned([6n, 10n, 16n, 20n, 24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 1n)):
  Rows.row_add(6n, [10n, 16n, 20n, 24n, 30n, 36n], T.Job{1n, False{}, 2n, False{}}, 1n, press_1(), press_from_2())

def press_table() -> {[press_limit(1n), press_limit(2n), press_limit(3n), press_limit(4n), press_limit(5n), press_limit(6n), press_limit(7n), press_limit(8n), press_limit(9n), press_limit(10n), press_limit(11n), press_limit(12n)] == [6n, 10n, 16n, 20n, 24n, 30n, 36n, 36n, 39n, 43n, 47n, 51n] : +List<Nat>}:
  {==}

def press_least(m: Nat) -> Le(press_limit(1n), press_limit(1n+m)):
  Rows.rises(m, [6n, 10n, 16n, 20n, 24n, 30n, 36n], 1n, False{}, {==})
