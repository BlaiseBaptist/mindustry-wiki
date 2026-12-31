#!/usr/bin/env python3
"""Writes model/BlastTrioLoop.bend: what holds after each update of a tick in the 6x3 with three mixers."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write
def tot(k,x): return f'total({k}n, {x})'
def sub(s,**kw):
    for k,v in kw.items(): s=re.sub(r'(?<![\w])%s(?![\w])'%k, lambda _:v, s)
    return s
def nest(xs): return xs[0] if len(xs)==1 else f'M.Both({xs[0]}, {nest(xs[1:])})'
def tup(xs): return xs[0] if len(xs)==1 else f'({xs[0]}, {tup(xs[1:])})'
FT={}
for x in ('a','s'):
    for i in '123': FT[x+i]='Nat'
    FT['fl' if x=='a' else 'fs']='Bool'
for b in '89': FT.update({'b'+b:'Pos','lo'+b:'U32','n'+b:'Nat'})
for i in '123': FT.update({'m'+i:'Nat','p'+i:'U32','t'+i:'Nat'})
for b in '34': FT.update({'b'+b:'Pos','lo'+b:'U32','n'+b:'Nat'})
FT.update(n10='Nat',n11='Nat')
Z='Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b8, lo8, n8}, Bl{b9, lo9, n9}, Kl{m1, p1, t1}, Kl{m2, p2, t2}, Kl{m3, p3, t3}, Bl{b3, lo3, n3}, Bl{b4, lo4, n4}, n10, n11}'
ZP=re.sub(r'(?<=[{ ])([a-z]+\d*)(?=[,}])',r'+\1',Z)
def z(**kw): return sub(Z,**kw)
FN=list(FT); FB=', '.join(f'+{k}: {v}' for k,v in FT.items()); FA=', '.join(FN)
FBn=lambda *sk: ', '.join(f'+{k}: {v}' for k,v in FT.items() if k not in sk); FAn=lambda *sk: ', '.join(k for k in FN if k not in sk)
PT=dict(tk='B.Tick',t='M.Timing',m='Nat',l='Nat',q='Nat',jc='Nat',js='Nat',hc='Nat',hs='Nat',gc='Nat',gs='Nat',s0='Nat',h0='Nat',c0='Nat',p01='U32',p02='U32',p03='U32')
PB=', '.join(f'+{k}: {v}' for k,v in PT.items()); PA=', '.join(PT)
WM='B.warm_of(tk)'; FI='B.fire_of(tk)'
FACTS=dict(hl='T.Le(l, Nat.mul(3n, m))',q4='T.Le(q, 4n)',q0=f'Zero({FI}, q)',tc='T.Le(gc, Nat.mul(400n, m))',ts='T.Le(gs, Nat.mul(400n, m))',uc='T.Le(Nat.mul(80n, jc), hc)',us='T.Le(Nat.mul(80n, js), hs)')
FACT=', '.join(f'+{k}: {v}' for k,v in FACTS.items()); FACTA=', '.join(FACTS)
GT={k:'Nat' for k in 'c1 c2 c3 w1 w2 w3 r ta ka tb kb ec es ov'.split()}; GB=', '.join(f'+{k}: {v}' for k,v in GT.items()); GA=', '.join(GT)
V=[tot(k,'done') for k in (0,1,2)]; D3,D4,D8,D9=[tot(k,'done') for k in (3,4,8,9)]
s3=lambda a,b,c: f'Nat.add({a}, Nat.add({b}, {c}))'
NC='Nat.add(Nat.add(Nat.add(a1, a2), a3), size(b8))'; NS='Nat.add(Nat.add(Nat.add(s1, s2), s3), size(b9))'
CC=s3('c1','c2','c3'); WW=s3('w1','w2','w3'); VV=s3(*V); MM=s3('m1','m2','m3')
S='Nat.add(sold, s0)'; HH=f'Nat.add({S}, Nat.add(Nat.add(size(b3), size(b4)), {MM}))'
KA='Nat.add(ka, Nat.mul(3n, m1))'; KB='Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3)))'
C={**{f'ov{i+1}':f'Oven(t, p0{i+1}, p{i+1}, c{i+1}, w{i+1}, {V[i]})' for i in range(3)},
 'lc':f'Line(m, l, hc, jc, gc, Pot{{a1, a2, a3, fl}}, b8, lo8, ec, r, {D8})','ls':f'Line(m, l, hs, js, gs, Pot{{s1, s2, s3, fs}}, b9, lo9, es, r, {D9})',
 'lk':f'Lack({WM}, {VV}, {WW}, {NC}, {NS})','kp':f'Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add({WW}, {CC}))','oo':'K.Over_ok(t, ov)','gl':f'Same(Nat.add(h0, r), {HH})',
 'fa':'Far_o(ta, b3, lo3)','ra':f'Reach_a(ta, {D3}, q, ka)','oa':f'Room_a(q, {KA}, Nat.add(c1, {V[0]}))',
 'fb':'Far_s(tb, b4, lo4)','rb':f'Reach_b(tb, {D4}, q, kb)','ob':f'Room_b(q, {KB}, Nat.add(c2, {V[1]}), Nat.add(c3, {V[2]}))',
 'd1':f'Dues({FI}, {V[0]}, m1, ka)','d2':f'Dues({FI}, {V[1]}, m2, kb)','d3':f'Dues({FI}, {V[2]}, m3, kb)','nl':'{lost == False{} : Bool}'}
CN=list(C); OA='b3, n3, b4, n4, b8, n8, b9, n9'
body=nest(list(C.values())+[f'Ord(0n, u, {OA}, done, todo)']); sig=body
for g in reversed(list(GT)): sig=f'Sigma<&2, &2, Nat, +{g} => {sig}>'
def destr(name='hy',ind='  '):
    r='';cur=name;i=0
    for g in GT: i+=1; r+=f'{ind}(+{g}, +q_{i}) = {cur}\n'; cur=f'q_{i}'
    for c in CN:
        i+=1; nxt='od' if c==CN[-1] else f'q_{i}'; r+=f'{ind}(+k_{c}, +{nxt}) = {cur}\n'; cur=nxt
    return r
LOOP=lambda u,st: f'Loop({PA}, {u}, {st})'
def result(**kw): return tup([kw.get(x,x) for x in GT]+[kw.get('k_'+x,'k_'+x) for x in CN]+[kw['od']])
OR=f'u, {OA}, done, rs'
COMMON=f'{PB}, {FACT}, +u: Nat, {FB}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
COMMONA=f'{PA}, {FACTA}, u, {FA}, done, rs, sold, lost'
CM=lambda *sk: f'{PB}, {FACT}, +u: Nat, {FBn(*sk)}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
CMA=lambda *sk: f'{PA}, {FACTA}, u, {FAn(*sk)}, done, rs, sold, lost'
comps=lambda i,skip=(): ', '.join([f'+k_{c}: {C[c]}' for c in CN if c not in skip]+[f'+od: Ord(0n, 1n+u, {OA}, done, {i}n <> rs)'])
compsa=lambda skip=(): ', '.join([f'k_{c}' for c in CN if c not in skip]+['od'])
HY=lambda i: f'+hy: {LOOP("1n+u", f"St{{{Z}, done, {i}n <> rs, sold, lost}}")}'
o=[]; P=o.append
if __name__=='__main__':
    P(f'''
# ---- The ledger of a tick ----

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

# As much work as updates, or a reason: no power yet, few spore pods or little pyratite.
def Lack(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat) -> Data:
  Either<&2, &2, T.Le(v, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(nc, 23n), T.Le(ns, 23n)>>>

def lack_go(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +nc9: Nat, +ns9: Nat, +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +h: Lack(warm, v, w, nc, ns)) -> Lack(warm, v, w, nc9, ns9):
  match h:
    case Inl{{z}}:
      Inl{{z}}
    case Inr{{Inl{{z}}}}:
      Inr{{Inl{{z}}}}
    case Inr{{Inr{{Inl{{+z}}}}}}:
      Inr{{Inr{{Inl{{A.le_trans(nc9, nc, 23n, lc, z)}}}}}}
    case Inr{{Inr{{Inr{{+z}}}}}}:
      Inr{{Inr{{Inr{{A.le_trans(ns9, ns, 23n, ls, z)}}}}}}

# a1, s1: what the mixer has left. wx: the work it did.
def lack_bake(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +v9: Nat, +w9: Nat, +nc9: Nat, +ns9: Nat, +a1: Nat, +s1: Nat, +wx: Nat, +hv: T.Le(v9, 1n+v), +hw: T.Le(Nat.add(wx, w), w9),
  +la: T.Le(nc9, Nat.add(a1, 23n)), +lb: T.Le(ns9, Nat.add(s1, 23n)), +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +y: Why(warm, a1, s1, wx), +h: Lack(warm, v, w, nc, ns)) -> Lack(warm, v9, w9, nc9, ns9):
  match y h:
    case Inl{{+y}} Inl{{+z}}:
      Inl{{@lin{{V9 <= W9 ;; V: v ;; W: w ;; V9: v9 ;; W9: w9 ;; WX: wx ;; V9 <= 1 + V := hv ;; WX + W <= W9 := hw ;; V <= W := z ;; 1 <= WX := y}}@}}
    case Inr{{Inl{{y}}}} Inl{{z}}:
      Inr{{Inl{{y}}}}
    case Inr{{Inr{{Inl{{+y}}}}}} Inl{{z}}:
      Inr{{Inr{{Inl{{@lin{{NN <= 23 ;; NN: nc9 ;; A1: a1 ;; NN <= A1 + 23 := la ;; A1 <= 0 := y}}@}}}}}}
    case Inr{{Inr{{Inr{{+y}}}}}} Inl{{z}}:
      Inr{{Inr{{Inr{{@lin{{NN <= 23 ;; NN: ns9 ;; A1: s1 ;; NN <= A1 + 23 := lb ;; A1 <= 0 := y}}@}}}}}}
    case y Inr{{Inl{{z}}}}:
      Inr{{Inl{{z}}}}
    case y Inr{{Inr{{Inl{{+z}}}}}}:
      Inr{{Inr{{Inl{{A.le_trans(nc9, nc, 23n, lc, z)}}}}}}
    case y Inr{{Inr{{Inr{{+z}}}}}}:
      Inr{{Inr{{Inr{{A.le_trans(ns9, ns, 23n, ls, z)}}}}}}

# No mixer that had its turn keeps blast compound in vain.
def Dues(+fire: Bool, +v: Nat, +mi: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(v, 0n), Due(fire, mi, k)>

def due_more(fire: Bool, +mi: Nat, +k: Nat, +k1: Nat, +le: T.Le(k, k1), +h: Due(fire, mi, k)) -> Due(fire, mi, k1):
  match fire:
    case True{{}}:
      match h:
        case Inl{{+a}}:
          Inl{{A.le_trans(1n, k, k1, a, le)}}
        case Inr{{a}}:
          Inr{{a}}
    case False{{}}:
      Unit{{}}

def dues_more(+fire: Bool, +v: Nat, +mi: Nat, +k: Nat, +k1: Nat, +le: T.Le(k, k1), +h: Dues(fire, v, mi, k)) -> Dues(fire, v, mi, k1):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{due_more(fire, mi, k, k1, le, a)}}
''')
    for x,OP in (('a',17),('b',3)):
        P(f'''
# The outlet belt's visit.
def reach_{x}_down(tt: Nat, d: Nat, +q: Nat, +k: Nat, +first: T.Le(d, 0n), +h: Reach_{x}(tt, d, q, k)) -> Reach_{x}(A.pred(tt), 1n+d, q, k):
  match tt d h:
    case 0n d h:
      Inl{{{{==}}}}
    case 1n+(+tt) d Inl{{a}}:
      is_clash(Reach_{x}(tt, 1n+d, q, k), a)
    case 1n+(+tt) +d Inr{{+a}}:
      Inr{{@lin{{TT + (1 + D) <= {OP} + R ;; TT: tt ;; D: d ;; R: far_off(q, k) ;; (1 + TT) + D <= {OP} + R := a}}@}}
''')
    P(f'''
# ---- The whole print in a tick ----
#
# tk: the tick. m, l: the mixers owe l / m of a tick each tick. q: ticks until the mixers push out
# what waits. jc, js, hc, hs, gc, gs: see Line, for spore pods and pyratite. s0: blast compound that left the
# print before this tick. h0: all the blast compound, c0: the ticks that the crafts still took, when the tick began.
# u: updates that the loop has left. Of the state after some updates it holds that there are c1, c2, ... with:
def Loop({PB}, +u: Nat, x: St) -> Data:
  match x:
    case St{{{ZP}, +done, +todo, +sold, +lost}}:
      {sig}
''')
    for i in (5,6,7,12,13):
        P(f"def loop{i}({COMMON}, {HY(i)}) -> {LOOP('u',f'St{{{Z}, {i}n <> done, rs, sold, lost}}')}:\n{destr()}  {result(od=f'ord_turn{i}({OR}, od)')}")
    for i in (10,11):
        z1=z(**{f'n{i}':f'nap(n{i})'})
        P(f"def rs{i}(gone: Bool, {COMMON}, {HY(i)}) -> {LOOP('u',f'rest(gone, {z1}, {i}n, done, rs, sold, lost)')}:\n  match gone:\n    case True{{}}:\n{destr(ind='      ')}      {result(od=f'ord_sleep{i}({OR}, od)')}\n"
          f"    case False{{}}:\n{destr(ind='      ')}      {result(od=f'ord_turn{i}({OR}, od)')}")
    BL={8:dict(x='c',pot='Pot{a1, a2, a3, fl}',e='ec',top='tc',up='uc',comp='lc',D=D8,sum=NC,l='True{}',put='put_l',turn='turn_l',par='s1, s2, s3, fs, Bl{b9, lo9, n9}'),
        9:dict(x='s',pot='Pot{s1, s2, s3, fs}',e='es',top='ts',up='us',comp='ls',D=D9,sum=NS,l='False{}',put='put_s',turn='turn_s',par='a1, a2, a3, fl, Bl{b8, lo8, n8}')}
    KS='Kl{m1, p1, t1}, Kl{m2, p2, t2}, Kl{m3, p3, t3}'
    for i,q in BL.items():
        x=q['x']; b=f'b{i}'; lo=f'lo{i}'; n=f'n{i}'; LA=f'm, l, h{x}, j{x}, g{x}'; lead=lambda p: f'M.lead({p}, fast(), M.one())'
        puta=f"{q['par']}, {KS}, Bl{{b3, lo3, n3}}, Bl{{b4, lo4, n4}}, n10, n11, done, rs, sold, lost"
        lined=f"Lined({LA}, r, {q['D']}, o)"; n1='Nat.add(Nat.add(Nat.add(x1, x2), x3), size(bx))'
        lk0=lambda nc,ns,p1,p2: f'lack_go({WM}, {VV}, {WW}, {NC}, {NS}, {nc}, {ns}, {p1}, {p2}, k_lk)'
        rf=lambda s: f'A.le_refl({s})'
        P(f'''
def line_less{i}(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +k1: Pot, +b1: Pos, +lo1: U32, +e1: Nat, +r: Nat, +d: Nat, +d1: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, r, d), +l1: Line(m, l, h, j, g, k1, b1, lo1, e1, r, d1)) -> T.Le(Nat.add(stock(k1), size(b1)), Nat.add(stock(k), size(b))):
  +x = {{line_same(m, l, h, j, g, k, b, lo, e, r, d, ln) : Same(Nat.add(Nat.add(stock(k), size(b)), r), j)}}
  +y = {{line_same(m, l, h, j, g, k1, b1, lo1, e1, r, d1, l1) : Same(Nat.add(Nat.add(stock(k1), size(b1)), r), j)}}
  @lin{{A1 <= A0 ;; A0: Nat.add(stock(k), size(b)) ;; A1: Nat.add(stock(k1), size(b1)) ;; R: r ;; J: j ;; J <= A0 + R := same_r(Nat.add(Nat.add(stock(k), size(b)), r), j, x) ;; A1 + R <= J := same_l(Nat.add(Nat.add(stock(k1), size(b1)), r), j, y)}}@
''' if i==8 else '')
        if i==8: P('''
def line_same(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Same(Nat.add(Nat.add(stock(k), size(b)), r), j):
  (+a, +l1) = ln
  (+b1, +l2) = l1
  (+c, +l3) = l2
  (+d1, +s) = l3
  s
''')
        less=f"line_less8({LA}, {q['pot']}, {b}, {lo}, {q['e']}, Pot{{x1, x2, x3, fx}}, bx, lx, ex, r, {q['D']}, 1n+{q['D']}, k_old, l1)"
        P(f'''
def put{i}(o: Out, {COMMON}, {GB}, +ln: {lined}, +k_old: {C[q['comp']]}, {comps(i,(q['comp'],))}) -> {LOOP('u',f"{q['put']}(o, {puta})")}:
  match o:
    case Out{{Pot{{+x1, +x2, +x3, +fx}}, +bx, +lx}}:
      (+ex, +l1) = ln
      {result(**{q['e']:'ex','k_'+q['comp']:'l1','k_lk':lk0(n1,NS,less,rf(NS)) if i==8 else lk0(NC,n1,rf(NC),less),'od':f'ord_turn{i}({OR}, bx, 0n, {{==}}, od)'})}
''')
        zz=z(**{b:'P0{}',lo:'M.one()',n:f'nap({n})'}); e0=lambda s: sub(s,**{b:'P0{}'})
        le=lambda d1,p: f"line_empty({LA}, {q['pot']}, {lo}, {q['e']}, r, {q['D']}, {d1}, {p}, {q['top']}, k_{q['comp']})"
        oe=e0(OR); hy0=e0(HY(i))
        P(f'''
def rs{i}(gone: Bool, {CM(b)}, +is_: {{Nat.is_eq(nap({n}), 60n) == gone : Bool}}, {hy0}) -> {LOOP('u',f'rest(gone, {zz}, {i}n, done, rs, sold, lost)')}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      +fi = {{ord_first{i}({oe}, od) : T.Le({q['D']}, 0n)}}
      {result(**{q['e']:'0n','k_'+q['comp']:le(q['D'],f"A.le_trans({q['D']}, 0n, 1n, fi, {{==}})"),'od':f'ord_sleep{i}({oe}, nap({n}), is_, od)'})}
    case False{{}}:
{destr(ind='      ')}      +fi = {{ord_first{i}({oe}, od) : T.Le({q['D']}, 0n)}}
      {result(**{q['e']:'0n','k_'+q['comp']:le('1n+'+q['D'],'fi'),'od':f'ord_turn{i}({oe}, P0{{}}, nap({n}), is_, od)'})}
''')
        cases=''
        for nn,pat,mv in ((1,'P1{+p}',f"mv1({q['l']}, {q['pot']}, {lead('p')})"),(2,'P2{+p, +qq}',f"mv2({q['l']}, {q['pot']}, {lead('p')}, qq)"),(3,'P3{+p, +qq, +rr}',f"mv3({q['l']}, {q['pot']}, {lead('p')}, qq, rr)")):
            bb=pat.replace('+',''); s_=lambda t: sub(t,**{b:bb}); ps={1:'p',2:'p, qq',3:'p, qq, rr'}[nn]
            lna=f"{LA}, {q['pot']}, {bb}, {lo}, {q['e']}, r, {q['D']}, k_{q['comp']}"
            cases+=f'''    case {pat}:
{destr(ind='      ')}      put{i}({mv}, {s_(COMMONA)}, {GA},
        line_went({mv}, {q['D']}, {LA}, {q['pot']}, {bb}, {lo}, {q['e']}, r, ord_first{i}({s_(OR)}, od), hl, {q['top']}, {q['up']},
          went{nn}({q['l']}, {q['e']}, {q['pot']}, {ps}, {lo}, line_fits({lna}), line_belt({lna})), k_{q['comp']}), k_{q['comp']}, {compsa((q['comp'],))})
'''
        tt=f"{q['turn']}({b}, {n}, a1, a2, a3, fl, s1, s2, s3, fs, {'Bl{b9, lo9, n9}' if i==8 else 'Bl{b8, lo8, n8}'}, {KS}, Bl{{b3, lo3, n3}}, Bl{{b4, lo4, n4}}, n10, n11, done, rs, sold, lost)"
        P(f'''
def loop{i}({b}: Pos, {CM(b)}, {HY(i)}) -> {LOOP('u',tt)}:
  match {b}:
    case P0{{}}:
      rs{i}(Nat.is_eq(nap({n}), 60n), {CMA(b)}, {{==}}, hy)
{cases}''')
    # ---- outlet belts
    OU={3:dict(x='a',v='18790482',turn='turn_o1',put='put_o1',D=D3,sell='sell_o_ok',near='Near_o',oth='Bl{b4, lo4, n4}',S1='(NX + N4)',S0='(N3 + N4)',ot='N4: size(b4)'),4:dict(x='b',v='43003360',turn='turn_o2',put='put_o2',D=D4,sell='sell_ok',near='Near_s',oth='Bl{b3, lo3, n3}',S1='(N3 + NX)',S0='(N3 + N4)',ot='N3: size(b3)')}
    P('''
def Near_o(+s: Nat, +tt: Nat, o: Sold) -> Data:
  match o:
    case Sold{+x, +b, +lo}:
      M.Both(Same(Nat.add(x, size(b)), s), Far_o(A.pred(tt), b, lo))

# The slow belt is the one of TwoRuns.
def ours(o: Two.Sold) -> Sold:
  match o:
    case Two.Sold{x, b, lo}:
      Sold{x, b, lo}

def ours1(end: Bool, +x: Nat, +p: U32) -> {sl1(end, x, p) == ours(Two.o1(end, x, p)) : Sold}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def ours2(end: Bool, +x: Nat, +p: U32, +q: U32) -> {sl2(end, 18790482, x, p, q) == ours(Two.o2(end, x, p, q)) : Sold}:
  match end:
    case False{}:
      {==}
    case True{}:
      ours1(U32.is_le(M.one(), M.lead(q, slow(), M.one())), 1n+x, M.lead(q, slow(), M.one()))

def ours3(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32) -> {sl3(end, 18790482, x, p, q, r) == ours(Two.o3(end, x, p, q, r)) : Sold}:
  match end:
    case False{}:
      {==}
    case True{}:
      ours2(U32.is_le(M.one(), M.lead(q, slow(), M.one())), 1n+x, M.lead(q, slow(), M.one()), r)

def near_ours(o: Two.Sold, +s: Nat, +tt: Nat, +h: Two.Sent_far(s, tt, o)) -> Near_o(s, tt, ours(o)):
  match o:
    case Two.Sold{+x, +b, +lo}:
      h

def near_sell(+o: Sold, +o1: Two.Sold, +s: Nat, +tt: Nat, +e: {o == ours(o1) : Sold}, +h: Two.Sent_far(s, tt, o1)) -> Near_o(s, tt, o):
  %Equal.sym(Sold, o, ours(o1), e) : Near_o(s, tt, _)
  near_ours(o1, s, tt, h)

def sell_o_ok(b: Pos, +x: Nat, +tt: Nat, +lo: U32, +h: Far_o(tt, b, lo)) -> Near_o(Nat.add(x, size(b)), tt, sell(18790482, x, b)):
  match b:
    case P0{}:
      ((A.le_refl(Nat.add(x, 0n)), A.le_refl(Nat.add(x, 0n))), far_empty(A.pred(tt)))
    case P1{+p}:
      near_sell(sv1(x, M.lead(p, slow(), M.one())), Two.ov1(x, M.lead(p, slow(), M.one())), Nat.add(x, 1n), tt, ours1(U32.is_le(M.one(), M.lead(p, slow(), M.one())), x, M.lead(p, slow(), M.one())), Two.sent_ok(P1{p}, x, tt, lo, h))
    case P2{+p, +q}:
      near_sell(sv2(18790482, x, M.lead(p, slow(), M.one()), q), Two.ov2(x, M.lead(p, slow(), M.one()), q), Nat.add(x, 2n), tt, ours2(U32.is_le(M.one(), M.lead(p, slow(), M.one())), x, M.lead(p, slow(), M.one()), q), Two.sent_ok(P2{p, q}, x, tt, lo, h))
    case P3{+p, +q, +r}:
      near_sell(sv3(18790482, x, M.lead(p, slow(), M.one()), q, r), Two.ov3(x, M.lead(p, slow(), M.one()), q, r), Nat.add(x, 3n), tt, ours3(U32.is_le(M.one(), M.lead(p, slow(), M.one())), x, M.lead(p, slow(), M.one()), q, r), Two.sent_ok(P3{p, q, r}, x, tt, lo, h))

def far_s_empty(+tt: Nat) -> Far_s(tt, P0{}, M.one()):
  (0n, ((Unit{}, low_one_s()), A.zero_le(tt)))
''')
    for i,q in OU.items():
        x=q['x']; b=f'b{i}'; lo=f'lo{i}'; n=f'n{i}'; tt='t'+x; far='k_f'+x; rea='k_r'+x
        VA=f"XX: x ;; S0: s0 ;; SO: sold ;; NX: size(bx) ;; {'N3' if i==3 else 'N4'}: size({b}) ;; {q['ot']} ;; MM: {MM} ;; H0: h0 ;; R: r"; NI='N3' if i==3 else 'N4'
        P(f'''
def put{i}(o: Sold, {COMMON}, {GB}, +sn: {q['near']}(Nat.add(sold, size({b})), {tt}, o), {comps(i)}) -> {LOOP('u',f"{q['put']}(o, a1, a2, a3, fl, s1, s2, s3, fs, Bl{{b8, lo8, n8}}, Bl{{b9, lo9, n9}}, {KS}, {q['oth']}, n10, n11, done, rs, lost)")}:
  match o:
    case Sold{{+x, +bx, +lx}}:
      (+sm, +fr) = sn
      (+sm1, +sm2) = sm
      (+gl1, +gl2) = k_gl
      {result(**{tt:f'A.pred({tt})',far:'fr',rea:f"reach_{x}_down({tt}, {q['D']}, q, k{x}, ord_first{i}({OR}, od), {rea})",
        'k_gl':f"(@lin{{H0 + R <= (XX + S0) + ({q['S1']} + MM) ;; {VA} ;; H0 + R <= (SO + S0) + ({q['S0']} + MM) := gl1 ;; SO + {NI} <= XX + NX := sm2}}@, @lin{{(XX + S0) + ({q['S1']} + MM) <= H0 + R ;; {VA} ;; (SO + S0) + ({q['S0']} + MM) <= H0 + R := gl2 ;; XX + NX <= SO + {NI} := sm1}}@)",
        'od':f'ord_turn{i}({OR}, bx, 0n, {{==}}, od)'})}
''')
        b0=lambda s: sub(s,**{b:'P0{}'}); zz=z(**{b:'P0{}',lo:'M.one()',n:f'nap({n})'})
        em={3:'far_empty(0n)',4:'far_s_empty(0n)'}[i]
        P(f'''
def rs{i}(gone: Bool, {CM(b)}, +is_: {{Nat.is_eq(nap({n}), 60n) == gone : Bool}}, {b0(HY(i))}) -> {LOOP('u',f'rest(gone, {zz}, {i}n, done, rs, sold, lost)')}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      {result(**{tt:'0n',far:em,rea:'Inl{{==}}','od':f'ord_sleep{i}({b0(OR)}, nap({n}), is_, od)'})}
    case False{{}}:
{destr(ind='      ')}      {result(**{tt:'0n',far:em,rea:'Inl{{==}}','od':f'ord_turn{i}({b0(OR)}, P0{{}}, nap({n}), is_, od)'})}
''')
        cases=''
        for nn,pat in ((1,'P1{+p}'),(2,'P2{+p, +qq}'),(3,'P3{+p, +qq, +rr}')):
            bb=pat.replace('+','')
            cases+=f"    case {pat}:\n{destr(ind='      ')}      put{i}(sell({q['v']}, sold, {bb}), {sub(COMMONA,**{b:bb})}, {GA}, {q['sell']}({bb}, sold, {tt}, {lo}, {far}), {compsa()})\n"
        P(f'''
def loop{i}({b}: Pos, {CM(b)}, {HY(i)}) -> {LOOP('u',f"{q['turn']}({b}, {n}, a1, a2, a3, fl, s1, s2, s3, fs, Bl{{b8, lo8, n8}}, Bl{{b9, lo9, n9}}, {KS}, {q['oth']}, n10, n11, done, rs, sold, lost)")}:
  match {b}:
    case P0{{}}:
      rs{i}(Nat.is_eq(nap({n}), 60n), {CMA(b)}, {{==}}, hy)
{cases}''')
    # ---- mixers
    P('''
# The mixers' numbers and lists are as they should be.
def Geared(+t: M.Timing, +e: Gear) -> Data:
  M.Both({gain(e) == K.gain_of(t) : U32}, M.Both({mark(e) == K.full_of(t) : U32}, M.Both(M.Yes(has0(nest_a(e))), M.Both(M.Yes(has0(nest_b(e))), M.Yes(has0(nest_c(e)))))))
''')
    LET='abc'; MO={0:('m2','m3'),1:('m1','m3'),2:('m1','m2')}
    for i in (0,1,2):
        j=str(i+1); zz='a' if i==0 else 'b'; bn='3' if i==0 else '4'; kk='k'+zz; tt='t'+zz; b='b'+bn; lo='lo'+bn; n='n'+bn; D=D3 if i==0 else D4
        oth={1:'3',2:'2'}.get(i)
        side='False{}' if i!=1 else 'True{}'; y='M.middle()' if i==1 else '0'; TO='3n' if i==0 else '4n'
        yy=f'Nat.add(c{oth}, {V[int(oth)-1]})' if oth else ''
        ex=f'm{oth}, {yy}, ' if oth else ''
        BK=f"Baked_{zz}(t, {WM}, {FI}, q, {kk}, {D}, {ex}a{j}, s{j}, m{j}, c{j}, p{j}, {b}, {n}, rs, o)"
        rest3=lambda pre,new: s3(*[new if k==i else f'{pre}{k+1}' for k in range(3)])
        potn=lambda pre,new,fl: 'Pot{'+', '.join(new if k==i else f'{pre}{k+1}' for k in range(3))+f', {fl}}}'
        sum3=lambda pre,new: 'Nat.add(Nat.add('+', '.join([new if k==i else f'{pre}{k+1}' for k in range(2)])+'), '+(new if i==2 else f'{pre}3')+')'
        l3=lambda pre,new: '('+(new if i==0 else pre+'1')+' + ('+(new if i==1 else pre+'2')+' + '+(new if i==2 else pre+'3')+'))'   # right nested
        lf=lambda pre,new: '(('+(new if i==0 else pre+'1')+' + '+(new if i==1 else pre+'2')+') + '+(new if i==2 else pre+'3')+')'
        v1=lambda pre,ft: ' ;; '.join(f'{pre}{k+1}: {ft}{k+1}' for k in range(3))
        def lb(x,ft,new,b_,lo_,e_,D_,p,fl):
            sm=(f"(@lin{{{lf('A','AX')} + R1 <= {lf('A','A'+j)} ;; {v1('A',ft)} ;; AX: {new} ;; R1: r1 ;; AX + R1 <= A{j} := {p}1}}@, @lin{{{lf('A','A'+j)} <= {lf('A','AX')} + R1 ;; {v1('A',ft)} ;; AX: {new} ;; R1: r1 ;; A{j} <= AX + R1 := {p}2}}@)")
            fit=tup([f"@lin{{AX <= 10 ;; AX: {new} ;; R1: r1 ;; A0: {ft}{j} ;; AX + R1 <= A0 := {p}1 ;; A0 <= 10 := {x}f{j}}}@" if k==i else f'{x}f{k+1}' for k in range(3)])
            return f"line_bake(m, l, h{x}, j{x}, g{x}, Pot{{{ft}1, {ft}2, {ft}3, {fl}}}, {potn(ft,new,fl)}, {b_}, {lo_}, {e_}, r, r1, {D_}, {fit}, {sm}, k_l{x})"
        o2=[k for k in range(3) if k!=i]
        low=lambda ft,new,b_,x: f"@lin{{{lf('A','AX')} + N <= AX + 23 ;; {' ;; '.join(f'A{k+1}: {ft}{k+1}' for k in o2)} ;; AX: {new} ;; N: size({b_}) ;; N <= 3 := size_most({b_}) ;; {' ;; '.join(f'A{k+1} <= 10 := {x}f{k+1}' for k in o2)}}}@"
        dn=lambda ft,new,b_,p: f"@lin{{{lf('A','AX')} + N <= {lf('A','A'+j)} + N ;; {v1('A',ft)} ;; AX: {new} ;; N: size({b_}) ;; R1: r1 ;; AX + R1 <= A{j} := {p}1}}@"
        VN=s3(*[('1n+' if k==i else '')+V[k] for k in range(3)])
        vv=' ;; '.join(f'V{k+1}: {V[k]}' for k in range(3))
        lk=(f"lack_bake({WM}, {VV}, {WW}, {NC}, {NS}, {VN}, {rest3('w','wx')}, Nat.add({sum3('a','ax')}, size(b8)), Nat.add({sum3('s','sx')}, size(b9)), ax, sx, wx, @lin{{{l3('V',f'(1 + V{j})')} <= 1 + (V1 + (V2 + V3)) ;; {vv}}}@, "
            f"@lin{{WX + (W1 + (W2 + W3)) <= {l3('W','WX')} ;; {v1('W','w')} ;; WX: wx ;; W{j} <= 0 := wz}}@, {low('a','ax','b8','c')}, {low('s','sx','b9','s')}, {dn('a','ax','b8','ra')}, {dn('s','sx','b9','rs')}, why, k_lk)")
        KV=f"{v1('W','w')} ;; {v1('C','c')} ;; WX: wx ;; CX: cx ;; R: r ;; R1: r1 ;; C0: c0 ;; OO: oo_ ;; OV: ov"
        kp=(f"(@lin{{(80*(R1 + R) + C0) + (OO + OV) <= {l3('W','WX')} + {l3('C','CX')} ;; {KV} ;; (80*R + C0) + OV <= (W1 + (W2 + W3)) + (C1 + (C2 + C3)) := kp1 ;; (80*R1 + C{j}) + OO <= WX + CX := rc1 ;; W{j} <= 0 := wz}}@, "
            f"@lin{{{l3('W','WX')} + {l3('C','CX')} <= (80*(R1 + R) + C0) + (OO + OV) ;; {KV} ;; (W1 + (W2 + W3)) + (C1 + (C2 + C3)) <= (80*R + C0) + OV := kp2 ;; WX + CX <= (80*R1 + C{j}) + OO := rc2}}@)")
        GV=f"{v1('MI','m')} ;; MX: mx ;; N3: size(b3) ;; N4: size(b4) ;; NX: size(bx) ;; S: {S} ;; H0: h0 ;; R: r ;; R1: r1"
        NN='(NX + N4)' if i==0 else '(N3 + NX)'; NB='N'+bn
        gl=(f"(@lin{{H0 + (R1 + R) <= S + ({NN} + {l3('MI','MX')}) ;; {GV} ;; H0 + R <= S + ((N3 + N4) + (MI1 + (MI2 + MI3))) := gl1 ;; (MI{j} + {NB}) + R1 <= MX + NX := rg1}}@, "
            f"@lin{{S + ({NN} + {l3('MI','MX')}) <= H0 + (R1 + R) ;; {GV} ;; S + ((N3 + N4) + (MI1 + (MI2 + MI3))) <= H0 + R := gl2 ;; MX + NX <= (MI{j} + {NB}) + R1 := rg2}}@)")
        up1=f"@lin{{CX + 1 <= CX + (1 + V) ;; CX: cx ;; V: {V[i]}}}@"; xn=f'Nat.add(cx, 1n+{V[i]})'
        if i==0: room=f"room_a_to(q, Nat.add(kx, Nat.mul(3n, mx)), Nat.add(cx, 1n), Nat.add(kx, Nat.mul(3n, mx)), {xn}, A.le_refl(Nat.add(kx, Nat.mul(3n, mx))), {up1}, rm)"
        else:
            kq=f'Nat.add(kx, Nat.mul(2n, Nat.add(mx, m{oth})))'
            if i==1: room=f"room_b_to(q, {kq}, Nat.add(cx, 1n), {yy}, {kq}, {xn}, {yy}, A.le_refl({kq}), {up1}, A.le_refl({yy}), rm)"
            else:
                k9='Nat.add(kx, Nat.mul(2n, Nat.add(m2, mx)))'
                room=f"room_b_to(q, {kq}, {yy}, Nat.add(cx, 1n), {k9}, {yy}, {xn}, @lin{{K + 2*(MO + MX) <= K + 2*(MX + MO) ;; K: kx ;; MO: m2 ;; MX: mx}}@, A.le_refl({yy}), {up1}, room_b_swap(q, {kq}, Nat.add(cx, 1n), {yy}, rm))"
        ov=f"(cl, (@lin{{WX <= 2*(1 + V) ;; WX: wx ;; V: {V[i]} ;; WX <= 2 := wx2}}@, (Inl{{A.zero_le({V[i]})}}, oven_did(t, p0{j}, p{j}, c{j}, w{j}, {V[i]}, wx, px, ord_first{i}({OR}, od), k_ov{j}, dd))))"
        od=f"ord_woken{bn}(u, {OA}, {i}n <> done, rs, bx, nx, rx, wok, ord_turn{i}({OR}, od))"
        ch={f'c{j}':'cx',f'w{j}':'wx','r':'Nat.add(r1, r)','ov':'Nat.add(oo_, ov)','k_oo':'K.over_add(t, oo_, ov, ot, k_oo)',tt:'tx',kk:'kx',f'k_ov{j}':ov,'k_lc':lb('c','a','ax','b8','lo8','ec',D8,'ra','fl'),'k_ls':lb('s','s','sx','b9','lo9','es',D9,'rs','fs'),'k_lk':lk,'k_kp':kp,'k_gl':gl,
            'k_f'+zz:'fr','k_r'+zz:'rx_','k_o'+zz:room,f'k_d{j}':'Inr{due}','od':od}
        if oth: ch['k_d'+oth]=f"dues_more({FI}, {V[int(oth)-1]}, m{oth}, kb, kx, more, k_d{oth})"
        L='ABC'[i]; PAR={0:'a2, a3, fl, s2, s3, fs, Bl{b8, lo8, n8}, Bl{b9, lo9, n9}, Kl{m2, p2, t2}, Kl{m3, p3, t3}, Bl{b4, lo4, n4}',1:'a1, a3, fl, s1, s3, fs, Bl{b8, lo8, n8}, Bl{b9, lo9, n9}, Kl{m1, p1, t1}, Kl{m3, p3, t3}, Bl{b3, lo3, n3}',2:'a1, a2, fl, s1, s2, fs, Bl{b8, lo8, n8}, Bl{b9, lo9, n9}, Kl{m1, p1, t1}, Kl{m2, p2, t2}, Bl{b3, lo3, n3}'}[i]
        sk=(f'd{j}','f'+zz,'r'+zz,'o'+zz)
        opens=''; 
        for a_,b_,c_ in [('cf1', 'cf', 'of_c'), ('cf2', 'cf3', 'cf'), ('sf1', 'sf', 'of_s'), ('sf2', 'sf3', 'sf'), ('kx', 'j1', 'bk'), ('tx', 'j2', 'j1'), ('cx', 'j3', 'j2'), ('wx', 'j4', 'j3'), ('r1', 'j5a', 'j4'), ('oo_', 'j5', 'j5a'), ('wk', 'j6', 'j5'), ('cl', 'i1', 'wk'), ('wx2', 'i2', 'i1'), ('ra', 'i3', 'i2'), ('ra1', 'ra2', 'ra'), ('rs_', 'i4', 'i3'), ('rs1', 'rs2', 'rs_'), ('rg', 'i5', 'i4'), ('rg1', 'rg2', 'rg'), ('rc', 'i6', 'i5'), ('rc1', 'rc2', 'rc'), ('ot', 'i7', 'i6'), ('dd', 'why', 'i7'), ('fr', 'j7', 'j6'), ('rx_', 'j8', 'j7'), ('rm', 'j9', 'j8'), ('more', 'j10', 'j9'), ('due', 'wok', 'j10'), ('kp1', 'kp2', 'k_kp'), ('gl1', 'gl2', 'k_gl')]: opens+=f'      (+{a_}, +{b_}) = {c_}\n'
        P(f'''
def bake{i}(o: Kv, {COMMON}, {GB}, +wz: T.Le(w{j}, 0n), +of_c: Fits(Pot{{a1, a2, a3, fl}}), +of_s: Fits(Pot{{s1, s2, s3, fs}}), +bk: {BK}, {comps(i,sk)}) -> {LOOP('u',f'put_{L}(o, {PAR}, n10, n11, done, sold, lost)')}:
  match o:
    case Kv{{+ax, +sx, Kl{{+mx, +px, +tn}}, Bl{{+bx, +lx, +nx}}, +rx}}:
{opens}      {result(**ch)}
''')
        MK=lambda g,f_: f"mkiln(tk, a{j}, s{j}, Kl{{m{j}, p{j}, t{j}}}, {g}, {f_}, nest_{LET[i]}(e), {side}, Bl{{{b}, {lo}, {n}}}, rs, {y}, {TO})"
        BK2=lambda g,f_: BK[:-2]+MK(g,f_)+')'
        clk=lambda k: f'oven_clk(t, p0{k}, p{k}, c{k}, w{k}, {V[int(k)-1]}, k_ov{k})'
        vz=f"ord_first{i}({OR}, od)"
        x0=f"@lin{{CC + V <= CC ;; CC: c{j} ;; V: {V[i]} ;; V <= 0 := {vz}}}@"
        if i==0: rm=f"room_a_to(q, {KA}, Nat.add(c1, {V[0]}), {KA}, c1, A.le_refl({KA}), {x0}, k_oa)"
        elif i==1: rm=f"room_b_to(q, {KB}, Nat.add(c2, {V[1]}), {yy}, {KB}, c2, {yy}, A.le_refl({KB}), {x0}, A.le_refl({yy}), k_ob)"
        else:
            KQ='Nat.add(kb, Nat.mul(2n, Nat.add(m3, m2)))'
            rm=f"room_b_swap(q, {KQ}, {yy}, c3, room_b_to(q, {KB}, {yy}, Nat.add(c3, {V[2]}), {KQ}, {yy}, c3, @lin{{K + 2*(M3 + M2) <= K + 2*(M2 + M3) ;; K: kb ;; M2: m2 ;; M3: m3}}@, A.le_refl({yy}), {x0}, k_ob))"
        y30=f"@lin{{CC + V <= 80 ;; CC: c{oth} ;; V: {V[int(oth)-1]} ;; CC <= 79 := K.clk_le(t, c{oth}, p{oth}, {clk(oth)}) ;; V <= 1 := ord_low{int(oth)-1}(0n, 1n+{OA and 'u'}, {OA}, done, {i}n <> rs, od)}}@, " if oth else ''
        sd=f'{side}, ' if oth else ''
        ks=lambda x,pot,b_,lo_,e_,D_: f'line_fits(m, l, h{x}, j{x}, g{x}, {pot}, {b_}, {lo_}, {e_}, r, {D_}, k_l{x})'
        P(f'''
def loop{i}({COMMON}, +e: Gear, +hg: Geared(t, e), {HY(i)}) -> {LOOP('u',f'turn_{L}(a{j}, s{j}, Kl{{m{j}, p{j}, t{j}}}, Bl{{{b}, {lo}, {n}}}, {PAR}, n10, n11, e, tk, done, rs, sold, lost)')}:
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +gc_) = g3
{destr()}  +kl = {{kiln_{zz}(tk, t, q, {kk}, {D}, {ex}a{j}, s{j}, m{j}, c{j}, p{j}, {b}, {n}, rs, {tt}, {lo}, t{j}, nest_{LET[i]}(e), {sd}{y}, {{==}}, {['ga','gb','gc_'][i]}, {clk(j)}, q0, ord_low{bn}(0n, 1n+u, {OA}, done, {i}n <> rs, od), q4, {y30}k_f{zz}, k_r{zz}, {rm}) :
    {BK2('K.gain_of(t)','K.full_of(t)')}}}
  bake{i}({MK('gain(e)','mark(e)')}, {COMMONA}, {GA}, oven_none(t, p0{j}, p{j}, c{j}, w{j}, {V[i]}, {vz}, k_ov{j}), {ks('c','Pot{a1, a2, a3, fl}','b8','lo8','ec',D8)}, {ks('s','Pot{s1, s2, s3, fs}','b9','lo9','es',D9)},
    (%Equal.sym(U32, gain(e), K.gain_of(t), eg) : {BK2('_','mark(e)')}; (%Equal.sym(U32, mark(e), K.full_of(t), em) : {BK2('K.gain_of(t)','_')}; kl)), {compsa(sk)})
''')
    call=lambda i: (f'loop{i}({COMMONA}, e, hg, hy)' if i<3 else f"loop{i}(b{i}, {CMA(f'b{i}')}, hy)" if i in (3,4,8,9) else f'rs{i}(Nat.is_eq(nap(n{i}), 60n), {COMMONA}, hy)' if i in (10,11) else f'loop{i}({COMMONA}, hy)')
    P(f'''
# Any block's update.
def visit_ok(i: Nat, {COMMON}, +e: Gear, +hg: Geared(t, e), +hy: {LOOP('1n+u',f'St{{{Z}, done, i <> rs, sold, lost}}')}) -> {LOOP('u',f'mvis(i, {Z}, e, tk, done, rs, sold, lost)')}:
  match i:
'''+''.join(f'    case {i}n:\n      {call(i)}\n' for i in range(14))+f'''    case 14n+(+j):
{destr(ind='      ')}      Empty.absurd({LOOP('u',f'mvis(14n+j, {Z}, e, tk, done, rs, sold, lost)')}, ord_none(1n+u, {OA}, done, rs, j, od))

# When the loop is through: nobody is left.
def Through({PB}, x: St) -> Data:
  match x:
    case St{{+z, +done, Nil{{}}, +sold, +lost}}:
      {LOOP('0n','St{z, done, Nil{}, sold, lost}')}
    case St{{z, done, Con{{i, r}}, sold, lost}}:
      {{False{{}} == True{{}} : Bool}}

def through_ok({PB}, +u: Nat, {FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hy: {LOOP('u',f'St{{{Z}, done, Nil{{}}, sold, lost}}')}) -> {LOOP('0n',f'St{{{Z}, done, Nil{{}}, sold, lost}}')}:
{destr()}  {result(od=f'ord_done(u, {OA}, done, od)')}

def run_ok(fuel: Nat, {PB}, {FACT}, +e: Gear, +hg: Geared(t, e), x: St, +hy: {LOOP('fuel','x')}) -> Through({PA}, mrun(fuel, e, tk, x)):
  match fuel x:
    case 0n St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
      hy
    case 0n St{{{ZP}, +done, Con{{+i, +rs}}, +sold, +lost}}:
{destr(ind='      ')}      ord_out({OA}, done, i, rs, od)
    case 1n+(+k) St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
      through_ok({PA}, 1n+k, {FA}, done, sold, lost, hy)
    case 1n+(+k) St{{{ZP}, +done, Con{{+i, +rs}}, +sold, +lost}}:
      run_ok(k, {PA}, {FACTA}, e, hg, mvis(i, {Z}, e, tk, done, rs, sold, lost), visit_ok(i, {PA}, {FACTA}, k, {FA}, done, rs, sold, lost, e, hg, hy))
''')
    from count import split, AB, CS
    P(f'''
def ord_done(+u: Nat, {AB}, +done: +List<Nat>, +h: Ord(0n, u, {OA}, done, Nil{{}})) -> Ord(0n, 0n, {OA}, done, Nil{{}}):
{split()}  {tup([f'h{c}' for c in CS[:-1]]+['{==}'])}

def ord_out({AB}, +done: +List<Nat>, +i: Nat, +rs: +List<Nat>, +h: Ord(0n, 0n, {OA}, done, i <> rs)) -> {{False{{}} == True{{}} : Bool}}:
{split()}  hleft
''')
    txt='\n\n'.join(o)
    write('BlastTrioLoop','''# What holds after each update of a tick in the 6x3 with three mixers, in any order of the
# updates (run_ok): the lines hold what the feeds left, the mixers did three ticks of work or
# there is a reason, and the blast compound gets out before the next.
# Written by explore/blast/three/loop3.py.''',[('Kn','BlastTrioOven'),('Ln','BlastTrioLine'),('Od','BlastTrioOrder'),('Bt','BlastTrioBelt'),('Ov1','BlastPairOven'),('Tr','BlastTrio'),('Two','TwoRuns')],txt,[('K','BlastClock')])
