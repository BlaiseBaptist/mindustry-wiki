import Base
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# The size limit for machines 3x3 with power, three items from outside.
# Written by explore/floor/recipes.py; crucible_table is the list for 1 to 12 machines.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def crucible_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([12n, 24n, 33n, 42n, 54n], 2n, True{}, m)

def crucible_1() -> T.Clean(T.Job{2n, True{}, 4n, False{}}, 1n, 12n):
  {==}

def crucible_2() -> T.Clean(T.Job{2n, True{}, 4n, False{}}, 2n, 24n):
  {==}

def crucible_3() -> T.Clean(T.Job{2n, True{}, 4n, False{}}, 3n, 33n):
  {==}

def crucible_4() -> T.Clean(T.Job{2n, True{}, 4n, False{}}, 4n, 42n):
  {==}

def crucible_5() -> T.Clean(T.Job{2n, True{}, 4n, False{}}, 5n, 54n):
  {==}

def crucible_from_5() -> Yes(Ta.scanned([54n], T.Job{2n, True{}, 4n, False{}}, 5n)):
  Rows.row_add(54n, [], T.Job{2n, True{}, 4n, False{}}, 5n, crucible_5(), Rows.no_row(T.Job{2n, True{}, 4n, False{}}, 6n))

def crucible_from_4() -> Yes(Ta.scanned([42n, 54n], T.Job{2n, True{}, 4n, False{}}, 4n)):
  Rows.row_add(42n, [54n], T.Job{2n, True{}, 4n, False{}}, 4n, crucible_4(), crucible_from_5())

def crucible_from_3() -> Yes(Ta.scanned([33n, 42n, 54n], T.Job{2n, True{}, 4n, False{}}, 3n)):
  Rows.row_add(33n, [42n, 54n], T.Job{2n, True{}, 4n, False{}}, 3n, crucible_3(), crucible_from_4())

def crucible_from_2() -> Yes(Ta.scanned([24n, 33n, 42n, 54n], T.Job{2n, True{}, 4n, False{}}, 2n)):
  Rows.row_add(24n, [33n, 42n, 54n], T.Job{2n, True{}, 4n, False{}}, 2n, crucible_2(), crucible_from_3())

def crucible_from_1() -> Yes(Ta.scanned([12n, 24n, 33n, 42n, 54n], T.Job{2n, True{}, 4n, False{}}, 1n)):
  Rows.row_add(12n, [24n, 33n, 42n, 54n], T.Job{2n, True{}, 4n, False{}}, 1n, crucible_1(), crucible_from_2())

def crucible_table() -> {[crucible_limit(1n), crucible_limit(2n), crucible_limit(3n), crucible_limit(4n), crucible_limit(5n), crucible_limit(6n), crucible_limit(7n), crucible_limit(8n), crucible_limit(9n), crucible_limit(10n), crucible_limit(11n), crucible_limit(12n)] == [12n, 24n, 33n, 42n, 54n, 57n, 66n, 75n, 85n, 94n, 103n, 112n] : +List<Nat>}:
  {==}

def crucible_least(m: Nat) -> Le(crucible_limit(1n), crucible_limit(1n+m)):
  Rows.rises(m, [12n, 24n, 33n, 42n, 54n], 2n, True{}, {==})
