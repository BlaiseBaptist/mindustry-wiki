import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T
import ./LastTreesCOne.bend as T1
import ./LastTreesC0.bend as R0
import ./LastTreesC1.bend as R1
import ./LastTreesC2.bend as R2
import ./LastTreesC3.bend as R3
import ./LastTreesC4.bend as R4
import ./LastTreesC5.bend as R5

# All trees for one drawing of four smelters.
# Printed by explore/columns/emit.py; the kernel checks it.

def tss() -> +List<+List<B.Tree>>:
  [R0.row0(), R0.row1(), R1.row2(), R1.row3(), R2.row4(), R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()]

def tss_is() -> {[R0.row0(), R0.row1(), R1.row2(), R1.row3(), R2.row4(), R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()] == tss() : +List<+List<B.Tree>>}:
  {==}

def as_is() -> {[T.a0(), T.a1(), T.a2(), T.a3(), T.a4(), T.a5(), T.a6(), T.a7(), T.a8(), T.a9(), T.a10(), T.a11()] == T.as() : +List<+List<B.Mask>>}:
  {==}

def tss_ok() -> M.Yes(B.rows(tss(), T.foot(), T.lamps(), T.as(), T.bs())):
  %tss_is() : M.Yes(B.rows(_, T.foot(), T.lamps(), T.as(), T.bs()))
  %as_is() : M.Yes(B.rows([R0.row0(), R0.row1(), R1.row2(), R1.row3(), R2.row4(), R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), _, T.bs()))
  C.rows_ok(R0.row0(), [R0.row1(), R1.row2(), R1.row3(), R2.row4(), R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a0(), [T.a1(), T.a2(), T.a3(), T.a4(), T.a5(), T.a6(), T.a7(), T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R0.row0_ok(), C.rows_ok(R0.row1(), [R1.row2(), R1.row3(), R2.row4(), R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a1(), [T.a2(), T.a3(), T.a4(), T.a5(), T.a6(), T.a7(), T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R0.row1_ok(), C.rows_ok(R1.row2(), [R1.row3(), R2.row4(), R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a2(), [T.a3(), T.a4(), T.a5(), T.a6(), T.a7(), T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R1.row2_ok(), C.rows_ok(R1.row3(), [R2.row4(), R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a3(), [T.a4(), T.a5(), T.a6(), T.a7(), T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R1.row3_ok(), C.rows_ok(R2.row4(), [R2.row5(), R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a4(), [T.a5(), T.a6(), T.a7(), T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R2.row4_ok(), C.rows_ok(R2.row5(), [R3.row6(), R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a5(), [T.a6(), T.a7(), T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R2.row5_ok(), C.rows_ok(R3.row6(), [R3.row7(), R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a6(), [T.a7(), T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R3.row6_ok(), C.rows_ok(R3.row7(), [R4.row8(), R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a7(), [T.a8(), T.a9(), T.a10(), T.a11()], T.bs(), R3.row7_ok(), C.rows_ok(R4.row8(), [R4.row9(), R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a8(), [T.a9(), T.a10(), T.a11()], T.bs(), R4.row8_ok(), C.rows_ok(R4.row9(), [R5.row10(), R5.row11()], T.foot(), T.lamps(), T.a9(), [T.a10(), T.a11()], T.bs(), R4.row9_ok(), C.rows_ok(R5.row10(), [R5.row11()], T.foot(), T.lamps(), T.a10(), [T.a11()], T.bs(), R5.row10_ok(), C.rows_ok(R5.row11(), [], T.foot(), T.lamps(), T.a11(), [], T.bs(), R5.row11_ok(), {==}))))))))))))

# Coal, sand and silicon reach and leave all four smelters, a node lights each of them, no unloader taps, each loading conveyor faces another,
# and coal and sand have one inlet each: then coal or sand has a trail from its inlet to an outlet.
def closed(+vs: +List<C.View>, +fit: C.Fits(vs, T.full()), +node: M.Yes(C.good(T.foot(), T.lamps(), vs)), w1: C.Works(T.foot(), vs), w2: C.Works(T.foot(), vs), w3: C.Works(T.foot(), vs)) -> C.Leaky(T.foot(), vs):
  C.three_sound(T.foot(), T.lamps(), T.full(), T1.one(), T.as(), T1.two(), T.bs(), tss(), T1.one_ok(), T1.two_ok(), tss_ok(), vs, fit, node, w1, w2, w3)
