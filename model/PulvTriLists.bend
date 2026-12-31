import Base
import ./Machine.bend as M
import ./PulvTriFront.bend as Fr
import ./PyraBelt.bend as Be
import ./PyraTable.bend as Ta

# PulvTriFront for the titanium belt: every state it can be in is in the list of PyraBelt.
# Written by explore/pulver/proof/trilists.py and pre.py.

def join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +sp: U32, +h: M.Yes(Fr.all_lead(xs, sp)), +i: M.Yes(Fr.all_lead(ys, sp))) -> M.Yes(Fr.all_lead(List.append(&2, Ta.Row, xs, ys), sp)):
  match xs:
    case Nil{}:
      i
    case Con{+r, +t}:
      Ta.both(Fr.leads(r, sp), Fr.all_lead(List.append(&2, Ta.Row, t, ys), sp), M.left(Fr.leads(r, sp), Fr.all_lead(t, sp), h), join(t, ys, sp, M.right(Fr.leads(r, sp), Fr.all_lead(t, sp), h), i))

def ok_0_0() -> M.Yes(Fr.all_lead(Be.ins_0_0(), 43003360)):
  {==}

def ok_0_1() -> M.Yes(Fr.all_lead(Be.ins_0_1(), 43003360)):
  {==}

def ok_0_2() -> M.Yes(Fr.all_lead(Be.ins_0_2(), 43003360)):
  {==}

def ok_0_3() -> M.Yes(Fr.all_lead(Be.ins_0_3(), 43003360)):
  {==}

def ok_0_4() -> M.Yes(Fr.all_lead(Be.ins_0_4(), 43003360)):
  {==}

def ok_0() -> M.Yes(Fr.page_leads(Be.ins_0(), 43003360)):
  join(Be.ins_0_0(), List.append(&2, Ta.Row, Be.ins_0_1(), List.append(&2, Ta.Row, Be.ins_0_2(), List.append(&2, Ta.Row, Be.ins_0_3(), Be.ins_0_4()))), 43003360, ok_0_0(), join(Be.ins_0_1(), List.append(&2, Ta.Row, Be.ins_0_2(), List.append(&2, Ta.Row, Be.ins_0_3(), Be.ins_0_4())), 43003360, ok_0_1(), join(Be.ins_0_2(), List.append(&2, Ta.Row, Be.ins_0_3(), Be.ins_0_4()), 43003360, ok_0_2(), join(Be.ins_0_3(), Be.ins_0_4(), 43003360, ok_0_3(), ok_0_4()))))

def ok_1_0() -> M.Yes(Fr.all_lead(Be.ins_1_0(), 43003360)):
  {==}

def ok_1_1() -> M.Yes(Fr.all_lead(Be.ins_1_1(), 43003360)):
  {==}

def ok_1_2() -> M.Yes(Fr.all_lead(Be.ins_1_2(), 43003360)):
  {==}

def ok_1_3() -> M.Yes(Fr.all_lead(Be.ins_1_3(), 43003360)):
  {==}

def ok_1_4() -> M.Yes(Fr.all_lead(Be.ins_1_4(), 43003360)):
  {==}

def ok_1() -> M.Yes(Fr.page_leads(Be.ins_1(), 43003360)):
  join(Be.ins_1_0(), List.append(&2, Ta.Row, Be.ins_1_1(), List.append(&2, Ta.Row, Be.ins_1_2(), List.append(&2, Ta.Row, Be.ins_1_3(), Be.ins_1_4()))), 43003360, ok_1_0(), join(Be.ins_1_1(), List.append(&2, Ta.Row, Be.ins_1_2(), List.append(&2, Ta.Row, Be.ins_1_3(), Be.ins_1_4())), 43003360, ok_1_1(), join(Be.ins_1_2(), List.append(&2, Ta.Row, Be.ins_1_3(), Be.ins_1_4()), 43003360, ok_1_2(), join(Be.ins_1_3(), Be.ins_1_4(), 43003360, ok_1_3(), ok_1_4()))))

def ok_2_0() -> M.Yes(Fr.all_lead(Be.ins_2_0(), 43003360)):
  {==}

def ok_2_1() -> M.Yes(Fr.all_lead(Be.ins_2_1(), 43003360)):
  {==}

def ok_2_2() -> M.Yes(Fr.all_lead(Be.ins_2_2(), 43003360)):
  {==}

def ok_2_3() -> M.Yes(Fr.all_lead(Be.ins_2_3(), 43003360)):
  {==}

def ok_2_4() -> M.Yes(Fr.all_lead(Be.ins_2_4(), 43003360)):
  {==}

def ok_2() -> M.Yes(Fr.page_leads(Be.ins_2(), 43003360)):
  join(Be.ins_2_0(), List.append(&2, Ta.Row, Be.ins_2_1(), List.append(&2, Ta.Row, Be.ins_2_2(), List.append(&2, Ta.Row, Be.ins_2_3(), Be.ins_2_4()))), 43003360, ok_2_0(), join(Be.ins_2_1(), List.append(&2, Ta.Row, Be.ins_2_2(), List.append(&2, Ta.Row, Be.ins_2_3(), Be.ins_2_4())), 43003360, ok_2_1(), join(Be.ins_2_2(), List.append(&2, Ta.Row, Be.ins_2_3(), Be.ins_2_4()), 43003360, ok_2_2(), join(Be.ins_2_3(), Be.ins_2_4(), 43003360, ok_2_3(), ok_2_4()))))

def ok_3_0() -> M.Yes(Fr.all_lead(Be.ins_3_0(), 43003360)):
  {==}

def ok_3_1() -> M.Yes(Fr.all_lead(Be.ins_3_1(), 43003360)):
  {==}

def ok_3_2() -> M.Yes(Fr.all_lead(Be.ins_3_2(), 43003360)):
  {==}

def ok_3_3() -> M.Yes(Fr.all_lead(Be.ins_3_3(), 43003360)):
  {==}

def ok_3_4() -> M.Yes(Fr.all_lead(Be.ins_3_4(), 43003360)):
  {==}

def ok_3() -> M.Yes(Fr.page_leads(Be.ins_3(), 43003360)):
  join(Be.ins_3_0(), List.append(&2, Ta.Row, Be.ins_3_1(), List.append(&2, Ta.Row, Be.ins_3_2(), List.append(&2, Ta.Row, Be.ins_3_3(), Be.ins_3_4()))), 43003360, ok_3_0(), join(Be.ins_3_1(), List.append(&2, Ta.Row, Be.ins_3_2(), List.append(&2, Ta.Row, Be.ins_3_3(), Be.ins_3_4())), 43003360, ok_3_1(), join(Be.ins_3_2(), List.append(&2, Ta.Row, Be.ins_3_3(), Be.ins_3_4()), 43003360, ok_3_2(), join(Be.ins_3_3(), Be.ins_3_4(), 43003360, ok_3_3(), ok_3_4()))))

def ok_4_0() -> M.Yes(Fr.all_lead(Be.ins_4_0(), 43003360)):
  {==}

def ok_4_1() -> M.Yes(Fr.all_lead(Be.ins_4_1(), 43003360)):
  {==}

def ok_4_2() -> M.Yes(Fr.all_lead(Be.ins_4_2(), 43003360)):
  {==}

def ok_4_3() -> M.Yes(Fr.all_lead(Be.ins_4_3(), 43003360)):
  {==}

def ok_4_4() -> M.Yes(Fr.all_lead(Be.ins_4_4(), 43003360)):
  {==}

def ok_4() -> M.Yes(Fr.page_leads(Be.ins_4(), 43003360)):
  join(Be.ins_4_0(), List.append(&2, Ta.Row, Be.ins_4_1(), List.append(&2, Ta.Row, Be.ins_4_2(), List.append(&2, Ta.Row, Be.ins_4_3(), Be.ins_4_4()))), 43003360, ok_4_0(), join(Be.ins_4_1(), List.append(&2, Ta.Row, Be.ins_4_2(), List.append(&2, Ta.Row, Be.ins_4_3(), Be.ins_4_4())), 43003360, ok_4_1(), join(Be.ins_4_2(), List.append(&2, Ta.Row, Be.ins_4_3(), Be.ins_4_4()), 43003360, ok_4_2(), join(Be.ins_4_3(), Be.ins_4_4(), 43003360, ok_4_3(), ok_4_4()))))

def ok_5_0() -> M.Yes(Fr.all_lead(Be.ins_5_0(), 43003360)):
  {==}

def ok_5_1() -> M.Yes(Fr.all_lead(Be.ins_5_1(), 43003360)):
  {==}

def ok_5_2() -> M.Yes(Fr.all_lead(Be.ins_5_2(), 43003360)):
  {==}

def ok_5_3() -> M.Yes(Fr.all_lead(Be.ins_5_3(), 43003360)):
  {==}

def ok_5_4() -> M.Yes(Fr.all_lead(Be.ins_5_4(), 43003360)):
  {==}

def ok_5() -> M.Yes(Fr.page_leads(Be.ins_5(), 43003360)):
  join(Be.ins_5_0(), List.append(&2, Ta.Row, Be.ins_5_1(), List.append(&2, Ta.Row, Be.ins_5_2(), List.append(&2, Ta.Row, Be.ins_5_3(), Be.ins_5_4()))), 43003360, ok_5_0(), join(Be.ins_5_1(), List.append(&2, Ta.Row, Be.ins_5_2(), List.append(&2, Ta.Row, Be.ins_5_3(), Be.ins_5_4())), 43003360, ok_5_1(), join(Be.ins_5_2(), List.append(&2, Ta.Row, Be.ins_5_3(), Be.ins_5_4()), 43003360, ok_5_2(), join(Be.ins_5_3(), Be.ins_5_4(), 43003360, ok_5_3(), ok_5_4()))))

def ok_6_0() -> M.Yes(Fr.all_lead(Be.ins_6_0(), 43003360)):
  {==}

def ok_6_1() -> M.Yes(Fr.all_lead(Be.ins_6_1(), 43003360)):
  {==}

def ok_6_2() -> M.Yes(Fr.all_lead(Be.ins_6_2(), 43003360)):
  {==}

def ok_6_3() -> M.Yes(Fr.all_lead(Be.ins_6_3(), 43003360)):
  {==}

def ok_6_4() -> M.Yes(Fr.all_lead(Be.ins_6_4(), 43003360)):
  {==}

def ok_6() -> M.Yes(Fr.page_leads(Be.ins_6(), 43003360)):
  join(Be.ins_6_0(), List.append(&2, Ta.Row, Be.ins_6_1(), List.append(&2, Ta.Row, Be.ins_6_2(), List.append(&2, Ta.Row, Be.ins_6_3(), Be.ins_6_4()))), 43003360, ok_6_0(), join(Be.ins_6_1(), List.append(&2, Ta.Row, Be.ins_6_2(), List.append(&2, Ta.Row, Be.ins_6_3(), Be.ins_6_4())), 43003360, ok_6_1(), join(Be.ins_6_2(), List.append(&2, Ta.Row, Be.ins_6_3(), Be.ins_6_4()), 43003360, ok_6_2(), join(Be.ins_6_3(), Be.ins_6_4(), 43003360, ok_6_3(), ok_6_4()))))

def ok_7_0() -> M.Yes(Fr.all_lead(Be.ins_7_0(), 43003360)):
  {==}

def ok_7_1() -> M.Yes(Fr.all_lead(Be.ins_7_1(), 43003360)):
  {==}

def ok_7_2() -> M.Yes(Fr.all_lead(Be.ins_7_2(), 43003360)):
  {==}

def ok_7_3() -> M.Yes(Fr.all_lead(Be.ins_7_3(), 43003360)):
  {==}

def ok_7_4() -> M.Yes(Fr.all_lead(Be.ins_7_4(), 43003360)):
  {==}

def ok_7() -> M.Yes(Fr.page_leads(Be.ins_7(), 43003360)):
  join(Be.ins_7_0(), List.append(&2, Ta.Row, Be.ins_7_1(), List.append(&2, Ta.Row, Be.ins_7_2(), List.append(&2, Ta.Row, Be.ins_7_3(), Be.ins_7_4()))), 43003360, ok_7_0(), join(Be.ins_7_1(), List.append(&2, Ta.Row, Be.ins_7_2(), List.append(&2, Ta.Row, Be.ins_7_3(), Be.ins_7_4())), 43003360, ok_7_1(), join(Be.ins_7_2(), List.append(&2, Ta.Row, Be.ins_7_3(), Be.ins_7_4()), 43003360, ok_7_2(), join(Be.ins_7_3(), Be.ins_7_4(), 43003360, ok_7_3(), ok_7_4()))))

def ok_8_0() -> M.Yes(Fr.all_lead(Be.ins_8_0(), 43003360)):
  {==}

def ok_8_1() -> M.Yes(Fr.all_lead(Be.ins_8_1(), 43003360)):
  {==}

def ok_8_2() -> M.Yes(Fr.all_lead(Be.ins_8_2(), 43003360)):
  {==}

def ok_8_3() -> M.Yes(Fr.all_lead(Be.ins_8_3(), 43003360)):
  {==}

def ok_8_4() -> M.Yes(Fr.all_lead(Be.ins_8_4(), 43003360)):
  {==}

def ok_8() -> M.Yes(Fr.page_leads(Be.ins_8(), 43003360)):
  join(Be.ins_8_0(), List.append(&2, Ta.Row, Be.ins_8_1(), List.append(&2, Ta.Row, Be.ins_8_2(), List.append(&2, Ta.Row, Be.ins_8_3(), Be.ins_8_4()))), 43003360, ok_8_0(), join(Be.ins_8_1(), List.append(&2, Ta.Row, Be.ins_8_2(), List.append(&2, Ta.Row, Be.ins_8_3(), Be.ins_8_4())), 43003360, ok_8_1(), join(Be.ins_8_2(), List.append(&2, Ta.Row, Be.ins_8_3(), Be.ins_8_4()), 43003360, ok_8_2(), join(Be.ins_8_3(), Be.ins_8_4(), 43003360, ok_8_3(), ok_8_4()))))

def ok_9_0() -> M.Yes(Fr.all_lead(Be.ins_9_0(), 43003360)):
  {==}

def ok_9_1() -> M.Yes(Fr.all_lead(Be.ins_9_1(), 43003360)):
  {==}

def ok_9_2() -> M.Yes(Fr.all_lead(Be.ins_9_2(), 43003360)):
  {==}

def ok_9() -> M.Yes(Fr.page_leads(Be.ins_9(), 43003360)):
  join(Be.ins_9_0(), List.append(&2, Ta.Row, Be.ins_9_1(), Be.ins_9_2()), 43003360, ok_9_0(), join(Be.ins_9_1(), Be.ins_9_2(), 43003360, ok_9_1(), ok_9_2()))

def all(+rs: +List<Ta.Page>, +sp: U32, +p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == rs : +List<Ta.Page>}, +h0: M.Yes(Fr.page_leads(p0, sp)), +h1: M.Yes(Fr.page_leads(p1, sp)), +h2: M.Yes(Fr.page_leads(p2, sp)), +h3: M.Yes(Fr.page_leads(p3, sp)), +h4: M.Yes(Fr.page_leads(p4, sp)), +h5: M.Yes(Fr.page_leads(p5, sp)), +h6: M.Yes(Fr.page_leads(p6, sp)), +h7: M.Yes(Fr.page_leads(p7, sp)), +h8: M.Yes(Fr.page_leads(p8, sp)), +h9: M.Yes(Fr.page_leads(p9, sp))) -> M.Yes(Fr.book_leads(rs, sp)):
  %e : M.Yes(Fr.book_leads(_, sp))
  Ta.both(Fr.page_leads(p0, sp), Fr.book_leads([p1, p2, p3, p4, p5, p6, p7, p8, p9], sp), h0, Ta.both(Fr.page_leads(p1, sp), Fr.book_leads([p2, p3, p4, p5, p6, p7, p8, p9], sp), h1, Ta.both(Fr.page_leads(p2, sp), Fr.book_leads([p3, p4, p5, p6, p7, p8, p9], sp), h2, Ta.both(Fr.page_leads(p3, sp), Fr.book_leads([p4, p5, p6, p7, p8, p9], sp), h3, Ta.both(Fr.page_leads(p4, sp), Fr.book_leads([p5, p6, p7, p8, p9], sp), h4, Ta.both(Fr.page_leads(p5, sp), Fr.book_leads([p6, p7, p8, p9], sp), h5, Ta.both(Fr.page_leads(p6, sp), Fr.book_leads([p7, p8, p9], sp), h6, Ta.both(Fr.page_leads(p7, sp), Fr.book_leads([p8, p9], sp), h7, Ta.both(Fr.page_leads(p8, sp), Fr.book_leads([p9], sp), h8, Ta.both(Fr.page_leads(p9, sp), Fr.book_leads([], sp), h9, {==}))))))))))

def fast_leads() -> M.Yes(Fr.book_leads(Be.ins(), 43003360)):
  all(Be.ins(), 43003360, Be.ins_0(), Be.ins_1(), Be.ins_2(), Be.ins_3(), Be.ins_4(), Be.ins_5(), Be.ins_6(), Be.ins_7(), Be.ins_8(), Be.ins_9(), {==}, ok_0(), ok_1(), ok_2(), ok_3(), ok_4(), ok_5(), ok_6(), ok_7(), ok_8(), ok_9())
