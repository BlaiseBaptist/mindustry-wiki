import Base
import ../../model/ScanSize.bend as Z
import ../../model/SharedSize.bend as S
import ../../model/Slope.bend as Slope
import ../../model/Top.bend as Top
import ./smallsize.bend as Small

# The limits have the form that the main theorem takes.
def seven() -> Top.From(61n, 36n):
  Z.from_seven()

def six() -> Top.From(51n, 30n):
  Z.from_six_free()

def five() -> Top.From(41n, 26n):
  Z.from_five_free()

# The 8x4 prints that work meet both conditions, and all six smelters can work.
def k6_free() -> {Z.touching(Z.Need{False{}, 6n}, Small.k6_8x4()) == True{} : Bool}:
  {==}

def k6_settled() -> {Z.touches(Small.k6_8x4()) == True{} : Bool}:
  {==}

def k6_eight_free() -> {Z.touching(Z.Need{False{}, 6n}, Small.k6_8x4_eight()) == True{} : Bool}:
  {==}

def k6_eight_settled() -> {Z.touches(Small.k6_8x4_eight()) == True{} : Bool}:
  {==}

# The scan is not empty: where six smelters fit it says so, also at the first area it leaves.
def fits_8x4() -> {Z.boxes([S.Cell{8n, 4n}], [32n], 6n, Z.Need{True{}, 6n}, Nil{}) == False{} : Bool}:
  {==}

def fits_6x5() -> {Z.boxes([S.Cell{6n, 5n}], [30n], 6n, Z.Need{False{}, 6n}, Nil{}) == False{} : Bool}:
  {==}

def fits_13x2() -> {Z.boxes([S.Cell{13n, 2n}], [26n], 5n, Z.Need{False{}, 5n}, Nil{}) == False{} : Bool}:
  {==}

def yes(b: Bool) -> String:
  match b:
    case True{}:
      "ok"
    case False{}:
      "WRONG"

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("8x4 at 7.95, six beside a free cell: " ++ yes(Z.touching(Z.Need{False{}, 6n}, Small.k6_8x4())))
    IO.print("8x4 at 7.95, settled: " ++ yes(Z.touches(Small.k6_8x4())))
    IO.print("8x4 at 8, settled: " ++ yes(Z.touches(Small.k6_8x4_eight())))
    IO.print("8x4 at 7.95, smelters that can work: " ++ Nat.show(Slope.usable(Small.k6_8x4())))
