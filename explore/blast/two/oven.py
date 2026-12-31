#!/usr/bin/env python3
"""Writes model/BlastPairOven.bend: a mixer's update in the 2x6 with two mixers, and the outlet belt between them."""
from parts import write
o='''
# ---- The ledger ----
#
# m, u: u / m mixer-ticks of work are asked for so far, up to a constant. x: blast compound
# that has gone out, on the outlet belt too. mm: blast compound in the mixers. c: ticks that both crafts
# still take at least. Work is counted in 80 ticks a blast compound. ov: overtime, the ticks that crafts took above 80.

def Owe(+m: Nat, +u: Nat, +a: Nat, +b: Nat) -> Data:
  T.Le(Nat.add(u, Nat.mul(m, a)), Nat.mul(m, b))

def owe_to(+m: Nat, +u: Nat, +a: Nat, +b: Nat, +a1: Nat, +b1: Nat, +le: T.Le(Nat.add(a1, b), Nat.add(b1, a)), +h: Owe(m, u, a, b)) -> Owe(m, u, a1, b1):
  @lin{UU + p1 <= q1 ;; UU: u ;; p1: Nat.mul(m, a1) ;; q1: Nat.mul(m, b1) ;; p0: Nat.mul(m, a) ;; q0: Nat.mul(m, b) ;; s0: Nat.mul(m, Nat.add(a1, b)) ;; s1: Nat.mul(m, Nat.add(b1, a)) ;;
    UU + p0 <= q0 := h ;; s0 <= s1 := mul_up(m, Nat.add(a1, b), Nat.add(b1, a), le) ;; p1 + q0 <= s0 := same_r(Nat.mul(m, Nat.add(a1, b)), Nat.add(Nat.mul(m, a1), Nat.mul(m, b)), split_mul(m, a1, b)) ;;
    s1 <= q1 + p0 := same_l(Nat.mul(m, Nat.add(b1, a)), Nat.add(Nat.mul(m, b1), Nat.mul(m, a)), split_mul(m, b1, a))}@

# No more than e mixer-ticks behind, or the mixers' stock covers it.
def Debt(+m: Nat, +u: Nat, +e: Nat, +mm: Nat, +x: Nat, +c: Nat) -> Data:
  Owe(m, u, c, Nat.add(Nat.mul(80n, Nat.add(x, mm)), e))

# Every fifth tick the mixers push out what waits. q: ticks until the next such tick.
# k: so many of these ticks may pass before one must succeed; each push adds three, up to eight.
def far_off(+q: Nat, +k: Nat) -> Nat:
  Nat.add(q, Nat.mul(5n, k))

# The last item on the outlet belt has left its entrance by then. d: 1 once the belt had its visit.
def Reach(+tt: Nat, +d: Nat, +q: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(tt, 0n), T.Le(Nat.add(tt, d), Nat.add(17n, far_off(q, k)))>

# While blast compound waits, enough has gone out for the time until then.
def Room(+m: Nat, +u: Nat, +ov: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat) -> Data:
  Either<&2, &2, T.Le(mm, 0n), Owe(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)))>

# x0: blast compound that has left the print.
def Shop(+m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +c: Nat, +x0: Nat, +b: Pos, +lo: U32) -> Data:
  M.Both(Far_o(tt, b, lo), M.Both(Reach(tt, d, q, k), M.Both(T.Le(k, 8n), M.Both(Room(m, u, ov, mm, q, k, Nat.add(x0, size(b))), Debt(m, u, Nat.add(1601n, ov), mm, Nat.add(x0, size(b)), c)))))

# ---- A push ----

def short_o(open: Bool, b: Pos, +tt: Nat, +lo: U32, +c: M.Yes(can(open, b)), +h: Far_o(tt, b, lo)) -> Far_o(41n, b, lo):
  match open b:
    case True{} P0{}:
      (+e, +h1) = h
      (+hb, le) = h1
      (e, (hb, {==}))
    case True{} P1{+p}:
      (+e, +h1) = h
      (+hb, le) = h1
      (+hp, +hl) = hb
      (29n, ((at_any_o(29n, p, at_in_o(e, p, hp), {==}), at_any_o(29n, lo, at_in_o(e, lo, hl), {==})), {==}))
    case True{} P2{+p, +q}:
      (+e, +h1) = h
      (+hb, le) = h1
      (+hi, +hl) = hb
      (+hp, +hq) = hi
      (29n, (((at_any_o(29n, p, at_in_o(e, p, hp), {==}), at_any_o(41n, q, at_in_o(12n+e, q, hq), {==})), at_any_o(41n, lo, at_in_o(12n+e, lo, hl), {==})), {==}))
    case True{} P3{p, q, r}:
      is_clash(Far_o(41n, P3{p, q, r}, lo), c)
    case False{} b:
      is_clash(Far_o(41n, b, lo), c)

# n: the items on the belt before.
def Pushed(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => M.Both(Far_o(t1, b1, lo), M.Both(Reach(t1, d, q, k1), M.Both(T.Le(k1, 8n), M.Both(T.Le(k, k1), M.Both(T.Le(1n, k1), M.Both(T.Le(k1, 3n+k), Same(size(b1), 1n+n)))))))>>

def reach_on(+t1: Nat, +tt: Nat, +d: Nat, +q: Nat, +k: Nat, +hd: T.Le(d, 1n), up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 12n+tt)>, r: Reach(tt, d, q, k)) -> T.Le(Nat.add(t1, d), Nat.add(17n, far_off(q, 3n+k))):
  match up r:
    case Inl{+a} r:
      @lin{TN + D <= 17 + (Q + 5*(3 + K)) ;; TN: t1 ;; D: d ;; Q: q ;; K: k ;; TN <= 29 := a ;; D <= 1 := hd}@
    case Inr{+a} Inl{+z}:
      @lin{TN + D <= 17 + (Q + 5*(3 + K)) ;; TN: t1 ;; D: d ;; Q: q ;; K: k ;; TT: tt ;; TN <= 12 + TT := a ;; TT <= 0 := z ;; D <= 1 := hd}@
    case Inr{+a} Inr{+z}:
      @lin{TN + D <= 17 + (Q + 5*(3 + K)) ;; TN: t1 ;; D: d ;; Q: q ;; K: k ;; TT: tt ;; TN <= 12 + TT := a ;; TT + D <= 17 + (Q + 5*K) := z}@

def reach_far(+t1: Nat, +d: Nat, +q: Nat, +hd: T.Le(d, 1n), up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 53n)>) -> T.Le(Nat.add(t1, d), Nat.add(17n, far_off(q, 8n))):
  match up:
    case Inl{+a}:
      @lin{TN + D <= 17 + (Q + 5*8) ;; TN: t1 ;; D: d ;; Q: q ;; TN <= 29 := a ;; D <= 1 := hd}@
    case Inr{+a}:
      @lin{TN + D <= 17 + (Q + 5*8) ;; TN: t1 ;; D: d ;; Q: q ;; TN <= 53 := a ;; D <= 1 := hd}@

def same_eq(+a: Nat, +b: Nat, +e: {a == b : Nat}) -> Same(a, b):
  (A.le_of_eq(a, b, e), A.le_of_eq(b, a, Equal.sym(Nat, a, b, e)))

def pushed_near(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Pos, +lo: U32, +tt: Nat, +hd: T.Le(d, 1n), +low: T.Le(k, 5n), +r: Reach(tt, d, q, k), +nw: Newest_o(tt, n, b1, lo)) -> Pushed(q, k, d, n, b1, lo):
  (+t1, +n1) = nw
  (+hb, +n2) = n1
  (far, +n3) = n2
  (more, +n4) = n3
  (+up, +sz) = n4
  (3n+k, (t1, (hb, (Inr{reach_on(t1, tt, d, q, k, hd, up, r)}, (low, (@lin{K <= 3 + K ;; K: k}@, ({==}, (A.le_refl(k), same_eq(size(b1), 1n+n, sz)))))))))

def pushed_far(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Pos, +lo: U32, +hd: T.Le(d, 1n), +k8: T.Le(k, 8n), +high: T.Le(6n, k), +nw: Newest_o(41n, n, b1, lo)) -> Pushed(q, k, d, n, b1, lo):
  (+t1, +n1) = nw
  (+hb, +n2) = n1
  (far, +n3) = n2
  (more, +n4) = n3
  (+up, +sz) = n4
  (8n, (t1, (hb, (Inr{reach_far(t1, d, q, hd, up)}, ({==}, (k8, ({==}, (@lin{8 <= 3 + K ;; K: k ;; 6 <= K := high}@, same_eq(size(b1), 1n+n, sz)))))))))

def push_ok.if(near: Bool, +open: Bool, +b: Pos, +y: U32, +ty: T.Below(y, M.one()), +tt: Nat, +lo: U32, +c: M.Yes(can(open, b)), +q: Nat, +k: Nat, +e: {Nat.is_le(k, 5n) == near : Bool}, +d: Nat, +hd: T.Le(d, 1n), +k8: T.Le(k, 8n),
  +h: Far_o(tt, b, lo), +r: Reach(tt, d, q, k)) -> Pushed(q, k, d, size(b), pushed(b, y), lo):
  match near:
    case True{}:
      pushed_near(q, k, d, size(b), pushed(b, y), lo, tt, hd, e, r, newest_o(open, b, y, ty, tt, lo, c, h))
    case False{}:
      pushed_far(q, k, d, size(b), pushed(b, y), lo, hd, k8, A.succ_le_of_lt(5n, k, A.lt_of_le_false(k, 5n, e)), newest_o(open, b, y, ty, 41n, lo, c, short_o(open, b, tt, lo, c, h)))

def push_ok(+open: Bool, +b: Pos, +y: U32, +ty: T.Below(y, M.one()), +tt: Nat, +lo: U32, +c: M.Yes(can(open, b)), +q: Nat, +k: Nat, +d: Nat, +hd: T.Le(d, 1n), +k8: T.Le(k, 8n),
  +h: Far_o(tt, b, lo), +r: Reach(tt, d, q, k)) -> Pushed(q, k, d, size(b), pushed(b, y), lo):
  push_ok.if(Nat.is_le(k, 5n), open, b, y, ty, tt, lo, c, q, k, {==}, d, hd, k8, h, r)

# mm: blast compound in the mixers before and after; x, x1: gone out before and after.
def room_push(+m: Nat, +u: Nat, +ov: Nat, +mm: Nat, +m2: Nat, +q: Nat, +k: Nat, +k1: Nat, +x: Nat, +x1: Nat, +le: T.Le(m2, mm), +up: T.Le(k1, 3n+k), +one_: T.Le(1n+x, x1), h: Room(m, u, ov, mm, q, k, x)) -> Room(m, u, ov, m2, q, k1, x1):
  match h:
    case Inl{+a}:
      Inl{A.le_trans(m2, mm, 0n, le, a)}
    case Inr{+a}:
      Inr{owe_to(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)), Nat.mul(2n, far_off(q, k1)), Nat.add(Nat.mul(80n, x1), Nat.add(1717n, ov)),
        @lin{2*(Q + 5*K1) + (80*X + (1717 + OV)) <= (80*X1 + (1717 + OV)) + 2*(Q + 5*K) ;; OV: ov ;; Q: q ;; K: k ;; K1: k1 ;; X: x ;; X1: x1 ;; K1 <= 3 + K := up ;; 1 + X <= X1 := one_}@, a)}

# ---- A mixer's update ----
#
# It has a lead, s sand, m1 blast compound and c ticks to go at most; mm, cc: the other's blast compound and ticks.

# It counts in the law as a full step, or nothing was done. p, p1: the progress before and after.
def Did(+t: M.Timing, +w: Nat, +p: U32, +p1: U32) -> Data:
  Either<&2, &2, M.Both(T.Le(w, 0n), {p1 == p : U32}), M.Both(T.Le(w, 1n), K.Full(t, p, p1))>

# r: crafts that ended. w: ticks of work done. o: overtime.
def Work(+t: M.Timing, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +p1: U32, +c1: Nat, +w: Nat, +p: U32, +o: Nat) -> Data:
  M.Both(K.Clk(t, c1, p1), M.Both(T.Le(w, 2n), Sigma<&2, &2, Nat, +r => M.Both(Same(Nat.add(a1, r), a), M.Both(Same(Nat.add(s1, r), s), M.Both(Same(Nat.add(g, r), g1), M.Both(Same(Nat.add(Nat.add(Nat.mul(80n, r), c), o), Nat.add(w, c1)), M.Both(K.Over_ok(t, o), Did(t, w, p, p1))))))>))

# It worked; or the power isn't on, spore pods or pyratite is out, or the mixers are full.
def Why(+warm: Bool, +a: Nat, +s: Nat, +w: Nat, full: Data) -> Data:
  Either<&2, &2, T.Le(1n, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), Either<&2, &2, T.Le(s, 0n), full>>>>

def Baked(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +due: Bool, o: Ov) -> Data:
  match o:
    case Ov{+a1, +s1, +m1, +p1, tn, +b1, +no1, +todo1}:
      Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +w => Sigma<&2, &2, Nat, +o =>
        M.Both(Work(t, a, s, Nat.add(mi, size(b)), c, a1, s1, Nat.add(m1, size(b1)), p1, c1, w, p, o), M.Both(Why(warm, a1, s1, w, Debt(m, u, Nat.add(1599n, Nat.add(o, ov)), Nat.add(m1, mm), Nat.add(x0, size(b1)), Nat.add(c1, cc))),
          M.Both(Shop(m, u, Nat.add(o, ov), q, k1, d, t1, Nat.add(m1, mm), Nat.add(c1, cc), x0, b1, lo), M.Both(T.Le(k, k1), M.Both(Due(due, m1, k1), Woken(b, no, todo, b1, no1, todo1))))))>>>>>

# In a tick in which the mixers push out what waits, none waits in vain.
def Due(due: Bool, +m1: Nat, +k1: Nat) -> Data:
  match due:
    case True{}:
      Either<&2, &2, T.Le(1n, k1), T.Le(m1, 0n)>
    case False{}:
      Unit

def room_craft(+m: Nat, +u: Nat, +ov: Nat, +mi: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, +cc: Nat, +q4: T.Le(q, 4n), +k8: T.Le(k, 8n), +debt: Debt(m, u, Nat.add(1601n, ov), Nat.add(1n+mi, mm), x, Nat.add(79n, cc)), h: Room(m, u, ov, Nat.add(mi, mm), q, k, x)) ->
    Room(m, u, ov, Nat.add(1n+mi, mm), q, k, x):
  match h:
    case Inl{+z}:
      Inr{owe_to(m, u, Nat.add(79n, cc), Nat.add(Nat.mul(80n, Nat.add(x, Nat.add(1n+mi, mm))), Nat.add(1601n, ov)), Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)),
        @lin{2*(Q + 5*K) + (80*(X + ((1 + MI) + MM)) + (1601 + OV)) <= (80*X + (1717 + OV)) + (79 + CC) ;; OV: ov ;; Q: q ;; K: k ;; X: x ;; MI: mi ;; MM: mm ;; CC: cc ;; MI + MM <= 0 := z ;; Q <= 4 := q4 ;; K <= 8 := k8}@, debt)}
    case Inr{+a}:
      Inr{a}

def crafted_ok(x: Maybe<&2, Hit>, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +p1: U32, +tn: Nat, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +sh: Shop(m, u, ov, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo), +ch: Chosen(can(U32.is_le(M.gap(), lo), b), x)) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, 1n+a, 1n+s, mi, c, p, b, no, todo, lo, False{}, mcrafted(x, a, s, mi, p1, tn, b, no, todo)):
  match x:
    case None{}:
      (+far, +h1) = sh
      (+reach, +h2) = h1
      (+k8, +h3) = h2
      (+room, +debt) = h3
      +debt1 = {owe_to(m, u, Nat.add(c, cc), Nat.add(Nat.mul(80n, Nat.add(Nat.add(x0, size(b)), Nat.add(mi, mm))), Nat.add(1601n, ov)), Nat.add(79n, cc), Nat.add(Nat.mul(80n, Nat.add(Nat.add(x0, size(b)), Nat.add(1n+mi, mm))), Nat.add(1601n, ov)),
        @lin{(79 + CC) + (80*(X + (MI + MM)) + (1601 + OV)) <= (80*(X + ((1 + MI) + MM)) + (1601 + OV)) + (C + CC) ;; OV: ov ;; X: Nat.add(x0, size(b)) ;; MI: mi ;; MM: mm ;; C: c ;; CC: cc}@, debt) : Debt(m, u, Nat.add(1601n, ov), Nat.add(1n+mi, mm), Nat.add(x0, size(b)), Nat.add(79n, cc))}
      (k, (tt, (79n, (1n, (0n, ((cl, ({==}, (1n, (one_same(a), (one_same(s),
          ((@lin{(MI + N) + 1 <= (1 + MI) + N ;; MI: mi ;; N: size(b)}@, @lin{(1 + MI) + N <= (MI + N) + 1 ;; MI: mi ;; N: size(b)}@), (craft_same(c, c1), (K.over_none(t), Inr{({==}, fl)})))))))), (Inl{{==}},
        ((far, (reach, (k8, (room_craft(m, u, ov, mi, mm, q, k, Nat.add(x0, size(b)), cc, q4, k8, debt1, room), debt1)))), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))}))))))))))
    case Some{Hit{i, +y}}:
      (+far, +h1) = sh
      (+reach, +h2) = h1
      (+k8, +h3) = h2
      (+room, +debt) = h3
      (+cn, +ty) = ch
      crafted_in(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, p1, i, pushed(b, y), cl, c1, fl, room, debt, push_ok(U32.is_le(M.gap(), lo), b, y, ty, tt, lo, cn, q, k, d, hd, k8, far, reach))

def one_same(+a: Nat) -> Same(Nat.add(a, 1n), 1n+a):
  (@lin{X + 1 <= 1 + X ;; X: a}@, @lin{1 + X <= X + 1 ;; X: a}@)

def craft_same(+c: Nat, +c1: T.Le(c, 0n)) -> Same(Nat.add(Nat.add(Nat.mul(80n, 1n), c), 0n), Nat.add(1n, 79n)):
  (@lin{(80*1 + C) + 0 <= 1 + 79 ;; C: c ;; C <= 0 := c1}@, @lin{1 + 79 <= (80*1 + C) + 0 ;; C: c}@)

def crafted_in(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +p1: U32, +i: Nat, +b1: Pos, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), +room: Room(m, u, ov, Nat.add(mi, mm), q, k, Nat.add(x0, size(b))), +debt: Debt(m, u, Nat.add(1601n, ov), Nat.add(mi, mm), Nat.add(x0, size(b)), Nat.add(c, cc)), +ps: Pushed(q, k, d, size(b), b1, lo)) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, 1n+a, 1n+s, mi, c, p, b, no, todo, lo, False{}, Ov{a, s, mi, p1, i, b1, 0n, M.wake(Nat.is_eq(no, 60n), 3n, todo)}):
  (+k1, +j1) = ps
  (+t1, +j2) = j1
  (+far, +j3) = j2
  (+reach, +j4) = j3
  (+top, +j5) = j4
  (+more, +j6) = j5
  (one_, +j7) = j6
  (+up, +sz) = j7
  (+s1, +s2) = sz
  (k1, (t1, (79n, (1n, (0n, ((cl, ({==}, (1n, (one_same(a), (one_same(s),
      ((@lin{(MI + N) + 1 <= MI + N1 ;; MI: mi ;; N: size(b) ;; N1: size(b1) ;; 1 + N <= N1 := s2}@, @lin{MI + N1 <= (MI + N) + 1 ;; MI: mi ;; N: size(b) ;; N1: size(b1) ;; N1 <= 1 + N := s1}@), (craft_same(c, c1), (K.over_none(t), Inr{({==}, fl)})))))))), (Inl{{==}},
    ((far, (reach, (top, (room_push(m, u, ov, Nat.add(mi, mm), Nat.add(mi, mm), q, k, k1, Nat.add(x0, size(b)), Nat.add(x0, size(b1)), A.le_refl(Nat.add(mi, mm)), up, @lin{1 + (X + N) <= X + N1 ;; X: x0 ;; N: size(b) ;; N1: size(b1) ;; 1 + N <= N1 := s2}@, room),
        owe_to(m, u, Nat.add(c, cc), Nat.add(Nat.mul(80n, Nat.add(Nat.add(x0, size(b)), Nat.add(mi, mm))), Nat.add(1601n, ov)), Nat.add(79n, cc), Nat.add(Nat.mul(80n, Nat.add(Nat.add(x0, size(b1)), Nat.add(mi, mm))), Nat.add(1601n, ov)),
          @lin{(79 + CC) + (80*((X + N) + MM) + (1601 + OV)) <= (80*((X + N1) + MM) + (1601 + OV)) + (C + CC) ;; OV: ov ;; X: x0 ;; N: size(b) ;; N1: size(b1) ;; MM: Nat.add(mi, mm) ;; C: c ;; CC: cc ;; 1 + N <= N1 := s2}@, debt))))), (more, (Unit{}, Inr{({==}, {==})}))))))))))

# Overtime leaves more room.
def room_late(+m: Nat, +u: Nat, +ov: Nat, +o: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, h: Room(m, u, ov, mm, q, k, x)) -> Room(m, u, Nat.add(o, ov), mm, q, k, x):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{owe_to(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)), Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, Nat.add(o, ov))),
        @lin{2*R + (80*A + (1717 + OV)) <= (80*A + (1717 + (O + OV))) + 2*R ;; OV: ov ;; R: far_off(q, k) ;; A: x ;; O: o}@, a)}

# No craft ends: r is 0.
def same_oven(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +o: Nat, +cl: K.Clk(t, c1, p1), +w2: T.Le(w, 2n), +cw: Same(Nat.add(c, o), Nat.add(w, c1)), +ot: K.Over_ok(t, o), +dd: Did(t, w, p, p1), +sh: Shop(m, u, ov, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo),
  +why: Why(warm, a, s, w, Debt(m, u, Nat.add(1599n, Nat.add(o, ov)), Nat.add(mi, mm), Nat.add(x0, size(b)), Nat.add(c1, cc)))) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, False{}, Ov{a, s, mi, p1, tn, b, no, todo}):
  (+cw1, +cw2) = cw
  (+far, +h1) = sh
  (+reach, +h2) = h1
  (+k8, +h3) = h2
  (+room, +debt) = h3
  (k, (tt, (c1, (w, (o, ((cl, (w2, (0n, (none_same(a), (none_same(s), ((@lin{(MI + N) + 0 <= MI + N ;; MI: mi ;; N: size(b)}@, @lin{MI + N <= (MI + N) + 0 ;; MI: mi ;; N: size(b)}@),
      ((@lin{(80*0 + C) + O <= W + C1 ;; C: c ;; C1: c1 ;; W: w ;; O: o ;; C + O <= W + C1 := cw1}@, @lin{W + C1 <= (80*0 + C) + O ;; C: c ;; C1: c1 ;; W: w ;; O: o ;; W + C1 <= C + O := cw2}@), (ot, dd)))))))), (why,
    ((far, (reach, (k8, (room_late(m, u, ov, o, Nat.add(mi, mm), q, k, Nat.add(x0, size(b)), room), owe_to(m, u, Nat.add(c, cc), Nat.add(Nat.mul(80n, Nat.add(Nat.add(x0, size(b)), Nat.add(mi, mm))), Nat.add(1601n, ov)), Nat.add(c1, cc), Nat.add(Nat.mul(80n, Nat.add(Nat.add(x0, size(b)), Nat.add(mi, mm))), Nat.add(1601n, Nat.add(o, ov))),
          @lin{(C1 + CC) + (80*(X + MM) + (1601 + OV)) <= (80*(X + MM) + (1601 + (O + OV))) + (C + CC) ;; OV: ov ;; X: Nat.add(x0, size(b)) ;; MM: Nat.add(mi, mm) ;; C: c ;; C1: c1 ;; CC: cc ;; W: w ;; O: o ;; W + C1 <= C + O := cw2}@, debt))))), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))}))))))))))

def none_same(+a: Nat) -> Same(Nat.add(a, 0n), a):
  (@lin{X + 0 <= X ;; X: a}@, @lin{X <= X + 0 ;; X: a}@)

def pred_same(c: Nat) -> Same(Nat.add(c, K.late(c)), Nat.add(1n, A.pred(c))):
  match c:
    case 0n:
      ({==}, {==})
    case 1n+(+c):
      (@lin{(1 + C) + 0 <= 1 + C ;; C: c}@, @lin{1 + C <= (1 + C) + 0 ;; C: c}@)

def rest_same(+c: Nat) -> Same(Nat.add(c, 0n), Nat.add(0n, c)):
  (@lin{C + 0 <= 0 + C ;; C: c}@, @lin{0 + C <= C + 0 ;; C: c}@)

# A tick of work: b says that the craft isn't done.
def Stepped(+t: M.Timing, +c: Nat, +p: U32, b: Bool) -> Data:
  match b:
    case True{}:
      K.On(t, c, p)
    case False{}:
      K.Over(t, c, p)

def stepped(b: Bool, +t: M.Timing, +c: Nat, +p: U32, +cl: K.Clk(t, c, p), +e: {U32.is_lt(K.step_of(t, p), K.full_of(t)) == b : Bool}) -> Stepped(t, c, p, b):
  match b:
    case True{}:
      K.clk_on(t, c, p, cl, e)
    case False{}:
      K.clk_over(t, c, p, cl, e)

def heat_ok(b: Bool, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +p: U32, +c: Nat, +b1: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +st: Stepped(t, c, p, b), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +sh: Shop(m, u, ov, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b1, lo)) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, 1n+a, 1n+s, mi, c, p, b1, no, todo, lo, False{}, mheat(b, a, s, mi, K.step_of(t, p), K.full_of(t), tn, two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b1, no, todo)):
  match b:
    case True{}:
      (+cl, +s1) = st
      (+ot, +fl) = s1
      same_oven(t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, 1n+a, 1n+s, mi, c, p, b1, no, todo, lo, K.cap(K.step_of(t, p)), tn, A.pred(c), 1n, K.late(c), cl, {==}, pred_same(c), ot, Inr{({==}, fl)}, sh, Inl{{==}})
    case False{}:
      (+cl, +s1) = st
      (+c1, +fl) = s1
      crafted_ok(offered(two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b1), t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, a, s, mi, c, p, b1, no, todo, lo, K.cap((K.step_of(t, p) - K.full_of(t) : U32)), tn, cl, c1, fl, hd, q4, sh,
        chosen_ok(two, e1, tn, can(U32.is_le(M.gap(), lo), b1), can(U32.is_lt(M.side_gap(), lo), b1), implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b1, {==}, {==})))

def full_of_glass(+m: Nat, +u: Nat, +ov: Nat, +mi: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, +c: Nat, +cc: Nat, +c29: T.Le(c, 79n), +cc29: T.Le(cc, 79n), +ten: T.Le(10n, mi), h: Room(m, u, ov, Nat.add(mi, mm), q, k, x)) -> Debt(m, u, Nat.add(1599n, ov), Nat.add(mi, mm), x, Nat.add(c, cc)):
  match h:
    case Inl{+z}:
      is_clash(Debt(m, u, Nat.add(1599n, ov), Nat.add(mi, mm), x, Nat.add(c, cc)), @lin{1 <= 0 ;; MI: mi ;; MM: mm ;; 10 <= MI := ten ;; MI + MM <= 0 := z}@)
    case Inr{+a}:
      owe_to(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)), Nat.add(c, cc), Nat.add(Nat.mul(80n, Nat.add(x, Nat.add(mi, mm))), Nat.add(1599n, ov)),
        @lin{(C + CC) + (80*X + (1717 + OV)) <= (80*(X + (MI + MM)) + (1599 + OV)) + 2*(Q + 5*K) ;; OV: ov ;; Q: q ;; K: k ;; X: x ;; MI: mi ;; MM: mm ;; C: c ;; CC: cc ;; C <= 79 := c29 ;; CC <= 79 := cc29 ;; 10 <= MI := ten}@, a)

def not_ready(warm: Bool, +mi: Nat, +e: M.No(warm && Nat.is_lt(mi, 10n))) -> Either<&2, &2, M.No(warm), T.Le(10n, mi)>:
  match warm:
    case True{}:
      Inr{ten_of(Nat.is_lt(mi, 10n), mi, {==}, e)}
    case False{}:
      Inl{{==}}

def ten_of(b: Bool, +mi: Nat, +e: {Nat.is_lt(mi, 10n) == b : Bool}, +no: M.No(b)) -> T.Le(10n, mi):
  match b:
    case True{}:
      is_clash(T.Le(10n, mi), Equal.sym(Bool, True{}, False{}, no))
    case False{}:
      ten_at(Nat.is_le(10n, mi), mi, e, {==})

def ten_at(b: Bool, +mi: Nat, +e: M.No(Nat.is_lt(mi, 10n)), +f: {Nat.is_le(10n, mi) == b : Bool}) -> T.Le(10n, mi):
  match b:
    case True{}:
      f
    case False{}:
      is_clash(T.Le(10n, mi), Equal.trans(Bool, False{}, Nat.is_lt(mi, 10n), True{}, Equal.sym(Bool, Nat.is_lt(mi, 10n), False{}, e), A.lt_of_le_false(10n, mi, f)))

def room_in(+m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +c: Nat, +x0: Nat, +b: Pos, +lo: U32, +sh: Shop(m, u, ov, q, k, d, tt, mm, c, x0, b, lo)) -> Room(m, u, ov, mm, q, k, Nat.add(x0, size(b))):
  (far, +h1) = sh
  (reach, +h2) = h1
  (k8, +h3) = h2
  (+room, debt) = h3
  room

def cook_ok.no(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +p: U32, +c: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat,
  +cl: K.Clk(t, c, p), +c29: T.Le(cc, 79n), +sh: Shop(m, u, ov, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo), n: Either<&2, &2, M.No(warm), T.Le(10n, mi)>) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, False{}, Ov{a, s, mi, p, tn, b, no, todo}):
  match n:
    case Inl{+z}:
      same_oven(t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, p, tn, c, 0n, 0n, cl, {==}, rest_same(c), K.over_none(t), Inl{({==}, {==})}, sh, Inr{Inl{z}})
    case Inr{+z}:
      same_oven(t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, p, tn, c, 0n, 0n, cl, {==}, rest_same(c), K.over_none(t), Inl{({==}, {==})}, sh,
        Inr{Inr{Inr{Inr{full_of_glass(m, u, ov, mi, mm, q, k, Nat.add(x0, size(b)), c, cc, K.clk_le(t, c, p, cl), c29, z, room_in(m, u, ov, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo, sh))}}}})

def cook_ok(r: Bool, a: Nat, s: Nat, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +mi: Nat, +p: U32, +c: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +cl: K.Clk(t, c, p), +e: {(warm && Nat.is_lt(mi, 10n)) == r : Bool}, +c29: T.Le(cc, 79n), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +sh: Shop(m, u, ov, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo)) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, False{}, mcook(r, a, s, mi, p, tn, K.gain_of(t), K.full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  match r a s:
    case True{} 1n+(+a) 1n+(+s):
      heat_ok(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, a, s, mi, p, c, b, no, todo, lo, tn, two, e1, stepped(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, c, p, cl, {==}), hd, q4, sh)
    case True{} 0n +s:
      same_oven(t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, 0n, s, mi, c, p, b, no, todo, lo, p, tn, c, 0n, 0n, cl, {==}, rest_same(c), K.over_none(t), Inl{({==}, {==})}, sh, Inr{Inr{Inl{{==}}}})
    case True{} 1n+(+a) 0n:
      same_oven(t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, 1n+a, 0n, mi, c, p, b, no, todo, lo, p, tn, c, 0n, 0n, cl, {==}, rest_same(c), K.over_none(t), Inl{({==}, {==})}, sh, Inr{Inr{Inr{Inl{{==}}}}})
    case False{} +a +s:
      cook_ok.no(t, warm, m, u, ov, q, k, d, tt, mm, cc, x0, a, s, mi, p, c, b, no, todo, lo, tn, cl, c29, sh, not_ready(warm, mi, e))

# ---- The mixer pushes out what waits ----

def due_shut(+tt: Nat, +d: Nat, +q: Nat, +k: Nat, +q0: T.Le(q, 0n), +far: T.Le(18n, tt), r: Reach(tt, d, q, k)) -> T.Le(1n, k):
  match r:
    case Inl{+z}:
      is_clash(T.Le(1n, k), A.le_trans(18n, tt, 0n, far, z))
    case Inr{+z}:
      due_shut.of(k, @lin{1 <= 5*K ;; TT: tt ;; D: d ;; Q: q ;; K: k ;; 18 <= TT := far ;; Q <= 0 := q0 ;; TT + D <= 17 + (Q + 5*K) := z}@)

def due_shut.of(k: Nat, +h: T.Le(1n, Nat.mul(5n, k))) -> T.Le(1n, k):
  match k:
    case 0n:
      is_clash(T.Le(1n, 0n), h)
    case 1n+k:
      A.zero_le(k)

def why_push(+warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +a: Nat, +s: Nat, +w: Nat, +mm: Nat, +m2: Nat, +x: Nat, +x1: Nat, +c: Nat, +le: T.Le(Nat.add(x, mm), Nat.add(x1, m2)), h: Why(warm, a, s, w, Debt(m, u, Nat.add(1599n, ov), mm, x, c))) -> Why(warm, a, s, w, Debt(m, u, Nat.add(1599n, ov), m2, x1, c)):
  match h:
    case Inl{z}:
      Inl{z}
    case Inr{Inl{z}}:
      Inr{Inl{z}}
    case Inr{Inr{Inl{z}}}:
      Inr{Inr{Inl{z}}}
    case Inr{Inr{Inr{Inl{z}}}}:
      Inr{Inr{Inr{Inl{z}}}}
    case Inr{Inr{Inr{Inr{+z}}}}:
      Inr{Inr{Inr{Inr{debt_on(m, u, Nat.add(1599n, ov), mm, m2, x, x1, c, le, z)}}}}

def debt_on(+m: Nat, +u: Nat, +e: Nat, +mm: Nat, +m2: Nat, +x: Nat, +x1: Nat, +c: Nat, +le: T.Le(Nat.add(x, mm), Nat.add(x1, m2)), +h: Debt(m, u, e, mm, x, c)) -> Debt(m, u, e, m2, x1, c):
  owe_to(m, u, c, Nat.add(Nat.mul(80n, Nat.add(x, mm)), e), c, Nat.add(Nat.mul(80n, Nat.add(x1, m2)), e),
    @lin{C + (80*(X + MM) + E) <= (80*(X1 + M2) + E) + C ;; C: c ;; X: x ;; X1: x1 ;; MM: mm ;; M2: m2 ;; E: e ;; X + MM <= X1 + M2 := le}@, h)

def work_push(+t: M.Timing, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +g2: Nat, +p1: U32, +c1: Nat, +w: Nat, +p: U32, +o: Nat, +e: Same(g1, g2), +h: Work(t, a, s, g, c, a1, s1, g1, p1, c1, w, p, o)) -> Work(t, a, s, g, c, a1, s1, g2, p1, c1, w, p, o):
  (+e1, +e2) = e
  (+cl, +h1) = h
  (+w2, +h2) = h1
  (+r, +h3) = h2
  (+ra, +h4) = h3
  (+rs, +h5) = h4
  (+rg, +rc) = h5
  (cl, (w2, (r, (ra, (rs, ((A.le_trans(Nat.add(g, r), g1, g2, same_l(Nat.add(g, r), g1, rg), e1), A.le_trans(g2, g1, Nat.add(g, r), e2, same_r(Nat.add(g, r), g1, rg))), rc))))))

def dump_at(x: Maybe<&2, Hit>, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +tn: Nat, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +k1: Nat, +t1: Nat, +c1: Nat, +w: Nat, +o: Nat, +hd: T.Le(d, 1n), +q0: T.Le(q, 0n), +ch: Chosen(can(U32.is_le(M.gap(), lo), b1), x),
  +wk: Work(t, a, s, Nat.add(mi, size(b)), c, a1, s1, Nat.add(1n+j, size(b1)), p1, c1, w, p, o), +why: Why(warm, a1, s1, w, Debt(m, u, Nat.add(1599n, Nat.add(o, ov)), Nat.add(1n+j, mm), Nat.add(x0, size(b1)), Nat.add(c1, cc))),
  +sh: Shop(m, u, Nat.add(o, ov), q, k1, d, t1, Nat.add(1n+j, mm), Nat.add(c1, cc), x0, b1, lo), +more: T.Le(k, k1), +wok: Woken(b, no, todo, b1, no1, todo1)) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, True{}, mcrafted(x, a1, s1, j, p1, tn, b1, no1, todo1)):
  match x:
    case None{}:
      (+far, +h1) = sh
      (+reach, h2) = h1
      (k1, (t1, (c1, (w, (o, (wk, (why, (sh, (more, (Inl{due_shut(t1, d, q, k1, q0, shut_far_o(U32.is_le(M.gap(), lo), b1, t1, lo, ch, {==}, far), reach)}, wok))))))))))
    case Some{Hit{i, +y}}:
      (+cn, +ty) = ch
      (+far, +h1) = sh
      (+reach, +h2) = h1
      (+k8, +h3) = h2
      (+room, +debt) = h3
      dump_in(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, a1, s1, j, p1, i, b1, no1, todo1, pushed(b1, y), k1, c1, w, o, wk, why, room, debt, more, wok,
        push_ok(U32.is_le(M.gap(), lo), b1, y, ty, t1, lo, cn, q, k1, d, hd, k8, far, reach))

def dump_in(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +i: Nat, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Pos, +k1: Nat, +c1: Nat, +w: Nat, +o: Nat,
  +wk: Work(t, a, s, Nat.add(mi, size(b)), c, a1, s1, Nat.add(1n+j, size(b1)), p1, c1, w, p, o), +why: Why(warm, a1, s1, w, Debt(m, u, Nat.add(1599n, Nat.add(o, ov)), Nat.add(1n+j, mm), Nat.add(x0, size(b1)), Nat.add(c1, cc))),
  +room: Room(m, u, Nat.add(o, ov), Nat.add(1n+j, mm), q, k1, Nat.add(x0, size(b1))), +debt: Debt(m, u, Nat.add(1601n, Nat.add(o, ov)), Nat.add(1n+j, mm), Nat.add(x0, size(b1)), Nat.add(c1, cc)), +more: T.Le(k, k1), +wok: Woken(b, no, todo, b1, no1, todo1), +ps: Pushed(q, k1, d, size(b1), b2, lo)) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, True{}, Ov{a1, s1, j, p1, i, b2, 0n, M.wake(Nat.is_eq(no1, 60n), 3n, todo1)}):
  (+k2, +j1) = ps
  (+t2, +j2) = j1
  (+far, +j3) = j2
  (+reach, +j4) = j3
  (+top, +j5) = j4
  (+up1, +j6) = j5
  (+one_, +j7) = j6
  (+up, +sz) = j7
  (+z1, +z2) = sz
  +le = {@lin{(X + N) + ((1 + J) + MM) <= (X + N2) + (J + MM) ;; X: x0 ;; N: size(b1) ;; N2: size(b2) ;; J: j ;; MM: mm ;; 1 + N <= N2 := z2}@ : T.Le(Nat.add(Nat.add(x0, size(b1)), Nat.add(1n+j, mm)), Nat.add(Nat.add(x0, size(b2)), Nat.add(j, mm)))}
  (k2, (t2, (c1, (w, (o, (work_push(t, a, s, Nat.add(mi, size(b)), c, a1, s1, Nat.add(1n+j, size(b1)), Nat.add(j, size(b2)), p1, c1, w, p, o,
        (@lin{(1 + J) + N <= J + N2 ;; J: j ;; N: size(b1) ;; N2: size(b2) ;; 1 + N <= N2 := z2}@, @lin{J + N2 <= (1 + J) + N ;; J: j ;; N: size(b1) ;; N2: size(b2) ;; N2 <= 1 + N := z1}@), wk),
      (why_push(warm, m, u, Nat.add(o, ov), a1, s1, w, Nat.add(1n+j, mm), Nat.add(j, mm), Nat.add(x0, size(b1)), Nat.add(x0, size(b2)), Nat.add(c1, cc), le, why),
        ((far, (reach, (top, (room_push(m, u, Nat.add(o, ov), Nat.add(1n+j, mm), Nat.add(j, mm), q, k1, k2, Nat.add(x0, size(b1)), Nat.add(x0, size(b2)), @lin{J + MM <= (1 + J) + MM ;; J: j ;; MM: mm}@, up, @lin{1 + (X + N) <= X + N2 ;; X: x0 ;; N: size(b1) ;; N2: size(b2) ;; 1 + N <= N2 := z2}@, room),
            debt_on(m, u, Nat.add(1601n, Nat.add(o, ov)), Nat.add(1n+j, mm), Nat.add(j, mm), Nat.add(x0, size(b1)), Nat.add(x0, size(b2)), Nat.add(c1, cc), le, debt))))),
          (A.le_trans(k, k1, k2, more, up1), (Inl{one_}, woken_on(b, no, todo, b1, no1, todo1, b2, wok)))))))))))

# A tick in which the mixers push out what waits is one with q = 0.
def Zero(due: Bool, +q: Nat) -> Data:
  match due:
    case True{}:
      T.Le(q, 0n)
    case False{}:
      Unit

def dump_ok(due: Bool, o: Ov, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +two: Bool, +e: Bool,
  +hd: T.Le(d, 1n), +q0: Zero(due, q), +h: Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, False{}, o)) ->
    Baked(t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, due, mdump(due, o, two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo))):
  match due o:
    case True{} Ov{+a1, +s1, 0n, +p1, +tn, +b1, +no1, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4a) = h3
      (+o, +h4) = h4a
      (+wk, +h5) = h4
      (+why, +h6) = h5
      (+sh, +h7) = h6
      (+more, +h8) = h7
      (un, +wok) = h8
      (k1, (t1, (c1, (w, (o, (wk, (why, (sh, (more, (Inr{{==}}, wok))))))))))
    case True{} Ov{+a1, +s1, 1n+(+j), +p1, +tn, +b1, +no1, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4a) = h3
      (+o, +h4) = h4a
      (+wk, +h5) = h4
      (+why, +h6) = h5
      (+sh, +h7) = h6
      (+more, +h8) = h7
      (un, +wok) = h8
      dump_at(offered(two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b1), t, warm, m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, a1, s1, j, p1, tn, b1, no1, todo1, k1, t1, c1, w, o, hd, q0,
        chosen_ok(two, e, tn, can(U32.is_le(M.gap(), lo), b1), can(U32.is_lt(M.side_gap(), lo), b1), implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b1, {==}, {==})), wk, why, sh, more, wok)
    case False{} o:
      h

# A mixer's whole update.
def kiln_ok(+tk: B.Tick, +a: Nat, +s: Nat, +t: M.Timing, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +mi: Nat, +p: U32, +c: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +cl: K.Clk(t, c, p), +c29: T.Le(cc, 79n), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +q0: Zero(B.fire_of(tk), q), +sh: Shop(m, u, ov, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo)) ->
    Baked(t, B.warm_of(tk), m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, B.fire_of(tk),
      msmelt(tk, a, s, mi, p, tn, K.gain_of(t), K.full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  dump_ok(B.fire_of(tk), mcook(ready(tk, mi), a, s, mi, p, tn, K.gain_of(t), K.full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo), t, B.warm_of(tk), m, u, ov, q, k, d, mm, cc, x0, a, s, mi, c, p, b, no, todo, lo, two, e1, hd, q0,
    cook_ok(ready(tk, mi), a, s, t, B.warm_of(tk), m, u, ov, q, k, d, tt, mm, cc, x0, mi, p, c, b, no, todo, lo, tn, two, e1, cl, {==}, c29, hd, q4, sh))
'''
NOTE='''# A mixer's update in the 2x6 with two mixers, and the outlet belt between the mixers: the
# blast compound goes out in time, or the print isn't behind. Unlike a smelter, a mixer of this
# print can fill up with blast compound; the ledger below covers that.
# Written by explore/blast/two/oven.py.'''
write('BlastPairOven',NOTE,[('Pair','BlastPair'),('Two','TwoRuns')],o,[('K','BlastClock')])
