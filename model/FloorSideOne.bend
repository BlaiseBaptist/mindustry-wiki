import Base
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# The size limit for machines 1x1 with power, one item from outside.
# Written by explore/floor/recipes.py; one_table is the list for 1 to 12 machines.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def one_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([3n, 4n, 6n, 7n, 8n, 10n, 12n], 0n, True{}, m)

def one_1() -> T.Clean(T.Job{0n, True{}, 2n, False{}}, 1n, 3n):
  {==}

def one_2() -> T.Clean(T.Job{0n, True{}, 2n, False{}}, 2n, 4n):
  {==}

def one_3() -> T.Clean(T.Job{0n, True{}, 2n, False{}}, 3n, 6n):
  {==}

def one_4() -> T.Clean(T.Job{0n, True{}, 2n, False{}}, 4n, 7n):
  {==}

def one_5() -> T.Clean(T.Job{0n, True{}, 2n, False{}}, 5n, 8n):
  {==}

def one_6() -> T.Clean(T.Job{0n, True{}, 2n, False{}}, 6n, 10n):
  {==}

def one_7_0() -> Yes(T.shut_row(12n, 0n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_1() -> Yes(T.shut_row(12n, 1n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_2() -> Yes(T.shut_row(12n, 2n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_3() -> Yes(T.shut_row(12n, 3n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_4() -> Yes(T.shut_row(12n, 4n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_5() -> Yes(T.shut_row(12n, 5n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_6() -> Yes(T.shut_row(12n, 6n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_7() -> Yes(T.shut_row(12n, 7n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_8() -> Yes(T.shut_row(12n, 8n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_9() -> Yes(T.shut_row(12n, 9n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_10() -> Yes(T.shut_row(12n, 10n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_11() -> Yes(T.shut_row(12n, 11n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7_12() -> Yes(T.shut_row(12n, 12n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n)):
  {==}

def one_7() -> T.Clean(T.Job{0n, True{}, 2n, False{}}, 7n, 12n):
  Rows.width_add(11n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_12(), Rows.width_add(10n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_11(), Rows.width_add(9n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_10(), Rows.width_add(8n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_9(), Rows.width_add(7n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_8(), Rows.width_add(6n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_7(), Rows.width_add(5n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_6(), Rows.width_add(4n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_5(), Rows.width_add(3n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_4(), Rows.width_add(2n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_3(), Rows.width_add(1n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_2(), Rows.width_add(0n, T.Job{0n, True{}, 2n, False{}}, 7n, 12n, one_7_1(), one_7_0()))))))))))))

def one_from_7() -> Yes(Ta.scanned([12n], T.Job{0n, True{}, 2n, False{}}, 7n)):
  Rows.row_add(12n, [], T.Job{0n, True{}, 2n, False{}}, 7n, one_7(), Rows.no_row(T.Job{0n, True{}, 2n, False{}}, 8n))

def one_from_6() -> Yes(Ta.scanned([10n, 12n], T.Job{0n, True{}, 2n, False{}}, 6n)):
  Rows.row_add(10n, [12n], T.Job{0n, True{}, 2n, False{}}, 6n, one_6(), one_from_7())

def one_from_5() -> Yes(Ta.scanned([8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 5n)):
  Rows.row_add(8n, [10n, 12n], T.Job{0n, True{}, 2n, False{}}, 5n, one_5(), one_from_6())

def one_from_4() -> Yes(Ta.scanned([7n, 8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 4n)):
  Rows.row_add(7n, [8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 4n, one_4(), one_from_5())

def one_from_3() -> Yes(Ta.scanned([6n, 7n, 8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 3n)):
  Rows.row_add(6n, [7n, 8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 3n, one_3(), one_from_4())

def one_from_2() -> Yes(Ta.scanned([4n, 6n, 7n, 8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 2n)):
  Rows.row_add(4n, [6n, 7n, 8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 2n, one_2(), one_from_3())

def one_from_1() -> Yes(Ta.scanned([3n, 4n, 6n, 7n, 8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 1n)):
  Rows.row_add(3n, [4n, 6n, 7n, 8n, 10n, 12n], T.Job{0n, True{}, 2n, False{}}, 1n, one_1(), one_from_2())

def one_table() -> {[one_limit(1n), one_limit(2n), one_limit(3n), one_limit(4n), one_limit(5n), one_limit(6n), one_limit(7n), one_limit(8n), one_limit(9n), one_limit(10n), one_limit(11n), one_limit(12n)] == [3n, 4n, 6n, 7n, 8n, 10n, 12n, 11n, 13n, 14n, 15n, 16n] : +List<Nat>}:
  {==}

def one_least(m: Nat) -> Le(one_limit(1n), one_limit(1n+m)):
  Rows.rises(m, [3n, 4n, 6n, 7n, 8n, 10n, 12n], 0n, True{}, {==})
