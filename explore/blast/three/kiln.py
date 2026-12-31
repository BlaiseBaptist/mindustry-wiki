#!/usr/bin/env python3
"""Writes model/BlastTrioOven.bend: a kiln's update in the 6x3 with three mixers, for kiln A with a belt of its own and for
B and C that share one."""
import os, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write
o=[]; P=o.append
P('''
# ---- The outlet belt's place in a mixer's list ----

def has0(cs: +List<Nat>) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{0n, r}:
      True{}
    case Con{1n+c, r}:
      has0(r)

def IsSome(x: Maybe<&2, Nat>) -> Data:
  match x:
    case None{}:
      {False{} == True{} : Bool}
    case Some{k}:
      Unit

def seek_here(b: Bool, +k: Nat, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>) ->
    Either<&2, &2, IsSome(pick1(Bool.not(Bool.xor(b, True{})) && True{}, k, x)), IsSome(pick1(Bool.not(Bool.xor(b, False{})) && True{}, k, y))>:
  match b:
    case True{}:
      Inl{Unit{}}
    case False{}:
      Inr{Unit{}}

def seek_some(cs: +List<Nat>, +k: Nat, +turn: Nat, +h: M.Yes(has0(cs))) -> Either<&2, &2, IsSome(wseek(cs, k, turn, True{}, True{})), IsSome(wseek(cs, k, turn, False{}, True{}))>:
  match cs:
    case Nil{}:
      is_clash(Either<&2, &2, {False{} == True{} : Bool}, {False{} == True{} : Bool}>, h)
    case Con{0n, +r}:
      seek_here(Nat.is_le(turn, k), k, wseek(r, 1n+k, turn, True{}, True{}), wseek(r, 1n+k, turn, False{}, True{}))
    case Con{1n+c, +r}:
      seek_some(r, 1n+k, turn, h)

def either_some(x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +h: Either<&2, &2, IsSome(x), IsSome(y)>) -> IsSome(either(x, y)):
  match x h:
    case Some{k} h:
      Unit{}
    case None{} Inl{a}:
      is_clash(IsSome(y), a)
    case None{} Inr{a}:
      a

# A mixer finds the belt whenever the belt takes an item.
def Got(can: Bool, x: Maybe<&2, Nat>) -> Data:
  match x:
    case None{}:
      M.No(can)
    case Some{k}:
      M.Yes(can)

def got_yes(x: Maybe<&2, Nat>, h: IsSome(x)) -> Got(True{}, x):
  match x:
    case None{}:
      is_clash({True{} == False{} : Bool}, h)
    case Some{k}:
      {==}

def got(can: Bool, +cs: +List<Nat>, +turn: Nat, +h: M.Yes(has0(cs))) -> Got(can, wscan(cs, turn, can)):
  match can:
    case True{}:
      got_yes(wscan(cs, turn, True{}), either_some(wseek(cs, 0n, turn, True{}, True{}), wseek(cs, 0n, turn, False{}, True{}), seek_some(cs, 0n, turn, h)))
    case False{}:
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) : Got(False{}, _)
      {==}

# ---- A mixer's work ----

# It worked; or the power isn't on, or spore pods or pyratite is out.
def Why(+warm: Bool, +a: Nat, +s: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(1n, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), T.Le(s, 0n)>>>

# r: crafts that ended. w: ticks of work done. o: overtime. p: the progress before. g: the blast compound in the mixer and on its belt.
def Work(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +p1: U32, +c1: Nat, +w: Nat, +r: Nat, +p: U32, +o: Nat) -> Data:
  M.Both(K.Clk(t, c1, p1), M.Both(T.Le(w, 2n), M.Both(Same(Nat.add(a1, r), a), M.Both(Same(Nat.add(s1, r), s), M.Both(Same(Nat.add(g, r), g1), M.Both(Same(Nat.add(Nat.add(Nat.mul(80n, r), c), o), Nat.add(w, c1)), M.Both(K.Over_ok(t, o), M.Both(Did(t, w, p, p1), Why(warm, a1, s1, w)))))))))

def work_push(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +g2: Nat, +p1: U32, +c1: Nat, +w: Nat, +r: Nat, +p: U32, +o: Nat, +e: Same(g1, g2), +h: Work(t, warm, a, s, g, c, a1, s1, g1, p1, c1, w, r, p, o)) -> Work(t, warm, a, s, g, c, a1, s1, g2, p1, c1, w, r, p, o):
  (+e1, +e2) = e
  (+cl, +h1) = h
  (+w2, +h2) = h1
  (+ra, +h3) = h2
  (+rs, +h4) = h3
  (+rg, +h5) = h4
  (cl, (w2, (ra, (rs, ((A.le_trans(Nat.add(g, r), g1, g2, same_l(Nat.add(g, r), g1, rg), e1), A.le_trans(g2, g1, Nat.add(g, r), e2, same_r(Nat.add(g, r), g1, rg))), h5)))))

# In a tick in which the mixers push out what waits, none waits in vain.
def Due(due: Bool, +m1: Nat, +k1: Nat) -> Data:
  match due:
    case True{}:
      Either<&2, &2, T.Le(1n, k1), T.Le(m1, 0n)>
    case False{}:
      Unit

# Such a tick is one with q = 0.
def Zero(due: Bool, +q: Nat) -> Data:
  match due:
    case True{}:
      T.Le(q, 0n)
    case False{}:
      Unit

def one_same(+a: Nat) -> Same(Nat.add(a, 1n), 1n+a):
  (@lin{X + 1 <= 1 + X ;; X: a}@, @lin{1 + X <= X + 1 ;; X: a}@)

def none_same(+a: Nat) -> Same(Nat.add(a, 0n), a):
  (@lin{X + 0 <= X ;; X: a}@, @lin{X <= X + 0 ;; X: a}@)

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

def not_ready(warm: Bool, less: Bool, +y: M.Yes(less), +e: M.No(warm && less)) -> M.No(warm):
  match warm less:
    case True{} True{}:
      e
    case True{} False{}:
      is_clash({True{} == False{} : Bool}, y)
    case False{} l:
      {==}

def one_more(+n: Nat, +n1: Nat, +e: {n1 == 1n+n : Nat}) -> Same(n1, 1n+n):
  (A.le_of_eq(n1, 1n+n, e), A.le_of_eq(1n+n, n1, Equal.sym(Nat, n1, 1n+n, e)))
''')
# kind: far, open, new, gap, credit, newest, a second mixer
KI=dict(a=dict(FAR='Far_o',OP=17,NEW=29,G=12,J=3,push='newest_o',two=False),b=dict(FAR='Far_s',OP=3,NEW=12,G=5,J=2,push='newest_s',two=True))
for z,q in KI.items():
    OP,NEW,G,J,two,FAR=q['OP'],q['NEW'],q['G'],q['J'],q['two'],q['FAR']
    y=lambda s: s if two else ''
    KX=(lambda k,m: f'Nat.add({k}, Nat.mul({J}n, Nat.add({m}, my)))') if two else (lambda k,m: f'Nat.add({k}, Nat.mul({J}n, {m}))')
    MM=(lambda M_: f'({M_} + MY)') if two else (lambda M_: M_)
    ROOM=lambda q_,k,x: f"Room_{z}({q_}, {k}, {x}{y(', yy')})"
    CAN='can(open_at(side, lo), b)' if two else 'can(U32.is_le(M.gap(), lo), b)'
    side=y('+side: Bool, '); sa=y('side, '); sv='side' if two else 'False{}'
    cn=lambda b: CAN.replace(', b)',f', {b})')
    P(f'''
# ---- Mixer{'s B and C: one belt for both' if two else ' A: a belt of its own'} ----
#
# q: ticks until the mixers next push out what waits, every fifth tick. k: so many of these ticks may pass in vain; each
# push adds {J}. tt: the last item is at most so many visits from the end. d: 1 once the belt had its visit in this tick.

# The last item is past the entrance in time.
def Reach_{z}(+tt: Nat, +d: Nat, +q: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(tt, 0n), T.Le(Nat.add(tt, d), Nat.add({OP}n, far_off(q, k)))>
''')
    if not two: P(f'''
# What waits is gone before the next craft ends: kk counts the ticks for what waits too, x: ticks that the craft still takes.
def Room_a(+q: Nat, +kk: Nat, +x: Nat) -> Data:
  Either<&2, &2, T.Le(kk, 0n), T.Le(Nat.add(far_off(q, kk), 10n), x)>

def room_a_to(+q: Nat, +kk: Nat, +x: Nat, +k1: Nat, +x1: Nat, +lk: T.Le(k1, kk), +lx: T.Le(x, x1), +h: Room_a(q, kk, x)) -> Room_a(q, k1, x1):
  match h:
    case Inl{{+a}}:
      Inl{{A.le_trans(k1, kk, 0n, lk, a)}}
    case Inr{{+a}}:
      Inr{{@lin{{(Q + 5*K1) + 10 <= X1 ;; Q: q ;; K: kk ;; K1: k1 ;; X: x ;; X1: x1 ;; K1 <= K := lk ;; X <= X1 := lx ;; (Q + 5*K) + 10 <= X := a}}@}}

# A craft ends.
def room_a_new(+q: Nat, +kk: Nat, +x: Nat, +k1: Nat, +q4: T.Le(q, 4n), +one_: T.Le(x, 0n), +up: T.Le(k1, {J}n+kk), +h: Room_a(q, kk, x)) -> Room_a(q, k1, 80n):
  match h:
    case Inl{{+a}}:
      Inr{{@lin{{(Q + 5*K1) + 10 <= 80 ;; Q: q ;; K: kk ;; K1: k1 ;; Q <= 4 := q4 ;; K <= 0 := a ;; K1 <= {J} + K := up}}@}}
    case Inr{{+a}}:
      is_clash(Room_a(q, k1, 80n), @lin{{1 <= 0 ;; Q: q ;; K: kk ;; X: x ;; X <= 0 := one_ ;; (Q + 5*K) + 10 <= X := a}}@)

def few_a(+q: Nat, +k: Nat, +mi: Nat, +x: Nat, +x30: T.Le(x, 80n), +h: Room_a(q, {KX('k','mi')}, x)) -> M.Yes(Nat.is_lt(mi, 10n)):
  match h:
    case Inl{{+a}}:
      A.lt_of_succ_le(mi, 10n, @lin{{1 + MI <= 10 ;; MI: mi ;; K: k ;; K + {J}*MI <= 0 := a}}@)
    case Inr{{+a}}:
      few_of(mi, @lin{{10*MI <= 80 ;; MI: mi ;; K: k ;; Q: q ;; X: x ;; X <= 80 := x30 ;; (Q + 5*(K + {J}*MI)) + 10 <= X := a}}@)
''')
    else: P(f'''
# What waits is gone before both of the next crafts end. x, yy: ticks that the two crafts still take.
def Room_b(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat) -> Data:
  Either<&2, &2, T.Le(kk, 0n), Either<&2, &2, T.Le(Nat.add(far_off(q, kk), 15n), x), Either<&2, &2, T.Le(Nat.add(far_off(q, kk), 15n), yy), M.Both(T.Le(Nat.add(far_off(q, kk), 5n), x), T.Le(Nat.add(far_off(q, kk), 5n), yy))>>>

def fore(+q: Nat, +kk: Nat, +k1: Nat, +n: Nat, +x: Nat, +x1: Nat, +lk: T.Le(k1, kk), +lx: T.Le(x, x1), +a: T.Le(Nat.add(far_off(q, kk), n), x)) -> T.Le(Nat.add(far_off(q, k1), n), x1):
  @lin{{(Q + 5*K1) + N <= X1 ;; N: n ;; Q: q ;; K: kk ;; K1: k1 ;; X: x ;; X1: x1 ;; K1 <= K := lk ;; X <= X1 := lx ;; (Q + 5*K) + N <= X := a}}@

def room_b_to(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat, +k1: Nat, +x1: Nat, +y1: Nat, +lk: T.Le(k1, kk), +lx: T.Le(x, x1), +ly: T.Le(yy, y1), +h: Room_b(q, kk, x, yy)) -> Room_b(q, k1, x1, y1):
  match h:
    case Inl{{+a}}:
      Inl{{A.le_trans(k1, kk, 0n, lk, a)}}
    case Inr{{Inl{{+a}}}}:
      Inr{{Inl{{fore(q, kk, k1, 15n, x, x1, lk, lx, a)}}}}
    case Inr{{Inr{{Inl{{+a}}}}}}:
      Inr{{Inr{{Inl{{fore(q, kk, k1, 15n, yy, y1, lk, ly, a)}}}}}}
    case Inr{{Inr{{Inr{{(+a, +b)}}}}}}:
      Inr{{Inr{{Inr{{(fore(q, kk, k1, 5n, x, x1, lk, lx, a), fore(q, kk, k1, 5n, yy, y1, lk, ly, b))}}}}}}

def room_b_swap(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat, +h: Room_b(q, kk, x, yy)) -> Room_b(q, kk, yy, x):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{Inl{{a}}}}:
      Inr{{Inr{{Inl{{a}}}}}}
    case Inr{{Inr{{Inl{{a}}}}}}:
      Inr{{Inl{{a}}}}
    case Inr{{Inr{{Inr{{(a, b)}}}}}}:
      Inr{{Inr{{Inr{{(b, a)}}}}}}

# A craft ends.
def room_b_new(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat, +k1: Nat, +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +one_: T.Le(x, 0n), +up: T.Le(k1, {J}n+kk), +h: Room_b(q, kk, x, yy)) -> Room_b(q, k1, 80n, yy):
  match h:
    case Inl{{+a}}:
      Inr{{Inl{{@lin{{(Q + 5*K1) + 15 <= 80 ;; Q: q ;; K: kk ;; K1: k1 ;; Q <= 4 := q4 ;; K <= 0 := a ;; K1 <= {J} + K := up}}@}}}}
    case Inr{{Inl{{+a}}}}:
      is_clash(Room_b(q, k1, 80n, yy), @lin{{1 <= 0 ;; Q: q ;; K: kk ;; X: x ;; X <= 0 := one_ ;; (Q + 5*K) + 15 <= X := a}}@)
    case Inr{{Inr{{Inl{{+a}}}}}}:
      Inr{{Inr{{Inr{{(@lin{{(Q + 5*K1) + 5 <= 80 ;; Q: q ;; K: kk ;; K1: k1 ;; Y: yy ;; Y <= 80 := y30 ;; (Q + 5*K) + 15 <= Y := a ;; K1 <= {J} + K := up}}@,
        @lin{{(Q + 5*K1) + 5 <= Y ;; Q: q ;; K: kk ;; K1: k1 ;; Y: yy ;; (Q + 5*K) + 15 <= Y := a ;; K1 <= {J} + K := up}}@)}}}}}}
    case Inr{{Inr{{Inr{{(+a, +b)}}}}}}:
      is_clash(Room_b(q, k1, 80n, yy), @lin{{1 <= 0 ;; Q: q ;; K: kk ;; X: x ;; X <= 0 := one_ ;; (Q + 5*K) + 5 <= X := a}}@)

def few_b.of(+q: Nat, +k: Nat, +mi: Nat, +my: Nat, +x: Nat, +x30: T.Le(x, 80n), +a: T.Le(Nat.add(far_off(q, {KX('k','mi')}), 5n), x)) -> M.Yes(Nat.is_lt(mi, 10n)):
  few_of(mi, @lin{{10*MI <= 80 ;; MI: mi ;; MY: my ;; K: k ;; Q: q ;; X: x ;; X <= 80 := x30 ;; (Q + 5*(K + {J}*(MI + MY))) + 5 <= X := a}}@)

def few_b(+q: Nat, +k: Nat, +mi: Nat, +my: Nat, +x: Nat, +yy: Nat, +x30: T.Le(x, 80n), +y30: T.Le(yy, 80n), +h: Room_b(q, {KX('k','mi')}, x, yy)) -> M.Yes(Nat.is_lt(mi, 10n)):
  match h:
    case Inl{{+a}}:
      A.lt_of_succ_le(mi, 10n, @lin{{1 + MI <= 10 ;; MI: mi ;; MY: my ;; K: k ;; K + {J}*(MI + MY) <= 0 := a}}@)
    case Inr{{Inl{{+a}}}}:
      few_b.of(q, k, mi, my, x, x30, @lin{{R + 5 <= X ;; R: far_off(q, {KX('k','mi')}) ;; X: x ;; R + 15 <= X := a}}@)
    case Inr{{Inr{{Inl{{+a}}}}}}:
      few_b.of(q, k, mi, my, yy, y30, @lin{{R + 5 <= X ;; R: far_off(q, {KX('k','mi')}) ;; X: yy ;; R + 15 <= X := a}}@)
    case Inr{{Inr{{Inr{{(+a, +b)}}}}}}:
      few_b.of(q, k, mi, my, x, x30, a)
''')
    # ---- pushes
    NW=f"{q['push']}(open, b, y, ty, tt, lo, c, h)"
    NWT=('Two.Newest_o' if not two else 'Newest_s')
    P(f'''
# An item more on the belt. n: the items on it before.
def Pushed_{z}(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +t1 => M.Both({FAR}(t1, b1, lo), M.Both(Reach_{z}(t1, d, q, {J}n+k), Same(size(b1), 1n+n)))>

def reach_{z}_on(+t1: Nat, +tt: Nat, +d: Nat, +q: Nat, +k: Nat, +hd: T.Le(d, 1n), +up: Either<&2, &2, T.Le(t1, {NEW}n), T.Le(t1, {G}n+tt)>, +r: Reach_{z}(tt, d, q, k)) -> T.Le(Nat.add(t1, d), Nat.add({OP}n, far_off(q, {J}n+k))):
  match up r:
    case Inl{{+a}} r:
      @lin{{TN + D <= {OP} + (Q + 5*({J} + K)) ;; TN: t1 ;; D: d ;; Q: q ;; K: k ;; TN <= {NEW} := a ;; D <= 1 := hd}}@
    case Inr{{+a}} Inl{{+z}}:
      @lin{{TN + D <= {OP} + (Q + 5*({J} + K)) ;; TN: t1 ;; D: d ;; Q: q ;; K: k ;; TT: tt ;; TN <= {G} + TT := a ;; TT <= 0 := z ;; D <= 1 := hd}}@
    case Inr{{+a}} Inr{{+z}}:
      @lin{{TN + D <= {OP} + (Q + 5*({J} + K)) ;; TN: t1 ;; D: d ;; Q: q ;; K: k ;; TT: tt ;; TN <= {G} + TT := a ;; TT + D <= {OP} + (Q + 5*K) := z}}@

def push_{z}.of(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Pos, +lo: U32, +tt: Nat, +hd: T.Le(d, 1n), +r: Reach_{z}(tt, d, q, k), +nw: {NWT}(tt, n, b1, lo)) -> Pushed_{z}(q, k, d, n, b1, lo):
  (+t1, +n1) = nw
  (+hb, +n2) = n1
  (+far, +n3) = n2
  (+more, +n4) = n3
  (+up, +sz) = n4
  (t1, (hb, (Inr{{reach_{z}_on(t1, tt, d, q, k, hd, up, r)}}, one_more(n, size(b1), sz))))

def push_{z}(+open: Bool, +b: Pos, +y: U32, +ty: T.Below(y, M.one()), +tt: Nat, +lo: U32, +c: M.Yes(can(open, b)), +q: Nat, +k: Nat, +d: Nat, +hd: T.Le(d, 1n), +h: {FAR}(tt, b, lo), +r: Reach_{z}(tt, d, q, k)) -> Pushed_{z}(q, k, d, size(b), pushed(b, y), lo):
  push_{z}.of(q, k, d, size(b), pushed(b, y), lo, tt, hd, r, {NW})
''')
    # what a kiln's update leaves
    BB=f"Baked_{z}(t, warm, DUE, q, k, d, {y('my, yy, ')}a, s, mi, c, p, b, no, todo, V)"
    BP=f"+t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, {y('+my: Nat, +yy: Nat, ')}+a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>"
    BA=f"t, warm, q, k, d, {y('my, yy, ')}a, s, mi, c, p, b, no, todo"
    bk=lambda due,v,**kw: __import__('functools').reduce(lambda u,i: __import__('re').sub(rf'(?<![\w]){i[0]}(?![\w])',lambda _:i[1],u),kw.items(),BB).replace('DUE',due).replace('V)',v+')')
    P(f'''
# After a mixer's update: a, s, mi, c, b, no, todo were its spore pods, pyratite, blast compound and ticks to go, and its belt and the order.
def Baked_{z}(+t: M.Timing, +warm: Bool, +due: Bool, +q: Nat, +k: Nat, +d: Nat, {y('+my: Nat, +yy: Nat, ')}+a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, v: Kv) -> Data:
  match v:
    case Kv{{+a1, +s1, Kl{{+m1, +p1, tn}}, Bl{{+b1, +lo1, +no1}}, +todo1}}:
      Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +w => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +o =>
        M.Both(Work(t, warm, a, s, Nat.add(mi, size(b)), c, a1, s1, Nat.add(m1, size(b1)), p1, c1, w, r, p, o), M.Both({FAR}(t1, b1, lo1), M.Both(Reach_{z}(t1, d, q, k1),
          M.Both({ROOM('q',KX('k1','m1'),'Nat.add(c1, 1n)')}, M.Both(T.Le(k, k1), M.Both(Due(due, m1, k1), Woken({3 if not two else 4}n, b, no, todo, b1, no1, todo1)))))))>>>>>>
''')
    H=lambda lo='lo': f"+hd: T.Le(d, 1n), +q4: T.Le(q, 4n), {y('+y30: T.Le(yy, 80n), ')}+far: {FAR}(tt, b, {lo}), +reach: Reach_{z}(tt, d, q, k), +room: {ROOM('q',KX('k','mi'),'c')}"
    HA=f"hd, q4, {y('y30, ')}far, reach, room"
    TO='4n' if two else '3n'
    REFL=lambda k: y(', A.le_refl(yy)')
    RT=lambda k0,x0,k1,x1,pk,px,h: f"room_{z}_to(q, {k0}, {x0}{y(', yy')}, {k1}, {x1}{y(', yy')}, {pk}, {px}{y(', A.le_refl(yy)')}, {h})"
    RN=lambda k1,p: f"room_{z}_new(q, {KX('k','mi')}, c{y(', yy')}, {k1}, q4{y(', y30')}, c1, {p}, room)"
    myb=y(' ;; MY: my')
    CR=f"mcraft(x, a, s, mi, p1, tn, Bl{{b, lo, no}}, todo, y, {TO})"
    P(f'''
def crafted_{z}(x: Maybe<&2, Nat>, {BP}, +tt: Nat, +lo: U32, +open: Bool, +y: U32, +ty: T.Below(y, M.one()), +p1: U32, +tn: Nat, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), {H()}, +ch: Got(can(open, b), x)) ->
    {bk('False{}',CR,a='1n+a',s='1n+s')}:
  match x:
    case None{{}}:
      (k, (tt, (79n, (1n, (1n, (0n, ((cl, ({{==}}, (one_same(a), (one_same(s), ((@lin{{(MI + N) + 1 <= (1 + MI) + N ;; MI: mi ;; N: size(b)}}@, @lin{{(1 + MI) + N <= (MI + N) + 1 ;; MI: mi ;; N: size(b)}}@), (craft_same(c, c1), (K.over_none(t), (Inr{{({{==}}, fl)}}, Inl{{{{==}}}})))))))),
        (far, (reach, ({RN(KX('k','1n+mi'),f"@lin{{K + {J}*{MM('(1 + MI)')} <= {J} + (K + {J}*{MM('MI')}) ;; K: k ;; MI: mi{myb}}}@")}, (A.le_refl(k), (Unit{{}}, Inl{{({{==}}, ({{==}}, {{==}}))}}))))))))))))
    case Some{{+i}}:
      crafted_{z}_in({BA}, lo, p1, i, pushed(b, y), cl, c1, fl, q4, {y('y30, ')}room, push_{z}(open, b, y, ty, tt, lo, ch, q, k, d, hd, far, reach))

def crafted_{z}_in({BP}, +lo: U32, +p1: U32, +i: Nat, +b1: Pos, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), +q4: T.Le(q, 4n), {y('+y30: T.Le(yy, 80n), ')}+room: {ROOM('q',KX('k','mi'),'c')}, +ps: Pushed_{z}(q, k, d, size(b), b1, lo)) ->
    {bk('False{}',f'Kv{{a, s, Kl{{mi, p1, 1n+i}}, Bl{{b1, lo, 0n}}, M.wake(Nat.is_eq(no, 60n), {TO}, todo)}}',a='1n+a',s='1n+s')}:
  (+t1, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+s1, +s2) = sz
  ({J}n+k, (t1, (79n, (1n, (1n, (0n, ((cl, ({{==}}, (one_same(a), (one_same(s), ((@lin{{(MI + N) + 1 <= MI + N1 ;; MI: mi ;; N: size(b) ;; N1: size(b1) ;; 1 + N <= N1 := s2}}@, @lin{{MI + N1 <= (MI + N) + 1 ;; MI: mi ;; N: size(b) ;; N1: size(b1) ;; N1 <= 1 + N := s1}}@), (craft_same(c, c1), (K.over_none(t), (Inr{{({{==}}, fl)}}, Inl{{{{==}}}})))))))),
    (far, (reach, ({RN(KX(f'{J}n+k','mi'),f"A.le_refl({J}n+{KX('k','mi')})")}, (A.le_add_l({J}n, k), (Unit{{}}, Inr{{({{==}}, {{==}})}}))))))))))))

# No craft ends.
def same_{z}({BP}, +tt: Nat, +lo: U32, +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +o: Nat, +cl: K.Clk(t, c1, p1), +w2: T.Le(w, 2n), +cw: Same(Nat.add(c, o), Nat.add(w, c1)), +ot: K.Over_ok(t, o), +dd: Did(t, w, p, p1), +less: T.Le(c, Nat.add(c1, 1n)), {H()}, +why: Why(warm, a, s, w)) ->
    {bk('False{}','Kv{a, s, Kl{mi, p1, tn}, Bl{b, lo, no}, todo}')}:
  (k, (tt, (c1, (w, (0n, (o, ((cl, (w2, (none_same(a), (none_same(s), (none_same(Nat.add(mi, size(b))), (cw, (ot, (dd, why)))))))),
    (far, (reach, ({RT(KX('k','mi'),'c',KX('k','mi'),'Nat.add(c1, 1n)',f"A.le_refl({KX('k','mi')})",'less','room')}, (A.le_refl(k), (Unit{{}}, Inl{{({{==}}, ({{==}}, {{==}}))}}))))))))))))

def pred_{z}(c: Nat) -> T.Le(c, Nat.add(A.pred(c), 1n)):
  match c:
    case 0n:
      {{==}}
    case 1n+(+c):
      @lin{{1 + C <= C + 1 ;; C: c}}@

def heat_{z}(b1: Bool, {BP}, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, {side}+y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)), +st: Stepped(t, c, p, b1), {H()}) ->
    {bk('False{}',f'mheat(b1, a, s, mi, K.step_of(t, p), K.full_of(t), tn, cs, {sv}, Bl{{b, lo, no}}, todo, y, {TO})',a='1n+a',s='1n+s')}:
  match b1:
    case True{{}}:
      (+cl, +s1) = st
      (+ot, +fl) = s1
      same_{z}(t, warm, q, k, d, {y('my, yy, ')}1n+a, 1n+s, mi, c, p, b, no, todo, tt, lo, K.cap(K.step_of(t, p)), tn, A.pred(c), 1n, K.late(c), cl, {{==}}, pred_same(c), ot, Inr{{({{==}}, fl)}}, pred_{z}(c), {HA}, Inl{{{{==}}}})
    case False{{}}:
      (+cl, +s1) = st
      (+c1, +fl) = s1
      crafted_{z}(offer(cs, tn, {sv}, Bl{{b, lo, no}}), {BA}, tt, lo, open_at({sv}, lo), y, ty, K.cap((K.step_of(t, p) - K.full_of(t) : U32)), tn, cl, c1, fl, {HA}, got(can(open_at({sv}, lo), b), cs, tn, h0))

def cook_{z}(r: Bool, a: Nat, s: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, {y('+my: Nat, +yy: Nat, ')}+mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, {side}+y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)),
  +cl: K.Clk(t, c, p), +e: {{(warm && Nat.is_lt(mi, 10n)) == r : Bool}}, +m10: M.Yes(Nat.is_lt(mi, 10n)), {H()}) ->
    {bk('False{}',f'mcook(r, a, s, Kl{{mi, p, tn}}, K.gain_of(t), K.full_of(t), cs, {sv}, Bl{{b, lo, no}}, todo, y, {TO})')}:
  match r a s:
    case True{{}} 1n+(+a) 1n+(+s):
      heat_{z}(U32.is_lt(K.step_of(t, p), K.full_of(t)), {BA}, tt, lo, tn, cs, {sa}y, ty, h0, stepped(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, c, p, cl, {{==}}), {HA})
    case True{{}} 0n +s:
      same_{z}(t, warm, q, k, d, {y('my, yy, ')}0n, s, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {{==}}, rest_same(c), K.over_none(t), Inl{{({{==}}, {{==}})}}, A.le_add_r(c, 1n), {HA}, Inr{{Inr{{Inl{{{{==}}}}}}}})
    case True{{}} 1n+(+a) 0n:
      same_{z}(t, warm, q, k, d, {y('my, yy, ')}1n+a, 0n, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {{==}}, rest_same(c), K.over_none(t), Inl{{({{==}}, {{==}})}}, A.le_add_r(c, 1n), {HA}, Inr{{Inr{{Inr{{{{==}}}}}}}})
    case False{{}} +a +s:
      same_{z}(t, warm, q, k, d, {y('my, yy, ')}a, s, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {{==}}, rest_same(c), K.over_none(t), Inl{{({{==}}, {{==}})}}, A.le_add_r(c, 1n), {HA}, Inr{{Inl{{not_ready(warm, Nat.is_lt(mi, 10n), m10, e)}}}})

# The belt is shut: the last item is far, so a tick or more may pass in vain.
def due_{z}(+tt: Nat, +d: Nat, +q: Nat, +k: Nat, +q0: T.Le(q, 0n), +far: T.Le({OP+1}n, tt), +r: Reach_{z}(tt, d, q, k)) -> T.Le(1n, k):
  match r:
    case Inl{{+z}}:
      is_clash(T.Le(1n, k), A.le_trans({OP+1}n, tt, 0n, far, z))
    case Inr{{+z}}:
      due_shut.of(k, @lin{{1 <= 5*K ;; TT: tt ;; D: d ;; Q: q ;; K: k ;; {OP+1} <= TT := far ;; Q <= 0 := q0 ;; TT + D <= {OP} + (Q + 5*K) := z}}@)
''')
    if two: P('''
def shut_b.if(c: Bool, +side: Bool, +b: Pos, +tt: Nat, +lo: U32, +e: {Nat.is_le(tt, 3n) == c : Bool}, +no: M.No(can(open_at(side, lo), b)), +h: Far_s(tt, b, lo)) -> T.Le(4n, tt):
  match c:
    case True{}:
      is_clash(T.Le(4n, tt), Equal.trans(Bool, False{}, can(open_at(side, lo), b), True{}, Equal.sym(Bool, can(open_at(side, lo), b), False{}, no), free_ok(side, b, tt, lo, e, h)))
    case False{}:
      A.succ_le_of_lt(3n, tt, A.lt_of_le_false(tt, 3n, e))
''')
    SHUT='shut_b.if(Nat.is_le(t1, 3n), side, b1, t1, lo, {==}, ch, far)' if two else 'shut_far_o(U32.is_le(M.gap(), lo), b1, t1, lo, ch, {==}, far)'
    OPN=f'open_at({sv}, lo)'
    WKT=lambda j,b: f"Work(t, warm, a, s, Nat.add(mi, size(b)), c, a1, s1, Nat.add({j}, size({b})), p1, c1, w, r, p, o)"
    P(f'''
def dump_{z}_at(x: Maybe<&2, Nat>, {BP}, +lo: U32, {side}+y: U32, +ty: T.Below(y, M.one()), +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +tn: Nat, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +k1: Nat, +t1: Nat, +c1: Nat, +w: Nat, +r: Nat, +o: Nat,
  +hd: T.Le(d, 1n), +q0: T.Le(q, 0n), +ch: Got(can({OPN}, b1), x), +wk: {WKT('1n+j','b1')}, +far: {FAR}(t1, b1, lo), +reach: Reach_{z}(t1, d, q, k1), +room: {ROOM('q',KX('k1','1n+j'),'Nat.add(c1, 1n)')}, +more: T.Le(k, k1), +wok: Woken({TO}, b, no, todo, b1, no1, todo1)) ->
    {bk('True{}',f'mcraft(x, a1, s1, j, p1, tn, Bl{{b1, lo, no1}}, todo1, y, {TO})')}:
  match x:
    case None{{}}:
      (k1, (t1, (c1, (w, (r, (o, (wk, (far, (reach, (room, (more, (Inl{{due_{z}(t1, d, q, k1, q0, {SHUT}, reach)}}, wok))))))))))))
    case Some{{+i}}:
      dump_{z}_in({BA}, lo, a1, s1, j, p1, i, b1, no1, todo1, pushed(b1, y), k1, c1, w, r, o, wk, room, more, wok, push_{z}({OPN}, b1, y, ty, t1, lo, ch, q, k1, d, hd, far, reach))

def dump_{z}_in({BP}, +lo: U32, +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +i: Nat, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Pos, +k1: Nat, +c1: Nat, +w: Nat, +r: Nat, +o: Nat,
  +wk: {WKT('1n+j','b1')}, +room: {ROOM('q',KX('k1','1n+j'),'Nat.add(c1, 1n)')}, +more: T.Le(k, k1), +wok: Woken({TO}, b, no, todo, b1, no1, todo1), +ps: Pushed_{z}(q, k1, d, size(b1), b2, lo)) ->
    {bk('True{}',f'Kv{{a1, s1, Kl{{j, p1, 1n+i}}, Bl{{b2, lo, 0n}}, M.wake(Nat.is_eq(no1, 60n), {TO}, todo1)}}')}:
  (+t2, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+z1, +z2) = sz
  ({J}n+k1, (t2, (c1, (w, (r, (o, (work_push(t, warm, a, s, Nat.add(mi, size(b)), c, a1, s1, Nat.add(1n+j, size(b1)), Nat.add(j, size(b2)), p1, c1, w, r, p, o,
        (@lin{{(1 + J) + N <= J + N2 ;; J: j ;; N: size(b1) ;; N2: size(b2) ;; 1 + N <= N2 := z2}}@, @lin{{J + N2 <= (1 + J) + N ;; J: j ;; N: size(b1) ;; N2: size(b2) ;; N2 <= 1 + N := z1}}@), wk),
      (far, (reach, ({RT(KX('k1','1n+j'),'Nat.add(c1, 1n)',KX(f'{J}n+k1','j'),'Nat.add(c1, 1n)',f"@lin{{({J} + K) + {J}*{MM('MI')} <= K + {J}*{MM('(1 + MI)')} ;; K: k1 ;; MI: j{myb}}}@",'A.le_refl(Nat.add(c1, 1n))','room')},
        (A.le_trans(k, k1, {J}n+k1, more, A.le_add_l({J}n, k1)), (Inl{{A.zero_le({J-1}n+k1)}}, woken_on({TO}, b, no, todo, b1, no1, todo1, b2, wok)))))))))))))

def dump_{z}(due: Bool, v: Kv, {BP}, +cs: +List<Nat>, {side}+y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)), +hd: T.Le(d, 1n), +q0: Zero(due, q), +h: {bk('False{}','v')}) ->
    {bk('due',f'mdump(due, v, cs, {sv}, y, {TO})')}:
  match due v:
    case True{{}} Kv{{+a1, +s1, Kl{{0n, +p1, +tn}}, Bl{{+b1, +lo1, +no1}}, +todo1}}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5a) = h4
      (+o, +h5) = h5a
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      (k1, (t1, (c1, (w, (r, (o, (wk, (far, (reach, (room, (more, (Inr{{{{==}}}}, wok))))))))))))
    case True{{}} Kv{{+a1, +s1, Kl{{1n+(+j), +p1, +tn}}, Bl{{+b1, +lo1, +no1}}, +todo1}}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5a) = h4
      (+o, +h5) = h5a
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      dump_{z}_at(offer(cs, tn, {sv}, Bl{{b1, lo1, no1}}), {BA}, lo1, {sa}y, ty, a1, s1, j, p1, tn, b1, no1, todo1, k1, t1, c1, w, r, o, hd, q0, got(can(open_at({sv}, lo1), b1), cs, tn, h0), wk, far, reach, room, more, wok)
    case False{{}} v:
      h

# A mixer's whole update.
def kiln_{z}(+tk: B.Tick, +t: M.Timing, +q: Nat, +k: Nat, +d: Nat, {y('+my: Nat, +yy: Nat, ')}+a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, {side}+y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)),
  +cl: K.Clk(t, c, p), +q0: Zero(B.fire_of(tk), q), {H()}) ->
    {bk('B.fire_of(tk)',f'mkiln(tk, a, s, Kl{{mi, p, tn}}, K.gain_of(t), K.full_of(t), cs, {sv}, Bl{{b, lo, no}}, todo, y, {TO})',warm='B.warm_of(tk)')}:
  dump_{z}(B.fire_of(tk), mcook(ready(tk, mi), a, s, Kl{{mi, p, tn}}, K.gain_of(t), K.full_of(t), cs, {sv}, Bl{{b, lo, no}}, todo, y, {TO}), t, B.warm_of(tk), q, k, d, {y('my, yy, ')}a, s, mi, c, p, b, no, todo, cs, {sa}y, ty, h0, hd, q0,
    cook_{z}(ready(tk, mi), a, s, t, B.warm_of(tk), q, k, d, {y('my, yy, ')}mi, c, p, b, no, todo, tt, lo, tn, cs, {sa}y, ty, h0, cl, {{==}},
      few_{z}(q, k, mi, {y('my, ')}c, {y('yy, ')}A.le_trans(c, 79n, 80n, K.clk_le(t, c, p, cl), {{==}}), {y('y30, ')}room), {HA}))
''')
P('''
def few_of(mi: Nat, +h: T.Le(Nat.mul(10n, mi), 80n)) -> M.Yes(Nat.is_lt(mi, 10n)):
  match mi:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n+(+v):
      is_clash(M.Yes(Nat.is_lt(9n+v, 10n)), @lin{1 <= 0 ;; V: v ;; 10*(9 + V) <= 80 := h}@)

def eq_60(+n: Nat, +b: Bool, +e: {n == 0n : Nat}) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  %Equal.sym(Nat, n, 0n, e) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

# A second item in the same update: the belt is awake already if the first one came.
def woken_on(+to: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Pos, +w: Woken(to, b, no, todo, b1, no1, todo1)) -> Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(no1, 60n), to, todo1)):
  match w:
    case Inl{(+e0, (+e1, +e2))}:
      %Equal.sym(Nat, no1, no, e1) : Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(_, 60n), to, todo1))
      %Equal.sym(+List<Nat>, todo1, todo, e2) : Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(no, 60n), to, _))
      Inr{({==}, {==})}
    case Inr{(+e1, +e2)}:
      %Equal.sym(Bool, Nat.is_eq(no1, 60n), False{}, eq_60(no1, False{}, e1)) : Woken(to, b, no, todo, b2, 0n, M.wake(_, to, todo1))
      Inr{({==}, e2)}
''')
if __name__=='__main__':
    write('BlastTrioOven','''# A kiln's update in the 6x3 with three mixers: what it uses and makes, and that the metaglass is
# out before the next craft ends, so a mixer never fills up. Mixer A has an outlet belt of its
# own; B and C share a titanium one, B from the side and C from behind.
# Written by explore/blast/three/mixer.py.''',[('Bt','BlastTrioBelt'),('Od','BlastTrioOrder'),('Ov1','BlastPairOven'),('Tr','BlastTrio'),('Two','TwoRuns')],'\n\n'.join(o)+'\n',[('K','BlastClock')])
