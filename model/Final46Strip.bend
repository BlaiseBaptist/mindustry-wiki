import Base
import ./Final46.bend as Z
import ./LastColumnsBuilt.bend as Co
import ./Rate.bend as R
import ./RuleCertain4.bend as Four
import ./RuleNamed.bend as N

# Final46.best_6x4 with its argument about small prints taken apart. What is open:
#   strip     LastColumnsBuilt.StripBuilt: no print of 11x2 whose coal or sand has a way
#             from its inlet to an outlet works in every order.
#   crossed   LastColumnsBuilt.CrossedBuilt: nor one with a crossed inlet.

# You want more than 4.5 and at most 6 silicon a second, and have the coal and sand for it.
# Then build the 6x4 once: it works in whatever order you place its blocks, and no other print
# that does, in any number of copies, scores better.
law best_6x4:
  for six: Z.Six()
  for strip: Co.StripBuilt()
  for crossed: Co.CrossedBuilt()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Z.Best(R.Request{w, c, s}, Four.six_by_four(w), 24n, 1n)

def best_6x4(six, strip, crossed, w, c, s, more, le, coal, sand):
  Z.best_6x4(six, Co.small_built(strip, crossed), w, c, s, more, le, coal, sand)
