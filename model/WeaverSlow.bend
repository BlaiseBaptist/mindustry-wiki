import Base
import ./Machine.bend as M
import ./PyraSlow.bend as Tb
import ./PyraTable.bend as Ta
import ./WeaverStep.bend as St

# The check of WeaverStep.bend for the states of a conveyor in front of a print.
# Written by explore/phase/gen_step_tables.py.

def slow_step_0() -> M.Yes(St.page_step(Tb.slow_0(), Tb.slow(), 12n)):
  {==}

def slow_step_1() -> M.Yes(St.page_step(Tb.slow_1(), Tb.slow(), 12n)):
  {==}

def slow_step_2() -> M.Yes(St.page_step(Tb.slow_2(), Tb.slow(), 12n)):
  {==}

def slow_step_3() -> M.Yes(St.page_step(Tb.slow_3(), Tb.slow(), 12n)):
  {==}

def slow_step_4() -> M.Yes(St.page_step(Tb.slow_4(), Tb.slow(), 12n)):
  {==}

def slow_step_5() -> M.Yes(St.page_step(Tb.slow_5(), Tb.slow(), 12n)):
  {==}

def slow_step_6() -> M.Yes(St.page_step(Tb.slow_6(), Tb.slow(), 12n)):
  {==}

def slow_step_7() -> M.Yes(St.page_step(Tb.slow_7(), Tb.slow(), 12n)):
  {==}

def slow_step_8() -> M.Yes(St.page_step(Tb.slow_8(), Tb.slow(), 12n)):
  {==}

def slow_step_9() -> M.Yes(St.page_step(Tb.slow_9(), Tb.slow(), 12n)):
  {==}

def slow_step_10() -> M.Yes(St.page_step(Tb.slow_10(), Tb.slow(), 12n)):
  {==}

def slow_step_11() -> M.Yes(St.page_step(Tb.slow_11(), Tb.slow(), 12n)):
  {==}

def slow_step_12() -> M.Yes(St.page_step(Tb.slow_12(), Tb.slow(), 12n)):
  {==}

def slow_step_13() -> M.Yes(St.page_step(Tb.slow_13(), Tb.slow(), 12n)):
  {==}

def slow_step_14() -> M.Yes(St.page_step(Tb.slow_14(), Tb.slow(), 12n)):
  {==}

def slow_step_15() -> M.Yes(St.page_step(Tb.slow_15(), Tb.slow(), 12n)):
  {==}

def slow_step_16() -> M.Yes(St.page_step(Tb.slow_16(), Tb.slow(), 12n)):
  {==}

def slow_step_17() -> M.Yes(St.page_step(Tb.slow_17(), Tb.slow(), 12n)):
  {==}

def slow_step_18() -> M.Yes(St.page_step(Tb.slow_18(), Tb.slow(), 12n)):
  {==}

def slow_step_19() -> M.Yes(St.page_step(Tb.slow_19(), Tb.slow(), 12n)):
  {==}

def slow_step_20() -> M.Yes(St.page_step(Tb.slow_20(), Tb.slow(), 12n)):
  {==}

def slow_step_21() -> M.Yes(St.page_step(Tb.slow_21(), Tb.slow(), 12n)):
  {==}

def slow_step_22() -> M.Yes(St.page_step(Tb.slow_22(), Tb.slow(), 12n)):
  {==}

def slow_step_23() -> M.Yes(St.page_step(Tb.slow_23(), Tb.slow(), 12n)):
  {==}

def slow_step_24() -> M.Yes(St.page_step(Tb.slow_24(), Tb.slow(), 12n)):
  {==}

def slow_step_25() -> M.Yes(St.page_step(Tb.slow_25(), Tb.slow(), 12n)):
  {==}

def slow_step_26() -> M.Yes(St.page_step(Tb.slow_26(), Tb.slow(), 12n)):
  {==}

def slow_step_27() -> M.Yes(St.page_step(Tb.slow_27(), Tb.slow(), 12n)):
  {==}

def slow_step_28() -> M.Yes(St.page_step(Tb.slow_28(), Tb.slow(), 12n)):
  {==}

def slow_step_29() -> M.Yes(St.page_step(Tb.slow_29(), Tb.slow(), 12n)):
  {==}

def slow_step_30() -> M.Yes(St.page_step(Tb.slow_30(), Tb.slow(), 12n)):
  {==}

def slow_step_31() -> M.Yes(St.page_step(Tb.slow_31(), Tb.slow(), 12n)):
  {==}

def slow_step_32() -> M.Yes(St.page_step(Tb.slow_32(), Tb.slow(), 12n)):
  {==}

def slow_step_33() -> M.Yes(St.page_step(Tb.slow_33(), Tb.slow(), 12n)):
  {==}

def slow_step_34() -> M.Yes(St.page_step(Tb.slow_34(), Tb.slow(), 12n)):
  {==}

def slow_step_35() -> M.Yes(St.page_step(Tb.slow_35(), Tb.slow(), 12n)):
  {==}

def slow_step_36() -> M.Yes(St.page_step(Tb.slow_36(), Tb.slow(), 12n)):
  {==}

def slow_step_37() -> M.Yes(St.page_step(Tb.slow_37(), Tb.slow(), 12n)):
  {==}

def slow_step_38() -> M.Yes(St.page_step(Tb.slow_38(), Tb.slow(), 12n)):
  {==}

def slow_step_39() -> M.Yes(St.page_step(Tb.slow_39(), Tb.slow(), 12n)):
  {==}

def slow_step_all(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +p10: Ta.Page, +p11: Ta.Page, +p12: Ta.Page, +p13: Ta.Page, +p14: Ta.Page, +p15: Ta.Page, +p16: Ta.Page, +p17: Ta.Page, +p18: Ta.Page, +p19: Ta.Page, +p20: Ta.Page, +p21: Ta.Page, +p22: Ta.Page, +p23: Ta.Page, +p24: Ta.Page, +p25: Ta.Page, +p26: Ta.Page, +p27: Ta.Page, +p28: Ta.Page, +p29: Ta.Page, +p30: Ta.Page, +p31: Ta.Page, +p32: Ta.Page, +p33: Ta.Page, +p34: Ta.Page, +p35: Ta.Page, +p36: Ta.Page, +p37: Ta.Page, +p38: Ta.Page, +p39: Ta.Page, +rs: +List<Ta.Page>, +g: Nat, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39] == rs : +List<Ta.Page>}, +h0: M.Yes(St.page_step(p0, rs, g)), +h1: M.Yes(St.page_step(p1, rs, g)), +h2: M.Yes(St.page_step(p2, rs, g)), +h3: M.Yes(St.page_step(p3, rs, g)), +h4: M.Yes(St.page_step(p4, rs, g)), +h5: M.Yes(St.page_step(p5, rs, g)), +h6: M.Yes(St.page_step(p6, rs, g)), +h7: M.Yes(St.page_step(p7, rs, g)), +h8: M.Yes(St.page_step(p8, rs, g)), +h9: M.Yes(St.page_step(p9, rs, g)), +h10: M.Yes(St.page_step(p10, rs, g)), +h11: M.Yes(St.page_step(p11, rs, g)), +h12: M.Yes(St.page_step(p12, rs, g)), +h13: M.Yes(St.page_step(p13, rs, g)), +h14: M.Yes(St.page_step(p14, rs, g)), +h15: M.Yes(St.page_step(p15, rs, g)), +h16: M.Yes(St.page_step(p16, rs, g)), +h17: M.Yes(St.page_step(p17, rs, g)), +h18: M.Yes(St.page_step(p18, rs, g)), +h19: M.Yes(St.page_step(p19, rs, g)), +h20: M.Yes(St.page_step(p20, rs, g)), +h21: M.Yes(St.page_step(p21, rs, g)), +h22: M.Yes(St.page_step(p22, rs, g)), +h23: M.Yes(St.page_step(p23, rs, g)), +h24: M.Yes(St.page_step(p24, rs, g)), +h25: M.Yes(St.page_step(p25, rs, g)), +h26: M.Yes(St.page_step(p26, rs, g)), +h27: M.Yes(St.page_step(p27, rs, g)), +h28: M.Yes(St.page_step(p28, rs, g)), +h29: M.Yes(St.page_step(p29, rs, g)), +h30: M.Yes(St.page_step(p30, rs, g)), +h31: M.Yes(St.page_step(p31, rs, g)), +h32: M.Yes(St.page_step(p32, rs, g)), +h33: M.Yes(St.page_step(p33, rs, g)), +h34: M.Yes(St.page_step(p34, rs, g)), +h35: M.Yes(St.page_step(p35, rs, g)), +h36: M.Yes(St.page_step(p36, rs, g)), +h37: M.Yes(St.page_step(p37, rs, g)), +h38: M.Yes(St.page_step(p38, rs, g)), +h39: M.Yes(St.page_step(p39, rs, g))) -> M.Yes(St.pages_step(rs, rs, g)):
  %e : M.Yes(St.pages_step(_, rs, g))
  Ta.both(St.page_step(p0, rs, g), St.pages_step([p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h0, Ta.both(St.page_step(p1, rs, g), St.pages_step([p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h1, Ta.both(St.page_step(p2, rs, g), St.pages_step([p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h2, Ta.both(St.page_step(p3, rs, g), St.pages_step([p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h3, Ta.both(St.page_step(p4, rs, g), St.pages_step([p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h4, Ta.both(St.page_step(p5, rs, g), St.pages_step([p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h5, Ta.both(St.page_step(p6, rs, g), St.pages_step([p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h6, Ta.both(St.page_step(p7, rs, g), St.pages_step([p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h7, Ta.both(St.page_step(p8, rs, g), St.pages_step([p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h8, Ta.both(St.page_step(p9, rs, g), St.pages_step([p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h9, Ta.both(St.page_step(p10, rs, g), St.pages_step([p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h10, Ta.both(St.page_step(p11, rs, g), St.pages_step([p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h11, Ta.both(St.page_step(p12, rs, g), St.pages_step([p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h12, Ta.both(St.page_step(p13, rs, g), St.pages_step([p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h13, Ta.both(St.page_step(p14, rs, g), St.pages_step([p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h14, Ta.both(St.page_step(p15, rs, g), St.pages_step([p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h15, Ta.both(St.page_step(p16, rs, g), St.pages_step([p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h16, Ta.both(St.page_step(p17, rs, g), St.pages_step([p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h17, Ta.both(St.page_step(p18, rs, g), St.pages_step([p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h18, Ta.both(St.page_step(p19, rs, g), St.pages_step([p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h19, Ta.both(St.page_step(p20, rs, g), St.pages_step([p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h20, Ta.both(St.page_step(p21, rs, g), St.pages_step([p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h21, Ta.both(St.page_step(p22, rs, g), St.pages_step([p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h22, Ta.both(St.page_step(p23, rs, g), St.pages_step([p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h23, Ta.both(St.page_step(p24, rs, g), St.pages_step([p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h24, Ta.both(St.page_step(p25, rs, g), St.pages_step([p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h25, Ta.both(St.page_step(p26, rs, g), St.pages_step([p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h26, Ta.both(St.page_step(p27, rs, g), St.pages_step([p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h27, Ta.both(St.page_step(p28, rs, g), St.pages_step([p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h28, Ta.both(St.page_step(p29, rs, g), St.pages_step([p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h29, Ta.both(St.page_step(p30, rs, g), St.pages_step([p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h30, Ta.both(St.page_step(p31, rs, g), St.pages_step([p32, p33, p34, p35, p36, p37, p38, p39], rs, g), h31, Ta.both(St.page_step(p32, rs, g), St.pages_step([p33, p34, p35, p36, p37, p38, p39], rs, g), h32, Ta.both(St.page_step(p33, rs, g), St.pages_step([p34, p35, p36, p37, p38, p39], rs, g), h33, Ta.both(St.page_step(p34, rs, g), St.pages_step([p35, p36, p37, p38, p39], rs, g), h34, Ta.both(St.page_step(p35, rs, g), St.pages_step([p36, p37, p38, p39], rs, g), h35, Ta.both(St.page_step(p36, rs, g), St.pages_step([p37, p38, p39], rs, g), h36, Ta.both(St.page_step(p37, rs, g), St.pages_step([p38, p39], rs, g), h37, Ta.both(St.page_step(p38, rs, g), St.pages_step([p39], rs, g), h38, Ta.both(St.page_step(p39, rs, g), St.pages_step([], rs, g), h39, {==}))))))))))))))))))))))))))))))))))))))))

# An item on it makes the wait at most 12 visits longer.
def slow_step() -> M.Yes(St.pages_step(Tb.slow(), Tb.slow(), 12n)):
  slow_step_all(Tb.slow_0(), Tb.slow_1(), Tb.slow_2(), Tb.slow_3(), Tb.slow_4(), Tb.slow_5(), Tb.slow_6(), Tb.slow_7(), Tb.slow_8(), Tb.slow_9(), Tb.slow_10(), Tb.slow_11(), Tb.slow_12(), Tb.slow_13(), Tb.slow_14(), Tb.slow_15(), Tb.slow_16(), Tb.slow_17(), Tb.slow_18(), Tb.slow_19(), Tb.slow_20(), Tb.slow_21(), Tb.slow_22(), Tb.slow_23(), Tb.slow_24(), Tb.slow_25(), Tb.slow_26(), Tb.slow_27(), Tb.slow_28(), Tb.slow_29(), Tb.slow_30(), Tb.slow_31(), Tb.slow_32(), Tb.slow_33(), Tb.slow_34(), Tb.slow_35(), Tb.slow_36(), Tb.slow_37(), Tb.slow_38(), Tb.slow_39(), Tb.slow(), 12n, {==}, slow_step_0(), slow_step_1(), slow_step_2(), slow_step_3(), slow_step_4(), slow_step_5(), slow_step_6(), slow_step_7(), slow_step_8(), slow_step_9(), slow_step_10(), slow_step_11(), slow_step_12(), slow_step_13(), slow_step_14(), slow_step_15(), slow_step_16(), slow_step_17(), slow_step_18(), slow_step_19(), slow_step_20(), slow_step_21(), slow_step_22(), slow_step_23(), slow_step_24(), slow_step_25(), slow_step_26(), slow_step_27(), slow_step_28(), slow_step_29(), slow_step_30(), slow_step_31(), slow_step_32(), slow_step_33(), slow_step_34(), slow_step_35(), slow_step_36(), slow_step_37(), slow_step_38(), slow_step_39())
