import Base
import ../../model/Blocks.bend as B
import ../../model/SharedSize.bend as S
import ../../model/SizesDraw.bend as D
import ../../model/SizesLists.bend as Li
import ../../model/Table.bend as X

# The lists of model/SizesLists.bend hold the drawing of a print that works: the 32-tile print of the
# table (six smelters, up to 7.95 silicon a second).
def print_listed() -> {S.listed(Li.left_32(), S.drawing_of(X.base_of(X.chosen(11n)))) == True{} : Bool}:
  {==}

# The scan is not empty: it stops at a drawing that is not on the list.
def scan_stops() -> {D.box_scan(4n, 6n, 3n, True{}, Nil{}) == False{} : Bool}:
  {==}

# How many drawings are open.
def open_counts() -> {[List.length(&2, S.Drawing, Li.left_32()), List.length(&2, S.Drawing, Li.left_34()), List.length(&2, S.Drawing, Li.more_34()), List.length(&2, S.Drawing, Li.left_36())] == [96n, 42n, 8n, 92n] : +List<Nat>}:
  {==}
