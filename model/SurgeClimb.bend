import Base
import ./Machine.bend as M
import ./PyraSlow.bend as Sl
import ./PyraTable.bend as Ta
import ./SurgeSoft.bend as Sf

# On the conveyor's list of PyraSlow.bend an item that comes makes the belt wait at
# most 12 visits longer, checked row by row.
# Written by explore/surge/gen/gen_soft.py and fill.py.

def slow_0() -> M.Yes(Sf.page_soft(Sl.slow_0(), Sl.slow(), 12n)):
  {==}

def slow_1() -> M.Yes(Sf.page_soft(Sl.slow_1(), Sl.slow(), 12n)):
  {==}

def slow_2() -> M.Yes(Sf.page_soft(Sl.slow_2(), Sl.slow(), 12n)):
  {==}

def slow_3() -> M.Yes(Sf.page_soft(Sl.slow_3(), Sl.slow(), 12n)):
  {==}

def slow_4() -> M.Yes(Sf.page_soft(Sl.slow_4(), Sl.slow(), 12n)):
  {==}

def slow_5() -> M.Yes(Sf.page_soft(Sl.slow_5(), Sl.slow(), 12n)):
  {==}

def slow_6() -> M.Yes(Sf.page_soft(Sl.slow_6(), Sl.slow(), 12n)):
  {==}

def slow_7() -> M.Yes(Sf.page_soft(Sl.slow_7(), Sl.slow(), 12n)):
  {==}

def slow_8() -> M.Yes(Sf.page_soft(Sl.slow_8(), Sl.slow(), 12n)):
  {==}

def slow_9() -> M.Yes(Sf.page_soft(Sl.slow_9(), Sl.slow(), 12n)):
  {==}

def slow_10() -> M.Yes(Sf.page_soft(Sl.slow_10(), Sl.slow(), 12n)):
  {==}

def slow_11() -> M.Yes(Sf.page_soft(Sl.slow_11(), Sl.slow(), 12n)):
  {==}

def slow_12() -> M.Yes(Sf.page_soft(Sl.slow_12(), Sl.slow(), 12n)):
  {==}

def slow_13() -> M.Yes(Sf.page_soft(Sl.slow_13(), Sl.slow(), 12n)):
  {==}

def slow_14() -> M.Yes(Sf.page_soft(Sl.slow_14(), Sl.slow(), 12n)):
  {==}

def slow_15() -> M.Yes(Sf.page_soft(Sl.slow_15(), Sl.slow(), 12n)):
  {==}

def slow_16() -> M.Yes(Sf.page_soft(Sl.slow_16(), Sl.slow(), 12n)):
  {==}

def slow_17() -> M.Yes(Sf.page_soft(Sl.slow_17(), Sl.slow(), 12n)):
  {==}

def slow_18() -> M.Yes(Sf.page_soft(Sl.slow_18(), Sl.slow(), 12n)):
  {==}

def slow_19() -> M.Yes(Sf.page_soft(Sl.slow_19(), Sl.slow(), 12n)):
  {==}

def slow_20() -> M.Yes(Sf.page_soft(Sl.slow_20(), Sl.slow(), 12n)):
  {==}

def slow_21() -> M.Yes(Sf.page_soft(Sl.slow_21(), Sl.slow(), 12n)):
  {==}

def slow_22() -> M.Yes(Sf.page_soft(Sl.slow_22(), Sl.slow(), 12n)):
  {==}

def slow_23() -> M.Yes(Sf.page_soft(Sl.slow_23(), Sl.slow(), 12n)):
  {==}

def slow_24() -> M.Yes(Sf.page_soft(Sl.slow_24(), Sl.slow(), 12n)):
  {==}

def slow_25() -> M.Yes(Sf.page_soft(Sl.slow_25(), Sl.slow(), 12n)):
  {==}

def slow_26() -> M.Yes(Sf.page_soft(Sl.slow_26(), Sl.slow(), 12n)):
  {==}

def slow_27() -> M.Yes(Sf.page_soft(Sl.slow_27(), Sl.slow(), 12n)):
  {==}

def slow_28() -> M.Yes(Sf.page_soft(Sl.slow_28(), Sl.slow(), 12n)):
  {==}

def slow_29() -> M.Yes(Sf.page_soft(Sl.slow_29(), Sl.slow(), 12n)):
  {==}

def slow_30() -> M.Yes(Sf.page_soft(Sl.slow_30(), Sl.slow(), 12n)):
  {==}

def slow_31() -> M.Yes(Sf.page_soft(Sl.slow_31(), Sl.slow(), 12n)):
  {==}

def slow_32() -> M.Yes(Sf.page_soft(Sl.slow_32(), Sl.slow(), 12n)):
  {==}

def slow_33() -> M.Yes(Sf.page_soft(Sl.slow_33(), Sl.slow(), 12n)):
  {==}

def slow_34() -> M.Yes(Sf.page_soft(Sl.slow_34(), Sl.slow(), 12n)):
  {==}

def slow_35() -> M.Yes(Sf.page_soft(Sl.slow_35(), Sl.slow(), 12n)):
  {==}

def slow_36() -> M.Yes(Sf.page_soft(Sl.slow_36(), Sl.slow(), 12n)):
  {==}

def slow_37() -> M.Yes(Sf.page_soft(Sl.slow_37(), Sl.slow(), 12n)):
  {==}

def slow_38() -> M.Yes(Sf.page_soft(Sl.slow_38(), Sl.slow(), 12n)):
  {==}

def slow_39() -> M.Yes(Sf.page_soft(Sl.slow_39(), Sl.slow(), 12n)):
  {==}

def slow_all(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +p10: Ta.Page, +p11: Ta.Page, +p12: Ta.Page, +p13: Ta.Page, +p14: Ta.Page, +p15: Ta.Page, +p16: Ta.Page, +p17: Ta.Page, +p18: Ta.Page, +p19: Ta.Page, +p20: Ta.Page, +p21: Ta.Page, +p22: Ta.Page, +p23: Ta.Page, +p24: Ta.Page, +p25: Ta.Page, +p26: Ta.Page, +p27: Ta.Page, +p28: Ta.Page, +p29: Ta.Page, +p30: Ta.Page, +p31: Ta.Page, +p32: Ta.Page, +p33: Ta.Page, +p34: Ta.Page, +p35: Ta.Page, +p36: Ta.Page, +p37: Ta.Page, +p38: Ta.Page, +p39: Ta.Page, +rs: +List<Ta.Page>, +step: Nat, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39] == rs : +List<Ta.Page>}, +h0: M.Yes(Sf.page_soft(p0, rs, step)), +h1: M.Yes(Sf.page_soft(p1, rs, step)), +h2: M.Yes(Sf.page_soft(p2, rs, step)), +h3: M.Yes(Sf.page_soft(p3, rs, step)), +h4: M.Yes(Sf.page_soft(p4, rs, step)), +h5: M.Yes(Sf.page_soft(p5, rs, step)), +h6: M.Yes(Sf.page_soft(p6, rs, step)), +h7: M.Yes(Sf.page_soft(p7, rs, step)), +h8: M.Yes(Sf.page_soft(p8, rs, step)), +h9: M.Yes(Sf.page_soft(p9, rs, step)), +h10: M.Yes(Sf.page_soft(p10, rs, step)), +h11: M.Yes(Sf.page_soft(p11, rs, step)), +h12: M.Yes(Sf.page_soft(p12, rs, step)), +h13: M.Yes(Sf.page_soft(p13, rs, step)), +h14: M.Yes(Sf.page_soft(p14, rs, step)), +h15: M.Yes(Sf.page_soft(p15, rs, step)), +h16: M.Yes(Sf.page_soft(p16, rs, step)), +h17: M.Yes(Sf.page_soft(p17, rs, step)), +h18: M.Yes(Sf.page_soft(p18, rs, step)), +h19: M.Yes(Sf.page_soft(p19, rs, step)), +h20: M.Yes(Sf.page_soft(p20, rs, step)), +h21: M.Yes(Sf.page_soft(p21, rs, step)), +h22: M.Yes(Sf.page_soft(p22, rs, step)), +h23: M.Yes(Sf.page_soft(p23, rs, step)), +h24: M.Yes(Sf.page_soft(p24, rs, step)), +h25: M.Yes(Sf.page_soft(p25, rs, step)), +h26: M.Yes(Sf.page_soft(p26, rs, step)), +h27: M.Yes(Sf.page_soft(p27, rs, step)), +h28: M.Yes(Sf.page_soft(p28, rs, step)), +h29: M.Yes(Sf.page_soft(p29, rs, step)), +h30: M.Yes(Sf.page_soft(p30, rs, step)), +h31: M.Yes(Sf.page_soft(p31, rs, step)), +h32: M.Yes(Sf.page_soft(p32, rs, step)), +h33: M.Yes(Sf.page_soft(p33, rs, step)), +h34: M.Yes(Sf.page_soft(p34, rs, step)), +h35: M.Yes(Sf.page_soft(p35, rs, step)), +h36: M.Yes(Sf.page_soft(p36, rs, step)), +h37: M.Yes(Sf.page_soft(p37, rs, step)), +h38: M.Yes(Sf.page_soft(p38, rs, step)), +h39: M.Yes(Sf.page_soft(p39, rs, step))) -> M.Yes(Sf.pages_soft(rs, rs, step)):
  %e : M.Yes(Sf.pages_soft(_, rs, step))
  Ta.both(Sf.page_soft(p0, rs, step), Sf.pages_soft([p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h0, Ta.both(Sf.page_soft(p1, rs, step), Sf.pages_soft([p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h1, Ta.both(Sf.page_soft(p2, rs, step), Sf.pages_soft([p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h2, Ta.both(Sf.page_soft(p3, rs, step), Sf.pages_soft([p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h3, Ta.both(Sf.page_soft(p4, rs, step), Sf.pages_soft([p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h4, Ta.both(Sf.page_soft(p5, rs, step), Sf.pages_soft([p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h5, Ta.both(Sf.page_soft(p6, rs, step), Sf.pages_soft([p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h6, Ta.both(Sf.page_soft(p7, rs, step), Sf.pages_soft([p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h7, Ta.both(Sf.page_soft(p8, rs, step), Sf.pages_soft([p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h8, Ta.both(Sf.page_soft(p9, rs, step), Sf.pages_soft([p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h9, Ta.both(Sf.page_soft(p10, rs, step), Sf.pages_soft([p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h10, Ta.both(Sf.page_soft(p11, rs, step), Sf.pages_soft([p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h11, Ta.both(Sf.page_soft(p12, rs, step), Sf.pages_soft([p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h12, Ta.both(Sf.page_soft(p13, rs, step), Sf.pages_soft([p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h13, Ta.both(Sf.page_soft(p14, rs, step), Sf.pages_soft([p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h14, Ta.both(Sf.page_soft(p15, rs, step), Sf.pages_soft([p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h15, Ta.both(Sf.page_soft(p16, rs, step), Sf.pages_soft([p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h16, Ta.both(Sf.page_soft(p17, rs, step), Sf.pages_soft([p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h17, Ta.both(Sf.page_soft(p18, rs, step), Sf.pages_soft([p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h18, Ta.both(Sf.page_soft(p19, rs, step), Sf.pages_soft([p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h19, Ta.both(Sf.page_soft(p20, rs, step), Sf.pages_soft([p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h20, Ta.both(Sf.page_soft(p21, rs, step), Sf.pages_soft([p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h21, Ta.both(Sf.page_soft(p22, rs, step), Sf.pages_soft([p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h22, Ta.both(Sf.page_soft(p23, rs, step), Sf.pages_soft([p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h23, Ta.both(Sf.page_soft(p24, rs, step), Sf.pages_soft([p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h24, Ta.both(Sf.page_soft(p25, rs, step), Sf.pages_soft([p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h25, Ta.both(Sf.page_soft(p26, rs, step), Sf.pages_soft([p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h26, Ta.both(Sf.page_soft(p27, rs, step), Sf.pages_soft([p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h27, Ta.both(Sf.page_soft(p28, rs, step), Sf.pages_soft([p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h28, Ta.both(Sf.page_soft(p29, rs, step), Sf.pages_soft([p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h29, Ta.both(Sf.page_soft(p30, rs, step), Sf.pages_soft([p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h30, Ta.both(Sf.page_soft(p31, rs, step), Sf.pages_soft([p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h31, Ta.both(Sf.page_soft(p32, rs, step), Sf.pages_soft([p33, p34, p35, p36, p37, p38, p39], rs, step), h32, Ta.both(Sf.page_soft(p33, rs, step), Sf.pages_soft([p34, p35, p36, p37, p38, p39], rs, step), h33, Ta.both(Sf.page_soft(p34, rs, step), Sf.pages_soft([p35, p36, p37, p38, p39], rs, step), h34, Ta.both(Sf.page_soft(p35, rs, step), Sf.pages_soft([p36, p37, p38, p39], rs, step), h35, Ta.both(Sf.page_soft(p36, rs, step), Sf.pages_soft([p37, p38, p39], rs, step), h36, Ta.both(Sf.page_soft(p37, rs, step), Sf.pages_soft([p38, p39], rs, step), h37, Ta.both(Sf.page_soft(p38, rs, step), Sf.pages_soft([p39], rs, step), h38, Ta.both(Sf.page_soft(p39, rs, step), Sf.pages_soft([], rs, step), h39, {==}))))))))))))))))))))))))))))))))))))))))

def slow_soft() -> M.Yes(Sf.pages_soft(Sl.slow(), Sl.slow(), 12n)):
  slow_all(Sl.slow_0(), Sl.slow_1(), Sl.slow_2(), Sl.slow_3(), Sl.slow_4(), Sl.slow_5(), Sl.slow_6(), Sl.slow_7(), Sl.slow_8(), Sl.slow_9(), Sl.slow_10(), Sl.slow_11(), Sl.slow_12(), Sl.slow_13(), Sl.slow_14(), Sl.slow_15(), Sl.slow_16(), Sl.slow_17(), Sl.slow_18(), Sl.slow_19(), Sl.slow_20(), Sl.slow_21(), Sl.slow_22(), Sl.slow_23(), Sl.slow_24(), Sl.slow_25(), Sl.slow_26(), Sl.slow_27(), Sl.slow_28(), Sl.slow_29(), Sl.slow_30(), Sl.slow_31(), Sl.slow_32(), Sl.slow_33(), Sl.slow_34(), Sl.slow_35(), Sl.slow_36(), Sl.slow_37(), Sl.slow_38(), Sl.slow_39(), Sl.slow(), 12n, {==}, slow_0(), slow_1(), slow_2(), slow_3(), slow_4(), slow_5(), slow_6(), slow_7(), slow_8(), slow_9(), slow_10(), slow_11(), slow_12(), slow_13(), slow_14(), slow_15(), slow_16(), slow_17(), slow_18(), slow_19(), slow_20(), slow_21(), slow_22(), slow_23(), slow_24(), slow_25(), slow_26(), slow_27(), slow_28(), slow_29(), slow_30(), slow_31(), slow_32(), slow_33(), slow_34(), slow_35(), slow_36(), slow_37(), slow_38(), slow_39())
