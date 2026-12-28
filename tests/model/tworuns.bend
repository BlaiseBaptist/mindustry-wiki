import Base
import ../../model/Behind.bend as H
import ../../model/Blocks.bend as B
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Table.bend as Tb
import ../../model/Timing.bend as T
import ../../model/TwoRuns.bend as Two

# What model/TwoRuns.bend proves, said again in full. This file fails if a law
# there changes or no longer holds of the table's own print.

def start2(+c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck) -> B.Live:
  L.start(L.Filed{}, B.Job{Tb.made(Tb.chosen(2n), c, s), t, l})

def Enough2(+r: R.Rate, +c: R.Rate, +s: R.Rate) -> Data:
  M.Both(R.Le(r, c), R.Le(R.scale(2n, r), s))

# The print of the table's row for k = 2 keeps up at every rate that row serves.
law row_keeps_up:
  for +r: R.Rate
  for +top: R.Le(r, Tb.most(2n))
  for +c: R.Rate
  for +s: R.Rate
  for +h: Enough2(r, c, s)
  for +l: B.Luck
  H.Steady(start2(c, s, M.Nominal{}, l), start2(c, s, M.Float{}, l), r)

def row_keeps_up(r, top, c, s, h, l):
  (+a, +b) = h
  Two.two_keep_up(r, R.trans(r, Tb.most(2n), R.Rate{3n, 0n}, top, {==}), c, s, a, b, l)

# The short machine is the model on this print.
def same_step(+x: Two.Run) -> {B.step(Two.emb(x)) == Two.emb(Two.mstep(x)) : B.Live}:
  Two.step_eq(x)

def same_start(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {B.init(B.Job{Tb.made(Tb.chosen(2n), c, s), t, l}) == Two.emb(Two.run0(t, l, c, s)) : B.Live}:
  Two.init_eq(t, l, c, s)

# At the full rate, 3 a second, with coal just above the use, for every luck.
def full_rate(+l: B.Luck) ->
    H.Steady(start2(R.Rate{301n, 99n}, R.Rate{6n, 0n}, M.Nominal{}, l), start2(R.Rate{301n, 99n}, R.Rate{6n, 0n}, M.Float{}, l), R.Rate{3n, 0n}):
  row_keeps_up(R.Rate{3n, 0n}, {==}, R.Rate{301n, 99n}, R.Rate{6n, 0n}, ({==}, {==}), l)
