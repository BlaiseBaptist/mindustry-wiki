#!/usr/bin/env python3
"""Writes model/KilnFourAny.bend: the 6x4 with four kilns keeps up for ever, whatever comes. After ../three/any3.py."""
from loop4 import Z,ZP,o,sub,tup,write,C,V
from tick4 import STATE,GHN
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
APT="+a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool"; APS="a1, a2, a3, a4, fl, s1, s2, s3, s4, fs"
KT="+k1: Kl, +k2: Kl, +k3: Kl, +k4: Kl, +o1: Bl, +o2: Bl, +n11: Nat, +n12: Nat, +e: Gear, +t: B.Tick"; KA_="k1, k2, k3, k4, o1, o2, n11, n12, e, t"
KX_="Kl{m1, p1, t1}, Kl{m2, p2, t2}, Kl{m3, p3, t3}, Kl{m4, p4, t4}, Bl{b4, lo4, n4}, Bl{b5, lo5, n5}, n11, n12, e, B.tick_of(B.later(clock), warm)"
M2T=f"+ls: U32, +v1: Nat, {APT}, +bl: Bl, {KT}, +now: Nat, +fault: Bool"
M2A=f"ls, v1, {APS}, bl, {KA_}, now, fault"
M1T=f"+ll: U32, {APT}, +b7: Pos, +lo7: U32, +n7: Nat, {KT}, +r2: R.Rate, +v2: Nat, +now: Nat, +fault: Bool"
M1A=f"ll, {APS}, Bl{{b7, lo7, n7}}, {KA_}, r2, v2, now, fault"
M1P=f"ll, {APS}, b7, lo7, n7, {KA_}, r2, v2, now, fault"
M12=f"lo7, v1, {APS}, Bl{{b6, ll, n6}}, {KA_}, now, fault"
M1U=f"lo6, {APS}, b7, lo7, n7, {KX_}, rb_(bb), v2, B.later(clock), fault"
SX='St{Z{Pot{a1, a2, a3, a4, fl}, Pot{s1, s2, s3, s4, fs}, bl, Bl{b7, ls, n7}, k1, k2, k3, k4, o1, o2, n11, n12}, Nil{}, todo, 0n, False{}}'
TOCK='tock(t, e, x, u)'
PL='plant_of(e, q1, q2)'
ST=lambda u: f'Fr.state({u})'
N1='u_of(tock(t, e, x, u))'
D1=f'due_of(v1_of({N1}), ga, da, An.b1_of(x), oa)'; D2=f'due_of(v2_of({N1}), gb, db, An.b2_of(x), ob)'
HX='+hl: T.Le(l, Nat.mul(4n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb))'
HA='hl, hn1, hn2, use1, use2'
GX='+ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat'; GA='ga, da, gb, db, oa, ob'
EN='+t: M.Timing, +e: Gear'
P(f'''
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

# The metaglass in the ticks of w.
def sells(w: +List<S.Haul>, {EN}, +u: U) -> Nat:
  match w:
    case Nil{{}}:
      0n
    case Con{{+x, rest}}:
      Nat.add(msold({TOCK}), sells(rest, t, e, {N1}))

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
    case Fd{{+v2, +q2, +b7, +n7, +todo}}:
      v1_mt3(mrun(60n, e, t, {SX}), v1, v2, now, fault)

def v2_mt2(f2: Fd, {M2T}) -> {{v2_of(u_of(mt2(f2, {M2A}))) == lev(f2) : Nat}}:
  match f2:
    case Fd{{+v2, +q2, +b7, +n7, +todo}}:
      v2_mt3(mrun(60n, e, t, {SX}), v1, v2, now, fault)

def v1_mt1(f1: Fd, {M1T}) -> {{v1_of(u_of(mt1(f1, {M1A}))) == lev(f1) : Nat}}:
  match f1:
    case Fd{{+v1, +q1, +b6, +n6, +todo}}:
      v1_mt2(mfill(7n, U32.is_le(M.gap(), lo7), R.num(r2), R.den(r2), v2, b7, n7, todo), {M12})

def all2_of(f1: Fd, {M1T.replace('+r2: R.Rate','+bb: Bool')}, +gb: Nat, +db: Nat, +ob: Nat, +ok: T.Le(due_of(v2_of(u_of(mt1(f1, {M1A.replace(', r2,',', rb_(bb),')}))), gb, db, bb, ob), db)) -> All2(f1, gb, db, bb, ob, v2, b7, lo7, n7):
  match f1:
    case Fd{{+v1, +q1, +b6, +n6, +todo}}:
      %v2_mt2(mfill(7n, U32.is_le(M.gap(), lo7), M.ones(bb), 1n, v2, b7, n7, todo), {M12}) : T.Le(due_of(_, gb, db, bb, ob), db)
      ok

# ---- From tick to tick ----

# The state with some ledger.
def Good(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +u: U) -> Data:
  {''.join(f'Sigma<&2, &2, Nat, +{g} => ' for g in GH)}State(t, m, l, dm, da, db, oa, ob, s0, {GHA}, u){'>'*len(GH)}

def no_fault(u: U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, {', '.join(f'+{g}: Nat' for g in GH)}, +hy: State(t, m, l, dm, da, db, oa, ob, s0, {GHA}, u)) -> {{fault_of(u) == False{{}} : Bool}}:
  match u:
    case {UP}:
{sts('hy','      ')}      fo

def sold_same(+z: Bool, +sold: Nat, +e: {{z == False{{}} : Bool}}) -> {{sold == M.deliver(z, sold) : Nat}}:
  %Equal.sym(Bool, z, False{{}}, e) : {{sold == M.deliver(_, sold) : Nat}}
  {{==}}

def next_of(r: Tk, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hy: Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, r)) ->
    Good(t, m, l, Nat.add(l, dm), da, db, due_of(v1_of(u_of(r)), ga, da, ba, oa), due_of(v2_of(u_of(r)), gb, db, bb, ob), Nat.add(msold(r), s0), u_of(r)):
  match r:
    case Tk{{U{{+z, +order, +v1, +v2, +clock, +warm, +fault}}, +sold}}:
{opn('hy','hz','      ')}      %sold_same(fault, sold, no_fault(U{{z, order, v1, v2, clock, warm, fault}}, t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), {GHA}, hz)) :
        Good(t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(_, s0), U{{z, order, v1, v2, clock, warm, fault}})
      hy

def goes(u: U, {EN}, +hg: Geared(t, e), +ba: Bool, +bb: Bool, +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, {HX},
  +w1: T.Le(due_of(v1_of(u_of(mtick(e, rb_(ba), rb_(bb), u))), ga, da, ba, oa), da), +w2: T.Le(due_of(v2_of(u_of(mtick(e, rb_(ba), rb_(bb), u))), gb, db, bb, ob), db), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, mtick(e, rb_(ba), rb_(bb), u)):
  match u:
    case {UP}:
{opn('gd','hy','      ')}      +f1 = {{mfill(6n, U32.is_le(M.gap(), lo6), M.ones(ba), 1n, v1, b6, n6, order) : Fd}}
      +ok1 = {{(%v1_mt1(f1, {M1U}) : T.Le(due_of(_, ga, da, ba, oa), da); w1) : T.Le(due_of(lev(f1), ga, da, ba, oa), da)}}
      tick_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e, hg, hn1, hn2, use1, use2, {', '.join(re.findall(r'\+(\w+)',ZP))}, order, v1, v2, clock, warm, fault, {GHA}, ok1,
        all2_of(f1, {M1U.replace('rb_(bb)','bb')}, gb, db, ob, w2), hy)

# So far no more is owed than is delivered, and 1586 ticks of work: 52 metaglass and a part.
def near_done(u: U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 1586n))):
  match u:
    case {UP}:
{opn('gd','hy','      ')}{sts('hy','      ')}      near_all(m, dm, until(B.later(clock)), ka, kb, m1, m2, m3, m4, size(b4), size(b5), s0, c1, c2, c3, c4, size_most(b4), size_most(b5), K.clk_le(t, c1, p1, ck1), K.clk_le(t, c2, p2, ck2), K.clk_le(t, c3, p3, ck3), K.clk_le(t, c4, p4, ck4), rma, rmb, debt)

def near_all(+m: Nat, +dm: Nat, +q: Nat, +ka: Nat, +kb: Nat, +m1: Nat, +m2: Nat, +m3: Nat, +m4: Nat, +n4: Nat, +n5: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +h4: T.Le(n4, 3n), +h5: T.Le(n5, 3n), +l1: T.Le(c1, 29n), +l2: T.Le(c2, 29n), +l3: T.Le(c3, 29n), +l4: T.Le(c4, 29n),
  +rma: Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), c1, c2), +rmb: Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), c3, c4), +debt: Owe(m, dm, Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(n4, n5), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), 1256n))) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 1586n))):
  +wa = {{wait_few_b(q, ka, Nat.add(m1, m2), c1, c2, l1, l2, rma) : T.Le(Nat.mul(30n, Nat.add(m1, m2)), 75n)}}
  +wb = {{wait_few_b(q, kb, Nat.add(m3, m4), c3, c4, l3, l4, rmb) : T.Le(Nat.mul(30n, Nat.add(m3, m4)), 75n)}}
  near_owe(m, dm, Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(n4, n5), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), 1256n), Nat.add(Nat.mul(30n, s0), 1586n),
    @lin{{30*(SS + ((N4 + N5) + (M1 + (M2 + (M3 + M4))))) + 1256 <= 30*SS + 1586 ;; SS: s0 ;; N4: n4 ;; N5: n5 ;; M1: m1 ;; M2: m2 ;; M3: m3 ;; M4: m4 ;; N4 <= 3 := h4 ;; N5 <= 3 := h5 ;; 30*(M1 + M2) <= 75 := wa ;; 30*(M3 + M4) <= 75 := wb}}@, debt)

# Little metaglass waits in the kilns.
def wait_few_b(+q: Nat, +k: Nat, +mi: Nat, +c: Nat, +d: Nat, +lc: T.Le(c, 29n), +ld: T.Le(d, 29n), +h: Room_b(q, Nat.add(k, Nat.mul(2n, mi)), c, d)) -> T.Le(Nat.mul(30n, mi), 75n):
  match h:
    case Inl{{+z}}:
      @lin{{30*O0 <= 75 ;; O0: mi ;; K: k ;; K + 2*O0 <= 0 := z}}@
    case Inr{{Inl{{+z}}}}:
      @lin{{30*O0 <= 75 ;; O0: mi ;; K: k ;; Q: q ;; C: c ;; (Q + 5*(K + 2*O0)) + 15 <= C := z ;; C <= 29 := lc}}@
    case Inr{{Inr{{Inl{{+z}}}}}}:
      @lin{{30*O0 <= 75 ;; O0: mi ;; K: k ;; Q: q ;; C: d ;; (Q + 5*(K + 2*O0)) + 15 <= C := z ;; C <= 29 := ld}}@
    case Inr{{Inr{{Inr{{(+z, +y)}}}}}}:
      @lin{{30*O0 <= 75 ;; O0: mi ;; K: k ;; Q: q ;; C: c ;; (Q + 5*(K + 2*O0)) + 5 <= C := z ;; C <= 29 := lc}}@

def near_owe(+m: Nat, +dm: Nat, +a: Nat, +b: Nat, +b1: Nat, +le: T.Le(b, b1), +h: Owe(m, dm, a, b)) -> T.Le(dm, Nat.mul(m, b1)):
  @lin{{DM <= Y ;; DM: dm ;; AA: Nat.mul(m, a) ;; BB: Nat.mul(m, b) ;; Y: Nat.mul(m, b1) ;; DM + AA <= BB := h ;; BB <= Y := mul_up(m, b, b1, le)}}@

# ---- For ever ----

# After w what is delivered is behind by no more than 1586 ticks of a kiln's work, whatever comes.
def beh(w: +List<S.Haul>, {EN}, +hg: Geared(t, e), +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +u: U, {HX}, +ow: Owes(w, t, e, {GA}, u), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(w, t, e, u), s0)), 1586n))):
  match w:
    case Nil{{}}:
      @lin{{DM + Z0 <= Y ;; DM: dm ;; Z0: Nat.mul(l, 0n) ;; Y: Nat.mul(m, Nat.add(Nat.mul(30n, s0), 1586n)) ;; Z0 <= 0 := A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)) ;; DM <= Y := near_done(u, t, m, l, dm, da, db, oa, ob, s0, gd)}}@
    case Con{{+x, +rest}}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {{next_of({TOCK}, t, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, goes(u, t, e, hg, An.b1_of(x), An.b2_of(x), m, l, dm, {GA}, s0, {HA}, w1, w2, gd)) :
        Good(t, m, l, Nat.add(l, dm), da, db, {D1}, {D2}, Nat.add(msold({TOCK}), s0), {N1})}}
      +r = {{beh(rest, t, e, hg, m, l, Nat.add(l, dm), ga, da, gb, db, {D1}, {D2}, Nat.add(msold({TOCK}), s0), {N1}, {HA}, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(rest, t, e, {N1}), Nat.add(msold({TOCK}), s0))), 1586n)))}}
      step_sum(m, l, dm, S.ticks(rest), msold({TOCK}), sells(rest, t, e, {N1}), s0, r)

def step_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 1586n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 1586n))):
  @lin{{DM + L1 <= Y1 ;; DM: dm ;; LL: l ;; L0: Nat.mul(l, n) ;; L1: Nat.mul(l, 1n+n) ;; Y0: Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 1586n)) ;; Y1: Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 1586n)) ;;
    L1 <= LL + L0 := A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)) ;; (LL + DM) + L0 <= Y0 := h ;;
    Y0 <= Y1 := mul_up(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 1586n), Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 1586n), @lin{{30*(BB + (AA + SS)) + 1586 <= 30*((AA + BB) + SS) + 1586 ;; AA: a ;; BB: b ;; SS: s0}}@)}}@

# The start.
def store0(+m: Nat, +l: Nat, +p: Nat) -> Store(m, l, p, 0n, 0n, 0n, Pot{{0n, 0n, 0n, 0n, False{{}}}}, P0{{}}, M.one(), 0n, 116n):
  (({{==}}, ({{==}}, ({{==}}, {{==}}))), (A.zero_le(Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, 0n), 0n))), (A.zero_le(Nat.mul(150n, m)), ((Unit{{}}, (low_one(), Unit{{}})), (Unit{{}},
    Inl{{@lin{{0 + x1 <= 150*M1 + 8*LL ;; M1: m ;; LL: l ;; x1: Nat.mul(l, 1n) ;; x1 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))

def good0(+t: M.Timing, +m: Nat, +l: Nat, +da: Nat, +db: Nat) -> Good(t, m, l, 0n, da, db, 0n, 0n, 0n, u0()):
  {tup(['29n']*4+['0n']*8+['K.clk0(t)']*4+['(A.zero_le(da), Inr{{==}})','(A.zero_le(db), Inr{{==}})','store0(m, l, da)','store0(m, l, db)','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','Inr{{==}}',
    'far_s_empty(0n)','Inl{{==}}','Inl{{==}}','far_s_empty(0n)','Inl{{==}}','Inl{{==}}','mul_up(m, 116n, 1256n, {==})','{==}',tup(['({==}, {==})']*4+['Inl{({==}, ({==}, {==}))}']*4+['{==}','{==}','{==}'])])}

# The kilns' lists hold their own outlet belt, whatever the luck.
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
      ({{==}}, ({{==}}, (perm0(B.row_at(o, 0n), [1n, 0n, 2n, 3n], {{==}}), (perm0(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n], {{==}}), (perm0(B.row_at(o, 2n), [1n, 0n, 2n, 3n], {{==}}), perm0(B.row_at(o, 3n), [1n, 2n, 0n, 3n], {{==}}))))))
    case M.Nominal{{}} B.Luck{{+o, u}}:
      ({{==}}, ({{==}}, (perm0(B.row_at(o, 0n), [1n, 0n, 2n, 3n], {{==}}), (perm0(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n], {{==}}), (perm0(B.row_at(o, 2n), [1n, 0n, 2n, 3n], {{==}}), perm0(B.row_at(o, 3n), [1n, 2n, 0n, 3n], {{==}}))))))

# ---- The model and the short machine, with arrivals ----

def plant_of(+e: Gear, +q1: R.Rate, +q2: R.Rate) -> G.Plant:
  G.Plant{{Fr.parts(e), Fr.feeds2(q1, q2), 0n}}

def run_of({EN}, +x: S.Haul, +u: U) -> Run:
  Run{{Env{{e, rb_(An.b1_of(x)), rb_(An.b2_of(x))}}, u}}

def after_eq({EN}, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +u: U) -> {{L.after({PL}, x, {ST('u')}) == {ST(N1)} : G.State}}:
  %Equal.sym(G.Live, G.step(Fr.emb(run_of(t, e, x, u))), Fr.emb(Fr.mstep(run_of(t, e, x, u))), Fr.step_eq(run_of(t, e, x, u))) : {{L.live_state(_) == {ST(N1)} : G.State}}
  {{==}}

def gain_sil(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +u: U) -> {{L.gained(~G.report, w, {PL}, {ST('u')}) == sells(w, t, e, u) : Nat}}:
  match w:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +rest}}:
      %Equal.sym(G.State, L.after({PL}, x, {ST('u')}), {ST(N1)}, after_eq(t, e, q1, q2, x, u)) :
        {{Nat.add(G.report(Fr.emb(run_of(t, e, x, u))), L.gained(~G.report, rest, {PL}, _)) == sells(Con{{x, rest}}, t, e, u) : Nat}}
      %Equal.sym(Nat, L.gained(~G.report, rest, {PL}, {ST(N1)}), sells(rest, t, e, {N1}), gain_sil(rest, t, e, q1, q2, {N1})) :
        {{Nat.add(G.report(Fr.emb(run_of(t, e, x, u))), _) == sells(Con{{x, rest}}, t, e, u) : Nat}}
      %Equal.sym(Nat, G.report(Fr.emb(run_of(t, e, x, u))), msold({TOCK}), Fr.glass_eq(run_of(t, e, x, u))) :
        {{Nat.add(_, sells(rest, t, e, {N1})) == sells(Con{{x, rest}}, t, e, u) : Nat}}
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
def log{i}({EN}, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +rest: +List<S.Haul>, +u: U) -> {{L.seen(Con{{x, rest}}, {i-1}n, {PL}, {ST('u')}) == {SN} <> {RS} : +List<S.Seen>}}:
  %Equal.sym(G.State, L.after({PL}, x, {ST('u')}), {ST(N1)}, after_eq(t, e, q1, q2, x, u)) : {{L.look({i-1}n, x, _) <> L.seen(rest, {i-1}n, {PL}, _) == {SN} <> {RS} : +List<S.Seen>}}
  %Equal.sym(S.Seen, L.look({i-1}n, x, {ST(N1)}), {SN}, look{i}(x, {N1})) : {{_ <> {RS} == {SN} <> {RS} : +List<S.Seen>}}
  {{==}}
''')
def SE(i,w,o_,u): return f'S.settles(L.seen({w}, {i-1}n, {PL}, {ST(u)}), R.Rate{{{"ga, da" if i==1 else "gb, db"}}}, {o_})'
D={1:D1,2:D2}; DD={1:'da',2:'db'}
AND=lambda i: f'Nat.is_le({D[i]}, {DD[i]}), {SE(i,"rest",D[i],N1)}'
P(f'''
def owes_of(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, {GX}, +u: U, +e_1: M.Yes({SE(1,'w','oa','u')}), +e_2: M.Yes({SE(2,'w','ob','u')})) -> Owes(w, t, e, {GA}, u):
  match w:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +rest}}:
      +d1 = {{(%log1(t, e, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{{ga, da}}, oa)); e_1) : M.Yes({AND(1).replace(', S.settles',' && S.settles',1)})}}
      +d2 = {{(%log2(t, e, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{{gb, db}}, ob)); e_2) : M.Yes({AND(2).replace(', S.settles',' && S.settles',1)})}}
      (M.left({AND(1)}, d1), (M.left({AND(2)}, d2), owes_of(rest, t, e, q1, q2, ga, da, gb, db, {D1}, {D2}, {N1}, M.right({AND(1)}, d1), M.right({AND(2)}, d2))))

def owes_fair(+w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +u: U, fair: L.Fair([R.Rate{{ga, da}}, R.Rate{{gb, db}}], w, {PL}, {ST('u')})) -> Owes(w, t, e, ga, da, gb, db, 0n, 0n, u):
  +ev = {{An.both_settle({SE(1,'w','0n','u')}, {SE(2,'w','0n','u')}, R.Rate{{ga, da}}, R.Rate{{gb, db}}, w, {PL}, {ST('u')}, {{==}}, {{==}}, fair) : M.Both(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}))}}
  owes_of(w, t, e, q1, q2, ga, da, gb, db, 0n, 0n, u, T.first(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), ev), T.second(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), ev))

# ---- The claim ----

# m = 2 (1 + p) and l = a: at a / (1 + p) metaglass a second a tick asks for l / m ticks of a kiln's work.
def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(a, n)), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, Nat.add(s, 0n)), 1586n)))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(Nat.mul(2n, 1n+p), 1586n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(Nat.mul(2n, 1n+p), 1586n)))
  +h2 = {{(%A.add_zero(s) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, _), 1586n))); h) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 1586n)))}}
  @lin{{AN <= U1 + V1 ;; AN: Nat.mul(a, n) ;; U1: Nat.mul(Nat.mul(60n, 1n+p), s) ;; V1: Nat.mul(Nat.mul(2n, 1n+p), 1586n) ;; W1: Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 1586n)) ;; W2: Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)) ;; W3: Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s) ;;
    AN <= W1 := h2 ;; W1 <= W2 + V1 := same_l(Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 1586n)), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(2n, 1n+p), 1586n)), split_mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s), 1586n)) ;;
    W2 <= W3 := A.le_of_eq(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), A.mul_assoc(Nat.mul(2n, 1n+p), 30n, s))) ;;
    W3 <= U1 := A.mul_le_mul_r(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p), s, sixty_two(p))}}@

def sixty_two(+p: Nat) -> T.Le(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p)):
  @lin{{X <= 60*(1 + P) ;; X: Nat.mul(Nat.mul(2n, 1n+p), 30n) ;; P: p ;; X <= 30*(2*(1 + P)) := same_l(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(30n, Nat.mul(2n, 1n+p)), swap_mul(Nat.mul(2n, 1n+p), 30n))}}@

def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{{a, p}}, R.Rate{{8n, 0n}})) -> T.Le(a, Nat.mul(4n, Nat.mul(2n, 1n+p))):
  +h = {{(%A.mul_one(a) : T.Le(_, Nat.mul(8n, 1n+p)); le) : T.Le(a, Nat.mul(8n, 1n+p))}}
  @lin{{AA <= 4*(2*(1 + P)) ;; AA: a ;; P: p ;; AA <= 8*(1 + P) := h}}@

# An inlet brings at most 11 items a second, less than one a tick.
def low_rate(+n: Nat, +d: Nat, +h: R.Le(R.Rate{{n, d}}, R.Rate{{11n, 0n}})) -> T.Le(n, An.sixty(d)):
  +h1 = {{(%A.mul_one(n) : T.Le(_, Nat.mul(11n, 1n+d)); h) : T.Le(n, Nat.mul(11n, 1n+d))}}
  @lin{{N <= P + 59*(1 + P) ;; N: n ;; P: d ;; N <= 11*(1 + P) := h1}}@

def sup_two(+a: Nat, +p: Nat, +n: Nat, +d: Nat, +h: R.Le(R.Rate{{Nat.mul(1n, a), p}}, R.Rate{{n, d}})) -> T.Le(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n)):
  A.le_trans(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), An.sup_one(a, p, n, d, h),
    A.le_of_eq(Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Equal.sym(Nat, Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), A.mul_assoc(30n, Nat.mul(2n, 1n+p), n))))
''')
RP='plant_of(gear(t, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}))'
RB='+t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,\n  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{8n, 0n})'
RA='t, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le'
KP='Nat.mul(Nat.mul(2n, 1n+p), 1586n)'
SL='sells(w, t, gear(t, l), u0())'
P(f'''
# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs.at(+w: +List<S.Haul>, {RB}, +ow: Owes(w, t, gear(t, l), en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~G.report, w, {RP}, {ST('u0()')}))), {KP})):
  %Equal.sym(Nat, L.gained(~G.report, w, {RP}, {ST('u0()')}), {SL}, gain_sil(w, t, gear(t, l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), {KP}))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, {SL})), {KP}), end_K(a, p, S.ticks(w), {SL},
    beh(w, t, gear(t, l), geared(t, l), Nat.mul(2n, 1n+p), a, 0n, en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, 0n, u0(), rate_fits(a, p, le), low_rate(en, ed, tc), low_rate(fn, fd, ts), sup_two(a, p, en, ed, hc), sup_two(a, p, fn, fd, hs), ow, good0(t, Nat.mul(2n, 1n+p), a, An.sixty(ed), An.sixty(fd)))))

# The kilns' two numbers are the ones of KilnClock.
def run_same(t: M.Timing, +l: B.Luck, +q1: R.Rate, +q2: R.Rate) -> {{Fr.emb(Fr.run0(t, l, q1, q2)) == Fr.emb(Run{{Env{{gear(t, l), R.per_tick(q1), R.per_tick(q2)}}, u0()}}) : G.Live}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def runs({RB}) -> L.sure_from(~G.report, R.per_tick(R.Rate{{a, p}}), 1n, An.guard(en, ed, fn, fd), G.init(G.Job{{Rs.metaglass(), Fr.four_fed(R.Rate{{cn, cd}}, R.Rate{{sn, sd}}), t, l}})):
  %Equal.sym(G.Live, G.init(G.Job{{Rs.metaglass(), Fr.four_fed(R.Rate{{cn, cd}}, R.Rate{{sn, sd}}), t, l}}), Fr.emb(Fr.run0(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})), Fr.init_eq(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : L.sure_from(~G.report, R.per_tick(R.Rate{{a, p}}), 1n, An.guard(en, ed, fn, fd), _)
  %Equal.sym(G.Live, Fr.emb(Fr.run0(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})), Fr.emb(Run{{Env{{gear(t, l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}})}}, u0()}}), run_same(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : L.sure_from(~G.report, R.per_tick(R.Rate{{a, p}}), 1n, An.guard(en, ed, fn, fd), _)
  ({KP}, +w => fair => runs.at(w, {RA},
    owes_fair(w, t, gear(t, l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), en, An.sixty(ed), fn, An.sixty(fd), u0(), fair)))

# The 6x4 with four kilns: 24 tiles, cost 512.
def four() -> U.Print:
  U.Print{{24n, 512n, Fr.four_fed(R.Rate{{8n, 0n}}, R.Rate{{8n, 0n}})}}

def Meets(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(four())), rs, Rs.metaglass(), r, G.tiles_of(U.base_of(four())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.metaglass(), r, 1n, L.asked(L.supplied(U.base_of(four()), gs)), U.begin(Rs.metaglass(), four(), rs, M.Nominal{{}}, l), U.begin(Rs.metaglass(), four(), rs, M.Float{{}}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{8n, 0n}}), +h: Meets([x, y], r), +g: Meets([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{{+a, +p}} R.Rate{{+cn, +cd}} R.Rate{{+sn, +sd}} R.Rate{{+en, +ed}} R.Rate{{+fn, +fd}}:
      (+g1, +g2) = g
      (+hc, +tc) = g1
      (+g3, +g4) = g2
      (+hs, +ts) = g3
      (runs(M.Nominal{{}}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), runs(M.Float{{}}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{8n, 0n}}), +h: Meets(rs, r), +g: Meets(gs, r)) -> Held(rs, gs, r, l):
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

# The 6x4 with four kilns keeps up at any rate up to 8 metaglass a second, for every
# arrival pattern of lead and sand that keeps the guarantee and every luck, and it
# delivers under both timings.
law four_any:
  U.AnyUp(Rs.metaglass(), four(), R.Rate{{8n, 0n}})

def four_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
''')
NOTE='''# The best print known for four kilns, the 6x4 of 24 tiles with armored supply belts and
# titanium outlet belts, keeps up at every rate up to the kilns' 8 metaglass a second, whatever
# pattern lead and sand come in, for every luck, and delivers under both timings (AnyUp of
# GenUp for the recipe metaglass). It never falls more than 52.9 items behind.
# Written by explore/metaglass/four/any4.py.'''
if __name__=='__main__':
    write('KilnFourAny',NOTE,[('Tk4','KilnFourTick'),('Lp','KilnFourLoop'),('Kn','KilnFourOven'),('Ln','KilnFourLine'),('Od','KilnFourOrder'),('Fr','KilnFour'),('Tk3','KilnTrioTick'),('Lt','KilnTrioLoop'),('Ov3','KilnTrioOven'),('Bt','KilnTrioBelt'),('Fe','KilnPairFeed'),('Gp','KilnFourGap'),('Ov1','KilnPairOven'),('Tk1','KilnPairTick'),('Tr','KilnTrio'),('Two','TwoRuns')],'\n'.join(o),[('I','../Inventory'),('An','KilnAny'),('K','KilnClock'),('S','AnySupply'),('L','GenLaw'),('U','GenUp'),('Rs','GenRecipes')])
