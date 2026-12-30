import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesA.bend as T
import ./LastTreesAOne.bend as T1
import ./LastTreesA0.bend as R0
import ./LastTreesA1.bend as R1

# All trees for one drawing of four smelters.
# Printed by explore/columns/emit.py; the kernel checks it.

def tss() -> +List<+List<B.Tree>>:
  [R0.row0(), R0.row1(), R1.row2(), R1.row3()]

def tss_ok() -> M.Yes(B.rows(tss(), T.foot(), T.as(), T.bs())):
  C.rows_ok(R0.row0(), [R0.row1(), R1.row2(), R1.row3()], T.foot(), T.a0(), [T.a1(), T.a2(), T.a3()], T.bs(), R0.row0_ok(), C.rows_ok(R0.row1(), [R1.row2(), R1.row3()], T.foot(), T.a1(), [T.a2(), T.a3()], T.bs(), R0.row1_ok(), C.rows_ok(R1.row2(), [R1.row3()], T.foot(), T.a2(), [T.a3()], T.bs(), R1.row2_ok(), C.rows_ok(R1.row3(), [], T.foot(), T.a3(), [], T.bs(), R1.row3_ok(), {==}))))

def plan() -> C.Plan:
  C.Plan{T.foot(), T.full(), T1.one(), T.as(), T1.two(), T.bs(), tss()}

def plan_ok() -> C.Shut(plan()):
  (T1.one_ok(), (T1.two_ok(), tss_ok()))
