import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesB.bend as T
import ./LastTreesBOne.bend as T1
import ./LastTreesB0.bend as R0
import ./LastTreesB1.bend as R1
import ./LastTreesB2.bend as R2
import ./LastTreesB3.bend as R3

# All trees for one drawing of four smelters.
# Printed by explore/columns/emit.py; the kernel checks it.

def tss() -> +List<+List<B.Tree>>:
  [R0.row0(), R1.row1(), R2.row2(), R3.row3()]

def tss_is() -> {[R0.row0(), R1.row1(), R2.row2(), R3.row3()] == tss() : +List<+List<B.Tree>>}:
  {==}

def as_is() -> {[T.a0(), T.a1(), T.a2(), T.a3()] == T.as() : +List<+List<B.Mask>>}:
  {==}

def tss_ok() -> M.Yes(B.rows(tss(), T.foot(), T.lamps(), T.as(), T.bs())):
  %tss_is() : M.Yes(B.rows(_, T.foot(), T.lamps(), T.as(), T.bs()))
  %as_is() : M.Yes(B.rows([R0.row0(), R1.row1(), R2.row2(), R3.row3()], T.foot(), T.lamps(), _, T.bs()))
  C.rows_ok(R0.row0(), [R1.row1(), R2.row2(), R3.row3()], T.foot(), T.lamps(), T.a0(), [T.a1(), T.a2(), T.a3()], T.bs(), R0.row0_ok(), C.rows_ok(R1.row1(), [R2.row2(), R3.row3()], T.foot(), T.lamps(), T.a1(), [T.a2(), T.a3()], T.bs(), R1.row1_ok(), C.rows_ok(R2.row2(), [R3.row3()], T.foot(), T.lamps(), T.a2(), [T.a3()], T.bs(), R2.row2_ok(), C.rows_ok(R3.row3(), [], T.foot(), T.lamps(), T.a3(), [], T.bs(), R3.row3_ok(), {==}))))

# Coal, sand and silicon reach and leave all four smelters, a node lights each of them, no unloader taps, each loading conveyor faces another,
# and coal and sand have one inlet each: then coal or sand has a trail from its inlet to an outlet.
def closed(+vs: +List<C.View>, +fit: C.Fits(vs, T.full()), +node: M.Yes(C.good(T.foot(), T.lamps(), vs)), w1: C.Works(T.foot(), vs), w2: C.Works(T.foot(), vs), w3: C.Works(T.foot(), vs)) -> C.Leaky(T.foot(), vs):
  C.three_sound(T.foot(), T.lamps(), T.full(), T1.one(), T.as(), T1.two(), T.bs(), tss(), T1.one_ok(), T1.two_ok(), tss_ok(), vs, fit, node, w1, w2, w3)
