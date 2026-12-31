import Base
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

# Every state of a conveyor that takes a product out, one item at a time, with the
# visits until it is empty.
# Written by explore/pyratite/gen_belt.py. The kernel checks that nothing that can
# happen to the belt leads out of the list; the pages only make it faster.

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +h: M.Yes(Ta.all_fine(xs, rs, sp, most, jam)), +i: M.Yes(Ta.all_fine(ys, rs, sp, most, jam))) ->
    M.Yes(Ta.all_fine(List.append(&2, Ta.Row, xs, ys), rs, sp, most, jam)):
  match xs:
    case Nil{}:
      i
    case Con{+r, +t}:
      Ta.both(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(List.append(&2, Ta.Row, t, ys), rs, sp, most, jam),
        M.left(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(t, rs, sp, most, jam), h),
        rows_join(t, ys, rs, sp, most, jam, M.right(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(t, rs, sp, most, jam), h), i))

def outs_0_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P0{}, 536870912, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 1n}},
    Ta.Row{Li.P1{0}, 536870912, 29n, Ta.Ix{0n, 2n}, Ta.Ix{0n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{18790482}, 18790482, 28n, Ta.Ix{0n, 3n}, Ta.Ix{0n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{37580964}, 37580964, 27n, Ta.Ix{0n, 4n}, Ta.Ix{0n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{56371448}, 56371448, 26n, Ta.Ix{0n, 5n}, Ta.Ix{0n, 5n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{75161928}, 75161928, 25n, Ta.Ix{0n, 6n}, Ta.Ix{0n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{93952408}, 93952408, 24n, Ta.Ix{0n, 7n}, Ta.Ix{0n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{112742888}, 112742888, 23n, Ta.Ix{0n, 8n}, Ta.Ix{0n, 8n}, Ta.Ix{0n, 0n}}]

def outs_0_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P1{131533368}, 131533368, 22n, Ta.Ix{0n, 9n}, Ta.Ix{0n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{150323856}, 150323856, 21n, Ta.Ix{0n, 10n}, Ta.Ix{0n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{169114336}, 169114336, 20n, Ta.Ix{0n, 11n}, Ta.Ix{0n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{187904816}, 187904816, 19n, Ta.Ix{0n, 12n}, Ta.Ix{0n, 12n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{206695296}, 206695296, 18n, Ta.Ix{0n, 13n}, Ta.Ix{0n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{225485776}, 225485776, 17n, Ta.Ix{0n, 14n}, Ta.Ix{0n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{244276256}, 244276256, 16n, Ta.Ix{0n, 15n}, Ta.Ix{0n, 15n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{263066736}, 263066736, 15n, Ta.Ix{0n, 16n}, Ta.Ix{0n, 16n}, Ta.Ix{0n, 0n}}]

def outs_0_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P1{281857216}, 281857216, 14n, Ta.Ix{0n, 17n}, Ta.Ix{0n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{300647712}, 300647712, 13n, Ta.Ix{0n, 18n}, Ta.Ix{0n, 18n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{319438208}, 319438208, 12n, Ta.Ix{0n, 19n}, Ta.Ix{0n, 19n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{338228704}, 338228704, 11n, Ta.Ix{0n, 20n}, Ta.Ix{0n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{357019200}, 357019200, 10n, Ta.Ix{0n, 21n}, Ta.Ix{0n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{375809696}, 375809696, 9n, Ta.Ix{0n, 22n}, Ta.Ix{0n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{394600192}, 394600192, 8n, Ta.Ix{0n, 23n}, Ta.Ix{0n, 23n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{413390688}, 413390688, 7n, Ta.Ix{0n, 24n}, Ta.Ix{0n, 24n}, Ta.Ix{0n, 0n}}]

def outs_0_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P1{432181184}, 432181184, 6n, Ta.Ix{0n, 25n}, Ta.Ix{0n, 25n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{450971680}, 450971680, 5n, Ta.Ix{0n, 26n}, Ta.Ix{0n, 26n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{469762176}, 469762176, 4n, Ta.Ix{0n, 27n}, Ta.Ix{0n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{488552672}, 488552672, 3n, Ta.Ix{0n, 28n}, Ta.Ix{0n, 28n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{507343168}, 507343168, 2n, Ta.Ix{0n, 29n}, Ta.Ix{0n, 29n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{526133664}, 526133664, 1n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]

def outs_0() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, outs_0_0(), List.append(&2, Ta.Row, outs_0_1(), List.append(&2, Ta.Row, outs_0_2(), outs_0_3())))}

def outs() -> +List<Ta.Page>:
  [outs_0()]

def outs_ok_0_0() -> M.Yes(Ta.all_fine(outs_0_0(), outs(), 18790482, 29n, False{})):
  {==}

def outs_ok_0_1() -> M.Yes(Ta.all_fine(outs_0_1(), outs(), 18790482, 29n, False{})):
  {==}

def outs_ok_0_2() -> M.Yes(Ta.all_fine(outs_0_2(), outs(), 18790482, 29n, False{})):
  {==}

def outs_ok_0_3() -> M.Yes(Ta.all_fine(outs_0_3(), outs(), 18790482, 29n, False{})):
  {==}

def outs_page4(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +c3: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, c3)))} == p : Ta.Page}, +h0: M.Yes(Ta.all_fine(c0, rs, sp, most, jam)), +h1: M.Yes(Ta.all_fine(c1, rs, sp, most, jam)), +h2: M.Yes(Ta.all_fine(c2, rs, sp, most, jam)), +h3: M.Yes(Ta.all_fine(c3, rs, sp, most, jam))) -> M.Yes(Ta.page_fine(p, rs, sp, most, jam)):
  %e : M.Yes(Ta.page_fine(_, rs, sp, most, jam))
  rows_join(c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, c3)), rs, sp, most, jam, h0, rows_join(c1, List.append(&2, Ta.Row, c2, c3), rs, sp, most, jam, h1, rows_join(c2, c3, rs, sp, most, jam, h2, h3)))

def outs_ok_0() -> M.Yes(Ta.page_fine(outs_0(), outs(), 18790482, 29n, False{})):
  outs_page4(outs_0_0(), outs_0_1(), outs_0_2(), outs_0_3(), outs_0(), outs(), 18790482, 29n, False{}, {==}, outs_ok_0_0(), outs_ok_0_1(), outs_ok_0_2(), outs_ok_0_3())

def outs_all(+p0: Ta.Page, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +e: {[p0] == rs : +List<Ta.Page>}, +h0: M.Yes(Ta.page_fine(p0, rs, sp, most, jam))) -> M.Yes(Ta.pages_fine(rs, rs, sp, most, jam)):
  %e : M.Yes(Ta.pages_fine(_, rs, sp, most, jam))
  Ta.both(Ta.page_fine(p0, rs, sp, most, jam), Ta.pages_fine([], rs, sp, most, jam), h0, {==})

def outs_closed() -> M.Yes(Ta.pages_fine(outs(), outs(), 18790482, 29n, False{})):
  outs_all(outs_0(), outs(), 18790482, 29n, False{}, {==}, outs_ok_0())
