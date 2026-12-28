import Base
import ../../model/ScanEight.bend as E
import ../../model/ScanSize.bend as Z
import ../../model/SharedSize.bend as S
import ../../model/Top.bend as Top

# The limit has the form that the main theorem takes.
def eight() -> Top.From(71n, 40n):
  E.from_eight()

# The scan is not empty: at 40 tiles these boxes hold eight smelters beside free cells.
def fits_10x4() -> {Z.boxes([S.Cell{10n, 4n}], [40n], 8n, Z.Need{False{}, 8n}, Nil{}) == False{} : Bool}:
  {==}

def fits_8x5() -> {Z.boxes([S.Cell{8n, 5n}], [40n], 8n, Z.Need{False{}, 8n}, Nil{}) == False{} : Bool}:
  {==}

def fits_20x2() -> {Z.boxes([S.Cell{20n, 2n}], [40n], 8n, Z.Need{False{}, 8n}, Nil{}) == False{} : Bool}:
  {==}

def yes(b: Bool) -> String:
  match b:
    case True{}:
      "ok"
    case False{}:
      "WRONG"

def main() -> IO(Unit):
  IO.print("eight fit in 10x4: " ++ yes(Bool.not(Z.boxes([S.Cell{10n, 4n}], [40n], 8n, Z.Need{False{}, 8n}, Nil{}))))
