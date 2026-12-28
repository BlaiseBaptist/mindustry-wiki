import Base
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as Rate

# What it means for n copies of a print to meet a request. This is the one
# definition the search, the codec glue and the final law share.
#
# Nominal timing: a smelter crafts every 40 ticks, as the calculator assumes.
# The game's float rounding loses one tick in 2796201 (MACHINE.md).
def job(+q: Rate.Request, +l: Game.Layout, n: Nat) -> M.Job:
  M.Job{l, M.split(q, Nat.sub(n, 1n)), M.Nominal{}}

# The copies share one supply equally; together they deliver the wanted rate
# and take no more than the supply.
def runs(+q: Rate.Request, +l: Game.Layout, +n: Nat) -> Type:
  M.serves(job(q, l, n), q, n)

def decide(+q: Rate.Request, +l: Game.Layout, +n: Nat) -> runs(q, l, n) | (runs(q, l, n) -> Empty):
  M.decide(job(q, l, n), q, n)
