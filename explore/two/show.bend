import Base
import ../../model/Blocks.bend as B
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Law.bend as L
import ../../tests/model/law.bend as Q

# For compare.mjs: the model's own runs of the two prints, to test mini.py with.

def print_of(k: Nat) -> B.Design:
  match k:
    case 0n:
      Q.p_k2_cost127()
    case 1n+o:
      Q.p_k2_6x2()

def timing_of(k: Nat) -> M.Timing:
  match k:
    case 0n:
      M.Float{}
    case 1n+o:
      M.Nominal{}

# c: which of the first smelter's two neighbours is asked first.
def begin(p: Nat, t: Nat, c: Nat, cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> B.Live:
  B.init(B.Job{L.supplied(print_of(p), [R.Rate{cn, cd}, R.Rate{sn, sd}]), timing_of(t), B.Luck{[B.Row{[c]}], []}})

def next(x: B.Live) -> B.Live:
  B.step(x)

def main() -> Nat:
  0n
