#!/usr/bin/env python3
"""Writes model/BlastPairTick.bend: from tick to tick in the 2x6 with two mixers, for any arrivals."""
from loop import *
from parts import write
o.clear()
QN='until(B.later(clock))'
TK='B.tick_of(B.later(clock), warm)'
ENV=dict(t='M.Timing',m='Nat',l='Nat',dm='Nat',ga='Nat',da='Nat',ba='Bool',oa='Nat',gb='Nat',db='Nat',bb='Bool',ob='Nat',s0='Nat',wk='Nat')
EB=', '.join(f'+{k}: {v}' for k,v in ENV.items()); EA=', '.join(ENV)
GH=dict(c1='Nat',c2='Nat',tt='Nat',k='Nat',ec='Nat',es='Nat',gc='Nat',gs='Nat',ov='Nat'); GHN=list(GH); GHB=', '.join(f'+{k}: {v}' for k,v in GH.items()); GHA=', '.join(GHN)
SB='+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +wk: Nat'; SA='t, m, l, dm, da, db, oa, ob, s0, wk'
X0='Nat.add(s0, size(bo))'; H0=f'Nat.add({X0}, {MM})'
UP=f'U{{{ZP}, +order, +v1, +v2, +clock, +warm, +fault}}'; UX=f'U{{{Z}, order, v1, v2, clock, warm, fault}}'
STATE=dict(ck1='K.Clk(t, c1, p1)',ck2='K.Clk(t, c2, p2)',ca='Calm(da, v1, oa)',cb='Calm(db, v2, ob)',
  sc=f'Store(m, l, da, oa, v1, gc, Sk{{a1, a2, f}}, bc, lc, ec, {CC})',ss=f'Store(m, l, db, ob, v2, gs, Sk{{s1, s2, h}}, bs, ls, es, {CC})',
  la=f'Ledger(m, ov, dm, Nat.add({NC}, {H0}), gc)',lb=f'Ledger(m, ov, dm, Nat.add({NS}, {H0}), gs)',
  cold='Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>',
  far='Far_o(tt, bo, lo)',reach=f'Reach(tt, 0n, {QN}, k)',k8='T.Le(k, 8n)',room=f'Room1(m, ov, dm, {MM}, {QN}, k, {X0})',debt=f'Debt(m, dm, Nat.add(1599n, ov), {MM}, {X0}, {CC})',
  oo='K.Over_ok(t, ov)',tot=f'Total(wk, {CC}, {H0}, ov)',
  fo='{fault == False{} : Bool}',od='Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, order)')
P(f'''
# ---- The clock ----

# Ticks until the mixers push out what waits, if it is this time of the twenty.
def until(c: Nat) -> Nat:
  match c:
    case 0n:
      0n
    case 1n:
      4n
    case 2n:
      3n
    case 3n:
      2n
    case 4n:
      1n
    case 5n+c:
      until(c)

def fires(+c: Nat) -> Bool:
  Nat.is_eq(B.rem5(B.later(c)), 0n)

def Beat(+c: Nat) -> Data:
  Either<&2, &2, M.Both(M.Yes(fires(c)), M.Both(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n))), M.Both(M.No(fires(c)), Same(until(B.later(c)), 1n+until(B.later(B.later(c)))))>

def beat(c: Nat) -> Beat(c):
  match c:
'''+''.join(f"    case {i}n:\n      {'Inl{({==}, ({==}, {==}))}' if (i+1)%5==0 else 'Inr{({==}, ({==}, {==}))}'}\n" for i in range(19))+'''    case 19n+(+c):
      Inl{({==}, ({==}, {==}))}

def until_low(c: Nat) -> T.Le(until(c), 4n):
  match c:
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
    case 5n+c:
      until_low(c)

def fires_zero(c: Nat) -> Zero(fires(c), until(B.later(c))):
  match c:
'''+''.join(f"    case {i}n:\n      {'{==}' if (i+1)%5==0 else 'Unit{}'}\n" for i in range(19))+f'''    case 19n+(+c):
      {{==}}

# ---- Between two ticks ----

# All they owe so far is made, or held as items (x: with all the blast compound), or credit of the feed.
def Ledger(+m: Nat, +ov: Nat, +dm: Nat, +x: Nat, +g: Nat) -> Data:
  T.Le(dm, Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, x), ov)), g))

# A supply line. v: items that wait at the inlet; o: what it owes, in 1 / (1 + p) of an item.
def Store(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +c: Nat) -> Data:
  M.Both(Fits(k), M.Both(T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, v), o))), M.Both(T.Le(g, Nat.mul(400n, m)), M.Both(Belt_f(e, b, lo), M.Both(Ends(b, lo),
    K_k(m, l, held_k(Nat.add(stock(k), size(b)), c), g, len_f(e, b), 4n, 1n))))))

# As Room, for what will be owed after the next tick.
def Room1(+m: Nat, +ov: Nat, +u: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat) -> Data:
  Either<&2, &2, T.Le(mm, 0n), Owe(m, u, Nat.mul(2n, 1n+far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)))>

# All the work so far, wk: 80 ticks for each blast compound made or begun, and overtime.
def Total(+wk: Nat, +c: Nat, +x: Nat, +ov: Nat) -> Data:
  Same(Nat.add(wk, c), Nat.add(Nat.add(Nat.mul(80n, x), ov), 158n))

def total_on(+wk: Nat, +w: Nat, +c: Nat, +c0: Nat, +h0: Nat, +hh: Nat, +o0: Nat, +ov: Nat, +ks: Same(Nat.add(Nat.add(w, c), Nat.add(Nat.mul(80n, h0), o0)), Nat.add(Nat.add(Nat.mul(80n, hh), c0), ov)), +h: Total(wk, c0, h0, o0)) -> Total(Nat.add(w, wk), c, hh, ov):
  (+a1, +a2) = ks
  (+b1, +b2) = h
  (@lin{{(W + WK) + C <= (80*HH + OV) + 158 ;; W: w ;; WK: wk ;; C: c ;; C0: c0 ;; O0: h0 ;; HH: hh ;; G0: o0 ;; (W + C) + (80*O0 + G0) <= (80*HH + C0) + OV := a1 ;; WK + C0 <= (80*O0 + G0) + 158 := b1}}@,
    @lin{{(80*HH + OV) + 158 <= (W + WK) + C ;; W: w ;; WK: wk ;; C: c ;; C0: c0 ;; O0: h0 ;; HH: hh ;; G0: o0 ;; (80*HH + C0) + OV <= (W + C) + (80*O0 + G0) := a2 ;; (80*O0 + G0) + 158 <= WK + C0 := b2}}@)

# The work of a tick, w1 and w2, each a full step of a mixer or none.
def Worked(+t: M.Timing, +p01: U32, +p02: U32, +w1: Nat, +w2: Nat, z: Z) -> Data:
  match z:
    case {ZP}:
      M.Both(Did(t, w1, p01, p1), Did(t, w2, p02, p2))

# dm / m: the ticks of work owed so far. da, db: an inlet guarantees a multiple of 1 / (1 + da) of an
# item a tick, and it owes oa of these parts. s0: the blast compound delivered so far. c1 to gs: see Loop.
def State({SB}, {GHB}, u: U) -> Data:
  match u:
    case {UP}:
      {nest(list(STATE.values()))}

# After a tick. ga, gb: the guarantees; ba, bb: whether an item came.
def Ticked({EB}, +p01: U32, +p02: U32, r: Tk) -> Data:
  match r:
    case Tk{{U{{+z, +order, +v1, +v2, +clock, +warm, +fault}}, +sold, x1, x2}}:
      {''.join(f'Sigma<&2, &2, Nat, +{g} => ' for g in GHN)}Sigma<&2, &2, Nat, +w1 => Sigma<&2, &2, Nat, +w2 => M.Both(Worked(t, p01, p02, w1, w2, z), State(t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add(Nat.add(w1, w2), wk), {GHA}, U{{z, order, v1, v2, clock, warm, fault}})){'>'*(len(GHN)+2)}

# One more tick is owed: l / m, at most 2.
def owe_add(+m: Nat, +l: Nat, +u: Nat, +a: Nat, +b: Nat, +a1: Nat, +b1: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +le: T.Le(Nat.add(2n, Nat.add(a1, b)), Nat.add(b1, a)), +h: Owe(m, u, a, b)) -> Owe(m, Nat.add(l, u), a1, b1):
  @lin{{(LL + UU) + x1 <= y1 ;; LL: l ;; UU: u ;; MM: m ;; x1: Nat.mul(m, a1) ;; y1: Nat.mul(m, b1) ;; x0: Nat.mul(m, a) ;; y0: Nat.mul(m, b) ;; tw: Nat.mul(m, 2n) ;; ab: Nat.mul(m, Nat.add(a1, b)) ;; e0: Nat.mul(m, Nat.add(2n, Nat.add(a1, b))) ;; e1: Nat.mul(m, Nat.add(b1, a)) ;;
    LL <= tw := A.le_trans(l, Nat.mul(2n, m), Nat.mul(m, 2n), hl, same_l(Nat.mul(2n, m), Nat.mul(m, 2n), swap_mul(2n, m))) ;; UU + x0 <= y0 := h ;; tw + ab <= e0 := same_r(Nat.mul(m, Nat.add(2n, Nat.add(a1, b))), Nat.add(Nat.mul(m, 2n), Nat.mul(m, Nat.add(a1, b))), split_mul(m, 2n, Nat.add(a1, b))) ;;
    x1 + y0 <= ab := same_r(Nat.mul(m, Nat.add(a1, b)), Nat.add(Nat.mul(m, a1), Nat.mul(m, b)), split_mul(m, a1, b)) ;; e0 <= e1 := mul_up(m, Nat.add(2n, Nat.add(a1, b)), Nat.add(b1, a), le) ;; e1 <= y1 + x0 := same_l(Nat.mul(m, Nat.add(b1, a)), Nat.add(Nat.mul(m, b1), Nat.mul(m, a)), split_mul(m, b1, a))}}@

def room_start(+m: Nat, +ov: Nat, +l: Nat, +u: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, +hl: T.Le(l, Nat.mul(2n, m)), h: Room1(m, ov, u, mm, q, k, x)) -> Room(m, Nat.add(l, u), ov, mm, q, k, x):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{owe_add(m, l, u, Nat.mul(2n, 1n+far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)), Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)), hl,
        @lin{{2 + (2*R + (80*XX + (1717 + OV))) <= (80*XX + (1717 + OV)) + 2*(1 + R) ;; R: far_off(q, k) ;; XX: x}}@, a)}}

def debt_start(+m: Nat, +ov: Nat, +l: Nat, +u: Nat, +mm: Nat, +x: Nat, +c: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +h: Debt(m, u, Nat.add(1599n, ov), mm, x, c)) -> Debt(m, Nat.add(l, u), Nat.add(1601n, ov), mm, x, c):
  owe_add(m, l, u, c, Nat.add(Nat.mul(80n, Nat.add(x, mm)), Nat.add(1599n, ov)), c, Nat.add(Nat.mul(80n, Nat.add(x, mm)), Nat.add(1601n, ov)), hl,
    @lin{{2 + (C + (80*XX + (1599 + OV))) <= (80*XX + (1601 + OV)) + C ;; C: c ;; XX: Nat.add(x, mm)}}@, h)

# The feeds keep the ledger. n, n1: items of the line before and after; hh: all the blast compound.
def ledger_fed(+m: Nat, +ov: Nat, +l: Nat, +u: Nat, +n: Nat, +n1: Nat, +hh: Nat, +c: Nat, +g: Nat, +g1: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +old: Ledger(m, ov, u, Nat.add(n, hh), g), +debt: Owe(m, u, c, Nat.add(Nat.mul(80n, hh), Nat.add(1599n, ov))),
  kp: Kept_k(m, l, stock_k(m, n, c, g), held_k(n1, c), g1, 0n)) -> Ledger(m, ov, Nat.add(l, u), Nat.add(n1, hh), g1):
  match kp:
    case Inl{{+a}}:
      @lin{{LL + UU <= y1 + G1 ;; LL: l ;; UU: u ;; GG: g ;; G1: g1 ;; y1: Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov)) ;; y0: Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(n, hh)), ov)) ;; h0: Nat.mul(m, held_k(n, c)) ;; h1: Nat.mul(m, Nat.add(held_k(n1, c), 0n)) ;;
        e0: Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, Nat.add(n, hh)), ov), Nat.add(held_k(n1, c), 0n))) ;; e1: Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), held_k(n, c))) ;;
        UU <= y0 + GG := old ;; (h0 + GG) + LL <= h1 + G1 := a ;; y0 + h1 <= e0 := same_r(Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, Nat.add(n, hh)), ov), Nat.add(held_k(n1, c), 0n))), Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(n, hh)), ov)), Nat.mul(m, Nat.add(held_k(n1, c), 0n))), split_mul(m, Nat.add(Nat.mul(80n, Nat.add(n, hh)), ov), Nat.add(held_k(n1, c), 0n))) ;;
        e0 <= e1 := mul_up(m, Nat.add(Nat.add(Nat.mul(80n, Nat.add(n, hh)), ov), Nat.add(held_k(n1, c), 0n)), Nat.add(Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), held_k(n, c)), @lin{{(80*(N0 + HH) + OV) + ((80*N1 + C) + 0) <= (80*(N1 + HH) + OV) + (80*N0 + C) ;; N0: n ;; N1: n1 ;; HH: hh ;; C: c}}@) ;;
        e1 <= y1 + h0 := same_l(Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), held_k(n, c))), Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov)), Nat.mul(m, held_k(n, c))), split_mul(m, Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), held_k(n, c)))}}@
    case Inr{{+a}}:
      +d1 = {{owe_add(m, l, u, c, Nat.add(Nat.mul(80n, hh), Nat.add(1599n, ov)), c, Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov)), hl, @lin{{2 + (C + (80*HH + (1599 + OV))) <= (80*HH + (1603 + OV)) + C ;; C: c ;; HH: hh}}@, debt) : Owe(m, Nat.add(l, u), c, Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov)))}}
      @lin{{V <= y1 + G1 ;; V: Nat.add(l, u) ;; G1: g1 ;; y1: Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov)) ;; h1: Nat.mul(m, Nat.add(held_k(n1, c), 0n)) ;; q3: Nat.mul(m, 1603n) ;; mc: Nat.mul(m, c) ;; md: Nat.mul(m, Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov))) ;;
        e0: Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov)), Nat.add(held_k(n1, c), 0n))) ;; e1: Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), Nat.add(1603n, c))) ;; e2: Nat.mul(m, Nat.add(1603n, c)) ;;
        q3 <= h1 + G1 := a ;; V + mc <= md := d1 ;; md + h1 <= e0 := same_r(Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov)), Nat.add(held_k(n1, c), 0n))), Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov))), Nat.mul(m, Nat.add(held_k(n1, c), 0n))), split_mul(m, Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov)), Nat.add(held_k(n1, c), 0n))) ;;
        e0 <= e1 := mul_up(m, Nat.add(Nat.add(Nat.mul(80n, hh), Nat.add(1603n, ov)), Nat.add(held_k(n1, c), 0n)), Nat.add(Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), Nat.add(1603n, c)), @lin{{(80*HH + (1603 + OV)) + ((80*N1 + C) + 0) <= (80*(N1 + HH) + OV) + (1603 + C) ;; N1: n1 ;; HH: hh ;; C: c}}@) ;;
        e1 <= y1 + e2 := same_l(Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), Nat.add(1603n, c))), Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov)), Nat.mul(m, Nat.add(1603n, c))), split_mul(m, Nat.add(Nat.mul(80n, Nat.add(n1, hh)), ov), Nat.add(1603n, c))) ;;
        e2 <= q3 + mc := same_l(Nat.mul(m, Nat.add(1603n, c)), Nat.add(Nat.mul(m, 1603n), Nat.mul(m, c)), split_mul(m, 1603n, c))}}@

# ---- The end of a tick ----

def ledger_on(+m: Nat, +ov: Nat, +o1: Nat, +u: Nat, +x: Nat, +x1: Nat, +g: Nat, +le: T.Le(x, x1), +lo: T.Le(ov, o1), +h: Ledger(m, ov, u, x, g)) -> Ledger(m, o1, u, x1, g):
  A.le_trans(u, Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, x), ov)), g), Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, x1), o1)), g), h, A.add_le_add_r(Nat.mul(m, Nat.add(Nat.mul(80n, x), ov)), Nat.mul(m, Nat.add(Nat.mul(80n, x1), o1)), g,
    mul_up(m, Nat.add(Nat.mul(80n, x), ov), Nat.add(Nat.mul(80n, x1), o1), @lin{{80*X0 + OV <= 80*X1 + O1 ;; X0: x ;; X1: x1 ;; O1: o1 ;; X0 <= X1 := le ;; OV <= O1 := lo}}@)))

def seen_most(+x: Nat, +h: Same(Nat.add(0n, x), 1n)) -> T.Le(x, 1n):
  same_l(Nat.add(0n, x), 1n, h)

def line_same(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +hh: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Same(Nat.add(Nat.add(stock(k), size(b)), hh), j):
  (a, +l1) = ln
  (b1, +l2) = l1
  (c, +l3) = l2
  (d1, +s) = l3
  s

def k_seen(d: Nat, +m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +le: T.Le(h, Nat.add(h1, 4n)), +a: T.Le(1n, d), +b: T.Le(d, 1n), +kk: K_k(m, l, h, g, n, 0n, d)) -> K_k(m, l, h1, g, n, 4n, 1n):
  match d:
    case 0n:
      is_clash(K_k(m, l, h1, g, n, 4n, 1n), a)
    case 1n:
      K_more_k(m, l, h, h1, g, n, 0n, 4n, 1n, @lin{{H + 0 <= H1 + 4 ;; H: h ;; H1: h1 ;; H <= H1 + 4 := le}}@, kk)
    case 2n+d:
      is_clash(K_k(m, l, h1, g, n, 4n, 1n), b)

# h: what the feeds left, in ticks of work: 80 j + c0 less the 80 h0 of the blast compound.
def store_ok(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Sk, +b: Pos, +n: Nat, +lo: U32, +e: Nat, +hh: Nat, +d: Nat, +c: Nat, +w: Nat, +h0: Nat, +c0: Nat, +o0: Nat, +ov: Nat, +w4: T.Le(w, 4n),
  +cr: T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, v), o))), +top: T.Le(g, Nat.mul(400n, m)), +hj: T.Le(Nat.add(h, Nat.mul(80n, h0)), Nat.add(Nat.mul(80n, j), c0)),
  +kp: Keep(h0, c0, o0, w, c, hh, ov), +sl: Slot(b, n, 0n, d), +ln: Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Store(m, l, p, o, v, g, k, b, lo, e, c):
  match sl:
    case Inl{{(a, +s)}}:
      (+fit, +l1) = ln
      (+hb, +l2) = l1
      (+he, +l3) = l2
      (+kk, +js) = l3
      (j1, +j2) = js
      (fit, (cr, (top, (hb, (ends_seen.of(d, b, lo, same_r(Nat.add(0n, d), 1n, s), he), k_seen(d, m, l, h, held_k(Nat.add(stock(k), size(b)), c), g, len_f(e, b),
        @lin{{H <= (80*N + C) + 4 ;; H: h ;; N: Nat.add(stock(k), size(b)) ;; C: c ;; C0: c0 ;; G0: o0 ;; O0: h0 ;; O1: hh ;; W: w ;; J: j ;; H + 80*O0 <= 80*J + C0 := hj ;; J <= N + O1 := j2 ;; (80*O1 + C0) + OV <= (W + C) + (80*O0 + G0) := same_r(Nat.add(Nat.add(w, c), Nat.add(Nat.mul(80n, h0), o0)), Nat.add(Nat.add(Nat.mul(80n, hh), c0), ov), keep_sum(h0, c0, o0, w, c, hh, ov, kp)) ;; G0 <= OV := keep_over(h0, c0, o0, w, c, hh, ov, kp) ;; W <= 4 := w4}}@,
        same_r(Nat.add(0n, d), 1n, s), seen_most(d, s), kk))))))
    case Inr{{(a, (+y, s))}}:
      (+fit, +l1) = ln
      (+hb, l2) = l1
      (fit, (cr, (top, (hb, (ends_nap(b, lo, y), Inl{{@lin{{GG + x1 <= 400*M1 + 8*LL ;; GG: g ;; M1: m ;; LL: l ;; x1: Nat.mul(l, Nat.add(len_f(e, b), 1n)) ;; x2: Nat.mul(l, 1n) ;; GG <= 400*M1 := top ;;
        x1 <= x2 := mul_up(l, Nat.add(len_f(e, b), 1n), 1n, @lin{{N + 1 <= 1 ;; N: len_f(e, b) ;; N <= 0 := len_nap(e, b, y)}}@) ;; x2 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))

# Little spore pods or pyratite is left: then nearly all that is owed is made.
def debt_low(+m: Nat, +ov: Nat, +u: Nat, +n: Nat, +hh: Nat, +j: Nat, +g: Nat, +c: Nat, +low: T.Le(n, 13n), +top: T.Le(g, Nat.mul(400n, m)), +c58: T.Le(c, 158n), +js: Same(Nat.add(n, hh), j), +led: Ledger(m, ov, u, j, g)) -> Owe(m, u, c, Nat.add(Nat.mul(80n, hh), Nat.add(1599n, ov))):
  (j1, +j2) = js
  @lin{{UU + mc <= y ;; UU: u ;; M1: m ;; GG: g ;; mc: Nat.mul(m, c) ;; y: Nat.mul(m, Nat.add(Nat.mul(80n, hh), Nat.add(1599n, ov))) ;; mj: Nat.mul(m, Nat.add(Nat.mul(80n, j), ov)) ;; mf: Nat.mul(m, 400n) ;; ma: Nat.mul(m, Nat.add(400n, c)) ;; me: Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, j), ov), Nat.add(400n, c))) ;;
    UU <= mj + GG := led ;; GG <= mf := A.le_trans(g, Nat.mul(400n, m), Nat.mul(m, 400n), top, same_l(Nat.mul(400n, m), Nat.mul(m, 400n), swap_mul(400n, m))) ;; mf + mc <= ma := same_r(Nat.mul(m, Nat.add(400n, c)), Nat.add(Nat.mul(m, 400n), Nat.mul(m, c)), split_mul(m, 400n, c)) ;;
    mj + ma <= me := same_r(Nat.mul(m, Nat.add(Nat.add(Nat.mul(80n, j), ov), Nat.add(400n, c))), Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, j), ov)), Nat.mul(m, Nat.add(400n, c))), split_mul(m, Nat.add(Nat.mul(80n, j), ov), Nat.add(400n, c))) ;;
    me <= y := mul_up(m, Nat.add(Nat.add(Nat.mul(80n, j), ov), Nat.add(400n, c)), Nat.add(Nat.mul(80n, hh), Nat.add(1599n, ov)), @lin{{(80*J + OV) + (400 + C) <= 80*HH + (1599 + OV) ;; J: j ;; C: c ;; HH: hh ;; N: n ;; J <= N + HH := j2 ;; N <= 13 := low ;; C <= 158 := c58}}@)}}@

def keep_sum(+h0: Nat, +c0: Nat, +o0: Nat, +w: Nat, +c: Nat, +hh: Nat, +ov: Nat, +kp: Keep(h0, c0, o0, w, c, hh, ov)) -> Same(Nat.add(Nat.add(w, c), Nat.add(Nat.mul(80n, h0), o0)), Nat.add(Nat.add(Nat.mul(80n, hh), c0), ov)):
  (+ks, kold) = kp
  ks

def keep_more(+h0: Nat, +c0: Nat, +o0: Nat, +w: Nat, +c: Nat, +hh: Nat, +ov: Nat, +kp: Keep(h0, c0, o0, w, c, hh, ov)) -> T.Le(h0, hh):
  (ks, +k2) = kp
  (+kold, kov) = k2
  kold

def keep_over(+h0: Nat, +c0: Nat, +o0: Nat, +w: Nat, +c: Nat, +hh: Nat, +ov: Nat, +kp: Keep(h0, c0, o0, w, c, hh, ov)) -> T.Le(o0, ov):
  (ks, +k2) = kp
  (kold, +kov) = k2
  kov

def debt_cold(+warm: Bool, +m: Nat, +ov: Nat, +u: Nat, +n: Nat, +hh: Nat, +j: Nat, +g: Nat, +c: Nat, +h0: Nat, +z: M.No(warm), +more: T.Le(h0, hh), +top: T.Le(g, Nat.mul(400n, m)), +c58: T.Le(c, 158n), +js: Same(Nat.add(n, hh), j), +led: Ledger(m, ov, u, j, g), cold: Either<&2, &2, M.Yes(warm), T.Le(j, Nat.add(h0, 13n))>) ->
    Owe(m, u, c, Nat.add(Nat.mul(80n, hh), Nat.add(1599n, ov))):
  match cold:
    case Inl{{+y}}:
      is_clash(Owe(m, u, c, Nat.add(Nat.mul(80n, hh), Nat.add(1599n, ov))), Equal.trans(Bool, False{{}}, warm, True{{}}, Equal.sym(Bool, warm, False{{}}, z), y))
    case Inr{{+y}}:
      debt_low(m, ov, u, n, hh, j, g, c, @lin{{N <= 13 ;; N: n ;; O0: h0 ;; O1: hh ;; J: j ;; N + O1 <= J := same_l(Nat.add(n, hh), j, js) ;; J <= O0 + 13 := y ;; O0 <= O1 := more}}@, top, c58, js, led)

def debt_ok(+warm: Bool, +m: Nat, +ov: Nat, +l: Nat, +u: Nat, +v0: Nat, +v1: Nat, +w: Nat, +nc: Nat, +ns: Nat, +mm: Nat, +x: Nat, +c: Nat, +h0: Nat, +c0: Nat, +o0_: Nat, +jc: Nat, +js: Nat, +gc: Nat, +gs: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +c58: T.Le(c, 158n),
  +o0: Same(Nat.add(0n, v0), 1n), +o1: Same(Nat.add(0n, v1), 1n), +kp: Keep(h0, c0, o0_, w, c, Nat.add(x, mm), ov), +old: Owe(m, u, c0, Nat.add(Nat.mul(80n, h0), Nat.add(1599n, o0_))), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, Nat.add(h0, 13n))>,
  +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +sc: Same(Nat.add(nc, Nat.add(x, mm)), jc), +ss: Same(Nat.add(ns, Nat.add(x, mm)), js), +la: Ledger(m, ov, Nat.add(l, u), jc, gc), +lb: Ledger(m, ov, Nat.add(l, u), js, gs),
  h: Lack(warm, m, Nat.add(l, u), ov, Nat.add(v0, v1), w, nc, ns, mm, x, c)) -> Debt(m, Nat.add(l, u), Nat.add(1599n, ov), mm, x, c):
  match h:
    case Inl{{+z}}:
      owe_add(m, l, u, c0, Nat.add(Nat.mul(80n, h0), Nat.add(1599n, o0_)), c, Nat.add(Nat.mul(80n, Nat.add(x, mm)), Nat.add(1599n, ov)), hl,
        @lin{{2 + (C + (80*O0 + (1599 + G0))) <= (80*O1 + (1599 + OV)) + C0 ;; C: c ;; C0: c0 ;; O0: h0 ;; O1: Nat.add(x, mm) ;; W: w ;; V0: v0 ;; V1: v1 ;; G0: o0_ ;; (W + C) + (80*O0 + G0) <= (80*O1 + C0) + OV := same_l(Nat.add(Nat.add(w, c), Nat.add(Nat.mul(80n, h0), o0_)), Nat.add(Nat.add(Nat.mul(80n, Nat.add(x, mm)), c0), ov), keep_sum(h0, c0, o0_, w, c, Nat.add(x, mm), ov, kp)) ;; V0 + V1 <= W := z ;; 1 <= 0 + V0 := same_r(Nat.add(0n, v0), 1n, o0) ;; 1 <= 0 + V1 := same_r(Nat.add(0n, v1), 1n, o1)}}@, old)
    case Inr{{Inl{{+z}}}}:
      debt_cold(warm, m, ov, Nat.add(l, u), nc, Nat.add(x, mm), jc, gc, c, h0, z, keep_more(h0, c0, o0_, w, c, Nat.add(x, mm), ov, kp), tc, c58, sc, la, cold)
    case Inr{{Inr{{Inl{{+z}}}}}}:
      debt_low(m, ov, Nat.add(l, u), nc, Nat.add(x, mm), jc, gc, c, z, tc, c58, sc, la)
    case Inr{{Inr{{Inr{{Inl{{+z}}}}}}}}:
      debt_low(m, ov, Nat.add(l, u), ns, Nat.add(x, mm), js, gs, c, z, ts, c58, ss, lb)
    case Inr{{Inr{{Inr{{Inr{{z}}}}}}}}:
      z

# The outlet belt at the end of a tick: it had its visit, or it sleeps empty.
def still(+b: Pos, +n: Nat, +lo: U32, +tt: Nat, +q: Nat, +k: Nat, +d: Nat, +far: Far_o(tt, b, lo), +sl: Slot(b, n, 0n, d), +reach: Reach(tt, d, q, k)) -> Sigma<&2, &2, Nat, +t1 => M.Both(Far_o(t1, b, lo), Reach(t1, 1n, q, k))>:
  match sl:
    case Inl{{(a, +s)}}:
      match reach:
        case Inl{{z}}:
          (tt, (far, Inl{{z}}))
        case Inr{{+z}}:
          (tt, (far, Inr{{@lin{{TT + 1 <= 17 + R ;; TT: tt ;; D: d ;; R: far_off(q, k) ;; TT + D <= 17 + R := z ;; 1 <= 0 + D := same_r(Nat.add(0n, d), 1n, s)}}@}}))
    case Inr{{(a, (+e, s))}}:
      (0n, (far_rest(tt, b, lo, e, far), Inl{{{{==}}}}))

def far_rest(+tt: Nat, +b: Pos, +lo: U32, +e: {{b == P0{{}} : Pos}}, +h: Far_o(tt, b, lo)) -> Far_o(0n, b, lo):
  (+u, +h1) = h
  (+hb, le) = h1
  %Equal.sym(Pos, b, P0{{}}, e) : Far_o(0n, _, lo)
  (0n, ((Unit{{}}, far_low(u, b, lo, e, hb)), {{==}}))

def due_seen(+v: Nat, +fire: Bool, +mi: Nat, +k: Nat, +s: Same(Nat.add(0n, v), 1n), h: Dues(fire, v, mi, k)) -> Due(fire, mi, k):
  match h:
    case Inl{{+z}}:
      is_clash(Due(fire, mi, k), A.le_trans(1n, v, 0n, same_r(Nat.add(0n, v), 1n, s), z))
    case Inr{{z}}:
      z

def Shut(+m: Nat, +ov: Nat, +u: Nat, +mm: Nat, +q1: Nat, +x: Nat, +t1: Nat) -> Data:
  Sigma<&2, &2, Nat, +k1 => M.Both(Reach(t1, 0n, q1, k1), M.Both(T.Le(k1, 8n), Room1(m, ov, u, mm, q1, k1, x)))>

def reach_next(+t1: Nat, +q: Nat, +k: Nat, +q1: Nat, +k1: Nat, +le: T.Le(far_off(q, k), 1n+far_off(q1, k1)), h: Reach(t1, 1n, q, k)) -> Reach(t1, 0n, q1, k1):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{@lin{{TT + 0 <= 17 + R1 ;; TT: t1 ;; R: far_off(q, k) ;; R1: far_off(q1, k1) ;; R <= 1 + R1 := le ;; TT + 1 <= 17 + R := a}}@}}

def room_next(+m: Nat, +ov: Nat, +u: Nat, +mm: Nat, +q: Nat, +k: Nat, +q1: Nat, +k1: Nat, +x: Nat, +le: T.Le(1n+far_off(q1, k1), far_off(q, k)), h: Room(m, u, ov, mm, q, k, x)) -> Room1(m, ov, u, mm, q1, k1, x):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{owe_to(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)), Nat.mul(2n, 1n+far_off(q1, k1)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)),
        @lin{{2*(1 + R1) + B <= B + 2*R ;; R: far_off(q, k) ;; R1: far_off(q1, k1) ;; B: Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)) ;; 1 + R1 <= R := le}}@, a)}}

# A tick with a push in vain makes one of the ticks that may.
def spent(k: Nat, +m: Nat, +ov: Nat, +u: Nat, +m1: Nat, +m2: Nat, +q: Nat, +q1: Nat, +x: Nat, +t1: Nat, +z: T.Le(q, 0n), +y: Same(q1, 4n), +k8: T.Le(k, 8n), +reach: Reach(t1, 1n, q, k), +room: Room(m, u, ov, Nat.add(m1, m2), q, k, x), a: Due(True{{}}, m1, k), b: Due(True{{}}, m2, k)) -> Shut(m, ov, u, Nat.add(m1, m2), q1, x, t1):
  match k:
    case 1n+(+k):
      (k, (reach_next(t1, q, 1n+k, q1, k, @lin{{Q + 5*(1 + KK) <= 1 + (Q1 + 5*KK) ;; Q: q ;; Q1: q1 ;; KK: k ;; Q <= 0 := z ;; 4 <= Q1 := same_r(q1, 4n, y)}}@, reach), (A.le_trans(k, 1n+k, 8n, A.le_succ(k), k8),
        room_next(m, ov, u, Nat.add(m1, m2), q, 1n+k, q1, k, x, @lin{{1 + (Q1 + 5*KK) <= Q + 5*(1 + KK) ;; Q: q ;; Q1: q1 ;; KK: k ;; Q1 <= 4 := same_l(q1, 4n, y)}}@, room))))
    case 0n:
      match a:
        case Inl{{+a}}:
          is_clash(Shut(m, ov, u, Nat.add(m1, m2), q1, x, t1), a)
        case Inr{{+a}}:
          match b:
            case Inl{{+b}}:
              is_clash(Shut(m, ov, u, Nat.add(m1, m2), q1, x, t1), b)
            case Inr{{+b}}:
              (0n, (reach_next(t1, q, 0n, q1, 0n, @lin{{Q + 5*0 <= 1 + (Q1 + 5*0) ;; Q: q ;; Q1: q1 ;; Q <= 0 := z}}@, reach), ({{==}}, Inl{{@lin{{M1 + M2 <= 0 ;; M1: m1 ;; M2: m2 ;; M1 <= 0 := a ;; M2 <= 0 := b}}@}})))

def due_true(+fire: Bool, +mi: Nat, +k: Nat, +y: M.Yes(fire), h: Due(fire, mi, k)) -> Due(True{{}}, mi, k):
  %y : Due(_, mi, k)
  h

def four_low(+c: Nat, +m: Nat, +ov: Nat, +u: Nat, +m1: Nat, +m2: Nat, +k: Nat, +x: Nat, +t1: Nat, +k8: T.Le(k, 8n), +reach: Reach(t1, 1n, until(B.later(c)), k), +room: Room(m, u, ov, Nat.add(m1, m2), until(B.later(c)), k, x), +d1: Due(True{{}}, m1, k), +d2: Due(True{{}}, m2, k), +y: M.Yes(fires(c)),
  +h: M.Both(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n))) -> Shut(m, ov, u, Nat.add(m1, m2), until(B.later(B.later(c))), x, t1):
  +z = {{M.fst(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n), h) : T.Le(until(B.later(c)), 0n)}}
  +lo4 = {{M.snd(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n), h) : T.Le(until(B.later(B.later(c))), 4n)}}
  +sm = {{(lo4, four_next(c, y)) : Same(until(B.later(B.later(c))), 4n)}}
  spent(k, m, ov, u, m1, m2, until(B.later(c)), until(B.later(B.later(c))), x, t1, z, sm, k8, reach, room, d1, d2)

def wait_on(+c: Nat, +m: Nat, +ov: Nat, +u: Nat, +mm: Nat, +k: Nat, +x: Nat, +t1: Nat, +k8: T.Le(k, 8n), +reach: Reach(t1, 1n, until(B.later(c)), k), +room: Room(m, u, ov, mm, until(B.later(c)), k, x), +h: Same(until(B.later(c)), 1n+until(B.later(B.later(c))))) ->
    Shut(m, ov, u, mm, until(B.later(B.later(c))), x, t1):
  +e1 = {{same_l(until(B.later(c)), 1n+until(B.later(B.later(c))), h) : T.Le(until(B.later(c)), 1n+until(B.later(B.later(c))))}}
  +e2 = {{same_r(until(B.later(c)), 1n+until(B.later(B.later(c))), h) : T.Le(1n+until(B.later(B.later(c))), until(B.later(c)))}}
  (k, (reach_next(t1, until(B.later(c)), k, until(B.later(B.later(c))), k, @lin{{Q + 5*KK <= 1 + (Q1 + 5*KK) ;; Q: until(B.later(c)) ;; Q1: until(B.later(B.later(c))) ;; KK: k ;; Q <= 1 + Q1 := e1}}@, reach), (k8,
    room_next(m, ov, u, mm, until(B.later(c)), k, until(B.later(B.later(c))), k, x, @lin{{1 + (Q1 + 5*KK) <= Q + 5*KK ;; Q: until(B.later(c)) ;; Q1: until(B.later(B.later(c))) ;; KK: k ;; 1 + Q1 <= Q := e2}}@, room))))

def shut_ok(+c: Nat, b: Beat(c), +m: Nat, +ov: Nat, +u: Nat, +m1: Nat, +m2: Nat, +k: Nat, +x: Nat, +t1: Nat, +k8: T.Le(k, 8n), +reach: Reach(t1, 1n, until(B.later(c)), k), +room: Room(m, u, ov, Nat.add(m1, m2), until(B.later(c)), k, x), +d1: Due(fires(c), m1, k), +d2: Due(fires(c), m2, k)) ->
    Shut(m, ov, u, Nat.add(m1, m2), until(B.later(B.later(c))), x, t1):
  match b:
    case Inl{{h}}:
      (+y, h1) = h
      four_low(c, m, ov, u, m1, m2, k, x, t1, k8, reach, room, due_true(fires(c), m1, k, y, d1), due_true(fires(c), m2, k, y, d2), y, h1)
    case Inr{{h}}:
      (y, h1) = h
      wait_on(c, m, ov, u, Nat.add(m1, m2), k, x, t1, k8, reach, room, h1)

def four_next(c: Nat, +y: M.Yes(fires(c))) -> T.Le(4n, until(B.later(B.later(c)))):
  match c:
'''+''.join(f"    case {i}n:\n      {'{==}' if (i+1)%5==0 else f'is_clash(T.Le(4n, until(B.later(B.later({i}n)))), y)'}\n" for i in range(19))+f'''    case 19n+(+c):
      {{==}}
''')
# settle
PSUB=dict(tk=TK,dm='Nat.add(l, dm)',q=QN)
PT2={k:v for k,v in PT.items() if k not in('tk','q')}
RE=dict(ga='Nat',da='Nat',ba='Bool',oa='Nat',gb='Nat',db='Nat',bb='Bool',ob='Nat',v1='Nat',v2='Nat',q1='Nat',q2='Nat',clock='Nat',warm='Bool',fault='Bool',wk='Nat')
SETB=', '.join(f'+{k}: {v}' for k,v in {**PT2,**RE}.items()); SETA=', '.join({**PT2,**RE})
PAx=', '.join(PSUB.get(k,k) for k in PT)
CR=lambda g,p,v,n,b,ow: f'T.Le(Nat.mul({g}, 1n+{p}), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+{p}, {v}), due_of({v}, {n}, {p}, {b}, {ow}))))'
DA='due_of(v1, ga, da, ba, oa)'; DB='due_of(v2, gb, db, bb, ob)'
FX=dict(hl=FACTS['hl'],tc=FACTS['tc'],ts=FACTS['ts'],
  fo='{fault == False{} : Bool}',cr1=CR('gc','da','v1','ga','ba','oa'),cr2=CR('gs','db','v2','gb','bb','ob'),ca=f'Calm(da, v1, {DA})',cb=f'Calm(db, v2, {DB})',
  hj1='T.Le(Nat.add(hc, Nat.mul(80n, h0)), Nat.add(Nat.mul(80n, jc), c0))',hj2='T.Le(Nat.add(hs, Nat.mul(80n, h0)), Nat.add(Nat.mul(80n, js), c0))',
  la='Ledger(m, ov0, Nat.add(l, dm), jc, gc)',lb='Ledger(m, ov0, Nat.add(l, dm), js, gs)',tot='Total(wk, c0, h0, ov0)',old='Owe(m, dm, c0, Nat.add(Nat.mul(80n, h0), Nat.add(1599n, ov0)))',cold='Either<&2, &2, M.Yes(warm), T.Le(jc, Nat.add(h0, 13n))>')
FXB=', '.join(f'+{k}: {v}' for k,v in FX.items()); FXA=', '.join(FX)
cx=lambda s: sub(s,**{'dm':'Nat.add(l, dm)','q':QN}).replace(WM,'warm').replace(FI,'fires(clock)')
TKD=lambda r,a='p01',b='p02': f'Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, {a}, {b}, {r})'
THR=lambda x: f'Through({PAx}, {x})'
AR="t, m, l"
lnA=f"m, l, hc, jc, gc, Sk{{a1, a2, f}}, bc, lc, ec, {H}, {D6}"; lnB=f"m, l, hs, js, gs, Sk{{s1, s2, h}}, bs, ls, es, {H}, {D7}"
W4=f"@lin{{W1 + W2 <= 4 ;; W1: w1 ;; W2: w2 ;; V0: {V0} ;; V1: {V1} ;; W1 <= 2*V0 := oven_most(t, p01, p1, c1, w1, {V0}, k_ov1) ;; W2 <= 2*V1 := oven_most(t, p02, p2, c2, w2, {V1}, k_ov2) ;; V0 <= 1 := seen_most({V0}, o0) ;; V1 <= 1 := seen_most({V1}, o1)}}@"
OC1=f'oven_clk(t, p01, p1, c1, w1, {V0}, k_ov1)'; OC2=f'oven_clk(t, p02, p2, c2, w2, {V1}, k_ov2)'
P(f'''
def settled({SETB}, {FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool, {FXB}, {GB}, {', '.join(f'+k_{c}: '+cx(C[c]) for c in CN)}, +od: Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{{}}),
  +o0: Same(Nat.add(0n, {V0}), 1n), +o1: Same(Nat.add(0n, {V1}), 1n), +o3: Slot(bo, no, 0n, {D3}), +o6: Slot(bc, nc, 0n, {D6}), +o7: Slot(bs, ns, 0n, {D7})) ->
    {TKD(f'mt3(St{{{Z}, done, Nil{{}}, sold, lost}}, v1, v2, q1, q2, B.later(clock), fault)')}:
  (+far, +i1) = k_sh
  (+reach, +i2) = i1
  (+k8, +i3) = i2
  (+room, debt) = i3
  +w4 = {{{W4} : T.Le({WW}, 4n)}}
  +c58 = {{@lin{{X + Y <= 158 ;; X: c1 ;; Y: c2 ;; X <= 79 := K.clk_le(t, c1, p1, {OC1}) ;; Y <= 79 := K.clk_le(t, c2, p2, {OC2})}}@ : T.Le({CC}, 158n)}}
  ended({SETA}, {FA}, done, sold, lost, {FXA}, {GA}, {OC1}, {OC2}, oven_last(t, p01, p1, c1, w1, {V0}, k_ov1), oven_last(t, p02, p2, c2, w2, {V1}, k_ov2), {', '.join('k_'+c for c in ('lc','ls','lk','d1','d2','kp','oo','nl'))}, od, o0, o1, o6, o7, w4, c58, k8, room, still(bo, no, lo, tt, {QN}, k, {D3}, far, o3, reach))
''')
EC=lambda *ks: ', '.join(f'+k_{c}: '+cx(C[c]) for c in ks)
P(f'''
def ended({SETB}, {FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool, {FXB}, {GB}, +cl1: K.Clk(t, c1, p1), +cl2: K.Clk(t, c2, p2), +dd1: Did(t, w1, p01, p1), +dd2: Did(t, w2, p02, p2), {EC('lc','ls','lk','d1','d2','kp','oo','nl')}, +od: Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{{}}),
  +o0: Same(Nat.add(0n, {V0}), 1n), +o1: Same(Nat.add(0n, {V1}), 1n), +o6: Slot(bc, nc, 0n, {D6}), +o7: Slot(bs, ns, 0n, {D7}), +w4: T.Le({WW}, 4n), +c58: T.Le({CC}, 158n), +k8: T.Le(k, 8n), +room: Room(m, Nat.add(l, dm), ov, {MM}, {QN}, k, {X}),
  +st: Sigma<&2, &2, Nat, +t1_ => M.Both(Far_o(t1_, bo, lo), Reach(t1_, 1n, {QN}, k))>) ->
    {TKD(f'mt3(St{{{Z}, done, Nil{{}}, sold, lost}}, v1, v2, q1, q2, B.later(clock), fault)')}:
  (+tx, +z1) = st
  (+far, +reach) = z1
  ending({SETA}, {FA}, done, sold, lost, {FXA}, {GA}, cl1, cl2, dd1, dd2, {', '.join('k_'+c for c in ('lc','ls','lk','kp','oo','nl'))}, od, o0, o1, o6, o7, w4, c58, tx, far,
    shut_ok(clock, beat(clock), m, ov, Nat.add(l, dm), m1, m2, k, {X}, tx, k8, reach, room, due_seen({V0}, fires(clock), m1, k, o0, k_d1), due_seen({V1}, fires(clock), m2, k, o1, k_d2)))
''')
res=dict(ck1='cl1',ck2='cl2',ca='ca',cb='cb',
  sc=f"store_ok(m, l, da, {DA}, v1, hc, jc, gc, Sk{{a1, a2, f}}, bc, nc, lc, ec, {H}, {D6}, {CC}, {WW}, h0, c0, ov0, ov, w4, cr1, tc, hj1, k_kp, o6, k_lc)",
  ss=f"store_ok(m, l, db, {DB}, v2, hs, js, gs, Sk{{s1, s2, h}}, bs, ns, ls, es, {H}, {D7}, {CC}, {WW}, h0, c0, ov0, ov, w4, cr2, ts, hj2, k_kp, o7, k_ls)",
  la=f"ledger_on(m, ov0, ov, Nat.add(l, dm), jc, Nat.add({NC}, {H}), gc, same_r(Nat.add({NC}, {H}), jc, sa), kv, la)",lb=f"ledger_on(m, ov0, ov, Nat.add(l, dm), js, Nat.add({NS}, {H}), gs, same_r(Nat.add({NS}, {H}), js, sb), kv, lb)",
  cold='Inl{{==}}',far='far',reach='rx',k8='kx8',room='rm',
  debt=f"debt_ok(warm, m, ov, l, dm, {V0}, {V1}, {WW}, {NC}, {NS}, {MM}, {X}, {CC}, h0, c0, ov0, jc, js, gc, gs, hl, c58, o0, o1, k_kp, old, cold, tc, ts, sa, sb, la2, lb2, k_lk)",
  oo='k_oo',tot=f'total_on(wk, {WW}, {CC}, c0, h0, {H}, ov0, ov, keep_sum(h0, c0, ov0, {WW}, {CC}, {H}, ov, k_kp), tot)',
  fo='or_no(fault, lost, fo, k_nl)',od='ord_over(bo, no, bc, nc, bs, ns, done, od)')
P(f'''
def ending({SETB}, {FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool, {FXB}, {GB}, +cl1: K.Clk(t, c1, p1), +cl2: K.Clk(t, c2, p2), +dd1: Did(t, w1, p01, p1), +dd2: Did(t, w2, p02, p2), {EC('lc','ls','lk','kp','oo','nl')}, +od: Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{{}}),
  +o0: Same(Nat.add(0n, {V0}), 1n), +o1: Same(Nat.add(0n, {V1}), 1n), +o6: Slot(bc, nc, 0n, {D6}), +o7: Slot(bs, ns, 0n, {D7}), +w4: T.Le({WW}, 4n), +c58: T.Le({CC}, 158n), +tx: Nat, +far: Far_o(tx, bo, lo), +sh: Shut(m, ov, Nat.add(l, dm), {MM}, until(B.later(B.later(clock))), {X}, tx)) ->
    {TKD(f'mt3(St{{{Z}, done, Nil{{}}, sold, lost}}, v1, v2, q1, q2, B.later(clock), fault)')}:
  (+kx, +z1) = sh
  (+rx, +z2) = z1
  (+kx8, +rm) = z2
  +sa = {{line_same({lnA}, k_lc) : Same(Nat.add({NC}, {H}), jc)}}
  +sb = {{line_same({lnB}, k_ls) : Same(Nat.add({NS}, {H}), js)}}
  +kv = {{keep_over(h0, c0, ov0, {WW}, {CC}, {H}, ov, k_kp) : T.Le(ov0, ov)}}
  +la2 = {{ledger_on(m, ov0, ov, Nat.add(l, dm), jc, jc, gc, A.le_refl(jc), kv, la) : Ledger(m, ov, Nat.add(l, dm), jc, gc)}}
  +lb2 = {{ledger_on(m, ov0, ov, Nat.add(l, dm), js, js, gs, A.le_refl(js), kv, lb) : Ledger(m, ov, Nat.add(l, dm), js, gs)}}
  {tup(['c1','c2','tx','kx','ec','es','gc','gs','ov','w1','w2','(dd1, dd2)']+[tup([res[k] for k in STATE])])}

def settle_ok(st: St, {SETB}, {FXB}, +hy: {THR('st')}) -> {TKD('mt3(st, v1, v2, q1, q2, B.later(clock), fault)')}:
  match st:
    case St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
{destr(ind='      ')}      (+o0, +r_1) = od
      (+o1, +r_2) = r_1
      (+o3, +r_3) = r_2
      (+o6, +r_4) = r_3
      (+o7, r_5) = r_4
      settled({SETA}, {FA}, done, sold, lost, {FXA}, {GA}, {', '.join('k_'+c for c in CN)}, od, o0, o1, o3, o6, o7)
    case St{{z, done, Con{{i, r}}, sold, lost}}:
      is_clash({TKD('mt3(St{z, done, Con{i, r}, sold, lost}, v1, v2, q1, q2, B.later(clock), fault)')}, hy)
''')
# start of a tick
J1=f'Nat.add({NC}, {H0})'; J2=f'Nat.add({NS}, {H0})'; HC_=f'held_k({NC}, {CC})'; HS_=f'held_k({NS}, {CC})'
OTHD=dict(ck1=STATE['ck1'],ck2=STATE['ck2'],fic='Fits(Sk{a1, a2, f})',fis='Fits(Sk{s1, s2, h})',cold=STATE['cold'],far=STATE['far'],reach=STATE['reach'],k8=STATE['k8'],room=STATE['room'],debt=STATE['debt'],oo=STATE['oo'],tot=STATE['tot'],fo=STATE['fo'])
OTHB=', '.join(f'+{k}: {v}' for k,v in OTHD.items()); OTHA=', '.join(OTHD)
CLK='+clock: Nat, +warm: Bool, +fault: Bool'
HLB='+hl: T.Le(l, Nat.mul(2n, m)), +e1: Bool, +e2: Bool'
FD1=dict(ec='Nat',gc='Nat',cr1=CR('gc','da','v1','ga','ba','oa'),hbc='Belt_f(ec, bc, lc)',tc=FACTS['tc'],kc_=f'K_k(m, l, {HC_}, gc, len_f(ec, bc), 0n, 0n)',la=f'Ledger(m, ov, Nat.add(l, dm), {J1}, gc)',ca=f'Calm(da, v1, {DA})')
FD1B=', '.join(f'+{k}: {v}' for k,v in FD1.items()); FD1A=', '.join(FD1)
G0='+c1: Nat, +c2: Nat, +tt: Nat, +k: Nat, +ov: Nat'; G0A='c1, c2, tt, k, ov'
startc=dict(ov1='(ck1, ({==}, (Inr{{==}}, Inl{({==}, {==})})))',ov2='(ck2, ({==}, (Inr{{==}}, Inl{({==}, {==})})))',oo='oo',lc=f'(fic, (hbc, (Inl{{{{==}}}}, (kc_, (A.le_refl({J1}), A.le_refl({J1}))))))',ls=f'(fis, (hbs, (Inl{{{{==}}}}, (ks_, (A.le_refl({J2}), A.le_refl({J2}))))))',lk='Inl{{==}}',
  sh=f'(far, (reach, (k8, (room_start(m, ov, l, dm, {MM}, {QN}, k, {X0}, hl, room), debt_start(m, ov, l, dm, {MM}, {X0}, {CC}, hl, debt)))))',d1='Inl{{==}}',d2='Inl{{==}}',
  kp=f'((@lin{{(0 + C) + (80*HH + OV) <= (80*HH + C) + OV ;; C: {CC} ;; HH: {H0}}}@, @lin{{(80*HH + C) + OV <= (0 + C) + (80*HH + OV) ;; C: {CC} ;; HH: {H0}}}@), (A.le_refl({H0}), A.le_refl(ov)))',nl='{==}')
start=tup(['c1','c2','0n','0n','tt','k','ec','es','ov']+[startc[c] for c in CN]+['od'])
pv=dict(PSUB,jc=J1,js=J2,hc=HC_,hs=HS_,h0=H0,c0=CC,ov0='ov',p01='p1',p02='p2')
PAs=', '.join(pv.get(k,k) for k in PT)
sv=dict(jc=J1,js=J2,hc=HC_,hs=HS_,h0=H0,c0=CC,ov0='ov',p01='p1',p02='p2')
SETAs=', '.join(sv.get(k,k) for k in {**PT2,**RE})
jeq=lambda N: f'@lin{{80*(N + HH) <= (80*N + C) + 80*HH ;; N: {N} ;; HH: {H0} ;; C: {CC}}}@'
heq=lambda N: f'@lin{{(80*N + C) + 80*HH <= 80*(N + HH) + C ;; N: {N} ;; HH: {H0} ;; C: {CC}}}@'
fxs=dict(cold=f'cold_start(warm, Nat.add(a1, a2), size(bc), {H0}, size_most(bc), cold)',hj1=heq(NC),hj2=heq(NS),old='debt')
FXAs=', '.join(fxs.get(k,k) for k in FX)
MT2A=lambda f2: f'mt2({f2}, v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, {TK}, B.later(clock), fault)'
MT1A=lambda f1: f'mt1({f1}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, rb(bb), v2, {TK}, B.later(clock), fault)'
FED=lambda x,a,b,lo,n0,g0,n,p,bit,ow,f_: f'Fed_k(m, l, 1n+{p}, Nat.add({a}, {b}), {CC}, {lo}, stock_k(m, {n0}, {CC}, {g0}), scaled({n}, {p}, {bit}, {ow}, {f_}))'
P(f'''
# ---- The start of a tick ----

def cold_start(+warm: Bool, +a: Nat, +n: Nat, +hh: Nat, +n3: T.Le(n, 3n), h: Either<&2, &2, M.Yes(warm), T.Le(a, 0n)>) -> Either<&2, &2, M.Yes(warm), T.Le(Nat.add(Nat.add(a, n), hh), Nat.add(hh, 13n))>:
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+z}}:
      Inr{{@lin{{(AA + N) + HH <= HH + 13 ;; AA: a ;; N: n ;; HH: hh ;; AA <= 0 := z ;; N <= 3 := n3}}@}}

# One item or none in a tick.
def rb(b: Bool) -> R.Rate:
  R.Rate{{M.ones(b), 0n}}

# ns0, gs0: items of the pyratite line and its credit before the feed.
def tick2_ok(f2: Fd, {EB}, {HLB}, {FBn('bs','ns')}, +v1: Nat, +q1: Nat, {CLK}, {G0}, {OTHB}, {FD1B}, +ns0: Nat, +gs0: Nat, +old: Ledger(m, ov, dm, Nat.add(ns0, {H0}), gs0), +ok: T.Le(due_of(lev(f2), gb, db, bb, ob), db),
  +hs_: {FED('s','s1','s2','ls','ns0','gs0','gb','db','bb','ob','f2')}, +os: Fedo7(bo, no, bc, nc, f2)) -> {TKD(MT2A('f2'),'p1','p2')}:
  match f2:
    case Fd{{+v2, +q2, +bs, +ns, +todo}}:
      (+gs, +x1) = hs_
      (+es, +x2) = x1
      (+cr2, +x3) = x2
      (+hbs, +x4) = x3
      (+ts, +x5) = x4
      (+ks_, +kps) = x5
      +od = {{os : Ord(44n, bo, no, bc, nc, bs, ns, Nil{{}}, todo)}}
      +lb = {{ledger_fed(m, ov, l, dm, ns0, {NS}, {H0}, {CC}, gs0, gs, hl, old, debt, kps) : Ledger(m, ov, Nat.add(l, dm), {J2}, gs)}}
      +cb = {{calm_on(Nat.is_le(5n, v2), gb, db, bb, ob, v2, {{==}}, ok) : Calm(db, v2, {DB})}}
      settle_ok(mrun(44n, K.gain_of(t), K.full_of(t), e1, e2, {TK}, St{{{Z}, Nil{{}}, todo, 0n, False{{}}}}), {SETAs}, {FXAs},
        run_ok(44n, {PAs}, hl, until_low(B.later(clock)), fires_zero(clock), tc, ts, {jeq(NC)}, {jeq(NS)}, e1, e2, St{{{Z}, Nil{{}}, todo, 0n, False{{}}}}, {start}))

def lev_f1(+bc: Pos, +nc: Nat, +lc: U32, +v1: Nat, +ba: Bool, +order: +List<Nat>) -> Nat:
  lev(mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order))

def tick1_ok(f1: Fd, {EB}, {HLB}, {FBn('bc','nc')}, +v2: Nat, {CLK}, {G0}, {OTHB}, +nc0: Nat, +gc0: Nat, +old: Ledger(m, ov, dm, Nat.add(nc0, {H0}), gc0), +ok1: T.Le(due_of(lev(f1), ga, da, ba, oa), da),
  +hc_: {FED('c','a1','a2','lc','nc0','gc0','ga','da','ba','oa','f1')}, +oc: Fedo6(bo, no, bs, ns, f1),
  +gs: Nat, +es: Nat, +cb0: {STATE['cb']}, +ss: {STATE['ss']}, +lb0: {STATE['lb']}, +hn: T.Le(gb, db), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)),
  ok2: All2(f1, gb, db, bb, ob, v2, bs, ls, ns)) -> {TKD(MT1A('f1'),'p1','p2')}:
  match f1:
    case Fd{{+v1, +q1, +bc, +nc, +todo}}:
      (+gc, +x1) = hc_
      (+ec, +x2) = x1
      (+cr1, +x3) = x2
      (+hbc, +x4) = x3
      (+tc, +x5) = x4
      (+kc_, +kpc) = x5
      (sf, +y1) = ss
      (+cr, +y2) = y1
      (+top, +y3) = y2
      (+hbs, +y4) = y3
      (+he, +ks_) = y4
      +od = {{oc : Ord(44n, bo, no, bc, nc, bs, ns, Nil{{}}, todo)}}
      +la = {{ledger_fed(m, ov, l, dm, nc0, {NC}, {H0}, {CC}, gc0, gc, hl, old, debt, kpc) : Ledger(m, ov, Nat.add(l, dm), {J1}, gc)}}
      +ca = {{calm_on(Nat.is_le(5n, v1), ga, da, ba, oa, v1, {{==}}, ok1) : Calm(da, v1, {DA})}}
      +ok3 = {{ok2 : T.Le(due_of(lev(mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo)), gb, db, bb, ob), db)}}
      tick2_ok(mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo), {EA}, hl, e1, e2, {FAn('bs','ns')}, v1, q1, clock, warm, fault, {G0A}, {OTHA}, {FD1A}, {NS}, gs, lb0, ok3,
        feed_any(m, l, gb, db, bb, ob, v2, Nat.add(s1, s2), {CC}, ls, 7n, bs, ns, todo, gs, es, hn, cb0, hl, ok3, use2, cr, hbs, he, top, ks_, pick(bb, gb, db, ob, v2)),
        fedo7_ok(bo, no, bc, nc, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo, od))

# What the pyratite inlet owes after its feed, less than an item. The feed comes after the spore pods'.
def All2(f1: Fd, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v2: Nat, +bs: Pos, +ls: U32, +ns: Nat) -> Data:
  match f1:
    case Fd{{v1, q1, bc, nc, +todo}}:
      T.Le(due_of(lev(mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo)), gb, db, bb, ob), db)

# A tick keeps the state, whatever comes, in any order of the mixers' neighbours and both timings.
def tick_ok({EB}, {HLB}, +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)), {FB}, +order: +List<Nat>, +v1: Nat, +v2: Nat, {CLK}, {GHB},
  +ok1: T.Le(due_of(lev(mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order)), ga, da, ba, oa), da), +ok2: All2(mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order), gb, db, bb, ob, v2, bs, ls, ns),
  +hy: State({SA}, {GHA}, {UX})) -> {TKD(f'mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), {UX})','p1','p2')}:
''')
d='';cur='hy';ks=list(STATE)
for i,kk in enumerate(ks[:-1]):
    nxt=ks[-1] if i==len(ks)-2 else f'i{i}'
    nm=kk if kk!='od' else kk
    d+=f'  (+{kk}, +{nxt}) = {cur}\n'; cur=nxt
P(d+f'''  tick0_ok({EA}, hl, e1, e2, hn1, hn2, use1, use2, {FA}, order, v1, v2, clock, warm, fault, {GHA}, ok1, ok2, {', '.join(ks)})

def tick0_ok({EB}, {HLB}, +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)), {FB}, +order: +List<Nat>, +v1: Nat, +v2: Nat, {CLK}, {GHB},
  +ok1: T.Le(due_of(lev(mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order)), ga, da, ba, oa), da), +ok2: All2(mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order), gb, db, bb, ob, v2, bs, ls, ns),
  {', '.join(f'+{k}: {v}' for k,v in STATE.items())}) -> {TKD(f'mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), {UX})','p1','p2')}:
  (+fic, +y1) = sc
  (+cr, +y2) = y1
  (+top, +y3) = y2
  (+hbc, +y4) = y3
  (+he, +kc_) = y4
  (+fis, sz) = ss
  tick1_ok(mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order), {EA}, hl, e1, e2, {FAn('bc','nc')}, v2, clock, warm, fault, {G0A}, {OTHA}, {NC}, gc, la, ok1,
    feed_any(m, l, ga, da, ba, oa, v1, Nat.add(a1, a2), {CC}, lc, 6n, bc, nc, order, gc, ec, hn1, ca, hl, ok1, use1, cr, hbc, he, top, kc_, pick(ba, ga, da, oa, v1)),
    fedo6_ok(bo, no, bs, ns, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order, od), gs, es, cb, ss, lb, hn2, use2, ok2)
''')
txt='\n'.join(o).replace('ob, s0, mtick','ob, s0, mtick')
txt=re.sub(r'(hy: State\(.*\)\) -> .*:\n)\n+(  \(\+ck1)',r'\1\2',txt)
NOTE='''# From tick to tick in the 2x6 with two mixers, for any arrivals of spore pods and pyratite that keep
# the guarantee: tick_ok. What the mixers owe is made, or held as items, but for a constant.
# Written by explore/blast/two/tick.py.'''
if __name__=='__main__':
    write('BlastPairTick',NOTE,[('Lp','BlastPairLoop'),('Fe','BlastPairFeed'),('Ov1','BlastPairOven'),('Ln','BlastPairLine'),('Pair','BlastPair'),('Two','TwoRuns')],txt,[('K','BlastClock')])
