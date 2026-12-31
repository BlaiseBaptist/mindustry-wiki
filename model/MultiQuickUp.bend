import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiQuick.bend as Q
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A belt of MultiQuick.bend that takes an item: its count of visits rises by at most 5.
# The same as rises and k_rise of PyraPairExit.bend and PyraRise.bend, with 5 for 12.
# Written by explore/multi/gen_quick.py.

def rise_row(r: Ta.Row, +rs: +List<Ta.Page>) -> Bool:
  match r:
    case Ta.Row{b, low, n, x, y, z}:
      Nat.is_le(Ta.wait(rs, z), 5n+n)

def rise_rows(xs: +List<Ta.Row>, +rs: +List<Ta.Page>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, t}:
      rise_row(r, rs) && rise_rows(t, rs)

def rise_page(p: Ta.Page, +rs: +List<Ta.Page>) -> Bool:
  match p:
    case Ta.Page{rows}:
      rise_rows(rows, rs)

def rises(ps: +List<Ta.Page>, +rs: +List<Ta.Page>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, t}:
      rise_page(p, rs) && rises(t, rs)

def Rose(+r: Maybe<&2, Ta.Row>, +rs: +List<Ta.Page>) -> Data:
  M.Yes(Nat.is_le(Ta.wait(rs, Ta.more_in(r)), 5n+Ta.wait_in(r)))

def rose_none(+rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) -> Rose(None{}, rs):
  %Equal.sym(Nat, Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, o) : M.Yes(Nat.is_le(_, 5n))
  {==}

def rose_row(xs: +List<Ta.Row>, i: Nat, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rise_rows(xs, rs))) -> Rose(List.get(&2, Ta.Row, xs, i), rs):
  match xs i:
    case Nil{} i:
      rose_none(rs, o)
    case Con{Ta.Row{+b, +low, +n, +x, +y, +z}, +t} 0n:
      M.left(rise_row(Ta.Row{b, low, n, x, y, z}, rs), rise_rows(t, rs), ok)
    case Con{+r, +t} 1n+j:
      rose_row(t, j, rs, o, M.right(rise_row(r, rs), rise_rows(t, rs), ok))

def rose_page(p: Ta.Page, +j: Nat, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rise_page(p, rs))) -> Rose(Ta.row_on(Some{p}, j), rs):
  match p:
    case Ta.Page{+rows}:
      rose_row(rows, j, rs, o, ok)

def rose_book(ps: +List<Ta.Page>, u: Nat, +v: Nat, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rises(ps, rs))) -> Rose(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), rs):
  match ps u:
    case Nil{} u:
      rose_none(rs, o)
    case Con{+p, +t} 0n:
      rose_page(p, v, rs, o, M.left(rise_page(p, rs), rises(t, rs), ok))
    case Con{+p, +t} 1n+w:
      rose_book(t, w, v, rs, o, M.right(rise_page(p, rs), rises(t, rs), ok))

def rose_at(i: Ta.Ix, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rises(rs, rs))) -> M.Yes(Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), 5n+Ta.wait(rs, i))):
  match i:
    case Ta.Ix{+u, +v}:
      rose_book(rs, u, v, rs, o, ok)

def and_yes(a: Bool, h: M.Yes(a)) -> M.Yes(a && True{}):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# The belt gets an item.
def k_rise(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(rises(rs, rs)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w), +h: M.Yes(Li.takes(b, low))) -> Ta.K(rs, Li.push(b), low, 5n+w):
  (+i, p) = k
  (+a, +e) = p
  +u = {Ta.use(Li.takes(b, low) && Ta.comes(b, True{}), Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low) && Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most), Ta.fact2(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), Ta.more_in(Ta.look(rs, i)), Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)), and_yes(Li.takes(b, low), h)) : M.Yes(Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low) && Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most))}
  (Ta.more_in(Ta.look(rs, i)), (M.left(Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low), Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most), u),
    A.le_trans(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), 5n+Ta.wait(rs, i), 5n+w, rose_at(i, rs, o, up), e)))

# ---- The table ----

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +a: M.Yes(rise_rows(xs, rs)), +b: M.Yes(rise_rows(ys, rs))) -> M.Yes(rise_rows(List.append(&2, Ta.Row, xs, ys), rs)):
  match xs:
    case Nil{}:
      b
    case Con{+r, +t}:
      Ta.both(rise_row(r, rs), rise_rows(List.append(&2, Ta.Row, t, ys), rs), M.left(rise_row(r, rs), rise_rows(t, rs), a), rows_join(t, ys, rs, M.right(rise_row(r, rs), rise_rows(t, rs), a), b))

def page3(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, c2))} == p : Ta.Page}, +h0: M.Yes(rise_rows(c0, rs)), +h1: M.Yes(rise_rows(c1, rs)), +h2: M.Yes(rise_rows(c2, rs))) -> M.Yes(rise_page(p, rs)):
  %e : M.Yes(rise_page(_, rs))
  rows_join(c0, List.append(&2, Ta.Row, c1, c2), rs, h0, rows_join(c1, c2, rs, h1, h2))

def page5(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +c3: +List<Ta.Row>, +c4: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))))} == p : Ta.Page}, +h0: M.Yes(rise_rows(c0, rs)), +h1: M.Yes(rise_rows(c1, rs)), +h2: M.Yes(rise_rows(c2, rs)), +h3: M.Yes(rise_rows(c3, rs)), +h4: M.Yes(rise_rows(c4, rs))) -> M.Yes(rise_page(p, rs)):
  %e : M.Yes(rise_page(_, rs))
  rows_join(c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))), rs, h0, rows_join(c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4)), rs, h1, rows_join(c2, List.append(&2, Ta.Row, c3, c4), rs, h2, rows_join(c3, c4, rs, h3, h4))))

def up_0_0() -> M.Yes(rise_rows(Q.swift_0_0(), Q.swift())):
  {==}

def up_0_1() -> M.Yes(rise_rows(Q.swift_0_1(), Q.swift())):
  {==}

def up_0_2() -> M.Yes(rise_rows(Q.swift_0_2(), Q.swift())):
  {==}

def up_0_3() -> M.Yes(rise_rows(Q.swift_0_3(), Q.swift())):
  {==}

def up_0_4() -> M.Yes(rise_rows(Q.swift_0_4(), Q.swift())):
  {==}

def up_0() -> M.Yes(rise_page(Q.swift_0(), Q.swift())):
  page5(Q.swift_0_0(), Q.swift_0_1(), Q.swift_0_2(), Q.swift_0_3(), Q.swift_0_4(), Q.swift_0(), Q.swift(), {==}, up_0_0(), up_0_1(), up_0_2(), up_0_3(), up_0_4())

def up_1_0() -> M.Yes(rise_rows(Q.swift_1_0(), Q.swift())):
  {==}

def up_1_1() -> M.Yes(rise_rows(Q.swift_1_1(), Q.swift())):
  {==}

def up_1_2() -> M.Yes(rise_rows(Q.swift_1_2(), Q.swift())):
  {==}

def up_1_3() -> M.Yes(rise_rows(Q.swift_1_3(), Q.swift())):
  {==}

def up_1_4() -> M.Yes(rise_rows(Q.swift_1_4(), Q.swift())):
  {==}

def up_1() -> M.Yes(rise_page(Q.swift_1(), Q.swift())):
  page5(Q.swift_1_0(), Q.swift_1_1(), Q.swift_1_2(), Q.swift_1_3(), Q.swift_1_4(), Q.swift_1(), Q.swift(), {==}, up_1_0(), up_1_1(), up_1_2(), up_1_3(), up_1_4())

def up_2_0() -> M.Yes(rise_rows(Q.swift_2_0(), Q.swift())):
  {==}

def up_2_1() -> M.Yes(rise_rows(Q.swift_2_1(), Q.swift())):
  {==}

def up_2_2() -> M.Yes(rise_rows(Q.swift_2_2(), Q.swift())):
  {==}

def up_2_3() -> M.Yes(rise_rows(Q.swift_2_3(), Q.swift())):
  {==}

def up_2_4() -> M.Yes(rise_rows(Q.swift_2_4(), Q.swift())):
  {==}

def up_2() -> M.Yes(rise_page(Q.swift_2(), Q.swift())):
  page5(Q.swift_2_0(), Q.swift_2_1(), Q.swift_2_2(), Q.swift_2_3(), Q.swift_2_4(), Q.swift_2(), Q.swift(), {==}, up_2_0(), up_2_1(), up_2_2(), up_2_3(), up_2_4())

def up_3_0() -> M.Yes(rise_rows(Q.swift_3_0(), Q.swift())):
  {==}

def up_3_1() -> M.Yes(rise_rows(Q.swift_3_1(), Q.swift())):
  {==}

def up_3_2() -> M.Yes(rise_rows(Q.swift_3_2(), Q.swift())):
  {==}

def up_3_3() -> M.Yes(rise_rows(Q.swift_3_3(), Q.swift())):
  {==}

def up_3_4() -> M.Yes(rise_rows(Q.swift_3_4(), Q.swift())):
  {==}

def up_3() -> M.Yes(rise_page(Q.swift_3(), Q.swift())):
  page5(Q.swift_3_0(), Q.swift_3_1(), Q.swift_3_2(), Q.swift_3_3(), Q.swift_3_4(), Q.swift_3(), Q.swift(), {==}, up_3_0(), up_3_1(), up_3_2(), up_3_3(), up_3_4())

def up_4_0() -> M.Yes(rise_rows(Q.swift_4_0(), Q.swift())):
  {==}

def up_4_1() -> M.Yes(rise_rows(Q.swift_4_1(), Q.swift())):
  {==}

def up_4_2() -> M.Yes(rise_rows(Q.swift_4_2(), Q.swift())):
  {==}

def up_4_3() -> M.Yes(rise_rows(Q.swift_4_3(), Q.swift())):
  {==}

def up_4_4() -> M.Yes(rise_rows(Q.swift_4_4(), Q.swift())):
  {==}

def up_4() -> M.Yes(rise_page(Q.swift_4(), Q.swift())):
  page5(Q.swift_4_0(), Q.swift_4_1(), Q.swift_4_2(), Q.swift_4_3(), Q.swift_4_4(), Q.swift_4(), Q.swift(), {==}, up_4_0(), up_4_1(), up_4_2(), up_4_3(), up_4_4())

def up_5_0() -> M.Yes(rise_rows(Q.swift_5_0(), Q.swift())):
  {==}

def up_5_1() -> M.Yes(rise_rows(Q.swift_5_1(), Q.swift())):
  {==}

def up_5_2() -> M.Yes(rise_rows(Q.swift_5_2(), Q.swift())):
  {==}

def up_5_3() -> M.Yes(rise_rows(Q.swift_5_3(), Q.swift())):
  {==}

def up_5_4() -> M.Yes(rise_rows(Q.swift_5_4(), Q.swift())):
  {==}

def up_5() -> M.Yes(rise_page(Q.swift_5(), Q.swift())):
  page5(Q.swift_5_0(), Q.swift_5_1(), Q.swift_5_2(), Q.swift_5_3(), Q.swift_5_4(), Q.swift_5(), Q.swift(), {==}, up_5_0(), up_5_1(), up_5_2(), up_5_3(), up_5_4())

def up_6_0() -> M.Yes(rise_rows(Q.swift_6_0(), Q.swift())):
  {==}

def up_6_1() -> M.Yes(rise_rows(Q.swift_6_1(), Q.swift())):
  {==}

def up_6_2() -> M.Yes(rise_rows(Q.swift_6_2(), Q.swift())):
  {==}

def up_6_3() -> M.Yes(rise_rows(Q.swift_6_3(), Q.swift())):
  {==}

def up_6_4() -> M.Yes(rise_rows(Q.swift_6_4(), Q.swift())):
  {==}

def up_6() -> M.Yes(rise_page(Q.swift_6(), Q.swift())):
  page5(Q.swift_6_0(), Q.swift_6_1(), Q.swift_6_2(), Q.swift_6_3(), Q.swift_6_4(), Q.swift_6(), Q.swift(), {==}, up_6_0(), up_6_1(), up_6_2(), up_6_3(), up_6_4())

def up_7_0() -> M.Yes(rise_rows(Q.swift_7_0(), Q.swift())):
  {==}

def up_7_1() -> M.Yes(rise_rows(Q.swift_7_1(), Q.swift())):
  {==}

def up_7_2() -> M.Yes(rise_rows(Q.swift_7_2(), Q.swift())):
  {==}

def up_7_3() -> M.Yes(rise_rows(Q.swift_7_3(), Q.swift())):
  {==}

def up_7_4() -> M.Yes(rise_rows(Q.swift_7_4(), Q.swift())):
  {==}

def up_7() -> M.Yes(rise_page(Q.swift_7(), Q.swift())):
  page5(Q.swift_7_0(), Q.swift_7_1(), Q.swift_7_2(), Q.swift_7_3(), Q.swift_7_4(), Q.swift_7(), Q.swift(), {==}, up_7_0(), up_7_1(), up_7_2(), up_7_3(), up_7_4())

def up_8_0() -> M.Yes(rise_rows(Q.swift_8_0(), Q.swift())):
  {==}

def up_8_1() -> M.Yes(rise_rows(Q.swift_8_1(), Q.swift())):
  {==}

def up_8_2() -> M.Yes(rise_rows(Q.swift_8_2(), Q.swift())):
  {==}

def up_8_3() -> M.Yes(rise_rows(Q.swift_8_3(), Q.swift())):
  {==}

def up_8_4() -> M.Yes(rise_rows(Q.swift_8_4(), Q.swift())):
  {==}

def up_8() -> M.Yes(rise_page(Q.swift_8(), Q.swift())):
  page5(Q.swift_8_0(), Q.swift_8_1(), Q.swift_8_2(), Q.swift_8_3(), Q.swift_8_4(), Q.swift_8(), Q.swift(), {==}, up_8_0(), up_8_1(), up_8_2(), up_8_3(), up_8_4())

def up_9_0() -> M.Yes(rise_rows(Q.swift_9_0(), Q.swift())):
  {==}

def up_9_1() -> M.Yes(rise_rows(Q.swift_9_1(), Q.swift())):
  {==}

def up_9_2() -> M.Yes(rise_rows(Q.swift_9_2(), Q.swift())):
  {==}

def up_9() -> M.Yes(rise_page(Q.swift_9(), Q.swift())):
  page3(Q.swift_9_0(), Q.swift_9_1(), Q.swift_9_2(), Q.swift_9(), Q.swift(), {==}, up_9_0(), up_9_1(), up_9_2())

def all_up(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +rs: +List<Ta.Page>, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == rs : +List<Ta.Page>}, +h0: M.Yes(rise_page(p0, rs)), +h1: M.Yes(rise_page(p1, rs)), +h2: M.Yes(rise_page(p2, rs)), +h3: M.Yes(rise_page(p3, rs)), +h4: M.Yes(rise_page(p4, rs)), +h5: M.Yes(rise_page(p5, rs)), +h6: M.Yes(rise_page(p6, rs)), +h7: M.Yes(rise_page(p7, rs)), +h8: M.Yes(rise_page(p8, rs)), +h9: M.Yes(rise_page(p9, rs))) -> M.Yes(rises(rs, rs)):
  %e : M.Yes(rises(_, rs))
  Ta.both(rise_page(p0, rs), rises([p1, p2, p3, p4, p5, p6, p7, p8, p9], rs), h0, Ta.both(rise_page(p1, rs), rises([p2, p3, p4, p5, p6, p7, p8, p9], rs), h1, Ta.both(rise_page(p2, rs), rises([p3, p4, p5, p6, p7, p8, p9], rs), h2, Ta.both(rise_page(p3, rs), rises([p4, p5, p6, p7, p8, p9], rs), h3, Ta.both(rise_page(p4, rs), rises([p5, p6, p7, p8, p9], rs), h4, Ta.both(rise_page(p5, rs), rises([p6, p7, p8, p9], rs), h5, Ta.both(rise_page(p6, rs), rises([p7, p8, p9], rs), h6, Ta.both(rise_page(p7, rs), rises([p8, p9], rs), h7, Ta.both(rise_page(p8, rs), rises([p9], rs), h8, Ta.both(rise_page(p9, rs), rises([], rs), h9, {==}))))))))))

def swift_rises() -> M.Yes(rises(Q.swift(), Q.swift())):
  all_up(Q.swift_0(), Q.swift_1(), Q.swift_2(), Q.swift_3(), Q.swift_4(), Q.swift_5(), Q.swift_6(), Q.swift_7(), Q.swift_8(), Q.swift_9(), Q.swift(), {==}, up_0(), up_1(), up_2(), up_3(), up_4(), up_5(), up_6(), up_7(), up_8(), up_9())
