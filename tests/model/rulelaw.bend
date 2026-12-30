import Base
import ../../Objective.bend as Obj
import ../../model/Files.bend as W
import ../../model/Rate.bend as R
import ../../model/RuleFiles.bend as RF
import ../../model/RuleLaw.bend as RL

# What LAWS.generate says once instantiated: the bytes are minimal under
# Objective.no_worse among all byte strings.
def three() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def three_best() -> &x:+List<U32> -> &n:Nat -> Obj.is_minimal(RF.Task(), (W.Own{}, three()),
    y => RF.placed(y) & {Nat.is_lt(0n, Nat.mul(RF.wide(W.Own{}, y), RF.high(W.Own{}, y))) == True{} : Bool},
    t => y => k => RF.serves(RF.request_of(t), y, k), y => RF.wide(W.Own{}, y), y => RF.high(W.Own{}, y), y => RF.items(W.Own{}, y), x, n):
  RL.generate(W.Own{}, three(), {==}, ({==}, {==}))
