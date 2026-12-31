import Base
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as To

# The boxes that are too small for 1 to 6 machines of 2x2 with power and two ports, titanium
# in and plastanium out: FloorTouch goes through all of them. The oil isn't counted here.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def least_1() -> To.Clean(To.Job{1n, True{}, 2n, False{}}, 1n, 6n):
  {==}

def least_2() -> To.Clean(To.Job{1n, True{}, 2n, False{}}, 2n, 12n):
  {==}

def least_3() -> To.Clean(To.Job{1n, True{}, 2n, False{}}, 3n, 16n):
  {==}

def least_4() -> To.Clean(To.Job{1n, True{}, 2n, False{}}, 4n, 20n):
  {==}

def least_5() -> To.Clean(To.Job{1n, True{}, 2n, False{}}, 5n, 26n):
  {==}

def least_6() -> To.Clean(To.Job{1n, True{}, 2n, False{}}, 6n, 30n):
  {==}

def from_6() -> Yes(Ta.scanned([30n], To.Job{1n, True{}, 2n, False{}}, 6n)):
  Rows.row_add(30n, [], To.Job{1n, True{}, 2n, False{}}, 6n, least_6(), Rows.no_row(To.Job{1n, True{}, 2n, False{}}, 7n))

def from_5() -> Yes(Ta.scanned([26n, 30n], To.Job{1n, True{}, 2n, False{}}, 5n)):
  Rows.row_add(26n, [30n], To.Job{1n, True{}, 2n, False{}}, 5n, least_5(), from_6())

def from_4() -> Yes(Ta.scanned([20n, 26n, 30n], To.Job{1n, True{}, 2n, False{}}, 4n)):
  Rows.row_add(20n, [26n, 30n], To.Job{1n, True{}, 2n, False{}}, 4n, least_4(), from_5())

def from_3() -> Yes(Ta.scanned([16n, 20n, 26n, 30n], To.Job{1n, True{}, 2n, False{}}, 3n)):
  Rows.row_add(16n, [20n, 26n, 30n], To.Job{1n, True{}, 2n, False{}}, 3n, least_3(), from_4())

def from_2() -> Yes(Ta.scanned([12n, 16n, 20n, 26n, 30n], To.Job{1n, True{}, 2n, False{}}, 2n)):
  Rows.row_add(12n, [16n, 20n, 26n, 30n], To.Job{1n, True{}, 2n, False{}}, 2n, least_2(), from_3())

def from_1() -> Yes(Ta.scanned([6n, 12n, 16n, 20n, 26n, 30n], To.Job{1n, True{}, 2n, False{}}, 1n)):
  Rows.row_add(6n, [12n, 16n, 20n, 26n, 30n], To.Job{1n, True{}, 2n, False{}}, 1n, least_1(), from_2())
