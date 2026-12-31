import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./FloorDoors.bend as Dr
import ./FloorLimit.bend as Li
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./Rate.bend as Rate

# How many tiles a print needs that makes graphite in multi-presses: an instance
# of FloorTable.size (session bend2-floor) for a 3x3 machine with power and one
# item from outside. Pipes only make the box larger (GenWet.dry_area).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What one makes: item 0, two at a time, every 30 ticks.
def kind() -> FF.Orb:
  FF.Orb{0n, 2n, 30n, 536870912}

# 12, 21, 33, 42, 54 and 63 tiles for one to six presses, then 9.25 a press.
def limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([12n, 21n, 33n, 42n, 54n, 63n], 2n, True{}, m)

def scan_1() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 1n, 12n):
  {==}

def scan_2() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 2n, 21n):
  {==}

def scan_3() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 3n, 33n):
  {==}

def scan_4() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 4n, 42n):
  {==}

# Width by width: too much for the kernel in one piece.
def scan_5_0() -> Yes(T.shut_row(54n, 0n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_1() -> Yes(T.shut_row(54n, 1n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_2() -> Yes(T.shut_row(54n, 2n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_3() -> Yes(T.shut_row(54n, 3n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_4() -> Yes(T.shut_row(54n, 4n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_5() -> Yes(T.shut_row(54n, 5n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_6() -> Yes(T.shut_row(54n, 6n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_7() -> Yes(T.shut_row(54n, 7n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_8() -> Yes(T.shut_row(54n, 8n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_9() -> Yes(T.shut_row(54n, 9n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_10() -> Yes(T.shut_row(54n, 10n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_11() -> Yes(T.shut_row(54n, 11n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_12() -> Yes(T.shut_row(54n, 12n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_13() -> Yes(T.shut_row(54n, 13n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_14() -> Yes(T.shut_row(54n, 14n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_15() -> Yes(T.shut_row(54n, 15n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_16() -> Yes(T.shut_row(54n, 16n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_17() -> Yes(T.shut_row(54n, 17n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_18() -> Yes(T.shut_row(54n, 18n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_19() -> Yes(T.shut_row(54n, 19n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_20() -> Yes(T.shut_row(54n, 20n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_21() -> Yes(T.shut_row(54n, 21n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_22() -> Yes(T.shut_row(54n, 22n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_23() -> Yes(T.shut_row(54n, 23n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_24() -> Yes(T.shut_row(54n, 24n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_25() -> Yes(T.shut_row(54n, 25n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_26() -> Yes(T.shut_row(54n, 26n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_27() -> Yes(T.shut_row(54n, 27n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_28() -> Yes(T.shut_row(54n, 28n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_29() -> Yes(T.shut_row(54n, 29n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_30() -> Yes(T.shut_row(54n, 30n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_31() -> Yes(T.shut_row(54n, 31n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_32() -> Yes(T.shut_row(54n, 32n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_33() -> Yes(T.shut_row(54n, 33n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_34() -> Yes(T.shut_row(54n, 34n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_35() -> Yes(T.shut_row(54n, 35n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_36() -> Yes(T.shut_row(54n, 36n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_37() -> Yes(T.shut_row(54n, 37n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_38() -> Yes(T.shut_row(54n, 38n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_39() -> Yes(T.shut_row(54n, 39n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_40() -> Yes(T.shut_row(54n, 40n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_41() -> Yes(T.shut_row(54n, 41n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_42() -> Yes(T.shut_row(54n, 42n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_43() -> Yes(T.shut_row(54n, 43n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_44() -> Yes(T.shut_row(54n, 44n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_45() -> Yes(T.shut_row(54n, 45n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_46() -> Yes(T.shut_row(54n, 46n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_47() -> Yes(T.shut_row(54n, 47n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_48() -> Yes(T.shut_row(54n, 48n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_49() -> Yes(T.shut_row(54n, 49n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_50() -> Yes(T.shut_row(54n, 50n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_51() -> Yes(T.shut_row(54n, 51n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_52() -> Yes(T.shut_row(54n, 52n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_53() -> Yes(T.shut_row(54n, 53n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def scan_5_54() -> Yes(T.shut_row(54n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  {==}

def upto_5_0() -> Yes(T.shut_all(0n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  scan_5_0()

def upto_5_1() -> Yes(T.shut_all(1n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(0n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_1(), upto_5_0())

def upto_5_2() -> Yes(T.shut_all(2n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(1n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_2(), upto_5_1())

def upto_5_3() -> Yes(T.shut_all(3n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(2n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_3(), upto_5_2())

def upto_5_4() -> Yes(T.shut_all(4n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(3n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_4(), upto_5_3())

def upto_5_5() -> Yes(T.shut_all(5n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(4n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_5(), upto_5_4())

def upto_5_6() -> Yes(T.shut_all(6n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(5n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_6(), upto_5_5())

def upto_5_7() -> Yes(T.shut_all(7n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(6n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_7(), upto_5_6())

def upto_5_8() -> Yes(T.shut_all(8n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(7n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_8(), upto_5_7())

def upto_5_9() -> Yes(T.shut_all(9n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(8n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_9(), upto_5_8())

def upto_5_10() -> Yes(T.shut_all(10n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(9n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_10(), upto_5_9())

def upto_5_11() -> Yes(T.shut_all(11n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(10n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_11(), upto_5_10())

def upto_5_12() -> Yes(T.shut_all(12n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(11n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_12(), upto_5_11())

def upto_5_13() -> Yes(T.shut_all(13n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(12n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_13(), upto_5_12())

def upto_5_14() -> Yes(T.shut_all(14n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(13n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_14(), upto_5_13())

def upto_5_15() -> Yes(T.shut_all(15n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(14n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_15(), upto_5_14())

def upto_5_16() -> Yes(T.shut_all(16n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(15n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_16(), upto_5_15())

def upto_5_17() -> Yes(T.shut_all(17n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(16n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_17(), upto_5_16())

def upto_5_18() -> Yes(T.shut_all(18n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(17n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_18(), upto_5_17())

def upto_5_19() -> Yes(T.shut_all(19n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(18n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_19(), upto_5_18())

def upto_5_20() -> Yes(T.shut_all(20n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(19n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_20(), upto_5_19())

def upto_5_21() -> Yes(T.shut_all(21n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(20n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_21(), upto_5_20())

def upto_5_22() -> Yes(T.shut_all(22n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(21n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_22(), upto_5_21())

def upto_5_23() -> Yes(T.shut_all(23n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(22n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_23(), upto_5_22())

def upto_5_24() -> Yes(T.shut_all(24n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(23n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_24(), upto_5_23())

def upto_5_25() -> Yes(T.shut_all(25n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(24n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_25(), upto_5_24())

def upto_5_26() -> Yes(T.shut_all(26n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(25n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_26(), upto_5_25())

def upto_5_27() -> Yes(T.shut_all(27n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(26n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_27(), upto_5_26())

def upto_5_28() -> Yes(T.shut_all(28n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(27n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_28(), upto_5_27())

def upto_5_29() -> Yes(T.shut_all(29n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(28n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_29(), upto_5_28())

def upto_5_30() -> Yes(T.shut_all(30n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(29n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_30(), upto_5_29())

def upto_5_31() -> Yes(T.shut_all(31n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(30n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_31(), upto_5_30())

def upto_5_32() -> Yes(T.shut_all(32n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(31n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_32(), upto_5_31())

def upto_5_33() -> Yes(T.shut_all(33n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(32n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_33(), upto_5_32())

def upto_5_34() -> Yes(T.shut_all(34n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(33n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_34(), upto_5_33())

def upto_5_35() -> Yes(T.shut_all(35n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(34n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_35(), upto_5_34())

def upto_5_36() -> Yes(T.shut_all(36n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(35n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_36(), upto_5_35())

def upto_5_37() -> Yes(T.shut_all(37n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(36n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_37(), upto_5_36())

def upto_5_38() -> Yes(T.shut_all(38n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(37n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_38(), upto_5_37())

def upto_5_39() -> Yes(T.shut_all(39n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(38n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_39(), upto_5_38())

def upto_5_40() -> Yes(T.shut_all(40n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(39n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_40(), upto_5_39())

def upto_5_41() -> Yes(T.shut_all(41n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(40n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_41(), upto_5_40())

def upto_5_42() -> Yes(T.shut_all(42n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(41n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_42(), upto_5_41())

def upto_5_43() -> Yes(T.shut_all(43n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(42n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_43(), upto_5_42())

def upto_5_44() -> Yes(T.shut_all(44n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(43n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_44(), upto_5_43())

def upto_5_45() -> Yes(T.shut_all(45n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(44n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_45(), upto_5_44())

def upto_5_46() -> Yes(T.shut_all(46n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(45n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_46(), upto_5_45())

def upto_5_47() -> Yes(T.shut_all(47n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(46n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_47(), upto_5_46())

def upto_5_48() -> Yes(T.shut_all(48n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(47n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_48(), upto_5_47())

def upto_5_49() -> Yes(T.shut_all(49n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(48n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_49(), upto_5_48())

def upto_5_50() -> Yes(T.shut_all(50n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(49n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_50(), upto_5_49())

def upto_5_51() -> Yes(T.shut_all(51n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(50n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_51(), upto_5_50())

def upto_5_52() -> Yes(T.shut_all(52n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(51n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_52(), upto_5_51())

def upto_5_53() -> Yes(T.shut_all(53n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(52n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_53(), upto_5_52())

def upto_5_54() -> Yes(T.shut_all(54n, 54n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n)):
  Rows.width_add(53n, T.Job{2n, True{}, 2n, False{}}, 5n, 54n, scan_5_54(), upto_5_53())

def scan_5() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 5n, 54n):
  upto_5_54()

# Width by width: too much for the kernel in one piece.
def scan_6_0() -> Yes(T.shut_row(63n, 0n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_1() -> Yes(T.shut_row(63n, 1n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_2() -> Yes(T.shut_row(63n, 2n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_3() -> Yes(T.shut_row(63n, 3n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_4() -> Yes(T.shut_row(63n, 4n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_5() -> Yes(T.shut_row(63n, 5n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_6() -> Yes(T.shut_row(63n, 6n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_7() -> Yes(T.shut_row(63n, 7n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_8() -> Yes(T.shut_row(63n, 8n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_9() -> Yes(T.shut_row(63n, 9n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_10() -> Yes(T.shut_row(63n, 10n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_11() -> Yes(T.shut_row(63n, 11n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_12() -> Yes(T.shut_row(63n, 12n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_13() -> Yes(T.shut_row(63n, 13n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_14() -> Yes(T.shut_row(63n, 14n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_15() -> Yes(T.shut_row(63n, 15n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_16() -> Yes(T.shut_row(63n, 16n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_17() -> Yes(T.shut_row(63n, 17n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_18() -> Yes(T.shut_row(63n, 18n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_19() -> Yes(T.shut_row(63n, 19n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_20() -> Yes(T.shut_row(63n, 20n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_21() -> Yes(T.shut_row(63n, 21n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_22() -> Yes(T.shut_row(63n, 22n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_23() -> Yes(T.shut_row(63n, 23n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_24() -> Yes(T.shut_row(63n, 24n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_25() -> Yes(T.shut_row(63n, 25n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_26() -> Yes(T.shut_row(63n, 26n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_27() -> Yes(T.shut_row(63n, 27n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_28() -> Yes(T.shut_row(63n, 28n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_29() -> Yes(T.shut_row(63n, 29n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_30() -> Yes(T.shut_row(63n, 30n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_31() -> Yes(T.shut_row(63n, 31n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_32() -> Yes(T.shut_row(63n, 32n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_33() -> Yes(T.shut_row(63n, 33n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_34() -> Yes(T.shut_row(63n, 34n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_35() -> Yes(T.shut_row(63n, 35n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_36() -> Yes(T.shut_row(63n, 36n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_37() -> Yes(T.shut_row(63n, 37n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_38() -> Yes(T.shut_row(63n, 38n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_39() -> Yes(T.shut_row(63n, 39n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_40() -> Yes(T.shut_row(63n, 40n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_41() -> Yes(T.shut_row(63n, 41n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_42() -> Yes(T.shut_row(63n, 42n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_43() -> Yes(T.shut_row(63n, 43n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_44() -> Yes(T.shut_row(63n, 44n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_45() -> Yes(T.shut_row(63n, 45n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_46() -> Yes(T.shut_row(63n, 46n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_47() -> Yes(T.shut_row(63n, 47n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_48() -> Yes(T.shut_row(63n, 48n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_49() -> Yes(T.shut_row(63n, 49n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_50() -> Yes(T.shut_row(63n, 50n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_51() -> Yes(T.shut_row(63n, 51n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_52() -> Yes(T.shut_row(63n, 52n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_53() -> Yes(T.shut_row(63n, 53n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_54() -> Yes(T.shut_row(63n, 54n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_55() -> Yes(T.shut_row(63n, 55n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_56() -> Yes(T.shut_row(63n, 56n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_57() -> Yes(T.shut_row(63n, 57n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_58() -> Yes(T.shut_row(63n, 58n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_59() -> Yes(T.shut_row(63n, 59n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_60() -> Yes(T.shut_row(63n, 60n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_61() -> Yes(T.shut_row(63n, 61n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_62() -> Yes(T.shut_row(63n, 62n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def scan_6_63() -> Yes(T.shut_row(63n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  {==}

def upto_6_0() -> Yes(T.shut_all(0n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  scan_6_0()

def upto_6_1() -> Yes(T.shut_all(1n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(0n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_1(), upto_6_0())

def upto_6_2() -> Yes(T.shut_all(2n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(1n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_2(), upto_6_1())

def upto_6_3() -> Yes(T.shut_all(3n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(2n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_3(), upto_6_2())

def upto_6_4() -> Yes(T.shut_all(4n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(3n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_4(), upto_6_3())

def upto_6_5() -> Yes(T.shut_all(5n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(4n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_5(), upto_6_4())

def upto_6_6() -> Yes(T.shut_all(6n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(5n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_6(), upto_6_5())

def upto_6_7() -> Yes(T.shut_all(7n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(6n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_7(), upto_6_6())

def upto_6_8() -> Yes(T.shut_all(8n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(7n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_8(), upto_6_7())

def upto_6_9() -> Yes(T.shut_all(9n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(8n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_9(), upto_6_8())

def upto_6_10() -> Yes(T.shut_all(10n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(9n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_10(), upto_6_9())

def upto_6_11() -> Yes(T.shut_all(11n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(10n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_11(), upto_6_10())

def upto_6_12() -> Yes(T.shut_all(12n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(11n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_12(), upto_6_11())

def upto_6_13() -> Yes(T.shut_all(13n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(12n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_13(), upto_6_12())

def upto_6_14() -> Yes(T.shut_all(14n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(13n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_14(), upto_6_13())

def upto_6_15() -> Yes(T.shut_all(15n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(14n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_15(), upto_6_14())

def upto_6_16() -> Yes(T.shut_all(16n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(15n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_16(), upto_6_15())

def upto_6_17() -> Yes(T.shut_all(17n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(16n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_17(), upto_6_16())

def upto_6_18() -> Yes(T.shut_all(18n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(17n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_18(), upto_6_17())

def upto_6_19() -> Yes(T.shut_all(19n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(18n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_19(), upto_6_18())

def upto_6_20() -> Yes(T.shut_all(20n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(19n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_20(), upto_6_19())

def upto_6_21() -> Yes(T.shut_all(21n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(20n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_21(), upto_6_20())

def upto_6_22() -> Yes(T.shut_all(22n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(21n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_22(), upto_6_21())

def upto_6_23() -> Yes(T.shut_all(23n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(22n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_23(), upto_6_22())

def upto_6_24() -> Yes(T.shut_all(24n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(23n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_24(), upto_6_23())

def upto_6_25() -> Yes(T.shut_all(25n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(24n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_25(), upto_6_24())

def upto_6_26() -> Yes(T.shut_all(26n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(25n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_26(), upto_6_25())

def upto_6_27() -> Yes(T.shut_all(27n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(26n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_27(), upto_6_26())

def upto_6_28() -> Yes(T.shut_all(28n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(27n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_28(), upto_6_27())

def upto_6_29() -> Yes(T.shut_all(29n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(28n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_29(), upto_6_28())

def upto_6_30() -> Yes(T.shut_all(30n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(29n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_30(), upto_6_29())

def upto_6_31() -> Yes(T.shut_all(31n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(30n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_31(), upto_6_30())

def upto_6_32() -> Yes(T.shut_all(32n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(31n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_32(), upto_6_31())

def upto_6_33() -> Yes(T.shut_all(33n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(32n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_33(), upto_6_32())

def upto_6_34() -> Yes(T.shut_all(34n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(33n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_34(), upto_6_33())

def upto_6_35() -> Yes(T.shut_all(35n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(34n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_35(), upto_6_34())

def upto_6_36() -> Yes(T.shut_all(36n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(35n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_36(), upto_6_35())

def upto_6_37() -> Yes(T.shut_all(37n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(36n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_37(), upto_6_36())

def upto_6_38() -> Yes(T.shut_all(38n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(37n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_38(), upto_6_37())

def upto_6_39() -> Yes(T.shut_all(39n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(38n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_39(), upto_6_38())

def upto_6_40() -> Yes(T.shut_all(40n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(39n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_40(), upto_6_39())

def upto_6_41() -> Yes(T.shut_all(41n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(40n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_41(), upto_6_40())

def upto_6_42() -> Yes(T.shut_all(42n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(41n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_42(), upto_6_41())

def upto_6_43() -> Yes(T.shut_all(43n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(42n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_43(), upto_6_42())

def upto_6_44() -> Yes(T.shut_all(44n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(43n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_44(), upto_6_43())

def upto_6_45() -> Yes(T.shut_all(45n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(44n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_45(), upto_6_44())

def upto_6_46() -> Yes(T.shut_all(46n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(45n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_46(), upto_6_45())

def upto_6_47() -> Yes(T.shut_all(47n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(46n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_47(), upto_6_46())

def upto_6_48() -> Yes(T.shut_all(48n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(47n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_48(), upto_6_47())

def upto_6_49() -> Yes(T.shut_all(49n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(48n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_49(), upto_6_48())

def upto_6_50() -> Yes(T.shut_all(50n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(49n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_50(), upto_6_49())

def upto_6_51() -> Yes(T.shut_all(51n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(50n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_51(), upto_6_50())

def upto_6_52() -> Yes(T.shut_all(52n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(51n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_52(), upto_6_51())

def upto_6_53() -> Yes(T.shut_all(53n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(52n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_53(), upto_6_52())

def upto_6_54() -> Yes(T.shut_all(54n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(53n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_54(), upto_6_53())

def upto_6_55() -> Yes(T.shut_all(55n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(54n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_55(), upto_6_54())

def upto_6_56() -> Yes(T.shut_all(56n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(55n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_56(), upto_6_55())

def upto_6_57() -> Yes(T.shut_all(57n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(56n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_57(), upto_6_56())

def upto_6_58() -> Yes(T.shut_all(58n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(57n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_58(), upto_6_57())

def upto_6_59() -> Yes(T.shut_all(59n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(58n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_59(), upto_6_58())

def upto_6_60() -> Yes(T.shut_all(60n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(59n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_60(), upto_6_59())

def upto_6_61() -> Yes(T.shut_all(61n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(60n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_61(), upto_6_60())

def upto_6_62() -> Yes(T.shut_all(62n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(61n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_62(), upto_6_61())

def upto_6_63() -> Yes(T.shut_all(63n, 63n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n)):
  Rows.width_add(62n, T.Job{2n, True{}, 2n, False{}}, 6n, 63n, scan_6_63(), upto_6_62())

def scan_6() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 6n, 63n):
  upto_6_63()

def from_6() -> Yes(Ta.scanned([63n], T.Job{2n, True{}, 2n, False{}}, 6n)):
  Rows.row_add(63n, [], T.Job{2n, True{}, 2n, False{}}, 6n, scan_6(), Rows.no_row(T.Job{2n, True{}, 2n, False{}}, 7n))

def from_5() -> Yes(Ta.scanned([54n, 63n], T.Job{2n, True{}, 2n, False{}}, 5n)):
  Rows.row_add(54n, [63n], T.Job{2n, True{}, 2n, False{}}, 5n, scan_5(), from_6())

def from_4() -> Yes(Ta.scanned([42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 4n)):
  Rows.row_add(42n, [54n, 63n], T.Job{2n, True{}, 2n, False{}}, 4n, scan_4(), from_5())

def from_3() -> Yes(Ta.scanned([33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 3n)):
  Rows.row_add(33n, [42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 3n, scan_3(), from_4())

def from_2() -> Yes(Ta.scanned([21n, 33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 2n)):
  Rows.row_add(21n, [33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 2n, scan_2(), from_3())

def from_1() -> Yes(Ta.scanned([12n, 21n, 33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 1n)):
  Rows.row_add(12n, [21n, 33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 1n, scan_1(), from_2())

def table() -> {[limit(1n), limit(2n), limit(3n), limit(4n), limit(5n), limit(6n), limit(7n), limit(8n)] == [12n, 21n, 33n, 42n, 54n, 63n, 66n, 75n] : +List<Nat>}:
  {==}

def least(m: Nat) -> Yes(Nat.is_le(limit(1n), limit(1n+m))):
  Rows.rises(m, [12n, 21n, 33n, 42n, 54n, 63n], 2n, True{}, {==})

# The facts of FloorTable.size one by one, so that the kernel never compares two scans.
def single_ok() -> Yes(X.single(Ws.graphite_with_water(), kind())):
  {==}

def even_ok() -> Yes(O.even(kind())):
  {==}

def clock_ok() -> Yes(FF.clock(kind())):
  {==}

def items_ok() -> Yes(Dr.inputs([1n], Ws.graphite_with_water())):
  {==}

def alike_ok() -> Yes(Li.alike(G.makers_of(Ws.graphite_with_water()), 3n, True{})):
  {==}

def inlets() -> {2n == 1n+Dr.len_of([1n]) : Nat}:
  {==}

law dry_size:
  Best.Size(Ws.graphite_with_water(), Ta.speed(kind()), m => limit(m))

def dry_size():
  Ta.size_ports(Ws.graphite_with_water(), kind(), [12n, 21n, 33n, 42n, 54n, 63n], [1n], items_ok(), 2n, inlets(), 2n, True{}, single_ok(), {==}, even_ok(), clock_ok(), {==}, alike_ok(), from_1())

# THE LEAST SCORE of any answer to a request for w graphite a second, over all
# numbers of copies, pipes and all.
law floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +ds: +List<W.Drink>
  for +there: +List<Rate.Rate>
  for +want: Up.positive(w)
  Wet.Floor(W.Order{L.Request{Ws.graphite_with_water(), w, bs}, ds, there}, F.lowest(~(m => limit(m)), Best.makers_for(w, Ta.speed(kind()))))

def floor(w, bs, ds, there, want):
  Wet.dry_floor(W.Order{L.Request{Ws.graphite_with_water(), w, bs}, ds, there}, F.lowest(~(m => limit(m)), Best.makers_for(w, Ta.speed(kind()))),
    Best.floor(~(m => limit(m)), ~(m => least(m)), Ta.speed(kind()), {==}, L.Request{Ws.graphite_with_water(), w, bs}, want, dry_size()))
