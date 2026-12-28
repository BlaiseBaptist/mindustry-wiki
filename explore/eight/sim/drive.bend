import Base
import ../../../model/Blocks.bend as B
import ../../../model/SixRuns.bend as Six
import ../../../model/Machine.bend as M
import ../../../model/Rate.bend as R
import ../../../model/Table.bend as X

# What trace.mjs needs of the model, compiled to JavaScript: print 0 is the cheaper 8x4, print 1 the one with coal at the top.

def timing(float: Bool) -> M.Timing:
  match float:
    case True{}:
      M.Float{}
    case False{}:
      M.Nominal{}

def print_of(k: Nat) -> X.Print:
  match k:
    case 0n:
      Six.low()
    case o:
      Six.top()

def begin(k: Nat, +float: Bool, +coal: R.Rate, +sand: R.Rate, +l: B.Luck) -> B.Live:
  B.init(B.Job{X.made(print_of(k), coal, sand), timing(float), l})

def step(x: B.Live) -> B.Live:
  B.step(x)
