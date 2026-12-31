import Base
import ./Machine.bend as M
import ./PyraBelt.bend as Tb
import ./PyraTable.bend as Ta
import ./WeaverStep.bend as St

# The check of WeaverStep.bend for the states of a titanium conveyor in front of a print.
# Written by explore/phase/gen_step_tables.py.

def ins_step_0() -> M.Yes(St.page_step(Tb.ins_0(), Tb.ins(), 5n)):
  {==}

def ins_step_1() -> M.Yes(St.page_step(Tb.ins_1(), Tb.ins(), 5n)):
  {==}

def ins_step_2() -> M.Yes(St.page_step(Tb.ins_2(), Tb.ins(), 5n)):
  {==}

def ins_step_3() -> M.Yes(St.page_step(Tb.ins_3(), Tb.ins(), 5n)):
  {==}

def ins_step_4() -> M.Yes(St.page_step(Tb.ins_4(), Tb.ins(), 5n)):
  {==}

def ins_step_5() -> M.Yes(St.page_step(Tb.ins_5(), Tb.ins(), 5n)):
  {==}

def ins_step_6() -> M.Yes(St.page_step(Tb.ins_6(), Tb.ins(), 5n)):
  {==}

def ins_step_7() -> M.Yes(St.page_step(Tb.ins_7(), Tb.ins(), 5n)):
  {==}

def ins_step_8() -> M.Yes(St.page_step(Tb.ins_8(), Tb.ins(), 5n)):
  {==}

def ins_step_9() -> M.Yes(St.page_step(Tb.ins_9(), Tb.ins(), 5n)):
  {==}

def ins_step_all(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +rs: +List<Ta.Page>, +g: Nat, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == rs : +List<Ta.Page>}, +h0: M.Yes(St.page_step(p0, rs, g)), +h1: M.Yes(St.page_step(p1, rs, g)), +h2: M.Yes(St.page_step(p2, rs, g)), +h3: M.Yes(St.page_step(p3, rs, g)), +h4: M.Yes(St.page_step(p4, rs, g)), +h5: M.Yes(St.page_step(p5, rs, g)), +h6: M.Yes(St.page_step(p6, rs, g)), +h7: M.Yes(St.page_step(p7, rs, g)), +h8: M.Yes(St.page_step(p8, rs, g)), +h9: M.Yes(St.page_step(p9, rs, g))) -> M.Yes(St.pages_step(rs, rs, g)):
  %e : M.Yes(St.pages_step(_, rs, g))
  Ta.both(St.page_step(p0, rs, g), St.pages_step([p1, p2, p3, p4, p5, p6, p7, p8, p9], rs, g), h0, Ta.both(St.page_step(p1, rs, g), St.pages_step([p2, p3, p4, p5, p6, p7, p8, p9], rs, g), h1, Ta.both(St.page_step(p2, rs, g), St.pages_step([p3, p4, p5, p6, p7, p8, p9], rs, g), h2, Ta.both(St.page_step(p3, rs, g), St.pages_step([p4, p5, p6, p7, p8, p9], rs, g), h3, Ta.both(St.page_step(p4, rs, g), St.pages_step([p5, p6, p7, p8, p9], rs, g), h4, Ta.both(St.page_step(p5, rs, g), St.pages_step([p6, p7, p8, p9], rs, g), h5, Ta.both(St.page_step(p6, rs, g), St.pages_step([p7, p8, p9], rs, g), h6, Ta.both(St.page_step(p7, rs, g), St.pages_step([p8, p9], rs, g), h7, Ta.both(St.page_step(p8, rs, g), St.pages_step([p9], rs, g), h8, Ta.both(St.page_step(p9, rs, g), St.pages_step([], rs, g), h9, {==}))))))))))

# An item on it makes the wait at most 5 visits longer.
def ins_step() -> M.Yes(St.pages_step(Tb.ins(), Tb.ins(), 5n)):
  ins_step_all(Tb.ins_0(), Tb.ins_1(), Tb.ins_2(), Tb.ins_3(), Tb.ins_4(), Tb.ins_5(), Tb.ins_6(), Tb.ins_7(), Tb.ins_8(), Tb.ins_9(), Tb.ins(), 5n, {==}, ins_step_0(), ins_step_1(), ins_step_2(), ins_step_3(), ins_step_4(), ins_step_5(), ins_step_6(), ins_step_7(), ins_step_8(), ins_step_9())
