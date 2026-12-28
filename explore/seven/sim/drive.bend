import Base
import ../../../model/Blocks.bend as B
import ../../../model/Law.bend as L
import ../../../model/Machine.bend as M
import ../../../model/Rate.bend as R
import ../../../model/Table.bend as T

# The 8x5 print of model/Table.bend, compiled to JavaScript for compare.py.

def timing(float: Bool) -> M.Timing:
  match float:
    case True{}:
      M.Float{}
    case False{}:
      M.Nominal{}

def begin(+float: Bool, +rs: +List<R.Rate>, +l: B.Luck) -> B.Live:
  B.init(B.Job{L.supplied(T.base_of(T.chosen(7n)), rs), timing(float), l})

def step(x: B.Live) -> B.Live:
  B.step(x)
