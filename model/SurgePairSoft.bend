import Base
import ./Machine.bend as M
import ./PyraBelt.bend as Bt
import ./PyraTable.bend as Ta
import ./SurgeSoft.bend as Sf

# On the titanium conveyor's list of PyraBelt.bend an item that comes makes the belt
# wait at most 5 visits longer, checked page by page.
# Written by explore/surge/gen/gen_pairsoft.py.

def ins_0() -> M.Yes(Sf.page_soft(Bt.ins_0(), Bt.ins(), 5n)):
  {==}

def ins_1() -> M.Yes(Sf.page_soft(Bt.ins_1(), Bt.ins(), 5n)):
  {==}

def ins_2() -> M.Yes(Sf.page_soft(Bt.ins_2(), Bt.ins(), 5n)):
  {==}

def ins_3() -> M.Yes(Sf.page_soft(Bt.ins_3(), Bt.ins(), 5n)):
  {==}

def ins_4() -> M.Yes(Sf.page_soft(Bt.ins_4(), Bt.ins(), 5n)):
  {==}

def ins_5() -> M.Yes(Sf.page_soft(Bt.ins_5(), Bt.ins(), 5n)):
  {==}

def ins_6() -> M.Yes(Sf.page_soft(Bt.ins_6(), Bt.ins(), 5n)):
  {==}

def ins_7() -> M.Yes(Sf.page_soft(Bt.ins_7(), Bt.ins(), 5n)):
  {==}

def ins_8() -> M.Yes(Sf.page_soft(Bt.ins_8(), Bt.ins(), 5n)):
  {==}

def ins_9() -> M.Yes(Sf.page_soft(Bt.ins_9(), Bt.ins(), 5n)):
  {==}

def ins_all(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +rs: +List<Ta.Page>, +step: Nat, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == rs : +List<Ta.Page>}, +h0: M.Yes(Sf.page_soft(p0, rs, step)), +h1: M.Yes(Sf.page_soft(p1, rs, step)), +h2: M.Yes(Sf.page_soft(p2, rs, step)), +h3: M.Yes(Sf.page_soft(p3, rs, step)), +h4: M.Yes(Sf.page_soft(p4, rs, step)), +h5: M.Yes(Sf.page_soft(p5, rs, step)), +h6: M.Yes(Sf.page_soft(p6, rs, step)), +h7: M.Yes(Sf.page_soft(p7, rs, step)), +h8: M.Yes(Sf.page_soft(p8, rs, step)), +h9: M.Yes(Sf.page_soft(p9, rs, step))) -> M.Yes(Sf.pages_soft(rs, rs, step)):
  %e : M.Yes(Sf.pages_soft(_, rs, step))
  Ta.both(Sf.page_soft(p0, rs, step), Sf.pages_soft([p1, p2, p3, p4, p5, p6, p7, p8, p9], rs, step), h0, Ta.both(Sf.page_soft(p1, rs, step), Sf.pages_soft([p2, p3, p4, p5, p6, p7, p8, p9], rs, step), h1, Ta.both(Sf.page_soft(p2, rs, step), Sf.pages_soft([p3, p4, p5, p6, p7, p8, p9], rs, step), h2, Ta.both(Sf.page_soft(p3, rs, step), Sf.pages_soft([p4, p5, p6, p7, p8, p9], rs, step), h3, Ta.both(Sf.page_soft(p4, rs, step), Sf.pages_soft([p5, p6, p7, p8, p9], rs, step), h4, Ta.both(Sf.page_soft(p5, rs, step), Sf.pages_soft([p6, p7, p8, p9], rs, step), h5, Ta.both(Sf.page_soft(p6, rs, step), Sf.pages_soft([p7, p8, p9], rs, step), h6, Ta.both(Sf.page_soft(p7, rs, step), Sf.pages_soft([p8, p9], rs, step), h7, Ta.both(Sf.page_soft(p8, rs, step), Sf.pages_soft([p9], rs, step), h8, Ta.both(Sf.page_soft(p9, rs, step), Sf.pages_soft([], rs, step), h9, {==}))))))))))

def ins_soft() -> M.Yes(Sf.pages_soft(Bt.ins(), Bt.ins(), 5n)):
  ins_all(Bt.ins_0(), Bt.ins_1(), Bt.ins_2(), Bt.ins_3(), Bt.ins_4(), Bt.ins_5(), Bt.ins_6(), Bt.ins_7(), Bt.ins_8(), Bt.ins_9(), Bt.ins(), 5n, {==}, ins_0(), ins_1(), ins_2(), ins_3(), ins_4(), ins_5(), ins_6(), ins_7(), ins_8(), ins_9())
