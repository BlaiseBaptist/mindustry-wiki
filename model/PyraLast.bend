import Base
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

# Every state of a conveyor that takes a product out, one item at a time, with the
# visits until it is empty.
# Written by explore/pyratite/gen_belt.py. The kernel checks that nothing that can
# happen to the belt leads out of the list; the pages only make it faster.

def outs_0() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P0{}, 536870912, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 1n}},
    Ta.Row{Li.P1{0}, 536870912, 29n, Ta.Ix{0n, 2n}, Ta.Ix{0n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{18790482}, 18790482, 28n, Ta.Ix{0n, 3n}, Ta.Ix{0n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{37580964}, 37580964, 27n, Ta.Ix{0n, 4n}, Ta.Ix{0n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{56371448}, 56371448, 26n, Ta.Ix{0n, 5n}, Ta.Ix{0n, 5n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{75161928}, 75161928, 25n, Ta.Ix{0n, 6n}, Ta.Ix{0n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{93952408}, 93952408, 24n, Ta.Ix{0n, 7n}, Ta.Ix{0n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{112742888}, 112742888, 23n, Ta.Ix{0n, 8n}, Ta.Ix{0n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{131533368}, 131533368, 22n, Ta.Ix{0n, 9n}, Ta.Ix{0n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{150323856}, 150323856, 21n, Ta.Ix{0n, 10n}, Ta.Ix{0n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{169114336}, 169114336, 20n, Ta.Ix{0n, 11n}, Ta.Ix{0n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{187904816}, 187904816, 19n, Ta.Ix{0n, 12n}, Ta.Ix{0n, 12n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{206695296}, 206695296, 18n, Ta.Ix{0n, 13n}, Ta.Ix{0n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{225485776}, 225485776, 17n, Ta.Ix{0n, 14n}, Ta.Ix{0n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{244276256}, 244276256, 16n, Ta.Ix{0n, 15n}, Ta.Ix{0n, 15n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{263066736}, 263066736, 15n, Ta.Ix{0n, 16n}, Ta.Ix{0n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{281857216}, 281857216, 14n, Ta.Ix{0n, 17n}, Ta.Ix{0n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{300647712}, 300647712, 13n, Ta.Ix{0n, 18n}, Ta.Ix{0n, 18n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{319438208}, 319438208, 12n, Ta.Ix{0n, 19n}, Ta.Ix{0n, 19n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{338228704}, 338228704, 11n, Ta.Ix{0n, 20n}, Ta.Ix{0n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{357019200}, 357019200, 10n, Ta.Ix{0n, 21n}, Ta.Ix{0n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{375809696}, 375809696, 9n, Ta.Ix{0n, 22n}, Ta.Ix{0n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{394600192}, 394600192, 8n, Ta.Ix{0n, 23n}, Ta.Ix{0n, 23n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{413390688}, 413390688, 7n, Ta.Ix{0n, 24n}, Ta.Ix{0n, 24n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{432181184}, 432181184, 6n, Ta.Ix{0n, 25n}, Ta.Ix{0n, 25n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{450971680}, 450971680, 5n, Ta.Ix{0n, 26n}, Ta.Ix{0n, 26n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{469762176}, 469762176, 4n, Ta.Ix{0n, 27n}, Ta.Ix{0n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{488552672}, 488552672, 3n, Ta.Ix{0n, 28n}, Ta.Ix{0n, 28n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{507343168}, 507343168, 2n, Ta.Ix{0n, 29n}, Ta.Ix{0n, 29n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{526133664}, 526133664, 1n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs() -> +List<Ta.Page>:
  [outs_0()]

def outs_ok_0() -> M.Yes(Ta.page_fine(outs_0(), outs(), 18790482, 29n, False{})):
  {==}

def outs_all(+p0: Ta.Page, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +h0: M.Yes(Ta.page_fine(p0, rs, sp, most, jam))) -> M.Yes(Ta.pages_fine([p0], rs, sp, most, jam)):
  Ta.both(Ta.page_fine(p0, rs, sp, most, jam), Ta.pages_fine([], rs, sp, most, jam), h0, {==})

def outs_closed() -> M.Yes(Ta.pages_fine([outs_0()], outs(), 18790482, 29n, False{})):
  outs_all(outs_0(), outs(), 18790482, 29n, False{}, outs_ok_0())
