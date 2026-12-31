import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoFirm.bend as Fm
import ./GenAutoFlow.bend as Fw
import ./GenAutoOk.bend as Ok
import ./GenAutoScene.bend as Sc
import ./GenAutoSell.bend as Sl
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoTall.bend as Tl
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# What the update of a block that is no maker does to the numbers of the tick: from the five counts of GenAutoCount, which
# say of all other items at once that nothing changed. The head of a line and a maker need GenAutoGauge and GenAutoMeal too.

# ---- The lines of all items from the counts for one ----

def line_at(q: Bool, b: Bool, +e: S.Hall, +i: Nat, +item: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +iq: {Nat.is_eq(i, item) == q : Bool}, +line: Tl.Line(Sc.most(e, item), Sc.full(e, item), Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, xs)),
  +ev: {C.when(Bool.not(q), Sc.stock(e, i, zs)) == C.when(Bool.not(q), Sc.stock(e, i, xs)) : Nat}) -> Sc.LineAt(b, e, i, xs, zs):
  match q b:
    case True{} True{}:
      %Equal.sym(Nat, i, item, A.eq_of_is_eq(i, item, iq)) : Tl.Line(Sc.most(e, _), Sc.full(e, _), Sc.stock(e, _, xs), Sc.stock(e, _, zs), Sc.yet(e, xs))
      line
    case False{} True{}:
      Tl.line_none(Sc.most(e, i), Sc.full(e, i), Sc.stock(e, i, xs), Sc.stock(e, i, zs), Sc.yet(e, xs), ev)
    case True{} False{}:
      Unit{}
    case False{} False{}:
      Unit{}

def lines_of(n: Nat, +i: Nat, +e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +item: Nat, +line: Tl.Line(Sc.most(e, item), Sc.full(e, item), Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, xs)),
  +ho: {Co.others(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)), n, i) == Co.others(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)), n, i) : +List<Nat>}) -> Sc.Lines(n, i, e, xs, zs):
  match n:
    case 0n:
      Unit{}
    case 1n++r:
      (line_at(Nat.is_eq(i, item), Ok.used(Fm.mk_of(e), i), e, i, item, xs, zs, {==}, line,
        Equal.cong(+List<Nat>, Nat, z => Co.first(z), Co.others(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)), 1n+r, i), Co.others(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)), 1n+r, i), ho)),
        lines_of(r, 1n+i, e, xs, zs, item, line, Equal.cong(+List<Nat>, +List<Nat>, z => Co.after(z), Co.others(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)), 1n+r, i), Co.others(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)), 1n+r, i), ho)))

# ---- The goods ----

def goods_more(+t: Nat, +a: Nat, +b: Nat, +s: Nat, +s2: Nat, +e: {b == a : Nat}, +h: T.Le(s, s2)) -> T.Le(Nat.add(a, Nat.mul(t, s)), Nat.add(b, Nat.mul(t, s2))):
  A.add_le_add(a, b, Nat.mul(t, s), Nat.mul(t, s2), A.le_of_eq(a, b, Equal.sym(Nat, b, a, e)), A.mul_le_mul_l(t, s, s2, h))

def worth_num(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +s: Nat, +s2: Nat, +e: {Nat.add(b, x) == Nat.add(a, y) : Nat}, +h: T.Le(Nat.add(x, s), Nat.add(y, s2))) -> T.Le(Nat.add(a, s), Nat.add(b, s2)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.Plus{T.V{3n}, T.V{5n}}}], [a, b, x, y, s, s2],
    (A.le_of_eq(Nat.add(a, y), Nat.add(b, x), Equal.sym(Nat, Nat.add(b, x), Nat.add(a, y), e)), (h, Unit{})), {==})

# ---- The line of one item changes ----

# g, g2: the credit of its head before and after.
law level_five:
  for +e: S.Hall
  for +warm: Bool
  for v: Sc.Eve
  for +xs: +List<C.Spot>
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +out: G.Work
  for +item: Nat
  for +g: Nat
  for +g2: Nat
  for +five: {Co.more_here(g, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(g2, Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}
  for +line: Tl.Line(Sc.most(e, item), Sc.full(e, item), Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, xs))
  for +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out))
  for h: Sc.Level(e, warm, v, xs, w)
  Sc.Level(e, warm, v, zs, out)

def level_five(e, warm, v, xs, zs, w, out, item, g, g2, five, line, hs, h):
  +a = {Co.more_here(g, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)))) : Co.Five}
  +b = {Co.more_here(g2, Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}
  Sc.level_on(e, warm, v, xs, zs, w, out, lines_of(Sc.items(e), 0n, e, xs, zs, item, line, Equal.cong(Co.Five, +List<Nat>, z => Fw.c_other(z), a, b, five)),
    Equal.cong(Co.Five, Nat, z => Fw.c_yet(z), a, b, five), Equal.cong(Co.Five, Nat, z => Fw.c_did(z), a, b, five),
    goods_more(G.ticks_of(Fm.mk_of(e)), Ta.sum(S.h_q(e), xs, Ta.Worth{}), Ta.sum(S.h_q(e), zs, Ta.Worth{}), Sl.sold_of(w), Sl.sold_of(out), Equal.cong(Co.Five, Nat, z => Fw.c_worth(z), a, b, five), hs), h)

def line_yet(+v: Nat, +mb: Nat, +s: Nat, +s2: Nat, +y: Nat, +y2: Nat, +e: {y2 == y : Nat}, h: Tl.Line(v, mb, s, s2, y2)) -> Tl.Line(v, mb, s, s2, y):
  %e : Tl.Line(v, mb, s, s2, _)
  h

# ---- Nothing that counts changes ----

law level_even:
  for +e: S.Hall
  for +warm: Bool
  for v: Sc.Eve
  for +xs: +List<C.Spot>
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +out: G.Work
  for +item: Nat
  for +five: {Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e))) == Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e))) : Co.Five}
  for +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out))
  for h: Sc.Level(e, warm, v, xs, w)
  Sc.Level(e, warm, v, zs, out)

def level_even(e, warm, v, xs, zs, w, out, item, five, hs, h):
  +a = {Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e))) : Co.Five}
  +b = {Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e))) : Co.Five}
  level_five(e, warm, v, xs, zs, w, out, item, 0n, 0n, Equal.cong(Co.Five, Co.Five, z => Co.more_here(0n, z), a, b, five),
    Tl.line_none(Sc.most(e, item), Sc.full(e, item), Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, xs), Equal.cong(Co.Five, Nat, z => Fw.c_here(z), a, b, five)), hs, h)

# ---- One spot changes and nothing else ----

# The spot may give goods away, if they are sold.
law level_set:
  for +e: S.Hall
  for +warm: Bool
  for v: Sc.Eve
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +out: G.Work
  for +j: Nat
  for +x: C.Spot
  for +y: C.Spot
  for +item: Nat
  for +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +eh: {Ta.val(S.h_q(e), Ta.InLine{item, Sp.r_m(S.h_r(e))}, x) == Ta.val(S.h_q(e), Ta.InLine{item, Sp.r_m(S.h_r(e))}, y) : Nat}
  for +eo: {Co.ones_of(S.h_q(e), x, item, Sp.r_m(S.h_r(e)), Sc.items(e), 0n) == Co.ones_of(S.h_q(e), y, item, Sp.r_m(S.h_r(e)), Sc.items(e), 0n) : +List<Nat>}
  for +ey: {Ta.val(S.h_q(e), Ta.Yet{}, x) == Ta.val(S.h_q(e), Ta.Yet{}, y) : Nat}
  for +ed: {Ta.val(S.h_q(e), Ta.Did{}, x) == Ta.val(S.h_q(e), Ta.Did{}, y) : Nat}
  for +hw: T.Le(Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, x), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w))), Nat.add(Ta.val(S.h_q(e), Ta.Worth{}, y), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(out))))
  for h: Sc.Level(e, warm, v, xs, w)
  Sc.Level(e, warm, v, List.set(&2, C.Spot, xs, j, y), out)

def level_set(e, warm, v, xs, w, out, j, x, y, item, get, eh, eo, ey, ed, hw, h):
  +q = {S.h_q(e) : Ta.Of}
  +zs = {List.set(&2, C.Spot, xs, j, y) : +List<C.Spot>}
  +m = {Sp.r_m(S.h_r(e)) : Nat}
  +t = {G.ticks_of(Fm.mk_of(e)) : Nat}
  Sc.level_on(e, warm, v, xs, zs, w, out,
    lines_of(Sc.items(e), 0n, e, xs, zs, item, Tl.line_none(Sc.most(e, item), Sc.full(e, item), Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, xs), Ta.sum_same(q, xs, j, Ta.InLine{item, m}, x, y, get, eh)),
      Co.others_same(q, xs, j, x, y, item, m, Sc.items(e), 0n, get, eo)),
    Ta.sum_same(q, xs, j, Ta.Yet{}, x, y, get, ey), Ta.sum_same(q, xs, j, Ta.Did{}, x, y, get, ed),
    worth_num(Ta.sum(q, xs, Ta.Worth{}), Ta.sum(q, zs, Ta.Worth{}), Ta.val(q, Ta.Worth{}, x), Ta.val(q, Ta.Worth{}, y), Nat.mul(t, Sl.sold_of(w)), Nat.mul(t, Sl.sold_of(out)), Ta.sum_set(q, xs, j, Ta.Worth{}, x, y, get), hw), h)
