import Base
import ./Machine.bend as M
import ./MultiRows.bend as Ro
import ./PyraBelt.bend as Tb
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

# The two belts outside the 3x4 for one multi-press.
#
# outs(): the conveyor that takes the graphite. Two come at once, and only while it
# holds one at most and that is far enough on; the wait is the visits until then.
# Tb.ins() (PyraBelt.bend): the titanium belt that brings the coal. Here is checked
# besides that a coal put on it adds at most ten visits to its wait.
# Written by explore/multi/belts.py.

def outs_0() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P0{}, 536870912, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{1n, 4n}},
    Ta.Row{Li.P1{330175616}, 330175616, 0n, Ta.Ix{0n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{5n, 1n}},
    Ta.Row{Li.P1{348966112}, 348966112, 0n, Ta.Ix{0n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{5n, 2n}},
    Ta.Row{Li.P1{367756608}, 367756608, 0n, Ta.Ix{0n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{5n, 4n}},
    Ta.Row{Li.P1{386547104}, 386547104, 0n, Ta.Ix{0n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{5n, 7n}},
    Ta.Row{Li.P1{405337600}, 405337600, 0n, Ta.Ix{0n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{6n, 3n}},
    Ta.Row{Li.P1{424128096}, 424128096, 0n, Ta.Ix{0n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{7n, 0n}},
    Ta.Row{Li.P1{442918592}, 442918592, 0n, Ta.Ix{1n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{7n, 6n}}]}

def outs_1() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P1{461709088}, 461709088, 0n, Ta.Ix{1n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{8n, 5n}},
    Ta.Row{Li.P1{480499584}, 480499584, 0n, Ta.Ix{1n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{9n, 5n}},
    Ta.Row{Li.P1{499290080}, 499290080, 0n, Ta.Ix{1n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{10n, 6n}},
    Ta.Row{Li.P1{518080576}, 518080576, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{12n, 0n}},
    Ta.Row{Li.P2{0, 0}, 536870912, 29n, Ta.Ix{1n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{18790482, 0}, 0, 28n, Ta.Ix{1n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{37580964, 0}, 0, 27n, Ta.Ix{1n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{56371448, 0}, 0, 26n, Ta.Ix{2n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_2() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P2{75161928, 0}, 0, 25n, Ta.Ix{2n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{93952408, 0}, 0, 24n, Ta.Ix{2n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{112742888, 0}, 0, 23n, Ta.Ix{2n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{131533368, 0}, 0, 22n, Ta.Ix{2n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{150323856, 0}, 0, 21n, Ta.Ix{2n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{169114336, 0}, 0, 20n, Ta.Ix{2n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{187904816, 0}, 0, 19n, Ta.Ix{2n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{206695296, 0}, 0, 18n, Ta.Ix{3n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_3() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P2{225485776, 10737408}, 10737408, 17n, Ta.Ix{3n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{244276256, 29527888}, 29527888, 16n, Ta.Ix{3n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{263066736, 48318368}, 48318368, 15n, Ta.Ix{3n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{281857216, 67108848}, 67108848, 14n, Ta.Ix{3n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{300647712, 85899328}, 85899328, 13n, Ta.Ix{3n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{319438208, 104689808}, 104689808, 12n, Ta.Ix{3n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{338228704, 123480288}, 123480288, 11n, Ta.Ix{3n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{357019200, 142270768}, 142270768, 10n, Ta.Ix{4n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_4() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P2{375809696, 161061248}, 161061248, 9n, Ta.Ix{4n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{394600192, 179851728}, 179851728, 8n, Ta.Ix{4n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{413390688, 198642208}, 198642208, 7n, Ta.Ix{4n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{432181184, 217432688}, 217432688, 6n, Ta.Ix{4n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{450971680, 236223168}, 236223168, 5n, Ta.Ix{4n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{469762176, 255013648}, 255013648, 4n, Ta.Ix{4n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{488552672, 273804128}, 273804128, 3n, Ta.Ix{4n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{507343168, 292594624}, 292594624, 2n, Ta.Ix{5n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_5() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P2{526133664, 311385120}, 311385120, 1n, Ta.Ix{0n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{330175616, 0, 0}, 330175616, 29n, Ta.Ix{5n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{348966112, 0, 0}, 348966112, 29n, Ta.Ix{5n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{348966112, 18790482, 0}, 0, 28n, Ta.Ix{5n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{367756608, 0, 0}, 367756608, 29n, Ta.Ix{6n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{367756608, 18790482, 0}, 0, 28n, Ta.Ix{6n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{367756608, 37580964, 0}, 0, 27n, Ta.Ix{6n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{386547104, 0, 0}, 386547104, 29n, Ta.Ix{6n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_6() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{386547104, 18790482, 0}, 0, 28n, Ta.Ix{6n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{386547104, 37580964, 0}, 0, 27n, Ta.Ix{6n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{386547104, 56371448, 0}, 0, 26n, Ta.Ix{6n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{405337600, 0, 0}, 405337600, 29n, Ta.Ix{7n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{405337600, 18790482, 0}, 0, 28n, Ta.Ix{7n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{405337600, 37580964, 0}, 0, 27n, Ta.Ix{7n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{405337600, 56371448, 0}, 0, 26n, Ta.Ix{7n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{405337600, 75161928, 0}, 0, 25n, Ta.Ix{7n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_7() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{424128096, 0, 0}, 424128096, 29n, Ta.Ix{7n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{424128096, 18790482, 0}, 0, 28n, Ta.Ix{8n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{424128096, 37580964, 0}, 0, 27n, Ta.Ix{8n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{424128096, 56371448, 0}, 0, 26n, Ta.Ix{8n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{424128096, 75161928, 0}, 0, 25n, Ta.Ix{8n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{424128096, 93952408, 0}, 0, 24n, Ta.Ix{8n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{442918592, 0, 0}, 442918592, 29n, Ta.Ix{8n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{442918592, 18790482, 0}, 0, 28n, Ta.Ix{8n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_8() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{442918592, 37580964, 0}, 0, 27n, Ta.Ix{9n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{442918592, 56371448, 0}, 0, 26n, Ta.Ix{9n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{442918592, 75161928, 0}, 0, 25n, Ta.Ix{9n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{442918592, 93952408, 0}, 0, 24n, Ta.Ix{9n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{442918592, 112742888, 0}, 0, 23n, Ta.Ix{9n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{461709088, 0, 0}, 461709088, 29n, Ta.Ix{9n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{461709088, 18790482, 0}, 0, 28n, Ta.Ix{9n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{461709088, 37580964, 0}, 0, 27n, Ta.Ix{10n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_9() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{461709088, 56371448, 0}, 0, 26n, Ta.Ix{10n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{461709088, 75161928, 0}, 0, 25n, Ta.Ix{10n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{461709088, 93952408, 0}, 0, 24n, Ta.Ix{10n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{461709088, 112742888, 0}, 0, 23n, Ta.Ix{10n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{461709088, 131533368, 0}, 0, 22n, Ta.Ix{10n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 0, 0}, 480499584, 29n, Ta.Ix{10n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 18790482, 0}, 0, 28n, Ta.Ix{11n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 37580964, 0}, 0, 27n, Ta.Ix{11n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_10() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{480499584, 56371448, 0}, 0, 26n, Ta.Ix{11n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 75161928, 0}, 0, 25n, Ta.Ix{11n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 93952408, 0}, 0, 24n, Ta.Ix{11n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 112742888, 0}, 0, 23n, Ta.Ix{11n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 131533368, 0}, 0, 22n, Ta.Ix{11n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{480499584, 150323856, 0}, 0, 21n, Ta.Ix{11n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 0, 0}, 499290080, 29n, Ta.Ix{12n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 18790482, 0}, 0, 28n, Ta.Ix{12n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_11() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{499290080, 37580964, 0}, 0, 27n, Ta.Ix{12n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 56371448, 0}, 0, 26n, Ta.Ix{12n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 75161928, 0}, 0, 25n, Ta.Ix{12n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 93952408, 0}, 0, 24n, Ta.Ix{12n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 112742888, 0}, 0, 23n, Ta.Ix{12n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 131533368, 0}, 0, 22n, Ta.Ix{13n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 150323856, 0}, 0, 21n, Ta.Ix{13n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{499290080, 169114336, 0}, 0, 20n, Ta.Ix{13n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_12() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{518080576, 0, 0}, 518080576, 29n, Ta.Ix{1n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 18790482, 0}, 0, 28n, Ta.Ix{1n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 37580964, 0}, 0, 27n, Ta.Ix{1n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 56371448, 0}, 0, 26n, Ta.Ix{2n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 75161928, 0}, 0, 25n, Ta.Ix{2n, 1n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 93952408, 0}, 0, 24n, Ta.Ix{2n, 2n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 112742888, 0}, 0, 23n, Ta.Ix{2n, 3n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 131533368, 0}, 0, 22n, Ta.Ix{2n, 4n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs_13() -> Ta.Page:
  Ta.Page{[Ta.Row{Li.P3{518080576, 150323856, 0}, 0, 21n, Ta.Ix{2n, 5n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 169114336, 0}, 0, 20n, Ta.Ix{2n, 6n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{518080576, 187904816, 0}, 0, 19n, Ta.Ix{2n, 7n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}]}

def outs() -> +List<Ta.Page>:
  [outs_0(), outs_1(), outs_2(), outs_3(), outs_4(), outs_5(), outs_6(), outs_7(), outs_8(), outs_9(), outs_10(), outs_11(), outs_12(), outs_13()]

def outs_ok_0() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_0())):
  {==}

def outs_ok_1() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_1())):
  {==}

def outs_ok_2() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_2())):
  {==}

def outs_ok_3() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_3())):
  {==}

def outs_ok_4() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_4())):
  {==}

def outs_ok_5() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_5())):
  {==}

def outs_ok_6() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_6())):
  {==}

def outs_ok_7() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_7())):
  {==}

def outs_ok_8() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_8())):
  {==}

def outs_ok_9() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_9())):
  {==}

def outs_ok_10() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_10())):
  {==}

def outs_ok_11() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_11())):
  {==}

def outs_ok_12() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_12())):
  {==}

def outs_ok_13() -> M.Yes(Ro.page(~Ro.fair, outs(), outs_13())):
  {==}

def outs_ok_all(+rs: +List<Ta.Page>, +p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +p10: Ta.Page, +p11: Ta.Page, +p12: Ta.Page, +p13: Ta.Page, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13] == rs : +List<Ta.Page>}, +h0: M.Yes(Ro.page(~Ro.fair, rs, p0)), +h1: M.Yes(Ro.page(~Ro.fair, rs, p1)), +h2: M.Yes(Ro.page(~Ro.fair, rs, p2)), +h3: M.Yes(Ro.page(~Ro.fair, rs, p3)), +h4: M.Yes(Ro.page(~Ro.fair, rs, p4)), +h5: M.Yes(Ro.page(~Ro.fair, rs, p5)), +h6: M.Yes(Ro.page(~Ro.fair, rs, p6)), +h7: M.Yes(Ro.page(~Ro.fair, rs, p7)), +h8: M.Yes(Ro.page(~Ro.fair, rs, p8)), +h9: M.Yes(Ro.page(~Ro.fair, rs, p9)), +h10: M.Yes(Ro.page(~Ro.fair, rs, p10)), +h11: M.Yes(Ro.page(~Ro.fair, rs, p11)), +h12: M.Yes(Ro.page(~Ro.fair, rs, p12)), +h13: M.Yes(Ro.page(~Ro.fair, rs, p13))) -> M.Yes(Ro.pages(~Ro.fair, rs, rs)):
  %e : M.Yes(Ro.pages(~Ro.fair, rs, _))
  Ta.both(Ro.page(~Ro.fair, rs, p0), Ro.pages(~Ro.fair, rs, [p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13]), h0, Ta.both(Ro.page(~Ro.fair, rs, p1), Ro.pages(~Ro.fair, rs, [p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13]), h1, Ta.both(Ro.page(~Ro.fair, rs, p2), Ro.pages(~Ro.fair, rs, [p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13]), h2, Ta.both(Ro.page(~Ro.fair, rs, p3), Ro.pages(~Ro.fair, rs, [p4, p5, p6, p7, p8, p9, p10, p11, p12, p13]), h3, Ta.both(Ro.page(~Ro.fair, rs, p4), Ro.pages(~Ro.fair, rs, [p5, p6, p7, p8, p9, p10, p11, p12, p13]), h4, Ta.both(Ro.page(~Ro.fair, rs, p5), Ro.pages(~Ro.fair, rs, [p6, p7, p8, p9, p10, p11, p12, p13]), h5, Ta.both(Ro.page(~Ro.fair, rs, p6), Ro.pages(~Ro.fair, rs, [p7, p8, p9, p10, p11, p12, p13]), h6, Ta.both(Ro.page(~Ro.fair, rs, p7), Ro.pages(~Ro.fair, rs, [p8, p9, p10, p11, p12, p13]), h7, Ta.both(Ro.page(~Ro.fair, rs, p8), Ro.pages(~Ro.fair, rs, [p9, p10, p11, p12, p13]), h8, Ta.both(Ro.page(~Ro.fair, rs, p9), Ro.pages(~Ro.fair, rs, [p10, p11, p12, p13]), h9, Ta.both(Ro.page(~Ro.fair, rs, p10), Ro.pages(~Ro.fair, rs, [p11, p12, p13]), h10, Ta.both(Ro.page(~Ro.fair, rs, p11), Ro.pages(~Ro.fair, rs, [p12, p13]), h11, Ta.both(Ro.page(~Ro.fair, rs, p12), Ro.pages(~Ro.fair, rs, [p13]), h12, Ta.both(Ro.page(~Ro.fair, rs, p13), Ro.pages(~Ro.fair, rs, []), h13, {==}))))))))))))))

def outs_ok() -> M.Yes(Ro.pages(~Ro.fair, outs(), outs())):
  outs_ok_all(outs(), outs_0(), outs_1(), outs_2(), outs_3(), outs_4(), outs_5(), outs_6(), outs_7(), outs_8(), outs_9(), outs_10(), outs_11(), outs_12(), outs_13(), {==}, outs_ok_0(), outs_ok_1(), outs_ok_2(), outs_ok_3(), outs_ok_4(), outs_ok_5(), outs_ok_6(), outs_ok_7(), outs_ok_8(), outs_ok_9(), outs_ok_10(), outs_ok_11(), outs_ok_12(), outs_ok_13())

def ins_ok_0() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_0())):
  {==}

def ins_ok_1() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_1())):
  {==}

def ins_ok_2() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_2())):
  {==}

def ins_ok_3() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_3())):
  {==}

def ins_ok_4() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_4())):
  {==}

def ins_ok_5() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_5())):
  {==}

def ins_ok_6() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_6())):
  {==}

def ins_ok_7() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_7())):
  {==}

def ins_ok_8() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_8())):
  {==}

def ins_ok_9() -> M.Yes(Ro.page(~Ro.ten, Tb.ins(), Tb.ins_9())):
  {==}

def ins_ok_all(+rs: +List<Ta.Page>, +p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == rs : +List<Ta.Page>}, +h0: M.Yes(Ro.page(~Ro.ten, rs, p0)), +h1: M.Yes(Ro.page(~Ro.ten, rs, p1)), +h2: M.Yes(Ro.page(~Ro.ten, rs, p2)), +h3: M.Yes(Ro.page(~Ro.ten, rs, p3)), +h4: M.Yes(Ro.page(~Ro.ten, rs, p4)), +h5: M.Yes(Ro.page(~Ro.ten, rs, p5)), +h6: M.Yes(Ro.page(~Ro.ten, rs, p6)), +h7: M.Yes(Ro.page(~Ro.ten, rs, p7)), +h8: M.Yes(Ro.page(~Ro.ten, rs, p8)), +h9: M.Yes(Ro.page(~Ro.ten, rs, p9))) -> M.Yes(Ro.pages(~Ro.ten, rs, rs)):
  %e : M.Yes(Ro.pages(~Ro.ten, rs, _))
  Ta.both(Ro.page(~Ro.ten, rs, p0), Ro.pages(~Ro.ten, rs, [p1, p2, p3, p4, p5, p6, p7, p8, p9]), h0, Ta.both(Ro.page(~Ro.ten, rs, p1), Ro.pages(~Ro.ten, rs, [p2, p3, p4, p5, p6, p7, p8, p9]), h1, Ta.both(Ro.page(~Ro.ten, rs, p2), Ro.pages(~Ro.ten, rs, [p3, p4, p5, p6, p7, p8, p9]), h2, Ta.both(Ro.page(~Ro.ten, rs, p3), Ro.pages(~Ro.ten, rs, [p4, p5, p6, p7, p8, p9]), h3, Ta.both(Ro.page(~Ro.ten, rs, p4), Ro.pages(~Ro.ten, rs, [p5, p6, p7, p8, p9]), h4, Ta.both(Ro.page(~Ro.ten, rs, p5), Ro.pages(~Ro.ten, rs, [p6, p7, p8, p9]), h5, Ta.both(Ro.page(~Ro.ten, rs, p6), Ro.pages(~Ro.ten, rs, [p7, p8, p9]), h6, Ta.both(Ro.page(~Ro.ten, rs, p7), Ro.pages(~Ro.ten, rs, [p8, p9]), h7, Ta.both(Ro.page(~Ro.ten, rs, p8), Ro.pages(~Ro.ten, rs, [p9]), h8, Ta.both(Ro.page(~Ro.ten, rs, p9), Ro.pages(~Ro.ten, rs, []), h9, {==}))))))))))

def ins_ok() -> M.Yes(Ro.pages(~Ro.ten, Tb.ins(), Tb.ins())):
  ins_ok_all(Tb.ins(), Tb.ins_0(), Tb.ins_1(), Tb.ins_2(), Tb.ins_3(), Tb.ins_4(), Tb.ins_5(), Tb.ins_6(), Tb.ins_7(), Tb.ins_8(), Tb.ins_9(), {==}, ins_ok_0(), ins_ok_1(), ins_ok_2(), ins_ok_3(), ins_ok_4(), ins_ok_5(), ins_ok_6(), ins_ok_7(), ins_ok_8(), ins_ok_9())
