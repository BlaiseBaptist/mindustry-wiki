import Base
import ../../model/Flow.bend as Fl
import ../../model/Law.bend as L
import ../../model/LeakRun.bend as Run
import ../../model/Rate.bend as R
import ./leaksetup.bend as T

# LeakRun.leak_run on the print of leaksetup.bend: it can't make 3 silicon a second,
# which needs both of its smelters and is within their number.

def want() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def both_needed() -> Fl.All_needed(want(), T.leaky(), 1n):
  {==}

def leaky_fails(w: L.works(want(), T.leaky(), 1n)) -> Empty:
  Run.leak_run(want(), T.leaky(), 1n, T.luck(), T.spots(), T.leaky_meets(), {==}, {==}, both_needed(), w)
