#!/usr/bin/env python3
"""The books of the sand half and three's statements about it, model/FiveSandGlue*.bend: gluew.py NAME... From explore/other/bend."""
import sys
from gluev import *
IMP.update(Du='FiveDusk',Bk='FiveSandGlueBook',Vi='FiveSandGlueVisit',Nw='FiveNew',Tk='FiveTick',Ex='FiveSandGlueRest',Tu='FiveTurns')
AT=dict(VP='Nat.mul(v, p)',NP='Nat.mul(n, p)',XP='Nat.mul(x, p)',DP='Nat.mul(dd, p)',WQ='Nat.mul(w, Nat.mul(p, 20n))',Q='Nat.mul(p, 20n)')
def put(t,m): return re.sub(r'(?<![\w.])(%s)(?![\w(])'%'|'.join(sorted(m,key=len,reverse=True)),lambda g:m[g.group(1)],t)
LAWS={}
def LA(name,hyps,goals,note=''):
    """a law about plain numbers: every goal line from the lines hyps"""
    vs=[]
    for l in hyps+goals:
        for v in re.findall(r'[a-z]\w*',l):
            if v not in vs:vs.append(v)
    pf={h:'h%d'%i for i,h in enumerate(hyps)};b=prove_lines(goals,pf)
    LAWS[name]=(vs,hyps)
    return (note and '# %s\n'%note)+'def %s(%s, %s) -> %s:\n  %s\n\n'%(name,al('+%s: Nat'%v for v in vs),al('+h%d: %s'%(i,le(h)) for i,h in enumerate(hyps)),conj([le(g) for g in goals]),b)
def USE(name,m,pf):
    vs,hyps=LAWS[name]
    return '%s(%s, %s)'%(name,al(m.get(v,v) for v in vs),al(pf[i] if isinstance(pf,(list,tuple)) else pf[h] for i,h in enumerate(hyps)))
BOOK=['l + VP <= NP + 5*p + DP','l <= XP + 25*p + DP + g',None,'WQ <= g','1 + g <= WQ + Q','g <= 5*Q']
BT=lambda m={}:conj([put('St.OneOf(%s, %s)'%(le('n <= v'),le('NP + 5*p + DP <= l + VP + p')) if l is None else le(l),AT) for l in BOOK])
BV='dd p l g n v x w'.split()
def book():
    t=heads('A C Du En5 F Ff G H L M N S Sm St T Vi','''# The sand half as a predicate on the seam of the print with five smelters (FiveSeam.Spot), and that each visit keeps it.
# lag counts in parts, p of them a smelter-tick. dd: ticks that sand leaves to coal on top of FiveSand's 1025.
''')
    t+='''# ---- The books ----

# n: FiveSand's number. v: the smelters visited, x: 20 for each sand in the print, and the steps left. l: the lag, g: the parts of the sand due.
# w: whole sands in g. The lag is about n + 5 + dd - v ticks, and is covered by the sand in the print and the sand due.
def BookOn(%s) -> Data:
  %s

def Book(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, m: G.Mem, s: G.See) -> Data:
  match m s:
    case G.Mem{%s} G.See{%s}:
      BookOn(dd, p, l, g, n, %s, %s, w)

# ---- Products ----

def mul22(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +p: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(Nat.mul(a, p), Nat.mul(b, p)), Nat.add(Nat.mul(c, p), Nat.mul(d, p))):
  %%A.add_mul(a, b, p) : T.Le(_, Nat.add(Nat.mul(c, p), Nat.mul(d, p)))
  %%A.add_mul(c, d, p) : T.Le(Nat.mul(Nat.add(a, b), p), _)
  A.mul_le_mul_r(Nat.add(a, b), Nat.add(c, d), p, h)

def mul12(+a: Nat, +c: Nat, +d: Nat, +p: Nat, +h: T.Le(a, Nat.add(c, d))) -> T.Le(Nat.mul(a, p), Nat.add(Nat.mul(c, p), Nat.mul(d, p))):
  %%A.add_mul(c, d, p) : T.Le(Nat.mul(a, p), _)
  A.mul_le_mul_r(a, Nat.add(c, d), p, h)

def mul21(+a: Nat, +b: Nat, +c: Nat, +p: Nat, +h: T.Le(Nat.add(a, b), c)) -> T.Le(Nat.add(Nat.mul(a, p), Nat.mul(b, p)), Nat.mul(c, p)):
  %%A.add_mul(a, b, p) : T.Le(_, Nat.mul(c, p))
  A.mul_le_mul_r(Nat.add(a, b), c, p, h)

'''%(al('+%s: Nat'%v for v in BV),BT(),al('+'+v for v in MEM),al('+'+('et' if v=='t' else v) for v in SEE),nat(VIS),nat(XS))
    CUT=lambda a,b:'St.OneOf(M.Both(T.Le(%s, Nat.add(Nat.sub(%s, %s), %s)), T.Le(Nat.add(Nat.sub(%s, %s), %s), %s)), M.Both(T.Le(Nat.sub(%s, %s), 0n), T.Le(%s, %s)))'%(a,a,b,b,a,b,b,a,a,b,a,b)
    t+='# ---- A lag is cut off at 0 ----\n\n'
    t+=LA('cut_up',['a <= s + b','s + b <= a'],['1 + a <= s + (1 + b)','s + (1 + b) <= 1 + a'])+LA('cut_0',[ 'a <= a'],['1 + a <= (1 + a) + 0','(1 + a) + 0 <= 1 + a'])
    t+='def cut_step(+a: Nat, +b: Nat, h: %s) -> %s:\n  match h:\n    case Inl{+w}:\n      Inl{cut_step2(a, b, w)}\n    case Inr{+w}:\n      Inr{w}\n\n'%(CUT('a','b'),CUT('1n+a','1n+b'))
    i=t.rindex('def cut_step(');t=t[:i]+'def cut_step2(+a: Nat, +b: Nat, +h: M.Both(T.Le(a, Nat.add(Nat.sub(a, b), b)), T.Le(Nat.add(Nat.sub(a, b), b), a))) -> M.Both(T.Le(1n+a, Nat.add(Nat.sub(a, b), 1n+b)), T.Le(Nat.add(Nat.sub(a, b), 1n+b), 1n+a)):\n  (+h0, +h1) = h\n  cut_up(a, Nat.sub(a, b), b, h0, h1)\n\n'+t[i:]
    t+='def cut(a: Nat, b: Nat) -> %s:\n  match a b:\n    case 0n 0n:\n      Inr{({==}, {==})}\n    case 0n 1n+q:\n      Inr{({==}, {==})}\n    case 1n++a2 0n:\n      Inl{cut_0(a2, A.le_refl(a2))}\n    case 1n++a2 1n++q:\n      cut_step(a2, q, cut(a2, q))\n\n'%CUT('a','b')
    # ---- a visit
    ln=['n2p + dp <= np + kp','np + kp <= n2p + dp','v2p <= kp + vp','kp + vp <= v2p','xp <= x2p + dp','dq <= dp','dp <= dq','v2p <= 5*p','l + vp <= np + 5*p + ddp','l <= xp + 25*p + ddp + g']
    on=['l <= l2 + dq','l2 + dq <= l'];off=['l2 <= 0','l <= dq']
    g01=['l2 + v2p <= n2p + 5*p + ddp','l2 <= x2p + 25*p + ddp + g'];up='np + 5*p + ddp <= l + vp + p';gu='n2p + 5*p + ddp <= l2 + v2p + p'
    t+='# ---- A visit ----\n\n'+LA('low_on',ln+on,g01)+LA('low_off',ln+off,g01)+LA('up_on',ln+on+[up],[gu])+LA('up_off',ln+off+[up],[gu])+LA('up_nat',['n2 + d <= n + k','k + v <= v2','n <= v'],['n2 <= v2'])
    nl=['n2 + d <= n + k','n + k <= n2 + d','w2 <= w','w <= w2','v2 <= k + v','k + v <= v2','x <= x2 + d']
    vs2=BV+'n2 v2 x2 w2 d k'.split()
    m=dict(n2p='Nat.mul(n2, p)',dp='Nat.mul(d, p)',np='Nat.mul(n, p)',kp='Nat.mul(k, p)',v2p='Nat.mul(v2, p)',vp='Nat.mul(v, p)',xp='Nat.mul(x, p)',x2p='Nat.mul(x2, p)',dq='Nat.mul(p, d)',ddp='Nat.mul(dd, p)',l2='Nat.sub(l, Nat.mul(p, d))')
    pr=['mul22(n2, d, n, k, p, a0)','mul22(n, k, n2, d, p, a1)','mul12(v2, k, v, p, a4)','mul21(k, v, v2, p, a5)','mul12(x, x2, d, p, a6)','A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d))','A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p))','A.mul_le_mul_r(v2, 5n, p, five)','b0','b1']
    hd='%s, +five: T.Le(v2, 5n), %s, +b0: %s, +b1: %s'%(al('+%s: Nat'%v for v in vs2),al('+a%d: %s'%(i,le(l)) for i,l in enumerate(nl)),put(le(BOOK[0]),AT),put(le(BOOK[1]),AT))
    N2=dict(l='Nat.sub(l, Nat.mul(p, d))',n='n2',v='v2',x='x2',w='w2')
    nb=lambda l:put(put(le(l),AT),N2)
    args=al(vs2+['five']+['a%d'%i for i in range(7)]+['b0','b1'])
    C=CUT('l','Nat.mul(p, d)')
    for nm,laws,goal,ex in(('low','low',M_:=conj([nb(BOOK[0]),nb(BOOK[1])]),[]),('up','up',nb('NP + 5*p + DP <= l + VP + p'),['b2'])):
        xh=', +b2: '+put(le(up.replace('ddp','DP').replace('np','NP').replace('vp','VP')),AT) if ex else ''
        for kind in('on','off'):
            t+='def %s_%s_at(%s%s, +c: M.Both(%s, %s)) -> %s:\n  (+c0, +c1) = c\n  %s\n\n'%(nm,kind,hd,xh,*[put(le(q),{'l2':m['l2'],'dq':m['dq']}) for q in(on if kind=='on' else off)],goal,USE(nm+'_'+kind,m,pr+['c0','c1']+ex))
        t+='def %s_at(%s%s, c: %s) -> %s:\n  match c:\n    case Inl{+w9}:\n      %s_on_at(%s%s, w9)\n    case Inr{+w9}:\n      %s_off_at(%s%s, w9)\n\n'%(nm,hd,xh,C,goal,nm,args,', b2' if ex else '',nm,args,', b2' if ex else '')
    O1='St.OneOf(%s, %s)'%(le('n <= v'),put(le('NP + 5*p + DP <= l + VP + p'),AT));O2=put(O1,N2)
    t+='def top_at(%s, h: %s) -> %s:\n  match h:\n    case Inl{+w9}:\n      Inl{up_nat(n2, d, n, k, v, v2, a0, a5, w9)}\n    case Inr{+w9}:\n      Inr{up_at(%s, w9, cut(l, Nat.mul(p, d)))}\n\n'%(hd,O1,O2,args)
    t+=LA('due_same',['wq <= g','1 + g <= wq + q','w2q <= wq','wq <= w2q'],['w2q <= g','1 + g <= w2q + q'])
    t+='def low_join(%s, +lo: %s, +hi: %s, +du: M.Both(%s, %s), +b5: %s) -> %s:\n  (+c0, +c1) = lo\n  (+d0, +d1) = du\n  (c0, (c1, (hi, (d0, (d1, b5)))))\n\n'%(al('+%s: Nat'%v for v in vs2),M_,O2,nb(BOOK[3]),nb(BOOK[4]),nb(BOOK[5]),put(BT(),N2))
    WQ='Nat.mul(%s, Nat.mul(p, 20n))'
    t+='# The books after a visit in which d smelters worked and k were visited.\ndef book_visit(%s, +five: T.Le(v2, 5n), %s, +b: BookOn(%s)) -> BookOn(dd, p, Nat.sub(l, Nat.mul(p, d)), g, n2, v2, x2, w2):\n'%(al('+%s: Nat'%v for v in vs2),al('+a%d: %s'%(i,le(l)) for i,l in enumerate(nl)),al(BV))
    t+='  (+b0, +r0) = b\n  (+b1, +r1) = r0\n  (+b2, +r2) = r1\n  (+b3, +r3) = r2\n  (+b4, +b5) = r3\n'
    t+='  low_join(%s, low_at(%s, cut(l, Nat.mul(p, d))), top_at(%s, b2),\n    %s, b5)\n\n'%(al(vs2),args,args,USE('due_same',dict(wq=WQ%'w',w2q=WQ%'w2',q='Nat.mul(p, 20n)'),['b3','b4','A.mul_le_mul_r(w2, w, Nat.mul(p, 20n), a2)','A.mul_le_mul_r(w, w2, Nat.mul(p, 20n), a3)']))
    # ---- the predicate
    t+='''# ---- The predicate ----

def Good(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +h: G.Mem) -> Data:
  M.Both(G.Know(Du.f_t(f), b, h, G.see(Du.f_l(f), z)), Book(dd, m, lag, gs, h, G.see(Du.f_l(f), z)))

# What the sand half keeps: there are numbers that fit the print and the books.
def Sand(+dd: Nat, x: Sm.Spot) -> Data:
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z, lag, gs, h)>

# What the coal half has to show of a visit: such numbers (Sand gives them) with which a smelter that stands still is allowed to.
def Fine(+dd: Nat, +ev: Ff.Ev, x: Sm.Spot) -> Data:
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      Sigma<&2, &2, G.Mem, +h => M.Both(Good(dd, f, m, b, z, lag, gs, h), N.FineAt(Du.env(f, b, c), ev, z, h))>

'''
    K=know2(mem(),S_());hdn='+tm: M.Timing, +b: F.Beat, '+ps(MEM+SEE)
    t+='# At most five smelters are visited, and n is at most 1225.\ndef five_in(%s, +bins: H.Bins(%s)) -> %s:\n'%(al('+%s: Nat'%v for v in BIN),al(BIN),le(VIS+' <= 5'))
    last='bins'
    for i in range(15): t+='  (+b%d, +r%d) = %s\n'%(i,i,last);last='r%d'%i
    t+='  %s\n\n'%lin(VIS+' <= 5',whole(['v%s <= 1'%x for x in W],VIS+' <= 5'),{'v%s <= 1'%x:'b%d'%(BIN.index('v'+x)) for x in W})
    t+='def five_of(%s, +know: %s) -> %s:\n  (+held, +kk) = know\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  five_in(%s, bins)\n\n'%(hdn,K,le(VIS+' <= 5'),al(BIN))
    t+=LA('no_room',['n + c <= 1225'],['n <= 1225'])
    ii='S.Inv(%s)'%al(nat({**{x:Y('s'+x,'f'+x,'v'+x) for x in W},**{v:v for v in 'n c x6 x8 u6 u8 q k p z t'.split()}}[v]) for v in NUM)
    aa=[v for v in ARG]
    t+='def most_in(%s, +inv: %s) -> T.Le(n, 1225n):\n  (+main, +r0) = inv\n  (+m0, +r1) = main\n  no_room(n, c, m0)\n\n'%(al('+%s: Nat'%v for v in aa),ii)
    t+='def most_of(%s, +know: %s) -> T.Le(n, 1225n):\n  (+held, +kk) = know\n  (+inv, +bh) = held\n  most_in(%s, inv)\n\n'%(hdn,K,H_())
    SZ=lambda zz:{v:e.replace('(z)','(%s)'%zz).replace('Ff.e_l(en)','Du.f_l(f)') for v,e in SEEZ.items()}
    za,zb=SZ('z'),SZ('z2')
    hz='+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, ';GO=lambda zz,h,lg='lag':'Good(dd, f, m, b, %s, %s, gs, %s)'%(zz,lg,h)
    M2_='G.Mem{%s}'%al(v+'_' for v in MEM);NL='Nat.sub(lag, Nat.mul(m, d))'
    X=lambda e,s:put(nat(e),s)
    GS='G.Goes(d, k, %s, G.see(Du.f_l(f), z), %%s, G.see(Du.f_l(f), z2))'%mem()
    K2='G.Know(Du.f_t(f), b, %s, G.see(Du.f_l(f), z2))'
    al2=al('+%s: Nat'%v for v in MEM)
    BKK='Book(dd, m, lag, gs, %s, G.see(Du.f_l(f), z))'%mem()
    b=hz+'+z2: F.Z, +d: Nat, +k: Nat, '+al2
    t+='def on_mem(m2: G.Mem, %s, +book: %s, +know2: %s, +goes: %s) -> Sigma<&2, &2, G.Mem, +h => %s>:\n  match m2:\n    case %s:\n      on_goes(%s, book, know2, goes)\n\n'%(b,BKK,K2%'m2',GS%'m2',GO('z2','h',NL),'G.Mem{%s}'%al('+'+v+'_' for v in MEM),al(['dd','f','m','b','z','lag','gs','z2','d','k']+MEM+[v+'_' for v in MEM]))
    i=t.rindex('def on_mem(')
    g_='def on_goes(%s, %s, +book: %s, +know2: %s, +goes: %s) -> Sigma<&2, &2, G.Mem, +h => %s>:\n'%(b,al('+%s_: Nat'%v for v in MEM),BKK,K2%M2_,GS%M2_,GO('z2','h',NL))
    last='goes'
    for j in range(6): g_+='  (+a%d, +e%d) = %s\n'%(j,j,last);last='e%d'%j
    g_+='  (%s, (know2, book_visit(dd, m, lag, gs, n, %s, %s, w, n_, %s, %s, w_, d, k, five_of(Du.f_t(f), b, %s, know2), a0, a1, a2, a3, a4, a5, e5, book)))\n\n'%(M2_,X(VIS,za),X(XS,za),X(VIS,zb),X(XS,zb),al([v+'_' for v in MEM]+[zb[v] for v in SEE]))
    t=t[:i]+g_+t[i:]
    ST='G.Step(Du.f_t(f), b, %s, G.see(Du.f_l(f), z), G.see(Du.f_l(f), z2), d, k)'%mem()
    aa=al(['dd','f','m','b','z','lag','gs','z2','d','k']+MEM)
    t+='def on_step(%s, +book: %s, +st: %s) -> Sigma<&2, &2, G.Mem, +h => %s>:\n  (+m2, +r) = st\n  (+know2, +goes) = r\n  on_mem(m2, %s, book, know2, goes)\n\n'%(b,BKK,ST,GO('z2','h',NL),aa)
    EN='Du.env(f, b, c)';AF='Ff.after(%s, ev, z)'%EN
    t+='def on_visit(h: G.Mem, %s+c: Nat, +ev: Ff.Ev, +does: Ff.Does(%s, ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +good: %s, +fine: N.FineAt(%s, ev, z, h)) -> Sigma<&2, &2, G.Mem, +h2 => %s>:\n  match h:\n    case G.Mem{%s}:\n      on_visit2(%s)\n\n'%(hz,EN,GO('z','h'),EN,GO(AF,'h2','Nat.sub(lag, Nat.mul(m, Sm.works(ev)))'),al('+'+v+('_' if v=='c' else '') for v in MEM),'%s')
    call=al(['dd','f','m','b','z','lag','gs','c','ev']+[v+('_' if v=='c' else '') for v in MEM]+['does','fresh','good','fine'])
    t=t.replace('on_visit2(%s)','on_visit2(%s)'%call)
    MC=mem().replace(', c,',', c_,')
    i=t.rindex('def on_visit(')
    v2='def on_visit2(%s+c: Nat, +ev: Ff.Ev, %s, +does: Ff.Does(%s, ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +good: %s, +fine: N.FineAt(%s, ev, z, %s)) -> Sigma<&2, &2, G.Mem, +h2 => %s>:\n  (+know, +book) = good\n  on_step(%s, book,\n    Vi.visit(ev, %s, z, %s, know, fresh, fine, does))\n\n'%(hz,al('+%s: Nat'%(v+('_' if v=='c' else '')) for v in MEM),EN,GO('z',MC),EN,MC,GO(AF,'h2','Nat.sub(lag, Nat.mul(m, Sm.works(ev)))'),
        al(['dd','f','m','b','z','lag','gs',AF,'Sm.works(ev)','N.oven(ev)']+[v+('_' if v=='c' else '') for v in MEM]),EN,al(v+('_' if v=='c' else '') for v in MEM))
    t=t[:i]+v2+t[i:]
    SP='Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}'
    t+='''def visits_at(%s+c: Nat, +ev: Ff.Ev, +does: Ff.Does(%s, ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +g: Sigma<&2, &2, G.Mem, +h => M.Both(%s, N.FineAt(%s, ev, z, h))>) -> Sigma<&2, &2, G.Mem, +h2 => %s>:
  (+h, +r) = g
  (+good, +fine) = r
  on_visit(h, dd, f, m, b, z, lag, gs, c, ev, does, fresh, good, fine)

# FiveSeam.SandVisits for these two.
def sand_visits(+dd: Nat, x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Sand(dd, x), +v: Sm.Visit(ev, x), +g: Fine(dd, ev, x)) -> Sand(dd, Sm.visited(ev, x)):
  match x:
    case %s:
      (+does, +r) = v
      (+fresh, +facts) = r
      visits_at(dd, f, m, b, z, lag, gs, c, ev, does, fresh, g)

'''%(hz,EN,GO('z','h'),EN,GO(AF,'h2','Nat.sub(lag, Nat.mul(m, Sm.works(ev)))'),SP)
    # ---- bounds
    t+='# ---- The bound ----\n\n'+LA('bound_on',['l + vp <= np + 5*p + ddp','np <= 1225*p'],['l <= 1230*p + ddp'])
    t+='def bound_sum(+dd: Nat, +p: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)))) -> T.Le(l, Nat.mul(Nat.add(1230n, dd), p)):\n  %Equal.sym(Nat, Nat.mul(Nat.add(1230n, dd), p), Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)), A.add_mul(1230n, dd, p)) : T.Le(l, _)\n  h\n\n'
    t+='def bound_mem(h: G.Mem, %s+good: %s) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):\n  match h:\n    case G.Mem{%s}:\n      bound_good(%s, good)\n\n'%(hz,GO('z','h'),al('+'+v for v in MEM),al(['dd','f','m','b','z','lag','gs']+MEM))
    i=t.rindex('def bound_mem(')
    t=t[:i]+'def bound_good(%s%s, +good: %s) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):\n  (+know, +book) = good\n  (+b0, +r0) = book\n  bound_sum(dd, m, lag, %s)\n\n'%(hz,al2,GO('z',mem()),USE('bound_on',dict(l='lag',vp='Nat.mul(%s, m)'%X(VIS,za),np='Nat.mul(n, m)',p='m',ddp='Nat.mul(dd, m)'),['b0','A.mul_le_mul_r(n, 1225n, m, most_of(Du.f_t(f), b, %s, know))'%al(MEM+[za[v] for v in SEE])]))+t[i:]
    t+='''def bound_at(%s+s: Sigma<&2, &2, G.Mem, +h => %s>) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):
  (+h, +good) = s
  bound_mem(h, dd, f, m, b, z, lag, gs, good)

# FiveSeam.Bounds, with dd ticks more.
def bounds(+dd: Nat, x: Sm.Spot, +p: Sm.Par(x), +s: Sand(dd, x)) -> T.Le(Sm.s_lag(x), Nat.mul(Nat.add(1230n, dd), Sm.s_m(x))):
  match x:
    case %s:
      bound_at(dd, f, m, b, z, lag, gs, s)
'''%(hz,GO('z','h'),SP)
    write('FiveSandGlueBook',t)
if __name__=='__main__':
    for a in sys.argv[1:]:globals()[a]()
