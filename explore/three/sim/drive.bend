import Base
import ../../../model/Blocks.bend as B
import ../../../model/Law.bend as L
import ../../../model/Machine.bend as M
import ../../../model/Rate.bend as R
import ../../../tests/model/law.bend as D

# What compare.mjs needs of the model, compiled to JavaScript.

def pick(wide: Bool) -> B.Design:
  match wide:
    case True{}:
      D.p_k3_9x2()
    case False{}:
      D.p_k3_6x3()

def timing(float: Bool) -> M.Timing:
  match float:
    case True{}:
      M.Float{}
    case False{}:
      M.Nominal{}

def begin(+wide: Bool, +float: Bool, +rs: +List<R.Rate>, +l: B.Luck) -> B.Live:
  B.init(B.Job{L.supplied(pick(wide), rs), timing(float), l})

def step(x: B.Live) -> B.Live:
  B.step(x)
