import Base
import ./Machine.bend as M
import ./SurgePairExit.bend as Ex
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta

# In the slow table a belt that takes an item waits at most 12 visits longer for the next
# one (Ex.rises). The scan is cut into pages and pieces, so the kernel has enough steps.
# PyraRise.bend of claude/bend2-pyratite 317eaa3c, about SurgePairExit (explore/surge/gen/pairrise.sh).

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +a: M.Yes(Ex.rise_rows(xs, rs)), +b: M.Yes(Ex.rise_rows(ys, rs))) -> M.Yes(Ex.rise_rows(List.append(&2, Ta.Row, xs, ys), rs)):
  match xs:
    case Nil{}:
      b
    case Con{+r, +t}:
      Ta.both(Ex.rise_row(r, rs), Ex.rise_rows(List.append(&2, Ta.Row, t, ys), rs), M.left(Ex.rise_row(r, rs), Ex.rise_rows(t, rs), a), rows_join(t, ys, rs, M.right(Ex.rise_row(r, rs), Ex.rise_rows(t, rs), a), b))

def page2(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +e: {Ta.Page{List.append(&2, Ta.Row, c0, c1)} == p : Ta.Page}, +h0: M.Yes(Ex.rise_rows(c0, rs)), +h1: M.Yes(Ex.rise_rows(c1, rs))) -> M.Yes(Ex.rise_page(p, rs)):
  %e : M.Yes(Ex.rise_page(_, rs))
  rows_join(c0, c1, rs, h0, h1)

def page5(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +c3: +List<Ta.Row>, +c4: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))))} == p : Ta.Page}, +h0: M.Yes(Ex.rise_rows(c0, rs)), +h1: M.Yes(Ex.rise_rows(c1, rs)), +h2: M.Yes(Ex.rise_rows(c2, rs)), +h3: M.Yes(Ex.rise_rows(c3, rs)), +h4: M.Yes(Ex.rise_rows(c4, rs))) -> M.Yes(Ex.rise_page(p, rs)):
  %e : M.Yes(Ex.rise_page(_, rs))
  rows_join(c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))), rs, h0, rows_join(c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4)), rs, h1, rows_join(c2, List.append(&2, Ta.Row, c3, c4), rs, h2, rows_join(c3, c4, rs, h3, h4))))

def up_0_0() -> M.Yes(Ex.rise_rows(Ts.slow_0_0(), Ts.slow())):
  {==}

def up_0_1() -> M.Yes(Ex.rise_rows(Ts.slow_0_1(), Ts.slow())):
  {==}

def up_0_2() -> M.Yes(Ex.rise_rows(Ts.slow_0_2(), Ts.slow())):
  {==}

def up_0_3() -> M.Yes(Ex.rise_rows(Ts.slow_0_3(), Ts.slow())):
  {==}

def up_0_4() -> M.Yes(Ex.rise_rows(Ts.slow_0_4(), Ts.slow())):
  {==}

def up_0() -> M.Yes(Ex.rise_page(Ts.slow_0(), Ts.slow())):
  page5(Ts.slow_0_0(), Ts.slow_0_1(), Ts.slow_0_2(), Ts.slow_0_3(), Ts.slow_0_4(), Ts.slow_0(), Ts.slow(), {==}, up_0_0(), up_0_1(), up_0_2(), up_0_3(), up_0_4())

def up_1_0() -> M.Yes(Ex.rise_rows(Ts.slow_1_0(), Ts.slow())):
  {==}

def up_1_1() -> M.Yes(Ex.rise_rows(Ts.slow_1_1(), Ts.slow())):
  {==}

def up_1_2() -> M.Yes(Ex.rise_rows(Ts.slow_1_2(), Ts.slow())):
  {==}

def up_1_3() -> M.Yes(Ex.rise_rows(Ts.slow_1_3(), Ts.slow())):
  {==}

def up_1_4() -> M.Yes(Ex.rise_rows(Ts.slow_1_4(), Ts.slow())):
  {==}

def up_1() -> M.Yes(Ex.rise_page(Ts.slow_1(), Ts.slow())):
  page5(Ts.slow_1_0(), Ts.slow_1_1(), Ts.slow_1_2(), Ts.slow_1_3(), Ts.slow_1_4(), Ts.slow_1(), Ts.slow(), {==}, up_1_0(), up_1_1(), up_1_2(), up_1_3(), up_1_4())

def up_2_0() -> M.Yes(Ex.rise_rows(Ts.slow_2_0(), Ts.slow())):
  {==}

def up_2_1() -> M.Yes(Ex.rise_rows(Ts.slow_2_1(), Ts.slow())):
  {==}

def up_2_2() -> M.Yes(Ex.rise_rows(Ts.slow_2_2(), Ts.slow())):
  {==}

def up_2_3() -> M.Yes(Ex.rise_rows(Ts.slow_2_3(), Ts.slow())):
  {==}

def up_2_4() -> M.Yes(Ex.rise_rows(Ts.slow_2_4(), Ts.slow())):
  {==}

def up_2() -> M.Yes(Ex.rise_page(Ts.slow_2(), Ts.slow())):
  page5(Ts.slow_2_0(), Ts.slow_2_1(), Ts.slow_2_2(), Ts.slow_2_3(), Ts.slow_2_4(), Ts.slow_2(), Ts.slow(), {==}, up_2_0(), up_2_1(), up_2_2(), up_2_3(), up_2_4())

def up_3_0() -> M.Yes(Ex.rise_rows(Ts.slow_3_0(), Ts.slow())):
  {==}

def up_3_1() -> M.Yes(Ex.rise_rows(Ts.slow_3_1(), Ts.slow())):
  {==}

def up_3_2() -> M.Yes(Ex.rise_rows(Ts.slow_3_2(), Ts.slow())):
  {==}

def up_3_3() -> M.Yes(Ex.rise_rows(Ts.slow_3_3(), Ts.slow())):
  {==}

def up_3_4() -> M.Yes(Ex.rise_rows(Ts.slow_3_4(), Ts.slow())):
  {==}

def up_3() -> M.Yes(Ex.rise_page(Ts.slow_3(), Ts.slow())):
  page5(Ts.slow_3_0(), Ts.slow_3_1(), Ts.slow_3_2(), Ts.slow_3_3(), Ts.slow_3_4(), Ts.slow_3(), Ts.slow(), {==}, up_3_0(), up_3_1(), up_3_2(), up_3_3(), up_3_4())

def up_4_0() -> M.Yes(Ex.rise_rows(Ts.slow_4_0(), Ts.slow())):
  {==}

def up_4_1() -> M.Yes(Ex.rise_rows(Ts.slow_4_1(), Ts.slow())):
  {==}

def up_4_2() -> M.Yes(Ex.rise_rows(Ts.slow_4_2(), Ts.slow())):
  {==}

def up_4_3() -> M.Yes(Ex.rise_rows(Ts.slow_4_3(), Ts.slow())):
  {==}

def up_4_4() -> M.Yes(Ex.rise_rows(Ts.slow_4_4(), Ts.slow())):
  {==}

def up_4() -> M.Yes(Ex.rise_page(Ts.slow_4(), Ts.slow())):
  page5(Ts.slow_4_0(), Ts.slow_4_1(), Ts.slow_4_2(), Ts.slow_4_3(), Ts.slow_4_4(), Ts.slow_4(), Ts.slow(), {==}, up_4_0(), up_4_1(), up_4_2(), up_4_3(), up_4_4())

def up_5_0() -> M.Yes(Ex.rise_rows(Ts.slow_5_0(), Ts.slow())):
  {==}

def up_5_1() -> M.Yes(Ex.rise_rows(Ts.slow_5_1(), Ts.slow())):
  {==}

def up_5_2() -> M.Yes(Ex.rise_rows(Ts.slow_5_2(), Ts.slow())):
  {==}

def up_5_3() -> M.Yes(Ex.rise_rows(Ts.slow_5_3(), Ts.slow())):
  {==}

def up_5_4() -> M.Yes(Ex.rise_rows(Ts.slow_5_4(), Ts.slow())):
  {==}

def up_5() -> M.Yes(Ex.rise_page(Ts.slow_5(), Ts.slow())):
  page5(Ts.slow_5_0(), Ts.slow_5_1(), Ts.slow_5_2(), Ts.slow_5_3(), Ts.slow_5_4(), Ts.slow_5(), Ts.slow(), {==}, up_5_0(), up_5_1(), up_5_2(), up_5_3(), up_5_4())

def up_6_0() -> M.Yes(Ex.rise_rows(Ts.slow_6_0(), Ts.slow())):
  {==}

def up_6_1() -> M.Yes(Ex.rise_rows(Ts.slow_6_1(), Ts.slow())):
  {==}

def up_6_2() -> M.Yes(Ex.rise_rows(Ts.slow_6_2(), Ts.slow())):
  {==}

def up_6_3() -> M.Yes(Ex.rise_rows(Ts.slow_6_3(), Ts.slow())):
  {==}

def up_6_4() -> M.Yes(Ex.rise_rows(Ts.slow_6_4(), Ts.slow())):
  {==}

def up_6() -> M.Yes(Ex.rise_page(Ts.slow_6(), Ts.slow())):
  page5(Ts.slow_6_0(), Ts.slow_6_1(), Ts.slow_6_2(), Ts.slow_6_3(), Ts.slow_6_4(), Ts.slow_6(), Ts.slow(), {==}, up_6_0(), up_6_1(), up_6_2(), up_6_3(), up_6_4())

def up_7_0() -> M.Yes(Ex.rise_rows(Ts.slow_7_0(), Ts.slow())):
  {==}

def up_7_1() -> M.Yes(Ex.rise_rows(Ts.slow_7_1(), Ts.slow())):
  {==}

def up_7_2() -> M.Yes(Ex.rise_rows(Ts.slow_7_2(), Ts.slow())):
  {==}

def up_7_3() -> M.Yes(Ex.rise_rows(Ts.slow_7_3(), Ts.slow())):
  {==}

def up_7_4() -> M.Yes(Ex.rise_rows(Ts.slow_7_4(), Ts.slow())):
  {==}

def up_7() -> M.Yes(Ex.rise_page(Ts.slow_7(), Ts.slow())):
  page5(Ts.slow_7_0(), Ts.slow_7_1(), Ts.slow_7_2(), Ts.slow_7_3(), Ts.slow_7_4(), Ts.slow_7(), Ts.slow(), {==}, up_7_0(), up_7_1(), up_7_2(), up_7_3(), up_7_4())

def up_8_0() -> M.Yes(Ex.rise_rows(Ts.slow_8_0(), Ts.slow())):
  {==}

def up_8_1() -> M.Yes(Ex.rise_rows(Ts.slow_8_1(), Ts.slow())):
  {==}

def up_8_2() -> M.Yes(Ex.rise_rows(Ts.slow_8_2(), Ts.slow())):
  {==}

def up_8_3() -> M.Yes(Ex.rise_rows(Ts.slow_8_3(), Ts.slow())):
  {==}

def up_8_4() -> M.Yes(Ex.rise_rows(Ts.slow_8_4(), Ts.slow())):
  {==}

def up_8() -> M.Yes(Ex.rise_page(Ts.slow_8(), Ts.slow())):
  page5(Ts.slow_8_0(), Ts.slow_8_1(), Ts.slow_8_2(), Ts.slow_8_3(), Ts.slow_8_4(), Ts.slow_8(), Ts.slow(), {==}, up_8_0(), up_8_1(), up_8_2(), up_8_3(), up_8_4())

def up_9_0() -> M.Yes(Ex.rise_rows(Ts.slow_9_0(), Ts.slow())):
  {==}

def up_9_1() -> M.Yes(Ex.rise_rows(Ts.slow_9_1(), Ts.slow())):
  {==}

def up_9_2() -> M.Yes(Ex.rise_rows(Ts.slow_9_2(), Ts.slow())):
  {==}

def up_9_3() -> M.Yes(Ex.rise_rows(Ts.slow_9_3(), Ts.slow())):
  {==}

def up_9_4() -> M.Yes(Ex.rise_rows(Ts.slow_9_4(), Ts.slow())):
  {==}

def up_9() -> M.Yes(Ex.rise_page(Ts.slow_9(), Ts.slow())):
  page5(Ts.slow_9_0(), Ts.slow_9_1(), Ts.slow_9_2(), Ts.slow_9_3(), Ts.slow_9_4(), Ts.slow_9(), Ts.slow(), {==}, up_9_0(), up_9_1(), up_9_2(), up_9_3(), up_9_4())

def up_10_0() -> M.Yes(Ex.rise_rows(Ts.slow_10_0(), Ts.slow())):
  {==}

def up_10_1() -> M.Yes(Ex.rise_rows(Ts.slow_10_1(), Ts.slow())):
  {==}

def up_10_2() -> M.Yes(Ex.rise_rows(Ts.slow_10_2(), Ts.slow())):
  {==}

def up_10_3() -> M.Yes(Ex.rise_rows(Ts.slow_10_3(), Ts.slow())):
  {==}

def up_10_4() -> M.Yes(Ex.rise_rows(Ts.slow_10_4(), Ts.slow())):
  {==}

def up_10() -> M.Yes(Ex.rise_page(Ts.slow_10(), Ts.slow())):
  page5(Ts.slow_10_0(), Ts.slow_10_1(), Ts.slow_10_2(), Ts.slow_10_3(), Ts.slow_10_4(), Ts.slow_10(), Ts.slow(), {==}, up_10_0(), up_10_1(), up_10_2(), up_10_3(), up_10_4())

def up_11_0() -> M.Yes(Ex.rise_rows(Ts.slow_11_0(), Ts.slow())):
  {==}

def up_11_1() -> M.Yes(Ex.rise_rows(Ts.slow_11_1(), Ts.slow())):
  {==}

def up_11_2() -> M.Yes(Ex.rise_rows(Ts.slow_11_2(), Ts.slow())):
  {==}

def up_11_3() -> M.Yes(Ex.rise_rows(Ts.slow_11_3(), Ts.slow())):
  {==}

def up_11_4() -> M.Yes(Ex.rise_rows(Ts.slow_11_4(), Ts.slow())):
  {==}

def up_11() -> M.Yes(Ex.rise_page(Ts.slow_11(), Ts.slow())):
  page5(Ts.slow_11_0(), Ts.slow_11_1(), Ts.slow_11_2(), Ts.slow_11_3(), Ts.slow_11_4(), Ts.slow_11(), Ts.slow(), {==}, up_11_0(), up_11_1(), up_11_2(), up_11_3(), up_11_4())

def up_12_0() -> M.Yes(Ex.rise_rows(Ts.slow_12_0(), Ts.slow())):
  {==}

def up_12_1() -> M.Yes(Ex.rise_rows(Ts.slow_12_1(), Ts.slow())):
  {==}

def up_12_2() -> M.Yes(Ex.rise_rows(Ts.slow_12_2(), Ts.slow())):
  {==}

def up_12_3() -> M.Yes(Ex.rise_rows(Ts.slow_12_3(), Ts.slow())):
  {==}

def up_12_4() -> M.Yes(Ex.rise_rows(Ts.slow_12_4(), Ts.slow())):
  {==}

def up_12() -> M.Yes(Ex.rise_page(Ts.slow_12(), Ts.slow())):
  page5(Ts.slow_12_0(), Ts.slow_12_1(), Ts.slow_12_2(), Ts.slow_12_3(), Ts.slow_12_4(), Ts.slow_12(), Ts.slow(), {==}, up_12_0(), up_12_1(), up_12_2(), up_12_3(), up_12_4())

def up_13_0() -> M.Yes(Ex.rise_rows(Ts.slow_13_0(), Ts.slow())):
  {==}

def up_13_1() -> M.Yes(Ex.rise_rows(Ts.slow_13_1(), Ts.slow())):
  {==}

def up_13_2() -> M.Yes(Ex.rise_rows(Ts.slow_13_2(), Ts.slow())):
  {==}

def up_13_3() -> M.Yes(Ex.rise_rows(Ts.slow_13_3(), Ts.slow())):
  {==}

def up_13_4() -> M.Yes(Ex.rise_rows(Ts.slow_13_4(), Ts.slow())):
  {==}

def up_13() -> M.Yes(Ex.rise_page(Ts.slow_13(), Ts.slow())):
  page5(Ts.slow_13_0(), Ts.slow_13_1(), Ts.slow_13_2(), Ts.slow_13_3(), Ts.slow_13_4(), Ts.slow_13(), Ts.slow(), {==}, up_13_0(), up_13_1(), up_13_2(), up_13_3(), up_13_4())

def up_14_0() -> M.Yes(Ex.rise_rows(Ts.slow_14_0(), Ts.slow())):
  {==}

def up_14_1() -> M.Yes(Ex.rise_rows(Ts.slow_14_1(), Ts.slow())):
  {==}

def up_14_2() -> M.Yes(Ex.rise_rows(Ts.slow_14_2(), Ts.slow())):
  {==}

def up_14_3() -> M.Yes(Ex.rise_rows(Ts.slow_14_3(), Ts.slow())):
  {==}

def up_14_4() -> M.Yes(Ex.rise_rows(Ts.slow_14_4(), Ts.slow())):
  {==}

def up_14() -> M.Yes(Ex.rise_page(Ts.slow_14(), Ts.slow())):
  page5(Ts.slow_14_0(), Ts.slow_14_1(), Ts.slow_14_2(), Ts.slow_14_3(), Ts.slow_14_4(), Ts.slow_14(), Ts.slow(), {==}, up_14_0(), up_14_1(), up_14_2(), up_14_3(), up_14_4())

def up_15_0() -> M.Yes(Ex.rise_rows(Ts.slow_15_0(), Ts.slow())):
  {==}

def up_15_1() -> M.Yes(Ex.rise_rows(Ts.slow_15_1(), Ts.slow())):
  {==}

def up_15_2() -> M.Yes(Ex.rise_rows(Ts.slow_15_2(), Ts.slow())):
  {==}

def up_15_3() -> M.Yes(Ex.rise_rows(Ts.slow_15_3(), Ts.slow())):
  {==}

def up_15_4() -> M.Yes(Ex.rise_rows(Ts.slow_15_4(), Ts.slow())):
  {==}

def up_15() -> M.Yes(Ex.rise_page(Ts.slow_15(), Ts.slow())):
  page5(Ts.slow_15_0(), Ts.slow_15_1(), Ts.slow_15_2(), Ts.slow_15_3(), Ts.slow_15_4(), Ts.slow_15(), Ts.slow(), {==}, up_15_0(), up_15_1(), up_15_2(), up_15_3(), up_15_4())

def up_16_0() -> M.Yes(Ex.rise_rows(Ts.slow_16_0(), Ts.slow())):
  {==}

def up_16_1() -> M.Yes(Ex.rise_rows(Ts.slow_16_1(), Ts.slow())):
  {==}

def up_16_2() -> M.Yes(Ex.rise_rows(Ts.slow_16_2(), Ts.slow())):
  {==}

def up_16_3() -> M.Yes(Ex.rise_rows(Ts.slow_16_3(), Ts.slow())):
  {==}

def up_16_4() -> M.Yes(Ex.rise_rows(Ts.slow_16_4(), Ts.slow())):
  {==}

def up_16() -> M.Yes(Ex.rise_page(Ts.slow_16(), Ts.slow())):
  page5(Ts.slow_16_0(), Ts.slow_16_1(), Ts.slow_16_2(), Ts.slow_16_3(), Ts.slow_16_4(), Ts.slow_16(), Ts.slow(), {==}, up_16_0(), up_16_1(), up_16_2(), up_16_3(), up_16_4())

def up_17_0() -> M.Yes(Ex.rise_rows(Ts.slow_17_0(), Ts.slow())):
  {==}

def up_17_1() -> M.Yes(Ex.rise_rows(Ts.slow_17_1(), Ts.slow())):
  {==}

def up_17_2() -> M.Yes(Ex.rise_rows(Ts.slow_17_2(), Ts.slow())):
  {==}

def up_17_3() -> M.Yes(Ex.rise_rows(Ts.slow_17_3(), Ts.slow())):
  {==}

def up_17_4() -> M.Yes(Ex.rise_rows(Ts.slow_17_4(), Ts.slow())):
  {==}

def up_17() -> M.Yes(Ex.rise_page(Ts.slow_17(), Ts.slow())):
  page5(Ts.slow_17_0(), Ts.slow_17_1(), Ts.slow_17_2(), Ts.slow_17_3(), Ts.slow_17_4(), Ts.slow_17(), Ts.slow(), {==}, up_17_0(), up_17_1(), up_17_2(), up_17_3(), up_17_4())

def up_18_0() -> M.Yes(Ex.rise_rows(Ts.slow_18_0(), Ts.slow())):
  {==}

def up_18_1() -> M.Yes(Ex.rise_rows(Ts.slow_18_1(), Ts.slow())):
  {==}

def up_18_2() -> M.Yes(Ex.rise_rows(Ts.slow_18_2(), Ts.slow())):
  {==}

def up_18_3() -> M.Yes(Ex.rise_rows(Ts.slow_18_3(), Ts.slow())):
  {==}

def up_18_4() -> M.Yes(Ex.rise_rows(Ts.slow_18_4(), Ts.slow())):
  {==}

def up_18() -> M.Yes(Ex.rise_page(Ts.slow_18(), Ts.slow())):
  page5(Ts.slow_18_0(), Ts.slow_18_1(), Ts.slow_18_2(), Ts.slow_18_3(), Ts.slow_18_4(), Ts.slow_18(), Ts.slow(), {==}, up_18_0(), up_18_1(), up_18_2(), up_18_3(), up_18_4())

def up_19_0() -> M.Yes(Ex.rise_rows(Ts.slow_19_0(), Ts.slow())):
  {==}

def up_19_1() -> M.Yes(Ex.rise_rows(Ts.slow_19_1(), Ts.slow())):
  {==}

def up_19_2() -> M.Yes(Ex.rise_rows(Ts.slow_19_2(), Ts.slow())):
  {==}

def up_19_3() -> M.Yes(Ex.rise_rows(Ts.slow_19_3(), Ts.slow())):
  {==}

def up_19_4() -> M.Yes(Ex.rise_rows(Ts.slow_19_4(), Ts.slow())):
  {==}

def up_19() -> M.Yes(Ex.rise_page(Ts.slow_19(), Ts.slow())):
  page5(Ts.slow_19_0(), Ts.slow_19_1(), Ts.slow_19_2(), Ts.slow_19_3(), Ts.slow_19_4(), Ts.slow_19(), Ts.slow(), {==}, up_19_0(), up_19_1(), up_19_2(), up_19_3(), up_19_4())

def up_20_0() -> M.Yes(Ex.rise_rows(Ts.slow_20_0(), Ts.slow())):
  {==}

def up_20_1() -> M.Yes(Ex.rise_rows(Ts.slow_20_1(), Ts.slow())):
  {==}

def up_20_2() -> M.Yes(Ex.rise_rows(Ts.slow_20_2(), Ts.slow())):
  {==}

def up_20_3() -> M.Yes(Ex.rise_rows(Ts.slow_20_3(), Ts.slow())):
  {==}

def up_20_4() -> M.Yes(Ex.rise_rows(Ts.slow_20_4(), Ts.slow())):
  {==}

def up_20() -> M.Yes(Ex.rise_page(Ts.slow_20(), Ts.slow())):
  page5(Ts.slow_20_0(), Ts.slow_20_1(), Ts.slow_20_2(), Ts.slow_20_3(), Ts.slow_20_4(), Ts.slow_20(), Ts.slow(), {==}, up_20_0(), up_20_1(), up_20_2(), up_20_3(), up_20_4())

def up_21_0() -> M.Yes(Ex.rise_rows(Ts.slow_21_0(), Ts.slow())):
  {==}

def up_21_1() -> M.Yes(Ex.rise_rows(Ts.slow_21_1(), Ts.slow())):
  {==}

def up_21_2() -> M.Yes(Ex.rise_rows(Ts.slow_21_2(), Ts.slow())):
  {==}

def up_21_3() -> M.Yes(Ex.rise_rows(Ts.slow_21_3(), Ts.slow())):
  {==}

def up_21_4() -> M.Yes(Ex.rise_rows(Ts.slow_21_4(), Ts.slow())):
  {==}

def up_21() -> M.Yes(Ex.rise_page(Ts.slow_21(), Ts.slow())):
  page5(Ts.slow_21_0(), Ts.slow_21_1(), Ts.slow_21_2(), Ts.slow_21_3(), Ts.slow_21_4(), Ts.slow_21(), Ts.slow(), {==}, up_21_0(), up_21_1(), up_21_2(), up_21_3(), up_21_4())

def up_22_0() -> M.Yes(Ex.rise_rows(Ts.slow_22_0(), Ts.slow())):
  {==}

def up_22_1() -> M.Yes(Ex.rise_rows(Ts.slow_22_1(), Ts.slow())):
  {==}

def up_22_2() -> M.Yes(Ex.rise_rows(Ts.slow_22_2(), Ts.slow())):
  {==}

def up_22_3() -> M.Yes(Ex.rise_rows(Ts.slow_22_3(), Ts.slow())):
  {==}

def up_22_4() -> M.Yes(Ex.rise_rows(Ts.slow_22_4(), Ts.slow())):
  {==}

def up_22() -> M.Yes(Ex.rise_page(Ts.slow_22(), Ts.slow())):
  page5(Ts.slow_22_0(), Ts.slow_22_1(), Ts.slow_22_2(), Ts.slow_22_3(), Ts.slow_22_4(), Ts.slow_22(), Ts.slow(), {==}, up_22_0(), up_22_1(), up_22_2(), up_22_3(), up_22_4())

def up_23_0() -> M.Yes(Ex.rise_rows(Ts.slow_23_0(), Ts.slow())):
  {==}

def up_23_1() -> M.Yes(Ex.rise_rows(Ts.slow_23_1(), Ts.slow())):
  {==}

def up_23_2() -> M.Yes(Ex.rise_rows(Ts.slow_23_2(), Ts.slow())):
  {==}

def up_23_3() -> M.Yes(Ex.rise_rows(Ts.slow_23_3(), Ts.slow())):
  {==}

def up_23_4() -> M.Yes(Ex.rise_rows(Ts.slow_23_4(), Ts.slow())):
  {==}

def up_23() -> M.Yes(Ex.rise_page(Ts.slow_23(), Ts.slow())):
  page5(Ts.slow_23_0(), Ts.slow_23_1(), Ts.slow_23_2(), Ts.slow_23_3(), Ts.slow_23_4(), Ts.slow_23(), Ts.slow(), {==}, up_23_0(), up_23_1(), up_23_2(), up_23_3(), up_23_4())

def up_24_0() -> M.Yes(Ex.rise_rows(Ts.slow_24_0(), Ts.slow())):
  {==}

def up_24_1() -> M.Yes(Ex.rise_rows(Ts.slow_24_1(), Ts.slow())):
  {==}

def up_24_2() -> M.Yes(Ex.rise_rows(Ts.slow_24_2(), Ts.slow())):
  {==}

def up_24_3() -> M.Yes(Ex.rise_rows(Ts.slow_24_3(), Ts.slow())):
  {==}

def up_24_4() -> M.Yes(Ex.rise_rows(Ts.slow_24_4(), Ts.slow())):
  {==}

def up_24() -> M.Yes(Ex.rise_page(Ts.slow_24(), Ts.slow())):
  page5(Ts.slow_24_0(), Ts.slow_24_1(), Ts.slow_24_2(), Ts.slow_24_3(), Ts.slow_24_4(), Ts.slow_24(), Ts.slow(), {==}, up_24_0(), up_24_1(), up_24_2(), up_24_3(), up_24_4())

def up_25_0() -> M.Yes(Ex.rise_rows(Ts.slow_25_0(), Ts.slow())):
  {==}

def up_25_1() -> M.Yes(Ex.rise_rows(Ts.slow_25_1(), Ts.slow())):
  {==}

def up_25_2() -> M.Yes(Ex.rise_rows(Ts.slow_25_2(), Ts.slow())):
  {==}

def up_25_3() -> M.Yes(Ex.rise_rows(Ts.slow_25_3(), Ts.slow())):
  {==}

def up_25_4() -> M.Yes(Ex.rise_rows(Ts.slow_25_4(), Ts.slow())):
  {==}

def up_25() -> M.Yes(Ex.rise_page(Ts.slow_25(), Ts.slow())):
  page5(Ts.slow_25_0(), Ts.slow_25_1(), Ts.slow_25_2(), Ts.slow_25_3(), Ts.slow_25_4(), Ts.slow_25(), Ts.slow(), {==}, up_25_0(), up_25_1(), up_25_2(), up_25_3(), up_25_4())

def up_26_0() -> M.Yes(Ex.rise_rows(Ts.slow_26_0(), Ts.slow())):
  {==}

def up_26_1() -> M.Yes(Ex.rise_rows(Ts.slow_26_1(), Ts.slow())):
  {==}

def up_26_2() -> M.Yes(Ex.rise_rows(Ts.slow_26_2(), Ts.slow())):
  {==}

def up_26_3() -> M.Yes(Ex.rise_rows(Ts.slow_26_3(), Ts.slow())):
  {==}

def up_26_4() -> M.Yes(Ex.rise_rows(Ts.slow_26_4(), Ts.slow())):
  {==}

def up_26() -> M.Yes(Ex.rise_page(Ts.slow_26(), Ts.slow())):
  page5(Ts.slow_26_0(), Ts.slow_26_1(), Ts.slow_26_2(), Ts.slow_26_3(), Ts.slow_26_4(), Ts.slow_26(), Ts.slow(), {==}, up_26_0(), up_26_1(), up_26_2(), up_26_3(), up_26_4())

def up_27_0() -> M.Yes(Ex.rise_rows(Ts.slow_27_0(), Ts.slow())):
  {==}

def up_27_1() -> M.Yes(Ex.rise_rows(Ts.slow_27_1(), Ts.slow())):
  {==}

def up_27_2() -> M.Yes(Ex.rise_rows(Ts.slow_27_2(), Ts.slow())):
  {==}

def up_27_3() -> M.Yes(Ex.rise_rows(Ts.slow_27_3(), Ts.slow())):
  {==}

def up_27_4() -> M.Yes(Ex.rise_rows(Ts.slow_27_4(), Ts.slow())):
  {==}

def up_27() -> M.Yes(Ex.rise_page(Ts.slow_27(), Ts.slow())):
  page5(Ts.slow_27_0(), Ts.slow_27_1(), Ts.slow_27_2(), Ts.slow_27_3(), Ts.slow_27_4(), Ts.slow_27(), Ts.slow(), {==}, up_27_0(), up_27_1(), up_27_2(), up_27_3(), up_27_4())

def up_28_0() -> M.Yes(Ex.rise_rows(Ts.slow_28_0(), Ts.slow())):
  {==}

def up_28_1() -> M.Yes(Ex.rise_rows(Ts.slow_28_1(), Ts.slow())):
  {==}

def up_28_2() -> M.Yes(Ex.rise_rows(Ts.slow_28_2(), Ts.slow())):
  {==}

def up_28_3() -> M.Yes(Ex.rise_rows(Ts.slow_28_3(), Ts.slow())):
  {==}

def up_28_4() -> M.Yes(Ex.rise_rows(Ts.slow_28_4(), Ts.slow())):
  {==}

def up_28() -> M.Yes(Ex.rise_page(Ts.slow_28(), Ts.slow())):
  page5(Ts.slow_28_0(), Ts.slow_28_1(), Ts.slow_28_2(), Ts.slow_28_3(), Ts.slow_28_4(), Ts.slow_28(), Ts.slow(), {==}, up_28_0(), up_28_1(), up_28_2(), up_28_3(), up_28_4())

def up_29_0() -> M.Yes(Ex.rise_rows(Ts.slow_29_0(), Ts.slow())):
  {==}

def up_29_1() -> M.Yes(Ex.rise_rows(Ts.slow_29_1(), Ts.slow())):
  {==}

def up_29_2() -> M.Yes(Ex.rise_rows(Ts.slow_29_2(), Ts.slow())):
  {==}

def up_29_3() -> M.Yes(Ex.rise_rows(Ts.slow_29_3(), Ts.slow())):
  {==}

def up_29_4() -> M.Yes(Ex.rise_rows(Ts.slow_29_4(), Ts.slow())):
  {==}

def up_29() -> M.Yes(Ex.rise_page(Ts.slow_29(), Ts.slow())):
  page5(Ts.slow_29_0(), Ts.slow_29_1(), Ts.slow_29_2(), Ts.slow_29_3(), Ts.slow_29_4(), Ts.slow_29(), Ts.slow(), {==}, up_29_0(), up_29_1(), up_29_2(), up_29_3(), up_29_4())

def up_30_0() -> M.Yes(Ex.rise_rows(Ts.slow_30_0(), Ts.slow())):
  {==}

def up_30_1() -> M.Yes(Ex.rise_rows(Ts.slow_30_1(), Ts.slow())):
  {==}

def up_30_2() -> M.Yes(Ex.rise_rows(Ts.slow_30_2(), Ts.slow())):
  {==}

def up_30_3() -> M.Yes(Ex.rise_rows(Ts.slow_30_3(), Ts.slow())):
  {==}

def up_30_4() -> M.Yes(Ex.rise_rows(Ts.slow_30_4(), Ts.slow())):
  {==}

def up_30() -> M.Yes(Ex.rise_page(Ts.slow_30(), Ts.slow())):
  page5(Ts.slow_30_0(), Ts.slow_30_1(), Ts.slow_30_2(), Ts.slow_30_3(), Ts.slow_30_4(), Ts.slow_30(), Ts.slow(), {==}, up_30_0(), up_30_1(), up_30_2(), up_30_3(), up_30_4())

def up_31_0() -> M.Yes(Ex.rise_rows(Ts.slow_31_0(), Ts.slow())):
  {==}

def up_31_1() -> M.Yes(Ex.rise_rows(Ts.slow_31_1(), Ts.slow())):
  {==}

def up_31_2() -> M.Yes(Ex.rise_rows(Ts.slow_31_2(), Ts.slow())):
  {==}

def up_31_3() -> M.Yes(Ex.rise_rows(Ts.slow_31_3(), Ts.slow())):
  {==}

def up_31_4() -> M.Yes(Ex.rise_rows(Ts.slow_31_4(), Ts.slow())):
  {==}

def up_31() -> M.Yes(Ex.rise_page(Ts.slow_31(), Ts.slow())):
  page5(Ts.slow_31_0(), Ts.slow_31_1(), Ts.slow_31_2(), Ts.slow_31_3(), Ts.slow_31_4(), Ts.slow_31(), Ts.slow(), {==}, up_31_0(), up_31_1(), up_31_2(), up_31_3(), up_31_4())

def up_32_0() -> M.Yes(Ex.rise_rows(Ts.slow_32_0(), Ts.slow())):
  {==}

def up_32_1() -> M.Yes(Ex.rise_rows(Ts.slow_32_1(), Ts.slow())):
  {==}

def up_32_2() -> M.Yes(Ex.rise_rows(Ts.slow_32_2(), Ts.slow())):
  {==}

def up_32_3() -> M.Yes(Ex.rise_rows(Ts.slow_32_3(), Ts.slow())):
  {==}

def up_32_4() -> M.Yes(Ex.rise_rows(Ts.slow_32_4(), Ts.slow())):
  {==}

def up_32() -> M.Yes(Ex.rise_page(Ts.slow_32(), Ts.slow())):
  page5(Ts.slow_32_0(), Ts.slow_32_1(), Ts.slow_32_2(), Ts.slow_32_3(), Ts.slow_32_4(), Ts.slow_32(), Ts.slow(), {==}, up_32_0(), up_32_1(), up_32_2(), up_32_3(), up_32_4())

def up_33_0() -> M.Yes(Ex.rise_rows(Ts.slow_33_0(), Ts.slow())):
  {==}

def up_33_1() -> M.Yes(Ex.rise_rows(Ts.slow_33_1(), Ts.slow())):
  {==}

def up_33_2() -> M.Yes(Ex.rise_rows(Ts.slow_33_2(), Ts.slow())):
  {==}

def up_33_3() -> M.Yes(Ex.rise_rows(Ts.slow_33_3(), Ts.slow())):
  {==}

def up_33_4() -> M.Yes(Ex.rise_rows(Ts.slow_33_4(), Ts.slow())):
  {==}

def up_33() -> M.Yes(Ex.rise_page(Ts.slow_33(), Ts.slow())):
  page5(Ts.slow_33_0(), Ts.slow_33_1(), Ts.slow_33_2(), Ts.slow_33_3(), Ts.slow_33_4(), Ts.slow_33(), Ts.slow(), {==}, up_33_0(), up_33_1(), up_33_2(), up_33_3(), up_33_4())

def up_34_0() -> M.Yes(Ex.rise_rows(Ts.slow_34_0(), Ts.slow())):
  {==}

def up_34_1() -> M.Yes(Ex.rise_rows(Ts.slow_34_1(), Ts.slow())):
  {==}

def up_34_2() -> M.Yes(Ex.rise_rows(Ts.slow_34_2(), Ts.slow())):
  {==}

def up_34_3() -> M.Yes(Ex.rise_rows(Ts.slow_34_3(), Ts.slow())):
  {==}

def up_34_4() -> M.Yes(Ex.rise_rows(Ts.slow_34_4(), Ts.slow())):
  {==}

def up_34() -> M.Yes(Ex.rise_page(Ts.slow_34(), Ts.slow())):
  page5(Ts.slow_34_0(), Ts.slow_34_1(), Ts.slow_34_2(), Ts.slow_34_3(), Ts.slow_34_4(), Ts.slow_34(), Ts.slow(), {==}, up_34_0(), up_34_1(), up_34_2(), up_34_3(), up_34_4())

def up_35_0() -> M.Yes(Ex.rise_rows(Ts.slow_35_0(), Ts.slow())):
  {==}

def up_35_1() -> M.Yes(Ex.rise_rows(Ts.slow_35_1(), Ts.slow())):
  {==}

def up_35_2() -> M.Yes(Ex.rise_rows(Ts.slow_35_2(), Ts.slow())):
  {==}

def up_35_3() -> M.Yes(Ex.rise_rows(Ts.slow_35_3(), Ts.slow())):
  {==}

def up_35_4() -> M.Yes(Ex.rise_rows(Ts.slow_35_4(), Ts.slow())):
  {==}

def up_35() -> M.Yes(Ex.rise_page(Ts.slow_35(), Ts.slow())):
  page5(Ts.slow_35_0(), Ts.slow_35_1(), Ts.slow_35_2(), Ts.slow_35_3(), Ts.slow_35_4(), Ts.slow_35(), Ts.slow(), {==}, up_35_0(), up_35_1(), up_35_2(), up_35_3(), up_35_4())

def up_36_0() -> M.Yes(Ex.rise_rows(Ts.slow_36_0(), Ts.slow())):
  {==}

def up_36_1() -> M.Yes(Ex.rise_rows(Ts.slow_36_1(), Ts.slow())):
  {==}

def up_36_2() -> M.Yes(Ex.rise_rows(Ts.slow_36_2(), Ts.slow())):
  {==}

def up_36_3() -> M.Yes(Ex.rise_rows(Ts.slow_36_3(), Ts.slow())):
  {==}

def up_36_4() -> M.Yes(Ex.rise_rows(Ts.slow_36_4(), Ts.slow())):
  {==}

def up_36() -> M.Yes(Ex.rise_page(Ts.slow_36(), Ts.slow())):
  page5(Ts.slow_36_0(), Ts.slow_36_1(), Ts.slow_36_2(), Ts.slow_36_3(), Ts.slow_36_4(), Ts.slow_36(), Ts.slow(), {==}, up_36_0(), up_36_1(), up_36_2(), up_36_3(), up_36_4())

def up_37_0() -> M.Yes(Ex.rise_rows(Ts.slow_37_0(), Ts.slow())):
  {==}

def up_37_1() -> M.Yes(Ex.rise_rows(Ts.slow_37_1(), Ts.slow())):
  {==}

def up_37_2() -> M.Yes(Ex.rise_rows(Ts.slow_37_2(), Ts.slow())):
  {==}

def up_37_3() -> M.Yes(Ex.rise_rows(Ts.slow_37_3(), Ts.slow())):
  {==}

def up_37_4() -> M.Yes(Ex.rise_rows(Ts.slow_37_4(), Ts.slow())):
  {==}

def up_37() -> M.Yes(Ex.rise_page(Ts.slow_37(), Ts.slow())):
  page5(Ts.slow_37_0(), Ts.slow_37_1(), Ts.slow_37_2(), Ts.slow_37_3(), Ts.slow_37_4(), Ts.slow_37(), Ts.slow(), {==}, up_37_0(), up_37_1(), up_37_2(), up_37_3(), up_37_4())

def up_38_0() -> M.Yes(Ex.rise_rows(Ts.slow_38_0(), Ts.slow())):
  {==}

def up_38_1() -> M.Yes(Ex.rise_rows(Ts.slow_38_1(), Ts.slow())):
  {==}

def up_38_2() -> M.Yes(Ex.rise_rows(Ts.slow_38_2(), Ts.slow())):
  {==}

def up_38_3() -> M.Yes(Ex.rise_rows(Ts.slow_38_3(), Ts.slow())):
  {==}

def up_38_4() -> M.Yes(Ex.rise_rows(Ts.slow_38_4(), Ts.slow())):
  {==}

def up_38() -> M.Yes(Ex.rise_page(Ts.slow_38(), Ts.slow())):
  page5(Ts.slow_38_0(), Ts.slow_38_1(), Ts.slow_38_2(), Ts.slow_38_3(), Ts.slow_38_4(), Ts.slow_38(), Ts.slow(), {==}, up_38_0(), up_38_1(), up_38_2(), up_38_3(), up_38_4())

def up_39_0() -> M.Yes(Ex.rise_rows(Ts.slow_39_0(), Ts.slow())):
  {==}

def up_39_1() -> M.Yes(Ex.rise_rows(Ts.slow_39_1(), Ts.slow())):
  {==}

def up_39() -> M.Yes(Ex.rise_page(Ts.slow_39(), Ts.slow())):
  page2(Ts.slow_39_0(), Ts.slow_39_1(), Ts.slow_39(), Ts.slow(), {==}, up_39_0(), up_39_1())

def all_up(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +p10: Ta.Page, +p11: Ta.Page, +p12: Ta.Page, +p13: Ta.Page, +p14: Ta.Page, +p15: Ta.Page, +p16: Ta.Page, +p17: Ta.Page, +p18: Ta.Page, +p19: Ta.Page, +p20: Ta.Page, +p21: Ta.Page, +p22: Ta.Page, +p23: Ta.Page, +p24: Ta.Page, +p25: Ta.Page, +p26: Ta.Page, +p27: Ta.Page, +p28: Ta.Page, +p29: Ta.Page, +p30: Ta.Page, +p31: Ta.Page, +p32: Ta.Page, +p33: Ta.Page, +p34: Ta.Page, +p35: Ta.Page, +p36: Ta.Page, +p37: Ta.Page, +p38: Ta.Page, +p39: Ta.Page, +rs: +List<Ta.Page>, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39] == rs : +List<Ta.Page>}, +h0: M.Yes(Ex.rise_page(p0, rs)), +h1: M.Yes(Ex.rise_page(p1, rs)), +h2: M.Yes(Ex.rise_page(p2, rs)), +h3: M.Yes(Ex.rise_page(p3, rs)), +h4: M.Yes(Ex.rise_page(p4, rs)), +h5: M.Yes(Ex.rise_page(p5, rs)), +h6: M.Yes(Ex.rise_page(p6, rs)), +h7: M.Yes(Ex.rise_page(p7, rs)), +h8: M.Yes(Ex.rise_page(p8, rs)), +h9: M.Yes(Ex.rise_page(p9, rs)), +h10: M.Yes(Ex.rise_page(p10, rs)), +h11: M.Yes(Ex.rise_page(p11, rs)), +h12: M.Yes(Ex.rise_page(p12, rs)), +h13: M.Yes(Ex.rise_page(p13, rs)), +h14: M.Yes(Ex.rise_page(p14, rs)), +h15: M.Yes(Ex.rise_page(p15, rs)), +h16: M.Yes(Ex.rise_page(p16, rs)), +h17: M.Yes(Ex.rise_page(p17, rs)), +h18: M.Yes(Ex.rise_page(p18, rs)), +h19: M.Yes(Ex.rise_page(p19, rs)), +h20: M.Yes(Ex.rise_page(p20, rs)), +h21: M.Yes(Ex.rise_page(p21, rs)), +h22: M.Yes(Ex.rise_page(p22, rs)), +h23: M.Yes(Ex.rise_page(p23, rs)), +h24: M.Yes(Ex.rise_page(p24, rs)), +h25: M.Yes(Ex.rise_page(p25, rs)), +h26: M.Yes(Ex.rise_page(p26, rs)), +h27: M.Yes(Ex.rise_page(p27, rs)), +h28: M.Yes(Ex.rise_page(p28, rs)), +h29: M.Yes(Ex.rise_page(p29, rs)), +h30: M.Yes(Ex.rise_page(p30, rs)), +h31: M.Yes(Ex.rise_page(p31, rs)), +h32: M.Yes(Ex.rise_page(p32, rs)), +h33: M.Yes(Ex.rise_page(p33, rs)), +h34: M.Yes(Ex.rise_page(p34, rs)), +h35: M.Yes(Ex.rise_page(p35, rs)), +h36: M.Yes(Ex.rise_page(p36, rs)), +h37: M.Yes(Ex.rise_page(p37, rs)), +h38: M.Yes(Ex.rise_page(p38, rs)), +h39: M.Yes(Ex.rise_page(p39, rs))) -> M.Yes(Ex.rises(rs, rs)):
  %e : M.Yes(Ex.rises(_, rs))
  Ta.both(Ex.rise_page(p0, rs), Ex.rises([p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h0, Ta.both(Ex.rise_page(p1, rs), Ex.rises([p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h1, Ta.both(Ex.rise_page(p2, rs), Ex.rises([p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h2, Ta.both(Ex.rise_page(p3, rs), Ex.rises([p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h3, Ta.both(Ex.rise_page(p4, rs), Ex.rises([p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h4, Ta.both(Ex.rise_page(p5, rs), Ex.rises([p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h5, Ta.both(Ex.rise_page(p6, rs), Ex.rises([p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h6, Ta.both(Ex.rise_page(p7, rs), Ex.rises([p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h7, Ta.both(Ex.rise_page(p8, rs), Ex.rises([p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h8, Ta.both(Ex.rise_page(p9, rs), Ex.rises([p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h9, Ta.both(Ex.rise_page(p10, rs), Ex.rises([p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h10, Ta.both(Ex.rise_page(p11, rs), Ex.rises([p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h11, Ta.both(Ex.rise_page(p12, rs), Ex.rises([p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h12, Ta.both(Ex.rise_page(p13, rs), Ex.rises([p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h13, Ta.both(Ex.rise_page(p14, rs), Ex.rises([p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h14, Ta.both(Ex.rise_page(p15, rs), Ex.rises([p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h15, Ta.both(Ex.rise_page(p16, rs), Ex.rises([p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h16, Ta.both(Ex.rise_page(p17, rs), Ex.rises([p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h17, Ta.both(Ex.rise_page(p18, rs), Ex.rises([p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h18, Ta.both(Ex.rise_page(p19, rs), Ex.rises([p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h19, Ta.both(Ex.rise_page(p20, rs), Ex.rises([p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h20, Ta.both(Ex.rise_page(p21, rs), Ex.rises([p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h21, Ta.both(Ex.rise_page(p22, rs), Ex.rises([p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h22, Ta.both(Ex.rise_page(p23, rs), Ex.rises([p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h23, Ta.both(Ex.rise_page(p24, rs), Ex.rises([p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h24, Ta.both(Ex.rise_page(p25, rs), Ex.rises([p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h25, Ta.both(Ex.rise_page(p26, rs), Ex.rises([p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h26, Ta.both(Ex.rise_page(p27, rs), Ex.rises([p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h27, Ta.both(Ex.rise_page(p28, rs), Ex.rises([p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h28, Ta.both(Ex.rise_page(p29, rs), Ex.rises([p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h29, Ta.both(Ex.rise_page(p30, rs), Ex.rises([p31, p32, p33, p34, p35, p36, p37, p38, p39], rs), h30, Ta.both(Ex.rise_page(p31, rs), Ex.rises([p32, p33, p34, p35, p36, p37, p38, p39], rs), h31, Ta.both(Ex.rise_page(p32, rs), Ex.rises([p33, p34, p35, p36, p37, p38, p39], rs), h32, Ta.both(Ex.rise_page(p33, rs), Ex.rises([p34, p35, p36, p37, p38, p39], rs), h33, Ta.both(Ex.rise_page(p34, rs), Ex.rises([p35, p36, p37, p38, p39], rs), h34, Ta.both(Ex.rise_page(p35, rs), Ex.rises([p36, p37, p38, p39], rs), h35, Ta.both(Ex.rise_page(p36, rs), Ex.rises([p37, p38, p39], rs), h36, Ta.both(Ex.rise_page(p37, rs), Ex.rises([p38, p39], rs), h37, Ta.both(Ex.rise_page(p38, rs), Ex.rises([p39], rs), h38, Ta.both(Ex.rise_page(p39, rs), Ex.rises([], rs), h39, {==}))))))))))))))))))))))))))))))))))))))))

def slow_rises() -> M.Yes(Ex.rises(Ts.slow(), Ts.slow())):
  all_up(Ts.slow_0(), Ts.slow_1(), Ts.slow_2(), Ts.slow_3(), Ts.slow_4(), Ts.slow_5(), Ts.slow_6(), Ts.slow_7(), Ts.slow_8(), Ts.slow_9(), Ts.slow_10(), Ts.slow_11(), Ts.slow_12(), Ts.slow_13(), Ts.slow_14(), Ts.slow_15(), Ts.slow_16(), Ts.slow_17(), Ts.slow_18(), Ts.slow_19(), Ts.slow_20(), Ts.slow_21(), Ts.slow_22(), Ts.slow_23(), Ts.slow_24(), Ts.slow_25(), Ts.slow_26(), Ts.slow_27(), Ts.slow_28(), Ts.slow_29(), Ts.slow_30(), Ts.slow_31(), Ts.slow_32(), Ts.slow_33(), Ts.slow_34(), Ts.slow_35(), Ts.slow_36(), Ts.slow_37(), Ts.slow_38(), Ts.slow_39(), Ts.slow(), {==}, up_0(), up_1(), up_2(), up_3(), up_4(), up_5(), up_6(), up_7(), up_8(), up_9(), up_10(), up_11(), up_12(), up_13(), up_14(), up_15(), up_16(), up_17(), up_18(), up_19(), up_20(), up_21(), up_22(), up_23(), up_24(), up_25(), up_26(), up_27(), up_28(), up_29(), up_30(), up_31(), up_32(), up_33(), up_34(), up_35(), up_36(), up_37(), up_38(), up_39())
