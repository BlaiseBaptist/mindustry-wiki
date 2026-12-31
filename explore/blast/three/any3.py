#!/usr/bin/env python3
"""Writes model/BlastTrioAny.bend: the 6x3 with three mixers keeps up for ever, whatever comes. After ../two/any.py."""
from loop3 import Z,ZP,o,sub,tup,write,C,V
from tick3 import STATE,GHN,CC,H0
import re
o.clear()
P=o.append
UP=f'U{{{ZP}, +order, +v1, +v2, +clock, +warm, +fault}}'; UX=f'U{{{Z}, order, v1, v2, clock, warm, fault}}'
GH=GHN; GHA=', '.join(GH)
SC=list(STATE)
def opn(src,last,ind='  '):
    r='';cur=src
    for i,g in enumerate(GH):
        n=last if i==len(GH)-1 else f'g_{i}'
        r+=f'{ind}(+{g}, +{n}) = {cur}\n'; cur=n
    return r
def sts(src,ind='  '):
    r='';cur=src
    for i,g in enumerate(SC[:-1]):
        n=SC[-1] if i==len(SC)-2 else f'i_{i}'
        r+=f'{ind}(+{g}, +{n}) = {cur}\n'; cur=n
    return r
APT="+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool"; APS="a1, a2, a3, fl, s1, s2, s3, fs"
KT="+k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick"; KA_="k1, k2, k3, o1, o2, n10, n11, e, t"
KX_="Kl{m1, p1, t1}, Kl{m2, p2, t2}, Kl{m3, p3, t3}, Bl{b3, lo3, n3}, Bl{b4, lo4, n4}, n10, n11, e, B.tick_of(B.later(clock), warm)"
M2T=f"+ls: U32, +v1: Nat, {APT}, +bl: Bl, {KT}, +now: Nat, +fault: Bool"
M2A=f"ls, v1, {APS}, bl, {KA_}, now, fault"
M1T=f"+ll: U32, {APT}, +b9: Pos, +lo9: U32, +n9: Nat, {KT}, +r2: R.Rate, +v2: Nat, +now: Nat, +fault: Bool"
M1A=f"ll, {APS}, Bl{{b9, lo9, n9}}, {KA_}, r2, v2, now, fault"
M1P=f"ll, {APS}, b9, lo9, n9, {KA_}, r2, v2, now, fault"
M12=f"lo9, v1, {APS}, Bl{{b8, ll, n8}}, {KA_}, now, fault"
M1U=f"lo8, {APS}, b9, lo9, n9, {KX_}, rb_(bb), v2, B.later(clock), fault"
SX='St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b9, ls, n9}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}}'
TOCK='tock(t, e, x, u)'
PL='plant_of(e, q1, q2, nm)'; PL0=PL.replace('nm','0n'); PLT=PL.replace('nm','10n')
UP2='U{'+re.sub(r'\+(\w+)',r'+y_\1',ZP)+', +y_order, +y_v1, +y_v2, +y_clock, +y_warm, +y_fault}'
UZ='U{z, order, v1, v2, clock, warm, fault}'
FE='Tr.feeds2(rb_(An.b1_of(x)), rb_(An.b2_of(x)))'; PF=lambda n: f'G.Plant{{Tr.parts(e), {FE}, {n}}}'
ST=lambda u: f'Tr.state({u})'
N1='u_of(tock(t, e, x, u))'
D1=f'due_of(v1_of({N1}), ga, da, An.b1_of(x), oa)'; D2=f'due_of(v2_of({N1}), gb, db, An.b2_of(x), ob)'
TOCK_N,N1_N,D1_N,D2_N=[re.sub(r'\btock\(t,','tock(M.Nominal{},',x) for x in (TOCK,N1,D1,D2)]
TOCK_F,N1_F,D1_F,D2_F=[re.sub(r'\btock\(t,','tock(M.Float{},',x) for x in (TOCK,N1,D1,D2)]
HX='+hl: T.Le(l, Nat.mul(3n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb))'
HA='hl, hn1, hn2, use1, use2'
GX='+ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat'; GA='ga, da, gb, db, oa, ob'
EN='+t: M.Timing, +e: Gear'
P(f'''
def p1_of(u: U) -> U32:
  match u:
    case {UP}:
      p1

def p2_of(u: U) -> U32:
  match u:
    case {UP}:
      p2

def p3_of(u: U) -> U32:
  match u:
    case {UP}:
      p3

def v1_of(u: U) -> Nat:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      v1

def v2_of(u: U) -> Nat:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      v2

# A tick of the short machine with these arrivals.
def tock({EN}, +x: S.Haul, +u: U) -> Tk:
  mtick(e, rb_(An.b1_of(x)), rb_(An.b2_of(x)), u)

# The blast compound in the ticks of w.
def sells(w: +List<S.Haul>, {EN}, +u: U) -> Nat:
  match w:
    case Nil{{}}:
      0n
    case Con{{+x, rest}}:
      Nat.add(msold({TOCK}), sells(rest, t, e, {N1}))

# The mixers' ticks of work in the ticks of w, as the law counts them.
def toils(w: +List<S.Haul>, {EN}, +u: U) -> Nat:
  match w:
    case Nil{{}}:
      0n
    case Con{{+x, rest}}:
      Nat.add(L.between({ST('u')}, {ST(N1)}, 10n), toils(rest, t, e, {N1}))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, {EN}, {GX}, +u: U) -> Data:
  match w:
    case Nil{{}}:
      Unit
    case Con{{+x, rest}}:
      M.Both(T.Le({D1}, da), M.Both(T.Le({D2}, db), Owes(rest, t, e, ga, da, gb, db, {D1}, {D2}, {N1})))

# ---- What waits at the inlets after a tick ----

def v1_mt3(st: St, +v1: Nat, +v2: Nat, +now: Nat, +fault: Bool) -> {{v1_of(u_of(mt3(st, v1, v2, now, fault))) == v1 : Nat}}:
  match st:
    case St{{z, done, todo, sold, lost}}:
      {{==}}

def v2_mt3(st: St, +v1: Nat, +v2: Nat, +now: Nat, +fault: Bool) -> {{v2_of(u_of(mt3(st, v1, v2, now, fault))) == v2 : Nat}}:
  match st:
    case St{{z, done, todo, sold, lost}}:
      {{==}}

def v1_mt2(f2: Fd, {M2T}) -> {{v1_of(u_of(mt2(f2, {M2A}))) == v1 : Nat}}:
  match f2:
    case Fd{{+v2, +q2, +b9, +n9, +todo}}:
      v1_mt3(mrun(56n, e, t, {SX}), v1, v2, now, fault)

def v2_mt2(f2: Fd, {M2T}) -> {{v2_of(u_of(mt2(f2, {M2A}))) == lev(f2) : Nat}}:
  match f2:
    case Fd{{+v2, +q2, +b9, +n9, +todo}}:
      v2_mt3(mrun(56n, e, t, {SX}), v1, v2, now, fault)

def v1_mt1(f1: Fd, {M1T}) -> {{v1_of(u_of(mt1(f1, {M1A}))) == lev(f1) : Nat}}:
  match f1:
    case Fd{{+v1, +q1, +b8, +n8, +todo}}:
      v1_mt2(mfill(9n, U32.is_le(M.gap(), lo9), R.num(r2), R.den(r2), v2, b9, n9, todo), {M12})

def all2_of(f1: Fd, {M1T.replace('+r2: R.Rate','+bb: Bool')}, +gb: Nat, +db: Nat, +ob: Nat, +ok: T.Le(due_of(v2_of(u_of(mt1(f1, {M1A.replace(', r2,',', rb_(bb),')}))), gb, db, bb, ob), db)) -> All2(f1, gb, db, bb, ob, v2, b9, lo9, n9):
  match f1:
    case Fd{{+v1, +q1, +b8, +n8, +todo}}:
      %v2_mt2(mfill(9n, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo), {M12}) : T.Le(due_of(_, gb, db, bb, ob), db)
      ok

# ---- From tick to tick ----

# The state with some ledger. W: the work so far, as the law counts it.
def Good(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +u: U) -> Data:
  Sigma<&2, &2, Nat, +wk => M.Both(An.Pays(t, wk, W), {''.join(f'Sigma<&2, &2, Nat, +{g} => ' for g in GH)}State(t, m, l, dm, da, db, oa, ob, s0, wk, {GHA}, u){'>'*len(GH)})>

def pays_sum(+w1: Nat, +w2: Nat, +w3: Nat, +wk: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +W: Nat, +h1: T.Le(w1, x1), +h2: T.Le(w2, x2), +h3: T.Le(w3, x3), +hw: T.Le(wk, W)) -> T.Le(Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(Nat.add(x1, Nat.add(x2, Nat.add(x3, 0n))), W)):
  @lin{{(W1 + (W2 + W3)) + WK <= (X1 + (X2 + (X3 + 0))) + WW ;; W1: w1 ;; W2: w2 ;; W3: w3 ;; WK: wk ;; X1: x1 ;; X2: x2 ;; X3: x3 ;; WW: W ;; W1 <= X1 := h1 ;; W2 <= X2 := h2 ;; W3 <= X3 := h3 ;; WK <= WW := hw}}@

def pays_three(+w1: Nat, +w2: Nat, +w3: Nat, +a1: U32, +a2: U32, +a3: U32, +b1: U32, +b2: U32, +b3: U32, +wk: Nat, +W: Nat, +hw: M.Both(Did(M.Float{{}}, w1, a1, b1), M.Both(Did(M.Float{{}}, w2, a2, b2), Did(M.Float{{}}, w3, a3, b3))), +hp: T.Le(wk, W)) -> T.Le(Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(Nat.add(M.ones(U32.is_eq(b1, L.paced(13421773, 1073741824, a1))), Nat.add(M.ones(U32.is_eq(b2, L.paced(13421773, 1073741824, a2))), Nat.add(M.ones(U32.is_eq(b3, L.paced(13421773, 1073741824, a3))), 0n))), W)):
  (+d1, +d23) = hw
  (+d2, +d3) = d23
  pays_sum(w1, w2, w3, wk, M.ones(U32.is_eq(b1, L.paced(13421773, 1073741824, a1))), M.ones(U32.is_eq(b2, L.paced(13421773, 1073741824, a2))), M.ones(U32.is_eq(b3, L.paced(13421773, 1073741824, a3))), W, An.did_counts(w1, a1, b1, d1), An.did_counts(w2, a2, b2, d2), An.did_counts(w3, a3, b3, d3), hp)

def pays_on(t: M.Timing, u: U, z: Z, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +w1: Nat, +w2: Nat, +w3: Nat, +wk: Nat, +W: Nat, +nf: {{fault == False{{}} : Bool}}, hw: Worked(t, p1_of(u), p2_of(u), p3_of(u), w1, w2, w3, z), hp: An.Pays(t, wk, W)) ->
    An.Pays(t, Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(L.between({ST('u')}, {ST(UZ)}, 10n), W)):
  match t:
    case M.Nominal{{}}:
      Unit{{}}
    case M.Float{{}}:
      match u z:
        case {UP2} {ZP}:
          %Equal.sym(Bool, fault, False{{}}, nf) : T.Le(Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(M.deliver(_, Nat.add(M.ones(U32.is_eq(p1, L.paced(13421773, 1073741824, y_p1))), Nat.add(M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, y_p2))), Nat.add(M.ones(U32.is_eq(p3, L.paced(13421773, 1073741824, y_p3))), 0n)))), W))
          pays_three(w1, w2, w3, y_p1, y_p2, y_p3, p1, p2, p3, wk, W, hw, hp)

def no_fault(u: U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +wk: Nat, {', '.join(f'+{g}: Nat' for g in GH)}, +hy: State(t, m, l, dm, da, db, oa, ob, s0, wk, {GHA}, u)) -> {{fault_of(u) == False{{}} : Bool}}:
  match u:
    case {UP}:
{sts('hy','      ')}      fo

# A tick, with the work before it.
def Moved(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +W: Nat, +p01: U32, +p02: U32, +p03: U32, +r: Tk) -> Data:
  Sigma<&2, &2, Nat, +wk => M.Both(An.Pays(t, wk, W), Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, p01, p02, p03, r))>

def next_of(r: Tk, +u: U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +W: Nat, +hm: Moved(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, W, p1_of(u), p2_of(u), p3_of(u), r)) ->
    Good(t, m, l, Nat.add(l, dm), da, db, due_of(v1_of(u_of(r)), ga, da, ba, oa), due_of(v2_of(u_of(r)), gb, db, bb, ob), Nat.add(msold(r), s0), Nat.add(L.between({ST('u')}, {ST('u_of(r)')}, 10n), W), u_of(r)):
  match r:
    case Tk{{U{{+z, +order, +v1, +v2, +clock, +warm, +fault}}, +sold}}:
      (+wk, +hp0) = hm
      (+hp, +hy) = hp0
{opn('hy','h_1','      ')}      (+w1, +h_2) = h_1
      (+w2, +h_3) = h_2
      (+w3, +h_4) = h_3
      (+hw, +hz) = h_4
      %An.sold_same(fault, sold, no_fault({UZ}, t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), {GHA}, hz)) :
        Good(t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(_, s0), Nat.add(L.between({ST('u')}, {ST(UZ)}, 10n), W), {UZ})
      (Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), (pays_on(t, u, z, order, v1, v2, clock, warm, fault, w1, w2, w3, wk, W,
        no_fault({UZ}, t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), {GHA}, hz), hw, hp), ({', ('.join(GH)}, hz{')'*len(GH)}))

def goes(u: U, {EN}, +hg: Geared(t, e), +ba: Bool, +bb: Bool, +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +W: Nat, {HX},
  +w1: T.Le(due_of(v1_of(u_of(mtick(e, rb_(ba), rb_(bb), u))), ga, da, ba, oa), da), +w2: T.Le(due_of(v2_of(u_of(mtick(e, rb_(ba), rb_(bb), u))), gb, db, bb, ob), db), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    Moved(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, W, p1_of(u), p2_of(u), p3_of(u), mtick(e, rb_(ba), rb_(bb), u)):
  match u:
    case {UP}:
      (+wk, +g_a) = gd
      (+hp, +g_b) = g_a
{opn('g_b','hy','      ')}      +f1 = {{mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order) : Fd}}
      +ok1 = {{(%v1_mt1(f1, {M1U}) : T.Le(due_of(_, ga, da, ba, oa), da); w1) : T.Le(due_of(lev(f1), ga, da, ba, oa), da)}}
      (wk, (hp, tick_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, hl, e, hg, hn1, hn2, use1, use2, {', '.join(re.findall(r'\+(\w+)',ZP))}, order, v1, v2, clock, warm, fault, {GHA}, ok1,
        all2_of(f1, {M1U.replace('rb_(bb)','bb')}, gb, db, ob, w2), hy)))

# So far no more is owed than is delivered, and 3963 ticks of work: 49 blast compound and a part.
def near_done(u: U, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +gd: Good(M.Nominal{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(80n, s0), 3963n))):
  match u:
    case {UP}:
      (+wk, +g_a) = gd
      (hp, +g_b) = g_a
{opn('g_b','hy','      ')}{sts('hy','      ')}      near_all(ov, m, dm, until(B.later(clock)), ka, kb, m1, m2, m3, size(b3), size(b4), s0, c1, c2, c3, size_most(b3), size_most(b4), K.clk_le(M.Nominal{{}}, c1, p1, ck1), K.clk_le(M.Nominal{{}}, c2, p2, ck2), K.clk_le(M.Nominal{{}}, c3, p3, ck3), rma, rmb, debt, oo)

def near_all(+ov: Nat, +m: Nat, +dm: Nat, +q: Nat, +ka: Nat, +kb: Nat, +m1: Nat, +m2: Nat, +m3: Nat, +n3: Nat, +n4: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +h3: T.Le(n3, 3n), +h4: T.Le(n4, 3n), +l1: T.Le(c1, 79n), +l2: T.Le(c2, 79n), +l3: T.Le(c3, 79n),
  +rma: Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), c1), +rmb: Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3), +debt: Owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(80n, Nat.add(s0, Nat.add(Nat.add(n3, n4), Nat.add(m1, Nat.add(m2, m3))))), Nat.add(2477n, ov))), +oo: T.Le(ov, 0n)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(80n, s0), 3963n))):
  near_owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(80n, Nat.add(s0, Nat.add(Nat.add(n3, n4), Nat.add(m1, Nat.add(m2, m3))))), Nat.add(2477n, ov)), Nat.add(Nat.mul(80n, s0), 3963n),
    @lin{{80*(SS + ((N3 + N4) + (M1 + MR))) + (2477 + OV) <= 80*SS + 3963 ;; OV: ov ;; OV <= 0 := oo ;; SS: s0 ;; N3: n3 ;; N4: n4 ;; M1: m1 ;; MR: Nat.add(m2, m3) ;; N3 <= 3 := h3 ;; N4 <= 3 := h4 ;; 80*M1 <= 414 := wait_few_a(q, ka, m1, c1, l1, rma) ;; 80*MR <= 592 := wait_few_b(q, kb, Nat.add(m2, m3), c2, c3, l2, l3, rmb)}}@, debt)

# Little blast compound waits in the mixers.
def wait_few_a(+q: Nat, +k: Nat, +mi: Nat, +c: Nat, +le: T.Le(c, 79n), +h: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c)) -> T.Le(Nat.mul(80n, mi), 414n):
  match h:
    case Inl{{+z}}:
      @lin{{80*O0 <= 414 ;; O0: mi ;; K: k ;; K + 3*O0 <= 0 := z}}@
    case Inr{{+z}}:
      @lin{{80*O0 <= 414 ;; O0: mi ;; K: k ;; Q: q ;; C: c ;; (Q + 5*(K + 3*O0)) + 10 <= C := z ;; C <= 79 := le}}@

def wait_few_b(+q: Nat, +k: Nat, +mi: Nat, +c: Nat, +d: Nat, +lc: T.Le(c, 79n), +ld: T.Le(d, 79n), +h: Room_b(q, Nat.add(k, Nat.mul(2n, mi)), c, d)) -> T.Le(Nat.mul(80n, mi), 592n):
  match h:
    case Inl{{+z}}:
      @lin{{80*O0 <= 592 ;; O0: mi ;; K: k ;; K + 2*O0 <= 0 := z}}@
    case Inr{{Inl{{+z}}}}:
      @lin{{80*O0 <= 592 ;; O0: mi ;; K: k ;; Q: q ;; C: c ;; (Q + 5*(K + 2*O0)) + 15 <= C := z ;; C <= 79 := lc}}@
    case Inr{{Inr{{Inl{{+z}}}}}}:
      @lin{{80*O0 <= 592 ;; O0: mi ;; K: k ;; Q: q ;; C: d ;; (Q + 5*(K + 2*O0)) + 15 <= C := z ;; C <= 79 := ld}}@
    case Inr{{Inr{{Inr{{(+z, +y)}}}}}}:
      @lin{{80*O0 <= 592 ;; O0: mi ;; K: k ;; Q: q ;; C: c ;; (Q + 5*(K + 2*O0)) + 5 <= C := z ;; C <= 79 := lc}}@

# Under Float timing: than is worked, and 2240 ticks.
def near_work(u: U, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +gd: Good(M.Float{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) -> T.Le(dm, Nat.mul(m, Nat.add(W, 2240n))):
  match u:
    case {UP}:
      (+wk, +g_a) = gd
      (+hp, +g_b) = g_a
{opn('g_b','hy','      ')}{sts('hy','      ')}      work_owe(m, dm, ov, {H0}, {CC}, wk, W, hp, debt, tot)

def work_owe(+m: Nat, +dm: Nat, +ov: Nat, +x: Nat, +c: Nat, +wk: Nat, +W: Nat, +hp: T.Le(wk, W), +debt: Owe(m, dm, c, Nat.add(Nat.mul(80n, x), Nat.add(2477n, ov))), +tot: Total(wk, c, x, ov)) -> T.Le(dm, Nat.mul(m, Nat.add(W, 2240n))):
  (t1, +t2) = tot
  @lin{{DM <= Y ;; DM: dm ;; MC: Nat.mul(m, c) ;; Q0: Nat.mul(m, Nat.add(Nat.mul(80n, x), Nat.add(2477n, ov))) ;; Q1: Nat.mul(m, Nat.add(Nat.add(W, 2240n), c)) ;; Y: Nat.mul(m, Nat.add(W, 2240n)) ;; DM + MC <= Q0 := debt ;;
    Q0 <= Q1 := mul_up(m, Nat.add(Nat.mul(80n, x), Nat.add(2477n, ov)), Nat.add(Nat.add(W, 2240n), c), @lin{{80*XX + (2477 + OV) <= (WW + 2240) + C ;; XX: x ;; WW: W ;; C: c ;; WK: wk ;; WK <= WW := hp ;; (80*XX + OV) + 237 <= WK + C := t2}}@) ;;
    Q1 <= Y + MC := same_l(Nat.mul(m, Nat.add(Nat.add(W, 2240n), c)), Nat.add(Nat.mul(m, Nat.add(W, 2240n)), Nat.mul(m, c)), split_mul(m, Nat.add(W, 2240n), c))}}@

def near_owe(+m: Nat, +dm: Nat, +a: Nat, +b: Nat, +b1: Nat, +le: T.Le(b, b1), +h: Owe(m, dm, a, b)) -> T.Le(dm, Nat.mul(m, b1)):
  @lin{{DM <= Y ;; DM: dm ;; AA: Nat.mul(m, a) ;; BB: Nat.mul(m, b) ;; Y: Nat.mul(m, b1) ;; DM + AA <= BB := h ;; BB <= Y := mul_up(m, b, b1, le)}}@

# ---- For ever ----

# After w what is delivered is behind by no more than 3963 ticks of a mixer's work, whatever comes.
def beh(w: +List<S.Haul>, +e: Gear, +hg: Geared(M.Nominal{{}}, e), +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +W: Nat, +u: U, {HX}, +ow: Owes(w, M.Nominal{{}}, e, {GA}, u), +gd: Good(M.Nominal{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(sells(w, M.Nominal{{}}, e, u), s0)), 3963n))):
  match w:
    case Nil{{}}:
      @lin{{DM + Z0 <= Y ;; DM: dm ;; Z0: Nat.mul(l, 0n) ;; Y: Nat.mul(m, Nat.add(Nat.mul(80n, s0), 3963n)) ;; Z0 <= 0 := A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)) ;; DM <= Y := near_done(u, m, l, dm, da, db, oa, ob, s0, W, gd)}}@
    case Con{{+x, +rest}}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {{next_of({TOCK_N}, u, M.Nominal{{}}, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, W, goes(u, M.Nominal{{}}, e, hg, An.b1_of(x), An.b2_of(x), m, l, dm, {GA}, s0, W, {HA}, w1, w2, gd)) :
        Good(M.Nominal{{}}, m, l, Nat.add(l, dm), da, db, {D1_N}, {D2_N}, Nat.add(msold({TOCK_N}), s0), Nat.add(L.between({ST('u')}, {ST(N1_N)}, 10n), W), {N1_N})}}
      +r = {{beh(rest, e, hg, m, l, Nat.add(l, dm), ga, da, gb, db, {D1_N}, {D2_N}, Nat.add(msold({TOCK_N}), s0), Nat.add(L.between({ST('u')}, {ST(N1_N)}, 10n), W), {N1_N}, {HA}, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(sells(rest, M.Nominal{{}}, e, {N1_N}), Nat.add(msold({TOCK_N}), s0))), 3963n)))}}
      step_sum(m, l, dm, S.ticks(rest), msold({TOCK_N}), sells(rest, M.Nominal{{}}, e, {N1_N}), s0, r)

def step_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 3963n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 3963n))):
  @lin{{DM + L1 <= Y1 ;; DM: dm ;; LL: l ;; L0: Nat.mul(l, n) ;; L1: Nat.mul(l, 1n+n) ;; Y0: Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 3963n)) ;; Y1: Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 3963n)) ;;
    L1 <= LL + L0 := A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)) ;; (LL + DM) + L0 <= Y0 := h ;;
    Y0 <= Y1 := mul_up(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 3963n), Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 3963n), @lin{{80*(BB + (AA + SS)) + 3963 <= 80*((AA + BB) + SS) + 3963 ;; AA: a ;; BB: b ;; SS: s0}}@)}}@

# After w the mixers' work is behind by no more than 2240 ticks of a mixer's work, whatever comes.
def toil(w: +List<S.Haul>, +e: Gear, +hg: Geared(M.Float{{}}, e), +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +W: Nat, +u: U, {HX}, +ow: Owes(w, M.Float{{}}, e, {GA}, u), +gd: Good(M.Float{{}}, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.add(toils(w, M.Float{{}}, e, u), W), 2240n))):
  match w:
    case Nil{{}}:
      @lin{{DM + Z0 <= Y ;; DM: dm ;; Z0: Nat.mul(l, 0n) ;; Y: Nat.mul(m, Nat.add(W, 2240n)) ;; Z0 <= 0 := A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)) ;; DM <= Y := near_work(u, m, l, dm, da, db, oa, ob, s0, W, gd)}}@
    case Con{{+x, +rest}}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {{next_of({TOCK_F}, u, M.Float{{}}, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, W, goes(u, M.Float{{}}, e, hg, An.b1_of(x), An.b2_of(x), m, l, dm, {GA}, s0, W, {HA}, w1, w2, gd)) :
        Good(M.Float{{}}, m, l, Nat.add(l, dm), da, db, {D1_F}, {D2_F}, Nat.add(msold({TOCK_F}), s0), Nat.add(L.between({ST('u')}, {ST(N1_F)}, 10n), W), {N1_F})}}
      +r = {{toil(rest, e, hg, m, l, Nat.add(l, dm), ga, da, gb, db, {D1_F}, {D2_F}, Nat.add(msold({TOCK_F}), s0), Nat.add(L.between({ST('u')}, {ST(N1_F)}, 10n), W), {N1_F}, {HA}, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.add(toils(rest, M.Float{{}}, e, {N1_F}), Nat.add(L.between({ST('u')}, {ST(N1_F)}, 10n), W)), 2240n)))}}
      toil_sum(m, l, dm, S.ticks(rest), L.between({ST('u')}, {ST(N1_F)}, 10n), toils(rest, M.Float{{}}, e, {N1_F}), W, r)

def toil_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 2240n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.add(Nat.add(a, b), s0), 2240n))):
  @lin{{DM + L1 <= Y1 ;; DM: dm ;; LL: l ;; L0: Nat.mul(l, n) ;; L1: Nat.mul(l, 1n+n) ;; Y0: Nat.mul(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 2240n)) ;; Y1: Nat.mul(m, Nat.add(Nat.add(Nat.add(a, b), s0), 2240n)) ;;
    L1 <= LL + L0 := A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)) ;; (LL + DM) + L0 <= Y0 := h ;;
    Y0 <= Y1 := mul_up(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 2240n), Nat.add(Nat.add(Nat.add(a, b), s0), 2240n), @lin{{(BB + (AA + SS)) + 2240 <= ((AA + BB) + SS) + 2240 ;; AA: a ;; BB: b ;; SS: s0}}@)}}@

# The start.
def store0(+m: Nat, +l: Nat, +p: Nat) -> Store(m, l, p, 0n, 0n, 0n, Pot{{0n, 0n, 0n, False{{}}}}, P0{{}}, M.one(), 0n, 237n):
  (({{==}}, ({{==}}, {{==}})), (A.zero_le(Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, 0n), 0n))), (A.zero_le(Nat.mul(400n, m)), ((Unit{{}}, (low_one(), Unit{{}})), (Unit{{}},
    Inl{{@lin{{0 + x1 <= 400*M1 + 8*LL ;; M1: m ;; LL: l ;; x1: Nat.mul(l, 1n) ;; x1 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))

def good0(+t: M.Timing, +m: Nat, +l: Nat, +da: Nat, +db: Nat) -> Good(t, m, l, 0n, da, db, 0n, 0n, 0n, 0n, u0()):
  {tup(['0n','An.pays0(t)']+['79n']*3+['0n']*9+['K.clk0(t)']*3+['(A.zero_le(da), Inr{{==}})','(A.zero_le(db), Inr{{==}})','store0(m, l, da)','store0(m, l, db)','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','Inr{{==}}',
    'far_empty(0n)','Inl{{==}}','Inl{{==}}','far_s_empty(0n)','Inl{{==}}','Inl{{==}}','mul_up(m, 237n, 2477n, {==})','K.over_none(t)','({==}, {==})','{==}',tup(['({==}, {==})']*3+['Inl{({==}, ({==}, {==}))}']*4+['{==}','{==}','{==}'])])}

# The mixers' lists hold their own outlet belt, whatever the luck.
def nth_drop(cs: +List<Nat>, n: Nat, +x: +List<Nat>, +h: M.Yes(has0(cs))) -> Either<&2, &2, M.Yes(has0(cons_n(nth_n(cs, n), x))), M.Yes(has0(drop_n(cs, n)))>:
  match cs n:
    case Nil{{}} +n:
      is_clash(Either<&2, &2, M.Yes(has0(cons_n(None{{}}, x))), M.Yes(has0(Nil{{}}))>, h)
    case Con{{0n, Nil{{}}}} n:
      Inl{{{{==}}}}
    case Con{{1n+a, Nil{{}}}} n:
      is_clash(Either<&2, &2, M.Yes(has0(cons_n(Some{{1n+a}}, x))), M.Yes(has0(Nil{{}}))>, h)
    case Con{{0n, Con{{b, r}}}} 0n:
      Inl{{{{==}}}}
    case Con{{1n+a, Con{{b, r}}}} 0n:
      Inr{{h}}
    case Con{{0n, Con{{b, r}}}} 1n+n:
      Inr{{{{==}}}}
    case Con{{1n+a, Con{{+b, +r}}}} 1n+(+n):
      nth_drop(Con{{b, r}}, n, x, h)

def skip0(w: Maybe<&2, Nat>, +x: +List<Nat>, +h: M.Yes(has0(x))) -> M.Yes(has0(cons_n(w, x))):
  match w:
    case None{{}}:
      h
    case Some{{0n}}:
      {{==}}
    case Some{{1n+a}}:
      h

def perm0.at(+w: Maybe<&2, Nat>, +x: +List<Nat>, +d: Bool, +h: Either<&2, &2, M.Yes(has0(cons_n(w, x))), M.Yes(d)>, +i: Either<&2, &2, M.No(d), M.Yes(has0(x))>) -> M.Yes(has0(cons_n(w, x))):
  match h i:
    case Inl{{a}} i:
      a
    case Inr{{+a}} Inl{{+b}}:
      is_clash(M.Yes(has0(cons_n(w, x))), Equal.trans(Bool, False{{}}, d, True{{}}, Equal.sym(Bool, d, False{{}}, b), a))
    case Inr{{+a}} Inr{{+b}}:
      skip0(w, x, b)

def held0(b: Bool, +cs: +List<Nat>, +e: {{has0(cs) == b : Bool}}) -> Either<&2, &2, M.No(has0(cs)), M.Yes(has0(cs))>:
  match b:
    case True{{}}:
      Inr{{e}}
    case False{{}}:
      Inl{{e}}

def perm_or(codes: +List<Nat>, +cs: +List<Nat>) -> Either<&2, &2, M.No(has0(cs)), M.Yes(has0(perm(codes, cs)))>:
  match codes:
    case Nil{{}}:
      held0(has0(cs), cs, {{==}})
    case Con{{+c, +r}}:
      perm_or.at(cs, held0(has0(cs), cs, {{==}}), c, r, perm_or(r, drop_n(cs, c)))

def perm_or.at(+cs: +List<Nat>, +h: Either<&2, &2, M.No(has0(cs)), M.Yes(has0(cs))>, +c: Nat, +r: +List<Nat>, +i: Either<&2, &2, M.No(has0(drop_n(cs, c))), M.Yes(has0(perm(r, drop_n(cs, c))))>) ->
    Either<&2, &2, M.No(has0(cs)), M.Yes(has0(cons_n(nth_n(cs, c), perm(r, drop_n(cs, c)))))>:
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{perm0.at(nth_n(cs, c), perm(r, drop_n(cs, c)), has0(drop_n(cs, c)), nth_drop(cs, c, perm(r, drop_n(cs, c)), a), i)}}

def perm0(+codes: +List<Nat>, +cs: +List<Nat>, +h: M.Yes(has0(cs))) -> M.Yes(has0(perm(codes, cs))):
  perm0.end(cs, perm(codes, cs), h, perm_or(codes, cs))

def perm0.end(+cs: +List<Nat>, +x: +List<Nat>, +h: M.Yes(has0(cs)), +i: Either<&2, &2, M.No(has0(cs)), M.Yes(has0(x))>) -> M.Yes(has0(x)):
  match i:
    case Inl{{+b}}:
      is_clash(M.Yes(has0(x)), Equal.trans(Bool, False{{}}, has0(cs), True{{}}, Equal.sym(Bool, has0(cs), False{{}}, b), h))
    case Inr{{b}}:
      b

def geared(t: M.Timing, l: B.Luck) -> Geared(t, gear(t, l)):
  match t l:
    case M.Float{{}} B.Luck{{+o, u}}:
      ({{==}}, ({{==}}, (perm0(B.row_at(o, 0n), [1n, 0n, 2n, 3n], {{==}}), (perm0(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n], {{==}}), perm0(B.row_at(o, 2n), [1n, 0n, 2n], {{==}})))))
    case M.Nominal{{}} B.Luck{{+o, u}}:
      ({{==}}, ({{==}}, (perm0(B.row_at(o, 0n), [1n, 0n, 2n, 3n], {{==}}), (perm0(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n], {{==}}), perm0(B.row_at(o, 2n), [1n, 0n, 2n], {{==}})))))

# ---- The model and the short machine, with arrivals ----

# nm: the maker whose work is counted.
def plant_of(+e: Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat) -> G.Plant:
  G.Plant{{Tr.parts(e), Tr.feeds2(q1, q2), nm}}

def run_of({EN}, +x: S.Haul, +u: U) -> Run:
  Run{{Env{{e, rb_(An.b1_of(x)), rb_(An.b2_of(x))}}, u}}

def after0_eq({EN}, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +u: U) -> {{L.after({PL0}, x, {ST('u')}) == {ST(N1)} : G.State}}:
  %Equal.sym(G.Live, G.step(Tr.emb(run_of(t, e, x, u))), Tr.emb(Tr.mstep(run_of(t, e, x, u))), Tr.step_eq(run_of(t, e, x, u))) : {{L.live_state(_) == {ST(N1)} : G.State}}
  {{==}}

# The gauge changes nothing in a tick.
def past(r: G.After, +a: G.Plant, +b: G.Plant) -> {{L.live_state(G.after(a, r)) == L.live_state(G.after(b, r)) : G.State}}:
  match r:
    case G.After{{s, sold}}:
      {{==}}

def tick_free(u: U, +ps: +List<G.Part>, +fs: +List<G.Feed>, +nm: Nat) -> {{G.tick(G.Plant{{ps, fs, nm}}, {ST('u')}) == G.tick(G.Plant{{ps, fs, 0n}}, {ST('u')}) : G.After}}:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      {{==}}

def gauge_free(+u: U, {EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul) -> {{L.after({PL}, x, {ST('u')}) == L.after({PL0}, x, {ST('u')}) : G.State}}:
  %Equal.sym(G.After, G.tick({PF('nm')}, {ST('u')}), G.tick({PF('0n')}, {ST('u')}), tick_free(u, Tr.parts(e), {FE}, nm)) :
    {{L.live_state(G.after({PF('nm')}, _)) == L.after({PL0}, x, {ST('u')}) : G.State}}
  past(G.tick({PF('0n')}, {ST('u')}), {PF('nm')}, {PF('0n')})

def after_eq({EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul, +u: U) -> {{L.after({PL}, x, {ST('u')}) == {ST(N1)} : G.State}}:
  Equal.trans(G.State, L.after({PL}, x, {ST('u')}), L.after({PL0}, x, {ST('u')}), {ST(N1)}, gauge_free(u, t, e, q1, q2, nm, x), after0_eq(t, e, q1, q2, x, u))

def gain_sil(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +u: U) -> {{L.gained(~G.report, w, {PL0}, {ST('u')}) == sells(w, t, e, u) : Nat}}:
  match w:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +rest}}:
      %Equal.sym(G.State, L.after({PL0}, x, {ST('u')}), {ST(N1)}, after_eq(t, e, q1, q2, 0n, x, u)) :
        {{Nat.add(G.report(Tr.emb(run_of(t, e, x, u))), L.gained(~G.report, rest, {PL0}, _)) == sells(Con{{x, rest}}, t, e, u) : Nat}}
      %Equal.sym(Nat, L.gained(~G.report, rest, {PL0}, {ST(N1)}), sells(rest, t, e, {N1}), gain_sil(rest, t, e, q1, q2, {N1})) :
        {{Nat.add(G.report(Tr.emb(run_of(t, e, x, u))), _) == sells(Con{{x, rest}}, t, e, u) : Nat}}
      %Equal.sym(Nat, G.report(Tr.emb(run_of(t, e, x, u))), msold({TOCK}), Tr.glass_eq(run_of(t, e, x, u))) :
        {{Nat.add(_, sells(rest, t, e, {N1})) == sells(Con{{x, rest}}, t, e, u) : Nat}}
      {{==}}

def gain_work(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +u: U) -> {{L.gained(~(y => L.work(y)), w, {PLT}, {ST('u')}) == toils(w, t, e, u) : Nat}}:
  match w:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +rest}}:
      %Equal.sym(G.State, L.after({PLT}, x, {ST('u')}), {ST(N1)}, after_eq(t, e, q1, q2, 10n, x, u)) :
        {{Nat.add(L.between({ST('u')}, _, 10n), L.gained(~(y => L.work(y)), rest, {PLT}, _)) == toils(Con{{x, rest}}, t, e, u) : Nat}}
      %Equal.sym(Nat, L.gained(~(y => L.work(y)), rest, {PLT}, {ST(N1)}), toils(rest, t, e, {N1}), gain_work(rest, t, e, q1, q2, {N1})) :
        {{Nat.add(L.between({ST('u')}, {ST(N1)}, 10n), _) == toils(Con{{x, rest}}, t, e, u) : Nat}}
      {{==}}

# ---- The guarantee on the short machine ----
''')
for i in (1,2):
    P(f'''
def look{i}(x: S.Haul, u: U) -> {{L.look({i-1}n, x, {ST('u')}) == S.Seen{{An.b{i}_of(x), Nat.is_le(5n, v{i}_of(u))}} : S.Seen}}:
  match x:
    case S.Haul{{bs}}:
      match bs:
'''+''.join(f'''        case {c}:
          match u:
            case U{{z, order, v1, v2, clock, warm, fault}}:
              {{==}}
''' for c in (['Nil{}','Con{b, r}'] if i==1 else ['Nil{}','Con{b, Nil{}}','Con{b, Con{b2, r}}'])))
    SN=f'S.Seen{{An.b{i}_of(x), Nat.is_le(5n, v{i}_of({N1}))}}'
    RS=f'L.seen(rest, {i-1}n, {PL}, {ST(N1)})'
    P(f'''
def log{i}({EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul, +rest: +List<S.Haul>, +u: U) -> {{L.seen(Con{{x, rest}}, {i-1}n, {PL}, {ST('u')}) == {SN} <> {RS} : +List<S.Seen>}}:
  %Equal.sym(G.State, L.after({PL}, x, {ST('u')}), {ST(N1)}, after_eq(t, e, q1, q2, nm, x, u)) : {{L.look({i-1}n, x, _) <> L.seen(rest, {i-1}n, {PL}, _) == {SN} <> {RS} : +List<S.Seen>}}
  %Equal.sym(S.Seen, L.look({i-1}n, x, {ST(N1)}), {SN}, look{i}(x, {N1})) : {{_ <> {RS} == {SN} <> {RS} : +List<S.Seen>}}
  {{==}}
''')
def SE(i,w,o_,u): return f'S.settles(L.seen({w}, {i-1}n, {PL}, {ST(u)}), R.Rate{{{"ga, da" if i==1 else "gb, db"}}}, {o_})'
D={1:D1,2:D2}; DD={1:'da',2:'db'}
AND=lambda i: f'Nat.is_le({D[i]}, {DD[i]}), {SE(i,"rest",D[i],N1)}'
P(f'''
def owes_of(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, {GX}, +u: U, +e_1: M.Yes({SE(1,'w','oa','u')}), +e_2: M.Yes({SE(2,'w','ob','u')})) -> Owes(w, t, e, {GA}, u):
  match w:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +rest}}:
      +d1 = {{(%log1(t, e, q1, q2, nm, x, rest, u) : M.Yes(S.settles(_, R.Rate{{ga, da}}, oa)); e_1) : M.Yes({AND(1).replace(', S.settles',' && S.settles',1)})}}
      +d2 = {{(%log2(t, e, q1, q2, nm, x, rest, u) : M.Yes(S.settles(_, R.Rate{{gb, db}}, ob)); e_2) : M.Yes({AND(2).replace(', S.settles',' && S.settles',1)})}}
      (M.left({AND(1)}, d1), (M.left({AND(2)}, d2), owes_of(rest, t, e, q1, q2, nm, ga, da, gb, db, {D1}, {D2}, {N1}, M.right({AND(1)}, d1), M.right({AND(2)}, d2))))

def owes_fair(+w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +u: U, fair: L.Fair([R.Rate{{ga, da}}, R.Rate{{gb, db}}], w, {PL}, {ST('u')})) -> Owes(w, t, e, ga, da, gb, db, 0n, 0n, u):
  +ev = {{An.both_settle({SE(1,'w','0n','u')}, {SE(2,'w','0n','u')}, R.Rate{{ga, da}}, R.Rate{{gb, db}}, w, {PL}, {ST('u')}, {{==}}, {{==}}, fair) : M.Both(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}))}}
  owes_of(w, t, e, q1, q2, nm, ga, da, gb, db, 0n, 0n, u, T.first(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), ev), T.second(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), ev))

# ---- The claim ----

def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(Nat.mul(4n, a), n)), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, Nat.add(s, 0n)), 3963n)))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(1n+p, 3963n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(1n+p, 3963n)))
  +h2 = {{(%A.add_zero(s) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, _), 3963n))); h) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, s), 3963n)))}}
  An.end_four(a, 1n+p, n, s, Nat.mul(1n+p, 3963n), Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 3963n)), A.le_trans(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, s), 3963n)), Nat.mul(3n, Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 3963n))), h2, An.assoc_l(3n, 1n+p, Nat.add(Nat.mul(80n, s), 3963n))),
    same_l(Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 3963n)), Nat.add(Nat.mul(1n+p, Nat.mul(80n, s)), Nat.mul(1n+p, 3963n)), split_mul(1n+p, Nat.mul(80n, s), 3963n)))

def end_W(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(Nat.mul(4n, a), n)), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.add(s, 0n), 2240n)))) -> T.Le(Nat.mul(Nat.mul(80n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(Nat.mul(60n, 1n+p), 2240n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(Nat.mul(80n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(Nat.mul(60n, 1n+p), 2240n)))
  +h2 = {{(%A.add_zero(s) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(_, 2240n))); h) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(s, 2240n)))}}
  An.end_wk(a, 1n+p, n, s, 2240n, h2)

# Three mixers owe at most three ticks of work a tick, at 9 / 4 blast compound a second.
def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{{a, p}}, R.Rate{{9n, 3n}})) -> T.Le(Nat.mul(4n, a), Nat.mul(3n, Nat.mul(3n, 1n+p))):
  @lin{{4*AA <= 3*(3*(1 + P)) ;; AA: a ;; P: p ;; A2: Nat.mul(a, 4n) ;; 4*AA <= A2 := A.le_of_eq(Nat.mul(4n, a), Nat.mul(a, 4n), A.mul_comm(4n, a)) ;; A2 <= 9*(1 + P) := le}}@
''')
RP=lambda t,nm: f'plant_of(gear({t}, l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), {nm})'
RB='+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,\n  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{9n, 3n})'
RA='l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le'
JOB=lambda t: f'G.Job{{Rs.blast_compound(), Tr.three_fed(R.Rate{{cn, cd}}, R.Rate{{sn, sd}}), {t}, l}}'
P(f'''
# The mixers' two numbers are the ones of BlastClock.
def run_same(t: M.Timing, +l: B.Luck, +q1: R.Rate, +q2: R.Rate) -> {{Tr.emb(Tr.run0(t, l, q1, q2)) == Tr.emb(Run{{Env{{gear(t, l), R.per_tick(q1), R.per_tick(q2)}}, u0()}}) : G.Live}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.''')
for t,nm,out,Q,num,K_,sums,gain,end,law_,wrap in (
  ('M.Nominal{}','0n','G.report','out_sold','a','Nat.mul(1n+p, 3963n)','sells','gain_sil','end_K','beh',lambda x:x),
  ('M.Float{}','10n','(y => L.work(y))','out_work','Nat.mul(80n, a)','Nat.mul(Nat.mul(60n, 1n+p), 2240n)','toils','gain_work','end_W','toil',lambda x:f'G.aim(10n, {x})')):
    SL=f'{sums}(w, {t}, gear({t}, l), u0())'; GN=f"L.gained(~{out}, w, {RP(t,nm)}, {ST('u0()')})"; NUM='R.per_tick(R.Rate{a, p})' if Q=='out_sold' else 'R.per_tick(L.times(R.Rate{80n, 0n}, R.Rate{a, p}))'
    RUN=f'Tr.emb(Tr.run0({t}, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}}))'; RUN2=f'Tr.emb(Run{{Env{{gear({t}, l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}})}}, u0()}})'
    SF=lambda x: f'L.sure_from(~{out}, {NUM}, 1n, An.guard(en, ed, fn, fd), {wrap(x)})'
    P(f'''
def {Q}.at(+w: +List<S.Haul>, {RB}, +ow: Owes(w, {t}, gear({t}, l), en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, u0())) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, {GN})), {K_})):
  %Equal.sym(Nat, {GN}, {SL}, {gain}(w, {t}, gear({t}, l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), u0())) :
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), {K_}))
  A.covers_of_le(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, {SL})), {K_}), {end}(a, p, S.ticks(w), {SL},
    {law_}(w, gear({t}, l), geared({t}, l), Nat.mul(3n, 1n+p), Nat.mul(4n, a), 0n, en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, 0n, 0n, u0(), rate_fits(a, p, le), An.low_rate(en, ed, tc), An.low_rate(fn, fd, ts), An.sup_two(a, p, en, ed, hc), An.sup_two(a, p, fn, fd, hs), ow, good0({t}, Nat.mul(3n, 1n+p), Nat.mul(4n, a), An.sixty(ed), An.sixty(fd)))))

def {Q}({RB}) -> {SF(f'G.init({JOB(t)})')}:
  %Equal.sym(G.Live, G.init({JOB(t)}), {RUN}, Tr.init_eq({t}, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : {SF('_')}
  %Equal.sym(G.Live, {RUN}, {RUN2}, run_same({t}, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : {SF('_')}
  ({K_}, +w => fair => {Q}.at(w, {RA},
    owes_fair(w, {t}, gear({t}, l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), {nm}, en, An.sixty(ed), fn, An.sixty(fd), u0(), fair)))
''')
P(f'''
# The 6x3 with three mixers: 18 tiles, cost 172.
def trio() -> U.Print:
  U.Print{{18n, 172n, Tr.three_fed(R.Rate{{9n, 3n}}, R.Rate{{9n, 3n}})}}

def Meets(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(trio())), rs, Rs.blast_compound(), r, G.tiles_of(U.base_of(trio())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.blast_compound(), r, 1n, L.asked(L.supplied(U.base_of(trio()), gs)), U.begin(Rs.blast_compound(), trio(), rs, M.Nominal{{}}, l), U.begin(Rs.blast_compound(), trio(), rs, M.Float{{}}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{9n, 3n}}), +h: Meets([x, y], r), +g: Meets([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{{+a, +p}} R.Rate{{+cn, +cd}} R.Rate{{+sn, +sd}} R.Rate{{+en, +ed}} R.Rate{{+fn, +fd}}:
      (+g1, +g2) = g
      (+hc, +tc) = g1
      (+g3, +g4) = g2
      (+hs, +ts) = g3
      (out_sold(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), (out_work(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), Unit{{}}))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{9n, 3n}}), +h: Meets(rs, r), +g: Meets(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{{}}:
      An.no_way(Held(Nil{{}}, gs, r, l), h)
    case Con{{x, Nil{{}}}}:
      (+h1, +h2) = h
      An.no_way(Held([x], gs, r, l), h2)
    case Con{{x, Con{{y, Con{{z, more}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      An.no_way(Held(Con{{x, Con{{y, Con{{z, more}}}}}}, gs, r, l), h4)
    case Con{{x, Con{{y, Nil{{}}}}}}:
      match gs:
        case Nil{{}}:
          An.no_way(Held([x, y], Nil{{}}, r, l), g)
        case Con{{v, Nil{{}}}}:
          (+g1, +g2) = g
          An.no_way(Held([x, y], [v], r, l), g2)
        case Con{{v, Con{{w, Con{{z, more}}}}}}:
          (+g1, +g2) = g
          (+g3, +g4) = g2
          An.no_way(Held([x, y], Con{{v, Con{{w, Con{{z, more}}}}}}, r, l), g4)
        case Con{{v, Con{{w, Nil{{}}}}}}:
          held2(r, x, y, v, w, l, le, h, g)

# The 6x3 with three mixers keeps up at any rate up to 2.25 blast compound a second, for every
# arrival pattern of spore pods and pyratite that keeps the guarantee and every luck: under
# Nominal timing it delivers, under Float the mixers do the work for it.
law trio_any:
  U.AnyUp(Rs.blast_compound(), trio(), R.Rate{{9n, 3n}})

def trio_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
''')
NOTE='''# The best print known for three mixers, the 6x3 of 18 tiles with a titanium outlet belt, cost 172, keeps up at every
# rate up to the mixers' 2.25 blast compound a second, whatever pattern spore pods and pyratite come in, for
# every luck: under Nominal timing it delivers, under Float the mixers do the work for it (AnyUp of GenUp for the recipe blast compound).
# It never falls more than 49 items, or 2240 ticks of work, behind. Written by explore/blast/three/any3.py.'''
if __name__=='__main__':
    write('BlastTrioAny',NOTE,[('Tk3','BlastTrioTick'),('Lp','BlastTrioLoop'),('Kn','BlastTrioOven'),('Ln','BlastTrioLine'),('Od','BlastTrioOrder'),('Bt','BlastTrioBelt'),('Fe','BlastPairFeed'),('Ov1','BlastPairOven'),('Tk1','BlastPairTick'),('Tr','BlastTrio'),('Two','TwoRuns')],'\n'.join(o),[('I','../Inventory'),('An','BlastPairAny'),('K','BlastClock'),('S','AnySupply'),('L','GenLaw'),('U','GenUp'),('Rs','GenRecipes')])
