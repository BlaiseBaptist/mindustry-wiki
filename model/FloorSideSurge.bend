import Base
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# The size limit for machines 3x3 with power, four items from outside.
# Written by explore/floor/recipes.py; surge_table is the list for 1 to 12 machines.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def surge_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([15n, 24n, 33n, 42n, 54n], 2n, True{}, m)

def surge_1() -> T.Clean(T.Job{2n, True{}, 5n, False{}}, 1n, 15n):
  {==}

def surge_2() -> T.Clean(T.Job{2n, True{}, 5n, False{}}, 2n, 24n):
  {==}

def surge_3() -> T.Clean(T.Job{2n, True{}, 5n, False{}}, 3n, 33n):
  {==}

def surge_4() -> T.Clean(T.Job{2n, True{}, 5n, False{}}, 4n, 42n):
  {==}

def surge_5() -> T.Clean(T.Job{2n, True{}, 5n, False{}}, 5n, 54n):
  {==}

def surge_from_5() -> Yes(Ta.scanned([54n], T.Job{2n, True{}, 5n, False{}}, 5n)):
  Rows.row_add(54n, [], T.Job{2n, True{}, 5n, False{}}, 5n, surge_5(), Rows.no_row(T.Job{2n, True{}, 5n, False{}}, 6n))

def surge_from_4() -> Yes(Ta.scanned([42n, 54n], T.Job{2n, True{}, 5n, False{}}, 4n)):
  Rows.row_add(42n, [54n], T.Job{2n, True{}, 5n, False{}}, 4n, surge_4(), surge_from_5())

def surge_from_3() -> Yes(Ta.scanned([33n, 42n, 54n], T.Job{2n, True{}, 5n, False{}}, 3n)):
  Rows.row_add(33n, [42n, 54n], T.Job{2n, True{}, 5n, False{}}, 3n, surge_3(), surge_from_4())

def surge_from_2() -> Yes(Ta.scanned([24n, 33n, 42n, 54n], T.Job{2n, True{}, 5n, False{}}, 2n)):
  Rows.row_add(24n, [33n, 42n, 54n], T.Job{2n, True{}, 5n, False{}}, 2n, surge_2(), surge_from_3())

def surge_from_1() -> Yes(Ta.scanned([15n, 24n, 33n, 42n, 54n], T.Job{2n, True{}, 5n, False{}}, 1n)):
  Rows.row_add(15n, [24n, 33n, 42n, 54n], T.Job{2n, True{}, 5n, False{}}, 1n, surge_1(), surge_from_2())

def surge_table() -> {[surge_limit(1n), surge_limit(2n), surge_limit(3n), surge_limit(4n), surge_limit(5n), surge_limit(6n), surge_limit(7n), surge_limit(8n), surge_limit(9n), surge_limit(10n), surge_limit(11n), surge_limit(12n)] == [15n, 24n, 33n, 42n, 54n, 57n, 66n, 75n, 85n, 94n, 103n, 112n] : +List<Nat>}:
  {==}

def surge_least(m: Nat) -> Le(surge_limit(1n), surge_limit(1n+m)):
  Rows.rises(m, [15n, 24n, 33n, 42n, 54n], 2n, True{}, {==})
