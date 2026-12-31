#!/usr/bin/env python3
"""Writes model/FiveSandGlue.bend and the files for each kind of visit: gluez.py NAME... From explore/other/bend."""
import os,re,sys
from glue import *
MEM='n c x6 x8 u6 u8 w'.split()
SEE=BIN+'q y vy vp t u vu o vo'.split()
TY=lambda v:'F.Arm' if v in('u','o','u_','o_') else 'Nat'
al=', '.join
ps=lambda vs:al('+%s: %s'%(v,TY(v)) for v in vs)
VIS='vl + vh + va + vr + ve'
XS=' + '.join('20*s%s + f%s'%(x,x) for x in W)+' + 20*q + 20*y'
IMP=dict(A='Arith',B='Blocks',C='FiveSandGlueClock',Ck='FiveCook',Co='FiveKay',Du='FiveDusk',E8='FiveEightGo',En='PhaseEnd',En5='FiveEnd',F='FiveState',Ff='FiveFacts',Fg='FiveGive',G='FiveSandGlue',H='FiveSandGlueHeld',
  L='Law',Li='FiveLift',Lk='FiveLink',M='Machine',Ov='FiveOven',P='FiveBoard',Qu='FiveQuiet',S='FiveSand',S6='FiveSixGo',Sh='FiveShip',Si='FiveSixSi',So='FiveSixOre',St='Stock',T='Timing',Tn='FiveTurns',Fm='FiveMoves')
def heads(names,text): return 'import Base\n'+''.join('import ./%s.bend as %s\n'%(IMP[k],k) for k in sorted(names.split(),key=lambda k:IMP[k]))+'\n'+text+'# Written by explore/other/bend/gluez.py.\n\n'
def write(name,t):
    open(os.path.join(ROOT,name+'.bend'),'w').write(t);print(name,len(t))
def mem(m={}): return 'G.Mem{%s}'%al(nat(m.get(v,v)) for v in MEM)
def seen(m={}): return 'G.See{%s}'%al(m.get('@'+v) or nat(m.get(v,v)) for v in SEE)
KNOW='G.Know(t, b, %s, %s)'
STEP='G.Step(t, b, %s, %s, %s, %s, %s)'
LINES=['n_ + d <= n + k','n + k <= n_ + d','w_ <= w','w <= w_','V_ <= k + V','k + V <= V_','X <= X_ + d','c_ <= c','c <= c_']
def num(v,m): return par(m.get(v,v))
def lines(m2,s2,d,k):
    """the facts of a step, for the new memory and the new view"""
    r={'n_':num('n',m2),'w_':num('w',m2),'c_':num('c',m2),'d':d,'k':k,'V':'(%s)'%VIS,'X':'(%s)'%XS,'V_':'(%s)'%sub(VIS,{v:num(v,s2) for v in SEE}),'X_':'(%s)'%sub(XS,{v:num(v,s2) for v in SEE})}
    return [sub(l,r) for l in LINES]
def prove_lines(ls,pf):
    o=[]
    for l in ls:
        c=whole(list(pf),l)
        if c is None:raise SystemExit('line '+l)
        o.append(lin(l,c,pf))
    return pair(o)
def arg_held(m={}): # arguments of Held's laws from memory and view
    d={v:v for v in ARG};d.update(k='(y + w)',p='@tens',z='@heap');d.update(m)
    return [d[v] for v in ARG]
def base():
    n2=lambda v:v+'2'
    t=heads('A B C F H L M P S St T Tn En5','''# The sand half on the print with five smelters. What it sees of the state (See), the numbers that it
# remembers beside it (Mem), and what it knows of both (Know): FiveSand's invariant, and that the timers of the
# unloaders 6 and 8 fit the numbers for their next turns for sand.
''')
    t+='''# For the smelters L H A R E: sand, steps left before the last one, and visits in this tick. q: sand in the end P. y: sand in the
# phase conveyor outside, vy, vp: their visits. t: 1 if E is next at P. u, o: the unloaders 6 and 8, vu, vo: their visits.
type See is Data:
  See{%s}

# n: 200 + the smelter-ticks behind - (the smelters not visited yet), rounded up. c: the room that coal keeps. x6, x8, u6, u8: the clocks of
# FiveSandGlueClock. w: the sand that is due and not in the print, in whole items.
type Mem is Data:
  Mem{%s}

'''%(al('%s: %s'%(v,TY(v)) for v in SEE),al('%s: Nat'%v for v in MEM))
    t+='''def see(+l: B.Luck, +z: F.Z) -> See:
  See{%s,
    F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(l), F.k_turn(F.z_p(z)))),
    F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)}

'''%al('F.p_sand(F.z_%s(z)), F.p_left(F.z_%s(z)), L.count(F.z_done(z), %dn)'%(x,x,dict(a=0,r=3,h=5,l=7,e=9)[x]) for x in W)
    t+='''# The tens that O brings, 1 on average. v: its visits in this tick, y: what it holds.
def two_if(y: Nat) -> Nat:
  match y:
    case 0n:
      0n
    case 1n+k:
      2n

def tens(b: F.Beat, v: Nat, y: Nat) -> Nat:
  match b v:
    case F.Cold{} _:
      0n
    case F.Rest{} _:
      1n
    case F.Go{} 0n:
      two_if(y)
    case F.Go{} 1n+k:
      0n

# The tens of P's sand that count.
def heap(v: Nat) -> Nat:
  match v:
    case 0n:
      4n
    case 1n+k:
      2n

def Know(+t: M.Timing, +b: F.Beat, m: Mem, s: See) -> Data:
  match m s:
    case Mem{%s} See{%s}:
      M.Both(H.Held(%s), M.Both(C.Clock(True{}, P.unit(t), P.full(t), F.m_time(u), F.m_last(u), vu, x6, u6), C.Clock(False{}, P.unit(t), P.full(t), F.m_time(o), F.m_last(o), vo, x8, u8)))

'''%(al('+'+v for v in MEM),al('+'+('fe1' if v=='t' else v) for v in SEE),al('Nat.add(y, w)' if v=='k' else 'tens(b, vy, y)' if v=='p' else 'heap(vp)' if v=='z' else 'fe1' if v=='t' else v for v in ARG))
    t=t.replace('fe1','et')
    X2=lambda e:re.sub(r'[a-z]\w*',lambda g:g.group(0)+'2',e)
    ls=[l for l in LINES]
    r={'V':'(%s)'%VIS,'X':'(%s)'%XS,'V_':'(%s)'%X2(VIS),'X_':'(%s)'%X2(XS),'n_':'n2','w_':'w2','c_':'c2'}
    ls=[sub(l,r) for l in LINES]
    t+='''# How the numbers go on. d: 1 if a smelter worked, k: 1 if a smelter was visited.
def Goes(+d: Nat, +k: Nat, m: Mem, s: See, m2: Mem, s2: See) -> Data:
  match m s m2 s2:
    case Mem{%s} See{%s} Mem{%s} See{%s}:
      %s

def Step(+t: M.Timing, +b: F.Beat, +m: Mem, +s: See, +s2: See, +d: Nat, +k: Nat) -> Data:
  Sigma<&2, &2, Mem, +m2 => M.Both(Know(t, b, m2, s2), Goes(d, k, m, s, m2, s2))>

'''%(al('+'+v for v in MEM),al('+'+v for v in SEE),al('+'+v+'2' for v in MEM),al('+'+v+'2' for v in SEE),conj([le(l) for l in ls]))
    t+='''# Nothing that counts for sand happened.
def still(+t: M.Timing, +b: F.Beat, m: Mem, s: See, +know: Know(t, b, m, s)) -> Step(t, b, m, s, s, 0n, 0n):
  match m s:
    case Mem{%s} See{%s}:
      (Mem{%s}, (know, %s))

def still_as(+t: M.Timing, +b: F.Beat, +m: Mem, +s: See, +s2: See, +e: {s == s2 : See}, +know: Know(t, b, m, s)) -> Step(t, b, m, s, s2, 0n, 0n):
  %%e : Step(t, b, m, s, _, 0n, 0n)
  still(t, b, m, s, know)

# What coal has to say of a visit of a smelter with this much sand, if it doesn't work (d is 0): it has less than two sand,
# or the main line of FiveSand allows it.
def Fine(d: Nat, +sand: Nat, -Main: Data) -> Data:
  match d:
    case 0n:
      St.OneOf(T.Le(sand, 1n), Main)
    case 1n+k:
      Unit
'''%(al('+'+v for v in MEM),al('+'+v for v in SEE),al(MEM),prove_lines(lines({},{},'0','0'),{}))
    write('FiveSandGlue',t)
FIX=lambda s:s.replace('@tens','G.tens(b, vy, y)').replace('@heap','G.heap(vp)')
def hargs(m={}): return FIX(al(a if a[0]=='@' else nat(a) for a in arg_held(m)))
def main_of(m):
    d={v:v for v in ARG};d.update(m);k=dict(zip(ARG,arg_held()))
    d.update({x:Y(par(d['s'+x]),par(d['f'+x]),par(d['v'+x])) for x in W});d.update(k=k['k'],p=k['p'],z=k['z'])
    return FIX('S.Main(%s)'%al(d[v] if d[v][0]=='@' else nat(d[v]) for v in NUM))
OPEN='  (+held, +kk) = know\n  (+k6, +k8) = kk\n'
def cook():
    t=heads('A C Ck F G H M P S St T','# A visit of a smelter, for the sand half.\n')
    DP='+ready: Bool, +coal: Nat, +made: Nat, +p: U32, +a: Nat, +s_: Nat, +sum: Nat, +f_: Nat, +qq: U32, +d: Nat';DA='ready, coal, made, p, a, s_, sum, f_, qq, d'
    vs=MEM+SEE;hd='+t: M.Timing, +b: F.Beat, '.replace('+t:','+tm:')
    K=KNOW.replace('t, b','tm, b')%(mem(),seen())
    for x in W:
        new={'s'+x:'s_','f'+x:'f_','v'+x:'1 + v'+x}
        S1=STEP.replace('t, b','tm, b')
        goal=lambda s,f,d:S1%(mem(),seen(),seen({'s'+x:s,'f'+x:f,'v'+x:'1 + v'+x}),d,'1n')
        mainT=main_of({'v'+x:'1 + v'+x,'n':'1 + n'})
        didargs='tm, ready, coal, s%s, made, f%s, p, a, s_, sum, f_, qq, d'%(x,x)
        v0='+v0: %s'%le('v%s <= 0'%x)
        dd=lambda m,m2,d,pf:prove_lines(lines(m2,m,d,'1'),pf)
        # stands still
        for kind,ty in (('idle',le('s%s <= 1'%x)),('pause',mainT)):
            t+='def %s_%s(%s%s, +know: %s, %s, +why: %s) -> %s:\n%s  (%s, ((H.%s_%s(%s, held, %s), (k6, k8)), %s))\n\n'%(kind,x,hd,ps(vs),K,v0,ty,goal('s'+x,'f'+x,'0n'),OPEN,mem({'n':'1 + n'}),kind,x,hargs(),'why, v0' if kind=='idle' else 'v0, why',
                dd({'v'+x:'1 + v'+x},{'n':'1 + n'},'0',{}))
        t+='def still_%s(%s%s, +know: %s, %s, why: St.OneOf(%s, %s)) -> %s:\n  match why:\n    case Inl{+w1}:\n      idle_%s(tm, b, %s, know, v0, w1)\n    case Inr{+w1}:\n      pause_%s(tm, b, %s, know, v0, w1)\n\n'%(x,hd,ps(vs),K,v0,le('s%s <= 1'%x),mainT,goal('s'+x,'f'+x,'0n'),x,al(vs),x,al(vs))
        fine='+fine: G.Fine(d, s%s, %s)'%(x,mainT)
        G2=lambda s,f,d:goal('\0S','\0F','\0D')
        def g3(s,f,d): return S1%(mem(),seen(),'G.See{%s}'%al({'s'+x:s,'f'+x:f,'v'+x:'1n+v'+x}.get(v,v) for v in SEE),d,'1n')
        t+='def stays_%s(%s%s, %s, +know: %s, %s, %s, h: Ck.Stays(%s)) -> %s:\n'%(x,hd,ps(vs),DP,K,v0,fine,'ready, coal, s%s, made, f%s, p, a, s_, sum, f_, qq, d'%(x,x),g3('s_','f_','d'))
        t+='  (+e0, h1) = h\n  (+e1, h2) = h1\n  (+e2, h3) = h2\n  (+e3, h4) = h3\n'
        t+='  %%Equal.sym(Nat, d, 0n, e0) : %s\n  %%Equal.sym(Nat, s_, s%s, e2) : %s\n  %%Equal.sym(Nat, f_, f%s, e3) : %s\n'%(g3('s_','f_','_'),x,g3('_','f_','0n'),x,g3('s'+x,'_','0n'))
        t+='  still_%s(tm, b, %s, know, v0, (%%e0 : G.Fine(_, s%s, %s)\n    fine))\n\n'%(x,al(vs),x,mainT)
        # works
        pf={'f%s <= 1 + f_'%x:'g0'}
        t+='def on_%s(%s%s, +f_: Nat, +know: %s, %s, +two: %s, +g0: %s, +g1: %s) -> %s:\n%s  (%s, ((H.steps_%s(%s, f_, held, v0, two, g0, g1), (k6, k8)), %s))\n\n'%(x,hd,ps(vs),K,v0,le('2 <= s'+x),le('f%s <= 1 + f_'%x),le('f_ <= f'+x),g3('s'+x,'f_','1n'),OPEN,mem(),x,hargs(),
            dd({'v'+x:'1 + v'+x,'f'+x:'f_'},{},'1',pf))
        t+='def steps_%s(%s%s, %s, +know: %s, %s, +h: Ck.Steps(%s)) -> %s:\n'%(x,hd,ps(vs),DP,K,v0,didargs.replace('ready, ',''),g3('s_','f_','d'))
        t+='  (+e0, +h1) = h\n  (+e1, +h2) = h1\n  (+e2, +h3) = h2\n  (+e3, +h4) = h3\n  (+e4, +h5) = h4\n  (+e5, +h6) = h5\n  (+e6, +two) = h6\n'
        t+='  %%Equal.sym(Nat, d, 1n, e0) : %s\n  %%Equal.sym(Nat, s_, s%s, e2) : %s\n'%(g3('s_','f_','_'),x,g3('_','f_','1n'))
        t+='  on_%s(tm, b, %s, f_, know, v0, two, down_a(tm, f%s, f_, e3), down_b(tm, f%s, f_, e3))\n\n'%(x,al(vs),x,x)
        h6=['s%s <= 2 + s_'%x,'2 + s_ <= s'+x,'f%s <= 0'%x,'f_ <= 39','39 <= f_'];pf={l:'g%d'%i for i,l in enumerate(h6)}
        t+='def over_%s(%s%s, +s_: Nat, +f_: Nat, +know: %s, %s, %s) -> %s:\n%s  (%s, ((H.ends_%s(%s, f_, s_, held, v0, %s), (k6, k8)), %s))\n\n'%(x,hd,ps(vs),K,v0,al('+g%d: %s'%(i,le(l)) for i,l in enumerate(h6)),g3('s_','f_','1n'),OPEN,mem(),x,hargs(),al(pf.values()),
            dd({'v'+x:'1 + v'+x,'f'+x:'f_','s'+x:'s_'},{},'1',pf))
        t+='def ends_%s(%s%s, %s, +know: %s, %s, h: Ck.Ends(%s)) -> %s:\n'%(x,hd,ps(vs),DP,K,v0,didargs.replace('ready, ',''),g3('s_','f_','d'))
        t+='  (+e0, h1) = h\n  (+e1, h2) = h1\n  (+e2, h3) = h2\n  (+e3, h4) = h3\n'
        ty='{f%s == 0n : Nat}, {f_ == 39n : Nat}'%x
        t+='  +e5 = {M.fst(%s, e3) : {f%s == 0n : Nat}}\n  +e6 = {M.snd(%s, e3) : {f_ == 39n : Nat}}\n'%(ty,x,ty)
        t+='  %%Equal.sym(Nat, d, 1n, e0) : %s\n'%g3('s_','f_','_')
        eq=lambda a,b,e:'A.le_of_eq(%s, %s, %s), A.le_of_eq(%s, %s, Equal.sym(Nat, %s, %s, %s))'%(a,b,e,b,a,a,b,e)
        t+='  over_%s(tm, b, %s, s_, f_, know, v0, %s, A.le_of_eq(f%s, 0n, e5), %s)\n\n'%(x,al(vs),eq('s'+x,'2n+s_','e2'),x,eq('f_','39n','e6'))
        t+='# %s.\ndef cook_%s(%s%s, %s, +know: %s, %s, %s, h: Ck.Did(%s)) -> %s:\n  match h:\n    case Inl{h1}:\n      stays_%s(tm, b, %s, %s, know, v0, fine, h1)\n    case Inr{h1}:\n      match h1:\n        case Inl{h2}:\n          steps_%s(tm, b, %s, %s, know, v0, h2)\n        case Inr{h2}:\n          ends_%s(tm, b, %s, %s, know, v0, h2)\n\n'%(
            x.upper(),x,hd,ps(vs),DP,K,v0,fine,didargs,g3('s_','f_','d'),x,al(vs),DA,x,al(vs),DA,x,al(vs),DA)
    dn='''def down_a(t: M.Timing, +left: Nat, +l: Nat, h: Ck.Down(t, left, l)) -> T.Le(left, Nat.add(1n, l)):
  match t:
    case M.Nominal{}:
      A.le_of_eq(left, 1n+l, h)
    case M.Float{}:
      match h:
        case Inl{e}:
          A.le_of_eq(left, 1n+l, e)
        case Inr{+w}:
          zero_a(left, l, w)

def down_b(t: M.Timing, +left: Nat, +l: Nat, h: Ck.Down(t, left, l)) -> T.Le(l, left):
  match t:
    case M.Nominal{}:
      one_b(left, l, h)
    case M.Float{}:
      match h:
        case Inl{+e}:
          one_b(left, l, e)
        case Inr{+w}:
          zero_b(left, l, w)

'''
    pre='''def one_b(+left: Nat, +l: Nat, +e: {left == 1n+l : Nat}) -> T.Le(l, left):
  %Equal.sym(Nat, left, 1n+l, e) : T.Le(l, _)
  A.le_succ(l)

def zero_a(+left: Nat, +l: Nat, h: M.Both({left == 0n : Nat}, {l == 0n : Nat})) -> T.Le(left, Nat.add(1n, l)):
  (+a, b) = h
  %Equal.sym(Nat, left, 0n, a) : T.Le(_, Nat.add(1n, l))
  {==}

def zero_b(+left: Nat, +l: Nat, h: M.Both({left == 0n : Nat}, {l == 0n : Nat})) -> T.Le(l, left):
  (a, +b) = h
  %Equal.sym(Nat, l, 0n, b) : T.Le(_, left)
  A.zero_le(left)

'''
    i=t.index('def ');t=t[:i]+'# ---- One step nearer ----\n\n'+pre+dn+'# ---- The smelters ----\n\n'+t[i:]
    write('FiveSandGlueCook',t)

def step2(m1,s1,s2,d='0n',k='0n',b='b'): return 'G.Step(tm, %s, %s, %s, %s, %s, %s)'%(b,m1,s1,s2,d,k)
def know2(m,s,b='b'): return 'G.Know(tm, %s, %s, %s)'%(b,m,s)
def S_(m={},raw={}): # a view: changed parts as expressions, or as they are
    return 'G.See{%s}'%al(raw[v] if v in raw else nat(m.get(v,v)) for v in SEE)
def H_(**raw): # arguments of Held's laws
    d={v:v for v in ARG};d.update(k='Nat.add(y, w)',p='G.tens(b, vy, y)',z='G.heap(vp)');d.update(raw);return al(d[v] for v in ARG)
LT='Nat.is_lt(%s, 10n)'
def without(*x): return [v for v in MEM+SEE if v not in x]
def low():
    """the outside conveyor O and the phase end P"""
    vs=MEM+SEE;o=[]
    t=heads('A En5 F G H Lk M P S St T','# A visit of the phase conveyor O outside and of the phase end P, for the sand half.\n')
    t+="""def yes_room(+n: Nat, +e: {Nat.is_lt(n, 10n) == True{} : Bool}) -> T.Le(Nat.add(1n, n), 10n):
  A.succ_le_of_lt(n, 10n, e)

def no_room(+n: Nat, +e: {Nat.is_lt(n, 10n) == False{} : Bool}) -> T.Le(10n, n):
  A.le_of_lt_false(n, 10n, e)

def plus_if(ok: Bool, n: Nat) -> Nat:
  match ok:
    case True{}:
      1n+n
    case False{}:
      n

# ---- The conveyor O ----

def sends(+b: F.Beat, +y: Nat, +q: Nat) -> Bool:
  Lk.is_go(b) && (Lk.some(y) && Nat.is_lt(q, 10n))

"""
    K0=know2(mem(),S_(raw={'vy':'0n'}))
    t+='def link_wait(+tm: M.Timing, +b: F.Beat, %s, +know: %s, +why: St.OneOf(M.Both(T.Le(G.tens(b, 1n+vy, y), G.tens(b, 0n, y)), T.Le(G.tens(b, 0n, y), G.tens(b, 1n+vy, y))), M.Both(T.Le(10n, q), T.Le(G.tens(b, 1n+vy, y), 0n)))) -> %s:\n%s  (%s, ((H.out_wait(%s, G.tens(b, 1n+vy, y), held, why), (k6, k8)), %s))\n\n'%(
        ps(vs),K0,step2(mem(),S_(),S_(raw={'vy':'1n+vy'})),OPEN,mem(),H_(p='G.tens(b, 0n, y)'),prove_lines(lines({},{'vy':'1 + vy'},'0','0'),{}))
    w=without('y');nj=lambda raw={}:S_(raw=dict({'y':'1n+j'},**raw))
    Kj=know2(mem(),nj({'vy':'0n'}),'F.Go{}');q1=dict(q='1 + q',y='j',vy='1 + vy')
    X1=[sub(l,{'y':'(1 + j)'}) if False else l for l in LINES]
    r={'n_':'n','w_':'w','c_':'c','d':'0','k':'0','V':'(%s)'%VIS,'V_':'(%s)'%VIS,'X':'(%s)'%sub(XS,{'y':'(1 + j)'}),'X_':'(%s)'%sub(XS,{'q':'(1 + q)','y':'j'})}
    ls=prove_lines([sub(l,r) for l in LINES],{})
    t+='def link_go(r: Bool, +tm: M.Timing, +j: Nat, %s, +know: %s, +e: {%s == r : Bool}) -> %s:\n  match r:\n    case True{}:\n      link_send(tm, j, %s, know, yes_room(q, e))\n    case False{}:\n      link_wait(tm, F.Go{}, %s, know, Inr{(no_room(q, e), {==})})\n\n'%(
        ps(w),Kj,LT%'q',step2(mem(),nj(),nj({'q':'plus_if(r, q)','y':'Lk.less(r, 1n+j)','vy':'1n+vy'}),b='F.Go{}'),al(w),al('1n+j' if v=='y' else v for v in vs))
    send='def link_send(+tm: M.Timing, +j: Nat, %s, +know: %s, +h: %s) -> %s:\n%s  (%s, ((H.out_send(%s, Nat.add(j, w), 0n, held, %s, h, {==}, {==}), (k6, k8)), %s))\n\n'%(
        ps(w),Kj,le('1 + q <= 10'),step2(mem(),nj(),nj({'q':'1n+q','y':'j','vy':'1n+vy'}),b='F.Go{}'),OPEN,mem(),H_(k='Nat.add(1n+j, w)',p='2n'),'A.le_refl(1n+Nat.add(j, w)), A.le_refl(1n+Nat.add(j, w))',ls)
    i=t.index('def link_go');t=t[:i]+send+t[i:]
    B=lambda b,yy,p:'link_wait(tm, %s, %s, know, Inl{({==}, {==})})'%(b,al(yy if v=='y' else v for v in vs))
    vs2=without('y')
    t+='def link_by(b: F.Beat, y: Nat, +tm: M.Timing, %s, +know: %s) -> %s:\n  match b y:\n'%(ps(vs2),K0,step2(mem(),S_(),S_(raw={'q':'plus_if(sends(b, y, q), q)','y':'Lk.less(sends(b, y, q), y)','vy':'1n+vy'})))
    t+='    case F.Cold{} +y:\n      %s\n    case F.Rest{} +y:\n      %s\n    case F.Go{} 0n:\n      %s\n    case F.Go{} 1n++j:\n      link_go(%s, tm, j, %s, know, {==})\n\n'%(B('F.Cold{}','y',0),B('F.Rest{}','y',1),B('F.Go{}','0n',0),LT%'q',al(vs2))
    t+='# O is visited.\ndef link(+tm: M.Timing, +b: F.Beat, %s, +know: %s, +e: {vy == 0n : Nat}) -> %s:\n  link_by(b, y, tm, %s, (%%e : %s\n    know))\n\n'%(ps(vs),know2(mem(),S_()),step2(mem(),S_(),S_(raw={'q':'plus_if(sends(b, y, q), q)','y':'Lk.less(sends(b, y, q), y)','vy':'1n+vy'})),al(vs2),know2(mem(),S_(raw={'vy':'_'})))
    # ---- P
    t+="""# ---- The phase end P ----

def eat_e(x: En5.Went) -> Bool:
  match x:
    case En5.East{}:
      True{}
    case o:
      False{}

def eat_h(x: En5.Went, rh: Bool) -> Bool:
  match x rh:
    case En5.Gate{} True{}:
      True{}
    case _ _:
      False{}

def eat_l(x: En5.Went, rh: Bool) -> Bool:
  match x rh:
    case En5.Gate{} False{}:
      True{}
    case _ _:
      False{}

def fed(x: En5.Went, +rh: Bool) -> Bool:
  match x:
    case En5.Kept{}:
      False{}
    case o:
      True{}

"""
    w=without('q','t');K=lambda q,f:know2(mem(),S_(raw={'q':q,'t':'M.ones(%s)'%f,'vp':'0n'}))
    ex="En5.went(En5.is_some(%s), %s, %s, %s || %s)"
    def goalP(q,first,re_,rh,rl):
        x=ex%(q,first,re_,rh,rl)
        return step2(mem(),S_(raw={'q':q,'t':'M.ones(%s)'%first}),S_(raw={'q':'En5.less(%s, %s)'%(x,q),'se':'plus_if(eat_e(%s), se)'%x,'sh':'plus_if(eat_h(%s, %s), sh)'%(x,rh),'sl':'plus_if(eat_l(%s, %s), sl)'%(x,rh),'vp':'1n+vp','t':'M.ones(En5.next_after(%s, %s))'%(x,first)}))
    def linesP(q,g):
        r={'n_':'n','w_':'w','c_':'c','d':'0','k':'0','V':'(%s)'%VIS,'V_':'(%s)'%VIS,'X':'(%s)'%sub(XS,{'q':'(1 + j)'} if g else {}),'X_':'(%s)'%sub(XS,{'q':'j','s'+g:'(1 + s%s)'%g} if g else {})}
        return prove_lines([sub(l,r) for l in LINES],{})
    full='St.OneOf(T.Le(q, 0n), M.Both(T.Le(10n, sh), M.Both(T.Le(10n, sl), T.Le(10n, se))))'
    t+='def end_none(+tm: M.Timing, +b: F.Beat, +q: Nat, +first: Bool, %s, +know: %s, +why: %s) -> %s:\n%s  (%s, ((H.end_no(%s, 2n, held, {==}, {==}, {==}, why), (k6, k8)), %s))\n\n'%(ps(w),K('q','first'),full,step2(mem(),S_(raw={'t':'M.ones(first)'}),S_(raw={'t':'M.ones(first)','vp':'1n+vp'})),OPEN,mem(),H_(z='4n',t='M.ones(first)'),linesP('q',''))
    for g,t2,ty,why in (('e','False{}','{==}','St.OneOf(T.Le(1n, M.ones(first)), M.Both(T.Le(10n, sh), T.Le(10n, sl)))'),('h','True{}','{==}, {==}','St.OneOf(T.Le(M.ones(first), 0n), T.Le(10n, se))'),('l','True{}','{==}, {==}','St.OneOf(T.Le(M.ones(first), 0n), T.Le(10n, se))')):
        xh=', +hh: T.Le(10n, sh)' if g=='l' else '';xa='hh, ' if g=='l' else ''
        pos='A.le_refl(1n+j), A.le_refl(1n+j), {==}, {==}, {==}, room, %s, %swhy'%(ty,'')
        if g=='l':pos='A.le_refl(1n+j), A.le_refl(1n+j), {==}, {==}, {==}, room, {==}, {==}, hh, why'
        fr=dict(e='j, 2n, 0n',h='j, 2n, 1n',l='j, 2n, 1n')[g]
        t+='def end_to_%s(+tm: M.Timing, +b: F.Beat, +j: Nat, +first: Bool, %s, +know: %s, +room: %s%s, +why: %s) -> %s:\n%s  (%s, ((H.end_%s(%s, %s, held, %s), (k6, k8)), %s))\n\n'%(g,ps(w),K('1n+j','first'),le('1 + s%s <= 10'%g),xh,why,
            step2(mem(),S_(raw={'q':'1n+j','t':'M.ones(first)'}),S_(raw={'q':'j','t':'M.ones(%s)'%t2,'vp':'1n+vp','s'+g:'1n+s'+g})),OPEN,mem(),g,H_(q='1n+j',z='4n',t='M.ones(first)'),fr,pos,linesP('',g))
    eqs='+ee: {%s == re : Bool}, +eh: {%s == rh : Bool}, +el: {%s == rl : Bool}'%(LT%'se',LT%'sh',LT%'sl')
    t+='def end_by(q: Nat, first: Bool, re: Bool, rh: Bool, rl: Bool, +tm: M.Timing, +b: F.Beat, %s, +know: %s, %s) -> %s:\n  match q first re rh rl:\n'%(ps(w),K('q','first'),eqs,goalP('q','first','re','rh','rl'))
    c=lambda pat,body:'    case %s:\n      %s\n'%(pat,body)
    aw=al(w);no=lambda x:'no_room(s%s, e%s)'%(x,x);ye=lambda x:'yes_room(s%s, e%s)'%(x,x)
    T_,F_='True{}','False{}'
    E=lambda f,why:'end_to_e(tm, b, j, %s, %s, know, %s, %s)'%(f,aw,ye('e'),why)
    Hh=lambda f,why:'end_to_h(tm, b, j, %s, %s, know, %s, %s)'%(f,aw,ye('h'),why)
    Ll=lambda f,why:'end_to_l(tm, b, j, %s, %s, know, %s, %s, %s)'%(f,aw,ye('l'),no('h'),why)
    N=lambda f:'end_none(tm, b, 1n+j, %s, %s, know, Inr{(%s, (%s, %s))})'%(f,aw,no('h'),no('l'),no('e'))
    t+=c('0n +first +re +rh +rl','end_none(tm, b, 0n, first, %s, know, Inl{{==}})'%aw)
    for rh in(T_,F_):
        for rl in(T_,F_):
            t+=c('1n++j True{} True{} %s %s'%(rh,rl),E(T_,'Inl{{==}}'))
            t+=c('1n++j True{} False{} %s %s'%(rh,rl),Hh(T_,'Inr{%s}'%no('e')) if rh==T_ else Ll(T_,'Inr{%s}'%no('e')) if rl==T_ else N(T_))
            for r_ in(T_,F_):
                t+=c('1n++j False{} %s %s %s'%(r_,rh,rl),Hh(F_,'Inl{{==}}') if rh==T_ else Ll(F_,'Inl{{==}}') if rl==T_ else E(F_,'Inr{(%s, %s)}'%(no('h'),no('l'))) if r_==T_ else N(F_))
    vs3=without('t');x=ex%('q','first',LT%'se',LT%'sh',LT%'sl')
    out=lambda tt:S_(raw={'q':'En5.less(%s, q)'%x,'se':'plus_if(eat_e(%s), se)'%x,'sh':'plus_if(eat_h(%s, %s), sh)'%(x,LT%'sh'),'sl':'plus_if(eat_l(%s, %s), sl)'%(x,LT%'sh'),'vp':'1n+vp','t':'M.ones(%s)'%tt})
    t+='\n# P is visited. next: whether E is next after it.\ndef end(+tm: M.Timing, +b: F.Beat, +first: Bool, +next: Bool, %s, +know: %s, +e: {vp == 0n : Nat}, +en: {next == En5.next_after(%s, first) : Bool}) -> %s:\n  %%Equal.sym(Bool, next, En5.next_after(%s, first), en) : %s\n  end_by(q, first, %s, %s, %s, tm, b, %s, (%%e : %s\n    know), {==}, {==}, {==})\n'%(
        ps(vs3),know2(mem(),S_(raw={'t':'M.ones(first)'})),x,step2(mem(),S_(raw={'t':'M.ones(first)'}),out('next')),x,step2(mem(),S_(raw={'t':'M.ones(first)'}),out('_')),LT%'se',LT%'sh',LT%'sl',aw,know2(mem(),S_(raw={'vp':'_','t':'M.ones(first)'})))
    write('FiveSandGlueLow',t)

SEEZ={**{k+x:v for x in W for k,v in (('s','F.p_sand(F.z_%s(z))'%x),('f','F.p_left(F.z_%s(z))'%x),('v','L.count(F.z_done(z), %dn)'%dict(a=0,r=3,h=5,l=7,e=9)[x]))},
  'q':'F.k_n(F.z_p(z))','y':'F.k_n(F.z_y(z))','vy':'L.count(F.z_done(z), 14n)','vp':'L.count(F.z_done(z), 12n)','t':'M.ones(En5.east_next(En5.six(Ff.e_l(en)), F.k_turn(F.z_p(z))))',
  'u':'F.z_u(z)','vu':'L.count(F.z_done(z), 2n)','o':'F.z_v(z)','vo':'L.count(F.z_done(z), 8n)'}
ZARGS='Ff.e_t(en), Ff.e_b(en), '+al(MEM+[SEEZ[v] for v in SEE])
ZKNOW='G.Know(Ff.e_t(en), Ff.e_b(en), %s, G.see(Ff.e_l(en), z))'%mem()
ZHEAD='+en: Ff.Env, +z: F.Z, '+al('+%s: Nat'%v for v in MEM)
ZARG='en, z, '+al(MEM)
def zgoal(ev,d='0n',k='0n'): return 'G.Step(Ff.e_t(en), Ff.e_b(en), %s, G.see(Ff.e_l(en), z), G.see(Ff.e_l(en), Ff.after(en, %s, z)), %s, %s)'%(mem(),ev,d,k)
def zsub(t): # number names of the view -> their places in the state
    return re.sub(r'(?<![\w.])(%s)(?![\w(])'%'|'.join(sorted(SEE,key=len,reverse=True)),lambda g:SEEZ[g.group(1)],t)
SMALL="""# ---- Small steps ----

def mark(i: M.Item) -> Nat:
  match i:
    case M.Coal{}:
      0n
    case M.Silicon{}:
      1n
    case M.Sand{}:
      2n

def coal_silicon(e: {M.Coal{} == M.Silicon{} : M.Item}) -> Empty:
  M.clash((%e : T.Le(mark(_), 0n)
    {==}))

def coal_sand(e: {M.Coal{} == M.Sand{} : M.Item}) -> Empty:
  M.clash((%e : T.Le(mark(_), 0n)
    {==}))

def silicon_sand(e: {M.Silicon{} == M.Sand{} : M.Item}) -> Empty:
  M.clash((%e : T.Le(mark(_), 1n)
    {==}))

def run_up(u: Nat) -> T.Le(u, C.run_on(u)):
  match u:
    case 0n:
      {==}
    case 1n++p:
      A.le_refl(1n+p)

def run_top(u: Nat, h: T.Le(u, 5n)) -> T.Le(C.run_on(u), 5n):
  match u:
    case 0n:
      {==}
    case 1n+p:
      h

def rest_top(moved: Bool) -> T.Le(C.rest_after(moved), 5n):
  match moved:
    case True{}:
      {==}
    case False{}:
      {==}

def sub_a(s: Nat, h: T.Le(1n, s)) -> T.Le(s, Nat.add(1n, Nat.sub(s, 1n))):
  match s:
    case 0n:
      Empty.absurd(T.Le(0n, Nat.add(1n, Nat.sub(0n, 1n))), M.clash(h))
    case 1n+0n:
      {==}
    case 1n+1n++p:
      A.le_refl(2n+p)

def sub_b(s: Nat, h: T.Le(1n, s)) -> T.Le(Nat.add(1n, Nat.sub(s, 1n)), s):
  match s:
    case 0n:
      Empty.absurd(T.Le(Nat.add(1n, Nat.sub(0n, 1n)), 0n), M.clash(h))
    case 1n+0n:
      {==}
    case 1n+1n++p:
      A.le_refl(2n+p)

def one_of_more(+a: Nat, +b: Nat, +h: T.Le(Nat.add(1n, a), b)) -> T.Le(1n, b):
  A.le_trans(1n, 1n+a, b, A.zero_le(a), h)

def never(+a: Nat, +h: T.Le(Nat.add(1n, a), a)) -> Empty:
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}], [a], (h, Unit{}), {==}))

def some_no(n: Nat, e: {Li.some(n) == False{} : Bool}) -> T.Le(n, 0n):
  match n:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd(T.Le(1n+k, 0n), A.false_true(Equal.sym(Bool, True{}, False{}, e)))

def on_arm(+three: Bool, +unit: U32, +full: U32, +m: F.Arm, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat, +mt: {F.m_time(m) == time : U32}, +ml: {F.m_last(m) == last : M.Item},
    c: C.Clock(three, unit, full, time, last, v, x, u)) -> C.Clock(three, unit, full, F.m_time(m), F.m_last(m), v, x, u):
  %Equal.sym(U32, F.m_time(m), time, mt) : C.Clock(three, unit, full, _, F.m_last(m), v, x, u)
  %Equal.sym(M.Item, F.m_last(m), last, ml) : C.Clock(three, unit, full, time, _, v, x, u)
  c

# Nothing goes from a full or empty place to another: then x isn't above y.
def below(+x: Nat, +y: Nat, +hx: T.Le(x, 10n), p: St.OneOf({x == 0n : Nat}, T.Le(10n, y))) -> T.Le(x, y):
  match p:
    case Inl{+e}:
      %Equal.sym(Nat, x, 0n, e) : T.Le(_, y)
      A.zero_le(y)
    case Inr{+h}:
      A.le_trans(x, 10n, y, hx, h)

"""
NOS6='St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh))))'
NOS8='M.Both(T.Le(sh, sr), M.Both(T.Le(sr, sh), M.Both(T.Le(sr, se), T.Le(se, sr))))'
RAW6='M.No(So.can6(Nat.is_lt(sa, 10n), Li.some(sr), Nat.is_lt(sr, 10n), Li.some(sh), Nat.is_lt(sh, 10n)))'
_i8=lambda x,y:'St.OneOf({s%s == 0n : Nat}, T.Le(10n, s%s))'%(x,y)
RAW8=conj([_i8(*p) for p in('rh','re','hr','he','er','eh')])
def none6():
    t='def none6_by(ba: Bool, gr: Bool, br: Bool, gh: Bool, bh: Bool, +sa: Nat, +sr: Nat, +sh: Nat, +tr: T.Le(sr, 10n), +th: T.Le(sh, 10n), +ea: {Nat.is_lt(sa, 10n) == ba : Bool}, +fr: {Li.some(sr) == gr : Bool}, +er: {Nat.is_lt(sr, 10n) == br : Bool}, +fh: {Li.some(sh) == gh : Bool}, +eh: {Nat.is_lt(sh, 10n) == bh : Bool}, +no: M.No(So.can6(ba, gr, br, gh, bh))) -> %s:\n  match ba gr br gh bh:\n'%NOS6
    B_=lambda v:'True{}' if v else 'False{}'
    import itertools
    for a,gr,r,gh,h in itertools.product((1,0),repeat=5):
        can=(a and(gr or gh)) or (gr and h) or (gh and r)
        big=lambda x:'A.le_of_lt_false(s%s, 10n, e%s)'%(x,x);nil=lambda x:'some_no(s%s, f%s)'%(x,x)
        up=lambda x,y:'A.le_trans(s%s, 0n, s%s, %s, A.zero_le(s%s))'%(x,y,nil(x),y);mid=lambda x,y:'A.le_trans(s%s, 10n, s%s, t%s, %s)'%(x,y,x,big(y))
        if can: b='Empty.absurd(%s, A.false_true(Equal.sym(Bool, True{}, False{}, no)))'%NOS6
        elif not gr and not gh: b='Inl{(%s, %s)}'%(nil('h'),nil('r'))
        else: b='Inr{(%s, (%s, %s))}'%(big('a'),mid('h','r') if gh else up('h','r'),mid('r','h') if gr else up('r','h'))
        t+='    case %s:\n      %s\n'%(' '.join(map(B_,(a,gr,r,gh,h))),b)
    t+='\n# No sand could be moved.\ndef none6(+sa: Nat, +sr: Nat, +sh: Nat, +tr: T.Le(sr, 10n), +th: T.Le(sh, 10n), +no: %s) -> %s:\n  none6_by(Nat.is_lt(sa, 10n), Li.some(sr), Nat.is_lt(sr, 10n), Li.some(sh), Nat.is_lt(sh, 10n), sa, sr, sh, tr, th, {==}, {==}, {==}, {==}, {==}, no)\n\n'%(RAW6,NOS6)
    t+='def none8(+sh: Nat, +sr: Nat, +se: Nat, +tr: T.Le(sr, 10n), +th: T.Le(sh, 10n), +te: T.Le(se, 10n), +no: %s) -> %s:\n  (+i0, +r0) = no\n  (+i1, +r1) = r0\n  (+i2, +r2) = r1\n  (+i3, +r3) = r2\n  (+i4, +i5) = r3\n  (below(sh, sr, th, i2), (below(sr, sh, tr, i0), (below(sr, se, tr, i1), below(se, sr, te, i4))))\n\n'%(RAW8,NOS8)
    return t
WHO={'6':dict(n='6',three='True{}',arm='u',v='vu',x='x6',r='u6',no=2,NOS=NOS6,RAW=RAW6,top=17),'8':dict(n='8',three='False{}',arm='o',v='vo',x='x8',r='u8',no=8,NOS=NOS8,RAW=RAW8,top=11)}
def lifts():
    vs=MEM+SEE;t=heads('A B C E8 En En5 F Ff G H L Li M P S6 Si So St T Tn','# A visit of the unloaders 6 and 8, for the sand half.\n')
    hs=['+%s: Nat'%v for v in ARG];HELD='H.Held(%s)'%al(ARG)
    TOPS=['T.Le(sh, 10n)','T.Le(sr, 10n)','T.Le(se, 10n)','T.Le(u6, 5n)','T.Le(u8, 5n)']
    bs=al(BIN)
    t+=SMALL
    t+='# ---- What the invariant says of the sizes ----\n\ndef tops_in(%s, +u6: Nat, +u8: Nat, +bins: H.Bins(%s), +hu: T.Le(u6, 5n), +hv: T.Le(u8, 5n)) -> %s:\n'%(al('+%s: Nat'%v for v in BIN),bs,conj(TOPS))
    last='bins'
    for i in range(13): t+='  (+b%d, +r%d) = %s\n'%(i,i,last);last='r%d'%i
    t+='  (b3, (b9, (b12, (hu, hv))))\n\n'
    for i,n in enumerate(('h','r','e','6','8')):
        t+='def pick_%s(%s, +p: %s) -> %s:\n  (+a0, +r0) = p\n'%(n,al('+%s: Nat'%v for v in ('sh','sr','se','u6','u8')),conj(TOPS),TOPS[i])
        for j in range(1,4): t+='  (+a%d, +r%d) = r%d\n'%(j,j,j-1)
        t+='  %s\n\n'%('r3' if i==4 else 'a%d'%i)
        t+='def top_%s(%s, +held: %s) -> %s:\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  (+hc, +tl0) = tl\n  (+hu, +hv) = tl0\n  pick_%s(sh, sr, se, u6, u8, tops_in(%s, u6, u8, bins, hu, hv))\n\n'%(n,al(hs),HELD,TOPS[i],n,bs)
    t+='# ---- Nothing of the sort could be moved ----\n\n'+none6()
    hd='+tm: M.Timing, +b: F.Beat, ';HR=H_()
    st=[]
    for who in '68':
        w=WHO[who];three,arm,v,x,r=w['three'],w['arm'],w['v'],w['x'],w['r']
        T0='F.m_time(%s)'%arm;L0='F.m_last(%s)'%arm;UN='P.unit(tm), P.full(tm)';NOW='(%s + P.unit(tm) : U32)'%T0
        K=know2(mem(),S_()).replace('G.Know(tm, b','G.Know(tm, b')
        S1=lambda raw={}:S_(raw=dict({arm:'m',v:'1n+'+v},**raw))
        clk=lambda time,last,vv,xx,rr:'C.Clock(%s, %s, %s, %s, %s, %s, %s)'%(three,UN,time,last,vv,xx,rr)
        k='k'+who
        op=OPEN+'  +k0 = {(%%e0 : %s\n    %s) : %s}\n'%(clk(T0,L0,'_',x,r),k,clk(T0,L0,'0n',x,r))
        both=lambda c:'(%s, k8)'%c if who=='6' else '(k6, %s)'%c
        base=hd+ps(vs)+', +m: F.Arm'
        E0='+e0: {%s == 0n : Nat}'%v
        MT=lambda e:'+mt: {F.m_time(m) == %s : U32}'%e
        ML=lambda e:'+ml: {F.m_last(m) == %s : M.Item}'%e
        full='M.No(U32.is_lt(%s, P.full(tm)))'%NOW
        def calm(args_from,held,newx,newr,upr,topr,oth,**kw):
            """Held.calm from the state args_from, whose x is newx, to one with rest newr"""
            hx=dict(args_from)
            new={'x6':hx.get('x6','x6'),'x8':hx.get('x8','x8'),'u6':'u6','u8':'u8'};new[r]=newr
            o='8' if who=='6' else '6'
            to='%s(%s, %s)'%('top_'+o,H_(**hx),held)
            rr={'u6':'A.le_refl(u6)','u8':'A.le_refl(u8)'};rr[r]=upr
            tt={'u'+o:to,r:topr}
            return 'H.calm(%s, n, c, %s, %s, %s, %s, %s, A.le_refl(n), A.le_refl(c), A.le_refl(%s), A.le_refl(%s), %s, %s, %s, %s)'%(H_(**hx),new['x6'],new['x8'],new['u6'],new['u8'],held,new['x6'],new['x8'],rr['u6'],rr['u8'],tt['u6'],tt['u8'])
        t+='# ---- Unloader %s, on numbers ----\n\n'%who
        # waits
        cl='on_arm(%s, %s, m, %s, %s, 1n+%s, %s, C.run_on(%s), mt, ml, C.waits(%s, %s, %s, %s, %s, %s, %s, C.speed(tm), k0, ok))'%(three,UN,NOW,L0,v,x,r,three,UN,T0,L0,x,r,v)
        m2={r:'@'};M2=lambda **q:'G.Mem{%s}'%al(q.get(a,a) for a in MEM)
        t+='def wait%s(%s, +know: %s, %s, +ok: M.Yes(U32.is_lt(%s, P.full(tm))), %s, %s) -> %s:\n%s  (%s, ((%s, %s), %s))\n\n'%(who,base,K,E0,NOW,MT(NOW),ML(L0),step2(mem(),S_(),S1()),op,
            M2(**{r:'C.run_on(%s)'%r}),calm({},'held',x,'C.run_on(%s)'%r,'run_up(%s)'%r,'run_top(%s, top_%s(%s, held))'%(r,who,HR),0),both(cl),prove_lines(lines({},{},'0','0'),{}))
        # a step without sand
        NEAR='T.Le(1n+Tn.away(%s, next, M.Sand{}), Tn.away(%s, %s, M.Sand{}))'%(three,three,L0)
        LEFT='C.left_on(moved, %s, P.full(tm))'%NOW
        upr='A.le_trans(%s, 0n, C.rest_after(moved), C.rested(%s, %s, %s, %s, %s, %s, C.speed(tm), k0, g), A.zero_le(C.rest_after(moved)))'%(r,three,UN,T0,L0,x,r)
        sig=lambda why:'%s, +moved: Bool, +next: M.Item, +know: %s, %s, +g: %s, %s, %s, %s) -> %s:\n'%(base,K,E0,full,MT(LEFT),ML('next'),why,step2(mem(),S_(),S1()))
        cl=lambda f,extra,xx:'on_arm(%s, %s, m, %s, next, 1n+%s, %s, C.rest_after(moved), mt, ml, C.%s(%s, moved, %s, %s, %s, next, %s, %s, %s, C.speed(tm), k0, g%s))'%(three,UN,LEFT,v,xx,f,three,UN,T0,L0,x,r,v,extra)
        t+='def near%s(%s%s  (%s, ((%s, %s), %s))\n\n'%(who,sig('+why: '+NEAR),op,M2(**{r:'C.rest_after(moved)'}),calm({},'held',x,'C.rest_after(moved)',upr,'rest_top(moved)',0),both(cl('nearer',', why',x)),prove_lines(lines({},{},'0','0'),{}))
        top='%dn'%w['top'];hn='H.%s_no(%s, %s, held, %s)'%('six' if who=='6' else 'eight',H_(),top,'{==}, why' if who=='6' else '{==}, w0, w1, w2, w3')
        opw='' if who=='6' else '  (+w0, +z0) = why\n  (+w1, +z1) = z0\n  (+w2, +w3) = z1\n'
        t+='def none_at%s(%s, +held: H.Held(%s), +why: %s) -> H.Held(%s):\n%s  %s\n\n'%(who,hd+ps(vs),HR,w['NOS'],H_(**{x:top}),opw,hn)
        t+='def over%s(%s%s  +h2 = {none_at%s(tm, b, %s, held, why) : H.Held(%s)}\n  (%s, ((%s, %s), %s))\n\n'%(who,sig('+why: '+w['NOS']),op,who,al(vs),H_(**{x:top}),M2(**{r:'C.rest_after(moved)',x:top}),calm({x:top},'h2',top,'C.rest_after(moved)',upr,'rest_top(moved)',0),both(cl('again','','C.turns(%s)'%three)),prove_lines(lines({},{},'0','0'),{}))
        t+='# A step that left the sand alone: sand is nearer, or it had its turn and there was none to move.\ndef other%s(%s  match why:\n    case Inl{+ok}:\n      near%s(tm, b, %s, m, moved, next, know, e0, g, mt, ml, ok)\n    case Inr{+ok}:\n      over%s(tm, b, %s, m, moved, next, know, e0, g, mt, ml, ok)\n\n'%(who,sig('why: St.OneOf(%s, %s)'%(NEAR,w['NOS'])),who,al(vs),who,al(vs))
        # from what was tried to numbers
        t+='def pass%s_in(-Near: Data, +sa: Nat, +sh: Nat, +sr: Nat, +se: Nat, +th: T.Le(sh, 10n), +tr: T.Le(sr, 10n), +te: T.Le(se, 10n), h: St.OneOf(Near, %s)) -> St.OneOf(Near, %s):\n  match h:\n    case Inl{w}:\n      Inl{w}\n    case Inr{+w}:\n      Inr{%s}\n\n'%(who,w['RAW'],w['NOS'],'none6(sa, sr, sh, tr, th, w)' if who=='6' else 'none8(sh, sr, se, tr, th, te, w)')
        t+='def pass%s(-Near: Data, %s, +know: %s, h: St.OneOf(Near, %s)) -> St.OneOf(Near, %s):\n%s  pass%s_in(Near, sa, sh, sr, se, top_h(%s, held), top_r(%s, held), top_e(%s, held), h)\n\n'%(who,hd+ps(vs),K,w['RAW'],w['NOS'],OPEN,who,HR,HR,HR)
        # sand
        mv=[]
        if who=='6':
            for f,g in(('h','a'),('r','a'),('h','r'),('r','h')):
                o='r' if f=='h' else 'h'
                hy=['1 + s%s <= 10'%g]+(['s%s <= s%s'%(o,f)] if g=='a' else ['1 + s%s <= s%s'%(g,f)]);mv.append((f,g,hy,[[ '10 <= sa'],['s%s <= 0'%g]] if g!='a' else None))
        else:
            for f in 'hre':
                for g in 'hre':
                    if f!=g:
                        o=[q for q in 'hre' if q not in(f,g)][0];mv.append((f,g,['1 + s%s <= 10'%g,'1 + s%s <= s%s'%(g,f),'s%s <= s%s'%(o,f),'s%s <= s%s'%(g,o)],None))
        for f,g,hy,dj in mv:
            pf={'s%s <= 1 + g_'%f:'g0','1 + g_ <= s%s'%f:'g1'}
            hyp=['+g0: '+le('s%s <= 1 + g_'%f),'+g1: '+le('1 + g_ <= s%s'%f)]+['+h%d: %s'%(i,le(l)) for i,l in enumerate(hy)]+(['+d0: St.OneOf(%s, %s)'%(le(dj[0][0]),le(dj[1][0]))] if dj else [])
            LT_='C.left_on(True{}, %s, P.full(tm))'%NOW
            rest='C.rested(%s, %s, %s, %s, %s, %s, C.speed(tm), k0, g)'%(three,UN,T0,L0,x,r)
            cl='on_arm(%s, %s, m, %s, M.Sand{}, 1n+%s, C.turns(%s), 5n, mt, ml, C.again(%s, True{}, %s, %s, %s, M.Sand{}, %s, %s, %s, C.speed(tm), k0, g))'%(three,UN,LT_,v,three,three,UN,T0,L0,x,r,v)
            t+='# %s moves one sand from %s to %s.\ndef sand%s_%s%s(%s, +g_: Nat, +know: %s, %s, +g: %s, %s, %s, %s) -> %s:\n%s  (%s, ((H.%s_%s%s(%s, g_, held, g0, g1, %s, %s%s), %s), %s))\n\n'%(who,f.upper(),g.upper(),who,f,g,base,K,E0,full,MT(LT_),ML('M.Sand{}'),al(hyp),
                step2(mem(),S_(),S1({'s'+f:'g_','s'+g:'Nat.add(1n, s%s)'%g})),op,M2(**{x:top,r:'5n'}),'six' if who=='6' else 'eight',f,g,HR,al('h%d'%i for i in range(len(hy))),rest,', d0' if dj else '',both(cl),
                prove_lines(lines({},{'s'+f:'g_','s'+g:'1 + s'+g},'0','0'),pf))
    write('FiveSandGlueLift',t)
if __name__=='__main__':
    for a in sys.argv[1:]:globals()[a]()
