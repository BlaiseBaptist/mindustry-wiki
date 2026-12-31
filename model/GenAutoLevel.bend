import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoFirm.bend as Fm
import ./GenAutoFlow.bend as Fw
import ./GenAutoMeal.bend as Ml
import ./GenAutoOk.bend as Ok
import ./GenAutoScene.bend as Sc
import ./GenAutoSell.bend as Sl
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoTall.bend as Tl
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What the update of a block that is no maker does to the numbers of the tick: from the five counts of GenAutoCount, which
# say of all other items at once that nothing changed; and what a maker's turn does, from GenAutoMeal.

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

# ---- A maker ----

# u: what a tick of work takes. n: the work of the turn.
def used_num(+c: Nat, +u: Nat, +n: Nat, +s: Nat, +s2: Nat, +a: Nat, +a2: Nat, +hs: T.Le(s, Nat.add(s2, Nat.mul(u, n))), +ha: T.Le(Nat.add(a, Nat.mul(c, n)), a2)) -> T.Le(Nat.add(Nat.mul(c, s), Nat.mul(u, a)), Nat.add(Nat.mul(c, s2), Nat.mul(u, a2))):
  +x = {(%A.mul_add(c, s2, Nat.mul(u, n)) : T.Le(Nat.mul(c, s), _)
    A.mul_le_mul_l(c, s, Nat.add(s2, Nat.mul(u, n)), hs)) : T.Le(Nat.mul(c, s), Nat.add(Nat.mul(c, s2), Nat.mul(c, Nat.mul(u, n))))}
  +y = {(%Fm.eight(u, c, n) : T.Le(Nat.add(Nat.mul(u, a), _), Nat.mul(u, a2))
    %A.mul_add(u, a, Nat.mul(c, n)) : T.Le(_, Nat.mul(u, a2))
    A.mul_le_mul_l(u, Nat.add(a, Nat.mul(c, n)), a2, ha)) : T.Le(Nat.add(Nat.mul(u, a), Nat.mul(c, Nat.mul(u, n))), Nat.mul(u, a2))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{3n}}], [Nat.mul(c, s), Nat.mul(u, a), Nat.mul(c, s2), Nat.mul(u, a2), Nat.mul(c, Nat.mul(u, n))], (x, (y, Unit{})), {==})

def falls_num(+m: Nat, +d: Nat, +n: Nat, +s: Nat, +s2: Nat, h: Ml.Falls(s, s2, Nat.mul(m, Nat.mul(d, n)))) -> M.Both(T.Le(s, Nat.add(s2, Nat.mul(Nat.mul(m, d), n))), T.Le(s2, s)):
  (a, b) = h
  ((%Equal.sym(Nat, Nat.mul(Nat.mul(m, d), n), Nat.mul(m, Nat.mul(d, n)), A.mul_assoc(m, d, n)) : T.Le(s, Nat.add(s2, _))
    a), b)

# lw: a craft that is a tick short counts twice at its end, no other does.
def turn_go(+e: S.Hall, +i: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +n: Nat, +ha: T.Le(Nat.add(a, Nat.mul(G.count_of(Fm.mk_of(e)), n)), a2), +lw: T.Le(n, 1n+Sp.r_short(S.h_r(e))),
  f: M.Both(T.Le(Sc.stock(e, i, xs), Nat.add(Sc.stock(e, i, zs), Nat.mul(Sc.unit(e, i), n))), T.Le(Sc.stock(e, i, zs), Sc.stock(e, i, xs)))) -> Sc.TurnAt(True{}, e, i, xs, zs, a, a2):
  (+up, dn) = f
  (used_num(G.count_of(Fm.mk_of(e)), Sc.unit(e, i), n, Sc.stock(e, i, xs), Sc.stock(e, i, zs), a, a2, up, ha),
    (A.le_trans(Sc.stock(e, i, xs), Nat.add(Sc.stock(e, i, zs), Nat.mul(Sc.unit(e, i), n)), Nat.add(Sc.stock(e, i, zs), Sc.most(e, i)), up,
      A.add_le_add(Sc.stock(e, i, zs), Sc.stock(e, i, zs), Nat.mul(Sc.unit(e, i), n), Sc.most(e, i), A.le_refl(Sc.stock(e, i, zs)), A.mul_le_mul_l(Sc.unit(e, i), n, 1n+Sp.r_short(S.h_r(e)), lw))), dn))

# The goal isn't used.
def goal_not(+mk: G.Maker, +i: Nat, +ei: {Nat.is_eq(i, G.makes_of(mk)) == True{} : Bool}, +ng: {C.need(mk, G.makes_of(mk)) == 0n : Nat}, +us: M.Yes(Ok.used(mk, i))) -> Empty:
  A.false_true((%ng : {Nat.is_le(1n, _) == True{} : Bool}
    %A.eq_of_is_eq(i, G.makes_of(mk), ei) : {Nat.is_le(1n, C.need(mk, _)) == True{} : Bool}
    M.right(Nat.is_lt(i, M.len(G.needs_of(mk))), Nat.is_le(1n, C.need(mk, i)), us)))

def turn_at(b: Bool, +e: S.Hall, +i: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +n: Nat, +ha: T.Le(Nat.add(a, Nat.mul(G.count_of(Fm.mk_of(e)), n)), a2), +lw: T.Le(n, 1n+Sp.r_short(S.h_r(e))), +ng: {C.need(Fm.mk_of(e), G.makes_of(Fm.mk_of(e))) == 0n : Nat}, +is0: {Ok.used(Fm.mk_of(e), i) == b : Bool},
  h: St.OneOf({Nat.is_eq(i, G.makes_of(Fm.mk_of(e))) == True{} : Bool}, Ml.Falls(Sc.stock(e, i, xs), Sc.stock(e, i, zs), Nat.mul(Sp.r_m(S.h_r(e)), Nat.mul(C.need(Fm.mk_of(e), i), n))))) -> Sc.TurnAt(b, e, i, xs, zs, a, a2):
  match b h:
    case False{} h2:
      Unit{}
    case True{} Inl{x}:
      Empty.absurd(Sc.TurnAt(True{}, e, i, xs, zs, a, a2), goal_not(Fm.mk_of(e), i, x, ng, is0))
    case True{} Inr{x}:
      turn_go(e, i, xs, zs, a, a2, n, ha, lw, falls_num(Sp.r_m(S.h_r(e)), C.need(Fm.mk_of(e), i), n, Sc.stock(e, i, xs), Sc.stock(e, i, zs), x))

def turns_of(l: Nat, +i: Nat, +e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +n: Nat, +ha: T.Le(Nat.add(a, Nat.mul(G.count_of(Fm.mk_of(e)), n)), a2), +lw: T.Le(n, 1n+Sp.r_short(S.h_r(e))), +ng: {C.need(Fm.mk_of(e), G.makes_of(Fm.mk_of(e))) == 0n : Nat},
  h: Ml.Lines(S.h_q(e), xs, zs, G.makes_of(Fm.mk_of(e)), Sp.r_m(S.h_r(e)), n, l, i)) -> Sc.Turns(l, i, e, xs, zs, a, a2):
  match l:
    case 0n:
      Unit{}
    case 1n+r:
      (h1, h2) = h
      (turn_at(Ok.used(Fm.mk_of(e), i), e, i, xs, zs, a, a2, n, ha, lw, ng, {==}, h1), turns_of(r, 1n+i, e, xs, zs, a, a2, n, ha, lw, ng, h2))

def sold_num(+x: Nat, +u: Nat, +y: Nat, +s: Nat, +s2: Nat, +h: T.Le(Nat.add(x, u), y), +hs: T.Le(s, s2)) -> T.Le(Nat.add(Nat.add(x, s), u), Nat.add(y, s2)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{4n}}], [x, u, y, s, s2], (h, (hs, Unit{})), {==})

# The work grows by what was done.
def work_grows(late: Nat, +c: Nat, +n: Nat, +o: Nat, +d: Nat, +d2: Nat, +x: Nat, +y: Nat, +s: Nat, +s2: Nat, +ed: {d2 == Nat.add(d, o) : Nat}, +w1: Ml.Works(late, o, n), +ho: Ml.Honest(late, Nat.add(x, Nat.mul(c, n)), y), +hs: T.Le(s, s2)) ->
    T.Le(Nat.add(Sc.work_of(late, c, d, Nat.add(x, s)), Nat.mul(c, n)), Sc.work_of(late, c, d2, Nat.add(y, s2))):
  match late:
    case 0n:
      sold_num(x, Nat.mul(c, n), y, s, s2, ho, hs)
    case 1n+l:
      %Equal.sym(Nat, d2, Nat.add(d, o), ed) : T.Le(Nat.add(Nat.mul(c, d), Nat.mul(c, n)), Nat.mul(c, _))
      %Equal.sym(Nat, n, o, w1) : T.Le(Nat.add(Nat.mul(c, d), Nat.mul(c, _)), Nat.mul(c, Nat.add(d, o)))
      A.le_of_eq(Nat.add(Nat.mul(c, d), Nat.mul(c, o)), Nat.mul(c, Nat.add(d, o)), Equal.sym(Nat, Nat.mul(c, Nat.add(d, o)), Nat.add(Nat.mul(c, d), Nat.mul(c, o)), A.mul_add(c, d, o)))

def goods_did(late: Nat, +c: Nat, +n: Nat, +o: Nat, +x: Nat, +y: Nat, +s: Nat, +s2: Nat, +z: {late == 0n : Nat}, +w1: Ml.Works(late, o, n), +ho: Ml.Honest(late, Nat.add(x, Nat.mul(c, n)), y), +hs: T.Le(s, s2)) -> T.Le(Nat.add(Nat.add(x, s), Nat.mul(c, o)), Nat.add(y, s2)):
  match late:
    case 0n:
      sold_num(x, Nat.mul(c, o), y, s, s2, A.le_trans(Nat.add(x, Nat.mul(c, o)), Nat.add(x, Nat.mul(c, n)), y, A.add_le_add(x, x, Nat.mul(c, o), Nat.mul(c, n), A.le_refl(x), A.mul_le_mul_l(c, o, n, w1)), ho), hs)
    case 1n+l:
      Empty.absurd(T.Le(Nat.add(Nat.add(x, s), Nat.mul(c, o)), Nat.add(y, s2)), A.false_true(Equal.cong(Nat, Bool, k => Nat.is_eq(k, 0n), 1n+l, 0n, z)))

# n: the work of the turn, d: whether the maker did something. ds: if not, why (GenAutoGauge: a maker that lacks an item).
law level_melt:
  for +e: S.Hall
  for +warm: Bool
  for v: Sc.Eve
  for +xs: +List<C.Spot>
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +out: G.Work
  for +ready: Bool
  for +d: Bool
  for +n: Nat
  for +ng: {C.need(Fm.mk_of(e), G.makes_of(Fm.mk_of(e))) == 0n : Nat}
  for +lw: T.Le(n, 1n+Sp.r_short(S.h_r(e)))
  for ea: Ml.Eaten(S.h_r(e), ready, xs, zs, d, n)
  for +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out))
  for ds: St.OneOf({d == True{} : Bool}, St.OneOf({warm == False{} : Bool}, Sc.Lack(e, xs)))
  for h: Sc.Level(e, warm, v, xs, w)
  Sc.Level(e, warm, v, zs, out)

def level_melt(e, warm, v, xs, zs, w, out, ready, d, n, ng, lw, ea, hs, ds, h):
  (li, e1) = ea
  (+yd, e2) = e1
  (wo, e3) = e2
  (+w1, w2) = wo
  (+ho, st) = e3
  +ey = {M.fst({Sc.yet(e, xs) == 1n+Sc.yet(e, zs) : Nat}, {Sc.did(e, zs) == Nat.add(Sc.did(e, xs), M.ones(d)) : Nat}, yd) : {Sc.yet(e, xs) == 1n+Sc.yet(e, zs) : Nat}}
  +ed = {M.snd({Sc.yet(e, xs) == 1n+Sc.yet(e, zs) : Nat}, {Sc.did(e, zs) == Nat.add(Sc.did(e, xs), M.ones(d)) : Nat}, yd) : {Sc.did(e, zs) == Nat.add(Sc.did(e, xs), M.ones(d)) : Nat}}
  +q = {S.h_q(e) : Ta.Of}
  +t = {G.ticks_of(Fm.mk_of(e)) : Nat}
  +c = {G.count_of(Fm.mk_of(e)) : Nat}
  +st2 = {A.mul_le_mul_l(t, Sl.sold_of(w), Sl.sold_of(out), hs) : T.Le(Nat.mul(t, Sl.sold_of(w)), Nat.mul(t, Sl.sold_of(out)))}
  Sc.level_make(e, warm, v, xs, zs, w, out, d,
    turns_of(Sc.items(e), 0n, e, xs, zs, Sc.work(e, xs, w), Sc.work(e, zs, out), n,
      work_grows(Sp.r_late(S.h_r(e)), c, n, M.ones(d), Sc.did(e, xs), Sc.did(e, zs), Ta.sum(q, xs, Ta.Worth{}), Ta.sum(q, zs, Ta.Worth{}), Nat.mul(t, Sl.sold_of(w)), Nat.mul(t, Sl.sold_of(out)), ed, w1, ho, st2), lw, ng, li),
    ey, ed, z => goods_did(Sp.r_late(S.h_r(e)), c, n, M.ones(d), Ta.sum(q, xs, Ta.Worth{}), Ta.sum(q, zs, Ta.Worth{}), Nat.mul(t, Sl.sold_of(w)), Nat.mul(t, Sl.sold_of(out)), z, w1, ho, st2), ds, h)
