import Base
import ./Answer.bend as Answer
import ./Best.bend as Best
import ./Bound.bend as Bound
import ./Least.bend as Least
import ./Rate.bend as R

# The silicon blueprint for any calculator request, with nothing assumed about
# the model. One of:
# - a file and a copy count that serve q, and a proof that no other file, with
#   any copy count, has less total area, or equal area and less cost;
# - a proof that no file and no copy count serves q;
# - a proof that q has enough coal and sand but the 4x2 print falls short at
#   its rates (Stuck). Best.Seed() says this never happens; it is not used here.
# What counts as serving is Runs.runs. MACHINE.md lists what that leaves out.
law silicon:
  for +q: R.Request
  Best.Answer(q) | (Best.Unserved(q) | Answer.Stuck(q))

def silicon(q):
  Answer.answer(Bound.one_oven_law(), Least.bound(), q)

law silicon_count:
  for +q: R.Request
  Answer.Count(q, silicon(q))

def silicon_count(q):
  Answer.counted(Bound.one_oven_law(), Least.bound(), q)
