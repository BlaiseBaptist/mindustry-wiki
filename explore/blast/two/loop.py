#!/usr/bin/env python3
"""Writes model/BlastPairLoop.bend: what holds after each update of a tick in the 2x6 with two mixers."""
import re
from parts import write
def tot(k,x): return f'total({k}n, {x})'
Z='Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}'
ZP='Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}'
def sub(s,**kw):
    for k,v in kw.items(): s=re.sub(r'(?<![\w])%s(?![\w])'%k, lambda _:v, s)
    return s
def z(**kw): return sub(Z,**kw)
FT=dict(a1='Nat',a2='Nat',f='Bool',s1='Nat',s2='Nat',h='Bool',m1='Nat',p1='U32',t1='Nat',m2='Nat',p2='U32',t2='Nat',bo='Pos',lo='U32',no='Nat',bc='Pos',lc='U32',nc='Nat',bs='Pos',ls='U32',ns='Nat',n8='Nat',n9='Nat')
FN=list(FT); FB=', '.join(f'+{k}: {v}' for k,v in FT.items()); FA=', '.join(FN)
FBn=lambda *sk: ', '.join(f'+{k}: {v}' for k,v in FT.items() if k not in sk); FAn=lambda *sk: ', '.join(k for k in FN if k not in sk)
PT=dict(tk='B.Tick',t='M.Timing',m='Nat',l='Nat',dm='Nat',q='Nat',jc='Nat',js='Nat',hc='Nat',hs='Nat',gc='Nat',gs='Nat',s0='Nat',h0='Nat',c0='Nat',ov0='Nat',p01='U32',p02='U32')
PB=', '.join(f'+{k}: {v}' for k,v in PT.items()); PA=', '.join(PT)
FACTS=dict(hl='T.Le(l, Nat.mul(2n, m))',q4='T.Le(q, 4n)',q0='Zero(B.fire_of(tk), q)',tc='T.Le(gc, Nat.mul(400n, m))',ts='T.Le(gs, Nat.mul(400n, m))',
  uc='T.Le(Nat.mul(80n, jc), Nat.add(hc, Nat.mul(80n, h0)))',us='T.Le(Nat.mul(80n, js), Nat.add(hs, Nat.mul(80n, h0)))')
FACT=', '.join(f'+{k}: {v}' for k,v in FACTS.items()); FACTA=', '.join(FACTS)
GT=dict(c1='Nat',c2='Nat',w1='Nat',w2='Nat',tt='Nat',k='Nat',ec='Nat',es='Nat',ov='Nat'); GB=', '.join(f'+{k}: {v}' for k,v in GT.items()); GA=', '.join(GT)
V0,V1,D3,D6,D7=[tot(k,'done') for k in (0,1,3,6,7)]
NC='Nat.add(Nat.add(a1, a2), size(bc))'; NS='Nat.add(Nat.add(s1, s2), size(bs))'
WM='B.warm_of(tk)'; FI='B.fire_of(tk)'
CC='Nat.add(c1, c2)'; WW='Nat.add(w1, w2)'; MM='Nat.add(m1, m2)'; VV=f'Nat.add({V0}, {V1})'
S='Nat.add(sold, s0)'; X=f'Nat.add({S}, size(bo))'; H=f'Nat.add({X}, {MM})'
C={ 'ov1':f'Oven(t, p01, p1, c1, w1, {V0})','ov2':f'Oven(t, p02, p2, c2, w2, {V1})',
 'lc':f'Line(m, l, hc, jc, gc, Sk{{a1, a2, f}}, bc, lc, ec, {H}, {D6})',
 'ls':f'Line(m, l, hs, js, gs, Sk{{s1, s2, h}}, bs, ls, es, {H}, {D7})',
 'lk':f'Lack({WM}, m, dm, ov, {VV}, {WW}, {NC}, {NS}, {MM}, {X}, {CC})',
 'sh':f'Shop(m, dm, ov, q, k, {D3}, tt, {MM}, {CC}, {S}, bo, lo)',
 'd1':f'Dues({FI}, {V0}, m1, k)','d2':f'Dues({FI}, {V1}, m2, k)',
 'kp':f'Keep(h0, c0, ov0, {WW}, {CC}, {H}, ov)',
 'oo':'K.Over_ok(t, ov)',
 'nl':'{lost == False{} : Bool}'}
CN=list(C); ORD='Ord(U_, bo, no, bc, nc, bs, ns, done, TODO_)'
def nest(xs): return xs[0] if len(xs)==1 else f'M.Both({xs[0]}, {nest(xs[1:])})'
def tup(xs): return xs[0] if len(xs)==1 else f'({xs[0]}, {tup(xs[1:])})'
body=nest(list(C.values())+[ORD.replace('U_','u').replace('TODO_','todo')])
sig=body
for g in reversed(list(GT)): sig=f'Sigma<&2, &2, Nat, +{g} => {sig}>'
o=[]
def P(s): o.append(s)
P(f'''
# ---- One supply line in a tick ----
#
# h: what was held for the mixers when the feeds were done, in ticks of work, with their credit g.
# j: items of the line in the print then, and all the blast compound so far; hh: the blast compound so far.
def Line(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +hh: Nat, +d: Nat) -> Data:
  M.Both(Fits(k), M.Both(Belt_f(e, b, lo), M.Both(Ended(d, b, lo), M.Both(K_k(m, l, h, g, len_f(e, b), 0n, d), Same(Nat.add(Nat.add(stock(k), size(b)), hh), j)))))

def same_go(+a: Nat, +b: Nat, +c: Nat, +j: Nat, +e: Same(b, a), +h: Same(Nat.add(a, c), j)) -> Same(Nat.add(b, c), j):
  (+e1, +e2) = e
  (+h1, +h2) = h
  (@lin{{B + C <= J ;; A: a ;; B: b ;; C: c ;; J: j ;; B <= A := e1 ;; A + C <= J := h1}}@, @lin{{J <= B + C ;; A: a ;; B: b ;; C: c ;; J: j ;; A <= B := e2 ;; J <= A + C := h2}}@)

def Lined(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +hh: Nat, +d: Nat, +s: Nat, o: Out) -> Data:
  match o:
    case Out{{+k1, +b1, +lo1}}:
      Sigma<&2, &2, Nat, +e1 => M.Both(Same(Nat.add(stock(k1), size(b1)), s), Line(m, l, h, j, g, k1, b1, lo1, e1, hh, 1n+d))>

def line_went(o: Out, d: Nat, +m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +h0: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +hh: Nat, +first: T.Le(d, 0n), +hl: T.Le(l, Nat.mul(2n, m)), +top: T.Le(g, Nat.mul(400n, m)),
  +up: T.Le(Nat.mul(80n, j), Nat.add(h, Nat.mul(80n, h0))), +old: T.Le(h0, hh), +went: Went(Nat.add(stock(k), size(b)), len_f(e, b), o), +ln: Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Lined(m, l, h, j, g, hh, d, Nat.add(stock(k), size(b)), o):
  match o d went:
    case Out{{+k1, +b1, +lo1}} 1n+(+d) went:
      is_clash(Lined(m, l, h, j, g, hh, 1n+d, Nat.add(stock(k), size(b)), Out{{k1, b1, lo1}}), first)
    case Out{{+k1, +b1, +lo1}} 0n Inl{{(+fit, (+sm, (+e1, (+hb, (+en, +le)))))}}:
      (f0, +l1) = ln
      (hb0, +l2) = l1
      (he0, +l3) = l2
      (+kk, +js) = l3
      (e1, (sm, (fit, (hb, (Inr{{en}}, (K_near_k(m, l, h, h, g, len_f(e, b), len_f(e1, b1), 0n, A.le_refl(h), le, top, kk),
        same_go(Nat.add(stock(k), size(b)), Nat.add(stock(k1), size(b1)), hh, j, sm, js)))))))
    case Out{{Sk{{+x1, +y1, +f1}}, +b1, +lo1}} 0n Inr{{((+jx, +jy), (+fit, (+sm, (+e1, (+hb, (+en, +le))))))}}:
      (f0, +l1) = ln
      (hb0, +l2) = l1
      (he0, +l3) = l2
      (kk, +js) = l3
      +sj = {{same_go(Nat.add(stock(k), size(b)), Nat.add(Nat.add(x1, y1), size(b1)), hh, j, sm, js) : Same(Nat.add(Nat.add(Nat.add(x1, y1), size(b1)), hh), j)}}
      (e1, (sm, (fit, (hb, (Inr{{en}}, (K_jam_k(m, l, h, g, len_f(e1, b1), 0n, hl, full_held(x1, y1, size(b1), hh, j, h, h0, jx, jy, same_l(Nat.add(Nat.add(Nat.add(x1, y1), size(b1)), hh), j, sj), up, old), le), sj))))))

# Both mixers are full of it: they were when the tick began.
def full_held(+x: Nat, +y: Nat, +n: Nat, +hh: Nat, +j: Nat, +h: Nat, +h0: Nat, +jx: T.Le(10n, x), +jy: T.Le(10n, y), +js: T.Le(Nat.add(Nat.add(Nat.add(x, y), n), hh), j), +up: T.Le(Nat.mul(80n, j), Nat.add(h, Nat.mul(80n, h0))), +old: T.Le(h0, hh)) -> T.Le(1600n, h):
  +a = {{@lin{{20 + H0 <= J ;; XX: x ;; Y: y ;; N: n ;; HH: hh ;; J: j ;; H0: h0 ;; 10 <= XX := jx ;; 10 <= Y := jy ;; ((XX + Y) + N) + HH <= J := js ;; H0 <= HH := old}}@ : T.Le(Nat.add(20n, h0), j)}}
  +b = {{mul_up(80n, Nat.add(20n, h0), j, a) : T.Le(Nat.mul(80n, Nat.add(20n, h0)), Nat.mul(80n, j))}}
  @lin{{1600 <= H ;; H: h ;; H0: h0 ;; Q: Nat.mul(80n, j) ;; 80*(20 + H0) <= Q := b ;; Q <= H + 80*H0 := up}}@

# The belt is empty.
def line_empty(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Sk, +lo: U32, +e: Nat, +hh: Nat, +d: Nat, +d1: Nat, +one_: T.Le(d1, 1n), +top: T.Le(g, Nat.mul(400n, m)), +ln: Line(m, l, h, j, g, k, P0{{}}, lo, e, hh, d)) ->
    Line(m, l, h, j, g, k, P0{{}}, M.one(), 0n, hh, d1):
  (+fit, +l1) = ln
  (hb0, +l2) = l1
  (he0, +l3) = l2
  (kk, +js) = l3
  (fit, ((Unit{{}}, (low_one(), Unit{{}})), (Inr{{Unit{{}}}}, (Inl{{@lin{{GG + x1 <= 400*M1 + 8*LL ;; GG: g ;; M1: m ;; LL: l ;; x1: Nat.mul(l, Nat.add(0n, d1)) ;; x2: Nat.mul(l, 1n) ;; GG <= 400*M1 := top ;;
    x1 <= x2 := mul_up(l, Nat.add(0n, d1), 1n, one_) ;; x2 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}}, js))))

# Kilns used r items for as much blast compound; or nothing changed.
def line_bake(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Sk, +k1: Sk, +b: Pos, +lo: U32, +e: Nat, +hh: Nat, +h1: Nat, +d: Nat, +fit: Fits(k1), +sm: Same(Nat.add(stock(k1), h1), Nat.add(stock(k), hh)),
  +ln: Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Line(m, l, h, j, g, k1, b, lo, e, h1, d):
  (+x1, +x2) = sm
  (fit0, +l1) = ln
  (+hb, +l2) = l1
  (+he, +l3) = l2
  (+kk, +js) = l3
  (+j1, +j2) = js
  (fit, (hb, (he, (kk, (@lin{{(S1 + N) + H1 <= J ;; S0: stock(k) ;; S1: stock(k1) ;; N: size(b) ;; H0: hh ;; H1: h1 ;; J: j ;; S1 + H1 <= S0 + H0 := x1 ;; (S0 + N) + H0 <= J := j1}}@,
    @lin{{J <= (S1 + N) + H1 ;; S0: stock(k) ;; S1: stock(k1) ;; N: size(b) ;; H0: hh ;; H1: h1 ;; J: j ;; S0 + H0 <= S1 + H1 := x2 ;; J <= (S0 + N) + H0 := j2}}@)))))

def line_fits(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +hh: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Fits(k):
  (+a, b1) = ln
  a

def line_belt(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +hh: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Belt_f(e, b, lo):
  (a, +b1) = ln
  (+b2, b3) = b1
  b2

# ---- The mixers' ledger in a tick ----

# The mixer was updated v times, and did w ticks of work. p0: its progress when the tick began.
def Oven(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat) -> Data:
  M.Both(K.Clk(t, c, p), M.Both(T.Le(w, Nat.mul(2n, v)), M.Both(Either<&2, &2, T.Le(1n, v), {{p == p0 : U32}}>, Did(t, w, p0, p))))

def oven_clk(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> K.Clk(t, c, p):
  (+a, b) = h
  a

def oven_none(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +v0: T.Le(v, 0n), +h: Oven(t, p0, p, c, w, v)) -> T.Le(w, 0n):
  (a, +b1) = h
  (+b, b2) = b1
  @lin{{W <= 0 ;; W: w ;; V: v ;; W <= 2*V := b ;; V <= 0 := v0}}@

def oven_most(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> T.Le(w, Nat.mul(2n, v)):
  (a, +b1) = h
  (+b, b2) = b1
  b

def oven_last(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> Did(t, w, p0, p):
  (a, +b1) = h
  (b, +b2) = b1
  (e, +d) = b2
  d

def oven_did(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +wx: Nat, +px: U32, +v0: T.Le(v, 0n), +h: Oven(t, p0, p, c, w, v), +d: Did(t, wx, p, px)) -> Did(t, wx, p0, px):
  (a, +b1) = h
  (b, +b2) = b1
  (+e, b3) = b2
  oven_did.at(t, p0, p, v, wx, px, v0, e, d)

def oven_did.at(+t: M.Timing, +p0: U32, +p: U32, +v: Nat, +wx: Nat, +px: U32, +v0: T.Le(v, 0n), e: Either<&2, &2, T.Le(1n, v), {{p == p0 : U32}}>, +d: Did(t, wx, p, px)) -> Did(t, wx, p0, px):
  match e:
    case Inl{{+z}}:
      is_clash(Did(t, wx, p0, px), A.le_trans(1n, v, 0n, z, v0))
    case Inr{{+z}}:
      %z : Did(t, wx, _, px)
      d

# As much work as updates, or a reason: no power yet, little spore pods or pyratite, or not behind.
def Lack(+warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +mm: Nat, +x: Nat, +c: Nat) -> Data:
  Either<&2, &2, T.Le(v, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(nc, 13n), Either<&2, &2, T.Le(ns, 13n), Debt(m, u, Nat.add(1599n, ov), mm, x, c)>>>>

def debt_to(+m: Nat, +u: Nat, +e: Nat, +mm: Nat, +x: Nat, +c: Nat, +m9: Nat, +x9: Nat, +c9: Nat, +le: T.Le(Nat.add(c9, Nat.mul(80n, Nat.add(x, mm))), Nat.add(Nat.mul(80n, Nat.add(x9, m9)), c)), +h: Debt(m, u, e, mm, x, c)) -> Debt(m, u, e, m9, x9, c9):
  owe_to(m, u, c, Nat.add(Nat.mul(80n, Nat.add(x, mm)), e), c9, Nat.add(Nat.mul(80n, Nat.add(x9, m9)), e),
    @lin{{C9 + (P + E) <= (P9 + E) + C ;; C: c ;; C9: c9 ;; P: Nat.mul(80n, Nat.add(x, mm)) ;; P9: Nat.mul(80n, Nat.add(x9, m9)) ;; E: e ;; C9 + P <= P9 + C := le}}@, h)

def lack_go(+warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +mm: Nat, +x: Nat, +c: Nat, +nc9: Nat, +ns9: Nat, +m9: Nat, +x9: Nat, +c9: Nat,
  +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +le: T.Le(Nat.add(c9, Nat.mul(80n, Nat.add(x, mm))), Nat.add(Nat.mul(80n, Nat.add(x9, m9)), c)), h: Lack(warm, m, u, ov, v, w, nc, ns, mm, x, c)) -> Lack(warm, m, u, ov, v, w, nc9, ns9, m9, x9, c9):
  match h:
    case Inl{{z}}:
      Inl{{z}}
    case Inr{{Inl{{z}}}}:
      Inr{{Inl{{z}}}}
    case Inr{{Inr{{Inl{{+z}}}}}}:
      Inr{{Inr{{Inl{{A.le_trans(nc9, nc, 13n, lc, z)}}}}}}
    case Inr{{Inr{{Inr{{Inl{{+z}}}}}}}}:
      Inr{{Inr{{Inr{{Inl{{A.le_trans(ns9, ns, 13n, ls, z)}}}}}}}}
    case Inr{{Inr{{Inr{{Inr{{+z}}}}}}}}:
      Inr{{Inr{{Inr{{Inr{{debt_to(m, u, Nat.add(1599n, ov), mm, x, c, m9, x9, c9, le, z)}}}}}}}}

# a1, s1: what the mixer has left. wx: the work it did.
# The same with overtime: ov before, ox after.
def debt_late(+m: Nat, +u: Nat, +ov: Nat, +ox: Nat, +mm: Nat, +x: Nat, +c: Nat, +m9: Nat, +x9: Nat, +c9: Nat, +le: T.Le(Nat.add(c9, Nat.add(Nat.mul(80n, Nat.add(x, mm)), ov)), Nat.add(Nat.add(Nat.mul(80n, Nat.add(x9, m9)), ox), c)), +h: Debt(m, u, Nat.add(1599n, ov), mm, x, c)) -> Debt(m, u, Nat.add(1599n, ox), m9, x9, c9):
  owe_to(m, u, c, Nat.add(Nat.mul(80n, Nat.add(x, mm)), Nat.add(1599n, ov)), c9, Nat.add(Nat.mul(80n, Nat.add(x9, m9)), Nat.add(1599n, ox)),
    @lin{{C9 + (P + (1599 + OV)) <= (P9 + (1599 + OX)) + C ;; OV: ov ;; OX: ox ;; C: c ;; C9: c9 ;; P: Nat.mul(80n, Nat.add(x, mm)) ;; P9: Nat.mul(80n, Nat.add(x9, m9)) ;; C9 + (P + OV) <= (P9 + OX) + C := le}}@, h)

def lack_bake(+warm: Bool, +m: Nat, +u: Nat, +ov: Nat, +ox: Nat, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +mm: Nat, +x: Nat, +c: Nat, +v9: Nat, +w9: Nat, +nc9: Nat, +ns9: Nat, +m9: Nat, +x9: Nat, +c9: Nat, +a1: Nat, +s1: Nat, +wx: Nat, +mw: Nat, +cw: Nat,
  +hv: T.Le(v9, 1n+v), +hw: T.Le(Nat.add(wx, w), w9), +la: T.Le(nc9, Nat.add(a1, 13n)), +ls1: T.Le(ns9, Nat.add(s1, 13n)), +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +le: T.Le(Nat.add(c9, Nat.add(Nat.mul(80n, Nat.add(x, mm)), ov)), Nat.add(Nat.add(Nat.mul(80n, Nat.add(x9, m9)), ox), c)),
  +lw: T.Le(Nat.add(c9, Nat.mul(80n, Nat.add(x9, mw))), Nat.add(Nat.mul(80n, Nat.add(x9, m9)), cw)), y: Why(warm, a1, s1, wx, Debt(m, u, Nat.add(1599n, ox), mw, x9, cw)), h: Lack(warm, m, u, ov, v, w, nc, ns, mm, x, c)) -> Lack(warm, m, u, ox, v9, w9, nc9, ns9, m9, x9, c9):
  match y h:
    case Inl{{+y}} Inl{{+z}}:
      Inl{{@lin{{V9 <= W9 ;; V: v ;; W: w ;; V9: v9 ;; W9: w9 ;; WX: wx ;; V9 <= 1 + V := hv ;; WX + W <= W9 := hw ;; V <= W := z ;; 1 <= WX := y}}@}}
    case Inr{{Inl{{y}}}} Inl{{z}}:
      Inr{{Inl{{y}}}}
    case Inr{{Inr{{Inl{{+y}}}}}} Inl{{z}}:
      Inr{{Inr{{Inl{{@lin{{NN <= 13 ;; NN: nc9 ;; A1: a1 ;; NN <= A1 + 13 := la ;; A1 <= 0 := y}}@}}}}}}
    case Inr{{Inr{{Inr{{Inl{{+y}}}}}}}} Inl{{z}}:
      Inr{{Inr{{Inr{{Inl{{@lin{{NN <= 13 ;; NN: ns9 ;; A1: s1 ;; NN <= A1 + 13 := ls1 ;; A1 <= 0 := y}}@}}}}}}}}
    case Inr{{Inr{{Inr{{Inr{{+y}}}}}}}} Inl{{z}}:
      Inr{{Inr{{Inr{{Inr{{debt_to(m, u, Nat.add(1599n, ox), mw, x9, cw, m9, x9, c9, lw, y)}}}}}}}}
    case y Inr{{Inl{{z}}}}:
      Inr{{Inl{{z}}}}
    case y Inr{{Inr{{Inl{{+z}}}}}}:
      Inr{{Inr{{Inl{{A.le_trans(nc9, nc, 13n, lc, z)}}}}}}
    case y Inr{{Inr{{Inr{{Inl{{+z}}}}}}}}:
      Inr{{Inr{{Inr{{Inl{{A.le_trans(ns9, ns, 13n, ls, z)}}}}}}}}
    case y Inr{{Inr{{Inr{{Inr{{+z}}}}}}}}:
      Inr{{Inr{{Inr{{Inr{{debt_late(m, u, ov, ox, mm, x, c, m9, x9, c9, le, z)}}}}}}}}

# Work done and work begun make blast compound: h0, c0 are from the start of the tick.
def Keep(+h0: Nat, +c0: Nat, +o0: Nat, +w: Nat, +c: Nat, +hh: Nat, +ov: Nat) -> Data:
  M.Both(Same(Nat.add(Nat.add(w, c), Nat.add(Nat.mul(80n, h0), o0)), Nat.add(Nat.add(Nat.mul(80n, hh), c0), ov)), M.Both(T.Le(h0, hh), T.Le(o0, ov)))

def keep_old(+h0: Nat, +c0: Nat, +o0: Nat, +w: Nat, +c: Nat, +hh: Nat, +ov: Nat, +h: Keep(h0, c0, o0, w, c, hh, ov)) -> T.Le(h0, hh):
  (a, +b1) = h
  (+b, c1) = b1
  b

def keep_on(+h0: Nat, +c0: Nat, +o0: Nat, +w: Nat, +c: Nat, +hh: Nat, +ov: Nat, +w1: Nat, +c1: Nat, +h1: Nat, +ox: Nat, +up: T.Le(hh, h1), +uo: T.Le(ov, ox), +sm: Same(Nat.add(Nat.add(w1, c1), Nat.add(Nat.mul(80n, hh), ov)), Nat.add(Nat.add(Nat.mul(80n, h1), Nat.add(w, c)), ox)), +h: Keep(h0, c0, o0, w, c, hh, ov)) -> Keep(h0, c0, o0, w1, c1, h1, ox):
  (+y1, +y2) = sm
  (+x, +old2) = h
  (+x1, +x2) = x
  (+old, +oldo) = old2
  ((@lin{{(W1 + C1) + (80*O0 + G0) <= (80*O2 + C0) + OX ;; OV: ov ;; OX: ox ;; G0: o0 ;; W: w ;; C: c ;; W1: w1 ;; C1: c1 ;; O0: h0 ;; O1: hh ;; O2: h1 ;; C0: c0 ;; (W + C) + (80*O0 + G0) <= (80*O1 + C0) + OV := x1 ;; (W1 + C1) + (80*O1 + OV) <= (80*O2 + (W + C)) + OX := y1}}@,
    @lin{{(80*O2 + C0) + OX <= (W1 + C1) + (80*O0 + G0) ;; OV: ov ;; OX: ox ;; G0: o0 ;; W: w ;; C: c ;; W1: w1 ;; C1: c1 ;; O0: h0 ;; O1: hh ;; O2: h1 ;; C0: c0 ;; (80*O1 + C0) + OV <= (W + C) + (80*O0 + G0) := x2 ;; (80*O2 + (W + C)) + OX <= (W1 + C1) + (80*O1 + OV) := y2}}@), (A.le_trans(h0, hh, h1, old, up), A.le_trans(o0, ov, ox, oldo, uo)))

def Dues(+fire: Bool, +v: Nat, +mi: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(v, 0n), Due(fire, mi, k)>

def due_more(fire: Bool, +mi: Nat, +k: Nat, +k1: Nat, +le: T.Le(k, k1), h: Due(fire, mi, k)) -> Due(fire, mi, k1):
  match fire:
    case True{{}}:
      match h:
        case Inl{{+a}}:
          Inl{{A.le_trans(1n, k, k1, a, le)}}
        case Inr{{a}}:
          Inr{{a}}
    case False{{}}:
      Unit{{}}

def dues_more(+fire: Bool, +v: Nat, +mi: Nat, +k: Nat, +k1: Nat, +le: T.Le(k, k1), h: Dues(fire, v, mi, k)) -> Dues(fire, v, mi, k1):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{a}}:
      Inr{{due_more(fire, mi, k, k1, le, a)}}

# ---- The outlet belt's update ----

def reach_down(tt: Nat, +q: Nat, +k: Nat, h: Reach(tt, 0n, q, k)) -> Reach(A.pred(tt), 1n, q, k):
  match tt h:
    case 0n h:
      Inl{{{{==}}}}
    case 1n+(+tt) Inl{{a}}:
      is_clash(Reach(tt, 1n, q, k), a)
    case 1n+(+tt) Inr{{+a}}:
      Inr{{@lin{{TT + 1 <= 17 + R ;; TT: tt ;; R: far_off(q, k) ;; (1 + TT) + 0 <= 17 + R := a}}@}}

def room_same(+m: Nat, +u: Nat, +ov: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, +x1: Nat, +le: T.Le(x, x1), h: Room(m, u, ov, mm, q, k, x)) -> Room(m, u, ov, mm, q, k, x1):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{owe_to(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x), Nat.add(1717n, ov)), Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(80n, x1), Nat.add(1717n, ov)),
        @lin{{2*R + (80*A + (1717 + OV)) <= (80*B + (1717 + OV)) + 2*R ;; R: far_off(q, k) ;; A: x ;; B: x1 ;; A <= B := le}}@, a)}}

def shop_down(d: Nat, +m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +tt: Nat, +mm: Nat, +c: Nat, +x0: Nat, +b: Pos, +lo: U32, +x1: Nat, +b1: Pos, +lo1: U32, +first: T.Le(d, 0n), +far: Far_o(A.pred(tt), b1, lo1), +le: T.Le(Nat.add(x0, size(b)), Nat.add(x1, size(b1))),
  +h: Shop(m, u, ov, q, k, d, tt, mm, c, x0, b, lo)) -> Shop(m, u, ov, q, k, 1n+d, A.pred(tt), mm, c, x1, b1, lo1):
  match d:
    case 1n+d:
      is_clash(Shop(m, u, ov, q, k, 2n+d, A.pred(tt), mm, c, x1, b1, lo1), first)
    case 0n:
      (far0, +h1) = h
      (+reach, +h2) = h1
      (+k8, +h3) = h2
      (+room, +debt) = h3
      (far, (reach_down(tt, q, k, reach), (k8, (room_same(m, u, ov, mm, q, k, Nat.add(x0, size(b)), Nat.add(x1, size(b1)), le, room),
        debt_to(m, u, Nat.add(1601n, ov), mm, Nat.add(x0, size(b)), c, mm, Nat.add(x1, size(b1)), c, @lin{{C + 80*(A + MM) <= 80*(B + MM) + C ;; C: c ;; MM: mm ;; A: Nat.add(x0, size(b)) ;; B: Nat.add(x1, size(b1)) ;; A <= B := le}}@, debt)))))

def shop_bare(+m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +d1: Nat, +tt: Nat, +mm: Nat, +c: Nat, +x0: Nat, +lo: U32, +h: Shop(m, u, ov, q, k, d, tt, mm, c, x0, P0{{}}, lo)) -> Shop(m, u, ov, q, k, d1, 0n, mm, c, x0, P0{{}}, M.one()):
  (far, +h1) = h
  (reach, h2) = h1
  (far_empty(0n), (Inl{{{{==}}}}, h2))

def shop_far(+m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +c: Nat, +x0: Nat, +b: Pos, +lo: U32, +h: Shop(m, u, ov, q, k, d, tt, mm, c, x0, b, lo)) -> Far_o(tt, b, lo):
  (+far, h1) = h
  far

def shop_swap(+m: Nat, +u: Nat, +ov: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +ma: Nat, +mb: Nat, +ca: Nat, +cb: Nat, +x0: Nat, +b: Pos, +lo: U32, +h: Shop(m, u, ov, q, k, d, tt, Nat.add(ma, mb), Nat.add(ca, cb), x0, b, lo)) -> Shop(m, u, ov, q, k, d, tt, Nat.add(mb, ma), Nat.add(cb, ca), x0, b, lo):
  %A.add_comm(ma, mb) : Shop(m, u, ov, q, k, d, tt, _, Nat.add(cb, ca), x0, b, lo)
  %A.add_comm(ca, cb) : Shop(m, u, ov, q, k, d, tt, Nat.add(ma, mb), _, x0, b, lo)
  h

# ---- The whole print in a tick ----
#
# tk: the tick. m, l: the mixers owe l / m of a tick each tick; dm / m: all they owe so far. q: ticks until
# the mixers push out what waits. jc, js, hc, hs, gc, gs: see Line, for spore pods and pyratite. s0: blast compound that left
# the print before this tick; h0, c0: see Keep. u: updates that the loop has left.
# Of the state after some updates it holds that there are c1, c2, ... with:
def Loop({PB}, +u: Nat, x: St) -> Data:
  match x:
    case St{{{ZP}, +done, +todo, +sold, +lost}}:
      {sig}
''')
def destr(name='hy', ind='  '):
    r='';cur=name;i=0
    for g in GT:
        i+=1; r+=f'{ind}(+{g}, +q_{i}) = {cur}\n'; cur=f'q_{i}'
    for c in CN:
        i+=1; nxt='od' if c==CN[-1] else f'q_{i}'
        r+=f'{ind}(+k_{c}, +{nxt}) = {cur}\n'; cur=nxt
    return r
LOOP=lambda u,st: f'Loop({PA}, {u}, {st})'
def result(**kw):
    g=[kw.get(x,x) for x in GT]; c=[kw.get('k_'+x,'k_'+x) for x in CN]
    return tup(g+c+[kw['od']])
OA='u, bo, no, bc, nc, bs, ns, done, rs'
COMMON=f'{PB}, {FACT}, +u: Nat, {FB}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
COMMONA=f'{PA}, {FACTA}, u, {FA}, done, rs, sold, lost'
def comps(skip=()): return ', '.join([f'+k_{c}: {C[c]}' for c in CN if c not in skip]+['+od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, IDn <> rs)'])
def compsa(skip=()): return ', '.join([f'k_{c}' for c in CN if c not in skip]+['od'])
HY=lambda i: f'+hy: {LOOP("1n+u", f"St{{{Z}, done, {i}n <> rs, sold, lost}}")}'
for i in (2,4,5,10):
    P(f'''
def loop{i}({COMMON}, {HY(i)}) -> {LOOP('u', f'St{{{Z}, {i}n <> done, rs, sold, lost}}')}:
{destr()}  {result(od=f'ord_turn{i}({OA}, od)')}
''')
for i in (8,9):
    z1=z(**{f'n{i}':f'nap(n{i})'})
    P(f'''
def rs{i}(gone: Bool, {COMMON}, {HY(i)}) -> {LOOP('u', f'rest(gone, {z1}, {i}n, done, rs, sold, lost)')}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      {result(od=f'ord_sleep{i}({OA}, od)')}
    case False{{}}:
{destr(ind='      ')}      {result(od=f'ord_turn{i}({OA}, od)')}
''')
BL={6:dict(x='c',b='bc',lo='lc',n='nc',k='Sk{a1, a2, f}',e='ec',top='tc',up='uc',comp='lc',D=D6,sum=NC),
    7:dict(x='s',b='bs',lo='ls',n='ns',k='Sk{s1, s2, h}',e='es',top='ts',up='us',comp='ls',D=D7,sum=NS)}
for i,q in BL.items():
    x=q['x']; lead=lambda p: f'M.lead({p}, fast(), M.one())'; LA=f"m, l, h{x}, j{x}, g{x}"
    if x=='c': puta='s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, rs, sold, lost'
    else: puta='a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, rs, sold, lost'
    lined=f"Lined({LA}, {H}, {q['D']}, {q['sum']}, o)"
    n1='Nat.add(Nat.add(x1, x2), size(bx))'
    nc1,ns1=(n1,NS) if x=='c' else (NC,n1); r0=lambda s: f'A.le_refl({s})'; sml=f"same_l({n1}, {q['sum']}, sm)"
    lk=(f"lack_go({WM}, m, dm, ov, {VV}, {WW}, {NC}, {NS}, {MM}, {X}, {CC}, {nc1}, {ns1}, {MM}, {X}, {CC}, {sml if x=='c' else r0(NC)}, {r0(NS) if x=='c' else sml}, @lin{{A + B <= B + A ;; A: {CC} ;; B: Nat.mul(80n, Nat.add({X}, {MM}))}}@, k_lk)")
    P(f'''
def put{i}(o: Out, {COMMON}, {GB}, +ln: {lined}, {comps((q['comp'],)).replace('IDn',f'{i}n')}) -> {LOOP('u', f'put{x}(o, {puta})')}:
  match o:
    case Out{{Sk{{+x1, +x2, +fx}}, +bx, +lx}}:
      (+ex, +l1) = ln
      (+sm, +l2) = l1
      {result(**{q['e']:'ex','k_'+q['comp']:'l2','k_lk':lk,'od':f"ord_turn{i}({OA}, bx, 0n, {{==}}, od)"})}
''')
    zz=z(**{q['b']:'P0{}',q['lo']:'M.one()',q['n']:f"nap({q['n']})"})
    e0=lambda s: sub(s,**{q['b']:'P0{}'})
    le=lambda d1,p: f"line_empty({LA}, {q['k']}, {q['lo']}, {q['e']}, {H}, {q['D']}, {d1}, {p}, {q['top']}, k_{q['comp']})"
    COM0=f'{PB}, {FACT}, +u: Nat, {FBn(q["b"])}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
    COM0A=f"{PA}, {FACTA}, u, {FAn(q['b'])}, done, rs, sold, lost"
    hy0=e0(HY(i)); oa=e0(OA)
    P(f'''
def rs{i}(gone: Bool, {COM0}, +is_: {{Nat.is_eq(nap({q['n']}), 60n) == gone : Bool}}, {hy0}) -> {LOOP('u', f"rest(gone, {zz}, {i}n, done, rs, sold, lost)")}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      +fi = {{ord_first{i}(1n+{oa}, od) : T.Le({q['D']}, 0n)}}
      {result(**{q['e']:'0n','k_'+q['comp']:le(q['D'],f"A.le_trans({q['D']}, 0n, 1n, fi, {{==}})"),'od':f"ord_sleep{i}({oa}, nap({q['n']}), is_, od)"})}
    case False{{}}:
{destr(ind='      ')}      +fi = {{ord_first{i}(1n+{oa}, od) : T.Le({q['D']}, 0n)}}
      {result(**{q['e']:'0n','k_'+q['comp']:le('1n+'+q['D'],'fi'),'od':f"ord_turn{i}({oa}, P0{{}}, nap({q['n']}), is_, od)"})}
''')
    cases=''
    for n,pat,mv in ((1,'P1{+p}',f"mv1({q['k']}, {lead('p')})"),(2,'P2{+p, +q}',f"mv2({q['k']}, {lead('p')}, q)"),(3,'P3{+p, +q, +r}',f"mv3({q['k']}, {lead('p')}, q, r)")):
        # the ticks' q and the belt's second item share a name: call the item qq
        pat2=pat.replace('+q','+qq'); bb=pat2.replace('+',''); mv2=mv.replace(', q',', qq')
        s_=lambda t: sub(t,**{q['b']:bb})
        lna=f"{LA}, {q['k']}, {bb}, {q['lo']}, {q['e']}, {H}, {q['D']}, k_{q['comp']}"
        ps={1:'p',2:'p, qq',3:'p, qq, r'}[n]
        cases+=f'''    case {pat2}:
{destr(ind='      ')}      put{i}({mv2}, {s_(COMMONA)}, {GA},
        line_went({mv2}, {q['D']}, {LA}, h0, {q['k']}, {bb}, {q['lo']}, {q['e']}, {H}, ord_first{i}(1n+{s_(OA)}, od), hl, {q['top']}, {q['up']}, keep_old(h0, c0, ov0, {WW}, {CC}, {H}, ov, k_kp),
          went{n}({q['e']}, {q['k']}, {ps}, {q['lo']}, line_fits({lna}), line_belt({lna})), k_{q['comp']}),
        {compsa((q['comp'],))})
'''
    P(f'''
def loop{i}({q['b']}: Pos, {COM0}, {HY(i)}) -> {LOOP('u', f"vis{i}({Z}, done, rs, sold, lost)")}:
  match {q['b']}:
    case P0{{}}:
      rs{i}(Nat.is_eq(nap({q['n']}), 60n), {COM0A}, {{==}}, hy)
{cases}''')
# outlet belt
z0=z(bo='P0{}',lo='M.one()',no='nap(no)')
X1='Nat.add(Nat.add(x, s0), size(bx))'; H1=f'Nat.add({X1}, {MM})'
def lre(x,k,b,lo,e,D): return (f"line_bake(m, l, h{x}, j{x}, g{x}, {k}, {k}, {b}, {lo}, {e}, {H}, {H1}, {D}, line_fits(m, l, h{x}, j{x}, g{x}, {k}, {b}, {lo}, {e}, {H}, {D}, k_l{x}), "
   f"(@lin{{A + (((XX + S0) + NX) + MM) <= A + (((SO + S0) + N) + MM) ;; A: stock({k}) ;; S0: s0 ;; XX: x ;; NX: size(bx) ;; MM: {MM} ;; SO: sold ;; N: size(bo) ;; XX + NX <= SO + N := sm1}}@, "
   f"@lin{{A + (((SO + S0) + N) + MM) <= A + (((XX + S0) + NX) + MM) ;; A: stock({k}) ;; S0: s0 ;; XX: x ;; NX: size(bx) ;; MM: {MM} ;; SO: sold ;; N: size(bo) ;; SO + N <= XX + NX := sm2}}@), k_l{x})")
P(f'''
def put3(o: Sold, {COMMON}, {GB}, +sn: Sent_far(Nat.add(sold, size(bo)), tt, o), {comps().replace('IDn','3n')}) -> {LOOP('u','puto(o, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, lost)')}:
  match o:
    case Sold{{+x, +bx, +lx}}:
      (+sm, +fr) = sn
      (+sm1, +sm2) = sm
      +xx = {{@lin{{(SO + S0) + N <= (XX + S0) + NX ;; S0: s0 ;; XX: x ;; NX: size(bx) ;; SO: sold ;; N: size(bo) ;; SO + N <= XX + NX := sm2}}@ : T.Le({X}, {X1})}}
      {result(tt='A.pred(tt)',k_lc=lre('c','Sk{a1, a2, f}','bc','lc','ec',D6),k_ls=lre('s','Sk{s1, s2, h}','bs','ls','es',D7),
        k_lk=f"lack_go({WM}, m, dm, ov, {VV}, {WW}, {NC}, {NS}, {MM}, {X}, {CC}, {NC}, {NS}, {MM}, {X1}, {CC}, A.le_refl({NC}), A.le_refl({NS}), @lin{{C + 80*(A + MM) <= 80*(B + MM) + C ;; C: {CC} ;; MM: {MM} ;; A: {X} ;; B: {X1} ;; A <= B := xx}}@, k_lk)",
        k_sh=f"shop_down({D3}, m, dm, ov, q, k, tt, {MM}, {CC}, {S}, bo, lo, Nat.add(x, s0), bx, lx, ord_first3(1n+{OA}, od), fr, xx, k_sh)",
        k_kp=f"keep_on(h0, c0, ov0, {WW}, {CC}, {H}, ov, {WW}, {CC}, {H1}, ov, @lin{{((SO + S0) + N) + MM <= ((XX + S0) + NX) + MM ;; S0: s0 ;; XX: x ;; NX: size(bx) ;; MM: {MM} ;; SO: sold ;; N: size(bo) ;; SO + N <= XX + NX := sm2}}@, A.le_refl(ov), "
          f"(@lin{{WC + (80*(((SO + S0) + N) + MM) + OV) <= (80*(((XX + S0) + NX) + MM) + WC) + OV ;; WC: Nat.add({WW}, {CC}) ;; S0: s0 ;; XX: x ;; NX: size(bx) ;; MM: {MM} ;; SO: sold ;; N: size(bo) ;; SO + N <= XX + NX := sm2}}@, "
          f"@lin{{(80*(((XX + S0) + NX) + MM) + WC) + OV <= WC + (80*(((SO + S0) + N) + MM) + OV) ;; WC: Nat.add({WW}, {CC}) ;; S0: s0 ;; XX: x ;; NX: size(bx) ;; MM: {MM} ;; SO: sold ;; N: size(bo) ;; XX + NX <= SO + N := sm1}}@), k_kp)",
        od=f"ord_turn3({OA}, bx, 0n, {{==}}, od)")}
''')
b0=lambda s: sub(s,bo='P0{}')
COM0=f'{PB}, {FACT}, +u: Nat, {FBn("bo")}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
COM0A=f"{PA}, {FACTA}, u, {FAn('bo')}, done, rs, sold, lost"
bare=lambda d1: f"shop_bare(m, dm, ov, q, k, {D3}, {d1}, tt, {MM}, {CC}, {S}, lo, k_sh)"
P(f'''
def rest3(gone: Bool, {COM0}, +is_: {{Nat.is_eq(nap(no), 60n) == gone : Bool}}, {b0(HY(3))}) -> {LOOP('u', f"rest(gone, {z0}, 3n, done, rs, sold, lost)")}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      {result(tt='0n',k_sh=bare(D3),od=f"ord_sleep3({b0(OA)}, nap(no), is_, od)")}
    case False{{}}:
{destr(ind='      ')}      {result(tt='0n',k_sh=bare('1n+'+D3),od=f"ord_turn3({b0(OA)}, P0{{}}, nap(no), is_, od)")}
''')
cases=''
for n,pat,ov in ((1,'P1{+p}','ov1(sold, M.lead(p, slow(), M.one()))'),(2,'P2{+p, +qq}','ov2(sold, M.lead(p, slow(), M.one()), qq)'),(3,'P3{+p, +qq, +r}','ov3(sold, M.lead(p, slow(), M.one()), qq, r)')):
    bb=pat.replace('+','')
    cases+=f'''    case {pat}:
{destr(ind='      ')}      put3({ov}, {sub(COMMONA,bo=bb)}, {GA}, sent_ok({bb}, sold, tt, lo, shop_far(m, dm, ov, q, k, {D3}, tt, {MM}, {CC}, {S}, {bb}, lo, k_sh)), {compsa()})
'''
P(f'''
def loop3(bo: Pos, {COM0}, {HY(3)}) -> {LOOP('u', f"vis3({Z}, done, rs, sold, lost)")}:
  match bo:
    case P0{{}}:
      rest3(Nat.is_eq(nap(no), 60n), {COM0A}, {{==}}, hy)
{cases}''')
# mixers
for i in (0,1):
    S1=i==0
    a,s_,m_,p_,c_,w_=('a1','s1','m1','p1','c1','w1') if S1 else ('a2','s2','m2','p2','c2','w2')
    oa,os_,om,oc,ow=('a2','s2','m2','c2','w2') if S1 else ('a1','s1','m1','c1','w1')
    puta='a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost' if S1 else 'a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost'
    pr=lambda A_,B_: f'Nat.add({A_}, {B_})' if S1 else f'Nat.add({B_}, {A_})'
    pl=lambda X_,Y_: f'({X_} + {Y_})' if S1 else f'({Y_} + {X_})'
    sk=lambda A_,O_,fl: f'Sk{{{A_}, {O_}, {fl}}}' if S1 else f'Sk{{{O_}, {A_}, {fl}}}'
    vi,vo=(V0,V1) if S1 else (V1,V0)
    BAKED=f'Baked(t, {WM}, m, dm, ov, q, k, {D3}, {om}, {oc}, {S}, {a}, {s_}, {m_}, {c_}, {p_}, bo, no, rs, lo, {FI}, o)'
    cc1=pr('cx',oc); ww1=pr('wx',ow); mm1=pr('mx',om); x1=f'Nat.add({S}, size(bx))'; h1=f'Nat.add({x1}, {mm1})'
    nc1=f'Nat.add({pr("ax",oa)}, size(bc))'; ns1=f'Nat.add({pr("sx",os_)}, size(bs))'
    vnew=f'Nat.add(1n+{V0}, {V1})' if S1 else f'Nat.add({V0}, 1n+{V1})'
    # facts on r: ra: ax + r = a, rs_: sx + r = s, rg: (m + n) + r = mx + nx, rc: 80 r + c = wx + cx
    VG=f'MO: {om} ;; MI: {m_} ;; MX: mx ;; N: size(bo) ;; NX: size(bx) ;; S0: {S} ;; R: r'
    h0e=f'((S0 + N) + {pl("MI","MO")})'; h1e=f'((S0 + NX) + {pl("MX","MO")})'
    def lb(x,A_,O_,Ax,fl,b,lo,e,D,ra):
        return (f"line_bake(m, l, h{x}, j{x}, g{x}, {sk(A_,O_,fl)}, {sk(Ax,O_,fl)}, {b}, {lo}, {e}, {H}, {h1}, {D}, fit_{x}, "
          f"(@lin{{{pl('AX','OO')} + {h1e} <= {pl('AA','OO')} + {h0e} ;; AA: {A_} ;; AX: {Ax} ;; OO: {O_} ;; {VG} ;; AX + R <= AA := {ra}1 ;; MX + NX <= (MI + N) + R := rg2}}@, "
          f"@lin{{{pl('AA','OO')} + {h0e} <= {pl('AX','OO')} + {h1e} ;; AA: {A_} ;; AX: {Ax} ;; OO: {O_} ;; {VG} ;; AA <= AX + R := {ra}2 ;; (MI + N) + R <= MX + NX := rg1}}@), k_l{x})")
    lk=(f"lack_bake({WM}, m, dm, ov, Nat.add(oo_, ov), {VV}, {WW}, {NC}, {NS}, {MM}, {X}, {CC}, {vnew}, {ww1}, {nc1}, {ns1}, {mm1}, {x1}, {cc1}, ax, sx, wx, Nat.add(mx, {om}), Nat.add(cx, {oc}), "
        f"@lin{{{'(1 + A) + B' if S1 else 'A + (1 + B)'} <= 1 + (A + B) ;; A: {V0} ;; B: {V1}}}@, @lin{{WX + (W1 + W2) <= {pl('WX','W2' if S1 else 'W1')} ;; WX: wx ;; W1: w1 ;; W2: w2 ;; {'W1' if S1 else 'W2'} <= 0 := wz}}@, "
        f"@lin{{{pl('A1','O')} + N <= A1 + 13 ;; A1: ax ;; O: {oa} ;; N: size(bc) ;; N <= 3 := size_most(bc) ;; O <= 10 := oca}}@, @lin{{{pl('A1','O')} + N <= A1 + 13 ;; A1: sx ;; O: {os_} ;; N: size(bs) ;; N <= 3 := size_most(bs) ;; O <= 10 := osa}}@, "
        f"@lin{{{pl('AX','O')} + N <= {pl('AA','O')} + N ;; AX: ax ;; AA: {a} ;; O: {oa} ;; N: size(bc) ;; R: r ;; AX + R <= AA := ra1}}@, @lin{{{pl('AX','O')} + N <= {pl('AA','O')} + N ;; AX: sx ;; AA: {s_} ;; O: {os_} ;; N: size(bs) ;; R: r ;; AX + R <= AA := rs1}}@, "
        f"@lin{{{pl('CX','CO')} + (80*{h0e} + OV) <= (80*{h1e} + (OO + OV)) + {pl('C','CO')} ;; OO: oo_ ;; CX: cx ;; C: {c_} ;; CO: {oc} ;; WX: wx ;; {VG} ;; WX + CX <= (80*R + C) + OO := rc2 ;; (MI + N) + R <= MX + NX := rg1}}@, "
        f"@lin{{{pl('CX','CO')} + 80*(XX + (MX + MO)) <= 80*(XX + {pl('MX','MO')}) + (CX + CO) ;; CX: cx ;; CO: {oc} ;; XX: {x1} ;; MX: mx ;; MO: {om}}}@, why, k_lk)")
    kp=(f"keep_on(h0, c0, ov0, {WW}, {CC}, {H}, ov, {ww1}, {cc1}, {h1}, Nat.add(oo_, ov), @lin{{{h0e} <= {h1e} ;; {VG} ;; (MI + N) + R <= MX + NX := rg1}}@, @lin{{OV <= OO + OV ;; OO: oo_}}@, "
        f"(@lin{{({pl('WX','W2' if S1 else 'W1')} + {pl('CX','CO')}) + (80*{h0e} + OV) <= (80*{h1e} + ((W1 + W2) + {pl('C','CO')})) + (OO + OV) ;; OO: oo_ ;; WX: wx ;; W1: w1 ;; W2: w2 ;; CX: cx ;; C: {c_} ;; CO: {oc} ;; {VG} ;; WX + CX <= (80*R + C) + OO := rc2 ;; (MI + N) + R <= MX + NX := rg1}}@, "
        f"@lin{{(80*{h1e} + ((W1 + W2) + {pl('C','CO')})) + (OO + OV) <= ({pl('WX','W2' if S1 else 'W1')} + {pl('CX','CO')}) + (80*{h0e} + OV) ;; OO: oo_ ;; WX: wx ;; W1: w1 ;; W2: w2 ;; CX: cx ;; C: {c_} ;; CO: {oc} ;; {VG} ;; (80*R + C) + OO <= WX + CX := rc1 ;; MX + NX <= (MI + N) + R := rg2 ;; {'W1' if S1 else 'W2'} <= 0 := wz}}@), k_kp)")
    pz="p01" if S1 else "p02"
    newov=f"(cl, (@lin{{WX <= 2*(1 + V) ;; WX: wx ;; V: {vi} ;; WX <= 2 := wx2}}@, (Inl{{A.zero_le({vi})}}, dd1)))"
    shn='sh' if S1 else f"shop_swap(m, dm, Nat.add(oo_, ov), q, kx, {D3}, tx1, mx, {om}, cx, {oc}, {S}, bx, lo, sh)"
    ov_i,ov_o=('k_ov1','k_ov2') if S1 else ('k_ov2','k_ov1'); d_i,d_o=('k_d1','k_d2') if S1 else ('k_d2','k_d1')
    fitpat='(+ofc0, +oca) = of_c\n      (+ofs0, +osa) = of_s' if S1 else '(+oca, +ofc0) = of_c\n      (+osa, +ofs0) = of_s'
    la=lambda A_,Ax,h_,ra: f"@lin{{AX <= 10 ;; AX: {Ax} ;; AA: {A_} ;; R: r ;; AX + R <= AA := {ra} ;; AA <= 10 := {h_}}}@"
    fc=f"({la(a,'ax','ofc0','ra1')}, oca)" if S1 else f"(oca, {la(a,'ax','ofc0','ra1')})"
    fs=f"({la(s_,'sx','ofs0','rs1')}, osa)" if S1 else f"(osa, {la(s_,'sx','ofs0','rs1')})"
    new=result(**{c_:'cx',w_:'wx','tt':'tx1','k':'kx','ov':'Nat.add(oo_, ov)','k_oo':'K.over_add(t, oo_, ov, ot, k_oo)',ov_i:newov,'k_lc':lb('c',a,oa,'ax','f','bc','lc','ec',D6,'ra'),'k_ls':lb('s',s_,os_,'sx','h','bs','ls','es',D7,'rs'),
        'k_lk':lk,'k_sh':shn,d_i:'Inr{due}',d_o:f"dues_more({FI}, {vo}, {om}, k, kx, more, {d_o})",'k_kp':kp,
        'od':f"woken_from(u, bo, no, bc, nc, bs, ns, {i}n <> done, rs, bx, nx, rx, wok, ord_turn{i}({OA}, od))"})
    P(f'''
def bake{i}(o: Ov, {COMMON}, {GB}, +wz: T.Le({w_}, 0n), +vz: T.Le({vi}, 0n), +ov_: {C[ov_i[2:]]}, +of_c: Fits(Sk{{a1, a2, f}}), +of_s: Fits(Sk{{s1, s2, h}}), +bk: {BAKED}, {comps(('sh',ov_i[2:],d_i[2:])).replace('IDn',f'{i}n')}) -> {LOOP('u', f'puth{i+1}(o, {puta})')}:
  match o:
    case Ov{{+ax, +sx, +mx, +px, +tx, +bx, +nx, +rx}}:
      {fitpat}
      (+kx, +j1) = bk
      (+tx1, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4a) = j3
      (+oo_, +j4) = j4a
      (+wk, +j5) = j4
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+r, +i3) = i2
      (+ra, +i4) = i3
      (+ra1, +ra2) = ra
      (+rs_, +i5) = i4
      (+rs1, +rs2) = rs_
      (+rg, +i6) = i5
      (+rg1, +rg2) = rg
      (+rc, +i7) = i6
      (+rc1, +rc2) = rc
      (+ot, +dd) = i7
      (+why, +j6) = j5
      (+sh, +j7) = j6
      (+more, +j8) = j7
      (+due, +wok) = j8
      +dd1 = {{oven_did(t, {pz}, {p_}, {c_}, {w_}, {vi}, wx, px, vz, ov_, dd) : Did(t, wx, {pz}, px)}}
      +fit_c = {{{fc} : Fits({sk('ax',oa,'f')})}}
      +fit_s = {{{fs} : Fits({sk('sx',os_,'h')})}}
      {new}
''')
    vis=f"vis{i}({Z}, K.gain_of(t), K.full_of(t), e1, e2, tk, done, rs, sold, lost)"
    two,ev,tn=('False{}','e1','t1') if S1 else ('True{}','e2','t2')
    mel=f"msmelt(tk, {a}, {s_}, {m_}, {p_}, {tn}, K.gain_of(t), K.full_of(t), {two}, {ev}, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, rs)"
    shi='k_sh' if S1 else f"shop_swap(m, dm, ov, q, k, {D3}, tt, m1, m2, c1, c2, {S}, bo, lo, k_sh)"
    po='p2' if S1 else 'p1'
    pzo="p02" if S1 else "p01"
    ovc=lambda p,c,w,v,k_: f"oven_clk(t, {pz if p==p_ else pzo}, {p}, {c}, {w}, {v}, {k_})"
    P(f'''
def loop{i}({COMMON}, +e1: Bool, +e2: Bool, {HY(i)}) -> {LOOP('u', vis)}:
{destr()}  bake{i}({mel}, {COMMONA}, {GA}, oven_none(t, {pz}, {p_}, {c_}, {w_}, {vi}, ord_first{i}(1n+{OA}, od), {ov_i}), ord_first{i}(1n+{OA}, od), {ov_i},
    line_fits(m, l, hc, jc, gc, Sk{{a1, a2, f}}, bc, lc, ec, {H}, {D6}, k_lc), line_fits(m, l, hs, js, gs, Sk{{s1, s2, h}}, bs, ls, es, {H}, {D7}, k_ls),
    kiln_ok(tk, {a}, {s_}, t, m, dm, ov, q, k, {D3}, tt, {om}, {oc}, {S}, {m_}, {p_}, {c_}, bo, no, rs, lo, {tn}, {two}, {ev}, {ovc(p_,c_,w_,vi,ov_i)}, K.clk_le(t, {oc}, {po}, {ovc(po,oc,ow,vo,ov_o)}),
      ord_low3(1n+u, bo, no, bc, nc, bs, ns, done, {i}n <> rs, od), q4, q0, {shi}),
    {compsa(('sh',ov_i[2:],d_i[2:]))})
''')
P(f'''
# Any block's update.
def visit_ok(i: Nat, {COMMON}, +e1: Bool, +e2: Bool, +hy: {LOOP('1n+u', f'St{{{Z}, done, i <> rs, sold, lost}}')}) -> {LOOP('u', f'mvis(i, {Z}, K.gain_of(t), K.full_of(t), e1, e2, tk, done, rs, sold, lost)')}:
  match i:
'''+''.join(f"    case {i}n:\n      "+(f'loop{i}({COMMONA}, e1, e2, hy)' if i<2 else f"loop{i}({ {3:'bo',6:'bc',7:'bs'}[i]}, {PA}, {FACTA}, u, {FAn({3:'bo',6:'bc',7:'bs'}[i])}, done, rs, sold, lost, hy)" if i in (3,6,7) else f'rs{i}(Nat.is_eq(nap(n{i}), 60n), {COMMONA}, hy)' if i in (8,9) else f'loop{i}({COMMONA}, hy)')+'\n' for i in range(11))+f'''    case 11n+(+j):
{destr(ind='      ')}      (o0, +r0) = od
      (o1, +r1) = r0
      (o3, +r2) = r1
      (o6, +r3) = r2
      (o7, +r4) = r3
      (+hb, r5) = r4
      is_clash({LOOP('u', f'mvis(11n+j, {Z}, K.gain_of(t), K.full_of(t), e1, e2, tk, done, rs, sold, lost)')}, hb)

# When the loop is through: nobody is left.
def Through({PB}, x: St) -> Data:
  match x:
    case St{{+z, +done, Nil{{}}, +sold, +lost}}:
      {LOOP('0n','St{z, done, Nil{}, sold, lost}')}
    case St{{z, done, Con{{i, r}}, sold, lost}}:
      {{False{{}} == True{{}} : Bool}}

def through_ok({PB}, +u: Nat, {FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hy: {LOOP('u', f'St{{{Z}, done, Nil{{}}, sold, lost}}')}) -> {LOOP('0n', f'St{{{Z}, done, Nil{{}}, sold, lost}}')}:
{destr()}  (+o0, +r0) = od
  (+o1, +r1) = r0
  (+o3, +r2) = r1
  (+o6, +r3) = r2
  (+o7, +r4) = r3
  (+hb, +r5) = r4
  (+hn, hu) = r5
  {result(od='(o0, (o1, (o3, (o6, (o7, (hb, (hn, {==})))))))')}

def run_ok(fuel: Nat, {PB}, {FACT}, +e1: Bool, +e2: Bool, x: St, +hy: {LOOP('fuel','x')}) -> Through({PA}, mrun(fuel, K.gain_of(t), K.full_of(t), e1, e2, tk, x)):
  match fuel x:
    case 0n St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
      hy
    case 0n St{{{ZP}, +done, Con{{+i, +rs}}, +sold, +lost}}:
{destr(ind='      ')}      (o0, +r0) = od
      (o1, +r1) = r0
      (o3, +r2) = r1
      (o6, +r3) = r2
      (o7, +r4) = r3
      (hb, +r5) = r4
      (hn, +hu) = r5
      is_clash(Through({PA}, St{{{Z}, done, i <> rs, sold, True{{}}}}), hu)
    case 1n+(+k) St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
      through_ok({PA}, 1n+k, {FA}, done, sold, lost, hy)
    case 1n+(+k) St{{{ZP}, +done, Con{{+i, +rs}}, +sold, +lost}}:
      run_ok(k, {PA}, {FACTA}, e1, e2, mvis(i, {Z}, K.gain_of(t), K.full_of(t), e1, e2, tk, done, rs, sold, lost), visit_ok(i, {PA}, {FACTA}, k, {FA}, done, rs, sold, lost, e1, e2, hy))
''')
NOTE='''# What holds after each update of a tick in the 2x6 with two mixers, in any order of the
# updates (run_ok): the lines hold what the feeds left, the mixers did two ticks of work or
# there is a reason, and the blast compound gets out.
# Written by explore/blast/two/loop.py.'''
if __name__=='__main__':
    write('BlastPairLoop',NOTE,[('Ov1','BlastPairOven'),('Ln','BlastPairLine'),('Pair','BlastPair'),('Two','TwoRuns')],'\n'.join(o),[('K','BlastClock')])
