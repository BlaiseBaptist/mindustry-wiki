import Base
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyRoll.bend as Ro
import ./PyraBelt.bend as Be
import ./PyraSlow.bend as Sl
import ./PyraTable.bend as Ta

# The two belts of the prints for many pulverizers: titanium in, plain conveyors
# out. Written by explore/pulver/many/proof/lists.py and pre.py.

def rises_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +c: Nat, +h: M.Yes(Mb.rises(xs, rs, c)), +i: M.Yes(Mb.rises(ys, rs, c))) -> M.Yes(Mb.rises(List.append(&2, Ta.Row, xs, ys), rs, c)):
  match xs:
    case Nil{}:
      i
    case Con{+r, +t}:
      Ta.both(Mb.rise(r, rs, c), Mb.rises(List.append(&2, Ta.Row, t, ys), rs, c), M.left(Mb.rise(r, rs, c), Mb.rises(t, rs, c), h), rises_join(t, ys, rs, c, M.right(Mb.rise(r, rs, c), Mb.rises(t, rs, c), h), i))

# The two facts together, for any table: on the tables themselves the kernel would run out of fuel.
def road(+rs: +List<Ta.Page>, +sp: U32, +most: Nat, +c: Nat, +a: M.Yes(Ta.pages_fine(rs, rs, sp, most, True{})), +b: M.Yes(Mb.all_rise(rs, rs, c))) -> Mb.Road(rs, sp, most, c):
  (a, b)

def page2(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +e: {Ta.Page{List.append(&2, Ta.Row, c0, c1)} == p : Ta.Page}, +h0: M.Yes(Mb.rises(c0, rs, c)), +h1: M.Yes(Mb.rises(c1, rs, c))) -> M.Yes(Mb.page_rises(p, rs, c)):
  %e : M.Yes(Mb.page_rises(_, rs, c))
  rises_join(c0, c1, rs, c, h0, h1)

def page3(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, c2))} == p : Ta.Page}, +h0: M.Yes(Mb.rises(c0, rs, c)), +h1: M.Yes(Mb.rises(c1, rs, c)), +h2: M.Yes(Mb.rises(c2, rs, c))) -> M.Yes(Mb.page_rises(p, rs, c)):
  %e : M.Yes(Mb.page_rises(_, rs, c))
  rises_join(c0, List.append(&2, Ta.Row, c1, c2), rs, c, h0, rises_join(c1, c2, rs, c, h1, h2))

def page5(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +c3: +List<Ta.Row>, +c4: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))))} == p : Ta.Page}, +h0: M.Yes(Mb.rises(c0, rs, c)), +h1: M.Yes(Mb.rises(c1, rs, c)), +h2: M.Yes(Mb.rises(c2, rs, c)), +h3: M.Yes(Mb.rises(c3, rs, c)), +h4: M.Yes(Mb.rises(c4, rs, c))) -> M.Yes(Mb.page_rises(p, rs, c)):
  %e : M.Yes(Mb.page_rises(_, rs, c))
  rises_join(c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))), rs, c, h0, rises_join(c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4)), rs, c, h1, rises_join(c2, List.append(&2, Ta.Row, c3, c4), rs, c, h2, rises_join(c3, c4, rs, c, h3, h4))))

def ins_up_0_0() -> M.Yes(Mb.rises(Be.ins_0_0(), Be.ins(), 5n)):
  {==}

def ins_up_0_1() -> M.Yes(Mb.rises(Be.ins_0_1(), Be.ins(), 5n)):
  {==}

def ins_up_0_2() -> M.Yes(Mb.rises(Be.ins_0_2(), Be.ins(), 5n)):
  {==}

def ins_up_0_3() -> M.Yes(Mb.rises(Be.ins_0_3(), Be.ins(), 5n)):
  {==}

def ins_up_0_4() -> M.Yes(Mb.rises(Be.ins_0_4(), Be.ins(), 5n)):
  {==}

def ins_up_0() -> M.Yes(Mb.page_rises(Be.ins_0(), Be.ins(), 5n)):
  page5(Be.ins_0_0(), Be.ins_0_1(), Be.ins_0_2(), Be.ins_0_3(), Be.ins_0_4(), Be.ins_0(), Be.ins(), 5n, {==}, ins_up_0_0(), ins_up_0_1(), ins_up_0_2(), ins_up_0_3(), ins_up_0_4())

def ins_up_1_0() -> M.Yes(Mb.rises(Be.ins_1_0(), Be.ins(), 5n)):
  {==}

def ins_up_1_1() -> M.Yes(Mb.rises(Be.ins_1_1(), Be.ins(), 5n)):
  {==}

def ins_up_1_2() -> M.Yes(Mb.rises(Be.ins_1_2(), Be.ins(), 5n)):
  {==}

def ins_up_1_3() -> M.Yes(Mb.rises(Be.ins_1_3(), Be.ins(), 5n)):
  {==}

def ins_up_1_4() -> M.Yes(Mb.rises(Be.ins_1_4(), Be.ins(), 5n)):
  {==}

def ins_up_1() -> M.Yes(Mb.page_rises(Be.ins_1(), Be.ins(), 5n)):
  page5(Be.ins_1_0(), Be.ins_1_1(), Be.ins_1_2(), Be.ins_1_3(), Be.ins_1_4(), Be.ins_1(), Be.ins(), 5n, {==}, ins_up_1_0(), ins_up_1_1(), ins_up_1_2(), ins_up_1_3(), ins_up_1_4())

def ins_up_2_0() -> M.Yes(Mb.rises(Be.ins_2_0(), Be.ins(), 5n)):
  {==}

def ins_up_2_1() -> M.Yes(Mb.rises(Be.ins_2_1(), Be.ins(), 5n)):
  {==}

def ins_up_2_2() -> M.Yes(Mb.rises(Be.ins_2_2(), Be.ins(), 5n)):
  {==}

def ins_up_2_3() -> M.Yes(Mb.rises(Be.ins_2_3(), Be.ins(), 5n)):
  {==}

def ins_up_2_4() -> M.Yes(Mb.rises(Be.ins_2_4(), Be.ins(), 5n)):
  {==}

def ins_up_2() -> M.Yes(Mb.page_rises(Be.ins_2(), Be.ins(), 5n)):
  page5(Be.ins_2_0(), Be.ins_2_1(), Be.ins_2_2(), Be.ins_2_3(), Be.ins_2_4(), Be.ins_2(), Be.ins(), 5n, {==}, ins_up_2_0(), ins_up_2_1(), ins_up_2_2(), ins_up_2_3(), ins_up_2_4())

def ins_up_3_0() -> M.Yes(Mb.rises(Be.ins_3_0(), Be.ins(), 5n)):
  {==}

def ins_up_3_1() -> M.Yes(Mb.rises(Be.ins_3_1(), Be.ins(), 5n)):
  {==}

def ins_up_3_2() -> M.Yes(Mb.rises(Be.ins_3_2(), Be.ins(), 5n)):
  {==}

def ins_up_3_3() -> M.Yes(Mb.rises(Be.ins_3_3(), Be.ins(), 5n)):
  {==}

def ins_up_3_4() -> M.Yes(Mb.rises(Be.ins_3_4(), Be.ins(), 5n)):
  {==}

def ins_up_3() -> M.Yes(Mb.page_rises(Be.ins_3(), Be.ins(), 5n)):
  page5(Be.ins_3_0(), Be.ins_3_1(), Be.ins_3_2(), Be.ins_3_3(), Be.ins_3_4(), Be.ins_3(), Be.ins(), 5n, {==}, ins_up_3_0(), ins_up_3_1(), ins_up_3_2(), ins_up_3_3(), ins_up_3_4())

def ins_up_4_0() -> M.Yes(Mb.rises(Be.ins_4_0(), Be.ins(), 5n)):
  {==}

def ins_up_4_1() -> M.Yes(Mb.rises(Be.ins_4_1(), Be.ins(), 5n)):
  {==}

def ins_up_4_2() -> M.Yes(Mb.rises(Be.ins_4_2(), Be.ins(), 5n)):
  {==}

def ins_up_4_3() -> M.Yes(Mb.rises(Be.ins_4_3(), Be.ins(), 5n)):
  {==}

def ins_up_4_4() -> M.Yes(Mb.rises(Be.ins_4_4(), Be.ins(), 5n)):
  {==}

def ins_up_4() -> M.Yes(Mb.page_rises(Be.ins_4(), Be.ins(), 5n)):
  page5(Be.ins_4_0(), Be.ins_4_1(), Be.ins_4_2(), Be.ins_4_3(), Be.ins_4_4(), Be.ins_4(), Be.ins(), 5n, {==}, ins_up_4_0(), ins_up_4_1(), ins_up_4_2(), ins_up_4_3(), ins_up_4_4())

def ins_up_5_0() -> M.Yes(Mb.rises(Be.ins_5_0(), Be.ins(), 5n)):
  {==}

def ins_up_5_1() -> M.Yes(Mb.rises(Be.ins_5_1(), Be.ins(), 5n)):
  {==}

def ins_up_5_2() -> M.Yes(Mb.rises(Be.ins_5_2(), Be.ins(), 5n)):
  {==}

def ins_up_5_3() -> M.Yes(Mb.rises(Be.ins_5_3(), Be.ins(), 5n)):
  {==}

def ins_up_5_4() -> M.Yes(Mb.rises(Be.ins_5_4(), Be.ins(), 5n)):
  {==}

def ins_up_5() -> M.Yes(Mb.page_rises(Be.ins_5(), Be.ins(), 5n)):
  page5(Be.ins_5_0(), Be.ins_5_1(), Be.ins_5_2(), Be.ins_5_3(), Be.ins_5_4(), Be.ins_5(), Be.ins(), 5n, {==}, ins_up_5_0(), ins_up_5_1(), ins_up_5_2(), ins_up_5_3(), ins_up_5_4())

def ins_up_6_0() -> M.Yes(Mb.rises(Be.ins_6_0(), Be.ins(), 5n)):
  {==}

def ins_up_6_1() -> M.Yes(Mb.rises(Be.ins_6_1(), Be.ins(), 5n)):
  {==}

def ins_up_6_2() -> M.Yes(Mb.rises(Be.ins_6_2(), Be.ins(), 5n)):
  {==}

def ins_up_6_3() -> M.Yes(Mb.rises(Be.ins_6_3(), Be.ins(), 5n)):
  {==}

def ins_up_6_4() -> M.Yes(Mb.rises(Be.ins_6_4(), Be.ins(), 5n)):
  {==}

def ins_up_6() -> M.Yes(Mb.page_rises(Be.ins_6(), Be.ins(), 5n)):
  page5(Be.ins_6_0(), Be.ins_6_1(), Be.ins_6_2(), Be.ins_6_3(), Be.ins_6_4(), Be.ins_6(), Be.ins(), 5n, {==}, ins_up_6_0(), ins_up_6_1(), ins_up_6_2(), ins_up_6_3(), ins_up_6_4())

def ins_up_7_0() -> M.Yes(Mb.rises(Be.ins_7_0(), Be.ins(), 5n)):
  {==}

def ins_up_7_1() -> M.Yes(Mb.rises(Be.ins_7_1(), Be.ins(), 5n)):
  {==}

def ins_up_7_2() -> M.Yes(Mb.rises(Be.ins_7_2(), Be.ins(), 5n)):
  {==}

def ins_up_7_3() -> M.Yes(Mb.rises(Be.ins_7_3(), Be.ins(), 5n)):
  {==}

def ins_up_7_4() -> M.Yes(Mb.rises(Be.ins_7_4(), Be.ins(), 5n)):
  {==}

def ins_up_7() -> M.Yes(Mb.page_rises(Be.ins_7(), Be.ins(), 5n)):
  page5(Be.ins_7_0(), Be.ins_7_1(), Be.ins_7_2(), Be.ins_7_3(), Be.ins_7_4(), Be.ins_7(), Be.ins(), 5n, {==}, ins_up_7_0(), ins_up_7_1(), ins_up_7_2(), ins_up_7_3(), ins_up_7_4())

def ins_up_8_0() -> M.Yes(Mb.rises(Be.ins_8_0(), Be.ins(), 5n)):
  {==}

def ins_up_8_1() -> M.Yes(Mb.rises(Be.ins_8_1(), Be.ins(), 5n)):
  {==}

def ins_up_8_2() -> M.Yes(Mb.rises(Be.ins_8_2(), Be.ins(), 5n)):
  {==}

def ins_up_8_3() -> M.Yes(Mb.rises(Be.ins_8_3(), Be.ins(), 5n)):
  {==}

def ins_up_8_4() -> M.Yes(Mb.rises(Be.ins_8_4(), Be.ins(), 5n)):
  {==}

def ins_up_8() -> M.Yes(Mb.page_rises(Be.ins_8(), Be.ins(), 5n)):
  page5(Be.ins_8_0(), Be.ins_8_1(), Be.ins_8_2(), Be.ins_8_3(), Be.ins_8_4(), Be.ins_8(), Be.ins(), 5n, {==}, ins_up_8_0(), ins_up_8_1(), ins_up_8_2(), ins_up_8_3(), ins_up_8_4())

def ins_up_9_0() -> M.Yes(Mb.rises(Be.ins_9_0(), Be.ins(), 5n)):
  {==}

def ins_up_9_1() -> M.Yes(Mb.rises(Be.ins_9_1(), Be.ins(), 5n)):
  {==}

def ins_up_9_2() -> M.Yes(Mb.rises(Be.ins_9_2(), Be.ins(), 5n)):
  {==}

def ins_up_9() -> M.Yes(Mb.page_rises(Be.ins_9(), Be.ins(), 5n)):
  page3(Be.ins_9_0(), Be.ins_9_1(), Be.ins_9_2(), Be.ins_9(), Be.ins(), 5n, {==}, ins_up_9_0(), ins_up_9_1(), ins_up_9_2())

def ins_rise_in(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +qs: +List<Ta.Page>, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == qs : +List<Ta.Page>}, +h0: M.Yes(Mb.page_rises(p0, rs, c)), +h1: M.Yes(Mb.page_rises(p1, rs, c)), +h2: M.Yes(Mb.page_rises(p2, rs, c)), +h3: M.Yes(Mb.page_rises(p3, rs, c)), +h4: M.Yes(Mb.page_rises(p4, rs, c)), +h5: M.Yes(Mb.page_rises(p5, rs, c)), +h6: M.Yes(Mb.page_rises(p6, rs, c)), +h7: M.Yes(Mb.page_rises(p7, rs, c)), +h8: M.Yes(Mb.page_rises(p8, rs, c)), +h9: M.Yes(Mb.page_rises(p9, rs, c))) -> M.Yes(Mb.all_rise(qs, rs, c)):
  %e : M.Yes(Mb.all_rise(_, rs, c))
  Ta.both(Mb.page_rises(p0, rs, c), Mb.all_rise([p1, p2, p3, p4, p5, p6, p7, p8, p9], rs, c), h0, Ta.both(Mb.page_rises(p1, rs, c), Mb.all_rise([p2, p3, p4, p5, p6, p7, p8, p9], rs, c), h1, Ta.both(Mb.page_rises(p2, rs, c), Mb.all_rise([p3, p4, p5, p6, p7, p8, p9], rs, c), h2, Ta.both(Mb.page_rises(p3, rs, c), Mb.all_rise([p4, p5, p6, p7, p8, p9], rs, c), h3, Ta.both(Mb.page_rises(p4, rs, c), Mb.all_rise([p5, p6, p7, p8, p9], rs, c), h4, Ta.both(Mb.page_rises(p5, rs, c), Mb.all_rise([p6, p7, p8, p9], rs, c), h5, Ta.both(Mb.page_rises(p6, rs, c), Mb.all_rise([p7, p8, p9], rs, c), h6, Ta.both(Mb.page_rises(p7, rs, c), Mb.all_rise([p8, p9], rs, c), h7, Ta.both(Mb.page_rises(p8, rs, c), Mb.all_rise([p9], rs, c), h8, Ta.both(Mb.page_rises(p9, rs, c), Mb.all_rise([], rs, c), h9, {==}))))))))))

def ins_rise(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == rs : +List<Ta.Page>}, +h0: M.Yes(Mb.page_rises(p0, rs, c)), +h1: M.Yes(Mb.page_rises(p1, rs, c)), +h2: M.Yes(Mb.page_rises(p2, rs, c)), +h3: M.Yes(Mb.page_rises(p3, rs, c)), +h4: M.Yes(Mb.page_rises(p4, rs, c)), +h5: M.Yes(Mb.page_rises(p5, rs, c)), +h6: M.Yes(Mb.page_rises(p6, rs, c)), +h7: M.Yes(Mb.page_rises(p7, rs, c)), +h8: M.Yes(Mb.page_rises(p8, rs, c)), +h9: M.Yes(Mb.page_rises(p9, rs, c))) -> M.Yes(Mb.all_rise(rs, rs, c)):
  ins_rise_in(p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, rs, c, rs, e, h0, h1, h2, h3, h4, h5, h6, h7, h8, h9)

def ins_all() -> {[Be.ins_0(), Be.ins_1(), Be.ins_2(), Be.ins_3(), Be.ins_4(), Be.ins_5(), Be.ins_6(), Be.ins_7(), Be.ins_8(), Be.ins_9()] == Be.ins() : +List<Ta.Page>}:
  {==}

def ins_up() -> M.Yes(Mb.all_rise(Be.ins(), Be.ins(), 5n)):
  ins_rise(Be.ins_0(), Be.ins_1(), Be.ins_2(), Be.ins_3(), Be.ins_4(), Be.ins_5(), Be.ins_6(), Be.ins_7(), Be.ins_8(), Be.ins_9(), Be.ins(), 5n, ins_all(), ins_up_0(), ins_up_1(), ins_up_2(), ins_up_3(), ins_up_4(), ins_up_5(), ins_up_6(), ins_up_7(), ins_up_8(), ins_up_9())

def fast_road() -> Mb.Road(Be.ins(), 43003360, 15n, 5n):
  road(Be.ins(), 43003360, 15n, 5n, Be.ins_closed(), ins_up())

def fast_clear() -> Ro.Clear(Be.ins()):
  ({==}, {==})

def slow_up_0_0() -> M.Yes(Mb.rises(Sl.slow_0_0(), Sl.slow(), 12n)):
  {==}

def slow_up_0_1() -> M.Yes(Mb.rises(Sl.slow_0_1(), Sl.slow(), 12n)):
  {==}

def slow_up_0_2() -> M.Yes(Mb.rises(Sl.slow_0_2(), Sl.slow(), 12n)):
  {==}

def slow_up_0_3() -> M.Yes(Mb.rises(Sl.slow_0_3(), Sl.slow(), 12n)):
  {==}

def slow_up_0_4() -> M.Yes(Mb.rises(Sl.slow_0_4(), Sl.slow(), 12n)):
  {==}

def slow_up_0() -> M.Yes(Mb.page_rises(Sl.slow_0(), Sl.slow(), 12n)):
  page5(Sl.slow_0_0(), Sl.slow_0_1(), Sl.slow_0_2(), Sl.slow_0_3(), Sl.slow_0_4(), Sl.slow_0(), Sl.slow(), 12n, {==}, slow_up_0_0(), slow_up_0_1(), slow_up_0_2(), slow_up_0_3(), slow_up_0_4())

def slow_up_1_0() -> M.Yes(Mb.rises(Sl.slow_1_0(), Sl.slow(), 12n)):
  {==}

def slow_up_1_1() -> M.Yes(Mb.rises(Sl.slow_1_1(), Sl.slow(), 12n)):
  {==}

def slow_up_1_2() -> M.Yes(Mb.rises(Sl.slow_1_2(), Sl.slow(), 12n)):
  {==}

def slow_up_1_3() -> M.Yes(Mb.rises(Sl.slow_1_3(), Sl.slow(), 12n)):
  {==}

def slow_up_1_4() -> M.Yes(Mb.rises(Sl.slow_1_4(), Sl.slow(), 12n)):
  {==}

def slow_up_1() -> M.Yes(Mb.page_rises(Sl.slow_1(), Sl.slow(), 12n)):
  page5(Sl.slow_1_0(), Sl.slow_1_1(), Sl.slow_1_2(), Sl.slow_1_3(), Sl.slow_1_4(), Sl.slow_1(), Sl.slow(), 12n, {==}, slow_up_1_0(), slow_up_1_1(), slow_up_1_2(), slow_up_1_3(), slow_up_1_4())

def slow_up_2_0() -> M.Yes(Mb.rises(Sl.slow_2_0(), Sl.slow(), 12n)):
  {==}

def slow_up_2_1() -> M.Yes(Mb.rises(Sl.slow_2_1(), Sl.slow(), 12n)):
  {==}

def slow_up_2_2() -> M.Yes(Mb.rises(Sl.slow_2_2(), Sl.slow(), 12n)):
  {==}

def slow_up_2_3() -> M.Yes(Mb.rises(Sl.slow_2_3(), Sl.slow(), 12n)):
  {==}

def slow_up_2_4() -> M.Yes(Mb.rises(Sl.slow_2_4(), Sl.slow(), 12n)):
  {==}

def slow_up_2() -> M.Yes(Mb.page_rises(Sl.slow_2(), Sl.slow(), 12n)):
  page5(Sl.slow_2_0(), Sl.slow_2_1(), Sl.slow_2_2(), Sl.slow_2_3(), Sl.slow_2_4(), Sl.slow_2(), Sl.slow(), 12n, {==}, slow_up_2_0(), slow_up_2_1(), slow_up_2_2(), slow_up_2_3(), slow_up_2_4())

def slow_up_3_0() -> M.Yes(Mb.rises(Sl.slow_3_0(), Sl.slow(), 12n)):
  {==}

def slow_up_3_1() -> M.Yes(Mb.rises(Sl.slow_3_1(), Sl.slow(), 12n)):
  {==}

def slow_up_3_2() -> M.Yes(Mb.rises(Sl.slow_3_2(), Sl.slow(), 12n)):
  {==}

def slow_up_3_3() -> M.Yes(Mb.rises(Sl.slow_3_3(), Sl.slow(), 12n)):
  {==}

def slow_up_3_4() -> M.Yes(Mb.rises(Sl.slow_3_4(), Sl.slow(), 12n)):
  {==}

def slow_up_3() -> M.Yes(Mb.page_rises(Sl.slow_3(), Sl.slow(), 12n)):
  page5(Sl.slow_3_0(), Sl.slow_3_1(), Sl.slow_3_2(), Sl.slow_3_3(), Sl.slow_3_4(), Sl.slow_3(), Sl.slow(), 12n, {==}, slow_up_3_0(), slow_up_3_1(), slow_up_3_2(), slow_up_3_3(), slow_up_3_4())

def slow_up_4_0() -> M.Yes(Mb.rises(Sl.slow_4_0(), Sl.slow(), 12n)):
  {==}

def slow_up_4_1() -> M.Yes(Mb.rises(Sl.slow_4_1(), Sl.slow(), 12n)):
  {==}

def slow_up_4_2() -> M.Yes(Mb.rises(Sl.slow_4_2(), Sl.slow(), 12n)):
  {==}

def slow_up_4_3() -> M.Yes(Mb.rises(Sl.slow_4_3(), Sl.slow(), 12n)):
  {==}

def slow_up_4_4() -> M.Yes(Mb.rises(Sl.slow_4_4(), Sl.slow(), 12n)):
  {==}

def slow_up_4() -> M.Yes(Mb.page_rises(Sl.slow_4(), Sl.slow(), 12n)):
  page5(Sl.slow_4_0(), Sl.slow_4_1(), Sl.slow_4_2(), Sl.slow_4_3(), Sl.slow_4_4(), Sl.slow_4(), Sl.slow(), 12n, {==}, slow_up_4_0(), slow_up_4_1(), slow_up_4_2(), slow_up_4_3(), slow_up_4_4())

def slow_up_5_0() -> M.Yes(Mb.rises(Sl.slow_5_0(), Sl.slow(), 12n)):
  {==}

def slow_up_5_1() -> M.Yes(Mb.rises(Sl.slow_5_1(), Sl.slow(), 12n)):
  {==}

def slow_up_5_2() -> M.Yes(Mb.rises(Sl.slow_5_2(), Sl.slow(), 12n)):
  {==}

def slow_up_5_3() -> M.Yes(Mb.rises(Sl.slow_5_3(), Sl.slow(), 12n)):
  {==}

def slow_up_5_4() -> M.Yes(Mb.rises(Sl.slow_5_4(), Sl.slow(), 12n)):
  {==}

def slow_up_5() -> M.Yes(Mb.page_rises(Sl.slow_5(), Sl.slow(), 12n)):
  page5(Sl.slow_5_0(), Sl.slow_5_1(), Sl.slow_5_2(), Sl.slow_5_3(), Sl.slow_5_4(), Sl.slow_5(), Sl.slow(), 12n, {==}, slow_up_5_0(), slow_up_5_1(), slow_up_5_2(), slow_up_5_3(), slow_up_5_4())

def slow_up_6_0() -> M.Yes(Mb.rises(Sl.slow_6_0(), Sl.slow(), 12n)):
  {==}

def slow_up_6_1() -> M.Yes(Mb.rises(Sl.slow_6_1(), Sl.slow(), 12n)):
  {==}

def slow_up_6_2() -> M.Yes(Mb.rises(Sl.slow_6_2(), Sl.slow(), 12n)):
  {==}

def slow_up_6_3() -> M.Yes(Mb.rises(Sl.slow_6_3(), Sl.slow(), 12n)):
  {==}

def slow_up_6_4() -> M.Yes(Mb.rises(Sl.slow_6_4(), Sl.slow(), 12n)):
  {==}

def slow_up_6() -> M.Yes(Mb.page_rises(Sl.slow_6(), Sl.slow(), 12n)):
  page5(Sl.slow_6_0(), Sl.slow_6_1(), Sl.slow_6_2(), Sl.slow_6_3(), Sl.slow_6_4(), Sl.slow_6(), Sl.slow(), 12n, {==}, slow_up_6_0(), slow_up_6_1(), slow_up_6_2(), slow_up_6_3(), slow_up_6_4())

def slow_up_7_0() -> M.Yes(Mb.rises(Sl.slow_7_0(), Sl.slow(), 12n)):
  {==}

def slow_up_7_1() -> M.Yes(Mb.rises(Sl.slow_7_1(), Sl.slow(), 12n)):
  {==}

def slow_up_7_2() -> M.Yes(Mb.rises(Sl.slow_7_2(), Sl.slow(), 12n)):
  {==}

def slow_up_7_3() -> M.Yes(Mb.rises(Sl.slow_7_3(), Sl.slow(), 12n)):
  {==}

def slow_up_7_4() -> M.Yes(Mb.rises(Sl.slow_7_4(), Sl.slow(), 12n)):
  {==}

def slow_up_7() -> M.Yes(Mb.page_rises(Sl.slow_7(), Sl.slow(), 12n)):
  page5(Sl.slow_7_0(), Sl.slow_7_1(), Sl.slow_7_2(), Sl.slow_7_3(), Sl.slow_7_4(), Sl.slow_7(), Sl.slow(), 12n, {==}, slow_up_7_0(), slow_up_7_1(), slow_up_7_2(), slow_up_7_3(), slow_up_7_4())

def slow_up_8_0() -> M.Yes(Mb.rises(Sl.slow_8_0(), Sl.slow(), 12n)):
  {==}

def slow_up_8_1() -> M.Yes(Mb.rises(Sl.slow_8_1(), Sl.slow(), 12n)):
  {==}

def slow_up_8_2() -> M.Yes(Mb.rises(Sl.slow_8_2(), Sl.slow(), 12n)):
  {==}

def slow_up_8_3() -> M.Yes(Mb.rises(Sl.slow_8_3(), Sl.slow(), 12n)):
  {==}

def slow_up_8_4() -> M.Yes(Mb.rises(Sl.slow_8_4(), Sl.slow(), 12n)):
  {==}

def slow_up_8() -> M.Yes(Mb.page_rises(Sl.slow_8(), Sl.slow(), 12n)):
  page5(Sl.slow_8_0(), Sl.slow_8_1(), Sl.slow_8_2(), Sl.slow_8_3(), Sl.slow_8_4(), Sl.slow_8(), Sl.slow(), 12n, {==}, slow_up_8_0(), slow_up_8_1(), slow_up_8_2(), slow_up_8_3(), slow_up_8_4())

def slow_up_9_0() -> M.Yes(Mb.rises(Sl.slow_9_0(), Sl.slow(), 12n)):
  {==}

def slow_up_9_1() -> M.Yes(Mb.rises(Sl.slow_9_1(), Sl.slow(), 12n)):
  {==}

def slow_up_9_2() -> M.Yes(Mb.rises(Sl.slow_9_2(), Sl.slow(), 12n)):
  {==}

def slow_up_9_3() -> M.Yes(Mb.rises(Sl.slow_9_3(), Sl.slow(), 12n)):
  {==}

def slow_up_9_4() -> M.Yes(Mb.rises(Sl.slow_9_4(), Sl.slow(), 12n)):
  {==}

def slow_up_9() -> M.Yes(Mb.page_rises(Sl.slow_9(), Sl.slow(), 12n)):
  page5(Sl.slow_9_0(), Sl.slow_9_1(), Sl.slow_9_2(), Sl.slow_9_3(), Sl.slow_9_4(), Sl.slow_9(), Sl.slow(), 12n, {==}, slow_up_9_0(), slow_up_9_1(), slow_up_9_2(), slow_up_9_3(), slow_up_9_4())

def slow_up_10_0() -> M.Yes(Mb.rises(Sl.slow_10_0(), Sl.slow(), 12n)):
  {==}

def slow_up_10_1() -> M.Yes(Mb.rises(Sl.slow_10_1(), Sl.slow(), 12n)):
  {==}

def slow_up_10_2() -> M.Yes(Mb.rises(Sl.slow_10_2(), Sl.slow(), 12n)):
  {==}

def slow_up_10_3() -> M.Yes(Mb.rises(Sl.slow_10_3(), Sl.slow(), 12n)):
  {==}

def slow_up_10_4() -> M.Yes(Mb.rises(Sl.slow_10_4(), Sl.slow(), 12n)):
  {==}

def slow_up_10() -> M.Yes(Mb.page_rises(Sl.slow_10(), Sl.slow(), 12n)):
  page5(Sl.slow_10_0(), Sl.slow_10_1(), Sl.slow_10_2(), Sl.slow_10_3(), Sl.slow_10_4(), Sl.slow_10(), Sl.slow(), 12n, {==}, slow_up_10_0(), slow_up_10_1(), slow_up_10_2(), slow_up_10_3(), slow_up_10_4())

def slow_up_11_0() -> M.Yes(Mb.rises(Sl.slow_11_0(), Sl.slow(), 12n)):
  {==}

def slow_up_11_1() -> M.Yes(Mb.rises(Sl.slow_11_1(), Sl.slow(), 12n)):
  {==}

def slow_up_11_2() -> M.Yes(Mb.rises(Sl.slow_11_2(), Sl.slow(), 12n)):
  {==}

def slow_up_11_3() -> M.Yes(Mb.rises(Sl.slow_11_3(), Sl.slow(), 12n)):
  {==}

def slow_up_11_4() -> M.Yes(Mb.rises(Sl.slow_11_4(), Sl.slow(), 12n)):
  {==}

def slow_up_11() -> M.Yes(Mb.page_rises(Sl.slow_11(), Sl.slow(), 12n)):
  page5(Sl.slow_11_0(), Sl.slow_11_1(), Sl.slow_11_2(), Sl.slow_11_3(), Sl.slow_11_4(), Sl.slow_11(), Sl.slow(), 12n, {==}, slow_up_11_0(), slow_up_11_1(), slow_up_11_2(), slow_up_11_3(), slow_up_11_4())

def slow_up_12_0() -> M.Yes(Mb.rises(Sl.slow_12_0(), Sl.slow(), 12n)):
  {==}

def slow_up_12_1() -> M.Yes(Mb.rises(Sl.slow_12_1(), Sl.slow(), 12n)):
  {==}

def slow_up_12_2() -> M.Yes(Mb.rises(Sl.slow_12_2(), Sl.slow(), 12n)):
  {==}

def slow_up_12_3() -> M.Yes(Mb.rises(Sl.slow_12_3(), Sl.slow(), 12n)):
  {==}

def slow_up_12_4() -> M.Yes(Mb.rises(Sl.slow_12_4(), Sl.slow(), 12n)):
  {==}

def slow_up_12() -> M.Yes(Mb.page_rises(Sl.slow_12(), Sl.slow(), 12n)):
  page5(Sl.slow_12_0(), Sl.slow_12_1(), Sl.slow_12_2(), Sl.slow_12_3(), Sl.slow_12_4(), Sl.slow_12(), Sl.slow(), 12n, {==}, slow_up_12_0(), slow_up_12_1(), slow_up_12_2(), slow_up_12_3(), slow_up_12_4())

def slow_up_13_0() -> M.Yes(Mb.rises(Sl.slow_13_0(), Sl.slow(), 12n)):
  {==}

def slow_up_13_1() -> M.Yes(Mb.rises(Sl.slow_13_1(), Sl.slow(), 12n)):
  {==}

def slow_up_13_2() -> M.Yes(Mb.rises(Sl.slow_13_2(), Sl.slow(), 12n)):
  {==}

def slow_up_13_3() -> M.Yes(Mb.rises(Sl.slow_13_3(), Sl.slow(), 12n)):
  {==}

def slow_up_13_4() -> M.Yes(Mb.rises(Sl.slow_13_4(), Sl.slow(), 12n)):
  {==}

def slow_up_13() -> M.Yes(Mb.page_rises(Sl.slow_13(), Sl.slow(), 12n)):
  page5(Sl.slow_13_0(), Sl.slow_13_1(), Sl.slow_13_2(), Sl.slow_13_3(), Sl.slow_13_4(), Sl.slow_13(), Sl.slow(), 12n, {==}, slow_up_13_0(), slow_up_13_1(), slow_up_13_2(), slow_up_13_3(), slow_up_13_4())

def slow_up_14_0() -> M.Yes(Mb.rises(Sl.slow_14_0(), Sl.slow(), 12n)):
  {==}

def slow_up_14_1() -> M.Yes(Mb.rises(Sl.slow_14_1(), Sl.slow(), 12n)):
  {==}

def slow_up_14_2() -> M.Yes(Mb.rises(Sl.slow_14_2(), Sl.slow(), 12n)):
  {==}

def slow_up_14_3() -> M.Yes(Mb.rises(Sl.slow_14_3(), Sl.slow(), 12n)):
  {==}

def slow_up_14_4() -> M.Yes(Mb.rises(Sl.slow_14_4(), Sl.slow(), 12n)):
  {==}

def slow_up_14() -> M.Yes(Mb.page_rises(Sl.slow_14(), Sl.slow(), 12n)):
  page5(Sl.slow_14_0(), Sl.slow_14_1(), Sl.slow_14_2(), Sl.slow_14_3(), Sl.slow_14_4(), Sl.slow_14(), Sl.slow(), 12n, {==}, slow_up_14_0(), slow_up_14_1(), slow_up_14_2(), slow_up_14_3(), slow_up_14_4())

def slow_up_15_0() -> M.Yes(Mb.rises(Sl.slow_15_0(), Sl.slow(), 12n)):
  {==}

def slow_up_15_1() -> M.Yes(Mb.rises(Sl.slow_15_1(), Sl.slow(), 12n)):
  {==}

def slow_up_15_2() -> M.Yes(Mb.rises(Sl.slow_15_2(), Sl.slow(), 12n)):
  {==}

def slow_up_15_3() -> M.Yes(Mb.rises(Sl.slow_15_3(), Sl.slow(), 12n)):
  {==}

def slow_up_15_4() -> M.Yes(Mb.rises(Sl.slow_15_4(), Sl.slow(), 12n)):
  {==}

def slow_up_15() -> M.Yes(Mb.page_rises(Sl.slow_15(), Sl.slow(), 12n)):
  page5(Sl.slow_15_0(), Sl.slow_15_1(), Sl.slow_15_2(), Sl.slow_15_3(), Sl.slow_15_4(), Sl.slow_15(), Sl.slow(), 12n, {==}, slow_up_15_0(), slow_up_15_1(), slow_up_15_2(), slow_up_15_3(), slow_up_15_4())

def slow_up_16_0() -> M.Yes(Mb.rises(Sl.slow_16_0(), Sl.slow(), 12n)):
  {==}

def slow_up_16_1() -> M.Yes(Mb.rises(Sl.slow_16_1(), Sl.slow(), 12n)):
  {==}

def slow_up_16_2() -> M.Yes(Mb.rises(Sl.slow_16_2(), Sl.slow(), 12n)):
  {==}

def slow_up_16_3() -> M.Yes(Mb.rises(Sl.slow_16_3(), Sl.slow(), 12n)):
  {==}

def slow_up_16_4() -> M.Yes(Mb.rises(Sl.slow_16_4(), Sl.slow(), 12n)):
  {==}

def slow_up_16() -> M.Yes(Mb.page_rises(Sl.slow_16(), Sl.slow(), 12n)):
  page5(Sl.slow_16_0(), Sl.slow_16_1(), Sl.slow_16_2(), Sl.slow_16_3(), Sl.slow_16_4(), Sl.slow_16(), Sl.slow(), 12n, {==}, slow_up_16_0(), slow_up_16_1(), slow_up_16_2(), slow_up_16_3(), slow_up_16_4())

def slow_up_17_0() -> M.Yes(Mb.rises(Sl.slow_17_0(), Sl.slow(), 12n)):
  {==}

def slow_up_17_1() -> M.Yes(Mb.rises(Sl.slow_17_1(), Sl.slow(), 12n)):
  {==}

def slow_up_17_2() -> M.Yes(Mb.rises(Sl.slow_17_2(), Sl.slow(), 12n)):
  {==}

def slow_up_17_3() -> M.Yes(Mb.rises(Sl.slow_17_3(), Sl.slow(), 12n)):
  {==}

def slow_up_17_4() -> M.Yes(Mb.rises(Sl.slow_17_4(), Sl.slow(), 12n)):
  {==}

def slow_up_17() -> M.Yes(Mb.page_rises(Sl.slow_17(), Sl.slow(), 12n)):
  page5(Sl.slow_17_0(), Sl.slow_17_1(), Sl.slow_17_2(), Sl.slow_17_3(), Sl.slow_17_4(), Sl.slow_17(), Sl.slow(), 12n, {==}, slow_up_17_0(), slow_up_17_1(), slow_up_17_2(), slow_up_17_3(), slow_up_17_4())

def slow_up_18_0() -> M.Yes(Mb.rises(Sl.slow_18_0(), Sl.slow(), 12n)):
  {==}

def slow_up_18_1() -> M.Yes(Mb.rises(Sl.slow_18_1(), Sl.slow(), 12n)):
  {==}

def slow_up_18_2() -> M.Yes(Mb.rises(Sl.slow_18_2(), Sl.slow(), 12n)):
  {==}

def slow_up_18_3() -> M.Yes(Mb.rises(Sl.slow_18_3(), Sl.slow(), 12n)):
  {==}

def slow_up_18_4() -> M.Yes(Mb.rises(Sl.slow_18_4(), Sl.slow(), 12n)):
  {==}

def slow_up_18() -> M.Yes(Mb.page_rises(Sl.slow_18(), Sl.slow(), 12n)):
  page5(Sl.slow_18_0(), Sl.slow_18_1(), Sl.slow_18_2(), Sl.slow_18_3(), Sl.slow_18_4(), Sl.slow_18(), Sl.slow(), 12n, {==}, slow_up_18_0(), slow_up_18_1(), slow_up_18_2(), slow_up_18_3(), slow_up_18_4())

def slow_up_19_0() -> M.Yes(Mb.rises(Sl.slow_19_0(), Sl.slow(), 12n)):
  {==}

def slow_up_19_1() -> M.Yes(Mb.rises(Sl.slow_19_1(), Sl.slow(), 12n)):
  {==}

def slow_up_19_2() -> M.Yes(Mb.rises(Sl.slow_19_2(), Sl.slow(), 12n)):
  {==}

def slow_up_19_3() -> M.Yes(Mb.rises(Sl.slow_19_3(), Sl.slow(), 12n)):
  {==}

def slow_up_19_4() -> M.Yes(Mb.rises(Sl.slow_19_4(), Sl.slow(), 12n)):
  {==}

def slow_up_19() -> M.Yes(Mb.page_rises(Sl.slow_19(), Sl.slow(), 12n)):
  page5(Sl.slow_19_0(), Sl.slow_19_1(), Sl.slow_19_2(), Sl.slow_19_3(), Sl.slow_19_4(), Sl.slow_19(), Sl.slow(), 12n, {==}, slow_up_19_0(), slow_up_19_1(), slow_up_19_2(), slow_up_19_3(), slow_up_19_4())

def slow_up_20_0() -> M.Yes(Mb.rises(Sl.slow_20_0(), Sl.slow(), 12n)):
  {==}

def slow_up_20_1() -> M.Yes(Mb.rises(Sl.slow_20_1(), Sl.slow(), 12n)):
  {==}

def slow_up_20_2() -> M.Yes(Mb.rises(Sl.slow_20_2(), Sl.slow(), 12n)):
  {==}

def slow_up_20_3() -> M.Yes(Mb.rises(Sl.slow_20_3(), Sl.slow(), 12n)):
  {==}

def slow_up_20_4() -> M.Yes(Mb.rises(Sl.slow_20_4(), Sl.slow(), 12n)):
  {==}

def slow_up_20() -> M.Yes(Mb.page_rises(Sl.slow_20(), Sl.slow(), 12n)):
  page5(Sl.slow_20_0(), Sl.slow_20_1(), Sl.slow_20_2(), Sl.slow_20_3(), Sl.slow_20_4(), Sl.slow_20(), Sl.slow(), 12n, {==}, slow_up_20_0(), slow_up_20_1(), slow_up_20_2(), slow_up_20_3(), slow_up_20_4())

def slow_up_21_0() -> M.Yes(Mb.rises(Sl.slow_21_0(), Sl.slow(), 12n)):
  {==}

def slow_up_21_1() -> M.Yes(Mb.rises(Sl.slow_21_1(), Sl.slow(), 12n)):
  {==}

def slow_up_21_2() -> M.Yes(Mb.rises(Sl.slow_21_2(), Sl.slow(), 12n)):
  {==}

def slow_up_21_3() -> M.Yes(Mb.rises(Sl.slow_21_3(), Sl.slow(), 12n)):
  {==}

def slow_up_21_4() -> M.Yes(Mb.rises(Sl.slow_21_4(), Sl.slow(), 12n)):
  {==}

def slow_up_21() -> M.Yes(Mb.page_rises(Sl.slow_21(), Sl.slow(), 12n)):
  page5(Sl.slow_21_0(), Sl.slow_21_1(), Sl.slow_21_2(), Sl.slow_21_3(), Sl.slow_21_4(), Sl.slow_21(), Sl.slow(), 12n, {==}, slow_up_21_0(), slow_up_21_1(), slow_up_21_2(), slow_up_21_3(), slow_up_21_4())

def slow_up_22_0() -> M.Yes(Mb.rises(Sl.slow_22_0(), Sl.slow(), 12n)):
  {==}

def slow_up_22_1() -> M.Yes(Mb.rises(Sl.slow_22_1(), Sl.slow(), 12n)):
  {==}

def slow_up_22_2() -> M.Yes(Mb.rises(Sl.slow_22_2(), Sl.slow(), 12n)):
  {==}

def slow_up_22_3() -> M.Yes(Mb.rises(Sl.slow_22_3(), Sl.slow(), 12n)):
  {==}

def slow_up_22_4() -> M.Yes(Mb.rises(Sl.slow_22_4(), Sl.slow(), 12n)):
  {==}

def slow_up_22() -> M.Yes(Mb.page_rises(Sl.slow_22(), Sl.slow(), 12n)):
  page5(Sl.slow_22_0(), Sl.slow_22_1(), Sl.slow_22_2(), Sl.slow_22_3(), Sl.slow_22_4(), Sl.slow_22(), Sl.slow(), 12n, {==}, slow_up_22_0(), slow_up_22_1(), slow_up_22_2(), slow_up_22_3(), slow_up_22_4())

def slow_up_23_0() -> M.Yes(Mb.rises(Sl.slow_23_0(), Sl.slow(), 12n)):
  {==}

def slow_up_23_1() -> M.Yes(Mb.rises(Sl.slow_23_1(), Sl.slow(), 12n)):
  {==}

def slow_up_23_2() -> M.Yes(Mb.rises(Sl.slow_23_2(), Sl.slow(), 12n)):
  {==}

def slow_up_23_3() -> M.Yes(Mb.rises(Sl.slow_23_3(), Sl.slow(), 12n)):
  {==}

def slow_up_23_4() -> M.Yes(Mb.rises(Sl.slow_23_4(), Sl.slow(), 12n)):
  {==}

def slow_up_23() -> M.Yes(Mb.page_rises(Sl.slow_23(), Sl.slow(), 12n)):
  page5(Sl.slow_23_0(), Sl.slow_23_1(), Sl.slow_23_2(), Sl.slow_23_3(), Sl.slow_23_4(), Sl.slow_23(), Sl.slow(), 12n, {==}, slow_up_23_0(), slow_up_23_1(), slow_up_23_2(), slow_up_23_3(), slow_up_23_4())

def slow_up_24_0() -> M.Yes(Mb.rises(Sl.slow_24_0(), Sl.slow(), 12n)):
  {==}

def slow_up_24_1() -> M.Yes(Mb.rises(Sl.slow_24_1(), Sl.slow(), 12n)):
  {==}

def slow_up_24_2() -> M.Yes(Mb.rises(Sl.slow_24_2(), Sl.slow(), 12n)):
  {==}

def slow_up_24_3() -> M.Yes(Mb.rises(Sl.slow_24_3(), Sl.slow(), 12n)):
  {==}

def slow_up_24_4() -> M.Yes(Mb.rises(Sl.slow_24_4(), Sl.slow(), 12n)):
  {==}

def slow_up_24() -> M.Yes(Mb.page_rises(Sl.slow_24(), Sl.slow(), 12n)):
  page5(Sl.slow_24_0(), Sl.slow_24_1(), Sl.slow_24_2(), Sl.slow_24_3(), Sl.slow_24_4(), Sl.slow_24(), Sl.slow(), 12n, {==}, slow_up_24_0(), slow_up_24_1(), slow_up_24_2(), slow_up_24_3(), slow_up_24_4())

def slow_up_25_0() -> M.Yes(Mb.rises(Sl.slow_25_0(), Sl.slow(), 12n)):
  {==}

def slow_up_25_1() -> M.Yes(Mb.rises(Sl.slow_25_1(), Sl.slow(), 12n)):
  {==}

def slow_up_25_2() -> M.Yes(Mb.rises(Sl.slow_25_2(), Sl.slow(), 12n)):
  {==}

def slow_up_25_3() -> M.Yes(Mb.rises(Sl.slow_25_3(), Sl.slow(), 12n)):
  {==}

def slow_up_25_4() -> M.Yes(Mb.rises(Sl.slow_25_4(), Sl.slow(), 12n)):
  {==}

def slow_up_25() -> M.Yes(Mb.page_rises(Sl.slow_25(), Sl.slow(), 12n)):
  page5(Sl.slow_25_0(), Sl.slow_25_1(), Sl.slow_25_2(), Sl.slow_25_3(), Sl.slow_25_4(), Sl.slow_25(), Sl.slow(), 12n, {==}, slow_up_25_0(), slow_up_25_1(), slow_up_25_2(), slow_up_25_3(), slow_up_25_4())

def slow_up_26_0() -> M.Yes(Mb.rises(Sl.slow_26_0(), Sl.slow(), 12n)):
  {==}

def slow_up_26_1() -> M.Yes(Mb.rises(Sl.slow_26_1(), Sl.slow(), 12n)):
  {==}

def slow_up_26_2() -> M.Yes(Mb.rises(Sl.slow_26_2(), Sl.slow(), 12n)):
  {==}

def slow_up_26_3() -> M.Yes(Mb.rises(Sl.slow_26_3(), Sl.slow(), 12n)):
  {==}

def slow_up_26_4() -> M.Yes(Mb.rises(Sl.slow_26_4(), Sl.slow(), 12n)):
  {==}

def slow_up_26() -> M.Yes(Mb.page_rises(Sl.slow_26(), Sl.slow(), 12n)):
  page5(Sl.slow_26_0(), Sl.slow_26_1(), Sl.slow_26_2(), Sl.slow_26_3(), Sl.slow_26_4(), Sl.slow_26(), Sl.slow(), 12n, {==}, slow_up_26_0(), slow_up_26_1(), slow_up_26_2(), slow_up_26_3(), slow_up_26_4())

def slow_up_27_0() -> M.Yes(Mb.rises(Sl.slow_27_0(), Sl.slow(), 12n)):
  {==}

def slow_up_27_1() -> M.Yes(Mb.rises(Sl.slow_27_1(), Sl.slow(), 12n)):
  {==}

def slow_up_27_2() -> M.Yes(Mb.rises(Sl.slow_27_2(), Sl.slow(), 12n)):
  {==}

def slow_up_27_3() -> M.Yes(Mb.rises(Sl.slow_27_3(), Sl.slow(), 12n)):
  {==}

def slow_up_27_4() -> M.Yes(Mb.rises(Sl.slow_27_4(), Sl.slow(), 12n)):
  {==}

def slow_up_27() -> M.Yes(Mb.page_rises(Sl.slow_27(), Sl.slow(), 12n)):
  page5(Sl.slow_27_0(), Sl.slow_27_1(), Sl.slow_27_2(), Sl.slow_27_3(), Sl.slow_27_4(), Sl.slow_27(), Sl.slow(), 12n, {==}, slow_up_27_0(), slow_up_27_1(), slow_up_27_2(), slow_up_27_3(), slow_up_27_4())

def slow_up_28_0() -> M.Yes(Mb.rises(Sl.slow_28_0(), Sl.slow(), 12n)):
  {==}

def slow_up_28_1() -> M.Yes(Mb.rises(Sl.slow_28_1(), Sl.slow(), 12n)):
  {==}

def slow_up_28_2() -> M.Yes(Mb.rises(Sl.slow_28_2(), Sl.slow(), 12n)):
  {==}

def slow_up_28_3() -> M.Yes(Mb.rises(Sl.slow_28_3(), Sl.slow(), 12n)):
  {==}

def slow_up_28_4() -> M.Yes(Mb.rises(Sl.slow_28_4(), Sl.slow(), 12n)):
  {==}

def slow_up_28() -> M.Yes(Mb.page_rises(Sl.slow_28(), Sl.slow(), 12n)):
  page5(Sl.slow_28_0(), Sl.slow_28_1(), Sl.slow_28_2(), Sl.slow_28_3(), Sl.slow_28_4(), Sl.slow_28(), Sl.slow(), 12n, {==}, slow_up_28_0(), slow_up_28_1(), slow_up_28_2(), slow_up_28_3(), slow_up_28_4())

def slow_up_29_0() -> M.Yes(Mb.rises(Sl.slow_29_0(), Sl.slow(), 12n)):
  {==}

def slow_up_29_1() -> M.Yes(Mb.rises(Sl.slow_29_1(), Sl.slow(), 12n)):
  {==}

def slow_up_29_2() -> M.Yes(Mb.rises(Sl.slow_29_2(), Sl.slow(), 12n)):
  {==}

def slow_up_29_3() -> M.Yes(Mb.rises(Sl.slow_29_3(), Sl.slow(), 12n)):
  {==}

def slow_up_29_4() -> M.Yes(Mb.rises(Sl.slow_29_4(), Sl.slow(), 12n)):
  {==}

def slow_up_29() -> M.Yes(Mb.page_rises(Sl.slow_29(), Sl.slow(), 12n)):
  page5(Sl.slow_29_0(), Sl.slow_29_1(), Sl.slow_29_2(), Sl.slow_29_3(), Sl.slow_29_4(), Sl.slow_29(), Sl.slow(), 12n, {==}, slow_up_29_0(), slow_up_29_1(), slow_up_29_2(), slow_up_29_3(), slow_up_29_4())

def slow_up_30_0() -> M.Yes(Mb.rises(Sl.slow_30_0(), Sl.slow(), 12n)):
  {==}

def slow_up_30_1() -> M.Yes(Mb.rises(Sl.slow_30_1(), Sl.slow(), 12n)):
  {==}

def slow_up_30_2() -> M.Yes(Mb.rises(Sl.slow_30_2(), Sl.slow(), 12n)):
  {==}

def slow_up_30_3() -> M.Yes(Mb.rises(Sl.slow_30_3(), Sl.slow(), 12n)):
  {==}

def slow_up_30_4() -> M.Yes(Mb.rises(Sl.slow_30_4(), Sl.slow(), 12n)):
  {==}

def slow_up_30() -> M.Yes(Mb.page_rises(Sl.slow_30(), Sl.slow(), 12n)):
  page5(Sl.slow_30_0(), Sl.slow_30_1(), Sl.slow_30_2(), Sl.slow_30_3(), Sl.slow_30_4(), Sl.slow_30(), Sl.slow(), 12n, {==}, slow_up_30_0(), slow_up_30_1(), slow_up_30_2(), slow_up_30_3(), slow_up_30_4())

def slow_up_31_0() -> M.Yes(Mb.rises(Sl.slow_31_0(), Sl.slow(), 12n)):
  {==}

def slow_up_31_1() -> M.Yes(Mb.rises(Sl.slow_31_1(), Sl.slow(), 12n)):
  {==}

def slow_up_31_2() -> M.Yes(Mb.rises(Sl.slow_31_2(), Sl.slow(), 12n)):
  {==}

def slow_up_31_3() -> M.Yes(Mb.rises(Sl.slow_31_3(), Sl.slow(), 12n)):
  {==}

def slow_up_31_4() -> M.Yes(Mb.rises(Sl.slow_31_4(), Sl.slow(), 12n)):
  {==}

def slow_up_31() -> M.Yes(Mb.page_rises(Sl.slow_31(), Sl.slow(), 12n)):
  page5(Sl.slow_31_0(), Sl.slow_31_1(), Sl.slow_31_2(), Sl.slow_31_3(), Sl.slow_31_4(), Sl.slow_31(), Sl.slow(), 12n, {==}, slow_up_31_0(), slow_up_31_1(), slow_up_31_2(), slow_up_31_3(), slow_up_31_4())

def slow_up_32_0() -> M.Yes(Mb.rises(Sl.slow_32_0(), Sl.slow(), 12n)):
  {==}

def slow_up_32_1() -> M.Yes(Mb.rises(Sl.slow_32_1(), Sl.slow(), 12n)):
  {==}

def slow_up_32_2() -> M.Yes(Mb.rises(Sl.slow_32_2(), Sl.slow(), 12n)):
  {==}

def slow_up_32_3() -> M.Yes(Mb.rises(Sl.slow_32_3(), Sl.slow(), 12n)):
  {==}

def slow_up_32_4() -> M.Yes(Mb.rises(Sl.slow_32_4(), Sl.slow(), 12n)):
  {==}

def slow_up_32() -> M.Yes(Mb.page_rises(Sl.slow_32(), Sl.slow(), 12n)):
  page5(Sl.slow_32_0(), Sl.slow_32_1(), Sl.slow_32_2(), Sl.slow_32_3(), Sl.slow_32_4(), Sl.slow_32(), Sl.slow(), 12n, {==}, slow_up_32_0(), slow_up_32_1(), slow_up_32_2(), slow_up_32_3(), slow_up_32_4())

def slow_up_33_0() -> M.Yes(Mb.rises(Sl.slow_33_0(), Sl.slow(), 12n)):
  {==}

def slow_up_33_1() -> M.Yes(Mb.rises(Sl.slow_33_1(), Sl.slow(), 12n)):
  {==}

def slow_up_33_2() -> M.Yes(Mb.rises(Sl.slow_33_2(), Sl.slow(), 12n)):
  {==}

def slow_up_33_3() -> M.Yes(Mb.rises(Sl.slow_33_3(), Sl.slow(), 12n)):
  {==}

def slow_up_33_4() -> M.Yes(Mb.rises(Sl.slow_33_4(), Sl.slow(), 12n)):
  {==}

def slow_up_33() -> M.Yes(Mb.page_rises(Sl.slow_33(), Sl.slow(), 12n)):
  page5(Sl.slow_33_0(), Sl.slow_33_1(), Sl.slow_33_2(), Sl.slow_33_3(), Sl.slow_33_4(), Sl.slow_33(), Sl.slow(), 12n, {==}, slow_up_33_0(), slow_up_33_1(), slow_up_33_2(), slow_up_33_3(), slow_up_33_4())

def slow_up_34_0() -> M.Yes(Mb.rises(Sl.slow_34_0(), Sl.slow(), 12n)):
  {==}

def slow_up_34_1() -> M.Yes(Mb.rises(Sl.slow_34_1(), Sl.slow(), 12n)):
  {==}

def slow_up_34_2() -> M.Yes(Mb.rises(Sl.slow_34_2(), Sl.slow(), 12n)):
  {==}

def slow_up_34_3() -> M.Yes(Mb.rises(Sl.slow_34_3(), Sl.slow(), 12n)):
  {==}

def slow_up_34_4() -> M.Yes(Mb.rises(Sl.slow_34_4(), Sl.slow(), 12n)):
  {==}

def slow_up_34() -> M.Yes(Mb.page_rises(Sl.slow_34(), Sl.slow(), 12n)):
  page5(Sl.slow_34_0(), Sl.slow_34_1(), Sl.slow_34_2(), Sl.slow_34_3(), Sl.slow_34_4(), Sl.slow_34(), Sl.slow(), 12n, {==}, slow_up_34_0(), slow_up_34_1(), slow_up_34_2(), slow_up_34_3(), slow_up_34_4())

def slow_up_35_0() -> M.Yes(Mb.rises(Sl.slow_35_0(), Sl.slow(), 12n)):
  {==}

def slow_up_35_1() -> M.Yes(Mb.rises(Sl.slow_35_1(), Sl.slow(), 12n)):
  {==}

def slow_up_35_2() -> M.Yes(Mb.rises(Sl.slow_35_2(), Sl.slow(), 12n)):
  {==}

def slow_up_35_3() -> M.Yes(Mb.rises(Sl.slow_35_3(), Sl.slow(), 12n)):
  {==}

def slow_up_35_4() -> M.Yes(Mb.rises(Sl.slow_35_4(), Sl.slow(), 12n)):
  {==}

def slow_up_35() -> M.Yes(Mb.page_rises(Sl.slow_35(), Sl.slow(), 12n)):
  page5(Sl.slow_35_0(), Sl.slow_35_1(), Sl.slow_35_2(), Sl.slow_35_3(), Sl.slow_35_4(), Sl.slow_35(), Sl.slow(), 12n, {==}, slow_up_35_0(), slow_up_35_1(), slow_up_35_2(), slow_up_35_3(), slow_up_35_4())

def slow_up_36_0() -> M.Yes(Mb.rises(Sl.slow_36_0(), Sl.slow(), 12n)):
  {==}

def slow_up_36_1() -> M.Yes(Mb.rises(Sl.slow_36_1(), Sl.slow(), 12n)):
  {==}

def slow_up_36_2() -> M.Yes(Mb.rises(Sl.slow_36_2(), Sl.slow(), 12n)):
  {==}

def slow_up_36_3() -> M.Yes(Mb.rises(Sl.slow_36_3(), Sl.slow(), 12n)):
  {==}

def slow_up_36_4() -> M.Yes(Mb.rises(Sl.slow_36_4(), Sl.slow(), 12n)):
  {==}

def slow_up_36() -> M.Yes(Mb.page_rises(Sl.slow_36(), Sl.slow(), 12n)):
  page5(Sl.slow_36_0(), Sl.slow_36_1(), Sl.slow_36_2(), Sl.slow_36_3(), Sl.slow_36_4(), Sl.slow_36(), Sl.slow(), 12n, {==}, slow_up_36_0(), slow_up_36_1(), slow_up_36_2(), slow_up_36_3(), slow_up_36_4())

def slow_up_37_0() -> M.Yes(Mb.rises(Sl.slow_37_0(), Sl.slow(), 12n)):
  {==}

def slow_up_37_1() -> M.Yes(Mb.rises(Sl.slow_37_1(), Sl.slow(), 12n)):
  {==}

def slow_up_37_2() -> M.Yes(Mb.rises(Sl.slow_37_2(), Sl.slow(), 12n)):
  {==}

def slow_up_37_3() -> M.Yes(Mb.rises(Sl.slow_37_3(), Sl.slow(), 12n)):
  {==}

def slow_up_37_4() -> M.Yes(Mb.rises(Sl.slow_37_4(), Sl.slow(), 12n)):
  {==}

def slow_up_37() -> M.Yes(Mb.page_rises(Sl.slow_37(), Sl.slow(), 12n)):
  page5(Sl.slow_37_0(), Sl.slow_37_1(), Sl.slow_37_2(), Sl.slow_37_3(), Sl.slow_37_4(), Sl.slow_37(), Sl.slow(), 12n, {==}, slow_up_37_0(), slow_up_37_1(), slow_up_37_2(), slow_up_37_3(), slow_up_37_4())

def slow_up_38_0() -> M.Yes(Mb.rises(Sl.slow_38_0(), Sl.slow(), 12n)):
  {==}

def slow_up_38_1() -> M.Yes(Mb.rises(Sl.slow_38_1(), Sl.slow(), 12n)):
  {==}

def slow_up_38_2() -> M.Yes(Mb.rises(Sl.slow_38_2(), Sl.slow(), 12n)):
  {==}

def slow_up_38_3() -> M.Yes(Mb.rises(Sl.slow_38_3(), Sl.slow(), 12n)):
  {==}

def slow_up_38_4() -> M.Yes(Mb.rises(Sl.slow_38_4(), Sl.slow(), 12n)):
  {==}

def slow_up_38() -> M.Yes(Mb.page_rises(Sl.slow_38(), Sl.slow(), 12n)):
  page5(Sl.slow_38_0(), Sl.slow_38_1(), Sl.slow_38_2(), Sl.slow_38_3(), Sl.slow_38_4(), Sl.slow_38(), Sl.slow(), 12n, {==}, slow_up_38_0(), slow_up_38_1(), slow_up_38_2(), slow_up_38_3(), slow_up_38_4())

def slow_up_39_0() -> M.Yes(Mb.rises(Sl.slow_39_0(), Sl.slow(), 12n)):
  {==}

def slow_up_39_1() -> M.Yes(Mb.rises(Sl.slow_39_1(), Sl.slow(), 12n)):
  {==}

def slow_up_39() -> M.Yes(Mb.page_rises(Sl.slow_39(), Sl.slow(), 12n)):
  page2(Sl.slow_39_0(), Sl.slow_39_1(), Sl.slow_39(), Sl.slow(), 12n, {==}, slow_up_39_0(), slow_up_39_1())

def slow_rise_in(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +p10: Ta.Page, +p11: Ta.Page, +p12: Ta.Page, +p13: Ta.Page, +p14: Ta.Page, +p15: Ta.Page, +p16: Ta.Page, +p17: Ta.Page, +p18: Ta.Page, +p19: Ta.Page, +p20: Ta.Page, +p21: Ta.Page, +p22: Ta.Page, +p23: Ta.Page, +p24: Ta.Page, +p25: Ta.Page, +p26: Ta.Page, +p27: Ta.Page, +p28: Ta.Page, +p29: Ta.Page, +p30: Ta.Page, +p31: Ta.Page, +p32: Ta.Page, +p33: Ta.Page, +p34: Ta.Page, +p35: Ta.Page, +p36: Ta.Page, +p37: Ta.Page, +p38: Ta.Page, +p39: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +qs: +List<Ta.Page>, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39] == qs : +List<Ta.Page>}, +h0: M.Yes(Mb.page_rises(p0, rs, c)), +h1: M.Yes(Mb.page_rises(p1, rs, c)), +h2: M.Yes(Mb.page_rises(p2, rs, c)), +h3: M.Yes(Mb.page_rises(p3, rs, c)), +h4: M.Yes(Mb.page_rises(p4, rs, c)), +h5: M.Yes(Mb.page_rises(p5, rs, c)), +h6: M.Yes(Mb.page_rises(p6, rs, c)), +h7: M.Yes(Mb.page_rises(p7, rs, c)), +h8: M.Yes(Mb.page_rises(p8, rs, c)), +h9: M.Yes(Mb.page_rises(p9, rs, c)), +h10: M.Yes(Mb.page_rises(p10, rs, c)), +h11: M.Yes(Mb.page_rises(p11, rs, c)), +h12: M.Yes(Mb.page_rises(p12, rs, c)), +h13: M.Yes(Mb.page_rises(p13, rs, c)), +h14: M.Yes(Mb.page_rises(p14, rs, c)), +h15: M.Yes(Mb.page_rises(p15, rs, c)), +h16: M.Yes(Mb.page_rises(p16, rs, c)), +h17: M.Yes(Mb.page_rises(p17, rs, c)), +h18: M.Yes(Mb.page_rises(p18, rs, c)), +h19: M.Yes(Mb.page_rises(p19, rs, c)), +h20: M.Yes(Mb.page_rises(p20, rs, c)), +h21: M.Yes(Mb.page_rises(p21, rs, c)), +h22: M.Yes(Mb.page_rises(p22, rs, c)), +h23: M.Yes(Mb.page_rises(p23, rs, c)), +h24: M.Yes(Mb.page_rises(p24, rs, c)), +h25: M.Yes(Mb.page_rises(p25, rs, c)), +h26: M.Yes(Mb.page_rises(p26, rs, c)), +h27: M.Yes(Mb.page_rises(p27, rs, c)), +h28: M.Yes(Mb.page_rises(p28, rs, c)), +h29: M.Yes(Mb.page_rises(p29, rs, c)), +h30: M.Yes(Mb.page_rises(p30, rs, c)), +h31: M.Yes(Mb.page_rises(p31, rs, c)), +h32: M.Yes(Mb.page_rises(p32, rs, c)), +h33: M.Yes(Mb.page_rises(p33, rs, c)), +h34: M.Yes(Mb.page_rises(p34, rs, c)), +h35: M.Yes(Mb.page_rises(p35, rs, c)), +h36: M.Yes(Mb.page_rises(p36, rs, c)), +h37: M.Yes(Mb.page_rises(p37, rs, c)), +h38: M.Yes(Mb.page_rises(p38, rs, c)), +h39: M.Yes(Mb.page_rises(p39, rs, c))) -> M.Yes(Mb.all_rise(qs, rs, c)):
  %e : M.Yes(Mb.all_rise(_, rs, c))
  Ta.both(Mb.page_rises(p0, rs, c), Mb.all_rise([p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h0, Ta.both(Mb.page_rises(p1, rs, c), Mb.all_rise([p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h1, Ta.both(Mb.page_rises(p2, rs, c), Mb.all_rise([p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h2, Ta.both(Mb.page_rises(p3, rs, c), Mb.all_rise([p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h3, Ta.both(Mb.page_rises(p4, rs, c), Mb.all_rise([p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h4, Ta.both(Mb.page_rises(p5, rs, c), Mb.all_rise([p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h5, Ta.both(Mb.page_rises(p6, rs, c), Mb.all_rise([p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h6, Ta.both(Mb.page_rises(p7, rs, c), Mb.all_rise([p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h7, Ta.both(Mb.page_rises(p8, rs, c), Mb.all_rise([p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h8, Ta.both(Mb.page_rises(p9, rs, c), Mb.all_rise([p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h9, Ta.both(Mb.page_rises(p10, rs, c), Mb.all_rise([p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h10, Ta.both(Mb.page_rises(p11, rs, c), Mb.all_rise([p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h11, Ta.both(Mb.page_rises(p12, rs, c), Mb.all_rise([p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h12, Ta.both(Mb.page_rises(p13, rs, c), Mb.all_rise([p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h13, Ta.both(Mb.page_rises(p14, rs, c), Mb.all_rise([p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h14, Ta.both(Mb.page_rises(p15, rs, c), Mb.all_rise([p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h15, Ta.both(Mb.page_rises(p16, rs, c), Mb.all_rise([p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h16, Ta.both(Mb.page_rises(p17, rs, c), Mb.all_rise([p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h17, Ta.both(Mb.page_rises(p18, rs, c), Mb.all_rise([p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h18, Ta.both(Mb.page_rises(p19, rs, c), Mb.all_rise([p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h19, Ta.both(Mb.page_rises(p20, rs, c), Mb.all_rise([p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h20, Ta.both(Mb.page_rises(p21, rs, c), Mb.all_rise([p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h21, Ta.both(Mb.page_rises(p22, rs, c), Mb.all_rise([p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h22, Ta.both(Mb.page_rises(p23, rs, c), Mb.all_rise([p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h23, Ta.both(Mb.page_rises(p24, rs, c), Mb.all_rise([p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h24, Ta.both(Mb.page_rises(p25, rs, c), Mb.all_rise([p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h25, Ta.both(Mb.page_rises(p26, rs, c), Mb.all_rise([p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h26, Ta.both(Mb.page_rises(p27, rs, c), Mb.all_rise([p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h27, Ta.both(Mb.page_rises(p28, rs, c), Mb.all_rise([p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h28, Ta.both(Mb.page_rises(p29, rs, c), Mb.all_rise([p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h29, Ta.both(Mb.page_rises(p30, rs, c), Mb.all_rise([p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h30, Ta.both(Mb.page_rises(p31, rs, c), Mb.all_rise([p32, p33, p34, p35, p36, p37, p38, p39], rs, c), h31, Ta.both(Mb.page_rises(p32, rs, c), Mb.all_rise([p33, p34, p35, p36, p37, p38, p39], rs, c), h32, Ta.both(Mb.page_rises(p33, rs, c), Mb.all_rise([p34, p35, p36, p37, p38, p39], rs, c), h33, Ta.both(Mb.page_rises(p34, rs, c), Mb.all_rise([p35, p36, p37, p38, p39], rs, c), h34, Ta.both(Mb.page_rises(p35, rs, c), Mb.all_rise([p36, p37, p38, p39], rs, c), h35, Ta.both(Mb.page_rises(p36, rs, c), Mb.all_rise([p37, p38, p39], rs, c), h36, Ta.both(Mb.page_rises(p37, rs, c), Mb.all_rise([p38, p39], rs, c), h37, Ta.both(Mb.page_rises(p38, rs, c), Mb.all_rise([p39], rs, c), h38, Ta.both(Mb.page_rises(p39, rs, c), Mb.all_rise([], rs, c), h39, {==}))))))))))))))))))))))))))))))))))))))))

def slow_rise(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +p10: Ta.Page, +p11: Ta.Page, +p12: Ta.Page, +p13: Ta.Page, +p14: Ta.Page, +p15: Ta.Page, +p16: Ta.Page, +p17: Ta.Page, +p18: Ta.Page, +p19: Ta.Page, +p20: Ta.Page, +p21: Ta.Page, +p22: Ta.Page, +p23: Ta.Page, +p24: Ta.Page, +p25: Ta.Page, +p26: Ta.Page, +p27: Ta.Page, +p28: Ta.Page, +p29: Ta.Page, +p30: Ta.Page, +p31: Ta.Page, +p32: Ta.Page, +p33: Ta.Page, +p34: Ta.Page, +p35: Ta.Page, +p36: Ta.Page, +p37: Ta.Page, +p38: Ta.Page, +p39: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39] == rs : +List<Ta.Page>}, +h0: M.Yes(Mb.page_rises(p0, rs, c)), +h1: M.Yes(Mb.page_rises(p1, rs, c)), +h2: M.Yes(Mb.page_rises(p2, rs, c)), +h3: M.Yes(Mb.page_rises(p3, rs, c)), +h4: M.Yes(Mb.page_rises(p4, rs, c)), +h5: M.Yes(Mb.page_rises(p5, rs, c)), +h6: M.Yes(Mb.page_rises(p6, rs, c)), +h7: M.Yes(Mb.page_rises(p7, rs, c)), +h8: M.Yes(Mb.page_rises(p8, rs, c)), +h9: M.Yes(Mb.page_rises(p9, rs, c)), +h10: M.Yes(Mb.page_rises(p10, rs, c)), +h11: M.Yes(Mb.page_rises(p11, rs, c)), +h12: M.Yes(Mb.page_rises(p12, rs, c)), +h13: M.Yes(Mb.page_rises(p13, rs, c)), +h14: M.Yes(Mb.page_rises(p14, rs, c)), +h15: M.Yes(Mb.page_rises(p15, rs, c)), +h16: M.Yes(Mb.page_rises(p16, rs, c)), +h17: M.Yes(Mb.page_rises(p17, rs, c)), +h18: M.Yes(Mb.page_rises(p18, rs, c)), +h19: M.Yes(Mb.page_rises(p19, rs, c)), +h20: M.Yes(Mb.page_rises(p20, rs, c)), +h21: M.Yes(Mb.page_rises(p21, rs, c)), +h22: M.Yes(Mb.page_rises(p22, rs, c)), +h23: M.Yes(Mb.page_rises(p23, rs, c)), +h24: M.Yes(Mb.page_rises(p24, rs, c)), +h25: M.Yes(Mb.page_rises(p25, rs, c)), +h26: M.Yes(Mb.page_rises(p26, rs, c)), +h27: M.Yes(Mb.page_rises(p27, rs, c)), +h28: M.Yes(Mb.page_rises(p28, rs, c)), +h29: M.Yes(Mb.page_rises(p29, rs, c)), +h30: M.Yes(Mb.page_rises(p30, rs, c)), +h31: M.Yes(Mb.page_rises(p31, rs, c)), +h32: M.Yes(Mb.page_rises(p32, rs, c)), +h33: M.Yes(Mb.page_rises(p33, rs, c)), +h34: M.Yes(Mb.page_rises(p34, rs, c)), +h35: M.Yes(Mb.page_rises(p35, rs, c)), +h36: M.Yes(Mb.page_rises(p36, rs, c)), +h37: M.Yes(Mb.page_rises(p37, rs, c)), +h38: M.Yes(Mb.page_rises(p38, rs, c)), +h39: M.Yes(Mb.page_rises(p39, rs, c))) -> M.Yes(Mb.all_rise(rs, rs, c)):
  slow_rise_in(p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39, rs, c, rs, e, h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15, h16, h17, h18, h19, h20, h21, h22, h23, h24, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37, h38, h39)

def slow_all() -> {[Sl.slow_0(), Sl.slow_1(), Sl.slow_2(), Sl.slow_3(), Sl.slow_4(), Sl.slow_5(), Sl.slow_6(), Sl.slow_7(), Sl.slow_8(), Sl.slow_9(), Sl.slow_10(), Sl.slow_11(), Sl.slow_12(), Sl.slow_13(), Sl.slow_14(), Sl.slow_15(), Sl.slow_16(), Sl.slow_17(), Sl.slow_18(), Sl.slow_19(), Sl.slow_20(), Sl.slow_21(), Sl.slow_22(), Sl.slow_23(), Sl.slow_24(), Sl.slow_25(), Sl.slow_26(), Sl.slow_27(), Sl.slow_28(), Sl.slow_29(), Sl.slow_30(), Sl.slow_31(), Sl.slow_32(), Sl.slow_33(), Sl.slow_34(), Sl.slow_35(), Sl.slow_36(), Sl.slow_37(), Sl.slow_38(), Sl.slow_39()] == Sl.slow() : +List<Ta.Page>}:
  {==}

def slow_up() -> M.Yes(Mb.all_rise(Sl.slow(), Sl.slow(), 12n)):
  slow_rise(Sl.slow_0(), Sl.slow_1(), Sl.slow_2(), Sl.slow_3(), Sl.slow_4(), Sl.slow_5(), Sl.slow_6(), Sl.slow_7(), Sl.slow_8(), Sl.slow_9(), Sl.slow_10(), Sl.slow_11(), Sl.slow_12(), Sl.slow_13(), Sl.slow_14(), Sl.slow_15(), Sl.slow_16(), Sl.slow_17(), Sl.slow_18(), Sl.slow_19(), Sl.slow_20(), Sl.slow_21(), Sl.slow_22(), Sl.slow_23(), Sl.slow_24(), Sl.slow_25(), Sl.slow_26(), Sl.slow_27(), Sl.slow_28(), Sl.slow_29(), Sl.slow_30(), Sl.slow_31(), Sl.slow_32(), Sl.slow_33(), Sl.slow_34(), Sl.slow_35(), Sl.slow_36(), Sl.slow_37(), Sl.slow_38(), Sl.slow_39(), Sl.slow(), 12n, slow_all(), slow_up_0(), slow_up_1(), slow_up_2(), slow_up_3(), slow_up_4(), slow_up_5(), slow_up_6(), slow_up_7(), slow_up_8(), slow_up_9(), slow_up_10(), slow_up_11(), slow_up_12(), slow_up_13(), slow_up_14(), slow_up_15(), slow_up_16(), slow_up_17(), slow_up_18(), slow_up_19(), slow_up_20(), slow_up_21(), slow_up_22(), slow_up_23(), slow_up_24(), slow_up_25(), slow_up_26(), slow_up_27(), slow_up_28(), slow_up_29(), slow_up_30(), slow_up_31(), slow_up_32(), slow_up_33(), slow_up_34(), slow_up_35(), slow_up_36(), slow_up_37(), slow_up_38(), slow_up_39())

def slow_road() -> Mb.Road(Sl.slow(), 18790482, 35n, 12n):
  road(Sl.slow(), 18790482, 35n, 12n, Sl.slow_closed(), slow_up())

def slow_clear() -> Ro.Clear(Sl.slow()):
  ({==}, {==})
