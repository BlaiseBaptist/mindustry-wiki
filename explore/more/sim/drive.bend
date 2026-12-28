import Base
import ../../../model/Blocks.bend as B
import ../../../model/SixByFour.bend as Four
import ../../../model/Machine.bend as M
import ../../../model/Rate.bend as R
import ../../../model/Table.bend as X

# What trace.mjs needs of the model, compiled to JavaScript: the table's print for k smelters, and for 14 the 6x4 without an unloader.

def timing(float: Bool) -> M.Timing:
  match float:
    case True{}:
      M.Float{}
    case False{}:
      M.Nominal{}

def print_of(k: Nat) -> X.Print:
  match k:
    case 14n:
      Four.four()
    case o:
      X.chosen(o)

def begin(k: Nat, +float: Bool, +coal: R.Rate, +sand: R.Rate, +l: B.Luck) -> B.Live:
  B.init(B.Job{X.made(print_of(k), coal, sand), timing(float), l})

def step(x: B.Live) -> B.Live:
  B.step(x)
