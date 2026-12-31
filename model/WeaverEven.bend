import Base
import ./Machine.bend as M
import ./PyraBelt.bend as Tb
import ./PyraTable.bend as Ta
import ./WeaverOne.bend as On
import ./WeaverPace.bend as Pc

# The rows of the quick table keep to the pace of WeaverPace.bend. The check is cut into pages and pieces, so the kernel
# has enough steps. Written by explore/phase/gen_even.py.

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +sp: U32, +a: M.Yes(Pc.rows_pace(xs, sp)), +b: M.Yes(Pc.rows_pace(ys, sp))) -> M.Yes(Pc.rows_pace(List.append(&2, Ta.Row, xs, ys), sp)):
  match xs:
    case Nil{}:
      b
    case Con{+r, +t}:
      Ta.both(Pc.row_pace(r, sp), Pc.rows_pace(List.append(&2, Ta.Row, t, ys), sp), M.left(Pc.row_pace(r, sp), Pc.rows_pace(t, sp), a), rows_join(t, ys, sp, M.right(Pc.row_pace(r, sp), Pc.rows_pace(t, sp), a), b))

def page3(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +p: Ta.Page, +sp: U32, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, c2))} == p : Ta.Page}, +h0: M.Yes(Pc.rows_pace(c0, sp)), +h1: M.Yes(Pc.rows_pace(c1, sp)), +h2: M.Yes(Pc.rows_pace(c2, sp))) -> M.Yes(Pc.page_pace(p, sp)):
  %e : M.Yes(Pc.page_pace(_, sp))
  rows_join(c0, List.append(&2, Ta.Row, c1, c2), sp, h0, rows_join(c1, c2, sp, h1, h2))

def page5(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +c3: +List<Ta.Row>, +c4: +List<Ta.Row>, +p: Ta.Page, +sp: U32, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))))} == p : Ta.Page}, +h0: M.Yes(Pc.rows_pace(c0, sp)), +h1: M.Yes(Pc.rows_pace(c1, sp)), +h2: M.Yes(Pc.rows_pace(c2, sp)), +h3: M.Yes(Pc.rows_pace(c3, sp)), +h4: M.Yes(Pc.rows_pace(c4, sp))) -> M.Yes(Pc.page_pace(p, sp)):
  %e : M.Yes(Pc.page_pace(_, sp))
  rows_join(c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))), sp, h0, rows_join(c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4)), sp, h1, rows_join(c2, List.append(&2, Ta.Row, c3, c4), sp, h2, rows_join(c3, c4, sp, h3, h4))))

def even_0_0() -> M.Yes(Pc.rows_pace(Tb.ins_0_0(), On.quick())):
  {==}

def even_0_1() -> M.Yes(Pc.rows_pace(Tb.ins_0_1(), On.quick())):
  {==}

def even_0_2() -> M.Yes(Pc.rows_pace(Tb.ins_0_2(), On.quick())):
  {==}

def even_0_3() -> M.Yes(Pc.rows_pace(Tb.ins_0_3(), On.quick())):
  {==}

def even_0_4() -> M.Yes(Pc.rows_pace(Tb.ins_0_4(), On.quick())):
  {==}

def even_0() -> M.Yes(Pc.page_pace(Tb.ins_0(), On.quick())):
  page5(Tb.ins_0_0(), Tb.ins_0_1(), Tb.ins_0_2(), Tb.ins_0_3(), Tb.ins_0_4(), Tb.ins_0(), On.quick(), {==}, even_0_0(), even_0_1(), even_0_2(), even_0_3(), even_0_4())

def even_1_0() -> M.Yes(Pc.rows_pace(Tb.ins_1_0(), On.quick())):
  {==}

def even_1_1() -> M.Yes(Pc.rows_pace(Tb.ins_1_1(), On.quick())):
  {==}

def even_1_2() -> M.Yes(Pc.rows_pace(Tb.ins_1_2(), On.quick())):
  {==}

def even_1_3() -> M.Yes(Pc.rows_pace(Tb.ins_1_3(), On.quick())):
  {==}

def even_1_4() -> M.Yes(Pc.rows_pace(Tb.ins_1_4(), On.quick())):
  {==}

def even_1() -> M.Yes(Pc.page_pace(Tb.ins_1(), On.quick())):
  page5(Tb.ins_1_0(), Tb.ins_1_1(), Tb.ins_1_2(), Tb.ins_1_3(), Tb.ins_1_4(), Tb.ins_1(), On.quick(), {==}, even_1_0(), even_1_1(), even_1_2(), even_1_3(), even_1_4())

def even_2_0() -> M.Yes(Pc.rows_pace(Tb.ins_2_0(), On.quick())):
  {==}

def even_2_1() -> M.Yes(Pc.rows_pace(Tb.ins_2_1(), On.quick())):
  {==}

def even_2_2() -> M.Yes(Pc.rows_pace(Tb.ins_2_2(), On.quick())):
  {==}

def even_2_3() -> M.Yes(Pc.rows_pace(Tb.ins_2_3(), On.quick())):
  {==}

def even_2_4() -> M.Yes(Pc.rows_pace(Tb.ins_2_4(), On.quick())):
  {==}

def even_2() -> M.Yes(Pc.page_pace(Tb.ins_2(), On.quick())):
  page5(Tb.ins_2_0(), Tb.ins_2_1(), Tb.ins_2_2(), Tb.ins_2_3(), Tb.ins_2_4(), Tb.ins_2(), On.quick(), {==}, even_2_0(), even_2_1(), even_2_2(), even_2_3(), even_2_4())

def even_3_0() -> M.Yes(Pc.rows_pace(Tb.ins_3_0(), On.quick())):
  {==}

def even_3_1() -> M.Yes(Pc.rows_pace(Tb.ins_3_1(), On.quick())):
  {==}

def even_3_2() -> M.Yes(Pc.rows_pace(Tb.ins_3_2(), On.quick())):
  {==}

def even_3_3() -> M.Yes(Pc.rows_pace(Tb.ins_3_3(), On.quick())):
  {==}

def even_3_4() -> M.Yes(Pc.rows_pace(Tb.ins_3_4(), On.quick())):
  {==}

def even_3() -> M.Yes(Pc.page_pace(Tb.ins_3(), On.quick())):
  page5(Tb.ins_3_0(), Tb.ins_3_1(), Tb.ins_3_2(), Tb.ins_3_3(), Tb.ins_3_4(), Tb.ins_3(), On.quick(), {==}, even_3_0(), even_3_1(), even_3_2(), even_3_3(), even_3_4())

def even_4_0() -> M.Yes(Pc.rows_pace(Tb.ins_4_0(), On.quick())):
  {==}

def even_4_1() -> M.Yes(Pc.rows_pace(Tb.ins_4_1(), On.quick())):
  {==}

def even_4_2() -> M.Yes(Pc.rows_pace(Tb.ins_4_2(), On.quick())):
  {==}

def even_4_3() -> M.Yes(Pc.rows_pace(Tb.ins_4_3(), On.quick())):
  {==}

def even_4_4() -> M.Yes(Pc.rows_pace(Tb.ins_4_4(), On.quick())):
  {==}

def even_4() -> M.Yes(Pc.page_pace(Tb.ins_4(), On.quick())):
  page5(Tb.ins_4_0(), Tb.ins_4_1(), Tb.ins_4_2(), Tb.ins_4_3(), Tb.ins_4_4(), Tb.ins_4(), On.quick(), {==}, even_4_0(), even_4_1(), even_4_2(), even_4_3(), even_4_4())

def even_5_0() -> M.Yes(Pc.rows_pace(Tb.ins_5_0(), On.quick())):
  {==}

def even_5_1() -> M.Yes(Pc.rows_pace(Tb.ins_5_1(), On.quick())):
  {==}

def even_5_2() -> M.Yes(Pc.rows_pace(Tb.ins_5_2(), On.quick())):
  {==}

def even_5_3() -> M.Yes(Pc.rows_pace(Tb.ins_5_3(), On.quick())):
  {==}

def even_5_4() -> M.Yes(Pc.rows_pace(Tb.ins_5_4(), On.quick())):
  {==}

def even_5() -> M.Yes(Pc.page_pace(Tb.ins_5(), On.quick())):
  page5(Tb.ins_5_0(), Tb.ins_5_1(), Tb.ins_5_2(), Tb.ins_5_3(), Tb.ins_5_4(), Tb.ins_5(), On.quick(), {==}, even_5_0(), even_5_1(), even_5_2(), even_5_3(), even_5_4())

def even_6_0() -> M.Yes(Pc.rows_pace(Tb.ins_6_0(), On.quick())):
  {==}

def even_6_1() -> M.Yes(Pc.rows_pace(Tb.ins_6_1(), On.quick())):
  {==}

def even_6_2() -> M.Yes(Pc.rows_pace(Tb.ins_6_2(), On.quick())):
  {==}

def even_6_3() -> M.Yes(Pc.rows_pace(Tb.ins_6_3(), On.quick())):
  {==}

def even_6_4() -> M.Yes(Pc.rows_pace(Tb.ins_6_4(), On.quick())):
  {==}

def even_6() -> M.Yes(Pc.page_pace(Tb.ins_6(), On.quick())):
  page5(Tb.ins_6_0(), Tb.ins_6_1(), Tb.ins_6_2(), Tb.ins_6_3(), Tb.ins_6_4(), Tb.ins_6(), On.quick(), {==}, even_6_0(), even_6_1(), even_6_2(), even_6_3(), even_6_4())

def even_7_0() -> M.Yes(Pc.rows_pace(Tb.ins_7_0(), On.quick())):
  {==}

def even_7_1() -> M.Yes(Pc.rows_pace(Tb.ins_7_1(), On.quick())):
  {==}

def even_7_2() -> M.Yes(Pc.rows_pace(Tb.ins_7_2(), On.quick())):
  {==}

def even_7_3() -> M.Yes(Pc.rows_pace(Tb.ins_7_3(), On.quick())):
  {==}

def even_7_4() -> M.Yes(Pc.rows_pace(Tb.ins_7_4(), On.quick())):
  {==}

def even_7() -> M.Yes(Pc.page_pace(Tb.ins_7(), On.quick())):
  page5(Tb.ins_7_0(), Tb.ins_7_1(), Tb.ins_7_2(), Tb.ins_7_3(), Tb.ins_7_4(), Tb.ins_7(), On.quick(), {==}, even_7_0(), even_7_1(), even_7_2(), even_7_3(), even_7_4())

def even_8_0() -> M.Yes(Pc.rows_pace(Tb.ins_8_0(), On.quick())):
  {==}

def even_8_1() -> M.Yes(Pc.rows_pace(Tb.ins_8_1(), On.quick())):
  {==}

def even_8_2() -> M.Yes(Pc.rows_pace(Tb.ins_8_2(), On.quick())):
  {==}

def even_8_3() -> M.Yes(Pc.rows_pace(Tb.ins_8_3(), On.quick())):
  {==}

def even_8_4() -> M.Yes(Pc.rows_pace(Tb.ins_8_4(), On.quick())):
  {==}

def even_8() -> M.Yes(Pc.page_pace(Tb.ins_8(), On.quick())):
  page5(Tb.ins_8_0(), Tb.ins_8_1(), Tb.ins_8_2(), Tb.ins_8_3(), Tb.ins_8_4(), Tb.ins_8(), On.quick(), {==}, even_8_0(), even_8_1(), even_8_2(), even_8_3(), even_8_4())

def even_9_0() -> M.Yes(Pc.rows_pace(Tb.ins_9_0(), On.quick())):
  {==}

def even_9_1() -> M.Yes(Pc.rows_pace(Tb.ins_9_1(), On.quick())):
  {==}

def even_9_2() -> M.Yes(Pc.rows_pace(Tb.ins_9_2(), On.quick())):
  {==}

def even_9() -> M.Yes(Pc.page_pace(Tb.ins_9(), On.quick())):
  page3(Tb.ins_9_0(), Tb.ins_9_1(), Tb.ins_9_2(), Tb.ins_9(), On.quick(), {==}, even_9_0(), even_9_1(), even_9_2())

def all_even(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +ps: +List<Ta.Page>, +sp: U32, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == ps : +List<Ta.Page>}, +h0: M.Yes(Pc.page_pace(p0, sp)), +h1: M.Yes(Pc.page_pace(p1, sp)), +h2: M.Yes(Pc.page_pace(p2, sp)), +h3: M.Yes(Pc.page_pace(p3, sp)), +h4: M.Yes(Pc.page_pace(p4, sp)), +h5: M.Yes(Pc.page_pace(p5, sp)), +h6: M.Yes(Pc.page_pace(p6, sp)), +h7: M.Yes(Pc.page_pace(p7, sp)), +h8: M.Yes(Pc.page_pace(p8, sp)), +h9: M.Yes(Pc.page_pace(p9, sp))) -> M.Yes(Pc.pages_pace(ps, sp)):
  %e : M.Yes(Pc.pages_pace(_, sp))
  Ta.both(Pc.page_pace(p0, sp), Pc.pages_pace([p1, p2, p3, p4, p5, p6, p7, p8, p9], sp), h0, Ta.both(Pc.page_pace(p1, sp), Pc.pages_pace([p2, p3, p4, p5, p6, p7, p8, p9], sp), h1, Ta.both(Pc.page_pace(p2, sp), Pc.pages_pace([p3, p4, p5, p6, p7, p8, p9], sp), h2, Ta.both(Pc.page_pace(p3, sp), Pc.pages_pace([p4, p5, p6, p7, p8, p9], sp), h3, Ta.both(Pc.page_pace(p4, sp), Pc.pages_pace([p5, p6, p7, p8, p9], sp), h4, Ta.both(Pc.page_pace(p5, sp), Pc.pages_pace([p6, p7, p8, p9], sp), h5, Ta.both(Pc.page_pace(p6, sp), Pc.pages_pace([p7, p8, p9], sp), h6, Ta.both(Pc.page_pace(p7, sp), Pc.pages_pace([p8, p9], sp), h7, Ta.both(Pc.page_pace(p8, sp), Pc.pages_pace([p9], sp), h8, Ta.both(Pc.page_pace(p9, sp), Pc.pages_pace([], sp), h9, {==}))))))))))

def ins_pace() -> M.Yes(Pc.pages_pace(Tb.ins(), On.quick())):
  all_even(Tb.ins_0(), Tb.ins_1(), Tb.ins_2(), Tb.ins_3(), Tb.ins_4(), Tb.ins_5(), Tb.ins_6(), Tb.ins_7(), Tb.ins_8(), Tb.ins_9(), Tb.ins(), On.quick(), {==}, even_0(), even_1(), even_2(), even_3(), even_4(), even_5(), even_6(), even_7(), even_8(), even_9())
