import Base
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# The size limit for machines 2x2 with power, two items from outside.
# Written by explore/floor/recipes.py; two_table is the list for 1 to 12 machines.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def two_limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([8n, 12n, 16n, 20n, 26n, 30n, 36n], 1n, True{}, m)

def two_1() -> T.Clean(T.Job{1n, True{}, 3n, False{}}, 1n, 8n):
  {==}

def two_2() -> T.Clean(T.Job{1n, True{}, 3n, False{}}, 2n, 12n):
  {==}

def two_3() -> T.Clean(T.Job{1n, True{}, 3n, False{}}, 3n, 16n):
  {==}

def two_4() -> T.Clean(T.Job{1n, True{}, 3n, False{}}, 4n, 20n):
  {==}

def two_5() -> T.Clean(T.Job{1n, True{}, 3n, False{}}, 5n, 26n):
  {==}

def two_6() -> T.Clean(T.Job{1n, True{}, 3n, False{}}, 6n, 30n):
  {==}

def two_7_0() -> Yes(T.shut_row(36n, 0n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_1() -> Yes(T.shut_row(36n, 1n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_2() -> Yes(T.shut_row(36n, 2n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_3() -> Yes(T.shut_row(36n, 3n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_4() -> Yes(T.shut_row(36n, 4n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_5() -> Yes(T.shut_row(36n, 5n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_6() -> Yes(T.shut_row(36n, 6n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_7() -> Yes(T.shut_row(36n, 7n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_8() -> Yes(T.shut_row(36n, 8n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_9() -> Yes(T.shut_row(36n, 9n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_10() -> Yes(T.shut_row(36n, 10n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_11() -> Yes(T.shut_row(36n, 11n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_12() -> Yes(T.shut_row(36n, 12n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_13() -> Yes(T.shut_row(36n, 13n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_14() -> Yes(T.shut_row(36n, 14n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_15() -> Yes(T.shut_row(36n, 15n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_16() -> Yes(T.shut_row(36n, 16n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_17() -> Yes(T.shut_row(36n, 17n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_18() -> Yes(T.shut_row(36n, 18n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_19() -> Yes(T.shut_row(36n, 19n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_20() -> Yes(T.shut_row(36n, 20n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_21() -> Yes(T.shut_row(36n, 21n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_22() -> Yes(T.shut_row(36n, 22n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_23() -> Yes(T.shut_row(36n, 23n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_24() -> Yes(T.shut_row(36n, 24n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_25() -> Yes(T.shut_row(36n, 25n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_26() -> Yes(T.shut_row(36n, 26n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_27() -> Yes(T.shut_row(36n, 27n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_28() -> Yes(T.shut_row(36n, 28n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_29() -> Yes(T.shut_row(36n, 29n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_30() -> Yes(T.shut_row(36n, 30n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_31() -> Yes(T.shut_row(36n, 31n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_32() -> Yes(T.shut_row(36n, 32n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_33() -> Yes(T.shut_row(36n, 33n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_34() -> Yes(T.shut_row(36n, 34n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_35() -> Yes(T.shut_row(36n, 35n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7_36() -> Yes(T.shut_row(36n, 36n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n)):
  {==}

def two_7() -> T.Clean(T.Job{1n, True{}, 3n, False{}}, 7n, 36n):
  Rows.width_add(35n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_36(), Rows.width_add(34n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_35(), Rows.width_add(33n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_34(), Rows.width_add(32n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_33(), Rows.width_add(31n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_32(), Rows.width_add(30n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_31(), Rows.width_add(29n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_30(), Rows.width_add(28n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_29(), Rows.width_add(27n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_28(), Rows.width_add(26n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_27(), Rows.width_add(25n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_26(), Rows.width_add(24n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_25(), Rows.width_add(23n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_24(), Rows.width_add(22n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_23(), Rows.width_add(21n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_22(), Rows.width_add(20n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_21(), Rows.width_add(19n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_20(), Rows.width_add(18n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_19(), Rows.width_add(17n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_18(), Rows.width_add(16n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_17(), Rows.width_add(15n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_16(), Rows.width_add(14n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_15(), Rows.width_add(13n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_14(), Rows.width_add(12n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_13(), Rows.width_add(11n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_12(), Rows.width_add(10n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_11(), Rows.width_add(9n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_10(), Rows.width_add(8n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_9(), Rows.width_add(7n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_8(), Rows.width_add(6n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_7(), Rows.width_add(5n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_6(), Rows.width_add(4n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_5(), Rows.width_add(3n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_4(), Rows.width_add(2n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_3(), Rows.width_add(1n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_2(), Rows.width_add(0n, T.Job{1n, True{}, 3n, False{}}, 7n, 36n, two_7_1(), two_7_0()))))))))))))))))))))))))))))))))))))

def two_from_7() -> Yes(Ta.scanned([36n], T.Job{1n, True{}, 3n, False{}}, 7n)):
  Rows.row_add(36n, [], T.Job{1n, True{}, 3n, False{}}, 7n, two_7(), Rows.no_row(T.Job{1n, True{}, 3n, False{}}, 8n))

def two_from_6() -> Yes(Ta.scanned([30n, 36n], T.Job{1n, True{}, 3n, False{}}, 6n)):
  Rows.row_add(30n, [36n], T.Job{1n, True{}, 3n, False{}}, 6n, two_6(), two_from_7())

def two_from_5() -> Yes(Ta.scanned([26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 5n)):
  Rows.row_add(26n, [30n, 36n], T.Job{1n, True{}, 3n, False{}}, 5n, two_5(), two_from_6())

def two_from_4() -> Yes(Ta.scanned([20n, 26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 4n)):
  Rows.row_add(20n, [26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 4n, two_4(), two_from_5())

def two_from_3() -> Yes(Ta.scanned([16n, 20n, 26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 3n)):
  Rows.row_add(16n, [20n, 26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 3n, two_3(), two_from_4())

def two_from_2() -> Yes(Ta.scanned([12n, 16n, 20n, 26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 2n)):
  Rows.row_add(12n, [16n, 20n, 26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 2n, two_2(), two_from_3())

def two_from_1() -> Yes(Ta.scanned([8n, 12n, 16n, 20n, 26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 1n)):
  Rows.row_add(8n, [12n, 16n, 20n, 26n, 30n, 36n], T.Job{1n, True{}, 3n, False{}}, 1n, two_1(), two_from_2())

def two_table() -> {[two_limit(1n), two_limit(2n), two_limit(3n), two_limit(4n), two_limit(5n), two_limit(6n), two_limit(7n), two_limit(8n), two_limit(9n), two_limit(10n), two_limit(11n), two_limit(12n)] == [8n, 12n, 16n, 20n, 26n, 30n, 36n, 36n, 40n, 44n, 48n, 52n] : +List<Nat>}:
  {==}

def two_least(m: Nat) -> Le(two_limit(1n), two_limit(1n+m)):
  Rows.rises(m, [8n, 12n, 16n, 20n, 26n, 30n, 36n], 1n, True{}, {==})
