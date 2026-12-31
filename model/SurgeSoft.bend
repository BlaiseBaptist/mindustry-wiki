import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraSlow.bend as Sl
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# Two more facts about belts that bring items to a maker, beside PyraTable.bend and
# PyraIn.bend: an item that comes makes the belt wait at most `step` visits longer
# (12 for a conveyor), and what holds when a maker that takes 20 of an item is full.
# Written by explore/surge/gen/gen_soft.py and fill.py.

def soft(r: Ta.Row, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match r:
    case Ta.Row{+b, +low, +n, x, y, +z}:
      Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(n, step)))

def all_soft(xs: +List<Ta.Row>, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      soft(r, rs, step) && all_soft(rest, rs, step)

def page_soft(p: Ta.Page, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match p:
    case Ta.Page{rows}:
      all_soft(rows, rs, step)

def pages_soft(ps: +List<Ta.Page>, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, rest}:
      page_soft(p, rs, step) && pages_soft(rest, rs, step)

def soft_in(r: Maybe<&2, Ta.Row>, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      soft(x, rs, step)

def row_is(r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +step: Nat, +f: M.Yes(soft_in(r, rs, step)), +h: M.Yes(Ta.is_row(r, b, low))) ->
    M.Yes(soft(Ta.Row{b, low, Ta.wait_in(r), Ta.go_in(r), Ta.held_in(r), Ta.more_in(r)}, rs, step)):
  match r:
    case None{}:
      Empty.absurd(M.Yes(soft(Ta.Row{b, low, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}, rs, step)), M.clash(h))
    case Some{Ta.Row{+pos, +l, +n, +x, +y, +z}}:
      %Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(soft(Ta.Row{_, low, n, x, y, z}, rs, step))
      %M.u32_sound(l, low, M.left(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(soft(Ta.Row{pos, _, n, x, y, z}, rs, step))
      f

def get_soft(xs: +List<Ta.Row>, i: Nat, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(all_soft(xs, rs, step))) -> M.Yes(soft_in(List.get(&2, Ta.Row, xs, i), rs, step)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(soft(r, rs, step), all_soft(t, rs, step), ok)
    case Con{+r, +t} 1n+j:
      get_soft(t, j, rs, step, M.right(soft(r, rs, step), all_soft(t, rs, step), ok))

def page_get(p: Ta.Page, +j: Nat, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(page_soft(p, rs, step))) -> M.Yes(soft_in(Ta.row_on(Some{p}, j), rs, step)):
  match p:
    case Ta.Page{+rows}:
      get_soft(rows, j, rs, step, ok)

def book_soft(ps: +List<Ta.Page>, u: Nat, +v: Nat, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(pages_soft(ps, rs, step))) -> M.Yes(soft_in(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), rs, step)):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_get(p, v, rs, step, M.left(page_soft(p, rs, step), pages_soft(t, rs, step), ok))
    case Con{+p, +t} 1n+w:
      book_soft(t, w, v, rs, step, M.right(page_soft(p, rs, step), pages_soft(t, rs, step), ok))

def look_soft(i: Ta.Ix, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(pages_soft(rs, rs, step))) -> M.Yes(soft_in(Ta.look(rs, i), rs, step)):
  match i:
    case Ta.Ix{+u, +v}:
      book_soft(rs, u, v, rs, step, ok)

# An item comes.
def k_climb(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +step: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +sf: M.Yes(pages_soft(rs, rs, step)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w), +h: M.Yes(Li.takes(b, low) && True{}), +t: M.Yes(Li.takes(b, low))) ->
    Ta.K(rs, Li.push(b), low, Nat.add(w, step)):
  (+i, p) = k
  (+a, +e) = p
  +z = {Ta.more_in(Ta.look(rs, i)) : Ta.Ix}
  +u = {Ta.use(Li.takes(b, low) && True{}, Ta.at(rs, z, Li.push(b), low) && Nat.is_le(Ta.wait(rs, z), most), Ta.fact2(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), z, Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)), h) : M.Yes(Ta.at(rs, z, Li.push(b), low) && Nat.is_le(Ta.wait(rs, z), most))}
  +v = {Ta.use(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(Ta.wait(rs, i), step)), row_is(Ta.look(rs, i), b, low, rs, step, look_soft(i, rs, step, sf), a), t) : T.Le(Ta.wait(rs, z), Nat.add(Ta.wait(rs, i), step))}
  (z, (M.left(Ta.at(rs, z, Li.push(b), low), Nat.is_le(Ta.wait(rs, z), most), u), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Ta.wait(rs, z), w, step, Ta.wait(rs, i)], (v, (e, Unit{})), {==})))

# Two bounds on the wait at once.
def Two(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +w: Nat, +most: Nat) -> Data:
  Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), M.Both(T.Le(v, w), T.Le(v, most)))>

def k_two(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w)) -> Two(rs, b, low, w, most):
  (+i, p) = k
  (+a, +e) = p
  (Ta.wait(rs, i), ((i, (a, A.le_refl(Ta.wait(rs, i)))), (e, Ta.fact3(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), Ta.more_in(Ta.look(rs, i)), Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)))))

# ---- The conveyor's list ----

def slow_0() -> M.Yes(page_soft(Sl.slow_0(), Sl.slow(), 12n)):
  {==}

def slow_1() -> M.Yes(page_soft(Sl.slow_1(), Sl.slow(), 12n)):
  {==}

def slow_2() -> M.Yes(page_soft(Sl.slow_2(), Sl.slow(), 12n)):
  {==}

def slow_3() -> M.Yes(page_soft(Sl.slow_3(), Sl.slow(), 12n)):
  {==}

def slow_4() -> M.Yes(page_soft(Sl.slow_4(), Sl.slow(), 12n)):
  {==}

def slow_5() -> M.Yes(page_soft(Sl.slow_5(), Sl.slow(), 12n)):
  {==}

def slow_6() -> M.Yes(page_soft(Sl.slow_6(), Sl.slow(), 12n)):
  {==}

def slow_7() -> M.Yes(page_soft(Sl.slow_7(), Sl.slow(), 12n)):
  {==}

def slow_8() -> M.Yes(page_soft(Sl.slow_8(), Sl.slow(), 12n)):
  {==}

def slow_9() -> M.Yes(page_soft(Sl.slow_9(), Sl.slow(), 12n)):
  {==}

def slow_10() -> M.Yes(page_soft(Sl.slow_10(), Sl.slow(), 12n)):
  {==}

def slow_11() -> M.Yes(page_soft(Sl.slow_11(), Sl.slow(), 12n)):
  {==}

def slow_12() -> M.Yes(page_soft(Sl.slow_12(), Sl.slow(), 12n)):
  {==}

def slow_13() -> M.Yes(page_soft(Sl.slow_13(), Sl.slow(), 12n)):
  {==}

def slow_14() -> M.Yes(page_soft(Sl.slow_14(), Sl.slow(), 12n)):
  {==}

def slow_15() -> M.Yes(page_soft(Sl.slow_15(), Sl.slow(), 12n)):
  {==}

def slow_16() -> M.Yes(page_soft(Sl.slow_16(), Sl.slow(), 12n)):
  {==}

def slow_17() -> M.Yes(page_soft(Sl.slow_17(), Sl.slow(), 12n)):
  {==}

def slow_18() -> M.Yes(page_soft(Sl.slow_18(), Sl.slow(), 12n)):
  {==}

def slow_19() -> M.Yes(page_soft(Sl.slow_19(), Sl.slow(), 12n)):
  {==}

def slow_20() -> M.Yes(page_soft(Sl.slow_20(), Sl.slow(), 12n)):
  {==}

def slow_21() -> M.Yes(page_soft(Sl.slow_21(), Sl.slow(), 12n)):
  {==}

def slow_22() -> M.Yes(page_soft(Sl.slow_22(), Sl.slow(), 12n)):
  {==}

def slow_23() -> M.Yes(page_soft(Sl.slow_23(), Sl.slow(), 12n)):
  {==}

def slow_24() -> M.Yes(page_soft(Sl.slow_24(), Sl.slow(), 12n)):
  {==}

def slow_25() -> M.Yes(page_soft(Sl.slow_25(), Sl.slow(), 12n)):
  {==}

def slow_26() -> M.Yes(page_soft(Sl.slow_26(), Sl.slow(), 12n)):
  {==}

def slow_27() -> M.Yes(page_soft(Sl.slow_27(), Sl.slow(), 12n)):
  {==}

def slow_28() -> M.Yes(page_soft(Sl.slow_28(), Sl.slow(), 12n)):
  {==}

def slow_29() -> M.Yes(page_soft(Sl.slow_29(), Sl.slow(), 12n)):
  {==}

def slow_30() -> M.Yes(page_soft(Sl.slow_30(), Sl.slow(), 12n)):
  {==}

def slow_31() -> M.Yes(page_soft(Sl.slow_31(), Sl.slow(), 12n)):
  {==}

def slow_32() -> M.Yes(page_soft(Sl.slow_32(), Sl.slow(), 12n)):
  {==}

def slow_33() -> M.Yes(page_soft(Sl.slow_33(), Sl.slow(), 12n)):
  {==}

def slow_34() -> M.Yes(page_soft(Sl.slow_34(), Sl.slow(), 12n)):
  {==}

def slow_35() -> M.Yes(page_soft(Sl.slow_35(), Sl.slow(), 12n)):
  {==}

def slow_36() -> M.Yes(page_soft(Sl.slow_36(), Sl.slow(), 12n)):
  {==}

def slow_37() -> M.Yes(page_soft(Sl.slow_37(), Sl.slow(), 12n)):
  {==}

def slow_38() -> M.Yes(page_soft(Sl.slow_38(), Sl.slow(), 12n)):
  {==}

def slow_39() -> M.Yes(page_soft(Sl.slow_39(), Sl.slow(), 12n)):
  {==}

def slow_all(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +p10: Ta.Page, +p11: Ta.Page, +p12: Ta.Page, +p13: Ta.Page, +p14: Ta.Page, +p15: Ta.Page, +p16: Ta.Page, +p17: Ta.Page, +p18: Ta.Page, +p19: Ta.Page, +p20: Ta.Page, +p21: Ta.Page, +p22: Ta.Page, +p23: Ta.Page, +p24: Ta.Page, +p25: Ta.Page, +p26: Ta.Page, +p27: Ta.Page, +p28: Ta.Page, +p29: Ta.Page, +p30: Ta.Page, +p31: Ta.Page, +p32: Ta.Page, +p33: Ta.Page, +p34: Ta.Page, +p35: Ta.Page, +p36: Ta.Page, +p37: Ta.Page, +p38: Ta.Page, +p39: Ta.Page, +rs: +List<Ta.Page>, +step: Nat, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39] == rs : +List<Ta.Page>}, +h0: M.Yes(page_soft(p0, rs, step)), +h1: M.Yes(page_soft(p1, rs, step)), +h2: M.Yes(page_soft(p2, rs, step)), +h3: M.Yes(page_soft(p3, rs, step)), +h4: M.Yes(page_soft(p4, rs, step)), +h5: M.Yes(page_soft(p5, rs, step)), +h6: M.Yes(page_soft(p6, rs, step)), +h7: M.Yes(page_soft(p7, rs, step)), +h8: M.Yes(page_soft(p8, rs, step)), +h9: M.Yes(page_soft(p9, rs, step)), +h10: M.Yes(page_soft(p10, rs, step)), +h11: M.Yes(page_soft(p11, rs, step)), +h12: M.Yes(page_soft(p12, rs, step)), +h13: M.Yes(page_soft(p13, rs, step)), +h14: M.Yes(page_soft(p14, rs, step)), +h15: M.Yes(page_soft(p15, rs, step)), +h16: M.Yes(page_soft(p16, rs, step)), +h17: M.Yes(page_soft(p17, rs, step)), +h18: M.Yes(page_soft(p18, rs, step)), +h19: M.Yes(page_soft(p19, rs, step)), +h20: M.Yes(page_soft(p20, rs, step)), +h21: M.Yes(page_soft(p21, rs, step)), +h22: M.Yes(page_soft(p22, rs, step)), +h23: M.Yes(page_soft(p23, rs, step)), +h24: M.Yes(page_soft(p24, rs, step)), +h25: M.Yes(page_soft(p25, rs, step)), +h26: M.Yes(page_soft(p26, rs, step)), +h27: M.Yes(page_soft(p27, rs, step)), +h28: M.Yes(page_soft(p28, rs, step)), +h29: M.Yes(page_soft(p29, rs, step)), +h30: M.Yes(page_soft(p30, rs, step)), +h31: M.Yes(page_soft(p31, rs, step)), +h32: M.Yes(page_soft(p32, rs, step)), +h33: M.Yes(page_soft(p33, rs, step)), +h34: M.Yes(page_soft(p34, rs, step)), +h35: M.Yes(page_soft(p35, rs, step)), +h36: M.Yes(page_soft(p36, rs, step)), +h37: M.Yes(page_soft(p37, rs, step)), +h38: M.Yes(page_soft(p38, rs, step)), +h39: M.Yes(page_soft(p39, rs, step))) -> M.Yes(pages_soft(rs, rs, step)):
  %e : M.Yes(pages_soft(_, rs, step))
  Ta.both(page_soft(p0, rs, step), pages_soft([p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h0, Ta.both(page_soft(p1, rs, step), pages_soft([p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h1, Ta.both(page_soft(p2, rs, step), pages_soft([p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h2, Ta.both(page_soft(p3, rs, step), pages_soft([p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h3, Ta.both(page_soft(p4, rs, step), pages_soft([p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h4, Ta.both(page_soft(p5, rs, step), pages_soft([p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h5, Ta.both(page_soft(p6, rs, step), pages_soft([p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h6, Ta.both(page_soft(p7, rs, step), pages_soft([p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h7, Ta.both(page_soft(p8, rs, step), pages_soft([p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h8, Ta.both(page_soft(p9, rs, step), pages_soft([p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h9, Ta.both(page_soft(p10, rs, step), pages_soft([p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h10, Ta.both(page_soft(p11, rs, step), pages_soft([p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h11, Ta.both(page_soft(p12, rs, step), pages_soft([p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h12, Ta.both(page_soft(p13, rs, step), pages_soft([p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h13, Ta.both(page_soft(p14, rs, step), pages_soft([p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h14, Ta.both(page_soft(p15, rs, step), pages_soft([p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h15, Ta.both(page_soft(p16, rs, step), pages_soft([p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h16, Ta.both(page_soft(p17, rs, step), pages_soft([p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h17, Ta.both(page_soft(p18, rs, step), pages_soft([p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h18, Ta.both(page_soft(p19, rs, step), pages_soft([p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h19, Ta.both(page_soft(p20, rs, step), pages_soft([p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h20, Ta.both(page_soft(p21, rs, step), pages_soft([p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h21, Ta.both(page_soft(p22, rs, step), pages_soft([p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h22, Ta.both(page_soft(p23, rs, step), pages_soft([p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h23, Ta.both(page_soft(p24, rs, step), pages_soft([p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h24, Ta.both(page_soft(p25, rs, step), pages_soft([p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h25, Ta.both(page_soft(p26, rs, step), pages_soft([p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h26, Ta.both(page_soft(p27, rs, step), pages_soft([p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h27, Ta.both(page_soft(p28, rs, step), pages_soft([p29, p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h28, Ta.both(page_soft(p29, rs, step), pages_soft([p30, p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h29, Ta.both(page_soft(p30, rs, step), pages_soft([p31, p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h30, Ta.both(page_soft(p31, rs, step), pages_soft([p32, p33, p34, p35, p36, p37, p38, p39], rs, step), h31, Ta.both(page_soft(p32, rs, step), pages_soft([p33, p34, p35, p36, p37, p38, p39], rs, step), h32, Ta.both(page_soft(p33, rs, step), pages_soft([p34, p35, p36, p37, p38, p39], rs, step), h33, Ta.both(page_soft(p34, rs, step), pages_soft([p35, p36, p37, p38, p39], rs, step), h34, Ta.both(page_soft(p35, rs, step), pages_soft([p36, p37, p38, p39], rs, step), h35, Ta.both(page_soft(p36, rs, step), pages_soft([p37, p38, p39], rs, step), h36, Ta.both(page_soft(p37, rs, step), pages_soft([p38, p39], rs, step), h37, Ta.both(page_soft(p38, rs, step), pages_soft([p39], rs, step), h38, Ta.both(page_soft(p39, rs, step), pages_soft([], rs, step), h39, {==}))))))))))))))))))))))))))))))))))))))))

def slow_soft() -> M.Yes(pages_soft(Sl.slow(), Sl.slow(), 12n)):
  slow_all(Sl.slow_0(), Sl.slow_1(), Sl.slow_2(), Sl.slow_3(), Sl.slow_4(), Sl.slow_5(), Sl.slow_6(), Sl.slow_7(), Sl.slow_8(), Sl.slow_9(), Sl.slow_10(), Sl.slow_11(), Sl.slow_12(), Sl.slow_13(), Sl.slow_14(), Sl.slow_15(), Sl.slow_16(), Sl.slow_17(), Sl.slow_18(), Sl.slow_19(), Sl.slow_20(), Sl.slow_21(), Sl.slow_22(), Sl.slow_23(), Sl.slow_24(), Sl.slow_25(), Sl.slow_26(), Sl.slow_27(), Sl.slow_28(), Sl.slow_29(), Sl.slow_30(), Sl.slow_31(), Sl.slow_32(), Sl.slow_33(), Sl.slow_34(), Sl.slow_35(), Sl.slow_36(), Sl.slow_37(), Sl.slow_38(), Sl.slow_39(), Sl.slow(), 12n, {==}, slow_0(), slow_1(), slow_2(), slow_3(), slow_4(), slow_5(), slow_6(), slow_7(), slow_8(), slow_9(), slow_10(), slow_11(), slow_12(), slow_13(), slow_14(), slow_15(), slow_16(), slow_17(), slow_18(), slow_19(), slow_20(), slow_21(), slow_22(), slow_23(), slow_24(), slow_25(), slow_26(), slow_27(), slow_28(), slow_29(), slow_30(), slow_31(), slow_32(), slow_33(), slow_34(), slow_35(), slow_36(), slow_37(), slow_38(), slow_39())

# ---- A full maker ----

# The front item is refused: the maker holds twenty.
def item_held(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u),
  +top: Nat, +most: Nat, +full: T.Le(20n, a), +t: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)),
  +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(26n, q), C))) -> Su.Item(N, q, C, E, R, a, 1n+n, lag, most, u):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(20n, a, q, full) : T.Le(Nat.mul(20n, q), Nat.mul(a, q))}
  (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{3n}}, T.V{7n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.V{9n}}}, T.Claim{T.Times{20n, T.V{3n}}, T.V{2n}}, T.Claim{T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{1n}}}, T.Plus{T.Times{26n, T.V{3n}}, T.V{6n}}}], [lag, Nat.mul(most, N), Nat.mul(a, q), q, Nat.mul(n, q), R, C, Nat.mul(u, N), top, N], (t, (ma, (h4, Unit{}))), {==}), h5))

def in_held(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +full: T.Le(20n, a), +top: Nat, +t: T.Le(lag, Nat.add(top, N)),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(26n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), In.stay_left(b, speed), In.clear_stay(b, speed),
    (%Equal.sym(Nat, Li.count(b), 1n+A.pred(Li.count(b)), In.full_count(b, n)) : Su.Item(N, q, C, E, R, a, _, lag, most, u);
      item_held(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%In.full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), top, most, full, t, h5, h4)))
