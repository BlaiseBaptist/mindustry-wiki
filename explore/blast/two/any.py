#!/usr/bin/env python3
"""Writes model/BlastPairAny.bend: the 2x6 with two mixers keeps up for ever, whatever comes. After KilnAny."""
from loop import Z,ZP,o,sub,tup
from parts import write
import re
o.clear()
P=o.append
UP=f'U{{{ZP}, +order, +v1, +v2, +clock, +warm, +fault}}'; UX=f'U{{{Z}, order, v1, v2, clock, warm, fault}}'
GH=['c1','c2','tt','k','ec','es','gc','gs']; GHA=', '.join(GH)
SC=['ck1','ck2','ca','cb','sc','ss','la','lb','cold','far','reach','k8','room','debt','fo','od']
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
MTYP="+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Pos, +lo: U32, +no: Nat"
MARG="a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no"
M2T=f"+v1: Nat, +q1: Nat, {MTYP}, +bc: Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +now: Nat, +fault: Bool"
M2A=f"v1, q1, {MARG}, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault"
M1T=f"{MTYP}, +lc: U32, +bs: Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r2: R.Rate, +v2: Nat, +t: B.Tick, +now: Nat, +fault: Bool"
M1A=f"{MARG}, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault"
SX='Two.St{'+f'{Z}, Nil{{}}, todo, 0n, False{{}}}}'
TOCK='tock(t, e1, e2, x, u)'
PL='plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2)'
ST=lambda u: f'Pair.state({u})'
N1='u_of(tock(t, e1, e2, x, u))'
D1=f'due_of(v1_of({N1}), ga, da, An.b1_of(x), oa)'; D2=f'due_of(v2_of({N1}), gb, db, An.b2_of(x), ob)'
HX='+hl: T.Le(l, Nat.mul(2n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb))'
HA='hl, hn1, hn2, use1, use2'
GX='+ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat'; GA='ga, da, gb, db, oa, ob'
EN='+t: M.Timing, +e1: Bool, +e2: Bool'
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
  mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(An.b1_of(x)), rb(An.b2_of(x)), u)

# The blast compound in the ticks of w.
def sells(w: +List<S.Haul>, {EN}, +u: U) -> Nat:
  match w:
    case Nil{{}}:
      0n
    case Con{{+x, rest}}:
      Nat.add(msold({TOCK}), sells(rest, t, e1, e2, {N1}))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, {EN}, {GX}, +u: U) -> Data:
  match w:
    case Nil{{}}:
      Unit
    case Con{{+x, rest}}:
      M.Both(T.Le({D1}, da), M.Both(T.Le({D2}, db), Owes(rest, t, e1, e2, ga, da, gb, db, {D1}, {D2}, {N1})))

# ---- What waits at the inlets after a tick ----

def v1_mt3(st: St, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +now: Nat, +fault: Bool) -> {{v1_of(u_of(mt3(st, v1, v2, q1, q2, now, fault))) == v1 : Nat}}:
  match st:
    case St{{z, done, todo, sold, lost}}:
      {{==}}

def v2_mt3(st: St, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +now: Nat, +fault: Bool) -> {{v2_of(u_of(mt3(st, v1, v2, q1, q2, now, fault))) == v2 : Nat}}:
  match st:
    case St{{z, done, todo, sold, lost}}:
      {{==}}

def v1_mt2(f2: Fd, {M2T}) -> {{v1_of(u_of(mt2(f2, {M2A}))) == v1 : Nat}}:
  match f2:
    case Fd{{+v2, +q2, +bs, +ns, +todo}}:
      v1_mt3(mrun(44n, g, fu, e1, e2, t, {SX}), v1, v2, q1, q2, now, fault)

def v2_mt2(f2: Fd, {M2T}) -> {{v2_of(u_of(mt2(f2, {M2A}))) == lev(f2) : Nat}}:
  match f2:
    case Fd{{+v2, +q2, +bs, +ns, +todo}}:
      v2_mt3(mrun(44n, g, fu, e1, e2, t, {SX}), v1, v2, q1, q2, now, fault)

def v1_mt1(f1: Fd, {M1T}) -> {{v1_of(u_of(mt1(f1, {M1A}))) == lev(f1) : Nat}}:
  match f1:
    case Fd{{+v1, +q1, +bc, +nc, +todo}}:
      v1_mt2(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), {M2A})

def all2_of(f1: Fd, {M1T.replace('+r2: R.Rate','+bb: Bool')}, +gb: Nat, +db: Nat, +ob: Nat, +ok: T.Le(due_of(v2_of(u_of(mt1(f1, {M1A.replace(', r2,',', rb(bb),')}))), gb, db, bb, ob), db)) -> All2(f1, gb, db, bb, ob, v2, bs, ls, ns):
  match f1:
    case Fd{{+v1, +q1, +bc, +nc, +todo}}:
      %v2_mt2(mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo), {M2A}) : T.Le(due_of(_, gb, db, bb, ob), db)
      ok

# ---- From tick to tick ----

# The state with some ledger.
def Good(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +u: U) -> Data:
  {''.join(f'Sigma<&2, &2, Nat, +{g} => ' for g in GH)}State(t, m, l, dm, da, db, oa, ob, s0, {GHA}, u){'>'*8}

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
    case Tk{{U{{+z, +order, +v1, +v2, +clock, +warm, +fault}}, +sold, x1, x2}}:
{opn('hy','hz','      ')}      %sold_same(fault, sold, no_fault(U{{z, order, v1, v2, clock, warm, fault}}, t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), {GHA}, hz)) :
        Good(t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(_, s0), U{{z, order, v1, v2, clock, warm, fault}})
      hy

def goes(u: U, {EN}, +ba: Bool, +bb: Bool, +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, {HX},
  +w1: T.Le(due_of(v1_of(u_of(mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), u))), ga, da, ba, oa), da), +w2: T.Le(due_of(v2_of(u_of(mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), u))), gb, db, bb, ob), db), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), u)):
  match u:
    case {UP}:
{opn('gd','hy','      ')}      +f1 = {{mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order) : Fd}}
      +ok1 = {{(%v1_mt1(f1, {MARG}, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, rb(bb), v2, B.tick_of(B.later(clock), warm), B.later(clock), fault) : T.Le(due_of(_, ga, da, ba, oa), da); w1) : T.Le(due_of(lev(f1), ga, da, ba, oa), da)}}
      tick_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e1, e2, hn1, hn2, use1, use2, {', '.join(re.findall(r'\+(\w+)',ZP))}, order, v1, v2, clock, warm, fault, {GHA}, ok1,
        all2_of(f1, {MARG}, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, bb, v2, B.tick_of(B.later(clock), warm), B.later(clock), fault, gb, db, ob, w2), hy)

# So far no more is owed than is delivered, and 807 ticks of work: 26 blast compound and a part.
def near_done(u: U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 807n))):
  match u:
    case {UP}:
{opn('gd','hy','      ')}{sts('hy','      ')}      near_room(m, dm, Nat.add(m1, m2), until(B.later(clock)), k, s0, size(bo), Nat.add(c1, c2), size_most(bo), debt, room)

def near_room(+m: Nat, +dm: Nat, +mm: Nat, +q: Nat, +k: Nat, +s0: Nat, +n: Nat, +c: Nat, +n3: T.Le(n, 3n), +debt: Debt(m, dm, 599n, mm, Nat.add(s0, n), c), h: Room1(m, dm, mm, q, k, Nat.add(s0, n))) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 807n))):
  match h:
    case Inl{{+z}}:
      near_owe(m, dm, c, Nat.add(Nat.mul(30n, Nat.add(Nat.add(s0, n), mm)), 599n), Nat.add(Nat.mul(30n, s0), 807n), @lin{{30*((SS + N) + O0) + 599 <= 30*SS + 807 ;; SS: s0 ;; N: n ;; O0: mm ;; N <= 3 := n3 ;; O0 <= 0 := z}}@, debt)
    case Inr{{+z}}:
      near_owe(m, dm, Nat.mul(2n, 1n+far_off(q, k)), Nat.add(Nat.mul(30n, Nat.add(s0, n)), 717n), Nat.add(Nat.mul(30n, s0), 807n), @lin{{30*(SS + N) + 717 <= 30*SS + 807 ;; SS: s0 ;; N: n ;; N <= 3 := n3}}@, z)

def near_owe(+m: Nat, +dm: Nat, +a: Nat, +b: Nat, +b1: Nat, +le: T.Le(b, b1), +h: Owe(m, dm, a, b)) -> T.Le(dm, Nat.mul(m, b1)):
  @lin{{DM <= Y ;; DM: dm ;; AA: Nat.mul(m, a) ;; BB: Nat.mul(m, b) ;; Y: Nat.mul(m, b1) ;; DM + AA <= BB := h ;; BB <= Y := mul_up(m, b, b1, le)}}@

# ---- For ever ----

# After w what is delivered is behind by no more than 807 ticks of a mixer's work, whatever comes.
def beh(w: +List<S.Haul>, {EN}, +m: Nat, +l: Nat, +dm: Nat, {GX}, +s0: Nat, +u: U, {HX}, +ow: Owes(w, t, e1, e2, {GA}, u), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(w, t, e1, e2, u), s0)), 807n))):
  match w:
    case Nil{{}}:
      @lin{{DM + Z0 <= Y ;; DM: dm ;; Z0: Nat.mul(l, 0n) ;; Y: Nat.mul(m, Nat.add(Nat.mul(30n, s0), 807n)) ;; Z0 <= 0 := A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)) ;; DM <= Y := near_done(u, t, m, l, dm, da, db, oa, ob, s0, gd)}}@
    case Con{{+x, +rest}}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {{next_of({TOCK}, t, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, goes(u, t, e1, e2, An.b1_of(x), An.b2_of(x), m, l, dm, {GA}, s0, {HA}, w1, w2, gd)) :
        Good(t, m, l, Nat.add(l, dm), da, db, {D1}, {D2}, Nat.add(msold({TOCK}), s0), {N1})}}
      +r = {{beh(rest, t, e1, e2, m, l, Nat.add(l, dm), ga, da, gb, db, {D1}, {D2}, Nat.add(msold({TOCK}), s0), {N1}, {HA}, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(rest, t, e1, e2, {N1}), Nat.add(msold({TOCK}), s0))), 807n)))}}
      step_sum(m, l, dm, S.ticks(rest), msold({TOCK}), sells(rest, t, e1, e2, {N1}), s0, r)

def step_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 807n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 807n))):
  @lin{{DM + L1 <= Y1 ;; DM: dm ;; LL: l ;; L0: Nat.mul(l, n) ;; L1: Nat.mul(l, 1n+n) ;; Y0: Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 807n)) ;; Y1: Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 807n)) ;;
    L1 <= LL + L0 := A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)) ;; (LL + DM) + L0 <= Y0 := h ;;
    Y0 <= Y1 := mul_up(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 807n), Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 807n), @lin{{30*(BB + (AA + SS)) + 807 <= 30*((AA + BB) + SS) + 807 ;; AA: a ;; BB: b ;; SS: s0}}@)}}@

# The start.
def store0(+m: Nat, +l: Nat, +p: Nat) -> Store(m, l, p, 0n, 0n, 0n, Sk{{0n, 0n, False{{}}}}, P0{{}}, M.one(), 0n, 58n):
  (({{==}}, {{==}}), (A.zero_le(Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, 0n), 0n))), (A.zero_le(Nat.mul(150n, m)), ((Unit{{}}, (low_one(), Unit{{}})), (Unit{{}},
    Inl{{@lin{{0 + x1 <= 150*M1 + 8*LL ;; M1: m ;; LL: l ;; x1: Nat.mul(l, 1n) ;; x1 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))

def good0(+t: M.Timing, +m: Nat, +l: Nat, +da: Nat, +db: Nat) -> Good(t, m, l, 0n, da, db, 0n, 0n, 0n, u0()):
  {tup(['29n','29n']+['0n']*6+['K.clk0(t)','K.clk0(t)','(A.zero_le(da), Inr{{==}})','(A.zero_le(db), Inr{{==}})','store0(m, l, da)','store0(m, l, db)','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','A.zero_le(Nat.add(Nat.mul(m, 0n), 0n))','Inr{{==}}',
    '(0n, ((Unit{}, low_one_o()), {==}))','Inl{{==}}','{==}','Inl{{==}}','mul_up(m, 58n, 599n, {==})','{==}',tup(['({==}, {==})','({==}, {==})']+['Inl{({==}, ({==}, {==}))}']*3+['{==}','{==}','{==}'])])}

# ---- The model and the short machine, with arrivals ----

def plant_of(+g: U32, +fu: U32, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate) -> G.Plant:
  G.Plant{{Pair.parts(g, fu, e1, e2), Pair.feeds2(q1, q2), 0n}}

def run_of({EN}, +x: S.Haul, +u: U) -> Run:
  Run{{Env{{K.gain_of(t), K.full_of(t), e1, e2, rb(An.b1_of(x)), rb(An.b2_of(x))}}, u}}

def after_eq({EN}, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +u: U) -> {{L.after({PL}, x, {ST('u')}) == {ST(N1)} : G.State}}:
  %Equal.sym(G.Live, G.step(Pair.emb(run_of(t, e1, e2, x, u))), Pair.emb(Pair.mstep(run_of(t, e1, e2, x, u))), Pair.step_eq(run_of(t, e1, e2, x, u))) : {{L.live_state(_) == {ST(N1)} : G.State}}
  {{==}}

def gain_sil(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +u: U) -> {{L.gained(~G.report, w, {PL}, {ST('u')}) == sells(w, t, e1, e2, u) : Nat}}:
  match w:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +rest}}:
      %Equal.sym(G.State, L.after({PL}, x, {ST('u')}), {ST(N1)}, after_eq(t, e1, e2, q1, q2, x, u)) :
        {{Nat.add(G.report(Pair.emb(run_of(t, e1, e2, x, u))), L.gained(~G.report, rest, {PL}, _)) == sells(Con{{x, rest}}, t, e1, e2, u) : Nat}}
      %Equal.sym(Nat, L.gained(~G.report, rest, {PL}, {ST(N1)}), sells(rest, t, e1, e2, {N1}), gain_sil(rest, t, e1, e2, q1, q2, {N1})) :
        {{Nat.add(G.report(Pair.emb(run_of(t, e1, e2, x, u))), _) == sells(Con{{x, rest}}, t, e1, e2, u) : Nat}}
      %Equal.sym(Nat, G.report(Pair.emb(run_of(t, e1, e2, x, u))), msold({TOCK}), Pair.glass_eq(run_of(t, e1, e2, x, u))) :
        {{Nat.add(_, sells(rest, t, e1, e2, {N1})) == sells(Con{{x, rest}}, t, e1, e2, u) : Nat}}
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
  %Equal.sym(G.State, L.after({PL}, x, {ST('u')}), {ST(N1)}, after_eq(t, e1, e2, q1, q2, x, u)) : {{L.look({i-1}n, x, _) <> L.seen(rest, {i-1}n, {PL}, _) == {SN} <> {RS} : +List<S.Seen>}}
  %Equal.sym(S.Seen, L.look({i-1}n, x, {ST(N1)}), {SN}, look{i}(x, {N1})) : {{_ <> {RS} == {SN} <> {RS} : +List<S.Seen>}}
  {{==}}
''')
def SE(i,w,o_,u): return f'S.settles(L.seen({w}, {i-1}n, {PL}, {ST(u)}), R.Rate{{{"ga, da" if i==1 else "gb, db"}}}, {o_})'
D={1:D1,2:D2}; DD={1:'da',2:'db'}
AND=lambda i: f'Nat.is_le({D[i]}, {DD[i]}), {SE(i,"rest",D[i],N1)}'
P(f'''
def owes_of(w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, {GX}, +u: U, +e_1: M.Yes({SE(1,'w','oa','u')}), +e_2: M.Yes({SE(2,'w','ob','u')})) -> Owes(w, t, e1, e2, {GA}, u):
  match w:
    case Nil{{}}:
      Unit{{}}
    case Con{{+x, +rest}}:
      +d1 = {{(%log1(t, e1, e2, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{{ga, da}}, oa)); e_1) : M.Yes({AND(1).replace(', S.settles',' && S.settles',1)})}}
      +d2 = {{(%log2(t, e1, e2, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{{gb, db}}, ob)); e_2) : M.Yes({AND(2).replace(', S.settles',' && S.settles',1)})}}
      (M.left({AND(1)}, d1), (M.left({AND(2)}, d2), owes_of(rest, t, e1, e2, q1, q2, ga, da, gb, db, {D1}, {D2}, {N1}, M.right({AND(1)}, d1), M.right({AND(2)}, d2))))

def owes_fair(+w: +List<S.Haul>, {EN}, +q1: R.Rate, +q2: R.Rate, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +u: U, fair: L.Fair([R.Rate{{ga, da}}, R.Rate{{gb, db}}], w, {PL}, {ST('u')})) -> Owes(w, t, e1, e2, ga, da, gb, db, 0n, 0n, u):
  +e = {{An.both_settle({SE(1,'w','0n','u')}, {SE(2,'w','0n','u')}, R.Rate{{ga, da}}, R.Rate{{gb, db}}, w, {PL}, {ST('u')}, {{==}}, {{==}}, fair) : M.Both(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}))}}
  owes_of(w, t, e1, e2, q1, q2, ga, da, gb, db, 0n, 0n, u, T.first(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), e), T.second(M.Yes({SE(1,'w','0n','u')}), M.Yes({SE(2,'w','0n','u')}), e))

# ---- The claim ----

# m = 2 (1 + p) and l = a: at a / (1 + p) blast compound a second a tick asks for l / m ticks of a mixer's work.
def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(a, n)), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, Nat.add(s, 0n)), 807n)))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(Nat.mul(2n, 1n+p), 807n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(Nat.mul(2n, 1n+p), 807n)))
  +h2 = {{(%A.add_zero(s) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, _), 807n))); h) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 807n)))}}
  @lin{{AN <= U1 + V1 ;; AN: Nat.mul(a, n) ;; U1: Nat.mul(Nat.mul(60n, 1n+p), s) ;; V1: Nat.mul(Nat.mul(2n, 1n+p), 807n) ;; W1: Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 807n)) ;; W2: Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)) ;; W3: Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s) ;;
    AN <= W1 := h2 ;; W1 <= W2 + V1 := same_l(Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 807n)), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(2n, 1n+p), 807n)), split_mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s), 807n)) ;;
    W2 <= W3 := A.le_of_eq(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), A.mul_assoc(Nat.mul(2n, 1n+p), 30n, s))) ;;
    W3 <= U1 := A.mul_le_mul_r(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p), s, sixty_two(p))}}@

def sixty_two(+p: Nat) -> T.Le(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p)):
  @lin{{X <= 60*(1 + P) ;; X: Nat.mul(Nat.mul(2n, 1n+p), 30n) ;; P: p ;; X <= 30*(2*(1 + P)) := same_l(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(30n, Nat.mul(2n, 1n+p)), swap_mul(Nat.mul(2n, 1n+p), 30n))}}@

def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{{a, p}}, R.Rate{{4n, 0n}})) -> T.Le(a, Nat.mul(2n, Nat.mul(2n, 1n+p))):
  +h = {{(%A.mul_one(a) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(a, Nat.mul(4n, 1n+p))}}
  @lin{{AA <= 2*(2*(1 + P)) ;; AA: a ;; P: p ;; AA <= 4*(1 + P) := h}}@

# An inlet brings at most 11 items a second, less than one a tick.
def low_rate(+n: Nat, +d: Nat, +h: R.Le(R.Rate{{n, d}}, R.Rate{{11n, 0n}})) -> T.Le(n, An.sixty(d)):
  +h1 = {{(%A.mul_one(n) : T.Le(_, Nat.mul(11n, 1n+d)); h) : T.Le(n, Nat.mul(11n, 1n+d))}}
  @lin{{N <= P + 59*(1 + P) ;; N: n ;; P: d ;; N <= 11*(1 + P) := h1}}@

def sup_two(+a: Nat, +p: Nat, +n: Nat, +d: Nat, +h: R.Le(R.Rate{{Nat.mul(1n, a), p}}, R.Rate{{n, d}})) -> T.Le(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n)):
  A.le_trans(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), An.sup_one(a, p, n, d, h),
    A.le_of_eq(Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Equal.sym(Nat, Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), A.mul_assoc(30n, Nat.mul(2n, 1n+p), n))))
''')
RP='plant_of(K.gain_of(t), K.full_of(t), turn1(l), turn2(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}))'
RB='+t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,\n  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})'
RA='t, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le'
KP='Nat.mul(Nat.mul(2n, 1n+p), 807n)'
SL='sells(w, t, turn1(l), turn2(l), u0())'
P(f'''
# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs.at(+w: +List<S.Haul>, {RB}, +ow: Owes(w, t, turn1(l), turn2(l), en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~G.report, w, {RP}, {ST('u0()')}))), {KP})):
  %Equal.sym(Nat, L.gained(~G.report, w, {RP}, {ST('u0()')}), {SL}, gain_sil(w, t, turn1(l), turn2(l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), {KP}))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, {SL})), {KP}), end_K(a, p, S.ticks(w), {SL},
    beh(w, t, turn1(l), turn2(l), Nat.mul(2n, 1n+p), a, 0n, en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, 0n, u0(), rate_fits(a, p, le), low_rate(en, ed, tc), low_rate(fn, fd, ts), sup_two(a, p, en, ed, hc), sup_two(a, p, fn, fd, hs), ow, good0(t, Nat.mul(2n, 1n+p), a, An.sixty(ed), An.sixty(fd)))))

# The mixers' two numbers are the ones of BlastClock.
def run_same(t: M.Timing, +l: B.Luck, +q1: R.Rate, +q2: R.Rate) -> {{Pair.emb(Pair.run0(t, l, q1, q2)) == Pair.emb(Run{{Env{{K.gain_of(t), K.full_of(t), turn1(l), turn2(l), R.per_tick(q1), R.per_tick(q2)}}, u0()}}) : G.Live}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def runs({RB}) -> L.sure_from(~G.report, R.per_tick(R.Rate{{a, p}}), 1n, An.guard(en, ed, fn, fd), G.init(G.Job{{Rs.blast_compound(), Pair.two_fed(R.Rate{{cn, cd}}, R.Rate{{sn, sd}}), t, l}})):
  %Equal.sym(G.Live, G.init(G.Job{{Rs.blast_compound(), Pair.two_fed(R.Rate{{cn, cd}}, R.Rate{{sn, sd}}), t, l}}), Pair.emb(Pair.run0(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})), Pair.init_eq(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : L.sure_from(~G.report, R.per_tick(R.Rate{{a, p}}), 1n, An.guard(en, ed, fn, fd), _)
  %Equal.sym(G.Live, Pair.emb(Pair.run0(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})), Pair.emb(Run{{Env{{K.gain_of(t), K.full_of(t), turn1(l), turn2(l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}})}}, u0()}}), run_same(t, l, R.Rate{{cn, cd}}, R.Rate{{sn, sd}})) : L.sure_from(~G.report, R.per_tick(R.Rate{{a, p}}), 1n, An.guard(en, ed, fn, fd), _)
  ({KP}, +w => fair => runs.at(w, {RA},
    owes_fair(w, t, turn1(l), turn2(l), R.per_tick(R.Rate{{cn, cd}}), R.per_tick(R.Rate{{sn, sd}}), en, An.sixty(ed), fn, An.sixty(fd), u0(), fair)))

# The 2x6 with two mixers: 12 tiles, cost 257.
def pair() -> U.Print:
  U.Print{{12n, 257n, Pair.two_fed(R.Rate{{4n, 0n}}, R.Rate{{4n, 0n}})}}

def Meets(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(pair())), rs, Rs.blast_compound(), r, G.tiles_of(U.base_of(pair())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.blast_compound(), r, 1n, L.asked(L.supplied(U.base_of(pair()), gs)), U.begin(Rs.blast_compound(), pair(), rs, M.Nominal{{}}, l), U.begin(Rs.blast_compound(), pair(), rs, M.Float{{}}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{4n, 0n}}), +h: Meets([x, y], r), +g: Meets([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{{+a, +p}} R.Rate{{+cn, +cd}} R.Rate{{+sn, +sd}} R.Rate{{+en, +ed}} R.Rate{{+fn, +fd}}:
      (+g1, +g2) = g
      (+hc, +tc) = g1
      (+g3, +g4) = g2
      (+hs, +ts) = g3
      (runs(M.Nominal{{}}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), runs(M.Float{{}}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{4n, 0n}}), +h: Meets(rs, r), +g: Meets(gs, r)) -> Held(rs, gs, r, l):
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

# The 2x6 with two mixers keeps up at any rate up to 4 blast compound a second, for every
# arrival pattern of spore pods and pyratite that keeps the guarantee and every luck, and it
# delivers under both timings.
law pair_any:
  U.AnyUp(Rs.blast_compound(), pair(), R.Rate{{4n, 0n}})

def pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
''')
NOTE='''# The best print known for two mixers, the 2x6 of 12 tiles and cost 257, keeps up at every
# rate up to the mixers' 4 blast compound a second, whatever pattern spore pods and pyratite come in, for
# every luck, and delivers under both timings (AnyUp of GenUp for the recipe blast compound).
# It never falls more than 26.9 items behind. Written by explore/blast/two/any.py
# after KilnAny.bend.'''
if __name__=='__main__':
    write('BlastPairAny',NOTE,[('Tk1','BlastPairTick'),('Fe','BlastPairFeed'),('Ov1','BlastPairOven'),('Ln','BlastPairLine'),('Pair','BlastPair'),('Two','TwoRuns')],'\n'.join(o),[('I','../Inventory'),('An','KilnAny'),('K','BlastClock'),('S','AnySupply'),('L','GenLaw'),('Rs','GenRecipes'),('U','GenUp')])
