import Base
import ./Arith.bend as A
import ./AutoSums.bend as Su
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoFirm.bend as Fm
import ./GenAutoFlow.bend as Fw
import ./GenAutoOk.bend as Ok
import ./GenAutoPut.bend as Pu
import ./GenAutoSell.bend as Sl
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoTall.bend as Tl
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What stays the same while a print is updated, block by block: the counts of all used items at once, and the work done.
# GenAutoTall has the numbers of one item, GenAutoFirm what is checked of the print.

# ---- What is counted ----

# The goal's items, sold ones too, and the steps of the crafts under way.
def goods(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work) -> Nat:
  Nat.add(Ta.sum(S.h_q(e), zs, Ta.Worth{}), Nat.mul(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w)))

# Where a craft may take a tick more the law asks for ticks of work, else for the goal.
def work_of(late: Nat, +c: Nat, +d: Nat, +g: Nat) -> Nat:
  match late:
    case 0n:
      g
    case 1n+l:
      Nat.mul(c, d)

def work(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work) -> Nat:
  work_of(Sp.r_late(S.h_r(e)), G.count_of(Fm.mk_of(e)), Ta.sum(S.h_q(e), zs, Ta.Did{}), goods(e, zs, w))

# The line of an item with its credit, and what the makers have of it.
def stock(+e: S.Hall, +item: Nat, +zs: +List<C.Spot>) -> Nat:
  Ta.sum(S.h_q(e), zs, Ta.InLine{item, Sp.r_m(S.h_r(e))})

# What a tick of work takes, and the most a maker takes in one turn.
def unit(+e: S.Hall, +item: Nat) -> Nat:
  Nat.mul(Sp.r_m(S.h_r(e)), C.need(Fm.mk_of(e), item))

def most(+e: S.Hall, +item: Nat) -> Nat:
  Nat.mul(unit(e, item), 1n+Sp.r_short(S.h_r(e)))

def full(+e: S.Hall, +item: Nat) -> Nat:
  Nat.mul(Sp.r_m(S.h_r(e)), Fm.brim_of(e, item))

def yet(+e: S.Hall, +zs: +List<C.Spot>) -> Nat:
  Ta.sum(S.h_q(e), zs, Ta.Yet{})

def did(+e: S.Hall, +zs: +List<C.Spot>) -> Nat:
  Ta.sum(S.h_q(e), zs, Ta.Did{})

def items(+e: S.Hall) -> Nat:
  M.len(G.needs_of(Fm.mk_of(e)))

# ---- One item ----

def ShownAt(b: Bool, +e: S.Hall, +i: Nat, +s0: Nat, +a0: Nat, +zs: +List<C.Spot>, +a: Nat) -> Data:
  match b:
    case True{}:
      Tl.Shown(G.count_of(Fm.mk_of(e)), unit(e, i), most(e, i), full(e, i), s0, a0, stock(e, i, zs), a, yet(e, zs))
    case False{}:
      Unit

def LineAt(b: Bool, +e: S.Hall, +i: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>) -> Data:
  match b:
    case True{}:
      Tl.Line(most(e, i), full(e, i), stock(e, i, xs), stock(e, i, zs), yet(e, xs))
    case False{}:
      Unit

# What a maker's turn takes. a, a2: the work before and after.
def TurnAt(b: Bool, +e: S.Hall, +i: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat) -> Data:
  match b:
    case True{}:
      M.Both(T.Le(Nat.add(Nat.mul(G.count_of(Fm.mk_of(e)), stock(e, i, xs)), Nat.mul(unit(e, i), a)), Nat.add(Nat.mul(G.count_of(Fm.mk_of(e)), stock(e, i, zs)), Nat.mul(unit(e, i), a2))),
        M.Both(T.Le(stock(e, i, xs), Nat.add(stock(e, i, zs), most(e, i))), T.Le(stock(e, i, zs), stock(e, i, xs))))
    case False{}:
      Unit

# ---- All items ----

# n: the items from i on.
def Shows(n: Nat, +i: Nat, +e: S.Hall, +ss: +List<Nat>, +a0: Nat, +zs: +List<C.Spot>, +a: Nat) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+r:
      M.Both(ShownAt(Ok.used(Fm.mk_of(e), i), e, i, G.nth0(ss, i), a0, zs, a), Shows(r, 1n+i, e, ss, a0, zs, a))

def Lines(n: Nat, +i: Nat, +e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+r:
      M.Both(LineAt(Ok.used(Fm.mk_of(e), i), e, i, xs, zs), Lines(r, 1n+i, e, xs, zs))

def Turns(n: Nat, +i: Nat, +e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+r:
      M.Both(TurnAt(Ok.used(Fm.mk_of(e), i), e, i, xs, zs, a, a2), Turns(r, 1n+i, e, xs, zs, a, a2))

# Some item is so short that a maker can lack it.
def Lack(+e: S.Hall, +zs: +List<C.Spot>) -> Data:
  Sigma<&2, &2, Nat, +item => M.Both(M.Yes(Ok.used(Fm.mk_of(e), item)), T.Le(1n+stock(e, item, zs), full(e, item)))>

# The numbers when the updates start: the stock of every item with the credit, and the work.
type Eve is Data:
  Eve{ss: +List<Nat>, a: Nat}

def Level(+e: S.Hall, +warm: Bool, v: Eve, +zs: +List<C.Spot>, +w: G.Work) -> Data:
  match v:
    case Eve{+ss, +a0}:
      M.Both(Shows(items(e), 0n, e, ss, a0, zs, work(e, zs, w)), M.Both(Tl.Why(Fm.k_of(e), warm, yet(e, zs), did(e, zs), Lack(e, zs)), Tl.Paid(G.count_of(Fm.mk_of(e)), a0, work(e, zs, w), did(e, zs))))

def After(+e: S.Hall, +warm: Bool, +v: Eve, +n: Nat, +top: Nat, +out: G.Work) -> Data:
  Sigma<&2, &2, +List<C.Spot>, +zs => M.Both(Pu.Stand(e, None{}, zs, out), M.Both(Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), zs, 0n, 0n), M.Both(Pu.Fuel(n, 1n+top, out), Level(e, warm, v, zs, out))))>

# ---- One item of all ----

def line_get(n: Nat, +i: Nat, j: Nat, +e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +item: Nat, +en: {Nat.add(j, i) == item : Nat}, +lt: M.Yes(Nat.is_lt(j, n)), h: Lines(n, i, e, xs, zs)) -> LineAt(Ok.used(Fm.mk_of(e), item), e, item, xs, zs):
  match n j:
    case 0n 0n:
      Empty.absurd(LineAt(Ok.used(Fm.mk_of(e), item), e, item, xs, zs), M.clash(lt))
    case 0n 1n+m:
      Empty.absurd(LineAt(Ok.used(Fm.mk_of(e), item), e, item, xs, zs), M.clash(lt))
    case 1n++r 0n:
      (a, b) = h
      %en : LineAt(Ok.used(Fm.mk_of(e), _), e, _, xs, zs)
      a
    case 1n++r 1n++m:
      (a, b) = h
      line_get(r, 1n+i, m, e, xs, zs, item, Equal.trans(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), item, A.add_succ(m, i), en), lt, b)

def turn_get(n: Nat, +i: Nat, j: Nat, +e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a1: Nat, +a2: Nat, +item: Nat, +en: {Nat.add(j, i) == item : Nat}, +lt: M.Yes(Nat.is_lt(j, n)), h: Turns(n, i, e, xs, zs, a1, a2)) -> TurnAt(Ok.used(Fm.mk_of(e), item), e, item, xs, zs, a1, a2):
  match n j:
    case 0n 0n:
      Empty.absurd(TurnAt(Ok.used(Fm.mk_of(e), item), e, item, xs, zs, a1, a2), M.clash(lt))
    case 0n 1n+m:
      Empty.absurd(TurnAt(Ok.used(Fm.mk_of(e), item), e, item, xs, zs, a1, a2), M.clash(lt))
    case 1n++r 0n:
      (a, b) = h
      %en : TurnAt(Ok.used(Fm.mk_of(e), _), e, _, xs, zs, a1, a2)
      a
    case 1n++r 1n++m:
      (a, b) = h
      turn_get(r, 1n+i, m, e, xs, zs, a1, a2, item, Equal.trans(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), item, A.add_succ(m, i), en), lt, b)

# A used item is on the list.
def used_in(+mk: G.Maker, +item: Nat, +us: M.Yes(Ok.used(mk, item))) -> M.Yes(Nat.is_lt(item, M.len(G.needs_of(mk)))):
  M.left(Nat.is_lt(item, M.len(G.needs_of(mk))), Nat.is_le(1n, C.need(mk, item)), us)

def line_low(+e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +item: Nat, +us: M.Yes(Ok.used(Fm.mk_of(e), item)), +h: Lines(items(e), 0n, e, xs, zs)) -> T.Le(stock(e, item, zs), stock(e, item, xs)):
  Tl.line_low(most(e, item), full(e, item), stock(e, item, xs), stock(e, item, zs), yet(e, xs),
    (%us : LineAt(_, e, item, xs, zs)
      line_get(items(e), 0n, item, e, xs, zs, item, A.add_zero(item), used_in(Fm.mk_of(e), item, us), h)))

def turn_low_go(+e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +item: Nat, h: TurnAt(True{}, e, item, xs, zs, a, a2)) -> T.Le(stock(e, item, zs), stock(e, item, xs)):
  (x, y) = h
  (z, u) = y
  u

def turn_low(+e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +item: Nat, +us: M.Yes(Ok.used(Fm.mk_of(e), item)), +h: Turns(items(e), 0n, e, xs, zs, a, a2)) -> T.Le(stock(e, item, zs), stock(e, item, xs)):
  turn_low_go(e, xs, zs, a, a2, item, (%us : TurnAt(_, e, item, xs, zs, a, a2)
    turn_get(items(e), 0n, item, e, xs, zs, a, a2, item, A.add_zero(item), used_in(Fm.mk_of(e), item, us), h)))

def lack_on(+e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +ls: Lines(items(e), 0n, e, xs, zs), h: Lack(e, xs)) -> Lack(e, zs):
  (+item, x) = h
  (+us, le) = x
  (item, (us, A.le_trans(1n+stock(e, item, zs), 1n+stock(e, item, xs), full(e, item), line_low(e, xs, zs, item, us, ls), le)))

def lack_turn(+e: S.Hall, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +ls: Turns(items(e), 0n, e, xs, zs, a, a2), h: Lack(e, xs)) -> Lack(e, zs):
  (+item, x) = h
  (+us, le) = x
  (item, (us, A.le_trans(1n+stock(e, item, zs), 1n+stock(e, item, xs), full(e, item), turn_low(e, xs, zs, a, a2, item, us, ls), le)))

# ---- At the start ----

def stocks(n: Nat, +i: Nat, +e: S.Hall, +zs: +List<C.Spot>) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+r:
      stock(e, i, zs) <> stocks(r, 1n+i, e, zs)

def shown_new(b: Bool, +e: S.Hall, +i: Nat, +s0: Nat, +zs: +List<C.Spot>, +a: Nat, +es: {s0 == stock(e, i, zs) : Nat}) -> ShownAt(b, e, i, s0, a, zs, a):
  match b:
    case True{}:
      %Equal.sym(Nat, s0, stock(e, i, zs), es) : Tl.Shown(G.count_of(Fm.mk_of(e)), unit(e, i), most(e, i), full(e, i), _, a, stock(e, i, zs), a, yet(e, zs))
      Tl.shown_new(G.count_of(Fm.mk_of(e)), unit(e, i), most(e, i), full(e, i), stock(e, i, zs), a, yet(e, zs))
    case False{}:
      Unit{}

def stocks_at(n: Nat, +i: Nat, j: Nat, +e: S.Hall, +zs: +List<C.Spot>, +item: Nat, +en: {Nat.add(j, i) == item : Nat}, +lt: M.Yes(Nat.is_lt(j, n))) -> {G.nth0(stocks(n, i, e, zs), j) == stock(e, item, zs) : Nat}:
  match n j:
    case 0n 0n:
      Empty.absurd({G.nth0(stocks(0n, i, e, zs), 0n) == stock(e, item, zs) : Nat}, M.clash(lt))
    case 0n 1n+m:
      Empty.absurd({G.nth0(stocks(0n, i, e, zs), 1n+m) == stock(e, item, zs) : Nat}, M.clash(lt))
    case 1n++r 0n:
      Equal.cong(Nat, Nat, z => stock(e, z, zs), i, item, en)
    case 1n++r 1n++m:
      stocks_at(r, 1n+i, m, e, zs, item, Equal.trans(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), item, A.add_succ(m, i), en), lt)

def among(+i: Nat, +r: Nat) -> M.Yes(Nat.is_lt(i, 1n+Nat.add(r, i))):
  %Equal.sym(Bool, Nat.is_lt(i, 1n+Nat.add(r, i)), Nat.is_le(1n+i, 1n+Nat.add(r, i)), A.lt_succ_le(i, 1n+Nat.add(r, i))) : M.Yes(_)
  A.le_add_l(r, i)

# all: the items of the list, i of them are done.
def shows_new(n: Nat, +i: Nat, +all: Nat, +e: S.Hall, +zs: +List<C.Spot>, +a: Nat, +en: {Nat.add(n, i) == all : Nat}) -> Shows(n, i, e, stocks(all, 0n, e, zs), a, zs, a):
  match n:
    case 0n:
      Unit{}
    case 1n++r:
      (shown_new(Ok.used(Fm.mk_of(e), i), e, i, G.nth0(stocks(all, 0n, e, zs), i), zs, a, stocks_at(all, 0n, i, e, zs, i, A.add_zero(i), (%en : M.Yes(Nat.is_lt(i, _))
          among(i, r)))),
        shows_new(r, 1n+i, all, e, zs, a, Equal.trans(Nat, Nat.add(r, 1n+i), 1n+Nat.add(r, i), all, A.add_succ(r, i), en)))

# The evening before: every maker has its turn before it.
def eve(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work) -> Eve:
  Eve{stocks(items(e), 0n, e, zs), work(e, zs, w)}

law level_new:
  for +e: S.Hall
  for +warm: Bool
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +ey: {yet(e, zs) == Fm.k_of(e) : Nat}
  for +ed: {did(e, zs) == 0n : Nat}
  Level(e, warm, eve(e, zs, w), zs, w)

def level_new(e, warm, zs, w, ey, ed):
  (shows_new(items(e), 0n, items(e), e, zs, work(e, zs, w), A.add_zero(items(e))),
    ((%Equal.sym(Nat, yet(e, zs), Fm.k_of(e), ey) : Tl.Why(Fm.k_of(e), warm, _, did(e, zs), Lack(e, zs))
      %Equal.sym(Nat, did(e, zs), 0n, ed) : Tl.Why(Fm.k_of(e), warm, Fm.k_of(e), _, Lack(e, zs))
      Tl.why_new(Fm.k_of(e), warm, Lack(e, zs))),
      (%Equal.sym(Nat, did(e, zs), 0n, ed) : Tl.Paid(G.count_of(Fm.mk_of(e)), work(e, zs, w), work(e, zs, w), _)
        Tl.paid_new(G.count_of(Fm.mk_of(e)), work(e, zs, w)))))

# ---- Any block but a maker ----

def work_more(late: Nat, +c: Nat, +d: Nat, +d2: Nat, +g: Nat, +g2: Nat, +ed: {d2 == d : Nat}, +le: T.Le(g, g2)) -> T.Le(work_of(late, c, d, g), work_of(late, c, d2, g2)):
  match late:
    case 0n:
      le
    case 1n+l:
      A.le_of_eq(Nat.mul(c, d), Nat.mul(c, d2), Equal.cong(Nat, Nat, z => Nat.mul(c, z), d, d2, Equal.sym(Nat, d2, d, ed)))

def shown_on(b: Bool, +e: S.Hall, +i: Nat, +s0: Nat, +a0: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +ey: {yet(e, zs) == yet(e, xs) : Nat}, +more: T.Le(a, a2), l: LineAt(b, e, i, xs, zs), h: ShownAt(b, e, i, s0, a0, xs, a)) -> ShownAt(b, e, i, s0, a0, zs, a2):
  match b:
    case True{}:
      Tl.shown_on(G.count_of(Fm.mk_of(e)), unit(e, i), most(e, i), full(e, i), s0, a0, stock(e, i, xs), a, yet(e, xs), stock(e, i, zs), a2, yet(e, zs), ey, more, l, h)
    case False{}:
      Unit{}

def shows_on(n: Nat, +i: Nat, +e: S.Hall, +ss: +List<Nat>, +a0: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +ey: {yet(e, zs) == yet(e, xs) : Nat}, +more: T.Le(a, a2), l: Lines(n, i, e, xs, zs), h: Shows(n, i, e, ss, a0, xs, a)) -> Shows(n, i, e, ss, a0, zs, a2):
  match n:
    case 0n:
      Unit{}
    case 1n+r:
      (l1, l2) = l
      (h1, h2) = h
      (shown_on(Ok.used(Fm.mk_of(e), i), e, i, G.nth0(ss, i), a0, xs, zs, a, a2, ey, more, l1, h1), shows_on(r, 1n+i, e, ss, a0, xs, zs, a, a2, ey, more, l2, h2))

law level_on:
  for +e: S.Hall
  for +warm: Bool
  for v: Eve
  for +xs: +List<C.Spot>
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +out: G.Work
  for +ls: Lines(items(e), 0n, e, xs, zs)
  for +ey: {yet(e, zs) == yet(e, xs) : Nat}
  for +ed: {did(e, zs) == did(e, xs) : Nat}
  for +hw: T.Le(goods(e, xs, w), goods(e, zs, out))
  for h: Level(e, warm, v, xs, w)
  Level(e, warm, v, zs, out)

def level_on(e, warm, v, xs, zs, w, out, ls, ey, ed, hw, h):
  match v:
    case Eve{+ss, +a0}:
      (sh, h2) = h
      (wh, pa) = h2
      +more = {work_more(Sp.r_late(S.h_r(e)), G.count_of(Fm.mk_of(e)), did(e, xs), did(e, zs), goods(e, xs, w), goods(e, zs, out), ed, hw) : T.Le(work(e, xs, w), work(e, zs, out))}
      (shows_on(items(e), 0n, e, ss, a0, xs, zs, work(e, xs, w), work(e, zs, out), ey, more, ls, sh),
        (Tl.why_on(Fm.k_of(e), warm, yet(e, xs), yet(e, zs), did(e, xs), did(e, zs), Lack(e, xs), Lack(e, zs), ey, ed, x => lack_on(e, xs, zs, ls, x), wh),
          Tl.paid_on(G.count_of(Fm.mk_of(e)), a0, work(e, xs, w), work(e, zs, out), did(e, xs), did(e, zs), ed, more, pa)))

# ---- A maker ----

def work_did(late: Nat, +c: Nat, +d: Nat, +d2: Nat, +n: Nat, +g: Nat, +g2: Nat, +ed: {d2 == Nat.add(d, n) : Nat}, le: {late == 0n : Nat} -> T.Le(Nat.add(g, Nat.mul(c, n)), g2)) -> T.Le(Nat.add(work_of(late, c, d, g), Nat.mul(c, n)), work_of(late, c, d2, g2)):
  match late:
    case 0n:
      le({==})
    case 1n+l:
      %Equal.sym(Nat, d2, Nat.add(d, n), ed) : T.Le(Nat.add(Nat.mul(c, d), Nat.mul(c, n)), Nat.mul(c, _))
      A.le_of_eq(Nat.add(Nat.mul(c, d), Nat.mul(c, n)), Nat.mul(c, Nat.add(d, n)), Equal.sym(Nat, Nat.mul(c, Nat.add(d, n)), Nat.add(Nat.mul(c, d), Nat.mul(c, n)), A.mul_add(c, d, n)))

def shown_make(b: Bool, +e: S.Hall, +i: Nat, +s0: Nat, +a0: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +ey: {yet(e, xs) == 1n+yet(e, zs) : Nat}, t: TurnAt(b, e, i, xs, zs, a, a2), h: ShownAt(b, e, i, s0, a0, xs, a)) -> ShownAt(b, e, i, s0, a0, zs, a2):
  match b:
    case True{}:
      (t1, t2) = t
      (t3, t4) = t2
      Tl.shown_make(G.count_of(Fm.mk_of(e)), unit(e, i), most(e, i), full(e, i), s0, a0, stock(e, i, xs), a, yet(e, xs), stock(e, i, zs), a2, yet(e, zs), ey, t1, t3, h)
    case False{}:
      Unit{}

def shows_make(n: Nat, +i: Nat, +e: S.Hall, +ss: +List<Nat>, +a0: Nat, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +a: Nat, +a2: Nat, +ey: {yet(e, xs) == 1n+yet(e, zs) : Nat}, t: Turns(n, i, e, xs, zs, a, a2), h: Shows(n, i, e, ss, a0, xs, a)) -> Shows(n, i, e, ss, a0, zs, a2):
  match n:
    case 0n:
      Unit{}
    case 1n+r:
      (t1, t2) = t
      (h1, h2) = h
      (shown_make(Ok.used(Fm.mk_of(e), i), e, i, G.nth0(ss, i), a0, xs, zs, a, a2, ey, t1, h1), shows_make(r, 1n+i, e, ss, a0, xs, zs, a, a2, ey, t2, h2))

# d: whether this maker worked.
law level_make:
  for +e: S.Hall
  for +warm: Bool
  for v: Eve
  for +xs: +List<C.Spot>
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +out: G.Work
  for +d: Bool
  for +ts: Turns(items(e), 0n, e, xs, zs, work(e, xs, w), work(e, zs, out))
  for +ey: {yet(e, xs) == 1n+yet(e, zs) : Nat}
  for +ed: {did(e, zs) == Nat.add(did(e, xs), M.ones(d)) : Nat}
  for paid: {Sp.r_late(S.h_r(e)) == 0n : Nat} -> T.Le(Nat.add(goods(e, xs, w), Nat.mul(G.count_of(Fm.mk_of(e)), M.ones(d))), goods(e, zs, out))
  for ds: St.OneOf({d == True{} : Bool}, St.OneOf({warm == False{} : Bool}, Lack(e, xs)))
  for h: Level(e, warm, v, xs, w)
  Level(e, warm, v, zs, out)

def level_make(e, warm, v, xs, zs, w, out, d, ts, ey, ed, paid, ds, h):
  match v:
    case Eve{+ss, +a0}:
      (sh, h2) = h
      (wh, pa) = h2
      (shows_make(items(e), 0n, e, ss, a0, xs, zs, work(e, xs, w), work(e, zs, out), ey, ts, sh),
        ((%Equal.sym(Nat, did(e, zs), Nat.add(did(e, xs), M.ones(d)), ed) : Tl.Why(Fm.k_of(e), warm, yet(e, zs), _, Lack(e, zs))
          Tl.why_make(Fm.k_of(e), warm, yet(e, xs), yet(e, zs), did(e, xs), d, Lack(e, xs), Lack(e, zs), ey, x => lack_turn(e, xs, zs, work(e, xs, w), work(e, zs, out), ts, x), ds, wh)),
          (%Equal.sym(Nat, did(e, zs), Nat.add(did(e, xs), M.ones(d)), ed) : Tl.Paid(G.count_of(Fm.mk_of(e)), a0, work(e, zs, out), _)
            Tl.paid_make(G.count_of(Fm.mk_of(e)), a0, work(e, xs, w), work(e, zs, out), did(e, xs), M.ones(d),
              work_did(Sp.r_late(S.h_r(e)), G.count_of(Fm.mk_of(e)), did(e, xs), did(e, zs), M.ones(d), goods(e, xs, w), goods(e, zs, out), ed, paid), pa))))
